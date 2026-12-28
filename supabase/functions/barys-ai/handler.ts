import { GeminiRateLimit, generate } from "./gemini.ts";
import { hintRequest, safeHint } from "./hint.ts";
import {
  blocked,
  candidates,
  type Evidence,
  explainLesson,
  explanationRequest,
  generalRequest,
  modelRequest,
  prohibited,
  relatedFacts,
  render,
  validQuery,
} from "./tutor.ts";

interface Config {
  supabaseUrl: string;
  publishableKey: string;
  model: string;
  apiKey: string;
}
type Fetch = (url: string, init: RequestInit) => Promise<Response>;

// Per worker, not a project-wide quota. Queued calls keep their original deadline.
class ModelQueue {
  private available = 8;
  private waiting = new Set<() => void>();
  private pending = new Map<string, Promise<unknown>>();

  private async acquire(signal: AbortSignal) {
    signal.throwIfAborted();
    if (this.available > 0) {
      this.available--;
      return;
    }
    await new Promise<void>((resolve, reject) => {
      const abort = () => {
        this.waiting.delete(start);
        reject(signal.reason);
      };
      const start = () => {
        signal.removeEventListener("abort", abort);
        resolve();
      };
      this.waiting.add(start);
      signal.addEventListener("abort", abort, { once: true });
    });
  }

  private async execute<T>(signal: AbortSignal, work: () => Promise<T>) {
    await this.acquire(signal);
    try {
      signal.throwIfAborted();
      return await work();
    } finally {
      const next = this.waiting.values().next().value;
      if (next) {
        this.waiting.delete(next);
        next();
      } else {
        this.available++;
      }
    }
  }

  run<T>(signal: AbortSignal, work: () => Promise<T>, lessonKey?: string): Promise<T> {
    if (!lessonKey) return this.execute(signal, work);
    const shared = this.pending.get(lessonKey);
    if (shared) return shared as Promise<T>;
    const job = this.execute(signal, work).finally(() => this.pending.delete(lessonKey));
    this.pending.set(lessonKey, job);
    return job;
  }
}
const cors = {
  "access-control-allow-origin": "*",
  "access-control-allow-methods": "POST, OPTIONS",
  "access-control-allow-headers":
    "authorization, apikey, content-type, x-client-info",
  "cache-control": "no-store",
};
const json = (body: unknown, status = 200) =>
  Response.json(body, { status, headers: cors });

async function boundedJson(request: Request): Promise<unknown> {
  const max = 8192;
  if (!request.body || Number(request.headers.get("content-length")) > max) {
    return null;
  }
  const reader = request.body.getReader();
  const decoder = new TextDecoder("utf-8", { fatal: true });
  let bytes = 0, raw = "";
  while (true) {
    const { done, value } = await reader.read();
    if (done) break;
    bytes += value.byteLength;
    if (bytes > max) {
      await reader.cancel();
      return null;
    }
    raw += decoder.decode(value, { stream: true });
  }
  return JSON.parse(raw + decoder.decode());
}

export function createHandler(
  config: Config,
  rows: Evidence[],
  send: Fetch = fetch,
) {
  const queue = new ModelQueue();
  return async (req: Request): Promise<Response> => {
    if (req.method === "OPTIONS") {
      return new Response(null, { headers: cors, status: 204 });
    }
    if (req.method !== "POST") return json({ error: "method" }, 405);
    const authorization = req.headers.get("authorization") ?? "";
    if (!/^Bearer \S+$/i.test(authorization)) {
      return json({ error: "auth" }, 401);
    }
    if (
      !config.apiKey || !config.supabaseUrl || !config.publishableKey ||
      !config.model
    ) return json({ error: "unavailable" }, 503);
    const q = await boundedJson(req).catch(() => null);
    if (!validQuery(q)) return json({ error: "invalid request" }, 400);
    const headers = {
      authorization,
      apikey: config.publishableKey,
      "content-type": "application/json",
    };
    const signal = AbortSignal.timeout(45000);
    let stage = "auth";
    const gate = async (action: "reserve" | "check") => {
      stage = action;
      const r = await send(
        config.supabaseUrl + "/rest/v1/rpc/barys_" + action,
        { method: "POST", headers, body: "{}", signal },
      );
      if (!r.ok) throw Error("gate");
      const status = await r.json();
      if (status === "locked") return json(blocked(q, "locked"));
      if (status === "daily_limit" || status === "minute_limit") {
        return json({ error: status }, 429);
      }
      if (status === "limited") return json({ error: "quota" }, 429);
      if (status !== "ok") throw Error("gate");
    };
    try {
      // Validate against Auth, never against a user ID or role in the input.
      const session = await send(config.supabaseUrl + "/auth/v1/user", {
        headers,
        signal,
      });
      if (!session.ok) return json({ error: "auth" }, 401);
      const user = await session.json();
      if (!user?.id || user.is_anonymous === true) {
        return json({ error: "auth" }, 401);
      }
      const general = q.action === "general";
      if (!general && (prohibited(q.message) || prohibited(q.picked ?? ""))) {
        return json(blocked(q, "refuse"));
      }
      const matches = general ? [] : candidates(q, rows);
      if (!general && !matches.length) return json(blocked(q, "missing"));
      const denied = await gate("reserve");
      if (denied) return denied;
      const infer = (payload: Parameters<typeof generate>[0], lessonKey?: string) => {
        stage = "gemini";
        return queue.run(signal, () => generate(payload, config.apiKey, signal, send), lessonKey);
      };
      if (general) {
        const answer = await infer(generalRequest(q, config.model));
        const locked = await gate("check");
        if (locked) return locked;
        if (typeof answer?.text !== "string" || !answer.text.trim() ||
          answer.text.length > 6000) {
          return json({ error: "unavailable" }, 503);
        }
        return json({ text: answer.text.trim(), blocked: false, general: true });
      }
      if (q.action === "hint") {
        const row = matches.find((e) => e.id === q.contextId);
        const skip = () => json({ blocked: true, contextId: q.contextId });
        if (!row?.options) return skip();
        const candidate = (await infer(hintRequest(row, config.model)))?.hint;
        if (!safeHint(row, candidate)) return skip();
        const review = await infer(hintRequest(row, config.model, candidate));
        if (review?.safe !== true) return skip();
        return (await gate("check")) ??
          json({ hint: candidate, contextId: row.id, blocked: false });
      }
      if (q.contextId && (q.message.trim() === "" || q.action === "explain") &&
        /^(?:түсіндір(?:ші)?|объясни(?: тему)?)?[.!?]*$/iu.test(q.message.trim())) {
        const row = matches.find((e) => e.id === q.contextId);
        if (!row) return json(blocked(q, "missing"));
        const related = relatedFacts(row, rows);
        const prompt = explanationRequest(row, config.model, related, q.action);
        for (let attempt = 0; attempt < 2; attempt++) {
          // Only server-owned lesson material is shared while generation is in flight.
          const lessonKey = !q.message && !q.picked && q.action !== "mistake"
            ? JSON.stringify([config.model, row.lang, row.subject, row.id, q.action, attempt])
            : undefined;
          const result = await infer(prompt, lessonKey);
          const locked = await gate("check");
          if (locked) return locked;
          const answer = explainLesson(q, row, related, result?.text);
          if (answer) return json(answer);
          prompt.instructions += " Rewrite in three simple sentences without dates, links or quiz wording. Focus on meaning.";
        }
        return json({ error: "unavailable" }, 503);
      }
      const selection = await infer(modelRequest(q, matches, config.model));
      if (!selection) return json(blocked(q, "refuse"));
      // A mock may have started on a second device during inference.
      const locked = await gate("check");
      return locked ?? json(render(q, matches, selection));
    } catch (error) {
      if (error instanceof GeminiRateLimit) {
        return json({ error: "provider_quota" }, 429);
      }
      console.error("barys unavailable", stage, signal.aborted ? "timeout" : "failed");
      return json({ error: "temporarily unavailable" }, 503);
    }
  };
}

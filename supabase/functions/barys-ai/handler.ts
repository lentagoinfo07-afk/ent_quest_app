import {
  blocked,
  candidates,
  type Evidence,
  modelRequest,
  prohibited,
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
    const signal = AbortSignal.timeout(12000);
    const gate = async (action: "reserve" | "check") => {
      const r = await send(
        config.supabaseUrl + "/rest/v1/rpc/barys_" + action,
        { method: "POST", headers, body: "{}", signal },
      );
      if (!r.ok) throw Error("gate");
      const status = await r.json();
      if (status === "locked") return json(blocked(q, "locked"));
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
      if (prohibited(q.message) || prohibited(q.picked ?? "")) {
        return json(blocked(q, "refuse"));
      }
      const matches = candidates(q, rows);
      if (!matches.length) return json(blocked(q, "missing"));
      const denied = await gate("reserve");
      if (denied) return denied;
      const response = await send("https://api.openai.com/v1/responses", {
        method: "POST",
        headers: {
          authorization: "Bearer " + config.apiKey,
          "content-type": "application/json",
        },
        body: JSON.stringify(modelRequest(q, matches, config.model)),
        signal,
      });
      if (!response.ok) return json({ error: "provider unavailable" }, 502);
      const result = await response.json();
      if (result?.status !== "completed" || !Array.isArray(result.output)) {
        return json({ error: "incomplete" }, 502);
      }
      const content = result.output.flatMap((
        m: { type: string; content?: unknown[] },
      ) => m.type === "message" ? m.content ?? [] : []);
      if (content.length !== 1 || content[0]?.type !== "output_text") {
        return json(blocked(q, "refuse"));
      }
      const selection = JSON.parse(content[0].text);
      // A mock may have started on a second device during inference.
      const locked = await gate("check");
      return locked ?? json(render(q, matches, selection));
    } catch {
      return json({ error: "temporarily unavailable" }, 503);
    }
  };
}

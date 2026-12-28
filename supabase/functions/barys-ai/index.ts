import { createHandler } from "./handler.ts";
import type { Evidence } from "./tutor.ts";
import materials from "./materials.json" with { type: "json" };

const env = (name: string) => Deno.env.get(name) ?? "";
const publishableKey =
  JSON.parse(env("SUPABASE_PUBLISHABLE_KEYS") || "{}").default ||
  env("SUPABASE_ANON_KEY");

Deno.serve(createHandler({
  supabaseUrl: env("SUPABASE_URL"),
  publishableKey,
  get apiKey() { return env("GEMINI_API_KEY").trim(); },
  model: env("BARYS_MODEL") || "gemini-3.1-flash-lite",
}, materials as Evidence[]));

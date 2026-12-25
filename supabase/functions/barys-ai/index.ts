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
  apiKey: env("OPENAI_API_KEY"),
  model: env("BARYS_MODEL") || "gpt-5.4-mini",
}, materials as Evidence[]));

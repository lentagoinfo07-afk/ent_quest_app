type Fetch = (url: string, init: RequestInit) => Promise<Response>;
export class GeminiRateLimit extends Error {}
class TemporaryFailure extends Error {}
interface Prompt {
  model: string;
  instructions: string;
  input: string;
  max_output_tokens: number;
  text?: { format: { schema: object } };
}

export async function generate(
  prompt: Prompt, apiKey: string, signal: AbortSignal, send: Fetch = fetch,
) {
  if (!apiKey || !/^gemini-[a-z0-9.-]+$/.test(prompt.model)) throw Error("configuration");
  // Keep both attempts within the caller's original deadline.
  const first = AbortSignal.timeout(15000);
  try {
    return await attempt(prompt, apiKey, AbortSignal.any([signal, first]), send);
  } catch (error) {
    if (signal.aborted || error instanceof GeminiRateLimit ||
      !(first.aborted || error instanceof TemporaryFailure ||
        (error instanceof DOMException && error.name === "TimeoutError"))) throw error;
    console.warn("barys: retrying transient model request");
    return await attempt(prompt, apiKey, signal, send);
  }
}

async function attempt(prompt: Prompt, apiKey: string, signal: AbortSignal, send: Fetch) {
  const response = await send(
    "https://generativelanguage.googleapis.com/v1beta/models/" + prompt.model + ":generateContent",
    {
      method: "POST",
      headers: { "x-goog-api-key": apiKey, "content-type": "application/json" },
      body: JSON.stringify({
        systemInstruction: { parts: [{ text: prompt.instructions }] },
        contents: [{ role: "user", parts: [{ text: prompt.input }] }],
        generationConfig: {
          maxOutputTokens: prompt.max_output_tokens,
          responseMimeType: "application/json",
          responseJsonSchema: prompt.text?.format.schema,
          thinkingConfig: { thinkingLevel: "minimal" },
        },
      }),
      signal,
    },
  ).catch((error) => {
    if (error instanceof TypeError) throw new TemporaryFailure();
    throw error;
  });
  if (response.status === 429) throw new GeminiRateLimit();
  if ([500, 502, 503, 504].includes(response.status)) {
    await response.body?.cancel();
    throw new TemporaryFailure();
  }
  if (!response.ok) throw Error("provider");
  const candidate = (await response.json())?.candidates?.[0];
  if (candidate?.finishReason !== "STOP" || !Array.isArray(candidate.content?.parts)) {
    throw Error("incomplete");
  }
  const text = candidate.content.parts
    .filter((part: {thought?: boolean}) => !part.thought)
    .map((part: {text?: string}) => part.text ?? "").join("");
  return JSON.parse(text);
}

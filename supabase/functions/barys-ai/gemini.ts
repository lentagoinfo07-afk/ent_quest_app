type Fetch = (url: string, init: RequestInit) => Promise<Response>;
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
  );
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

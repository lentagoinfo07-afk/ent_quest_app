// Run from the repository root before testing or deploying the Edge Function.
// Only source-controlled Qadam content can become tutor evidence.
import type { Evidence, Lang, Subject } from "./functions/barys-ai/tutor.ts";

type Text = Record<Lang, string>;
interface CourseQuestion {
  id: string;
  subject: Subject;
  prompt: Text;
  options: Text[];
  correctIndex: number;
  explanation: Text;
  tags?: string[];
  term?: { word: Text; definition: Text };
  context?: { body: Text };
}

const read = async (name: string) =>
  JSON.parse(
    await Deno.readTextFile(new URL("../assets/data/" + name, import.meta.url)),
  );
const index = await read("course/index.json");
const items: Evidence[] = [];

for (const section of index.sections) {
  for (const lesson of section.lessons) {
    const rows: CourseQuestion[] = await read("course/" + lesson.id + ".json");
    if (rows.map((q) => q.id).join() !== lesson.ids.join()) {
      throw Error("Bad lesson " + lesson.id);
    }
    for (const q of rows) {
      if (q.subject !== section.subject) throw Error("Wrong subject " + q.id);
      for (const lang of ["kk", "ru"] as const) {
        items.push({
          lang,
          subject: q.subject,
          topic: lesson.title[lang],
          id: q.id,
          source: "Qadam · " + lesson.title[lang] + " · " + q.id,
          prompt: q.prompt[lang],
          explanation: q.explanation[lang],
          answer: q.options[q.correctIndex][lang],
          options: q.options.map((o) => o[lang]),
          tags: [
            lesson.title[lang],
            q.prompt.kk,
            q.prompt.ru,
            ...(q.tags ?? []),
          ],
          passage: q.context?.body[lang],
          term: q.term && q.term.word[lang] + " — " + q.term.definition[lang],
        });
      }
    }
  }
}
for (const lang of ["kk", "ru"] as const) {
  const book = await read(lang === "kk" ? "history5_kk.json" : "history5.json");
  for (const row of book.items) {
    const paragraph: Evidence = {
      id: "h5:" + row.number,
      lang,
      subject: "history",
      topic: "§ " + row.number + " · " + row.title,
      source: book.edition + " · § " + row.number +
        (lang === "kk" ? ", " + row.page + "-бет" : ", с. " + row.page),
      prompt: row.question,
      explanation: row.answer,
      tags: [row.chapter, row.title, row.question],
      review: row.quiz.map((q: { prompt: string; correct: string }) =>
        q.prompt + " " + q.correct
      ),
    };
    items.push(paragraph);
    for (const [i, q] of row.quiz.entries()) {
      items.push({
        ...paragraph,
        id: paragraph.id + ":" + i,
        prompt: q.prompt,
        answer: q.correct,
        options: q.options,
      });
    }
  }
}
for (const row of await read("history_cases.json")) {
  for (const q of row.questions as CourseQuestion[]) {
    if (q.subject !== "history") throw Error("Wrong case " + q.id);
    for (const lang of ["kk", "ru"] as const) {
      items.push({
        lang,
        subject: q.subject,
        id: q.id,
        topic: row.title[lang],
        source: "Qadam · " + row.title[lang],
        prompt: q.prompt[lang],
        explanation: q.explanation[lang],
        answer: q.options[q.correctIndex][lang],
        options: q.options.map((o) => o[lang]),
        passage: row.passage[lang],
      });
    }
  }
}
const keys = new Set<string>();
for (const e of items) {
  const key = e.lang + "/" + e.id;
  if (
    keys.has(key) || !e.prompt || !e.explanation || !e.source ||
    (e.options && (!e.answer || !e.options.includes(e.answer)))
  ) throw Error("Invalid material " + key);
  keys.add(key);
}
await Deno.writeTextFile(
  new URL("functions/barys-ai/materials.json", import.meta.url),
  JSON.stringify(items),
);
console.log("Prepared " + items.length + " bilingual Qadam entries.");

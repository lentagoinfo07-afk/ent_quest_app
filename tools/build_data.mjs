import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const lessonsModule = await import(pathToFileURL('c:/Projects/ent-quest/data/lessons.js').href);
const outDir = 'c:/Projects/ent_quest_app/assets/data';
fs.mkdirSync(outDir, { recursive: true });

fs.writeFileSync(
  path.join(outDir, 'lessons.json'),
  JSON.stringify({ subjects: lessonsModule.SUBJECTS, lessons: lessonsModule.LESSONS }, null, 2),
  'utf8'
);

const extra = JSON.parse(fs.readFileSync(path.join(outDir, 'exam_extra.json'), 'utf8'));
const baseQuestions = lessonsModule.ALL_QUESTIONS;
const examQuestions = [...baseQuestions, ...extra];

const bySub = { history: 0, math: 0, reading: 0 };
const seen = new Set();
for (const q of examQuestions) {
  if (seen.has(q.id)) throw new Error(`Duplicate id: ${q.id}`);
  seen.add(q.id);
  bySub[q.subject] = (bySub[q.subject] || 0) + 1;
}

if (bySub.history !== 20 || bySub.math !== 10 || bySub.reading !== 10) {
  throw new Error(`Unexpected counts: ${JSON.stringify(bySub)}`);
}

// Order exam: 20 History, 10 Math, 10 Reading (official ENT mandatory block order)
const ordered = [
  ...examQuestions.filter((q) => q.subject === 'history'),
  ...examQuestions.filter((q) => q.subject === 'math'),
  ...examQuestions.filter((q) => q.subject === 'reading'),
];

fs.writeFileSync(path.join(outDir, 'exam_bank.json'), JSON.stringify({ questions: ordered }, null, 2), 'utf8');
fs.unlinkSync(path.join(outDir, 'exam_extra.json'));
console.log('Generated lessons.json & exam_bank.json:', bySub, 'total:', ordered.length);

await import('./course.mjs');

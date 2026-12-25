import fs from 'node:fs';
import {fileURLToPath} from 'node:url';

const root = fileURLToPath(new URL('../assets/data/', import.meta.url));
const read = name => JSON.parse(fs.readFileSync(root + name, 'utf8'));
const {subjects, lessons} = read('lessons.json');
const bank = new Map(read('exam_bank.json').questions.map(q => [q.id, q]));
const title = (ru, kk, en) => ({ru, kk, en});
const sections = [];
const used = new Set();
fs.mkdirSync(root + 'course', {recursive:true});

function section(subject, id, name, units) {
  const items = units.map(([number, ids, label]) => {
    const lessonId = subject + '-lesson-' + number;
    const questions = ids.map(key => {
      const q = bank.get(key);
      if (q?.subject !== subject || used.has(key)) throw Error(key);
      used.add(key);
      return q;
    });
    const lessonTitle = label ?? lessons.find(l => l.id === lessonId).title;
    fs.writeFileSync(root + 'course/' + lessonId + '.json', JSON.stringify(questions, null, 2));
    return {id:lessonId, title:lessonTitle, ids};
  });
  sections.push({subject, id, title:name, lessons:items});
}
function range(prefix, start) {
  return Array.from({length:5}, (_,i) => prefix + '-' + (start+i));
}
section('history','origins',title('Государственность и общество','Мемлекеттілік пен қоғам','Statehood and society'),[
  [1,range('his',1)],
  [2,range('his',6),title('От Иссыка до Кенесары','Есіктен Кенесарыға дейін','From Issyk to Kenesary')]
]);
section('history','modern',title('Новая и новейшая история','Жаңа және қазіргі тарих','Modern history'),[
  [3,range('his',11),title('Просвещение и перемены','Ағарту және өзгерістер','Education and change')],
  [4,range('his',16),title('Независимый Казахстан','Тәуелсіз Қазақстан','Independent Kazakhstan')]
]);
section('math','applied',title('Прикладная математика','Қолданбалы математика','Applied maths'),[
  [1,range('math',1)],
  [2,range('math',6),title('Расчёты и статистика','Есептеу және статистика','Calculations and statistics')]
]);
section('reading','texts',title('Анализ текста','Мәтінді талдау','Text analysis'),[
  [1,range('read',1)],
  [2,range('read',6),title('Энергия и технологии','Энергия және технологиялар','Energy and technology')]
]);
if (used.size !== bank.size) throw Error('Unassigned questions');
fs.writeFileSync(root + 'course/index.json', JSON.stringify({subjects,sections}, null, 2));

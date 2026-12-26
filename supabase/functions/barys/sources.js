import lesson0 from "../../../assets/data/course/history-lesson-1.json" with { type: "json" };
import lesson1 from "../../../assets/data/course/history-lesson-2.json" with { type: "json" };
import lesson2 from "../../../assets/data/course/history-lesson-3.json" with { type: "json" };
import lesson3 from "../../../assets/data/course/history-lesson-4.json" with { type: "json" };
import lesson4 from "../../../assets/data/course/math-lesson-1.json" with { type: "json" };
import lesson5 from "../../../assets/data/course/math-lesson-2.json" with { type: "json" };
import lesson6 from "../../../assets/data/course/reading-lesson-1.json" with { type: "json" };
import lesson7 from "../../../assets/data/course/reading-lesson-2.json" with { type: "json" };

import kk from '../../../assets/data/history5_kk.json' with {type:'json'};
import ru from '../../../assets/data/history5.json' with {type:'json'};

import course from '../../../assets/data/course/index.json' with {type:'json'};
const catalog=course.sections.flatMap(section=>section.lessons);
const lessons = [lesson0,lesson1,lesson2,lesson3,lesson4,lesson5,lesson6,lesson7];
export function sourceFor(id, lang) {
  if (!['ru','kk'].includes(lang)) return null;
  const paragraph = (lang==='kk'?kk:ru).items.find(t=>'p:'+t.number===id);
  if (paragraph) return {subject:'history', title:paragraph.title,
    material:[paragraph.question,paragraph.answer,...paragraph.quiz.map(q=>q.prompt+' — '+q.correct)]};
  const meta=catalog.find(entry=>entry.id===id);
  if(!meta)return null;
  const lesson=lessons.find(items=>items[0].id===meta.ids[0]);
  if (!lesson || !['history','reading','math'].includes(lesson[0].subject)) return null;
  return {subject:lesson[0].subject,title:meta.title[lang],
    material:[...new Set(lesson.flatMap(q=>[q.context?.body[lang],q.prompt[lang],q.explanation[lang]]).filter(Boolean))]};
}

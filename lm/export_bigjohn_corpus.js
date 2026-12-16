/*
 Export Big John's revision knowledge as a plain-text corpus for fine-tuning the language model.

   node lm/export_bigjohn_corpus.js            (run from the repo root)
   -> lm/data/bigjohn_corpus.txt               (documents separated by blank lines)

 It includes the knowledge base, revision notes, flashcards and the questions with their
 mark-scheme points, written as short question-and-answer style documents.
*/
const fs = require('fs'), path = require('path');
global.window = global;
const root = path.join(__dirname, '..');
for (const f of ['eng', 'hist', 'psy', 'more', 'more2', 'it', 'itnotes', 'kb_psy', 'kb_hist', 'kb_eng', 'kb_it'])
  require(path.join(root, f + '.js'));

const SUBJ = { it: 'BTEC IT', eng: 'English Literature', hist: 'History', psy: 'Psychology' };
const plain = h => String(h).replace(/<[^>]+>/g, ' ').replace(/&amp;/g, '&').replace(/&nbsp;/g, ' ').replace(/\s+/g, ' ').trim();
const docs = [];

// knowledge base: one document per topic entry
for (const [s, , title, , def, exp, ev, ex] of window.BJKB) {
  let d = `Subject: ${SUBJ[s]}\nQuestion: What is ${title}?\nAnswer: ${def} ${exp}`;
  if (ev) d += `\nEvaluation: ${ev}`;
  if (ex) d += `\nExample: ${ex}`;
  docs.push(d);
}
// revision notes, flashcards, questions and mark schemes
for (const s of ['eng', 'hist', 'psy']) {
  const S = window.SUBJECTS[s], tn = Object.fromEntries(S.topics.map(t => [t[0], t[1]]));
  for (const [t, html] of Object.entries(S.notes || {})) docs.push(`Subject: ${SUBJ[s]}\nTopic: ${tn[t] || t}\nNotes: ${plain(html)}`);
  for (const [t, term, def] of S.cards || []) docs.push(`Subject: ${SUBJ[s]}\nQuestion: What is meant by ${term}?\nAnswer: ${def}`);
  for (const [t, marks, q, scheme] of S.bank || []) docs.push(`Subject: ${SUBJ[s]}\nExam question (${marks} marks): ${q}\nA good answer covers: ${scheme.join('; ')}.`);
}
const IT = window.ITDATA;
for (const [t, title, items] of IT.notes || []) docs.push(`Subject: BTEC IT\nTopic: ${title}\nNotes: ${items.join(' ')}`);
for (const [t, term, def] of IT.cards || []) docs.push(`Subject: BTEC IT\nQuestion: What is meant by ${term}?\nAnswer: ${def}`);
for (const [t, marks, q, scheme] of IT.bank || []) docs.push(`Subject: BTEC IT\nExam question (${marks} marks): ${q}\nA good answer covers: ${scheme.join('; ')}.`);

const out = path.join(__dirname, 'data', 'bigjohn_corpus.txt');
fs.mkdirSync(path.dirname(out), { recursive: true });
fs.writeFileSync(out, docs.join('\n\n') + '\n');
const chars = docs.reduce((a, d) => a + d.length, 0);
console.log(`wrote ${docs.length} documents (${(chars / 1e6).toFixed(2)}M characters, roughly ${Math.round(chars / 4 / 1000)}k tokens) to ${out}`);

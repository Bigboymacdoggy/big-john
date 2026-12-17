/*
 * Big John's written feedback. Turns the marker's result into a short, personal write-up
 * in Big John's voice (like an AI tutor would), quoting the student's own sentences.
 * Adds r.aiFeedback to every MARKER.mark() result and shows it at the top of the marking panel.
 */
(function(){
 'use strict';
 const M=(typeof MARKER!=='undefined')?MARKER:(typeof window!=='undefined'&&window.MARKER);
 if(!M||M.__bjfb)return;
 const pick=a=>a[Math.floor(Math.random()*a.length)];
 const cap=s=>s?s.charAt(0).toUpperCase()+s.slice(1):s;
 let LOWER=null;
 function lowerSet(){if(LOWER)return LOWER;LOWER=new Set();const add=t=>String(t||'').replace(/(^|[.!?:;]\s+|[“"‘(]\s*)\S+/g,' ').split(/[^A-Za-z’'-]+/).forEach(w=>{if(/^[a-z]/.test(w))LOWER.add(w)});
  try{const S=window.SUBJECTS||{};Object.values(S).forEach(x=>(x.bank||[]).forEach(b=>{add(b[2]);(b[3]||[]).forEach(add)}));const I=window.ITDATA||{};(I.bank||[]).forEach(b=>{add(b[2]);(b[3]||[]).forEach(add)})}catch(e){}
  ['the','a','an','and','or','but','so','because','this','that','these','those','each','every','some','more','most','less','using','use','used','shows','show','creates','allows','gives','makes','reduces','increases','only','both','all','one','two','three','clear','relevant','specific','strong','weak','new','old','high','low','financial','fines','customers','data','reputational','legal','downtime','overall','limited','long','short','central','direct','different'].forEach(w=>LOWER.add(w));return LOWER}
 const lc=s=>{const m=String(s).match(/^([A-Z][a-z’'-]+)\b/);if(!m)return s;return lowerSet().has(m[1].toLowerCase())?s.charAt(0).toLowerCase()+s.slice(1):s};
 const words=t=>(String(t).match(/\S+/g)||[]);
 const quote=(t,n=13)=>{const w=words(t);let s=w.length>n?w.slice(0,n).join(' ')+'…':w.join(' ');return '“'+s.replace(/[.!?,;:]+(…?)$/,'$1')+'”'};
 const pt=p=>{let t=String(p||'').replace(/\s*\/\s*/g,' or ').replace(/\s*\(AO\d\)\s*$/,'').replace(/[.;:]+$/,'').trim();
  const lab=t.match(/^(Strength|Limitation|Advantage|Disadvantage|Weakness|Benefit|Drawback)\s*:\s*(.+)$/i);if(lab)return 'a '+lab[1].toLowerCase()+' ('+lc(lab[2])+')';
  t=t.replace(/^e\.g\.\s*/i,'an example such as ');return lc(t)};
 const list=a=>a.length<2?(a[0]||''):a.slice(0,-1).join(', ')+' and '+a[a.length-1];
 const TARGET=q=>q.marks<=2?q.marks*15:q.marks*30;

 function opening(r,q,p){
  const s=r.score,m=q.marks;
  if(p>=1)return pick([`Full marks, ${s} out of ${m}. That’s exactly what the examiner is looking for.`,`${s}/${m}! You’ve hit everything the mark scheme wants.`,`Spot on: ${s} out of ${m}. I’ve got nothing to take off.`]);
  if(p>=.8)return pick([`That’s a strong answer, ${s} out of ${m}. You’re very close to full marks.`,`Really good work: ${s}/${m}. Just a small push gets you to the top.`,`${s} out of ${m}, which is a great score. Let me show you where the last mark${m-s>1?'s are':' is'}.`]);
  if(p>=.5)return pick([`Solid effort, ${s} out of ${m}. You clearly know some of this, but there’s more to grab.`,`You’ve got ${s}/${m}. The basics are there; now it’s about adding the missing points.`,`${s} out of ${m}: a decent answer with a few gaps I can help you fill.`]);
  if(s>0)return pick([`You’ve picked up ${s} out of ${m} so far. It’s a start, and with a few changes this could be much stronger.`,`${s}/${m} for this one. Don’t worry, I’ll show you exactly what to add.`,`This gets ${s} out of ${m}. There’s some good in it, but it needs more of the key points.`]);
  return pick([`I can’t give this any marks yet (0 out of ${m}), but that’s fixable.`,`This one scores 0 out of ${m} for now. Let’s look at what the examiner wanted.`]);
 }

 function strengths(r,q){
  const sch=q.scheme||[],out=[];
  const hits=(r.annot||[]).filter(a=>a.cls==='hit'&&a.pts&&a.pts.length);
  hits.slice(0,2).forEach((a,i)=>{
   const covered=pt(sch[a.pts[0]-1]);if(!covered)return;const Q=quote(a.text);
   let s=i?pick([`${Q} also earns credit for ${covered}`,`Then ${Q} picks up the mark for ${covered}`,`On top of that, ${Q} covers ${covered}`]):pick([`When you wrote ${Q}, that earned credit for ${covered}`,`Your line ${Q} earns the mark for ${covered}`,`Writing ${Q} got you credit for ${covered}`]);
   if(a.extra.includes('reason'))s+=(i?pick([', again with a clear reason',', and you developed it with a reason too']):pick([', and you explained why, which is exactly what gets rewarded',', and you backed it up with a reason, which is what examiners want']));
   else if(a.extra.includes('example'))s+=', and the example makes it convincing';
   else if(a.extra.includes('quote'))s+=', with a well-chosen quotation';
   else if(a.extra.includes('eval'))s+=', and you evaluated it rather than just describing';
   out.push(s+'.');
  });
  if(!out.length&&(r.credited||[]).length)out.push(`You picked up credit for ${list(r.credited.slice(0,3).map(pt))}.`);
  if(hits.length>2)out.push(pick([`There’s more good stuff further down too.`,`A few of your other sentences earn marks as well.`]));
  return out.join(' ');
 }

 function gaps(r,q,ans,p){
  const out=[],sch=q.scheme||[];
  const errs=(r.annot||[]).filter(a=>a.cls==='neg'||a.fix);
  errs.slice(0,1).forEach(a=>out.push(`Careful with ${quote(a.text,10)}: ${a.fix?lc(a.fix.replace(/[.]$/,'')):'that doesn’t match what the mark scheme says'}.`));
  const parts=(r.annot||[]).filter(a=>a.cls==='part');
  if(parts.length)out.push(`Your point ${quote(parts[0].text,10)} is on the right lines, but it needs more detail to earn the mark${parts[0].pts&&parts[0].pts[0]?`: be more specific about ${pt(sch[parts[0].pts[0]-1])}`:''}.`);
  const missed=(r.missed||[]).filter(x=>!(r.partial||[]).includes(x));
  if(missed.length&&p<1){
   const m=missed.slice(0,q.marks>=8?3:2).map(pt);
   out.push(pick([`What’s holding you back is that you haven’t mentioned ${list(m)}.`,`The main thing missing is ${list(m)}.`,`To get more marks, bring in ${list(m)}.`]));
   if(r.command==='explain'||r.command==='compare')out.push(`A sentence about ${m[0]}, followed by “because…” or “this means…” to show why it matters, would pick up the next mark.`);
  }
  const caps=r.caps||[];
  const C={
   judgement:'You also need a clear conclusion that actually answers the question, not just a summary.',
   onesided:'At the moment it’s quite one-sided. Bring in the other side of the argument, then weigh them up.',
   compare:'The question asks you to compare, but you mostly write about each thing separately. Use words like “whereas” and “similarly” to link them.',
   quotes:'For English, the examiner wants short quotations embedded in your sentences, so add a few.',
   list:'It reads a bit like a list. Turn each point into a full sentence and explain it.',
   short:`It’s quite short for ${q.marks} marks. Aim for about ${TARGET(q)} words.`,
   noeval:'There’s no evaluation yet. Add strengths and limitations backed up with evidence.',
   explain:'You’ve made points but not developed them. Explain why each one matters.'};
  caps.forEach(c=>{if(C[c]&&out.length<5)out.push(C[c])});
  const fl=r.flags||[];
  if(fl.includes('repeat'))out.push('Try not to repeat the same point in different words. Each sentence should add something new.');
  if(fl.includes('contradiction')&&!errs.length)out.push('Part of your answer contradicts another part, so make sure your argument is consistent.');
  if(r.strands&&r.strands.length&&p<1){
   const w=r.strands.slice().sort((a,b)=>a.v-b.v)[0];
   if(w&&w.v<.7)out.push(`Looking at the skills, your ${w.k.toLowerCase()} is the weakest part (${Math.round(w.v*100)}%). ${w.tip}`);
  }
  return out.join(' ');
 }

 function technique(r,q,p){
  if(p>=.8)return '';
  const T={
   state:'For short “state” or “identify” questions, one clear point per mark is enough. You don’t need to explain.',
   describe:'For “outline” or “describe”, give accurate detail for each point, such as key terms, names and figures.',
   explain:'For “explain” questions, every point needs a reason. A good pattern is: point, then “because”, then “this means”.',
   compare:'For “compare” questions, make every sentence talk about both things, not one and then the other.',
   extended:'For longer essays, plan a clear argument, write a paragraph per point with evidence and analysis, and finish with a judgement that answers the question.'};
  return T[r.command]||'';
 }

 function closing(r,q,p){
  if(p>=1)return pick(['Keep answering like that and you’ll be flying. Want another one?','Brilliant. Try a harder one next?','Lovely stuff. Let’s keep the streak going.']);
  const nx=(r.missed||[]).filter(x=>!(r.partial||[]).includes(x))[0]||(r.partial||[])[0];
  if(p>=.5)return pick([`If you rewrite it, start by adding ${pt(nx)||'one more developed point'}. You’ve got this.`,'Have another go with those changes and you’ll be close to full marks.','Fix those bits and this becomes a top answer.']);
  return pick([`Have a look at the model answer, then try again. Start with ${pt(nx)||'the first key point'}.`,'Don’t be put off: read the model answer, then rewrite it in your own words. That’s the fastest way to improve.','Try it again after checking the notes on this topic. I reckon you’ll do a lot better.']);
 }

 function write(r,q,ans){
  q=q||{};const nw=words(ans).length,p=q.marks?r.score/q.marks:0;
  if(nw<3)return 'There isn’t enough here for me to mark yet. Write a full sentence for each mark available, and I’ll go through it with you.';
  if(!r.score&&!(r.credited||[]).length&&!(r.annot||[]).some(a=>a.cls==='part'))
   return `${opening(r,q,0)} I couldn’t find anything in your answer that links to what the mark scheme is looking for. It wants things like ${list((q.scheme||[]).slice(0,2).map(pt))}. ${technique(r,q,0)} Have a look at the model answer and give it another go.`.replace(/\s+/g,' ').trim();
  const paras=[[opening(r,q,p),r.level&&q.marks>=8?`That puts it in ${r.level.replace(/[.]$/,'')}.`:''].filter(Boolean).join(' '),strengths(r,q),gaps(r,q,ans,p),[technique(r,q,p),closing(r,q,p)].filter(Boolean).join(' ')].filter(Boolean);
  return paras.join('\n\n');
 }

 const mark0=M.mark;
 M.mark=function(q,ans,o){const r=mark0.apply(this,arguments);try{r.aiFeedback=write(r,q,ans)}catch(e){}return r};
 M.writeFeedback=write;
 if(M.ui&&M.ui.html){
  const html0=M.ui.html;const E=s=>String(s==null?'':s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'})[c]);
  M.ui.html=function(r,q,ring){const h=html0.apply(this,arguments);if(!r||!r.aiFeedback)return h;
   const box=`<div class="mk-ai"><p class="mk-h">🗣️ Big John’s feedback</p>${r.aiFeedback.split(/\n{2,}/).map(x=>`<p>${E(x)}</p>`).join('')}</div>`;
   const i=h.indexOf('</div>');return i>=0?h.slice(0,i+6)+box+h.slice(i+6):box+h};
 }
 if(typeof document!=='undefined'&&!document.getElementById('mk-ai-css')){const st=document.createElement('style');st.id='mk-ai-css';st.textContent='.mk-ai{margin:10px 0 12px;padding:12px 14px;border-radius:12px;background:color-mix(in srgb,currentColor 6%,transparent);border-left:4px solid #d4243b}.mk-ai p{margin:.4em 0;line-height:1.5}.mk-ai .mk-h{margin-top:0;font-weight:700}';(document.head||document.documentElement).appendChild(st)}
 M.__bjfb=1;
 if(typeof module!=='undefined'&&module.exports)module.exports=write;
})();

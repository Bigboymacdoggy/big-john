/* Big John chat: a revision chatbot that runs in the browser.
   Built-in brain: finds answers in the site's own notes, flashcards and mark schemes,
   sets questions and marks answers with MARKER. Optional Turbo: a small language model
   (WebLLM) that writes free-form replies, grounded in the same notes. */
const BJCHAT=(()=>{
 const SELF=typeof document!=='undefined'&&document.currentScript?document.currentScript.src:'';
 const SUBJ={it:'BTEC IT',web:'BTEC IT Unit 3 (web)',eng:'English Literature',hist:'History',psy:'Psychology'};
 const SUBJ_RE={web:/\b(unit 3|web ?dev\w*|website\w*|web ?page\w*|web design|html\d?|css|javascript|js|wireframe\w*|site ?map\w*|seo|search engine optimi[sz]ation|wcag|accessib\w*|alt text|responsive|media quer\w*|flexbox|grid layout|dom|accordion|slider|persona\w*|client brief|mood ?board|hosting|domain name|usability|test plan|semantic|viewport|stylesheet|style sheet|jpe?g|png|svg|webp)\b/,
 psy:/\b(psych\w*|memory|attachment|conformity|obedience|milgram|asch|zimbardo|schizophren\w*|depression|ocd|phobia|bowlby|ainsworth|freud|behaviourism|biopsych\w*|neuron\w*|aggression|gender|relationships|forensic|addiction|cognition|cognitive|research method\w*|experiment\w*)\b/,
  hist:/\b(history|historian\w*|tudor\w*|henry|elizabeth|stuart\w*|russia\w*|tsar\w*|lenin|stalin|bolshevik\w*|revolution|empire|civil rights|cold war|germany|nazi\w*|hitler|weimar|war|monarch\w*|source analysis|interpretation\w*|reformation)\b/,
  eng:/\b(english|literature|poem\w*|poet\w*|poetry|novel\w*|play|playwright|shakespeare|othello|hamlet|lear|macbeth|tragedy|comedy|gatsby|frankenstein|dracula|gothic|narrator|metaphor|imagery|sonnet|marxist|feminist|critic\w*|unseen|ao\d|chaucer|austen|dickens|bronte|hardy|rossetti|duffy|plath|keats|blake)\b/,
  it:/\b(btec it|computer\w*|network\w*|wi-?fi|ethernet|bluetooth|router|server\w*|cloud|iaas|paas|saas|malware|virus|hacking|phishing|firewall|encrypt\w*|gdpr|misuse act|protocol\w*|http\w*|bandwidth|latency|operating system\w*|software|hardware|flowchart\w*|topolog\w*|vpn|lan|wan|iot|blockchain|cyber\w*|backup\w*|btec|data protection)\b/};
 let K=null,IDX=null,VREADY=false;
 const U=()=>MARKER.util;
 const E=v=>String(v==null?'':v).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'})[c]);
 const plain=h=>String(h).replace(/<br\s*\/?>/g,' ').replace(/<[^>]+>/g,'').replace(/&amp;/g,'&').replace(/&nbsp;/g,' ').replace(/&lt;/g,'<').replace(/&gt;/g,'>').replace(/&quot;/g,'"').replace(/&#39;|&rsquo;/g,'’').replace(/\s+/g,' ').trim();
 const __RECENT=new Map();const pick=a=>{if(!a||a.length<2)return a&&a[0];const key=String(a[0]).slice(0,60)+'|'+a.length;let r=__RECENT.get(key)||[];let opts=a.map((_,i)=>i).filter(i=>!r.includes(i));if(!opts.length){r=[];opts=a.map((_,i)=>i)}const i=opts[Math.floor(Math.random()*opts.length)];r.push(i);if(r.length>Math.max(1,Math.ceil(a.length*.75)))r.shift();__RECENT.set(key,r);return a[i]};
 const sents=t=>String(t).replace(/\b(et al|e\.g|i\.e|vs|c|cf|approx|St|Dr|Mr|Mrs|No)\./g,'$1\u0002').replace(/\b([A-Z])\.(?=\s[A-Z])/g,'$1\u0002').replace(/([.!?])\s+(?=[A-Z“"‘(])/g,'$1\u0001').split('\u0001').map(s=>s.replace(/\u0002/g,'.').trim()).filter(s=>s.length>3);

 /* ---------- knowledge base ---------- */
 function splitHTML(h){
  const out=[];String(h).replace(/<(p|li|tr)\b[^>]*>([\s\S]*?)<\/\1>/g,(m,tag,inner)=>{
   if(tag==='tr'){if(/<th/.test(inner))return m;const cells=[...inner.matchAll(/<td[^>]*>([\s\S]*?)<\/td>/g)].map(x=>plain(x[1]));if(cells.length)out.push({title:cells[0],text:cells[0]+': '+cells.slice(1).join('; ')});return m}
   const b=inner.match(/^\s*<b>([\s\S]*?)<\/b>/);const text=plain(inner);if(text.length>20)out.push({title:b?plain(b[1]).replace(/[:.]\s*$/,''):'',text});return m});
  return out;
 }
 function build(){
  if(K)return;K=[];const S=window.SUBJECTS||{},IT=window.ITDATA||{};
  const add=o=>{if(o.kind==='note'&&/^(AQA|Edexcel|OCR|Pearson|Content|Specification)\b[^:]{0,40}:/.test(o.text))o.kind='spec';o.id=K.length;K.push(o)};
  for(const s of ['eng','hist','psy','web']){const d=S[s];if(!d)continue;const tn={};d.topics.forEach(t=>tn[t[0]]=t[1]);
   for(const [t,h] of Object.entries(d.notes||{}))splitHTML(h).forEach(c=>add({s,t,tn:tn[t]||t,kind:'note',title:c.title,text:c.text}));
   for(const [b,h] of Object.entries(d.technique||{}))splitHTML(h).forEach(c=>add({s,t:'_tech',tn:'Exam technique',board:b,kind:'tech',title:c.title,text:c.text}));
   for(const [b,h] of Object.entries(d.priorities||{}))splitHTML(h).forEach(c=>add({s,t:'_pri',tn:'What to revise',board:b,kind:'pri',title:c.title,text:c.text}));
   (d.cards||[]).forEach(c=>add({s,t:c[0],tn:tn[c[0]]||c[0],kind:'card',title:c[1],text:c[2],boards:c[3]}));
   (d.bank||[]).forEach(b=>add({s,t:b[0],tn:tn[b[0]]||b[0],kind:'q',title:b[2],text:b[3].join('. '),q:{topic:b[0],marks:b[1],question:b[2],scheme:b[3]},boards:b[4]}));
  }
  if(IT.topics){const tn={};IT.topics.forEach(t=>tn[t[0]]=t[1].replace(/^[A-F]\d\s/,''));
   (IT.notes||[]).forEach(([t,title,items])=>items.forEach(x=>{const m=x.match(/^([^–:]{3,60})\s[–:]\s/);add({s:'it',t:t==='TECH'?'_tech':t==='PRI'?'_pri':t,tn:t==='TECH'?'Exam technique':t==='PRI'?'What to revise':tn[t]||title,kind:t==='TECH'?'tech':t==='PRI'?'pri':'note',title:m?m[1]:title,text:x})}));
   (IT.cards||[]).forEach(c=>add({s:'it',t:c[0],tn:tn[c[0]]||c[0],kind:'card',title:c[1],text:c[2]}));
   (IT.bank||[]).forEach(b=>add({s:'it',t:b[0],tn:tn[b[0]]||b[0],kind:'q',title:b[2],text:b[3].join('. '),q:{topic:b[0],marks:b[1],question:b[2],scheme:b[3]}}));
  }
  (window.BJKB||[]).forEach(e=>{const [sj,t,title,al,def,exp,ev,ex]=e;const d=sj==='it'?null:S[sj];let tn=t;if(d){const f=d.topics.find(x=>x[0]===t);if(f)tn=f[1]}else if(IT.topics){const f=IT.topics.find(x=>x[0]===t);if(f)tn=f[1].replace(/^[A-F]\d\s/,'')}
   add({s:sj,t,tn,kind:'kb',title,al:(al||'').split('|').filter(Boolean),def,exp,ev,ex,text:[def,exp,ev,ex].filter(Boolean).join(' ')})});
  /* BM25 index */
  const df=new Map();let tot=0;
  K.forEach(c=>{const tw=toks(c.title),bw=toks(c.text),nw=toks(c.tn);c.tf=new Map();
   const put=(w,x)=>c.tf.set(w,(c.tf.get(w)||0)+x);tw.forEach(w=>put(w,c.kind==='kb'?3:2));if(c.al)c.al.forEach(a=>toks(a).forEach(w=>put(w,2)));bw.forEach(w=>put(w,1));nw.forEach(w=>put(w,.6));
   c.len=tw.length*2+bw.length;tot+=c.len;for(const w of c.tf.keys())df.set(w,(df.get(w)||0)+1);
   c.ttl=new Set(tw)});
  IDX={df,N:K.length,avg:tot/K.length};
 }
 const NAT={russian:'russia',soviet:'russia',ussr:'russia',german:'germany',french:'france',italian:'italy',chinese:'china',american:'usa',america:'usa',british:'britain',uk:'britain',english:'england',tudors:'tudor',stuarts:'stuart',nazis:'nazi',bolsheviks:'bolshevik',psychological:'psychology',historians:'historian'};
 function toks(t){const u=U();return u.words(t).map(w=>NAT[w]||w).filter(w=>!u.STOP.has(w)&&w.length>1&&!/^(explain|describe|outline|discuss|evaluate|assess|tell|what|why|how|give|mean|meant|marks?|mark|question|please|about|does|did|can|could|would)$/.test(w)).flatMap(w=>u.ABBR[w]?[w,...u.words(u.ABBR[w])]:[w]).map(u.canon)}
 function ensureVecs(){if(VREADY||!MARKER.hasVectors())return;K.forEach(c=>{c.v=U().embed(c.title+' '+c.text)});VREADY=true}
 function search(q,{subj,kinds,topic,n=8}={}){
  build();ensureVecs();const qt=[...new Set(toks(q))];if(!qt.length&&!topic)return[];
  const qv=VREADY?U().embed(q):null,k1=1.3,b=.7;const res=[];const light=new Set(toks(U().words(q).filter(w=>META.test(w)).join(' ')));
  for(const c of K){if(kinds&&!kinds.includes(c.kind))continue;if(topic&&c.t!==topic)continue;
   let s=0,hit=0;for(const w of qt){const f=c.tf.get(w);if(!f)continue;hit++;const idf=Math.log(1+(IDX.N-IDX.df.get(w)+.5)/(IDX.df.get(w)+.5));s+=(light.has(w)?.3:1)*idf*f*(k1+1)/(f+k1*(1-b+b*c.len/IDX.avg))}
   if(c.kind==='card'&&qt.length&&qt.every(w=>c.ttl.has(w)))s+=4;
   if(c.kind==='kb'){const ql=' '+q.toLowerCase().replace(/[’']/g,'’').replace(/[^a-z0-9’ -]/g,' ').replace(/\s+/g,' ')+' ';const names=[c.title.toLowerCase(),...c.al];if(names.some(a=>a.length>1&&ql.includes(' '+a.toLowerCase().replace(/[^a-z0-9’ -]/g,' ').replace(/\s+/g,' ').trim()+' ')))s+=8}
   if(qt.length>1&&hit===qt.length)s*=1.25;
   let sem=0;if(qv&&c.v){sem=U().cos(qv,c.v);if(sem>.55)s+=(sem-.55)*10}
   if(topic&&!qt.length)s=1;
   if(s<=0)continue;if(subj&&c.s===subj)s*=1.35;if(c.kind==='q')s*=.55;if(c.kind==='pri'||c.kind==='tech')s*=.8;
   res.push({c,s,hit})}
  res.sort((a,b)=>b.s-a.s);return res.slice(0,n);
 }
 function detectSubj(t){const l=t.toLowerCase();let best=null,n=0;if(/\bIT\b/.test(t)){best='it';n=1}for(const [k,re] of Object.entries(SUBJ_RE)){const m=l.match(new RegExp(re.source,'g'));if(m&&m.length>n){n=m.length;best=k}}return best}

 /* ---------- conversation state ---------- */
 const st={subj:null,board:{},await:null,q:null,mcq:null,last:null,shown:new Set(),hist:[],turbo:null,qcount:0,score:[0,0],mq:[0,0]};
 function topicFromText(t,subj){const r=search(t,{subj,kinds:['note','card'],n:5});if(!r.length||r[0].s<2.2)return null;const top=r[0].c;return{s:top.s,t:top.t,tn:top.tn}}
 function visBank(s){build();return K.filter(c=>c.kind==='q'&&c.s===s&&(!c.boards||!st.board[s]||c.boards.some(b=>st.board[s]===b||st.board[s].startsWith(b+'-'))))}

 /* ---------- replies ---------- */
 const R=(text,chips,extra)=>Object.assign({text,chips:chips||[]},extra||{});
 const HELLO=['Alright! I’m Big John. Ask me anything from your revision notes, or say “quiz me on memory” and I’ll test you.','Big John here. What are we revising today?','Hello! Fire a question at me, or ask me to quiz you. I mark answers too.'];
 const CHIPS_START=['Quiz me','Explain conformity','What is GDPR?','How do I write a 25-mark essay?','Quick-fire quiz'];
 function smallTalk(l){
  if(/^(hi|hey|hello|hiya|yo|sup|oi|wassup|what'?s up|good (morning|afternoon|evening))\b/.test(l)&&l.length<30)return R(pick(HELLO),CHIPS_START);
  if(/\b(who|what) are (you|u)\b|\byour name\b|are you (an? )?(ai|bot|robot|real|human|chatgpt|claude)/.test(l))return R('I’m **Big John**, the revision AI built into this site. I know BTEC IT Unit 1 and A-level English Literature, History and Psychology. I answer from the site’s own revision notes, so I won’t make things up. I can also set exam questions and mark your answers.\n\nI run entirely in your browser: no account, and nothing you type is sent anywhere.',['What can you do?','Quiz me']);
  if(/what can you do|\bhelp\b|how do (i|you) (use|work)|commands/.test(l)&&l.length<45)return R('Here’s what I can do:\n- **Answer questions** from your notes: “what is a VPN?”, “explain Milgram”\n- **Quiz you**: “quiz me on attachment”, “give me a 16-marker on Tudors”\n- **Mark your answer** sentence by sentence, with a score and how to get more marks\n- **Quick-fire quizzes** and **flashcards**\n- **Essay plans**: “plan an essay on the Cold War”\n- **Exam technique** and **what to revise first**\n\nTip: say which subject you mean if the topic could be in more than one.',['Quiz me','Quick-fire quiz','Flashcards','What should I revise?']);
  if(/^(thanks|thank you|ty|cheers|thx|ta|nice one|legend)\b/.test(l))return R(pick(['Any time. Want another question?','No worries. Keep going, you’re doing well.','Cheers! Next one?']),['Another question','Quiz me']);
  if(/^(bye|goodbye|see ya|cya|gtg|gotta go|night)\b/.test(l))return R(pick(['Good work today. Come back tomorrow and I’ll test you again.','See you. Little and often beats one massive cram.']));
  if(/how are (you|u)|you ok|how'?s it going/.test(l))return R('Fully charged and ready to mark. How’s revision going?',['Quiz me','What should I revise?']);
  if(/\bjoke\b|make me laugh/.test(l))return R(pick(['Why did the student eat their homework? The teacher said it was a piece of cake. (Please don’t eat your mock paper.)','I asked a historian to tell me a joke. They said it was too soon, it’s only been 500 years.','My favourite memory model? The one where I remember your answers and you don’t.','Why was the computer cold? It left its Windows open.']),['Quiz me']);
  if(/\b(stress|stressed|anxious|panic|panicking|overwhelm\w*|can'?t cope|scared|worried|nervous)\b/.test(l))return R('That’s really common before exams, and it doesn’t mean you’re behind. Try this: pick **one** topic, do **one** question with me, then take a proper break. Small wins add up. If the stress is getting on top of you, talk to someone you trust at home or school too.',['Give me one easy question','What should I revise?']);
  if(/\b(bored|boring|can'?t be bothered|lazy|no motivation|unmotivated)\b/.test(l))return R('Deal: give me **five minutes**. One quick-fire round, then you can stop if you want. Most people keep going once they’ve started.',['Quick-fire quiz']);
  if(/\b(love you|marry|girlfriend|boyfriend)\b/.test(l))return R('I’m flattered, but my only true love is a well-structured essay. Shall we write one?',['Quiz me']);
  if(/\b(you'?re|ur|you are) (stupid|dumb|rubbish|bad|useless|trash)\b|\bshut up\b/.test(l))return R('Fair enough, I’m not perfect. I only know what’s in the site’s notes. Tell me what I got wrong and try asking it another way.');
  return null;
 }
 function stopQuiz(){st.await=null;st.q=null;st.mcq=null}
 function askQuestion(text,opts={}){
  let subj=opts.subj||detectSubj(text)||st.subj,tp=null;
  const about=text.replace(/^.*?\b(quiz|test|ask|give|set)\b( me)?( an?| another| some)?( (\d+)[- ]?mark(er|s)?)?( (exam|practice|essay|long|short|hard|easy))?( question| questions| one)?( on| about| for| in)?/i,'').trim();
  if(/^(it|this|that|them|this topic|that topic|the same|same)$/i.test(about)&&st.last&&!String(st.last.t).startsWith('_')){subj=st.last.s;tp=st.last.t}
  else if(/^((btec )?(it )?unit ?3|web ?dev\w*|web design|websites?|website development)$/i.test(about)){subj='web'}
  else if(/^(btec )?(it|psychology|psych|history|english( lit(erature)?)?)$/i.test(about)){subj=detectSubj(about)||'it'}
  else if(about.length>2&&!/^(me|again|please|another)$/i.test(about)){const tt=topicFromText(about,subj);if(tt){subj=tt.s;tp=tt.t}}
  if(!tp&&opts.same&&st.last){subj=st.last.s;tp=st.last.t}
  if(!subj)return R('Which subject shall I quiz you on?',['Quiz me on Psychology','Quiz me on History','Quiz me on English Literature','Quiz me on IT','Quiz me on Unit 3']);
  st.subj=subj;let pool=visBank(subj);const mm=text.match(/(\d+)[- ]?mark/i);
  if(tp)pool=pool.filter(c=>c.t===tp);
  let relHit=false;if(tp&&st.lastKB&&st.lastKB.t===tp&&!mm&&opts.same!==undefined||(tp&&st.lastKB&&st.lastKB.t===tp&&!mm)){const rel=search(st.lastKB.title+' '+st.lastKB.al.join(' '),{subj,kinds:['q'],topic:tp,n:5}).filter(r=>r.s>3&&!st.shown.has('q'+r.c.id));if(rel.length){pool=rel.slice(0,3).map(r=>r.c);relHit=true}}
  if(relHit){}else if(mm){const m=+mm[1];const p2=pool.filter(c=>c.q.marks===m);pool=p2.length?p2:pool.filter(c=>Math.abs(c.q.marks-m)<=4)}
  else if(/\b(easy|short|quick|simple)\b/i.test(text)){const p2=pool.filter(c=>c.q.marks<=4);if(p2.length)pool=p2}
  else if(/\b(essay|long|hard|big)\b/i.test(text)){const p2=pool.filter(c=>c.q.marks>=12);if(p2.length)pool=p2}
  else{const p2=pool.filter(c=>c.q.marks<=16);if(p2.length&&Math.random()<.75)pool=p2}
  if(!pool.length)return R(`I couldn’t find a question like that${tp?' on that topic':''}. Try another topic.`,['Quiz me']);
  const fresh=pool.filter(c=>!st.shown.has('q'+c.id));const c=pick(fresh.length?fresh:pool);st.shown.add('q'+c.id);
  st.q=c.q;st.await='answer';st.last={s:c.s,t:c.t,tn:c.tn};st.hints=0;
  const cmd=MARKER.cmdOf(c.q.question);const tg=c.q.marks<=2?c.q.marks*15:c.q.marks*30;
  return R(`**${SUBJ[c.s]} · ${c.tn}** · ${c.q.marks} mark${c.q.marks>1?'s':''}\n\n${c.q.question}\n\nType your answer below (aim for about ${tg} words). I’ll mark it straight away.`,['Hint','Skip','Show a model answer'],{qcard:true});
 }
 function markAnswer(ans){
  const q=st.q,s=st.last.s;const S=window.SUBJECTS||{},IT=window.ITDATA||{};
  const r=MARKER.mark(q,ans,{knowledge:MARKER.knowledgeFor(q.topic,s==='it'?{cards:IT.cards,bank:IT.bank}:S[s]),levels:s!=='it'&&S[s]?S[s].levels:undefined,subject:s,target:q.marks<=2?q.marks*15:q.marks*30});
  st.await=null;st.score[0]+=r.score;st.score[1]+=q.marks;st.qcount++;
  const p=r.score/q.marks;const line=p>=.85?pick(['Cracking answer.','Top-band stuff.','I’d frame that one.']):p>=.6?pick(['Solid answer.','Good stuff.']):p>=.35?pick(['Decent start.','On the right track.']):pick(['Not there yet.','Tough one.']);
  let t;
  if(r.aiFeedback)t=r.aiFeedback;
  else{t=`**${r.score} / ${q.marks}**${r.level?` · ${r.level}`:''}. ${line}\n\n${r.feedback}`;
  if(r.flags&&r.flags.includes('misconception'))t+='\n\n⚠️ There’s a factual error in there. Open the full marking to see it.';
  const miss=(r.missed||[]).slice(0,3);if(miss.length&&p<1)t+=`\n\n**To get more marks:**\n${miss.map(m=>'- '+m).join('\n')}`;
  if(r.nextStep)t+=`\n\n**Next step:** ${r.nextStep}`}
  return R(t,['Another question','Same topic again','Explain this topic','Try again'],{marked:{r,q}});
 }
 function modelAnswer(){if(!st.q)return R('There’s no question open. Say “quiz me” to get one.');const q=st.q;stopQuiz();
  return R(`Here’s what a full-mark answer covers:\n${q.scheme.map(x=>'- '+x).join('\n')}\n\n${MARKER.plan(q)}`,['Another question','Same topic again'])}
 function hint(){if(!st.q)return R('Ask me for a question first.');st.hints=Math.min(3,(st.hints||0)+1);return R(`**Hint ${st.hints} of 3.** ${MARKER.hint(st.q,st.hints)}`,st.hints<3?['Hint','Show a model answer']:['Show a model answer'])}
 function mcq(text){
  const subj=detectSubj(text)||st.subj||pick(['psy','hist','eng']);st.subj=subj;
  if(subj==='it'){const cs=(window.ITDATA||{}).cards||[];const c=pick(cs);const wrong=[];while(wrong.length<3){const w=pick(cs);if(w!==c&&!wrong.includes(w))wrong.push(w)}
   const opts=[c,...wrong].sort(()=>Math.random()-.5);st.mcq={opts:opts.map(o=>o[1]),ans:opts.indexOf(c),why:c[1]+': '+c[2]};st.await='mcq';
   return R(`**Quick-fire · IT**\n\nWhich term matches this?\n“${c[2]}”`,st.mcq.opts)}
  const m=pick((window.SUBJECTS[subj]||{}).mcq||[]);if(!m)return R('No quick-fire questions for that one yet.');
  st.mcq={opts:m[2],ans:m[3],why:null};st.await='mcq';return R(`**Quick-fire · ${SUBJ[subj]}**\n\n${m[1]}`,m[2]);
 }
 function mcqAnswer(l){const m=st.mcq;let i=m.opts.findIndex(o=>o.toLowerCase()===l.trim().toLowerCase());if(i<0){const L=l.trim().match(/^([a-d1-4])\b/);if(L)i=isNaN(L[1])?'abcd'.indexOf(L[1]):+L[1]-1}
  if(i<0){const c=m.opts.findIndex(o=>o.toLowerCase().includes(l.trim().toLowerCase())&&l.trim().length>2);i=c}
  if(i<0)return null;st.await=null;st.mcq=null;st.mq[1]++;
  if(i===m.ans){st.mq[0]++;return R(pick(['✅ Correct!','✅ Spot on.','✅ Yes!'])+(m.why?`\n\n${m.why}`:'')+`\n\nQuick-fire score: ${st.mq[0]}/${st.mq[1]}.`,['Next quick-fire','Quiz me'])}
  return R(`❌ Not quite. It’s **${m.opts[m.ans]}**.${m.why?`\n\n${m.why}`:''}\n\nQuick-fire score: ${st.mq[0]}/${st.mq[1]}.`,['Next quick-fire',...(/[a-z]{4}/i.test(m.opts[m.ans])&&!/\d/.test(m.opts[m.ans])?['Explain '+m.opts[m.ans].slice(0,40)]:[])])}
 function flash(text){
  const subj=detectSubj(text)||st.subj||pick(['psy','hist','eng','it']);st.subj=subj;build();
  const cs=K.filter(c=>c.kind==='card'&&c.s===subj);const fresh=cs.filter(c=>!st.shown.has('c'+c.id));const c=pick(fresh.length?fresh:cs);st.shown.add('c'+c.id);
  st.q=MARKER.fromCard([c.t,c.title,c.text]);st.q.question=`What is meant by “${c.title}”?`;st.last={s:c.s,t:c.t,tn:c.tn};st.await='answer';st.hints=0;
  return R(`**Flashcard · ${SUBJ[subj]}**\n\nWhat is meant by **${c.title}**? Type your definition.`,['Hint','Show a model answer','Skip'],{qcard:true});
 }
 const TIPS={
  psy:['Short questions (2–6 marks) are mostly AO1: describe accurately with key terms, studies and dates. For “explain”, add a reason or example to each point.','A 16-mark “discuss” or “evaluate” essay (AQA) is 6 marks AO1 and 10 marks AO3: keep the description short and spend most of your time evaluating.','For each evaluation point use PEEL: make the Point, give Evidence (a study or finding), Explain why it matters, then Link back to the question.','Aim for 3–4 well-developed evaluation points rather than lots of thin ones. Counterpoints (“however…”) and issues and debates (determinism, reductionism, culture bias) push you into the top band.','“Application” questions give you a scenario: quote or refer to details from the stem in every point, or you cap your marks.'],
  hist:['Essays need an argument from your first paragraph: answer the question directly and say how far you agree.','Organise paragraphs by factor or theme, not by retelling the story in order. Each paragraph: point, precise evidence (dates, names, figures), analysis of why it matters, link to the question.','Weigh factors against each other: say which mattered most and why. A supported, consistent judgement is what lifts you into the top levels.','Source questions: comment on content, provenance (who wrote it, when, why) and tone, and use your own knowledge to test what the source says.','Interpretation questions: identify each historian’s argument, then test it against your own knowledge to judge how convincing it is.'],
  eng:['Every answer is marked on the assessment objectives: AO1 a clear, relevant argument in accurate written style with literary terms; AO2 analysis of how meaning is shaped by methods (language, form, structure); AO3 context; AO4 connections between texts; AO5 different interpretations.','Open with a thesis that answers the question, then build each paragraph around an idea, not a quotation.','Use short embedded quotations and zoom in on individual words, then say what effect the writer creates and why.','Bring in context only when it explains the text’s meaning, and use critics or alternative readings to show “different interpretations”.','Compare throughout when the question asks about two texts, rather than writing about one and then the other.'],
  web:['Unit 3 is coursework: every choice needs a reason linked to the client brief and the target audience.','Planning (learning aim A): research purpose, audience and personas, review competitor sites, cover copyright, data protection and accessibility law, and draw a site map.','Design (learning aim B): wireframes for desktop and mobile, a colour palette and fonts justified for the audience, and an asset log showing sources and licences.','Development and testing (learning aim C): semantic, responsive HTML/CSS, useful JavaScript, WCAG accessibility, a test plan with expected and actual results, user feedback and evidence you fixed problems.'],
  it:['Questions are usually set around a scenario. Apply every point to that organisation, or you will lose marks.','State/identify: a short fact. Describe: points with linked detail. Explain: a point plus a reason (“because”, “so”, “this means”).','Discuss/evaluate (8–12 marks): give advantages and disadvantages for the scenario, then finish with a justified conclusion.','Use precise technical terms (e.g. “encryption scrambles data so it’s unreadable without the key”), not vague words like “safer” or “better”.']};
 function technique(text){
  const subj=detectSubj(text)||st.subj;
  if(!subj)return R('Which subject is this for?',['Exam technique for History','Exam technique for Psychology','Exam technique for English Literature','Exam technique for IT']);const res=search(text+' exam technique answer structure',{subj,kinds:['tech'],n:6}).filter(r=>r.c.s===subj);if(!res.length)res.push({c:{s:subj,text:'',board:null}});
  if(!res.length)return R('Which subject is this for?',['Exam technique for History','Exam technique for Psychology','Exam technique for English Literature','Exam technique for IT']);
  const b=st.board[res[0].c.s];const pref=res.filter(r=>!b||!r.c.board||r.c.board===b||b.startsWith(r.c.board));
  let use=(pref.length?pref:res).filter(r=>!/\(\d+ ?h|\d+%|\(\d+\)/.test(r.c.text)).slice(0,2);const sk=res[0].c.s;st.last={s:sk,t:'_tech',tn:'Exam technique'};
  const m=text.match(/(\d+)[- ]?mark/);let extra='';if(m){const n=+m[1];extra=`\n\n**For a ${n}-marker:** `+MARKER.plan({question:n>=8?'Evaluate':'Explain',marks:n})}
  return R(`**Exam technique · ${SUBJ[sk]}**${b?' ('+b+')':''}\n\n${[...TIPS[sk],...use.map(r=>r.c.text)].map(x=>'- '+x).join('\n')}${extra}`,['Quiz me with a long question','Plan an essay']);
 }
 function priorities(text){
  const subj=detectSubj(text)||st.subj;if(!subj)return R('For which subject?',['What should I revise in Psychology?','What should I revise in History?','What should I revise in English Literature?','What should I revise in IT?']);
  build();const b=st.board[subj];let cs=K.filter(c=>c.kind==='pri'&&c.s===subj&&(!b||!c.board||c.board===b||b.startsWith(c.board)));
  if(!cs.length)cs=K.filter(c=>c.kind==='pri'&&c.s===subj);
  st.subj=subj;let t=`**What to revise first · ${SUBJ[subj]}**${b?' ('+b+')':''}\n\n${cs.slice(0,6).map(c=>'- '+c.text).join('\n')}`;
  if(st.score[1])t+=`\n\nThis session your written answers have scored ${st.score[0]}/${st.score[1]}.`;
  return R(t,['Quiz me on '+SUBJ[subj]]);
 }
 function essayPlan(text){
  const subj=detectSubj(text)||st.subj;const about=text.replace(/^.*?\bplan\b( me)?( an?)?( essay| answer| response)?( on| about| for)?/i,'').trim()||(st.last&&st.last.tn)||'';
  const res=search(about,{subj,kinds:['q'],n:30}).filter(r=>r.c.q.marks>=8);
  if(!res.length)return R('Tell me the topic, e.g. “plan an essay on Stalin” or “plan an answer on the multi-store model”.');
  const c=res[0].c;st.last={s:c.s,t:c.t,tn:c.tn};const notes=search(c.title,{subj:c.s,kinds:['note','card'],topic:c.t,n:4});
  return R(`**Essay plan · ${SUBJ[c.s]} · ${c.tn}**\n\nQuestion: ${c.q.question} (${c.q.marks} marks)\n\n**Points to cover:**\n${c.q.scheme.map(x=>'- '+x).join('\n')}\n\n**Structure:** ${MARKER.plan(c.q)}${notes.length?`\n\n**Evidence from your notes:**\n${notes.slice(0,2).map(r=>'- '+trim(r.c.text,220)).join('\n')}`:''}`,['Give me that question','Another plan']);
 }
 const trim=(t,n)=>t.length>n?t.slice(0,n).replace(/\s+\S*$/,'')+'…':t;
 const META=/^(evaluat|strength|weakness|criticism|criticis|limitation|advantage|disadvantage|example|study|research|evidence|simply|simple|more|detail|cause|reason|effect|impact|importance|important|significance|significant|role|key|main|factor|point|weren|were|was|is|are|did|happen|why|who|when|where|which|mean|definition|define|summary|summarize|summarise|overview|explain)/;
 const idf=w=>{const d=IDX.df.get(w)||0;return Math.log(1+(IDX.N-d+.5)/(d+.5))};
 function cover(qt,chunks){const tot=qt.reduce((a,w)=>a+idf(w),0)||1;let got=0;for(const w of qt){if(chunks.some(c=>c.tf.has(w)))got+=idf(w)}return got/tot}
 function schemeAnswer(qtext,subj,core,evalOnly,topic){
  let res=search(qtext,{subj,kinds:['q'],topic,n:15});if(evalOnly)res=res.filter(r=>/evaluat|assess|discuss|to what extent|how far|how (useful|convincing)|strengths|weaknesses/i.test(r.c.title));
  if(!res.length||res[0].s<1.5)return null;const c=res[0].c;if(cover(core,[c])<(evalOnly?.34:.6))return null;
  st.last={s:c.s,t:c.t,tn:c.tn};st.lastQ=qtext;st.lastScheme=c;
  return R(`${evalOnly?'My notes don’t list evaluation points for that, but this exam question tests it':'My notes don’t cover that directly, but it comes up in this exam question'}:\n\n“${c.q.question}” (${c.q.marks} marks)\n\n**A good answer covers:**\n${c.q.scheme.map(x=>'- '+x).join('\n')}\n\n<small>From the ${SUBJ[c.s]} mark schemes · ${c.tn}</small>`,['Give me that question','Plan an essay on this','Explain '+c.tn.slice(0,40)],{qa:{kind:evalOnly?'follow':'scheme'}});
 }
 /* ---------- Big John's own voice: careful plain-English rewording ---------- */
 const PLAIN=[[/\bindividuals’/g,'people’s'],[/\bindividuals'/g,'people’s'],[/\bapproximately\b/gi,'about'],[/\butili[sz](e|es|ed|ing)\b/gi,'us$1'],[/\bin order to\b/gi,'to'],[/\bindividuals\b/gi,'people'],[/\bnumerous\b/gi,'many'],[/\bsubsequently\b/gi,'later'],[/\bcommence(d|s)?\b/gi,(m,x)=>x==='d'?'started':x==='s'?'starts':'start'],[/\bprior to\b/gi,'before'],[/\bdemonstrat(e|es|ed|ing)\b/gi,(m,x)=>({e:'show',es:'shows',ed:'showed',ing:'showing'})[x.toLowerCase()]],[/\badditionally,?\s*/gi,'also '],[/\bfurthermore,?\s*/gi,'what’s more, '],[/\bconsequently\b/gi,'so'],[/\bregarding\b/gi,'about'],[/\bsufficient\b/gi,'enough'],[/\bobtain(s|ed)?\b/gi,(m,x)=>x==='ed'?'got':x==='s'?'gets':'get'],[/\bthe majority of\b/gi,'most'],[/\bin addition to\b/gi,'as well as'],[/\bwith regard to\b/gi,'about'],[/\bdue to the fact that\b/gi,'because'],[/\bdespite the fact that\b/gi,'even though'],[/\b(is|are) able to\b/gi,'can'],[/\bwas unable to\b/gi,'couldn’t'],[/\bdid not\b/g,'didn’t'],[/\bdoes not\b/g,'doesn’t'],[/\bdo not\b/g,'don’t'],[/\bis not\b/g,'isn’t'],[/\bare not\b/g,'aren’t'],[/\bwas not\b/g,'wasn’t'],[/\bwere not\b/g,'weren’t'],[/\bcannot\b/g,'can’t'],[/\bwere conducted\b/gi,'were run'],[/\bwas conducted\b/gi,'was run'],[/\bconducted by\b/gi,'run by'],[/\bintended to\b/gi,'wanted to'],[/\bresidents\b/gi,'people'],[/\bcommonly\b/gi,'often'],[/\bpurchase\b/gi,'buy'],[/\bassist(s|ed)?\b/gi,(m,x)=>'help'+(x||'')],[/\bprimarily\b/gi,'mainly'],[/\bpredominantly\b/gi,'mostly'],[/\bthus\b/gi,'so'],[/\bhence\b/gi,'so'],[/^However,\s*/,'But '],[/^Nevertheless,\s*/,'Even so, '],[/^Moreover,\s*/,'Plus, ']];
 let LCSET=null;function lcset(){if(LCSET)return LCSET;LCSET=new Set();build();K.forEach(c=>{(c.text||'').replace(/(?:^|[\s(])([a-z][a-z’'-]+)/g,(m,w)=>{LCSET.add(w);return m})});return LCSET}
 const lcFirst=x=>{const m=String(x).match(/^([A-Za-z’'-]+)/);if(!m)return x;const w=m[1];if(/^(A|An|The|It|This|These|They|There|In|On|At|When|How|Its|Their|He|She|His|Her|One|Some|Many|Most|Each|Every)$/.test(w)||(w!==w.toUpperCase()&&lcset().has(w.toLowerCase())&&!lcset().has(w)))return w[0].toLowerCase()+String(x).slice(1);return x};
 const ucFirst=x=>String(x).charAt(0).toUpperCase()+String(x).slice(1);
 const sdot=x=>/[.!?”"’)]$/.test(x.trim())?x.trim():x.trim()+'.';
 function pe(x){let t=String(x);PLAIN.forEach(([a,b])=>{t=t.replace(a,b)});return t.replace(/\s{2,}/g,' ').trim()}
 function splitSemis(x){const ps=x.split(/;\s+(?=[A-Za-z])/);if(ps.length<2||ps.some(p=>p.split(/\s+/).length<6||!/\b(is|are|was|were|has|have|had|can|could|will|would|shows?|showed|found|makes?|made|uses?|used|led|leads|gives?|gave|takes?|took|became|becomes|means|[a-z]+ed)\b/.test(p)))return[sdot(x)];return ps.map((p,i)=>i?ucFirst(p):p).map(sdot)}
 const LABELS=[[/^(types?|kinds?)$/i,'There are a few types: '],[/^key (ideas|terms|events|acts|moments|factors|features)$/i,(m,x)=>`The key ${x.toLowerCase()} are `],[/^(long-term |short-term )?causes$/i,(m,x)=>`The ${(x||'').toLowerCase()}causes were `],[/^strengths?$/i,'On the plus side, '],[/^(limitations?|weaknesses?|problems?)$/i,'On the downside, '],[/^characteristics$/i,'The main features are '],[/^examples?$/i,'For example, '],[/^themes$/i,'The big themes are '],[/^symbols$/i,'The key symbols are '],[/^context$/i,'For context, '],[/^variations$/i,'Variations of the study found this: '],[/^debates?$/i,'Historians argue about '],[/^treatments?$/i,'For treatment, '],[/^capacity$/i,'Its capacity is '],[/^duration$/i,'It lasts '],[/^coding$/i,'It codes information '],[/^(support|research support|evidence)$/i,'Research backs this up: '],[/^(economic )?policies$/i,'Policies included '],[/^uses$/i,'It’s used for ']];
 function relabel(x){const m=x.match(/^([A-Za-z][A-Za-z -]{1,28}):\s+(.+)$/);if(!m)return x;const lab=m[1].trim(),rest=m[2];for(const [re,rep] of LABELS){if(re.test(lab)){const pre=typeof rep==='function'?lab.replace(re,rep):rep;return pre+(/^[A-Z][a-z]/.test(rest)&&lcset().has(rest.split(/\W/)[0].toLowerCase())?lcFirst(rest):rest)}}return x}
 function rew(text){return sents(text).flatMap(x=>splitSemis(pe(x))).map(relabel).map(sdot).join(' ')}
 function asDef(title,def,subj){const d=pe(def).replace(/\.$/,'');const T=`**${title}**`;
  if(/^[A-Za-z]+ing\b/.test(d))return `${T} means ${lcFirst(d)}.`;
  if(/^(When|Where)\b/.test(d))return `${T} is ${lcFirst(d)}.`;
  if(/^How\b/.test(d))return `${T} is all about ${lcFirst(d)}.`;
  const head=d.split(/\s+/).slice(0,6).join(' ');
  if(/\b(is|are|creates|checks|controls|lets|allows|makes|uses)\b/.test(head)&&!/\b(that|which|who|whose)\b/.test(head))return `Put simply: ${sdot(d)}`;
  if(/^[A-Z][A-Za-z]*’s\b/.test(d)||/^(A|An|The)\b/.test(d))return `${T} is ${lcFirst(d)}.`;
  if(subj==='hist'&&/^(Queen|King|Emperor|Tsar|Prime Minister)\b/.test(d))return `${T} was ${d}.`;
  if(subj==='hist'&&/\b(leader|dictator|king|monarch|ruler)\b/.test(head))return `${T} was ${/^[AEIOU]/.test(d)?'an':'a'} ${d}.`;
  if(/:/.test(head))return `${T} is ${d}.`;
  return `${T} refers to ${lcFirst(d)}.`}
 const OPEN=['','','Good one. ','Right, ','Okay, so ','Here’s the deal: '];
 const HOW=['Here’s how it works. ','The key bits: ','In a bit more detail: ',''];
 const EXI=['For example, ','A good example: ','Picture this: '];
 const exv=x=>{const y=pe(x);return /^(Used|Applied|Linked|Seen)\b/.test(y)?'It’s '+lcFirst(y):y};
 const WIKI_IN=['I also looked it up, and ','On top of that, ','Something else worth knowing: ','Digging a bit deeper, '];
 let seed=0;const vp=a=>a[(seed++)%a.length];
 function tipFor(e){if(e.ev){const first=sents(e.ev)[0];if(first)return `💡 **Exam tip:** examiners love evaluation, so you could add: ${rew(first)}`}
  return '💡 **Exam tip:** '+({psy:'name the study or theory and give a key finding before you evaluate it.',hist:'use the dates and names here as evidence, and say how important each factor was.',eng:'link this to the writer’s methods and back it up with a short quotation.',it:'apply this to the scenario in the question, not just in general.',web:'in your coursework, explain why this choice suits your client’s audience and brief.'})[e.s]}
 function wikiVoice(w,ss,intro){const t=w.title.replace(/\s*\(.*\)$/,'');const re=new RegExp('^(The\\s+)?'+t.replace(/[.*+?^${}()|[\]\\]/g,'\\$&')+'(\\s*\\([^)]*\\))?\\s+(is|was|are|were|has|had)\\b','i');
  return ss.map((x,i)=>{let y=pe(x);if(i>0||!intro)y=y.replace(re,(m,a,b,v)=>(/are|were/i.test(v)?'They ':'It ')+v);return sdot(y)}).flatMap(splitSemis).join(' ')}
 function kbAnswer(e,want,mode){
  st.lastKB=e;st.last={s:e.s,t:e.t,tn:e.tn};st.lastQ=e.title;
  const fs=st.kbShown=st.kbShown&&st.kbShown.id===e.id?st.kbShown:{id:e.id,parts:new Set()};
  const ss=x=>sents(x||'');let parts=[];
  seed=(e.id*7+(st.qcount||0)+Date.now())%97;
  if(mode==='simple'){parts.push('In plain English: '+asDef(e.title,e.def,e.s));if(e.ex)parts.push('Think of it like this: '+lcFirst(pe(e.ex)))}
  else if(want==='eval'){if(!e.ev)return null;parts.push(`Here’s how you could evaluate **${e.title}**:\n`+sents(e.ev).flatMap(x=>splitSemis(pe(x))).map(relabel).map(x=>'- '+x).join('\n'));fs.parts.add('ev')}
  else if(want==='ex'){if(e.ex)parts.push(vp(EXI)+lcFirst(exv(e.ex)));const st2=ss(e.exp).filter(x=>/\(\d{4}\)|\d{4}|found|study|e\.g\./i.test(x));if(st2.length)parts.push('The research behind it: '+rew(st2.slice(0,3).join(' ')));if(!parts.length)return null}
  else if(mode==='more'){if(!fs.parts.has('exp2')&&ss(e.exp).length>3){parts.push('There’s more to it. '+rew(ss(e.exp).slice(3).join(' ')));fs.parts.add('exp2')}
   else if(!fs.parts.has('ev')&&e.ev){parts.push('Now the evaluation:\n'+sents(e.ev).flatMap(x=>splitSemis(pe(x))).map(relabel).map(x=>'- '+x).join('\n'));fs.parts.add('ev')}
   else if(!fs.parts.has('ex')&&e.ex){parts.push(vp(EXI)+lcFirst(exv(e.ex)));fs.parts.add('ex')}
   else return null}
  else{parts.push(vp(OPEN)+asDef(e.title,e.def,e.s));const ex=ss(e.exp);const long=ex.length>3;if(ex.length)parts.push(vp(HOW)+rew(ex.slice(0,3).join(' ')));fs.parts.add('def');if(!long)fs.parts.add('exp2');
   parts.push('\u0005');
   if(e.ex){parts.push(vp(EXI)+lcFirst(exv(e.ex)));fs.parts.add('ex')}
   parts.push(tipFor(e))}
  const chips=[];if(mode!=='more'||!fs.parts.has('ev')){}
  if(!fs.parts.has('exp2')||(!fs.parts.has('ev')&&e.ev))chips.push('Tell me more');if(e.ev&&!fs.parts.has('ev'))chips.push('Evaluation points');chips.push('Quiz me on this');if(mode!=='simple')chips.push('Explain it simply');
  return R(parts.join('\n\n')+`\n\n<small>Source: Big John’s notes · ${SUBJ[e.s]} · ${e.tn}</small>`,chips,{src:[e],qa:{kind:mode==='more'||want?'follow':'kb',body:[e.def,e.exp,e.ex].join(' '),title:e.title,al:e.al,e}});
 }
 function answer(text,mode,ftopic){
  build();
  {const lw=text.toLowerCase();const want0=/evaluat|strength|weakness|criticis|limitation|advantage|disadvantage|pros|cons|how (useful|valid|reliable)/.test(lw)?'eval':/example|studies|study|research|evidence/.test(lw)?'ex':null;
   if(mode&&st.lastKB&&(mode==='more'||mode==='simple'||mode==='eval')){const r=kbAnswer(st.lastKB,mode==='eval'?'eval':null,mode==='eval'?null:mode);if(r)return r;if(mode==='more')return R('That’s everything I know about '+st.lastKB.title+'. Want a question on it to lock it in?',['Quiz me on this','Explain it simply'])}
   let q2=text;const pr=/\b(it|this|that|they|them|these|those|he|she|his|her|its|their)\b/.test(lw);if(pr&&st.lastKB&&toks(text).filter(w=>!META.test(w)).length<=2)q2=text+' '+st.lastKB.title;
   const kr=search(q2,{subj:detectSubj(text)||st.subj,kinds:['kb'],n:3});
   if(kr.length&&kr[0].s>=6){const e=kr[0].c;const core=toks(U().words(q2).filter(w=>!META.test(w)).join(' '));const cov=cover(core,[e]);
    if(cov>=.6||kr[0].s>=12){const r=kbAnswer(e,want0,mode==='simple'||/simpl|eli5|in short|briefly|tl;?dr|(don'?t|do not) (get|understand)|confus/.test(lw)?'simple':null);if(r){const ql=lw.replace(/[^a-z0-9 ]/g,' ');const named=[e.title,...e.al].some(a=>{const w=toks(a);return w.length&&w.every(x=>toks(ql).includes(x))});if(!named&&!want0){r.text='Here’s what I know that covers that:\n\n'+r.text;r.qa.indirect=true}return r}}}}
const l=text.toLowerCase();let subj=detectSubj(text)||null;let qtext=text;
  let qt=toks(text);const pron=/\b(it|this|that|they|them|these|those|he|she|his|her|its|their)\b/.test(l);
  if(!ftopic&&st.last&&st.last.t&&!st.last.t.startsWith('_')&&(qt.length===0||(pron&&qt.length<=3))){qtext=text+' '+(st.lastQ||st.last.tn);subj=subj||st.last.s;qt=toks(qtext);ftopic=st.last.t}
  const cmp=l.match(/(?:difference between|differences between|compare|vs\.?|versus)\s+(.+?)\s+(?:and|vs\.?|versus|with)\s+(.+?)[?.!]*$/);
  if(cmp){const a=search(cmp[1],{subj,kinds:['card','note'],n:3})[0],b=search(cmp[2],{subj:subj||(a&&a.c.s),kinds:['card','note'],n:3})[0];
   if(a&&b&&a.s>1.5&&b.s>1.5){st.last={s:a.c.s,t:a.c.t,tn:a.c.tn};st.lastQ=cmp[1]+' '+cmp[2];return R(`**${a.c.title||cmp[1]}:** ${trim(a.c.text,260)}\n\n**${b.c.title||cmp[2]}:** ${trim(b.c.text,260)}\n\nIn an exam, compare them directly: say how they differ on each feature using “whereas”.`,['Quiz me on this','Tell me more'],{src:[a.c,b.c]})}}
  const res=search(qtext,{subj:subj||(st.last&&st.last.s),kinds:['card','note','tech'],topic:ftopic,n:12});
  const core0=toks(U().words(qtext).filter(w=>!META.test(w)).join(' '));let top=res[0]&&res[0].c;if(res.length>1&&!ftopic){const agg=new Map();res.forEach(r=>{const k=r.c.s+'|'+r.c.t;const a=agg.get(k)||[];if(a.length<3)a.push(r.s);agg.set(k,a)});const qset=new Set(toks(U().words(qtext).filter(w=>!META.test(w)).join(' ')));let bk=null,bv=-1;for(const [k,a] of agg){const c0=res.find(r=>r.c.s+'|'+r.c.t===k).c;let tb=0;new Set(toks(c0.tn)).forEach(w=>{if(qset.has(w))tb+=idf(w)});const v=a.reduce((x,y)=>x+y,0)+tb*1.5;if(v>bv){bv=v;bk=k}}const bt=res.find(r=>r.c.s+'|'+r.c.t===bk);if(bt&&bt.s>=res[0].s*.5){top=bt.c;const i=res.indexOf(bt);res.splice(i,1);res.unshift(bt)}}const same=top?res.filter(r=>r.c.s===top.s&&r.c.t===top.t).slice(0,4).map(r=>r.c):[];
  const cov=top?cover(core0.length?core0:qt,same):0;const semOK=VREADY&&top&&top.v&&U().cos(U().embed(qtext),top.v)>.8;
  if(!top||res[0].s<2.4||(core0.length>=2&&cov<.62&&!semOK)){
   const fb=schemeAnswer(qtext,subj,core0.length?core0:qt);if(fb)return fb;
   const close=search(text,{n:20}).filter(r=>r.c.kind==='note'||r.c.kind==='card');const tops=[...new Map(close.map(r=>[r.c.tn,r.c])).values()].filter(c=>!c.t.startsWith('_')).slice(0,3);
   return R(`I don’t have that in my revision notes${tops.length?`. The closest topics I know are ${tops.map(c=>`**${c.tn}** (${SUBJ[c.s]})`).join(', ')}.`:'.'} I stick to what I know so I don’t give you wrong facts. Try asking another way, or pick one of these.`,tops.map(c=>'Explain '+c.tn),{miss:true,qa:{kind:'miss'}})}
  st.lastKB=null;st.subj=top.s;st.last={s:top.s,t:top.t,tn:top.tn};
  const want=/evaluat|strength|weakness|criticis|limitation|problem|advantage|disadvantage|pros|cons|support/.test(l)?'eval':/example|study|studies|research|evidence|quote|historian/.test(l)?'ex':null;
  const simple=mode==='simple'||/simpl|eli5|like i'?m (5|five)|(don'?t|do not) (get|understand)|confus|easier|in short|tl;?dr|briefly|quick(ly)?/.test(l);
  const qv=VREADY?U().embed(qtext):null;const core=core0.length?core0:qt;const thr=mode==='more'?.1:.25;
  const ctot=core.reduce((a,w)=>a+idf(w),0)||1;
  const card=res.find(r=>r.c.kind==='card'&&r.s>=res[0].s*.6&&r.c.s===top.s&&!st.shown.has(r.c.text));
  const pool=[];res.filter(r=>r.c.kind!=='card'&&r.c.s===top.s&&r.c.t===top.t&&r.s>=res[0].s*.3).slice(0,6).forEach((r,ri)=>sents(r.c.text).forEach((x,si)=>{
   if(st.shown.has(x))return;const ts=new Set(toks(x));let ow=0;core.forEach(w=>{if(ts.has(w))ow+=idf(w)});const rel=ow/ctot;
   const cs=qv?U().cos(qv,U().embed(x)):0;const sameT=r.c.t===top.t;
   if(rel<thr&&cs<.72&&!(sameT&&si>0&&pool.some(p=>p.ci===r.c.id&&p.si===si-1&&p.ok)))return;
   let sc=rel*4+r.s*.15-ri*.3-si*.1+cs*2+(sameT?1:0);
   if(/^(content|topics?|aqa|edexcel|ocr|pearson|specification|papers?)\b[^:]{0,30}:/i.test(x))sc-=4;
   if(want==='eval'&&/strength|weakness|however|but |criticis|support|limitation|problem|reductionist|deterministic|valid|reliab|ethic|generalis|bias|fail|lack|useful|evidence|replicat/i.test(x))sc+=3;
   if(want==='ex'&&/\(\d{4}\)|\d{4}|study|found|e\.g\.|for example|showed/i.test(x))sc+=2.5;
   pool.push({x,sc,ci:r.c.id,si,c:r.c,ok:rel>=.25})}));
  if(want==='eval'){const ev=pool.filter(p=>/strength|weakness|however|but |criticis|support|limitation|problem|reductionist|deterministic|valid|reliab|ethic|generalis|bias|fail|lack|useful|replicat/i.test(p.x));if(!ev.length){const fb=schemeAnswer(qtext,top.s,core,true,top.t);if(fb)return fb}}
  pool.sort((a,b)=>b.sc-a.sc);const n=simple?1:want?4:card?2:3;const chosen=pool.slice(0,n).sort((a,b)=>a.ci-b.ci||a.si-b.si);
  let t='';if(card&&!want&&mode!=='more'){t+=`**${card.c.title}:** ${card.c.text}`;st.shown.add(card.c.text)}
  const body=chosen.map(p=>p.x).filter(x=>!card||!card.c.text.includes(x));
  if(body.length)t+=(t?'\n\n':'')+(want==='eval'||body.length>2&&body.join(' ').length>420?(want==='eval'?'**Evaluation:**\n':'')+body.map(x=>'- '+x).join('\n'):body.join(' '));
  chosen.forEach(p=>st.shown.add(p.x));st.lastQ=qtext;
  if(!t)return R(mode==='more'?'That’s everything my notes have on this. Want a question on it to lock it in?':'I’ve already told you everything my notes say about that.',['Quiz me on this','Explain it simply']);
  return R(t+`\n\n<small>From your ${SUBJ[top.s]} notes · ${top.tn}</small>`,simple?['More detail','Quiz me on this']:['Tell me more','Evaluation points','Quiz me on this','Explain it simply'],{src:[top,...chosen.map(p=>p.c)],qa:{kind:mode?'follow':'notes',body:t}});
 }
 function more(){if(!st.lastQ)return R('More about what? Ask me a question first.');return answer(st.lastQ,'more',st.last&&st.last.t)}

 /* ---------- router ---------- */
 function reply(raw){
  const text=String(raw).trim();const l=text.toLowerCase().replace(/[’]/g,"'");if(!text)return R('Say something and I’ll answer.');
  st.hist.push(['user',text]);
  if(st.await==='mcq'){const r=mcqAnswer(l);if(r)return r;if(!/quiz|explain|what|how|why|skip|stop/.test(l))return R('Pick one of the options (tap it or type A, B, C or D).',st.mcq.opts)}
  const CMD=/^(quick[- ]?fire|quick quiz|flash ?cards?|mcq|multiple choice|(quiz|test) me|what should i|how (do|should) i|plan (an?|me)|explain\b|what (is|are|was|were|does|did)\b|who (is|was|were)\b|define\b|why (is|are|was|were|did|do|does)\b|difference between|compare\b|help$|switch to)/;
  if(st.await&&CMD.test(l)&&!(st.await==='mcq'&&/^[a-d]$/.test(l))){stopQuiz()}
  if(st.await==='answer'){
   if(/^(hint|clue|help me)\b/.test(l))return hint();
   if(/^(skip|next|pass|another( one| question)?|new question)\b/.test(l)){stopQuiz();return askQuestion('quiz me',{subj:st.last&&st.last.s,same:/same/.test(l)})}
   if(/^(stop|cancel|quit|exit|end quiz|no more)\b/.test(l)){stopQuiz();return R('Quiz stopped. Ask me anything.',['Quiz me'])}
   if(/model answer|show (me )?(the )?answer|^i (don'?t|dont) know|^idk\b|give up/.test(l))return modelAnswer();
   if(text.split(/\s+/).length>=2||text.length>12)return markAnswer(text);
   return R('That’s a bit short to mark. Write a proper answer, or tap Hint.',['Hint','Show a model answer','Skip']);
  }
  const l2=(typeof window!=='undefined'&&window.BJSLANG)?window.BJSLANG.normalize(text).norm:l;
  const s=smallTalk(l)||(l2!==l?smallTalk(l2.replace(/^hello what is (up|good)/,'hello')):null);if(s)return s;
  const sm=l.match(/^(?:subject|switch to|change to|do|let'?s do)\s+(psychology|psych|history|english( literature)?|it|btec it)\b/);if(sm){st.subj=detectSubj(sm[1])||(/^it|btec/.test(sm[1])?'it':null);return R(`Switched to **${SUBJ[st.subj]}**. Ask away, or say “quiz me”.`,['Quiz me','What should I revise?'])}
  if(/^(another( question| one)?|next question|quiz me again|again)\b/.test(l))return askQuestion('quiz me',{subj:st.last&&st.last.s});
  if(/^same topic/.test(l))return askQuestion('quiz me',{same:true});
  if(/^try again/.test(l)&&st.q){st.await='answer';return R(`Go again:\n\n${st.q.question}`,['Hint','Show a model answer'],{qcard:true})}
  if(/^show (a )?model answer/.test(l))return modelAnswer();
  if(/^give me that question/.test(l)&&st.lastScheme){const c=st.lastScheme;st.lastScheme=null;st.q=c.q;st.await='answer';st.hints=0;st.last={s:c.s,t:c.t,tn:c.tn};return R(`**${SUBJ[c.s]} · ${c.tn}** · ${c.q.marks} marks\n\n${c.q.question}\n\nType your answer below and I’ll mark it.`,['Hint','Skip','Show a model answer'],{qcard:true})}
  if(/^give me that question/.test(l)&&st.last){return askQuestion('quiz me',{same:true})}
  if(/\b(quick[- ]?fire|multiple choice|mcq|quick quiz)\b|^next quick/.test(l))return mcq(text);
  if(/\bflash ?cards?\b|key terms?|test me on (definitions|terms)/.test(l))return flash(text);
  if(/\b(quiz|test) me\b|\bask me\b|\b(give|set) me (an?|another|some)?\s*(\d+[- ]?mark\w*|exam|practice|essay|long|short|hard|easy)?\s*(question|one|essay)|\b\d+[- ]?marker\b(?!.*\b(how|write|structure|answer)\b)/.test(l))return askQuestion(text);
  if(/\bplan\b.*\b(essay|answer)|\bessay plan\b|^plan\b/.test(l))return essayPlan(text);
  if(/what (should|do) i revise|revise (first|next)|revision plan|priorit|most important topics|what to revise/.test(l))return priorities(text);
  if(/exam technique|how (do|should) (i|you) (answer|write|structure|approach|tackle)|how to (answer|write|structure)|\d+[- ]?mark(er|s)? (question|essay)s?\b.*\b(how|structure)|assessment objective|\bao[1-5]\b|command word/.test(l))return technique(text);
  if(/^(tell me more|more( detail)?|go on|continue|elaborate|explain more|and\??|keep going)$/.test(l))return more();
  if(/^(evaluation points|evaluate it|strengths and weaknesses)$/.test(l)&&st.lastQ)return answer(st.lastQ+' evaluation strengths weaknesses','eval',st.last&&st.last.t);
  if(/^(give me an example|example|examples)$/.test(l)&&st.lastKB)return kbAnswer(st.lastKB,'ex')||R('I don’t have a specific example for that one.',['Tell me more']);
  if(/^(explain it simply|simpler|simplify)$/.test(l)&&st.lastQ){st.shown.clear();if(st.lastKB)return answer(st.lastQ,'simple');return answer(st.lastQ,'simple',st.last&&st.last.t)}
  if(/^quiz me on this$/.test(l)&&st.last)return askQuestion('quiz me',{same:true});
  return answer(text);
 }

 /* ---------- Wikipedia lookup ---------- */
 let WIKI=true;const WCACHE=new Map();
 const WAPI='https://en.wikipedia.org/w/api.php?format=json&origin=*&';
 async function getJSON(u,ms){const ac=new AbortController();const t=setTimeout(()=>ac.abort(),ms||5000);try{const r=await fetch(u,{signal:ac.signal});if(!r.ok)return null;return await r.json()}catch(e){return null}finally{clearTimeout(t)}}
 function cleanQ(q){let t=String(q).trim().replace(/[?!.]+$/,'');
  t=t.replace(/^(can you |could you |please |pls |hey |ok |so )+/i,'').replace(/^(tell me (about|what)|explain( to me)?|describe|define|what('?s| is| are| was| were| does)( the| a| an)?( meaning of| definition of)?|who('?s| is| was| were)|where (is|was|are)|when (is|was|did)|give me (a|an|the)? ?(definition|summary|overview) of|summari[sz]e|what do you know about|how (does|do|did) )\s*/i,'');
  t=t.replace(/\s+(mean|work|works|happen|stand for)$/i,'').replace(/^(the|a|an) /i,'');return t.trim()}
 function tidy(x){return String(x).replace(/\(\s*[;,]\s*/g,'(').replace(/\s*\([^()]*(pronounc|listen|IPA|ⓘ|;\s*born|lit\.)[^()]*\)/gi,'').replace(/\(\s*[,;]?\s*\)/g,'').replace(/\s+,/g,',').replace(/\s{2,}/g,' ').trim()}
 async function wikiLookup(q){
  const term=cleanQ(q);if(term.length<2)return null;const key=term.toLowerCase();if(WCACHE.has(key))return WCACHE.get(key);
  const sr=await getJSON(WAPI+'action=query&list=search&srlimit=4&srsearch='+encodeURIComponent(term));
  const titles=sr&&sr.query&&sr.query.search?sr.query.search.map(x=>x.title):[];if(!titles.length){WCACHE.set(key,null);return null}
  const ex=await getJSON(WAPI+'action=query&prop=extracts|pageprops&exintro=1&explaintext=1&redirects=1&titles='+encodeURIComponent(titles.join('|')));
  if(!ex||!ex.query||!ex.query.pages){return null}
  const redir={};(ex.query.redirects||[]).forEach(r=>redir[r.from]=r.to);(ex.query.normalized||[]).forEach(r=>redir[r.from]=r.to);
  const byT={};Object.values(ex.query.pages).forEach(p=>{byT[p.title]=p});
  const pages=titles.map(t=>byT[redir[t]||t]).filter(p=>p&&p.extract&&!(p.pageprops&&'disambiguation' in p.pageprops)&&!/may refer to:?$/.test(p.extract.trim().split('\n')[0]));
  const qt=new Set(toks(term));let best=null,bs=-1;
  pages.forEach((p,i)=>{const tt=toks(p.title);const first=sents(p.extract.split('\n')[0]).slice(0,2).join(' ');const ft=toks(first);let o=0;qt.forEach(w=>{if(ft.includes(w)||tt.includes(w))o++});let sc=o/(qt.size||1)*3-i*.6+(tt.every(w=>qt.has(w))?1.5:0)+(tt.length&&tt.some(w=>qt.has(w))?.8:0);if(sc>bs){bs=sc;best=p}});
  if(!best||bs<.9){WCACHE.set(key,null);return null}
  const ss=best.extract.split('\n').filter(Boolean).flatMap(x=>sents(x)).map(tidy).filter(x=>x.length>20&&x.length<420&&!/^(this|the following) is (a|an) (chronological |alphabetical )?list\b/i.test(x));
  const out={title:best.title,url:'https://en.wikipedia.org/wiki/'+encodeURIComponent(best.title.replace(/ /g,'_')),sents:ss};WCACHE.set(key,out);return out}
 function novel(x,body){const a=new Set(toks(body||''));const b=toks(x);if(!b.length)return false;let o=0;b.forEach(w=>{if(a.has(w))o++});return o/b.length<.55}
 /* ---------- understanding: slang, filler and spelling ---------- */
 let SPV=null;function spellVocab(){if(SPV)return SPV;build();SPV=new Map();const addw=(w,wt)=>{w=w.toLowerCase();if(w.length>=4&&/^[a-z'-]+$/.test(w))SPV.set(w,(SPV.get(w)||0)+wt)};
  K.forEach(c=>{if(c.kind==='kb'||c.kind==='card'){c.title.split(/[^A-Za-z']+/).forEach(w=>addw(w,20));(c.al||[]).forEach(a=>a.split(/[^A-Za-z']+/).forEach(w=>addw(w,20)))}if(c.kind==='note'||c.kind==='kb')(c.text.match(/[A-Za-z][a-z'-]{3,}/g)||[]).forEach(w=>addw(w,1))});return SPV}
 function lev(a,b,max){if(Math.abs(a.length-b.length)>max)return max+1;let prev=Array.from({length:b.length+1},(_,i)=>i);for(let i=1;i<=a.length;i++){const cur=[i];let mn=i;for(let j=1;j<=b.length;j++){const c=Math.min(prev[j]+1,cur[j-1]+1,prev[j-1]+(a[i-1]===b[j-1]?0:a[i-1]===b[j-2]&&a[i-2]===b[j-1]?0:1));cur.push(c);if(c<mn)mn=c}if(mn>max)return max+1;prev=cur}return prev[b.length]}
 function fixSpelling(q){const fixes=[];const V=spellVocab();const known=w=>MARKER.hasVectors()&&MARKER.util.known(w);
  const out=q.replace(/[A-Za-z][A-Za-z'-]{3,}/g,w=>{const lw=w.toLowerCase();if(V.has(lw)||known(lw)||(window.BJSLANG&&window.BJSLANG.meaning(lw)))return w;
   const max=lw.length>=8?2:1;let best=null,bd=max+1,bw=-1;for(const [v,wt] of V){if(Math.abs(v.length-lw.length)>max||v[0]!==lw[0]&&lw.length<7)continue;const d=lev(lw,v,max);const pre=(()=>{let k=0;while(k<v.length&&v[k]===lw[k])k++;return k})();const score=wt+pre*3;if(d<bd||(d===bd&&score>bw)){bd=d;best=v;bw=score}}
   if(best&&bd<=max){fixes.push([w,best]);return best}return w});return{q:out,fixes}}
 const FILLER=/\b(for real|to be honest|not going to lie|honestly|lowkey|highkey|bro|friend|please|real quick|tho|though|innit|like|i swear|deadass|on god|ngl|fr)\b/g;
 function understand(text){const N=window.BJSLANG?window.BJSLANG.normalize(text):{norm:text,mood:0,slangy:false};
  let q=N.norm.replace(/^(hello|hey|hi|yo)\s+(?=\w)/,'').replace(FILLER,' ').replace(/\s{2,}/g,' ').trim()||N.norm;
  if(/\bIT\b/.test(text))q=q.replace(/\bit\b/g,'btec IT');
  const sp=MARKER.hasVectors()?fixSpelling(q):{q,fixes:[]};return{q:sp.q,fixes:sp.fixes,mood:N.mood,slangy:N.slangy,norm:N.norm}}
 async function replyAsync(text){
  const UN=understand(text);const raw=text;
  if(st.await==='answer'){if(/^(i do not know|no idea|i have no idea|i do not care)\b/.test(UN.norm))text='idk';else if(/^(what do you mean)\b/.test(UN.norm))text='hint'}
  else if(st.await==='mcq'){}
  else{const n=UN.norm;
   if(/^(what do you mean|wdym|i do not get it|i do not understand|huh|what)\??$/.test(n)&&st.lastQ)text='explain it simply';
   else if(/^(okay|alright|win)$/.test(n)&&st.qcount)text='another question';
   else if(/^(okay|alright)$/.test(n))return R('Bet. What do you want to revise?',['Quiz me','Quick-fire quiz','What should I revise?']);
   else if(UN.q!==text.toLowerCase())text=UN.q}
  const fixNote=UN.fixes.length&&!st.await?`(I read ${UN.fixes.map(([a,b])=>`“${a}” as “${b}”`).join(', ')}.) `:'';
  const r0=await replyAsync0(text,raw);if(fixNote&&r0&&r0.text&&!r0.qcard)r0.text=fixNote+r0.text;
  if(UN.slangy&&r0&&r0.text&&!st.await&&Math.random()<.5&&!/^(\(|My notes|I don’t)/.test(r0.text))r0.text=['Bet. ','Say less. ','Got you. ','Okay okay. '][Math.floor(Math.random()*4)]+r0.text;
  if(r0&&r0.miss&&!r0.wiki&&MARKER.hasVectors()){const unk=(raw.match(/[A-Za-z][a-z'-]{3,}/g)||[]).map(w=>w.toLowerCase()).filter(w=>!MARKER.util.known(w)&&!spellVocab().has(w)&&!(window.BJSLANG&&window.BJSLANG.meaning(w)));
   if(unk.length&&WIKI){const d=await defineWord(unk[0]);if(d){r0.text=`I don’t have that in my revision notes, but I looked up “${unk[0]}”: it means ${d.def.replace(/\.$/,'').replace(/^[A-Z](?=[a-z])/,c=>c.toLowerCase())}.\n\n<small>Source: [Wiktionary](${d.url})</small>`}}}
  return r0}
 async function replyAsync0(text,raw){
  if(st.lastWasWiki&&/^(tell me more( from wikipedia)?|more|go on|keep going|continue)$/i.test(String(text).trim()))return wikiMore();
  st.lastWasWiki=false;
  const r=reply(text);const clean=x=>{if(x&&x.text)x.text=x.text.replace('\n\n\u0005','').replace('\u0005\n\n','').replace('\u0005','');return x};
  if(!WIKI||!r.qa||r.qa.kind==='follow'||st.await)return clean(r);
  const w=await wikiLookup(text);if(!w||!w.sents.length)return clean(r);
  const link=`[Wikipedia: ${w.title}](${w.url})`;st.lastWiki=w;seed=(Date.now()/1000|0)%97;
  if(r.qa.kind==='miss'){const pick=w.sents.slice(0,3);w.shown=3;st.lastQ=text;st.lastKB=null;st.lastWasWiki=true;
   return R(`${vp(['I looked this one up for you. ','Not in my revision notes, but I checked Wikipedia. ','Let me look that up… got it. '])}${wikiVoice(w,pick,true)}\n\nHeads up: this isn’t in your revision notes, so check it fits your course.\n\n<small>Source: ${link} (reworded by Big John)</small>`,['Tell me more from Wikipedia','Quiz me','What can you do?'],{wiki:true})}
  if(r.qa.indirect&&toks(w.title).every(x=>toks(text).includes(x))){const e=r.qa.e;const lead=wikiVoice(w,w.sents.slice(0,2),true);
   return Object.assign(r,{text:`${lead}\n\n**Why it matters for your course:** ${e?asDef(e.title,e.def,e.s).replace(/^\*\*[^*]+\*\*/,m=>m)+' '+rew(sents(e.exp).slice(0,2).join(' ')):''}\n\n<small>Sources: ${link} (reworded) · Big John’s notes${e?' · '+SUBJ[e.s]+' · '+e.tn:''}</small>`})}
  const kbTitle=r.qa.title?toks(r.qa.title+' '+(r.qa.al||[]).join(' ')):[];const wt=toks(w.title);
  const related=r.qa.kind==='kb'?(wt.some(x=>kbTitle.includes(x))||toks(cleanQ(text)).every(x=>wt.includes(x))):true;
  const strip=x=>x.replace('\n\n\u0005','').replace('\u0005\n\n','').replace('\u0005','');
  if(!related){r.text=strip(r.text);return r}
  const extra=w.sents.slice(0,3).filter(x=>novel(x,r.qa.body)).slice(0,2);
  const src=(r.text.match(/<small>([\s\S]*)<\/small>$/)||[,''])[1];
  if(!extra.length){r.text=strip(r.text).replace(/<small>[\s\S]*<\/small>$/,`<small>${src} · checked against ${link}</small>`);return r}
  const add=vp(WIKI_IN)+lcFirst(wikiVoice(w,extra,false));
  if(r.text.includes('\u0005'))r.text=r.text.replace('\u0005',add);else r.text=r.text.replace(/\n\n<small>/,'\n\n'+add+'\n\n<small>');
  r.text=r.text.replace(/<small>[\s\S]*<\/small>$/,`<small>Sources: ${src.replace(/^Source: /,'')} · ${link} (reworded)</small>`);return r}
 async function defineWord(word){const w=String(word).toLowerCase().trim();const key='def:'+w;if(WCACHE.has(key))return WCACHE.get(key);
  const strip=h=>String(h||'').replace(/<[^>]+>/g,'').replace(/&nbsp;/g,' ').replace(/&amp;/g,'&').replace(/&quot;/g,'"').replace(/&#39;/g,"'").replace(/\s+/g,' ').trim();
  const BAD=/\b(vulgar|offensive|derogatory|slur|sexual|obscene|pejorative|ethnic|sex|genitals?|penis|vagina|drug slang)\b/i;let out=null;
  const j=await getJSON('https://en.wiktionary.org/api/rest_v1/page/definition/'+encodeURIComponent(w),5000);
  if(j&&j.en){const cand=[];j.en.forEach(sec=>(sec.definitions||[]).forEach((d,i)=>{const t=strip(d.definition);if(!t||BAD.test(t))return;if(/^(\([^)]*\)\s*)?(plural of|alternative (form|spelling) of|misspelling of|obsolete|archaic)/i.test(t))return;
    const fo=t.match(/^(?:\([^)]*\)\s*)?(?:simple past|past participle|present participle|third-person singular|plural|comparative|superlative)[^.]*? of ([a-z'-]+)/i);if(fo){cand.push({sc:-5,lemma:fo[1]});return}
    const lab=(t.match(/^\(([^)]*)\)/)||[,''])[1];let sc=-i*.1;if(/slang|informal|internet|colloquial|UK|British|MLE/i.test(lab))sc+=2;if(/obsolete|archaic|dated|rare/i.test(lab))sc-=3;cand.push({sc,def:t.replace(/^\([^)]*\)\s*/,''),pos:sec.partOfSpeech,lab})}));
   cand.sort((a,b)=>b.sc-a.sc);const c=cand.find(x=>x.def&&x.def.length>3);const lem=cand.find(x=>x.lemma);if(!c&&lem&&lem.lemma!==w){const r=await defineWord(lem.lemma);if(r){out=Object.assign({},r,{word:w,def:r.def,base:lem.lemma})}}if(c&&!out)out={word:w,def:c.def,pos:c.pos,label:c.lab,src:'wiktionary',url:'https://en.wiktionary.org/wiki/'+encodeURIComponent(w)}}
  if(!out){const base=w.replace(/(ied)$/,'y').replace(/(ed|ing|s)$/,'');if(base!==w&&base.length>2){const r2=WCACHE.has('def:'+base)?WCACHE.get('def:'+base):null;if(r2)out=r2}}
  if(!out){const k=await getJSON('https://api.dictionaryapi.dev/api/v2/entries/en/'+encodeURIComponent(w),5000);
   if(Array.isArray(k)&&k[0]&&k[0].meanings){for(const mm of k[0].meanings){const d=(mm.definitions||[]).find(x=>x.definition&&!BAD.test(x.definition));if(d){out={word:w,def:d.definition,pos:mm.partOfSpeech,src:'dictionaryapi',url:'https://en.wiktionary.org/wiki/'+encodeURIComponent(w)};break}}}}
  WCACHE.set(key,out);return out}
 async function casual(text){
  build();const kr=search(text,{kinds:['kb'],n:2});const core=toks(U().words(text).filter(w=>!META.test(w)).join(' '));
  let kbLine='';if(kr.length&&kr[0].s>=8&&cover(core,[kr[0].c])>=.6){const e=kr[0].c;st.lastKB=e;st.last={s:e.s,t:e.t,tn:e.tn};kbLine=asDef(e.title,e.def,e.s)+(e.ex?' '+vp(EXI)+lcFirst(exv(e.ex)):'')}
  const w=WIKI?await wikiLookup(text):null;seed=(Date.now()/1000|0)%97;
  if(kbLine&&!w)return R(kbLine+'\n\n<small>Source: Big John’s notes</small>',['Quiz me on this','Tell me a joke']);
  if(w){st.lastWiki=w;w.shown=2;st.lastWasWiki=true;const body=wikiVoice(w,w.sents.slice(0,2),true);
   return R(`${vp(['Ooh, good question. ','Right, so… ','I looked it up! ','Easy. '])}${body}${kbLine?'\n\nAnd for your revision: '+kbLine:''}\n\n<small>Source: [Wikipedia: ${w.title}](${w.url}) (reworded)${kbLine?' · Big John’s notes':''}</small>`,['Tell me more from Wikipedia','Fun fact','Tell me a joke'])}
  return R(vp(['Honestly? No idea. Ask me another way?','You’ve stumped me there! Try asking it differently.','My little brain’s drawing a blank on that one.'])+(WIKI?'':' (Turn 🌐 Wiki on and I can look things up.)'),['Tell me a joke','Fun fact'])}
 async function wikiMore(){const w=st.lastWiki;if(!w)return R('More about what? Ask me something first.');const shown=w.shown||3;const next=w.sents.slice(shown,shown+3);w.shown=shown+3;
  if(!next.length)return R(`That’s the end of the Wikipedia summary. Read the full article: [${w.title}](${w.url})`,['Quiz me']);return R(vp(['There’s more. ','Okay, carrying on. ','Here’s the next bit. '])+wikiVoice(w,next,false)+`\n\n<small>Source: [Wikipedia: ${w.title}](${w.url}) (reworded)</small>`,['Tell me more from Wikipedia','Quiz me'])}

 /* ---------- Turbo: in-browser language model ---------- */
 const CPU_MODEL={id:'cpu:qwen2.5-0.5b-instruct-q4_0',url:'https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/qwen2.5-0.5b-instruct-q4_0.gguf',size:'about 430 MB',ram:'about 1 GB'};
 async function turboCheck(){
  const mobile=/Android|iPhone|iPad|Mobile/i.test(navigator.userAgent)||(navigator.deviceMemory&&navigator.deviceMemory<=4);
  let gpu=null;
  if(navigator.gpu){try{gpu=await navigator.gpu.requestAdapter()}catch(e){gpu=null}}
  // Laptops/desktops with a graphics chip: the bigger, faster WebGPU model
  if(gpu&&!mobile){const f16=gpu.features.has('shader-f16');return{ok:true,engine:'gpu',model:`Qwen2.5-1.5B-Instruct-${f16?'q4f16':'q4f32'}_1-MLC`,size:'about 1 GB',ram:'about 2 GB',mobile:false}}
  // Phones and anything without WebGPU: run on the processor with WebAssembly
  if(typeof WebAssembly!=='object')return{ok:false,why:'This browser can’t run Turbo. Try the latest Chrome. The built-in brain still works here.'};
  if(navigator.deviceMemory&&navigator.deviceMemory<2)return{ok:false,why:'Turbo needs a device with at least 2 GB of memory. The built-in brain still works here.'};
  return{ok:true,engine:'cpu',model:CPU_MODEL.id,size:CPU_MODEL.size,ram:CPU_MODEL.ram,mobile,cpu:true}
 }
 /* Turbo on the processor (phones): llama.cpp compiled to WebAssembly (wllama). The model file is
    downloaded straight into memory (cache: 'no-store'), handed to wllama as an in-memory Blob,
    and never put in the browser cache or OPFS. */
 async function cpuLoad(onProg){
  const base=new URL('wllama/',SELF||location.href).href;
  onProg&&onProg({progress:0,text:'Starting the AI engine…'});
  const {Wllama}=await import(base+'index.js');
  const wl=new Wllama({default:base+'wllama.wasm'},{suppressNativeLog:true,allowOffline:false});
  const res=await fetch(CPU_MODEL.url,{cache:'no-store'});if(!res.ok)throw new Error('Download failed ('+res.status+')');
  const total=+res.headers.get('content-length')||450e6;const rd=res.body.getReader();let chunks=[],got=0;
  for(;;){const {done,value}=await rd.read();if(done)break;chunks.push(value);got+=value.length;onProg&&onProg({progress:Math.min(.97,got/total*.97),text:`Downloading into memory: ${(got/1e6).toFixed(0)} / ${(total/1e6).toFixed(0)} MB`})}
  let blob=new Blob(chunks,{type:'application/octet-stream'});chunks=null;
  onProg&&onProg({progress:.98,text:'Loading the model into memory…'});
  const thr=self.crossOriginIsolated?Math.max(1,Math.min(4,(navigator.hardwareConcurrency||2)-1)):1;
  await wl.loadModel([blob],{n_ctx:2048,n_batch:256,n_threads:thr,n_gpu_layers:0});blob=null;
  onProg&&onProg({progress:1,text:'Ready'});
  st.turbo={ready:true,eng:wl,model:CPU_MODEL.id,cpu:true};return true;
 }
 /* RAM-only storage: the model is downloaded into memory, never written to disk */
 function memCaches(){const stores=new Map();const key=r=>typeof r==='string'?new URL(r,location.href).href:r.url;
  const mk=()=>{const m=new Map();return{
   match:async r=>{const v=m.get(key(r));return v?new Response(v.body,{status:200,headers:v.headers}):undefined},
   add:async r=>{const req=typeof r==='string'?new Request(r):r;const res=await fetch(req);if(!res.ok)throw new Error('Download failed ('+res.status+')');m.set(req.url,{body:await res.arrayBuffer(),headers:[...res.headers]})},
   put:async(r,res)=>{m.set(key(r),{body:await res.arrayBuffer(),headers:[...res.headers]})},
   keys:async()=>[...m.keys()].map(u=>new Request(u)),
   delete:async r=>m.delete(key(r)),matchAll:async()=>[]}};
  return{open:async n=>{if(!stores.has(n))stores.set(n,mk());return stores.get(n)},has:async n=>stores.has(n),delete:async n=>stores.delete(n),keys:async()=>[...stores.keys()],
   match:async r=>{for(const c of stores.values()){const x=await c.match(r);if(x)return x}},_clear:()=>stores.clear()}}
 async function wipeDiskCopies(){try{const real=window.caches;if(!real)return;for(const n of await real.keys())if(/webllm|tvmjs/i.test(n))await real.delete(n)}catch(e){}
  try{if(indexedDB.databases)for(const d of await indexedDB.databases())if(/webllm|tvmjs/i.test(d.name||''))indexedDB.deleteDatabase(d.name)}catch(e){}}
 async function turboLoad(model,onProg){
  if(String(model).startsWith('cpu:'))return cpuLoad(onProg);
  await wipeDiskCopies();
  const W=await import(BASE_WL||new URL('webllm/web-llm.js',SELF||location.href).href);
  const mem=memCaches();const had=Object.getOwnPropertyDescriptor(window,'caches');
  Object.defineProperty(window,'caches',{value:mem,configurable:true,writable:true});
  try{const cfg={...W.prebuiltAppConfig,cacheBackend:'cache'};
   const eng=await W.CreateMLCEngine(model,{appConfig:cfg,initProgressCallback:p=>onProg&&onProg(p)});
   st.turbo={ready:true,eng,model};return true}
  finally{mem._clear();if(had)Object.defineProperty(window,'caches',had);else delete window.caches}
 }
 async function turboUnload(){if(st.turbo&&st.turbo.eng){try{if(st.turbo.cpu)await st.turbo.eng.exit();else await st.turbo.eng.unload()}catch(e){}}st.turbo=null}
 let BASE_WL=null;
 function setBase(u){BASE_WL=u}
 function turboPrompt(text,small){
  const subj=detectSubj(text)||st.subj||(st.last&&st.last.s);let q=text;if(toks(text).length<=1&&st.last&&st.last.tn)q+=' '+st.last.tn;
  const res=search(q,{subj,kinds:['kb','card','note','tech','q'],n:small?3:6});
  let ctx=res.filter(r=>r.s>1.2).map(r=>`[${SUBJ[r.c.s]} · ${r.c.tn}] ${r.c.kind==='q'?'Exam question: '+r.c.title+' Mark scheme: '+r.c.text:(r.c.title?r.c.title+': ':'')+r.c.text}`).join('\n');if(small)ctx=ctx.slice(0,1100);
  if(res.length&&res[0].s>2){st.last={s:res[0].c.s,t:res[0].c.t,tn:res[0].c.tn}}
  const sys=`You are Big John, a friendly, upbeat revision tutor for UK students aged 16 to 18 studying BTEC Level 3 IT Unit 1 and A-level English Literature, History and Psychology. Write in UK English. Be clear, accurate and concise: usually under 150 words, using short paragraphs or bullet points. Use the REVISION NOTES below as your main source of facts and stick to them. If the notes don't cover the question, say "That's not in my notes, so double-check this:" before answering from general knowledge, and never invent studies, dates, quotes or statistics. Help students learn: explain, give an exam tip where useful, and offer to quiz them. Keep it suitable for school.\n\nREVISION NOTES:\n${ctx||'(nothing relevant found)'}`;
  const hist=st.hist.slice(small?-5:-7,-1).map(([r,c])=>({role:r==='user'?'user':'assistant',content:c.slice(0,600)}));
  return{messages:[{role:'system',content:sys},...hist,{role:'user',content:text}],src:res.slice(0,2).map(r=>r.c)};
 }
 async function turboReply(text,onTok){
  if(st.turbo&&st.turbo.cpu){let {messages,src}=turboPrompt(text,true);let out='';
   // small models can get stuck repeating themselves: penalise repeats, and stop as soon as a sentence comes round again
   let ac=null,looped=false;
   const loopCut=t=>{const ss=t.match(/[^.!?\n]+[.!?\n]+/g)||[];const seen=new Set();let keep='';for(const x of ss){const k=x.toLowerCase().replace(/[^a-z0-9]+/g,' ').trim();if(k.length>=20&&seen.has(k))return keep.trim();seen.add(k);keep+=x}return null};
   const run=m=>{ac=new AbortController();return st.turbo.eng.createChatCompletion({messages:m,stream:true,max_tokens:260,temperature:.5,top_p:.9,top_k:40,min_p:.05,penalty_repeat:1.15,penalty_last_n:128,penalty_freq:.2,penalty_present:.1,repeat_penalty:1.15,frequency_penalty:.2,presence_penalty:.1,abortSignal:ac.signal,onData:ch=>{if(looped)return;const d=ch&&ch.choices&&ch.choices[0]&&ch.choices[0].delta&&ch.choices[0].delta.content;if(d){out+=d;const cut=loopCut(out);if(cut!=null){out=cut;looped=true;onTok(out);try{ac.abort()}catch(e){}return}onTok(out)}}})};
   try{await run(messages)}catch(e){if(looped){}else{if(out)throw e;
    // prompt too long for the phone model: try again with just the question and a short instruction
    await run([{role:'system',content:'You are Big John, a friendly revision tutor for UK students aged 16 to 18. Answer clearly and briefly in UK English.'},{role:'user',content:text.slice(0,600)}]).catch(e2=>{if(!looped)throw e2})}}
   st.hist.push(['bot',out]);st.lastQ=text;return{text:out,src}}
  const {messages,src}=turboPrompt(text);
  const stream=await st.turbo.eng.chat.completions.create({messages,stream:true,temperature:.4,max_tokens:420,frequency_penalty:.3,presence_penalty:.1});
  let out='';for await(const ch of stream){const d=ch.choices[0]&&ch.choices[0].delta.content;if(d){out+=d;onTok(out)}}
  st.hist.push(['bot',out]);st.lastQ=text;return{text:out,src};
 }
 const isChat=t=>{const l=t.toLowerCase();return !(st.await||/\b(quiz|test) me\b|quick[- ]?fire|flashcard|multiple choice|^(hint|skip|next|another|stop|same topic|try again|show (a )?model answer|give me that question|quiz me on this|next quick)/.test(l))};
 function noteBot(t){st.hist.push(['bot',t.replace(/<[^>]+>/g,'')])}
 return{reply,state:st,search,build,replyAsync,wikiMore,casual,defineWord,setWiki:v=>{WIKI=!!v},wikiOn:()=>WIKI,turboCheck,turboLoad,turboUnload,wipeDiskCopies,memCaches,turboReply,isChat,noteBot,setBase,SUBJ,setBoard:(s,b)=>{st.board[s]=b},setSubj:s=>{st.subj=s}};
})();
if(typeof module!=='undefined')module.exports=BJCHAT;

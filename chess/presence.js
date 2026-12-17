/* Big John Chess: who's online + challenges. Runs on every chess page.
   Messages go through ntfy.sh (same relay as Find someone). Needs profile.js first. */
(()=>{
const RELAY=window.BJ_RELAY||'https://ntfy.sh/';
const TOPIC='bigjohn-chess-online-v1';
const FRESH=55000,BEAT=20000;
const ss=(k,v)=>{try{if(v===undefined)return sessionStorage.getItem(k);sessionStorage.setItem(k,v)}catch(e){return null}};
let id=ss('bj_tab_id');if(!id){id=(crypto.randomUUID?crypto.randomUUID():String(Math.random()).slice(2)+Date.now()).replace(/-/g,'').slice(0,10);ss('bj_tab_id',id)}
const LSget=(k,d)=>{try{const v=localStorage.getItem(k);return v==null?d:JSON.parse(v)}catch(e){return d}};
const LSset=(k,v)=>{try{localStorage.setItem(k,JSON.stringify(v))}catch(e){}};
const esc=s=>String(s).replace(/[<&>"]/g,c=>({'<':'&lt;','&':'&amp;','>':'&gt;','"':'&quot;'}[c]));
const players=new Map();let es=null,beat=null,status='free',listeners=[],pending=null,incoming=null;
const visible=()=>LSget('bj_show_online',true);
const me=()=>window.BJP?BJP.get():{};
function emit(){listeners.forEach(f=>{try{f(list())}catch(e){}});badge()}
function list(){const now=Date.now();for(const [k,v] of players)if(now-v.seen>FRESH)players.delete(k);return [...players.entries()].map(([pid,v])=>({id:pid,...v})).sort((a,b)=>a.name.localeCompare(b.name))}
function post(o){o.from=id;const body=JSON.stringify(o);
 return fetch(RELAY+TOPIC,{method:'POST',body}).catch(()=>fetch(RELAY+TOPIC,{method:'POST',body,mode:'no-cors'}).catch(()=>{}))}
function here(){const p=me();if(!p.name||!visible())return;post({t:'here',name:BJP.full(),elo:p.elo,status,at:Date.now()})}
function connect(){
 if(es||!me().name||!visible())return;
 es=new EventSource(RELAY+TOPIC+'/sse?since=60s');
 es.onopen=()=>{here()};
 es.onmessage=e=>{try{const d=JSON.parse(e.data);if(d.event&&d.event!=='message')return;on(JSON.parse(d.message))}catch(_){}};
 clearInterval(beat);beat=setInterval(()=>{here();emit()},BEAT);
}
function disconnect(){try{es&&es.close()}catch(e){}es=null;clearInterval(beat);players.clear();emit()}
function on(m){
 if(!m||m.from===id)return;
 if(m.t==='here'){if(typeof m.name!=='string'||Date.now()-(+m.at||0)>FRESH)return;players.set(m.from,{name:m.name.slice(0,24),elo:Math.round(+m.elo)||800,status:['free','playing','searching'].includes(m.status)?m.status:'free',seen:Date.now()});emit();return}
 if(m.t==='gone'){players.delete(m.from);emit();return}
 if(m.to!==id)return;
 if(m.t==='chal'){
  if(Date.now()-(+m.at||0)>40000)return;
  const p=me();if(!p.name)return;
  if(status==='playing'||incoming){post({t:'chalNo',to:m.from,why:'busy'});return}
  incoming={from:m.from,game:String(m.game||'').replace(/[^A-Z0-9]/g,'').slice(0,6),youAre:m.youAre==='black'?'black':'white',name:String(m.name||'Someone').slice(0,24),elo:Math.round(+m.elo)||800};
  showChallenge(incoming);return}
 if(m.t==='chalCancel'&&incoming&&incoming.from===m.from){hidePop();incoming=null;toast(`${esc(m.name||'They')} cancelled the challenge.`);return}
 if(pending&&m.from===pending.to){
  if(m.t==='chalYes'){const p=pending;pending=null;p.resolve('yes')}
  else if(m.t==='chalNo'){const p=pending;pending=null;p.resolve(m.why==='busy'?'busy':'no')}
 }
}
/* ---------- challenge popup ---------- */
const css=`.bjp-pop{position:fixed;left:50%;bottom:22px;transform:translateX(-50%) translateY(140%);z-index:100;width:min(420px,94vw);background:#fff;color:#1d1416;border-radius:18px;box-shadow:0 20px 60px rgba(0,0,0,.35);padding:16px;display:flex;gap:12px;align-items:flex-start;transition:transform .3s cubic-bezier(.2,1.3,.4,1);font:15px/1.4 Inter,system-ui,sans-serif;border:3px solid #c8102e}
.bjp-pop.on{transform:translateX(-50%)}
.bjp-pop img{width:46px;flex:none}
.bjp-pop b{font-size:16px}.bjp-pop .t{flex:1}
.bjp-pop .r{display:flex;gap:8px;margin-top:10px}
.bjp-pop button{flex:1;min-height:42px;border-radius:11px;border:2px solid #dcd0ca;background:#fff;font:800 15px Inter,system-ui,sans-serif;cursor:pointer;color:#1d1416}
.bjp-pop button.y{background:#c8102e;border-color:#c8102e;color:#fff}
.bjp-pop .bar{height:4px;background:#f1e6e1;border-radius:2px;margin-top:10px;overflow:hidden}.bjp-pop .bar i{display:block;height:100%;background:#c8102e;width:100%;transition:width linear}
.bjp-toast{position:fixed;left:50%;top:20px;transform:translateX(-50%);background:#1d1416;color:#fff;padding:9px 16px;border-radius:10px;font:700 14px Inter,system-ui,sans-serif;z-index:101;opacity:0;transition:.2s;pointer-events:none}
.bjp-toast.on{opacity:1}
.ctabs .bjp-n{display:inline-block;margin-left:6px;background:#1f9d55;color:#fff;border-radius:99px;font-size:11px;padding:1px 7px;vertical-align:2px}
@media (prefers-color-scheme:dark){.bjp-pop{background:#1e191b;color:#f6eeee}.bjp-pop button{background:#1e191b;color:#f6eeee;border-color:#4a3a3e}}`;
let pop=null,popT=null,titleT=null,oldTitle=document.title;
function ensure(){if(pop)return;const st=document.createElement('style');st.textContent=css;document.head.appendChild(st);
 pop=document.createElement('div');pop.className='bjp-pop';pop.setAttribute('role','alertdialog');pop.setAttribute('aria-live','assertive');document.body.appendChild(pop)}
function toast(html){ensure();let t=document.querySelector('.bjp-toast');if(!t){t=document.createElement('div');t.className='bjp-toast';t.setAttribute('role','status');document.body.appendChild(t)}
 t.innerHTML=html;t.classList.add('on');clearTimeout(t._t);t._t=setTimeout(()=>t.classList.remove('on'),3000)}
function beep(){try{const A=window.AudioContext||window.webkitAudioContext;const a=new A();[0,.18].forEach((d,i)=>{const o=a.createOscillator(),g=a.createGain();o.type='triangle';o.frequency.value=i?880:660;g.gain.setValueAtTime(.0001,a.currentTime+d);g.gain.exponentialRampToValueAtTime(.25,a.currentTime+d+.02);g.gain.exponentialRampToValueAtTime(.0001,a.currentTime+d+.16);o.connect(g).connect(a.destination);o.start(a.currentTime+d);o.stop(a.currentTime+d+.2)})}catch(e){}}
function flashTitle(on){clearInterval(titleT);document.title=oldTitle;if(!on)return;let f=false;titleT=setInterval(()=>{f=!f;document.title=f?'Chess challenge!':oldTitle},900)}
function showChallenge(c){ensure();
 pop.innerHTML=`<img src="../head.png" alt=""><div class="t"><b>${esc(c.name)}</b> (${c.elo}) challenges you to a game of chess.<div class="r"><button class="n">Decline</button><button class="y">Accept</button></div><div class="bar"><i></i></div></div>`;
 requestAnimationFrame(()=>{pop.classList.add('on');const i=pop.querySelector('.bar i');i.style.transitionDuration='30s';requestAnimationFrame(()=>i.style.width='0%')});
 pop.querySelector('.y').onclick=()=>accept();pop.querySelector('.n').onclick=()=>decline();
 beep();if(navigator.vibrate)navigator.vibrate([120,80,120]);
 if(document.hidden){flashTitle(true);
  try{if('Notification' in window&&Notification.permission==='granted'){const n=new Notification('Chess challenge',{body:`${c.name} (${c.elo}) challenges you. Tap to answer.`,icon:'../head-icon.png',tag:'bj-chal'});n.onclick=()=>{window.focus();n.close()}}}catch(e){}}
 clearTimeout(popT);popT=setTimeout(()=>{if(incoming===c)decline(true)},30000)}
function hidePop(){clearTimeout(popT);flashTitle(false);if(pop)pop.classList.remove('on')}
function decline(timeout){if(!incoming)return;post({t:'chalNo',to:incoming.from,why:timeout?'timeout':'no'});incoming=null;hidePop()}
function accept(){if(!incoming)return;const c=incoming;incoming=null;hidePop();post({t:'chalYes',to:c.from,game:c.game});
 const info={game:c.game,youAre:c.youAre,name:c.name,elo:c.elo,opp:c.from,at:Date.now()};
 if(typeof window.BJ_onAccept==='function'){window.BJ_onAccept(info);return}
 try{sessionStorage.setItem('bj_accept',JSON.stringify(info))}catch(e){}
 location.href='online.html'}
document.addEventListener('visibilitychange',()=>{if(!document.hidden)flashTitle(false)});
/* ---------- online count on the Find someone tab ---------- */
function badge(){const a=document.querySelector('.ctabs a[href="online.html"]');if(!a)return;let n=a.querySelector('.bjp-n');const c=list().length;
 if(!c){n&&n.remove();return}if(!n){n=document.createElement('span');n.className='bjp-n';a.appendChild(n)}n.textContent=c+' online'}
/* ---------- public API ---------- */
window.BJPresence={
 id,list,
 onChange(f){listeners.push(f);f(list())},
 setStatus(s){status=s;here()},
 start(){connect()},stop(){disconnect()},
 visible,setVisible(v){LSset('bj_show_online',!!v);if(v)connect();else{post({t:'gone'});disconnect()}},
 challenge(to,game,youAre){
  if(pending)return Promise.resolve('waiting');
  return new Promise(res=>{const p=me();
   pending={to,resolve:res};post({t:'chal',to,game,youAre,name:BJP.full(),elo:p.elo,at:Date.now()});
   setTimeout(()=>{if(pending&&pending.to===to){pending=null;post({t:'chalCancel',to,name:BJP.full()});res('timeout')}},32000)})},
 cancel(){if(!pending)return;post({t:'chalCancel',to:pending.to,name:BJP.full()});const p=pending;pending=null;p.resolve('cancelled')},
 alertsOn:()=>'Notification' in window&&Notification.permission==='granted',
 askAlerts(){if(!('Notification' in window))return Promise.resolve('unsupported');return Notification.requestPermission()}
};
addEventListener('pagehide',()=>{if(es&&me().name){try{navigator.sendBeacon(RELAY+TOPIC,JSON.stringify({t:'gone',from:id}))}catch(e){}}});
if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',connect);else connect();
})();

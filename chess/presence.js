/* Big John Chess: who's online + challenges. Runs on every chess page.
   Uses BJNet (net.js). Needs profile.js first. */
(()=>{
if(!window.BJNet)return;
const N=BJNet,id=N.id,FRESH=65000,BEAT=20000;
const LSget=(k,d)=>{try{const v=localStorage.getItem(k);return v==null?d:JSON.parse(v)}catch(e){return d}};
const LSset=(k,v)=>{try{localStorage.setItem(k,JSON.stringify(v))}catch(e){}};
const esc=s=>String(s).replace(/[<&>"]/g,c=>({'<':'&lt;','&':'&amp;','>':'&gt;','"':'&quot;'}[c]));
const players=new Map();let beat=null,status='free',listeners=[],pending=null,incoming=null,started=false;
const visible=()=>LSget('bj_show_online',true);
const SRC=(document.currentScript&&document.currentScript.src)||location.href;
const KINDS={chess:{name:'a game of chess',url:'online.html'},c4:{name:'Connect 4',url:'../connect4/'},bs:{name:'Battleships',url:'../battleships/'},kart:{name:'a John Kart race',url:'../john-kart/?online'}};
const kindNow=()=>window.BJ_KIND||'chess';
const me=()=>window.BJP?BJP.get():{};
function list(o){const now=Date.now();for(const [k,v] of players)if(now-v.at>FRESH)players.delete(k);
 return [...players.entries()].map(([pid,v])=>({id:pid,...v})).filter(p=>o&&o.all||!p.hidden).sort((a,b)=>a.name.localeCompare(b.name))}
function emit(){const l=list();listeners.forEach(f=>{try{f(l)}catch(e){}});badge()}
function here(){const p=me();if(!p.name||!started)return;
 const hidden=!visible();if(hidden&&status==='free'){N.clear('on/'+id);return}
 N.pub('on/'+id,{name:BJP.full(),elo:p.elo,status,hidden,game:kindNow(),seek:status==='searching'?kindNow():null,at:Date.now()},true)}
function start(){
 if(started||!me().name)return;started=true;
 N.setWill('on/'+id);
 N.on('on/+',(m,topic)=>{const pid=topic.split('/').pop();if(pid===id)return;
  if(m._empty){players.delete(pid);emit();return}
  if(typeof m.name!=='string'||Date.now()-(+m.at||0)>FRESH)return;
  players.set(pid,{name:m.name.slice(0,24),elo:Math.round(+m.elo)||800,status:['free','playing','searching'].includes(m.status)?m.status:'free',hidden:!!m.hidden,game:KINDS[m.game]?m.game:'chess',seek:KINDS[m.seek]?m.seek:null,at:+m.at});emit()});
 N.inbox(inbox);
 N.onStatus(n=>{if(n)here()});
 clearInterval(beat);beat=setInterval(()=>{here();emit()},BEAT);
 N.start();here();
}
function inbox(m){
 if(m.t==='chal'){
  if(Date.now()-(+m.at||0)>40000)return;
  if(!me().name)return;
  if(status==='playing'||incoming){N.send(m.from,{t:'chalNo',why:'busy'});return}
  incoming={kind:KINDS[m.kind]?m.kind:'chess',from:m.from,game:String(m.game||'').replace(/[^A-Z0-9]/g,'').slice(0,6),youAre:['white','black','first','second'].includes(m.youAre)?m.youAre:'white',name:String(m.name||'Someone').slice(0,24),elo:Math.round(+m.elo)||800};
  showChallenge(incoming);return}
 if(m.t==='chalCancel'&&incoming&&incoming.from===m.from){hidePop();incoming=null;toast(`${esc(m.name||'They')} cancelled the challenge.`);return}
 if(pending&&m.from===pending.to){
  if(m.t==='chalYes'){const p=pending;pending=null;p.resolve('yes')}
  else if(m.t==='chalNo'){const p=pending;pending=null;p.resolve(m.why==='busy'?'busy':'no')}
 }
}
/* ---------- challenge popup ---------- */
const css=`.bjp-pop{position:fixed;left:50%;bottom:22px;transform:translateX(-50%) translateY(160%);z-index:100;width:min(420px,94vw);background:#fff;color:#1d1416;border-radius:18px;box-shadow:0 20px 60px rgba(0,0,0,.35);padding:16px;display:flex;gap:12px;align-items:flex-start;transition:transform .3s cubic-bezier(.2,1.3,.4,1);font:15px/1.4 Inter,system-ui,sans-serif;border:3px solid #c8102e}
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
 pop.innerHTML=`<img src="../head.png" alt=""><div class="t"><b>${esc(c.name)}</b> challenges you to ${KINDS[c.kind].name}.<div class="r"><button class="n">Decline</button><button class="y">Accept</button></div><div class="bar"><i></i></div></div>`;
 requestAnimationFrame(()=>{pop.classList.add('on');const i=pop.querySelector('.bar i');i.style.transitionDuration='30s';requestAnimationFrame(()=>i.style.width='0%')});
 pop.querySelector('.y').onclick=()=>accept();pop.querySelector('.n').onclick=()=>decline();
 beep();if(navigator.vibrate)try{navigator.vibrate([120,80,120])}catch(e){}
 if(document.hidden){flashTitle(true);
  try{if('Notification' in window&&Notification.permission==='granted'){const n=new Notification('Chess challenge',{body:`${c.name} challenges you to ${KINDS[c.kind].name}. Tap to answer.`,icon:'../head-icon.png',tag:'bj-chal'});n.onclick=()=>{window.focus();n.close()}}}catch(e){}}
 clearTimeout(popT);popT=setTimeout(()=>{if(incoming===c)decline(true)},30000)}
function hidePop(){clearTimeout(popT);flashTitle(false);if(pop)pop.classList.remove('on')}
function decline(timeout){if(!incoming)return;N.send(incoming.from,{t:'chalNo',why:timeout?'timeout':'no'});incoming=null;hidePop()}
function accept(){if(!incoming)return;const c=incoming;incoming=null;hidePop();N.send(c.from,{t:'chalYes',game:c.game});
 const info={kind:c.kind,game:c.game,youAre:c.youAre,name:c.name,elo:c.elo,opp:c.from,at:Date.now()};
 if(typeof window.BJ_onAccept==='function'&&kindNow()===c.kind){window.BJ_onAccept(info);return}
 try{sessionStorage.setItem('bj_accept',JSON.stringify(info))}catch(e){}
 setTimeout(()=>{location.href=new URL(KINDS[c.kind].url,SRC).href},150)}
document.addEventListener('visibilitychange',()=>{if(!document.hidden)flashTitle(false)});
function badge(){const a=document.querySelector('.ctabs a[href="online.html"]');if(!a)return;let n=a.querySelector('.bjp-n');const c=list().length;
 if(!c){n&&n.remove();return}if(!n){n=document.createElement('span');n.className='bjp-n';a.appendChild(n)}n.textContent=c+' online'}
window.BJPresence={
 id,list,
 onChange(f){listeners.push(f);f(list())},
 setStatus(s){status=s;start();here()},
 start,
 visible,setVisible(v){LSset('bj_show_online',!!v);here();emit()},
 KINDS,kind:kindNow,
 challenge(to,game,youAre,kind){
  if(pending)return Promise.resolve('waiting');
  return new Promise(res=>{pending={to,resolve:res};N.send(to,{t:'chal',kind:kind||kindNow(),game,youAre,name:BJP.full(),elo:me().elo,at:Date.now()});
   setTimeout(()=>{if(pending&&pending.to===to){pending=null;N.send(to,{t:'chalCancel',name:BJP.full()});res('timeout')}},32000)})},
 cancel(){if(!pending)return;N.send(pending.to,{t:'chalCancel',name:BJP.full()});const p=pending;pending=null;p.resolve('cancelled')},
 alertsOn:()=>'Notification' in window&&Notification.permission==='granted',
 askAlerts(){if(!('Notification' in window))return Promise.resolve('unsupported');return Notification.requestPermission()}
};
addEventListener('pagehide',()=>{if(started&&status!=='playing')N.clear('on/'+id)});
if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',start);else start();
})();

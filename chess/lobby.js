/* Shared online lobby for Big John games (Connect 4, Battleships).
   Needs profile.js, vendor/mqtt.min.js, net.js, presence.js. Set window.BJ_KIND first.
   BJLobby.mount(el,{kind,title,onStart}) -> onStart({code,iFirst,opp:{name,elo},oppId})
   BJSession(kind,code,oppId,{onMsg,onReady,onLeft,onTimeout}) -> {send,close,ready} */
(()=>{
const N=window.BJNet,P=window.BJPresence;
const esc=s=>String(s).replace(/[<&>"]/g,c=>({'<':'&lt;','&':'&amp;','>':'&gt;','"':'&quot;'}[c]));
const ALPHA='ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const newCode=()=>{let s='';for(const x of crypto.getRandomValues(new Uint8Array(6)))s+=ALPHA[x%ALPHA.length];return s};

/* ---------- one game's private channel ---------- */
window.BJSession=function(kind,code,oppId,h){
 const topic='g/'+kind+'-'+code;let ready=false,closed=false;
 const off=N.on(topic,m=>{if(m._empty||m.from===N.id||m.from!==oppId||closed)return;
  if(m.t==='ready'){if(!ready){ready=true;h.onReady&&h.onReady()}if(!m.ack)N.pub(topic,{t:'ready',ack:1});return}
  if(m.t==='bye'){closed=true;h.onLeft&&h.onLeft();return}
  h.onMsg&&h.onMsg(m)});
 const off2=N.on('on/'+oppId,m=>{if(m._empty&&!closed&&ready){closed=true;h.onLeft&&h.onLeft()}});
 const ping=()=>{if(!ready&&!closed)N.pub(topic,{t:'ready'})};
 N.onStatus(n=>{if(n)ping()});setTimeout(ping,60);
 const iv=setInterval(()=>{if(ready||closed)clearInterval(iv);else ping()},2000);
 const to=setTimeout(()=>{if(!ready&&!closed){closed=true;h.onTimeout&&h.onTimeout()}},25000);
 const bye=()=>{if(!closed)N.pub(topic,{t:'bye'})};addEventListener('pagehide',bye);
 return{send:o=>{if(!closed)N.pub(topic,o)},close(){bye();closed=true;off();off2();clearInterval(iv);clearTimeout(to);removeEventListener('pagehide',bye)},get ready(){return ready},get closed(){return closed}};
};

/* ---------- lobby UI ---------- */
const CSS=`.bjl h3{font:400 20px/1.1 "Archivo Black",Inter,sans-serif;margin:0 0 6px}
.bjl .muted{color:var(--mut);font-size:14px;margin:4px 0}
.bjl .row{display:flex;gap:8px;margin-top:10px;flex-wrap:wrap}
.bjl input{flex:1 1 160px;min-height:46px;border:2px solid var(--line);border-radius:12px;padding:0 12px;background:var(--panel);color:var(--ink);font:inherit}
.bjl button{min-height:46px;border-radius:12px;border:2px solid var(--line);background:var(--panel);color:var(--ink);font:800 15px Inter,system-ui,sans-serif;padding:0 16px;cursor:pointer}
.bjl button.go{background:var(--red);border-color:var(--red);color:#fff}
.bjl button:disabled{opacity:.5;cursor:default}
.bjl .big{flex:1;min-height:54px;font-size:17px}
.bjl .me{font-weight:800;font-size:17px}.bjl .me span{color:var(--mut);font-weight:700}
.bjl ul{list-style:none;padding:0;margin:10px 0 0;display:flex;flex-direction:column;gap:6px;max-height:260px;overflow:auto}
.bjl li{display:flex;align-items:center;gap:8px;padding:7px 10px;border:2px solid var(--line);border-radius:12px;background:var(--panel)}
.bjl li .nm{flex:1;font-weight:700;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.bjl li .st{font-size:12px;color:var(--mut)}
.bjl li button{min-height:36px;padding:0 12px;font-size:14px}
.bjl li.empty{border-style:dashed;color:var(--mut);font-size:14px}
.bjl .dot{width:9px;height:9px;border-radius:50%;background:#1f9d55;flex:none}
.bjl .status{font-weight:800;margin:10px 0 0}
.bjl .sec{border-top:2px solid var(--line);margin-top:14px;padding-top:12px}`;
window.BJLobby={mount(el,o){
 const kind=o.kind;window.BJ_KIND=kind;
 if(!document.getElementById('bjl-css')){const st=document.createElement('style');st.id='bjl-css';st.textContent=CSS;document.head.appendChild(st)}
 el.classList.add('bjl');
 el.innerHTML=`<h3>Play online</h3>
  <div class="who"></div>
  <div class="row"><button class="go big" data-find>Find someone</button></div>
  <div data-searching hidden><p class="status" data-st>Searching…</p><p class="muted" data-cnt></p><div class="row"><button data-stop>Stop searching</button></div></div>
  <div class="sec"><b>Players online</b><p class="muted">Challenge anyone on a Big John game page. They get a pop-up to accept.</p><ul data-list></ul><p class="status" data-cs hidden></p><div class="row" data-cw hidden><button data-cancel>Cancel challenge</button></div></div>`;
 const $=s=>el.querySelector(s);
 let searching=false,matching=null,timer=null,t0=0,started=false;
 const go=info=>{if(started)return;started=true;stop();o.onStart(info)};
 function who(){const p=BJP.get();
  if(p.name){$('.who').innerHTML=`<p class="me">${esc(p.name)} <span>${p.auto?'':'#'+p.tag}</span></p><p class="muted">This is the username other players see. <a href="../avatar/" style="color:var(--red)">Change it in Your John</a></p>`;return}
  $('.who').innerHTML=`<p class="muted">Pick a username first (3–16 letters, numbers or _). A #number is added so it’s unique.</p><div class="row"><input maxlength="16" placeholder="e.g. ChessGoblin" autocomplete="off"><button class="go">Save</button></div><p class="muted" data-err></p>`;
  const inp=$('.who input');const save=()=>{const e=BJP.setName(inp.value);if(e){$('[data-err]').textContent=e;return}who();P.start();list(P.list())};
  $('.who button').onclick=save;inp.onkeydown=e=>{if(e.key==='Enter')save()}}
 function need(){if(BJP.get().name)return true;const i=$('.who input');i&&i.focus();$('[data-err]')&&($('[data-err]').textContent='Pick a username first.');return false}
 function list(ps){const ul=$('[data-list]');
  if(!BJP.get().name){ul.innerHTML='<li class="empty">Pick a username to see who’s online.</li>';return}
  if(!ps.length){ul.innerHTML='<li class="empty">Nobody else is on the Big John game pages right now.</li>';return}
  const G={chess:'chess',c4:'Connect 4',bs:'Battleships',kart:'John Kart'};
  ul.innerHTML=ps.map(p=>`<li><span class="dot" style="${p.status==='playing'?'background:#d9a520':''}"></span><span class="nm">${esc(p.name)}</span><span class="st">${p.status==='playing'?'in a game':p.status==='searching'?'searching':'on '+G[p.game]}</span>${p.status==='playing'?'':`<button data-ch="${p.id}">Challenge</button>`}</li>`).join('');
  ul.querySelectorAll('[data-ch]').forEach(b=>b.onclick=()=>challenge(b.dataset.ch))}
 async function challenge(pid){if(!need()||started)return;const p=P.list().find(x=>x.id===pid);if(!p)return;
  const code=newCode(),iFirst=Math.random()<.5;
  $('[data-cs]').hidden=false;$('[data-cw]').hidden=false;$('[data-cs]').textContent=`Challenge sent to ${p.name}. Waiting…`;
  el.querySelectorAll('[data-ch]').forEach(b=>b.disabled=true);
  const r=await P.challenge(pid,code,iFirst?'second':'first',kind);
  $('[data-cw]').hidden=true;el.querySelectorAll('[data-ch]').forEach(b=>b.disabled=false);
  if(r==='yes'){$('[data-cs]').hidden=true;go({code,iFirst,opp:{name:p.name,elo:p.elo},oppId:pid});return}
  $('[data-cs]').textContent=r==='no'?`${p.name} said no this time.`:r==='busy'?`${p.name} is busy right now.`:r==='timeout'?`${p.name} didn’t answer.`:r==='cancelled'?'Challenge cancelled.':'Wait for your last challenge first.'}
 $('[data-cancel]').onclick=()=>P.cancel();
 const seekers=()=>P.list({all:true}).filter(p=>p.status==='searching'&&p.seek===kind);
 function find(){if(!need()||started)return;searching=true;P.setStatus('searching');$('[data-find]').disabled=true;$('[data-searching]').hidden=false;t0=Date.now();matching=null;tick();clearInterval(timer);timer=setInterval(tick,2000)}
 function tick(){const s=seekers(),n=s.length;
  $('[data-cnt]').textContent=n?`${n} other player${n>1?'s':''} searching right now.`:'Nobody else is searching yet. Keep this page open, or send a friend the link.';
  if(!matching)$('[data-st]').textContent=N.open?`Searching… ${Math.round((Date.now()-t0)/1000)}s`:'Can’t reach the game servers yet. Retrying…';
  if(matching||!n)return;
  const c=s.sort((a,b)=>a.at-b.at)[0];if(c.id<N.id)return;
  const code=newCode(),iFirst=Math.random()<.5;matching={id:c.id,code,iFirst,opp:{name:c.name,elo:c.elo}};
  $('[data-st]').textContent=`Found ${c.name}. Connecting…`;
  N.send(c.id,{t:'match',kind,game:code,youAre:iFirst?'second':'first',name:BJP.full(),elo:BJP.get().elo});
  const mid=c.id;setTimeout(()=>{if(matching&&matching.id===mid&&!started){matching=null}},8000)}
 function stop(){searching=false;clearInterval(timer);if(!started)P.setStatus('free');$('[data-find]').disabled=false;$('[data-searching]').hidden=true}
 N.inbox(m=>{if(m.kind!==kind)return;
  if(m.t==='matched'&&matching&&m.from===matching.id&&!started){const x=matching;go({code:x.code,iFirst:x.iFirst,opp:x.opp,oppId:x.id});return}
  if(m.t==='match'){if(!searching||matching||started){N.send(m.from,{t:'matchNo',kind});return}
   matching={id:m.from};N.send(m.from,{t:'matched',kind});
   go({code:String(m.game).replace(/[^A-Z0-9]/g,'').slice(0,6),iFirst:m.youAre==='first',opp:{name:String(m.name||'Opponent').slice(0,24),elo:Math.round(+m.elo)||800},oppId:m.from});return}
  if(m.t==='matchNo'&&matching&&m.from===matching.id)matching=null});
 $('[data-find]').onclick=find;$('[data-stop]').onclick=stop;
 window.BJ_onAccept=info=>{if(started)return;go({code:info.game,iFirst:info.youAre==='first',opp:{name:info.name,elo:info.elo},oppId:info.opp})};
 who();P.onChange(list);
 try{const a=JSON.parse(sessionStorage.getItem('bj_accept')||'null');if(a&&a.kind===kind&&Date.now()-a.at<20000){sessionStorage.removeItem('bj_accept');setTimeout(()=>window.BJ_onAccept(a),150)}}catch(e){}
 return{reset(){started=false;matching=null;P.setStatus('free')},playing(){P.setStatus('playing')},free(){P.setStatus('free')},find}
}};
})();

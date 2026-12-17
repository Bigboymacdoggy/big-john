/* Big John Chess networking.
   Talks MQTT over secure WebSockets to several free public brokers at once and
   ignores duplicates, so two players meet as long as they share any one broker.
   Needs vendor/mqtt.min.js (MQTT.js, MIT). */
(()=>{
const NS='bigjohn-chess-7f3a/';
const BROKERS=window.BJ_BROKERS||[
 {url:'wss://broker.hivemq.com:8884/mqtt'},
 {url:'wss://broker.emqx.io:8084/mqtt'},
 {url:'wss://public.cloud.shiftr.io',username:'public',password:'public'}
];
const ss=(k,v)=>{try{if(v===undefined)return sessionStorage.getItem(k);sessionStorage.setItem(k,v)}catch(e){return null}};
let id=ss('bj_tab_id');if(!id){id=(crypto.randomUUID?crypto.randomUUID():String(Math.random()).slice(2)+Date.now()).replace(/-/g,'').slice(0,10);ss('bj_tab_id',id)}
const subs=new Map();   // full topic -> Set(cb)
const seen=new Map();   // message uid -> time (dedupe across brokers)
const retainedCache=new Map(); // topic -> last payload string (so late subscribers on any broker agree)
let clients=[],openCount=0,statusCbs=[];
const uid=()=>Math.random().toString(36).slice(2,10)+Date.now().toString(36);
const dbg=(...a)=>{if(/[?&]debug/.test(location.search))console.log('[net]',...a)};
function setStatus(){statusCbs.forEach(f=>{try{f(openCount)}catch(e){}})}
function deliver(topic,str){
 let m;try{m=JSON.parse(str)}catch(e){return}
 if(!m||typeof m!=='object')return;
 if(m._u){if(seen.has(m._u))return;seen.set(m._u,Date.now());if(seen.size>4000){const cut=Date.now()-120000;for(const [k,t] of seen)if(t<cut)seen.delete(k)}}
 for(const [pat,set] of subs){if(match(pat,topic))set.forEach(cb=>{try{cb(m,topic)}catch(e){console.error(e)}})}
}
function match(pat,topic){if(pat===topic)return true;const p=pat.split('/'),t=topic.split('/');
 for(let i=0;i<p.length;i++){if(p[i]==='#')return true;if(p[i]!=='+'&&p[i]!==t[i])return false}return p.length===t.length}
let will=null;
function start(){
 if(clients.length||!window.mqtt)return;
 BROKERS.forEach(b=>{
  const opts={clientId:'bj_'+id+'_'+Math.random().toString(36).slice(2,6),clean:true,keepalive:30,reconnectPeriod:4000,connectTimeout:8000,protocolVersion:4};
  if(b.username){opts.username=b.username;opts.password=b.password}
  if(will)opts.will={topic:NS+will.topic,payload:'',retain:true,qos:0};
  let c;try{c=mqtt.connect(b.url,opts)}catch(e){dbg('connect throw',b.url,e);return}
  const st={c,open:false,url:b.url};clients.push(st);
  c.on('connect',()=>{dbg('open',b.url);if(!st.open){st.open=true;openCount++;setStatus()}
   for(const pat of subs.keys())c.subscribe(pat,{qos:0});
   for(const [t,p] of retainedCache)if(t.startsWith(NS))c.publish(t,p,{retain:true,qos:0})});
  c.on('close',()=>{if(st.open){st.open=false;openCount--;setStatus()}});
  c.on('error',e=>dbg('error',b.url,e&&e.message));
  c.on('message',(topic,buf)=>{const s=buf.toString();if(!s){deliver(topic,JSON.stringify({_empty:true,from:topic.split('/').pop()}));return}deliver(topic,s)});
 });
}
function pub(topic,obj,retain){
 const full=NS+topic;obj=Object.assign({},obj,{from:id,_u:uid()});const s=JSON.stringify(obj);
 if(retain)retainedCache.set(full,s);
 clients.forEach(st=>{if(st.open)st.c.publish(full,s,{retain:!!retain,qos:0})});
 return openCount>0}
function clear(topic){const full=NS+topic;retainedCache.delete(full);clients.forEach(st=>{if(st.open)st.c.publish(full,'',{retain:true,qos:0})})}
function on(topic,cb){const full=NS+topic;let set=subs.get(full);
 if(!set){set=new Set();subs.set(full,set);clients.forEach(st=>{if(st.open)st.c.subscribe(full,{qos:0})})}
 set.add(cb);start();
 return()=>{set.delete(cb);if(!set.size){subs.delete(full);clients.forEach(st=>{if(st.open)st.c.unsubscribe(full)})}}}
window.BJNet={id,NS,start,pub,clear,on,
 inbox:cb=>on('u/'+id,(m,t)=>{if(m.from!==id)cb(m,t)}),
 send:(toId,obj)=>pub('u/'+toId,obj,false),
 setWill(topic){will={topic}},
 get open(){return openCount>0},
 onStatus(f){statusCbs.push(f);f(openCount)},
 close(){clients.forEach(st=>{try{st.c.end(true)}catch(e){}})}
};
})();

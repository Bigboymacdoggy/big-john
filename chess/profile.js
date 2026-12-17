/* Big John chess profile: a username (with a #tag so it's unique) and an Elo rating.
   Stored on this device only. Shared by the chess pages and the home page. */
(function(){
 const KEY='bj_profile';
 const BAD=['fuck','shit','cunt','nigg','fag','bitch','slut','whore','rape','nazi','hitler','penis','dick','porn','twat','wank','cock','piss','sex','retard','spaz','kkk','isis','pedo','paedo','tits','boob','anal','arse','bastard','bollock','wog','paki','chink','coon','dyke','tranny','kys','kill'];
 function load(){try{return JSON.parse(localStorage.getItem(KEY))||null}catch(e){return null}}
 function save(p){try{localStorage.setItem(KEY,JSON.stringify(p))}catch(e){}}
 function tag(){return String(1000+Math.floor(Math.random()*9000))}
 function check(name){
  name=String(name||'').trim();
  if(!/^[A-Za-z0-9_]{3,16}$/.test(name))return'Use 3 to 16 letters, numbers or underscores.';
  const l=name.toLowerCase().replace(/[_0-9]/g,m=>({'0':'o','1':'i','3':'e','4':'a','5':'s','7':'t','_':''})[m]||m);
  if(BAD.some(b=>l.includes(b)))return'Pick a different name.';
  if(/^(big_?john|admin|mod|moderator|official)$/i.test(name))return'That name is reserved.';
  return'';
 }
 /* everyone gets a name: until you pick one it's Noname plus some numbers */
 function get(){let p=load();if(!p){p={name:'',tag:tag(),elo:800,games:0,w:0,l:0,d:0}}if(!p.name){p.name='Noname'+String(1000+Math.floor(Math.random()*9000));p.auto=true;save(p)}return p}
 const BJP={
  get,check,
  setName(name){const e=check(name);if(e)return e;const p=get();p.name=name.trim();p.auto=false;save(p);return''},
  isAuto(){return !!get().auto},
  retag(){const p=get();p.tag=tag();save(p);return p.tag},
  full(){const p=get();return p.auto?p.name:p.name+'#'+p.tag},
  /* Standard Elo: K=40 for your first 20 games, then 24. score: 1 win, 0.5 draw, 0 loss */
  update(oppElo,score){const p=get();const exp=1/(1+Math.pow(10,(oppElo-p.elo)/400));const K=p.games<20?40:24;
   const before=p.elo;p.elo=Math.max(100,Math.round(p.elo+K*(score-exp)));p.games++;if(score===1)p.w++;else if(score===0)p.l++;else p.d++;save(p);return p.elo-before}
 };
 window.BJP=BJP;
})();

/* Big John slang decoder: internet and UK slang -> plain English, with meaning and mood (-1 bad, 0 neutral, 1 good) */
window.BJSLANG=(()=>{
 const S={
 // greetings and questions
 wsp:['what is up','What’s up?',0],wsup:['what is up','What’s up?',0],sup:['what is up','What’s up?',0],wassup:['what is up','What’s up?',0],wazzup:['what is up','What’s up?',0],wagwan:['what is going on','What’s going on? (from Jamaican Patois, common in UK slang)',0],wag1:['what is going on','What’s going on?',0],
 nm:['not much','not much',0],nmu:['not much what about you','not much, you?',0],nun:['nothing','nothing',0],wsg:['what is good','What’s good? (another way to say hi)',0],wyd:['what are you doing','What are you doing?',0],wya:['where are you','Where are you?',0],wbu:['what about you','What about you?',0],hbu:['how about you','How about you?',0],hru:['how are you','How are you?',0],hyd:['how are you doing','How are you doing?',0],
 yo:['hello','A casual hello',0],ello:['hello','Hello',0],heyy:['hey','Hey',0],hii:['hi','Hi',0],
 // abbreviations
 u:['you','you',0],ur:['your','your / you’re',0],r:['are','are',0],y:['why','why',0],pls:['please','please',0],plz:['please','please',0],thx:['thanks','thanks',1],ty:['thank you','thank you',1],tysm:['thank you so much','thank you so much',1],np:['no problem','no problem',0],
 idk:['i do not know','I don’t know',0],idc:['i do not care','I don’t care',-1],ikr:['i know right','I know, right?',1],imo:['in my opinion','in my opinion',0],imho:['in my opinion','in my humble opinion',0],tbh:['to be honest','to be honest',0],ngl:['not going to lie','not gonna lie (to be honest)',0],fr:['for real','for real (seriously)',0],frfr:['for real','for real, for real (very seriously)',0],
 rn:['right now','right now',0],atm:['at the moment','at the moment',0],btw:['by the way','by the way',0],omg:['oh my god','oh my god (surprise)',0],omd:['oh my days','oh my days (surprise, UK)',0],smh:['shaking my head','shaking my head (disappointment)',-1],fml:['my life is awful','I’m having an awful time (rude)',-1],
 lol:['haha','laughing out loud',1],lmao:['haha','laughing a lot',1],lmfao:['haha','laughing really hard (rude)',1],rofl:['haha','rolling on the floor laughing',1],xd:['haha','a laughing face',1],
 brb:['be right back','be right back',0],gtg:['got to go','got to go',0],g2g:['got to go','got to go',0],gn:['goodnight','goodnight',0],gm:['good morning','good morning',1],ttyl:['talk to you later','talk to you later',0],
 dm:['message','a private message',0],irl:['in real life','in real life',0],afk:['away','away from keyboard',0],nvm:['never mind','never mind',0],ofc:['of course','of course',0],ong:['on god','I swear it’s true',0],istg:['i swear','I swear to god',0],
 bc:['because','because',0],cuz:['because','because',0],coz:['because','because',0],tho:['though','though',0],rly:['really','really',0],prob:['probably','probably',0],sm:['so much','so much',0],
 // reactions
 w:['win','a win (something good)',1],l:['loss','a loss (something bad)',-1],dub:['win','a win',1],bet:['okay','okay / deal / sounds good',1],ight:['alright','alright',0],aight:['alright','alright',0],kk:['okay','okay',0],k:['okay','okay',0],
 cap:['a lie','a lie',-1],nocap:['honestly','no lie, honestly',0],facts:['true','that’s true',1],valid:['fair','fair / reasonable',1],based:['respectable','saying what you really think, in a respectable way',1],
 slay:['did amazingly','did amazingly',1],slayed:['did amazingly','did amazingly',1],ate:['did amazingly','did something really well (“ate and left no crumbs”)',1],bussin:['really good','really good (especially food)',1],fire:['amazing','amazing',1],lit:['exciting','exciting / great',1],goated:['the best','the greatest of all time',1],goat:['the best','Greatest Of All Time',1],
 mid:['average','average / not that good',-1],trash:['bad','really bad',-1],cringe:['embarrassing','embarrassing / awkward',-1],sus:['suspicious','suspicious',-1],salty:['annoyed','bitter or annoyed',-1],pressed:['annoyed','upset or bothered',-1],tilted:['annoyed','frustrated (often from gaming)',-1],
 cooked:['doomed','in big trouble / doomed',-1],finished:['doomed','in big trouble',-1],dead:['laughing','laughing really hard',1],weak:['laughing','laughing a lot (UK)',1],crying:['laughing','laughing so much you’re crying (usually)',1],
 vibe:['mood','a mood or atmosphere',1],vibing:['relaxing','relaxing and having a good time',1],chill:['relaxed','relaxed',1],calm:['fine','fine / no problem (UK)',1],safe:['thanks','thanks / see you / cool (UK)',1],
 lowkey:['a bit','a bit / secretly',0],highkey:['really','really / openly',0],deadass:['seriously','seriously',0],literally:['really','really',0],
 rizz:['charm','charm, being good at chatting someone up',1],delulu:['unrealistic','delusional, having unrealistic hopes (jokingly)',0],ick:['turn-off','something that suddenly puts you off someone',-1],era:['phase','a phase of your life (“my revision era”)',0],npc:['boring person','someone who acts like a background video-game character',-1],
 aura:['coolness','how cool someone seems',1],yap:['talk a lot','talk a lot about nothing',0],yapping:['talking a lot','talking a lot about nothing',0],glaze:['overpraise','praise someone way too much',0],glazing:['overpraising','praising someone way too much',0],
 brainrot:['silly internet stuff','silly internet content that melts your brain',0],skibidi:['silly','a meme word from the “Skibidi Toilet” videos; basically means nothing',0],sigma:['lone wolf','a meme for an independent “lone wolf” type',0],ohio:['weird','meme slang for strange or cursed',-1],gyatt:['wow','an exclamation of surprise',0],
 touchgrass:['go outside','go outside and take a break from the internet',0],ratio:['outdone','when a reply gets more likes than the original post',0],stan:['be a big fan','be a huge fan of someone',1],simp:['too keen','someone who does too much for someone they fancy',0],
 // UK slang
 innit:['is it not','isn’t it (agreeing)',0],bruv:['friend','mate / brother',0],bro:['friend','mate',0],fam:['friend','close friend',0],mandem:['friends','group of friends',0],gyaldem:['girls','group of girls',0],bredrin:['friend','friend',0],
 peng:['great','attractive / really good',1],bare:['lots of','a lot of / very',0],allow:['forget','forget it / don’t bother',0],long:['tiring','boring or a hassle',-1],moist:['lame','lame',-1],dench:['great','great',1],sick:['amazing','amazing',1],buzzing:['excited','really excited',1],gassed:['excited','really excited or proud',1],
 bait:['obvious','obvious',0],peak:['unlucky','unlucky / bad (UK)',-1],wasteman:['useless person','a useless person',-1],mug:['fool','a fool',-1],gutted:['disappointed','really disappointed',-1],knackered:['tired','really tired',-1],skint:['broke','having no money',-1],chuffed:['pleased','really pleased',1],
 mint:['great','great',1],proper:['really','really',0],reem:['great','great',1],bless:['thanks','thanks / take care',1],wavey:['tipsy','dizzy or tipsy',0],shook:['shocked','shocked or scared',-1],hench:['muscly','strong and muscly',1],
 };
 S['no cap']=S.nocap;S['touch grass']=S.touchgrass;S['allow it']=['forget it','forget it / stop it (UK)',0];S['its giving']=['it seems like','it has the vibe of',0];S["it's giving"]=S['its giving'];S['main character']=['the star','acting like the star of the show',1];S['hits different']=['feels special','feels better than usual',1];S['say less']=['okay','say no more, I’m in',1];S['i oop']=['oops','oops / shocked',0];S['on god']=S.ong;
 const EMO=[[/💀|☠️/g,' haha ',1,'skull (dying of laughter)'],[/😂|🤣|😹/g,' haha ',1,'laughing'],[/😭/g,' crying ',0,'loud crying (often laughing)'],[/❤️|❤|😍|🥰|😊|🙂|👍|🔥|💯|😁|😃|🥳/g,' good ',1,'happy'],[/😢|😞|😔|💔|☹️|🙁|😩|😫/g,' sad ',-1,'sad'],[/😡|🤬|😠/g,' angry ',-1,'angry'],[/🤔/g,' hmm ',0,'thinking'],[/👋/g,' hello ',0,'wave']];
 const POS=new Set('good great amazing awesome happy fun love excited nice cool best brilliant fantastic perfect glad yay win won passed proud lovely sweet beautiful funny laugh fine pleased relaxed chuffed buzzing gassed haha'.split(' '));
 const NEG=new Set('bad sad awful terrible hate angry annoyed tired failed fail lost lose worst boring bored upset worried stressed scared hurt ill sick doomed trouble disappointed broke lonely crying cry rubbish horrible depressed anxious gutted knackered skint shook dead died death doomed loss exhausted grounded dumped ugh'.split(' '));
 function squash(w){return w.replace(/(.)\1{2,}/g,'$1$1')}
 function lookupKey(w){if(S[w])return w;const s2=squash(w);if(S[s2])return s2;const s1=w.replace(/(.)\1+/g,'$1');if(S[s1])return s1;return null}
 const SOFT=new Set('dead crying sick long calm safe allow bare proper literally finished weak fire trash w l k ate cooked mint mug bait era vibe chill cap valid facts goat aura peak salty pressed mid based yap stan ohio bless lit dub dm peng sus cringe moist dench reem long shook wavey hench mug crying gutted lowkey highkey sigma ratio simp ick'.split(' '));
 function normalize(raw){
  let t=' '+String(raw).replace(/[’]/g,"'")+' ';const used=[];let mood=0;const add=(k)=>{used.push(k);mood+=S[k]?S[k][2]:0};
  EMO.forEach(([re,rep,m,desc])=>{if(re.test(t)){t=t.replace(re,rep);mood+=m;used.push(desc)}});
  t=t.toLowerCase().replace(/(\w)\1{2,}/g,'$1$1');
  for(const k of Object.keys(S).filter(k=>k.includes(' '))){const re=new RegExp('\\b'+k.replace(/'/g,"'?")+'\\b','g');if(re.test(t)){t=t.replace(re,' '+S[k][0]+' ');add(k)}}
  t=t.replace(/\b(i'?m|im|we'?re|were|we are|i am|so|proper|absolutely|actually|literally|lowkey|kinda|totally|fully|deffo|defo)\s+(cooked|finished)\b/g,(m,a,b)=>{add(b);return a+' doomed'});
  t=t.replace(/^\s*(i'?m |im )?(dead|deadd|weak|crying|dying)(\s+haha)*\s*$/g,(m,a,b)=>{add(b==='dying'?'dead':b);return ' haha '});
  t=t.replace(/\b(that'?s|thats|it'?s|its|this is|this|that|so|lowkey|kinda|bit|well|proper|actually)\s+(fire|lit|peng|sick|mint|bussin|dench|reem|peak|mid|trash|cringe|sus|long|moist|bait|valid|based|goated|cap)\b/g,(m,a,b)=>{add(b);return a+' '+S[b][0]});
  const words=t.trim().split(/\s+/).filter(Boolean);
  if(words.length<=2&&words.every(w=>lookupKey(w.replace(/[^a-z0-9']/g,'')))){t=words.map(w=>{const k=lookupKey(w.replace(/[^a-z0-9']/g,''));add(k);return S[k][0]}).join(' ')}
  else t=t.split(/(\s+|[.,!?;:]+)/).map(w=>{if(!/^[a-z0-9']+$/.test(w))return w;const k=lookupKey(w);if(k&&!SOFT.has(k)){add(k);return S[k][0]}return w}).join('');
  let norm=t.replace(/\s+/g,' ').trim();
  norm.split(/\W+/).forEach(w=>{if(POS.has(w))mood+=.5;if(NEG.has(w))mood-=.5});
  if(/\b(not|never|no)\s+(good|great|fun|happy|nice|okay|fine)\b/.test(norm))mood-=1.5;
  return{norm,used:[...new Set(used)],mood,slangy:used.length>0}}
 function meaning(term){const k=lookupKey(String(term).toLowerCase().trim());return k?{term:k,mean:S[k][1],mood:S[k][2]}:null}
 return{normalize,meaning,dict:S,POS,NEG};
})();
if(typeof module!=='undefined')module.exports=window.BJSLANG;

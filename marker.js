/* Examiner 2.0: a built-in marking engine that runs in the browser. No external AI.
   Reads answers sentence by sentence, matches meaning through a concept knowledge base,
   spots contradictions, applies command-word rules and level caps like a real examiner,
   and coaches with hints and targeted next steps. */
const MARKER=(()=>{
 const STOP=new Set(('a an the and or but of to in on at by for with from as is are was were be been being it its this that these those there their they them he she his her you your we our i me my not no yes do does did done have has had having will would can could may might must should shall also very more most less least much many some any each every other another such than then so if when while which who whom whose what why how where into onto over under about above below between through during before after again further once here all both few own same too just only up down out off e.g eg etc ie i.e one two three four five first second third way ways thing things something someone people person lot lots get gets got make makes made use uses used using show shows shown explain explains describe outline evaluate discuss state give identify write answer question mark marks point points').split(' '));
 const NEG=new Set('not no never without cannot cant dont doesnt didnt isnt arent wasnt werent wont wouldnt shouldnt couldnt neither nor unable lacks lack hardly fails'.split(' '));
 const DOWN=/\b(reduc|decreas|lower|less|fewer|prevent|stop|avoid|without|limit|cut|lack|no longer|minimi|eliminat|remov|unable|cannot|can.?t|never)/i;
 const GROUPS=[
  ['increase','rise','grow','raise','higher','boost','improve','greater','gain'],
  ['decrease','fall','drop','reduce','lower','decline','cut','weaken','fewer','shrink'],
  ['cause','lead','result','produce','trigger','create','bring'],
  ['effect','impact','consequence','outcome','influence'],
  ['important','significant','major','key','crucial','vital','main','central'],
  ['problem','issue','difficulty','limitation','weakness','drawback','disadvantage','flaw','criticism'],
  ['benefit','advantage','strength','positive','pro','merit','help'],
  ['fast','quick','rapid','speed','faster','quicker','swift','immediate','instant','instantly','quickly'],
  ['slow','slower','delay','lag'],
  ['cheap','inexpensive','affordable','low-cost','lowcost'],
  ['expensive','costly','cost','price','money','financial','budget'],
  ['secure','security','safe','safer','safety','protect','protection'],
  ['steal','theft','stolen','intercept','hack','breach'],
  ['law','legislation','act','legal','statute'],
  ['study','research','experiment','investigation','evidence','finding','findings'],
  ['participant','subject','sample'],
  ['behaviour','behavior','action','conduct'],
  ['recall','remember','retrieval','retrieve'],
  ['woman','women','female','girl'],
  ['man','men','male','boy'],
  ['king','monarch','crown','ruler','royal'],
  ['war','conflict','fighting','battle'],
  ['government','regime','administration'],
  ['power','control','dominance'],
  ['violent','violence','aggression','aggressive'],
  ['writer','author','poet','playwright','dramatist','novelist'],
  ['reader','audience','spectator','viewer'],
  ['shows','suggests','implies','presents','portrays','depicts','reveals','conveys'],
  ['user','customer','client','staff','employee','worker'],
  ['data','information','record','records','details'],
  ['access','enter','login','log'],
  ['internet','online','web'],
  ['device','computer','machine','hardware'],
  ['software','program','application','app'],
  ['wrong','incorrect','mistake','error','inaccurate'],
  ['correct','right','accurate','accurately','correctly','exact'],
  ['old','previous','earlier','prior','existing'],
  ['new','recent','later','newer','latest'],
  ['big','large','huge','massive'],
  ['small','little','tiny','short'],
  ['many','lots','several','multiple','numerous'],
  ['believe','think','feel','assume','consider','reckon'],
  ['always','constantly','continuously','continually','24/7']
 ];
 /* Concept knowledge base: each line is one idea and the ways students express it.
    Phrases are matched in order; a trailing * matches any ending. */
 const CONCEPTS=`
encrypt*|cipher*|scrambl*|ciphertext|unreadable without key|https|ssl|tls
decrypt*|unscrambl*|decod*|decryption key|the right key|the correct key|unlock the data
malware|virus*|worm|trojan*|ransomware|spyware|adware|keylogger*|malicious software|malicious code
phishing|fake email*|spoof*|scam email*|scam message*|fraudulent email*|pretend* to be|impersonat*
social engineering|manipulat* people|trick* people|trick* staff|trick* user*|human error|pretexting|vishing|smishing|baiting|shoulder surfing
firewall*|filter* traffic|block* traffic|packet filter*|block* unauthorised
authenticat*|password*|biometric*|fingerprint*|face id|two factor|2fa|mfa|multi factor|verify identity|verif* who
backup*|back up|backed up|get it back|get them back|get its systems|data back|bring back|copy of the data|copies of data|restore*|recover*|redundan*|mirror*
cloud|remote server*|online storage|hosted|saas|iaas|paas|data cent*|third party server*
bandwidth|data rate|throughput|transfer rate|transfer speed|mbps|gbps|speed of connection
latency|delay*|lag|ping|response time
wireless|wi fi|wifi|bluetooth|radio wave*|wlan|4g|5g|mobile data|cellular|infrared
wired|cable*|ethernet|fibre|fiber|copper|twisted pair|coaxial
embedded|dedicated function|single purpose|built into|built in|microcontroller*|specific task*
screen reader*|text to speech|read* aloud|speech synthes*|narrator software
magnif*|enlarg*|zoom*|large text|bigger text
braille|tactile
speech recognition|voice recognition|speech to text|dictation|voice control|voice command*|talk to
storage|capacity|gigabyte*|terabyte*|gb|tb|hard drive*|hard disk*|ssd*|hdd*|disk space
processor*|cpu|clock speed|cores|ghz
ram|primary memory|volatile memory
portab*|lightweight|carry it|carried|easy to move|small size|compact
battery|battery life|charg*|power consumption|low power|energy efficient|uses little power|power use|hardly any electricity|little electricity|not much electricity|uses little energy|low energy|hardly any power
gdpr|data protection act|dpa|data protection|personal data law*|uk gdpr
computer misuse act|cma|unauthori?ed access|without permission
copyright*|cdpa|copyright designs and patents|intellectual property|piracy|pirat*|licen?e*
equality act|accessib*|disabled user*|inclusive|reasonable adjustment*
digital divide|unequal access|without internet access|cannot afford|rural area*
e waste|ewaste|carbon footprint|energy use|recycl*|sustainab*|landfill|environmental impact
privacy|private|personal information|track*|surveillance|monitor*|profil*|being watched
collaborat*|work together|working together|shared document*|real time editing|edit at the same time|share files|file sharing|same document|at the same time|at once|simultaneous*|together on
remote work*|work from home|working from home|teleworking|flexible working|anywhere with internet
dos|ddos|denial of service|flood* the server|overload* the server|too many requests
availab*|uptime|24 7|anytime|any time|around the clock|always on|never sleeps|any hour|day or night|all hours|at night|3am|middle of the night|out of hours
scalab*|scale up|scale down|add more storage|increase capacity easily|grow with the business
subscription*|monthly fee*|pay as you go|ongoing cost*|annual fee*|recurring cost*
internet connection|requires connection|need* internet|offline|no connection|connection drops|outage*
router*|direct* packets|forward* packets|between networks
switch*|connects devices on|within a lan
lan|wan|pan|local area network|wide area network|personal area network
update*|patch*|security fix*|latest version
validat*|presence check|format check|range check|length check|lookup check|check digit|type check
compress*|codec*|smaller file*|reduce* file size|lossy|lossless
real time|immediately|instantly|within a guaranteed time|guaranteed time|no delay*
iot|internet of things|smart device*|smart home|connected device*
artificial intelligence|machine learning|chatbot*|ai system*|algorithm*
loyalty card*|transactional data|purchase history|shopping habits|buying habits
targeted offer*|personalis* offer*|targeted advert*|vouchers|personalised marketing
remote desktop|remote access|control a user* computer|control the computer remotely|take control
downtime|systems are down|cannot work|lost productivity|out of action
single point of failure|one switch|one server|if it fails everyone
conform*|go along with the majority|follow* the group|fit in|majority influence|same as the group|change* their answer
normative|nsi|fit in|fitting in|be part of the group|be liked|to be accepted|social approval|avoid rejection|fear of rejection|ridicul*|belong
informational|isi|know better|knows better|knowing better|better informed|more knowledge|they are correct|believe others are right|others are right|want to be right|unsure|uncertain*|ambiguous|knowledge of others
complian*|public change|publicly agree*|privately disagree*|outward*|go along publicly|temporary change
internalis*|private change|genuinely believe*|accept their views|permanent change|privately agree*
obedien*|obey*|follow orders|following orders|instructions from|orders from
agentic|agent of|acting on behalf|act on behalf|not responsible|no responsibility|shift responsibility|blame the authority
autonomous|own actions|responsible for their own|free to act
legitima*|legitimate authority|position of power|hierarchy|social hierarchy
authoritarian personality|f scale|rigid thinking|harsh parenting|obedient to authority|scapegoat*
minority influence|consistency|consistent|commitment|flexibility|snowball|augmentation
milgram|electric shock*|shock*|450 volt*|450v|65 percent|65%|teacher and learner
asch|line judgement*|line length*|comparison lines|37 percent|37%|confederate*
working memory model|wmm|central executive|phonological loop|visuo spatial sketchpad|episodic buffer|inner scribe|visual cache|articulatory process|phonological store|inner voice|inner ear
multi store model|msm|sensory register|short term memory|long term memory|stm|ltm|rehearsal|rehears*
capacity|7 2|7±2|seven plus or minus two|miller|chunk*|items
duration|18 30 seconds|18 seconds|30 seconds|how long|trigram*|peterson
interference|proactive|retroactive|old information|new information|disrupt*|similar memories
retrieval failure|cue dependent|context dependent|state dependent|absence of cues|lack of cues|cues
eyewitness testimony|ewt|leading question*|post event discussion|misleading information
cognitive interview|report everything|reinstate the context|reinstate context|mental reinstatement|reverse order|reverse the order|change perspective|change of perspective
attachment|bond|emotional tie|caregiver*|infant|reciprocity|interactional synchrony
strange situation|separation anxiety|stranger anxiety|reunion behaviour|secure base|ainsworth
insecure avoidant|insecure resistant|type a|type b|type c|secure attachment
bowlby|monotropy|one primary attachment|one special attachment|critical period|sensitive period|internal working model|template for future relationships|social releaser*|cute features
maternal deprivation|separation from mother|44 thieves|affectionless psychopathy
romanian orphan*|romanian institution*|institutionali?ation|rutter|era study|disinhibited attachment|adopted before 6 months|adopted after 6 months
cultural variation*|van ijzendoorn|kroonenberg|meta analysis|32 studies|8 countries|eight countries|imposed etic
lorenz|imprint*|geese|goslings|harlow|monkeys|contact comfort
neuron*|sensory neuron*|relay neuron*|motor neuron*
synap*|presynaptic|postsynaptic|synaptic cleft|terminal button|the gap|gap between|across the gap
neurotransmitter*|chemical messenger*|chemicals|brain chemicals
vesicle*|sacs|little sacs|little bags|tiny bags|packets
receptor*|receptor sites|bind*|lock and key|docking
diffus*|cross the gap|crosses the gap|travel across|move across|drift across
excitatory|inhibitory|depolari*|hyperpolari*|summation|more likely to fire|less likely to fire|making it fire|make it fire|stopping it|stop it firing|stops it firing|fire or not
action potential|electrical impulse|nerve impulse|electrical signal|impulse|signal arrives|message arrives
hormone*|endocrine|adrenaline|cortisol|gland*|pituitary|fight or flight|thyroxine
localisation|localization|broca*|wernicke*|motor cortex|somatosensory|visual cortex|auditory cortex|specific area*|specific region*
lateralisation|lateralization|split brain|left hemisphere|right hemisphere|two hemispheres|one hemisphere|corpus callosum|sperry
plasticity|functional recovery|neural reorganisation|axonal sprouting|rewir*|brain can change|brain changes|change through experience|changes with experience|adapts with use|grows with use
behaviouris*|behaviouri*|classical conditioning|operant conditioning|reinforc*|punish*|pavlov|skinner|stimulus response
social learning|slt|imitat*|model*|vicarious|role model*|bandura|bobo doll
attention|notice the behaviour|pay attention
retention|remember the behaviour|stored in memory|store the behaviour
motor reproduction|physically able|ability to copy|reproduce the behaviour
motivation|motivat*|want to perform|desire to copy|incentive
cognitive approach|schema*|mental process*|internal mental|inference|information processing
psychodynamic|freud*|the id|ego|superego|unconscious|defence mechanism*|repression|denial|displacement|psychosexual|oedipus|oedipal
humanis*|maslow|rogers|self actuali*|congruence|free will|client centred|counselling|unconditional positive regard|hierarchy of needs
validity|valid|ecological validity|internal validity|demand characteristic*|realism|artificial|mundane realism|lacks realism|real life|everyday life
reliab*|consisten*|replicat*|test retest|inter rater|standardis*
generalis*|representative|population validity|sample bias|biased sample|androcentric|gender bias|culture bias|ethnocentric|small sample|unusual sample
ethic*|decept*|informed consent|right to withdraw|protection from harm|confidential*|debrief*|psychological harm|distress
lab experiment*|laboratory|controlled conditions|field experiment|natural experiment|quasi experiment
independent variable|dependent variable|iv|dv|manipulat*|operationalis*
extraneous variable*|confounding variable*|control variable*|controlled
correlation*|co variable*|positive correlation|negative correlation|cause and effect|causal
self report*|questionnaire*|interview*|social desirability|socially desirable
observation*|covert|overt|participant observation|naturalistic|behavioural categor*|observer bias
random sampl*|opportunity sampl*|volunteer sampl*|stratified|systematic sampl*
schizophreni*|positive symptom*|hallucination*|delusion*|negative symptom*|avolition|speech poverty
dopamine*|dopamine hypothesis|hyperdopaminergia|hypodopaminergia
depress*|negative triad|beck|ellis|abc model|rebt|irrational thought*|irrational belief*|faulty thinking|negative schema*
cbt|cognitive behavioural therapy|cognitive behavioral therapy|challenge* thoughts|dispute* thoughts|disputing|homework|behavioural activation
ocd|obsession*|compulsion*|ssri*|serotonin
phobi*|two process model|systematic desensiti*|flooding|fear hierarchy|anxiety hierarchy|little albert|watson and rayner
classical conditioning|neutral stimulus|unconditioned stimulus|conditioned stimulus|paired with|association
negative reinforcement|avoidance|avoid* the|escape* the|relief
statistical infrequency|deviation from social norms|failure to function|ideal mental health
realistic conflict|competition for resources|superordinate goal*|in group*|out group*|robbers cave|sherif|eagles|rattlers|summer camp
nature nurture|innate|inborn|genetic*|gene*|environment*|interactionis*|diathesis stress|twin stud*
determinis*|free will|hard determinism|soft determinism|predetermined
reductionis*|holis*|oversimplif*
idiographic|nomothetic
practical application*|real world application*|application*|economic implication*|therapy|treatment*
socially sensitive|blame mothers|mothers feel guilty|pressure on mothers|women return to work
temperament|innate personality|kagan|difficult baby|easy baby
laud*|arminian*|altar*|ceremon*|high church|beauty of holiness|popish|popery|catholic practices
puritan*|godly|calvinis*|presbyterian*|nonconformist*|religious radical*
financ*|ship money|forced loan*|tonnage and poundage|tax*|subsid*|revenue|money|debt*|bankrupt*|monopolies|fiscal
prerogative|personal rule|eleven years tyranny|divine right|prerogative court*|star chamber|royal authority|absolutis*|without parliament
scotland|scottish|bishops war*|covenant*|prayer book|ireland|irish|irish rebellion|1641|ulster
parliament*|commons|mps|pym|grand remonstrance|five members|petition of right|militia ordinance|long parliament|short parliament
versailles|treaty|reparations|war guilt|article 231|diktat|territor*|army limited|100 000|stab in the back|november criminals
weimar constitution|constitution*|article 48|proportional representation|coalition*|emergency powers|emergency decree*
early crises|spartacist*|kapp putsch|munich putsch|beer hall putsch|hyperinflation|ruhr|1923|putsch*
stresemann|rentenmark|dawes plan|young plan|locarno|league of nations|golden years|golden age|recovery|american loans
depression|wall street crash|1929|mass unemployment|unemploy*|economic crisis|bruning|brüning
backstairs intrigue|hindenburg|papen|von papen|schleicher|conservative elite*|elite*|appointed chancellor|deal with hitler|behind the scenes
fear of communism|anti communis*|red scare|kpd|communist threat|bolshevism
emancipation|emancipat*|serf*|redemption payment*|mir|commune|land shortage|land hunger|peasant*
liberal italy|giolitti|liberal weakness*|transformismo|mutilated victory|fiume|biennio rosso|red years|two red years
lateran pact*|roman question|church support|pope|papacy|vatican|catholic church
brown v board|brown|plessy|separate but equal|civil rights act|voting rights act|federal law*|supreme court
montgomery|bus boycott|rosa parks|nonviolen*|non violen*|direct action|peaceful protest|grassroots|local activis*
media|television|tv coverage|newspapers|public opinion
new deal|roosevelt|fdr|alphabet agencies|hundred days
simnel|warbeck|pilgrimage of grace|northern rising|kett*|rebellion*|revolt*|uprising*
provenance|origin|nature of the source|type of source
author|who wrote|writer|written by|creator
date|when it was written|written at the time|at the time|years later|afterwards|contemporary
purpose|why it was written|written to|intended to|aim of|persuade|propaganda
audience|written for|intended for|public|readers
value|utility|useful*|usefulness|reliab*|bias*|one sided|propaganda|typical|representative
historian*|interpretation*|revisionis*|orthodox|post revisionis*|historiograph*|school of thought
factor*|cause*|trigger*|long term|short term|catalyst|turning point|key reason|main reason
tragedy|tragic|tragic hero|hamartia|fatal flaw|tragic flaw|hubris|anagnorisis|peripeteia|catharsis|nemesis|downfall|fall from|aristotl*|pity and fear
fate|destiny|fortune|providence|supernatural|the gods|external force*|chance|coincidence|witches|prophec*|fatalis*
soliloqu*|aside*|dramatic irony|monologue*|dialogue|stage direction*|blank verse|iambic pentameter|prose|verse|staging|stagecraft
imagery|image*|metaphor*|simile*|symbol*|motif*|personification|semantic field|lexis|lexical|language|diction|word choice|connotation*
structure|structural|form|narrative|narrator*|first person|third person|chronolog*|frame narrative|epistolary|letters|ending|opening|cyclical|cycle*
setting*|gothic|sublime|landscape|weather|pathetic fallacy|storm*
gender|patriarch*|women|female|feminis*|misogyn*|masculin*|femininity|gender role*|new woman
social class|class|marxis*|wealth|poverty|working class|aristocra*|upper class|old money|new money|economic*
race|racis*|moor|outsider*|other*|post colonial|postcolonial|colonial*|xenophob*
religio*|god|sin|sinful|christian*|biblical|bible|heaven|hell|faith|damnation|prayer|religious imagery
desire|lust|passion|longing|obsess*|jealous*|love|romance
monster*|monstrous|creature|wretch|daemon|fiend
abandon*|neglect*|reject*|left alone|fled|runs away
eloquen*|articulate|paradise lost|learns language|learns to read|sympath*|well spoken|plutarch|sorrows of werter
nature vs nurture|nurture|upbringing|education|society made him|made him a monster|treatment by others
murder*|kill*|william|justine|clerval|elizabeth|revenge|vengeance|avenge*
romantic*|romanticism|science|scientific|galvanism|prometheus|industrial revolution|shelley|godwin|wollstonecraft
victorian*|elizabethan*|jacobean*|regency|edwardian|post war|1920s|jazz age|interwar|modernis*|cold war context
thesis|argument|my argument|this essay will|i will argue|i argue|line of argument|contend
quotation*|quote*|embedded quot*|textual reference*|evidence from the text
irony|ironic*|sarcas*|satire|satiric*|parody
ambigu*|uncertain*|open ending|unresolved|uneasy|unsettling
disguise*|cross dress*|mistaken identity|viola|rosalind|cesario
justice|mercy|morality|moral*|law|punishment|forgive*|redemption
ambition|ambitious|power hungry|overreach*
surveillance|telescreen*|thought police|big brother|watched|panopticon
bias*|discriminat*|ethnic minorit*|against some groups|unfair*|racial bias|misidentif*|false match*|wrong person|wrongly identif*
freedom|chilling effect|civil libert*|feel watched|change their behaviour|freedom of expression|right to protest
regulat*|transparen*|oversight|strict rules|clear rules|accountab*|independent check*|code of practice
incident*|disaster*|fire|flood*|cyber attack*|attack*|breach*|system failure|failure|outage*|crash*
role*|responsib*|who is responsible|who does what|job*|duties|duty|in charge
priorit*|restore first|what to restore first|most important first|order of importance|critical systems first
test*|practi?e drill*|rehears* the plan|trial run*
low cost|cheap*|inexpensive|affordable|cheap to make|cheap to produce|cost little|costs little|not expensive|low price*|low upfront cost
honest*|truthful|no reason to lie|not lying|would not lie|tell the truth|sincere|frank
persecut*|being followed|being watched|out to get|plotting against|spied on
grandeur|grandiose|thinking they are famous|special powers|thinks they are god
appetite|hungry|hunger|want to eat|feel hungry
satiety|satiated|feel full|feeling full|fullness|full up|stop eating
unconscious*|without thinking|automatic*|without awareness|not aware|without realising
skill*|riding a bike|how to do|motor skill*|tying shoelaces|playing an instrument
access* from anywhere|get to their files|get to the files|reach their files|open their files|from anywhere|any device|from any location|wherever they are
economic pressure|cost the bus company|lost money|loss of income|lost income|hurt business|boycott hurt|financial pressure
browder|supreme court ruled|court ruled|desegregation ruling|ruled segregation|ruled bus segregation|declared illegal|unconstitutional
comparison|compar*|similarly|likewise|whereas|in contrast|contrast*|by contrast|unlike|both texts|both writers|both poets
play within a play|mousetrap|the play scene
prayer scene|claudius praying|kneels to pray
the ghost|ghost of old hamlet|old hamlet
honest iago|iago is honest|calls him honest
the storm|storm scene|on the heath|tempest on the heath
unaccommodated man|poor naked wretches|bare forked animal
the fool|lear*s fool
poor tom|edgar in disguise|edgar disguised
american dream|self made|rags to riches|dream of success
green light|the light at the end of the dock
valley of ashes|wasteland|grey wasteland
old money|east egg|inherited wealth|aristocracy
new money|west egg|newly rich|nouveau riche
second generation|hareton|young cathy|linton|the children
cycle*|repeat* the cruelty|repeating|history repeats|cyclical
narrator*|nelly|lockwood|unreliable narrator|framed narrative|frame narrative
double standard*|different rules for men and women|men are forgiven|fallen woman
historical notes|pieixoto|symposium|epilogue
renaming|offred|of fred|names taken|loss of name
telescreen*|thought police|big brother|surveillance state
new woman|independent women|mina|typewriter|shorthand
crew of light|van helsing|the male group|group of men
vampire women|weird sisters|brides of dracula|the three women
epistolary|letters|diary entries|journals|newspaper cuttings
metafiction*|briony is the author|the novel is briony|self conscious narration
sans culottes|sans-culottes|parisian crowd|popular pressure|the crowds of paris
robespierre|jacobin*|committee of public safety|cps|republic of virtue
counter revolution*|counter-revolution*|vendee|royalist revolt*|federalist revolt*|internal enemies|traitors
war pressures|foreign war|war with austria|invasion|military defeat*|levée en masse|levee en masse
royal debt|bankrupt*|financial crisis|calonne|necker
estates general|third estate|tennis court oath|national assembly
enlightenment|philosophes|rousseau|voltaire|montesquieu
nicholas ii|the tsar|tsarist|romanov*
autocra*|absolute rule|absolute power
emancipat*|freeing the serfs|edict of emancipation|1861
redemption payment*|pay for the land|repayments
peasant seizure*|seized land|took land|land seizures|peasants took
desertion*|deserted|soldiers left|desert*
losses|defeats|heavy casualties|military failure*|kept losing|losing battles
bolshevik*|lenin*|october revolution
one party state|banned other parties|single party
stalin*|five year plan*|collectivi*|purges|great terror
khrushchev|destalini*|secret speech
brezhnev|stagnation
gorbachev|glasnost|perestroika
mussolini|duce|blackshirts|squadristi|march on rome
fascist violence|squadristi|blackshirt violence|beatings|castor oil
mutilated victory|fiume|unfair peace|denied land
biennio rosso|red years|two red years|strikes and occupations|factory occupations
nazi propaganda|goebbels|propaganda
fear of communism|anti communis*|red scare|communist threat|bolshevism
hitler|the nazis|nsdap
truman doctrine|containment|contain communism
marshall plan|marshall aid|american aid|us aid|economic aid
berlin blockade|berlin airlift|blockade of berlin
atomic diplomacy|atomic bomb|nuclear monopoly
mutual mistrust|suspicion|distrust|mistrust
soviet expansion|buffer zone|satellite states|eastern bloc|iron curtain
reagan|star wars|sdi|evil empire|arms build up
economic collapse|soviet economy|stagnation|shortages
eastern european protest|solidarity|revolutions of 1989|fall of the berlin wall|velvet revolution
mao*|chairman mao
great leap forward|glf|communes|backyard furnace*
famine|starvation|starved|millions died
unrealistic target*|impossible targets|exaggerated figures|false reports
cultural revolution|red guards|little red book
deng*|economic reform|special economic zones|open door
nationalist*|kmt|guomindang|chiang
henry viii|the king|henry
great matter|annulment|divorce|catherine of aragon|need for a male heir|male heir|heir
anne boleyn|boleyn
royal supremacy|act of supremacy|supreme head|head of the church
church wealth|monasteries wealth|dissolution|monaster*
reformer*|lutheran*|protestant ideas|cromwell|cranmer
anticlerical*|hostility to the clergy|criticism of the church|corrupt clergy
religious settlement|1559 settlement|via media|act of uniformity
mary queen of scots|mary stuart
papal bull|regnans in excelsis|excommunicat*
spain|spanish|philip ii|armada
plots|ridolfi|throckmorton|babington|conspirac*
simnel|warbeck|pretender*|yorkist claimant*
pilgrimage of grace|northern rising|rising of the north
kett*|norfolk rebellion|enclosure riot*
faction*|essex|court rivalry
civil rights act|voting rights act|federal law*|federal legislation|congress passed
brown v board|brown|desegregat* schools
plessy|separate but equal
grassroots|local activis*|ordinary people|sit ins|boycott*|freedom rides
nonviolen*|non violen*|peaceful protest|direct action
martin luther king|mlk|king|sclc
media|television|tv coverage|newspapers|public opinion
kennedy|jfk|johnson|lbj|presidents|the president
cold war pressure|cold war|soviet propaganda|image abroad
reservation*|allotment|dawes act
citizenship 1924|indian citizenship act
termination|relocation
aim|american indian movement|red power|wounded knee|alcatraz
nhs|national health service|free healthcare|bevan
welfare state|beveridge|social security|national insurance
nationalis*|state ownership|public ownership
consensus|post war consensus|butskellism|agreement between parties
privatis*|selling off|sold off|share ownership
trade union*|unions|miners strike|union power|union reform
monetaris*|control the money supply|inflation first
deregulat*|big bang|removing regulations
india|indian independence|raj|partition
suez|suez canal|route to india|india route
humanitarian|missionar*|civilising mission|abolition
men on the spot|local officials|governors|explorers
rivalry|competition with other powers|scramble for africa|german rivalry|french rivalry
`.trim().split('\n').map(l=>l.split('|').map(s=>s.trim()).filter(Boolean));
 const ABBR={nsi:'normative social influence',isi:'informational social influence',ewt:'eyewitness testimony',wmm:'working memory model',msm:'multi store model',stm:'short term memory',ltm:'long term memory',slt:'social learning theory',cbt:'cognitive behavioural therapy',ocd:'obsessive compulsive disorder',rebt:'rational emotive behaviour therapy',ssri:'selective serotonin reuptake inhibitor',dpa:'data protection act',cma:'computer misuse act',gdpr:'general data protection regulation',iot:'internet of things',rtos:'real time operating system',ddos:'distributed denial of service',dos:'denial of service',lan:'local area network',wan:'wide area network',cpu:'central processing unit',ram:'random access memory',nhs:'national health service',ccp:'chinese communist party',nep:'new economic policy',naacp:'national association for the advancement of colored people'};
 /* common misconceptions examiners penalise: [pattern, correction] */
 const MISCON=[
  [/released (?:from|by) the post-?synaptic|(?:back|travels?|goes) (?:back )?to the pre-?synaptic/i,'Neurotransmitters are released from the presynaptic neuron and bind to receptors on the postsynaptic neuron.',1],
  [/\bproactive\b[^.]{0,50}\bnew\b[^.]{0,30}\b(?:disrupt|interfer|affect|block)\w*[^.]{0,20}\bold\b/i,'Proactive interference is old learning disrupting new learning.',1],
  [/\bretroactive\b[^.]{0,50}\bold\b[^.]{0,30}\b(?:disrupt|interfer|affect|block)\w*[^.]{0,20}\bnew\b/i,'Retroactive interference is new learning disrupting old memories.',1],
  [/\b(?:stm|short[- ]term memory)\b[^.]{0,40}\b(?:unlimited|permanent|lifetime)/i,'STM has a limited capacity (about 7±2 items) and short duration (about 18–30 seconds).',1],
  [/\b(?:nsi|normative)\b[^.]{0,50}\bbelieve[^.]{0,25}\bright\b/i,'That describes ISI. NSI is conforming to be liked or accepted.',1],
  [/\b(?:isi|informational)\b[^.]{0,50}\b(?:be liked|accepted|fit in)/i,'That describes NSI. ISI is conforming because you believe others are right.',1],
  [/\bmilgram\b[^.]{0,80}\b(?:100|all)\s?(?:%|percent|per cent|of (?:the )?participants)\b/i,'In Milgram’s baseline study 65% (not all) went to 450V; 100% went to 300V.'],
  [/\blossy\b[^.]{0,50}\b(?:restor|get (?:it|the original) back|exact(?:ly)? (?:the )?(?:same|original))/i,'Lossy compression removes data permanently, so the original can’t be restored exactly.',1],
  [/\blossless\b[^.]{0,50}\b(?:removes?|deletes?|loses?) (?:some )?(?:data )?permanently/i,'Lossless compression doesn’t lose data: the original can be restored exactly.',1],
  [/\bram\b[^.]{0,30}\b(?:non-?volatile|keeps? (?:its )?data when|permanent storage)/i,'RAM is volatile: its contents are lost when the power is off.',1],
  [/\brom\b[^.]{0,30}\bvolatile\b(?![^.]{0,5}non)/i,'ROM is non-volatile.',1],
  [/\bfirewalls?\b[^.]{0,40}\b(?:removes?|deletes?|cleans?) (?:a )?virus/i,'A firewall filters network traffic; antivirus software detects and removes malware.',1],
  [/\bbluetooth\b[^.]{0,40}\blong[- ]range\b/i,'Bluetooth is short range (typically around 10 m).',1],
  [/\blan\b[^.]{0,40}\b(?:worldwide|across (?:the )?(?:world|countries)|large geographical)/i,'A LAN covers a small area such as one site; a WAN covers a large geographical area.',1],
  [/\bverification\b[^.]{0,40}\b(?:sensible|reasonable|within (?:a )?range|allowed)\b|\bvalidation\b[^.]{0,40}\b(?:copied|matches the (?:source|original)|double entry|entered correctly|typed (?:it )?twice)\b/i,'Validation checks data is sensible; verification checks it matches the source (for example, double entry).',1],
  [/\bpeer[- ]to[- ]peer\b[^.]{0,70}\b(?:central server|server (?:that )?controls|has a server|main server)\b|\bclient[- ]server\b[^.]{0,50}\b(?:no (?:central )?server|without a server)\b/i,'Peer-to-peer networks have no central server; client–server networks do.',1],
  [/\btype (?:i|1|one) error\b[^.]{0,60}\b(?:false negative|accept(?:ing|s)? (?:the )?null)|\bfalse negative\b[^.]{0,40}\btype (?:i|1|one)\b|^(?=[^.]*\bfalse negative\b)(?=[^.]*\baccept)/i,'A Type I error is a false positive: rejecting a null hypothesis that is true. Accepting a false null is a Type II error.',1],
  [/\bhttps\b[^.]{0,25}\b(?:isn.t|is not|not) encrypt/i,'HTTPS does encrypt data in transit.',1],
  [/\bversailles\b[^.]{0,40}\b(?:1939|1945|1933)\b/i,'The Treaty of Versailles was signed in 1919.'],
  [/\bhitler\b[^.]{0,30}\b(?:was )?elected (?:as )?(?:chancellor|dictator|f[uü]hrer)/i,'Hitler was appointed chancellor by Hindenburg in January 1933, not elected to the post.'],
  [/\bwall street crash\b[^.]{0,25}\b(?:1919|1923|1933|1939)\b/i,'The Wall Street Crash happened in October 1929.'],
  [/\bfrankenstein\b[^.]{0,15}\b(?:is|was) the (?:name of the )?(?:creature|monster)\b|\b(?:creature|monster)\b[^.]{0,15}\bcalled frankenstein\b/i,'Frankenstein is Victor, the creator; the Creature is never named.'],
  [/\biambic pentameter\b[^.]{0,40}\b(?:12|twelve|eight|8) syllables/i,'Iambic pentameter has ten syllables: five iambs.'],
  [/\bshakespeare\b[^.]{0,30}\bnovel\b/i,'Shakespeare wrote plays and poems, not novels.']
 ];
 const SYN={};GROUPS.forEach(g=>{const h=stem(g[0]);g.forEach(w=>SYN[stem(w)]=h)});
 const EXAMPLE=/\b(for example|for instance|e\.g\.?|such as|like when|an example|example|instance|case of|case study|this happened when|in \d{4})\b/i;
 const REASON=/\b(so|because|therefore|this means|which means|so that|as a result|leads? to|led to|resulting in|results in|due to|since|consequently|thus|hence|this shows|this suggests|meaning that|in order to|which (?:makes|allows|lets|helps|causes|means|reduces|increases|stops|prevents|gives|leads)|this (?:makes|allows|lets|helps|causes|reduces|increases|stops|prevents|gives|leads|ensures)|makes? sure|ensures?|to make sure|to (?:keep|meet|stop|protect|reduce|allow|save|avoid|prevent|help|improve|increase|get|let|give)|which can|which (?:is|are) (?:why|useful|good|important)|to check that|to stop|to prevent|to ensure|to reduce|to allow|so they|so it|so the)\b/gi;
 const ANAL=/\b(suggest(?:s|ing)?|impl(?:y|ies|ying)|highlight(?:s|ing)?|emphasi[sz](?:es|ing)|reflect(?:s|ing)?|connot(?:es|ation)|conveys?|symboli[sz](?:es|ing)|evok(?:es|ing)|portray(?:s|ing)?|presents?|creat(?:es|ing) a sense|makes? the (?:reader|audience)|encourag(?:es|ing) the|positions? the|reveal(?:s|ing)|signif(?:ies|icant because)|demonstrat(?:es|ing))\b/gi;
 const EVAL=/\b(however|although|though|on the other hand|whereas|but|limitation|strength|weakness|criticis(e|m)|support(s|ed)?|contradict|in contrast|nevertheless|yet|despite|alternatively|counter|challenge[sd]?|questionable|reliab|validit|generalis|bias|problem|issue|flaw|undermin|outweigh|less convincing|more convincing|arguably|to some extent|small sample|may not (?:apply|generalise|be)|not clearly|cannot be generalised|lacks?|only (?:applies|suits|works)|limited|doubt|questioned|unclear|not supported|contradicts?|on the other hand|whereas)\w*/gi;
 const PRO=/\b(support|strength|evidence for|valid|convincing|benefit|advantage|agree|useful|effective|positive|helps?|consistent with|backs up|confirms?)/i;
 const CON=/\b(however|but|although|limitation|weakness|on the other hand|disagree|problem|issue|drawback|disadvantage|challenge|criticis|undermin|less convincing|fails? to|ignores?|cannot explain|does not explain|doesn.t explain|lacks?|risk|negative|downside|outweigh)/i;
 const JUDGE=/\b(overall|in conclusion|to conclude|ultimately|on balance|to a (?:large|great|limited|certain|significant|lesser) extent|most important|more important|most significant|more significant|the main reason|the key reason|i (?:would )?argue|therefore,? it is|clearly|it is clear|i agree|i disagree|i largely agree|i partly agree|is more convincing|is less convincing|in summary|weighing (?:this|these|up)|this suggests that the|outweigh)\b/i;
 const COMPARE=/\b(whereas|similarly|likewise|both|in contrast|unlike|compared|comparison|while|by contrast|equally|differs?|difference|same as|just as|on the other hand|in the same way|however,? in)\b/i;
 const CRITIC=/\b(critic|critics|reading|readings|interpretation|interpret|argues?|argued|historian|feminist|marxist|post-?colonial|psychoanalytic|view|views|perspective|scholar|according to [A-Z]|[A-Z][a-z]+ (?:argues|suggests|claims|notes|believes|sees|reads|describes|calls))\b/;
 const CONTEXT=/\b(context|society|societal|period|century|era|age|victorian|elizabethan|jacobean|tudor|romantic|modern|post-?war|at the time|contemporary|historical|culture|cultural|written in|published in|audiences? (?:at the time|then|of the time)|1[5-9]\d\d|20[0-2]\d)\b/i;
 const TECH=/\b(metaphor|simile|imagery|image|symbol|symbolism|motif|personification|semantic field|juxtapos|oxymoron|alliteration|sibilance|plosive|caesura|enjambment|enjambed|rhyme|rhythm|meter|metre|iambic|pentameter|trochaic|blank verse|stanza|volta|sonnet|soliloquy|aside|dramatic irony|irony|foreshadow|structure|structural|form|narrator|narrative voice|first[- ]person|third[- ]person|free indirect|dialogue|stage direction|lexis|lexical|verb|adjective|noun|adverb|imperative|interrogative|exclamative|tone|register|pathetic fallacy|cyclical|frame narrative|epistolary|listing|repetition|anaphora|hyperbole|euphemism|connotation|pun|wordplay|contrast)\w*/gi;
 const QUOTE=/["“”‘’'][^"“”‘’'\n]{3,120}["“”‘’']/g;
 const SPECIFIC=/\b(1[0-9]{3}|20[0-9]{2}|\d+(?:\.\d+)?\s?%|\d+(?:,\d{3})+|\d+\s?(?:million|thousand|billion|percent|per cent|volts?|seconds?|months?|years?|countries|studies|participants|gb|tb|mb|mbps|ghz))\b|\b[A-Z][a-z]+(?: (?:et al\.?|&|and) [A-Z][a-z]+)?,? \(?(?:19|20)\d\d\)?|\b(?:Act|Treaty|Plan|Doctrine|Regulations?|Pact|Putsch|Revolution|Crisis|Rebellion)\b|\b[A-Z]{3,6}\b/g;
 const GENERIC=[
  [/^(example|e\.g\.|examples?|example applied|specific example|specific scenes|specific poems|specific evidence|precise evidence)$/i,EXAMPLE],
  [/^(weighted |supported |reasoned |justified |overall |clear )?(judgement|conclusion|answer)( on [\w ]+| across [\w ]+| linked to [\w ]+| follows from argument)?$/i,JUDGE],
  [/^(supported conclusion|judgement|conclusion|clear answer|judge how convincing)$/i,JUDGE],
  [/^(ao4 )?(comparison|connections?|comparison throughout|connections throughout|balanced comparison throughout|similarities and differences|comparison across texts|methods compared|comparison with other [\w ]+)/i,COMPARE],
  [/^(critics?|critical views?|critical reading|interpretations?|different interpretations|alternative interpretations?|historiography|critics from the critical anthology|limits of reading|hints at alternative view|counter-arguments?)/i,CRITIC],
  [/^(context|context of [\w ]+|contextual factors|historical context|context post-1945|victorian context|romantic context)$/i,CONTEXT],
  [/^(embedded quotation|quotations?|textual evidence)$/i,QUOTE],
  [/^(methods|language|language and imagery|form and structure|dramatic methods|drama methods|poetry methods|close analysis of both|imagery|narrative\/ode form|staging|language and staging|language control in each)$/i,TECH],
  [/^(support and challenge|personal response|reader response)$/i,/\b(i think|i believe|i feel|in my view|i would argue|i agree|i disagree|reader|readers|we feel|we are)\b/i]
 ];
 function stem(w){
  w=String(w).toLowerCase().replace(/[’']/g,'').replace(/^-+|-+$/g,'');
  if(/^\d/.test(w))return w;
  w=w.replace(/isation$/,'ization').replace(/ise(s|d)?$/,'ize$1').replace(/ising$/,'izing').replace(/our$/,'or').replace(/tre$/,'ter');
  const suf=['izations','ization','ational','fulness','ousness','iveness','ements','ement','ments','ment','ness','izing','ized','izes','ize','ations','ation','ities','ity','ings','ing','ies','ied','ers','er','ed','es','ly','al','s'];
  for(const s of suf){if(w.endsWith(s)&&w.length-s.length>=4){w=w.slice(0,-s.length);if(s==='ies'||s==='ied')w+='y';break}}
  return w;
 }
 function canon(t){const s=stem(t);return SYN[s]||s}
 const words=t=>(String(t).toLowerCase().replace(/[’']/g,'').match(/[a-z0-9±%][a-z0-9±%\-]*/g)||[]).flatMap(w=>w.split('-').filter(Boolean));
 /* compile concept phrases into stemmed word sequences */
 const CP=[];CONCEPTS.forEach((alts,ci)=>alts.forEach(a=>{const ws=words(a.replace(/\?/g,''));if(!ws.length)return;const star=a.endsWith('*');const seq=ws.map((w,i)=>i===ws.length-1&&star?{p:w.replace(/\*$/,'')}:{w:stem(w)});CP.push({ci,seq})}));
 const BYFIRST={};CP.forEach(c=>{const f=c.seq[0];const k=f.w?f.w:'*'+f.p.slice(0,3);(BYFIRST[k]=BYFIRST[k]||[]).push(c)});
 function conceptsIn(ws){const st=ws.map(stem),out=new Map();
  for(let i=0;i<ws.length;i++){const cands=(BYFIRST[st[i]]||[]).concat(BYFIRST['*'+ws[i].slice(0,3)]||[]);
   for(const c of cands){let ok=true;for(let j=0;j<c.seq.length;j++){const x=c.seq[j],w=ws[i+j];if(w===undefined){ok=false;break}if(x.w?st[i+j]!==x.w&&w!==x.w:!w.startsWith(x.p)){ok=false;break}}
    if(ok){if(!out.has(c.ci))out.set(c.ci,[]);out.get(c.ci).push({i,n:c.seq.length})}}}
  return out}
 function toks(text){return words(text).filter(t=>!STOP.has(t)&&(t.length>2||/^\d/.test(t))).map(canon)}
 function lev(a,b){if(Math.abs(a.length-b.length)>2)return 9;const m=a.length,n=b.length,d=Array.from({length:m+1},(_,i)=>[i]);for(let j=1;j<=n;j++)d[0][j]=j;for(let i=1;i<=m;i++)for(let j=1;j<=n;j++)d[i][j]=Math.min(d[i-1][j]+1,d[i][j-1]+1,d[i-1][j-1]+(a[i-1]===b[j-1]?0:1));return d[m][n]}
 function has(tok,set,list){if(set.has(tok))return true;if(tok[0]==='§'||tok.length<5)return false;const lim=tok.length>=9?2:1;for(const w of list){if(w[0]==='§'||w.length<4)continue;if(w.length>=5&&w.startsWith(tok)||tok.startsWith(w)&&tok.length-w.length<=3)return true;if(w.length<5)continue;if(lev(tok,w)<=lim)return true}return false}
 function acr(text){const ws=(String(text).toLowerCase().match(/[a-z]+/g)||[]),out={};for(let n=2;n<=4;n++)for(let i=0;i+n<=ws.length;i++){const w=ws.slice(i,i+n);if(w.some(x=>STOP.has(x)||x.length<3))continue;out[w.map(x=>x[0]).join('')]=w}return out}
 function count(re,text){re.lastIndex=0;return (String(text).match(re)||[]).length}
 function test(re,text){re.lastIndex=0;const r=re.test(text);re.lastIndex=0;return r}

 /* ---------- word meanings (GloVe vectors, loaded separately) ---------- */
 let VEC=null;let KN_W=0.3,KN_BIG=14,KN_MID=10,EXTRA_ON=1,EXTRA_MIN=2,PART_ROUND=0.5,HARD_FRAC=0.5,T_SOFT=0.6,W_SOFT=1,SIM_UP=0.85,SIM_PART=2,SIM_SOFT=2;
 const OPP=[['increase','decrease'],['rise','fall'],['more','less'],['more','fewer'],['old','new'],['older','newer'],['high','low'],['higher','lower'],['before','after'],['positive','negative'],['true','false'],['accept','reject'],['accepting','rejecting'],['valid','invalid'],['larger','smaller'],['bigger','smaller'],['big','small'],['large','small'],['anterior','posterior'],['left','right'],['proactive','retroactive'],['validation','verification'],['lossy','lossless'],['internal','external'],['normative','informational'],['organised','disorganised'],['wired','wireless'],['upload','download'],['input','output'],['primary','secondary'],['short','long'],['fast','slow'],['cheap','expensive'],['legal','illegal'],['public','private'],['start','end'],['success','failure'],['strength','weakness'],['strengths','weaknesses'],['support','challenge'],['agree','disagree'],['inhibitory','excitatory'],['presynaptic','postsynaptic'],['sensory','motor'],['male','female'],['men','women'],['boys','girls'],['husband','wife'],['king','queen'],['win','lose'],['won','lost'],['gain','loss'],['increase','reduce'],['increases','reduces'],['first','last'],['early','late'],['cause','effect'],['benefit','cost'],['benefits','costs'],['advantage','disadvantage'],['advantages','disadvantages'],['secure','insecure'],['safe','unsafe'],['encrypt','decrypt'],['client','server'],['buy','sell'],['import','export'],['north','south'],['east','west'],['catholic','protestant'],['labour','conservative'],['communist','capitalist'],['liberal','conservative'],['love','hate'],['comedy','tragedy'],['nature','nurture'],['independent','dependent'],['qualitative','quantitative'],['null','alternative'],['type','token'],['stm','ltm'],['day','night'],['hot','cold'],['open','closed'],['above','below'],['top','bottom'],['maximum','minimum'],['majority','minority'],['obey','disobey'],['conform','rebel'],['acoustic','semantic'],['acoustically','semantically']];
 const OPPS=new Set(OPP.flatMap(([a,b])=>[a+'|'+b,b+'|'+a]));
 function useVectors(v){const map=new Map();v.words.forEach((w,i)=>map.set(w,i));VEC={map,dim:v.dim,data:v.data,n:v.words.length};}
 function vid(w){if(!VEC)return -1;let i=VEC.map.get(w);if(i!==undefined)return i;for(const [re,r] of [[/ies$/,'y'],[/s$/,''],[/ed$/,''],[/ed$/,'e'],[/ing$/,''],[/ing$/,'e'],[/ly$/,'']]){if(re.test(w)){i=VEC.map.get(w.replace(re,r));if(i!==undefined)return i}}return -1}
 function vcos(a,b){const d=VEC.dim,A=a*d,B=b*d,D=VEC.data;let s=0,na=0,nb=0;for(let k=0;k<d;k++){const x=D[A+k],y=D[B+k];s+=x*y;na+=x*x;nb+=y*y}return s/Math.sqrt(na*nb||1)}
 function opposite(a,b){if(OPPS.has(a+'|'+b))return true;const neg=/^(un|in|im|il|ir|dis|non|mis)/;return a.replace(neg,'')===b||b.replace(neg,'')===a}
 function meanVec(ws,skip){if(!VEC)return null;const d=VEC.dim,m=new Float32Array(d);let n=0;for(const w of ws){if(STOP.has(w)||w.length<3||skip&&skip.has(stem(w)))continue;const i=vid(w);if(i<0)continue;const wt=Math.log(10+Math.min(i,40000))/Math.log(40010);for(let k=0;k<d;k++)m[k]+=VEC.data[i*d+k]*wt;n+=wt}return n?m:null}
 function mcos(a,b){if(!a||!b)return 0;let s=0,na=0,nb=0;for(let k=0;k<a.length;k++){s+=a[k]*b[k];na+=a[k]*a[k];nb+=b[k]*b[k]}return s/Math.sqrt(na*nb||1)}
 /* ---------- analyse the answer ---------- */
 function sentences(text){
  const out=[];String(text).replace(/\r/g,'').split(/\n+/).forEach(par=>{(par.match(/[^.!?]+(?:[.!?]+["”’']?|$)/g)||[]).forEach(s=>{s=s.trim();if(s)out.push(s)})});
  return out.length?out:[String(text)];
 }
 function analyse(sent,A){
  const ws=words(sent),cmap=conceptsIn(ws),tl=[],pos=[];const qc=new Set();if(A.__qw)cmap.forEach((occ,ci)=>{const keep=occ.filter(v=>!ws.slice(v.i,v.i+v.n).every(w=>A.__qw.has(stem(w))));qc.add('§'+ci);if(keep.length)cmap.set(ci,keep);else cmap.delete(ci)});
  ws.forEach((w,i)=>{if(!STOP.has(w)&&(w.length>2||/^\d/.test(w))){const c=canon(w);tl.push(c);pos.push(i);if(A[w])A[w].forEach(x=>{if(!STOP.has(x)){tl.push(canon(x));pos.push(i)}})}});
  cmap.forEach((occ,ci)=>{tl.push('§'+ci);pos.push(occ[0].i)});
  const negAt=ws.map((w,i)=>NEG.has(w)||/n.?t$/.test(w)&&/^(don|doesn|didn|isn|aren|wasn|weren|won|wouldn|shouldn|couldn|can)/.test(w)?i:-1).filter(i=>i>=0);
  ws.forEach(w=>qc.add(canon(w)));
  const sv=VEC?ws.map((w,i)=>STOP.has(w)||w.length<3?null:{w,i,id:vid(w)}).filter(x=>x&&x.id>=0):[];
  return{text:sent,ws,list:tl,pos,set:new Set(tl),qc,negAt,down:DOWN.test(sent),sv,mv:meanVec(ws,A.__qs)};
 }
 /* ---------- compile a mark-scheme point ---------- */
 function compile(p,qset,A,qcon){
  if(/\s\/\s/.test(p)){const parts=String(p).split(/\s\/\s/).map(x=>x.trim()).filter(Boolean);const lab=(parts[0].match(/^([^:]{1,40}):\s/)||[])[0]||'';if(parts.length>1){const alts=parts.map((x,i)=>compile1(i&&lab&&!/:/.test(x)?lab+x:x,qset,A,qcon));return{p,alts,groups:alts[0].groups||[],nLab:0,w:[],W:1,nums:[]}}}
  return compile1(p,qset,A,qcon);
 }
 function compile1(p,qset,A,qcon){
  for(const [re,ans] of GENERIC){if(re.test(p.trim()))return{p,generic:ans}}
  const groups=[];const seen=new Set();
  const pws=words(p),pc=conceptsIn(pws);
  let lm=String(p).match(/^([^:]{1,40}):\s/);if(lm&&(lm[1].trim().split(/\s+/).length>2||/^(support|limitation|limitations|evaluation|alternative|strength|weakness|example|linked to|effect|criticism|issue|problem|left|right)\b/i.test(lm[1].trim())))lm=null;let nLab=0;
  String(p).split(/\s+/).forEach((ch,ci0)=>{const inLab=lm&&String(p).split(/\s+/).slice(0,ci0+1).join(' ').length<=lm[1].length+1;
   const alts=ch.includes('/')?ch.split('/'):[ch];
   let g=[...new Set(alts.flatMap(x=>toks(x)))].filter(t=>!seen.has(t));
   g.forEach(t=>seen.add(t));
   const sf=alts.flatMap(x=>words(x)).filter(w=>!STOP.has(w)&&w.length>=3&&!qset.has(canon(w)));
   const phr=alts.filter(x=>!toks(x).length&&words(x).length>=2).map(x=>words(x).join(' '));
   g.slice().forEach(t=>{if(A[t])A[t].forEach(x=>{if(!STOP.has(x))g.push(canon(x))})});
   if(!g.length&&phr.length){g=['§§'+phr[0]];g.phr=phr}
   if(g.length){g.surf=sf;if(phr.length)g.phr=phr;groups.push(g);if(inLab)nLab=groups.length}
  });
  /* attach concepts to the groups whose words formed them */
  pc.forEach((occ,ci)=>{const cw=new Set(occ.flatMap(v=>pws.slice(v.i,v.i+v.n)).map(canon));groups.forEach((g,gi)=>{if(gi>=nLab&&g.some(t=>cw.has(t)))g.push('§'+ci)})});
  for(let i=0;i<nLab;i++)groups[i].slice().forEach(t=>{if(ABBR[t])groups[i].push(...toks(ABBR[t]))});
  if(!groups.length)return{p,groups:[]};
  const neg=/\b(not|no|never|without|cannot|doesn.t|isn.t|fails?|lack|ignores?)\b/i.test(p);
  let w=groups.map(g=>g.every(t=>t[0]==='§'||qset.has(t))&&!g.some(t=>t[0]==='§'&&!qset.has(t))?.4:g.some(t=>t[0]==='§')||g.some(t=>t.length>=9)?1.5:1);
  if(w.every(x=>x<1))w=w.map(()=>1);
  const nums=groups.filter(g=>g.length===1&&/^\d/.test(g[0])).map(g=>g[0]);
  let order=null;const body=String(p).replace(/^[^:]{1,40}:\s*/,'');const om=body.match(/^(.*?)\b(disrupts?|interferes? with|causes?|leads? to|replaces?|precedes?|comes? before|is paired with)\b(.*)$/i);
  if(om){const L=toks(om[1]),Rr=toks(om[3]);if(L.length&&Rr.length){const a=L[L.length-1],b=Rr[0];if(a!==b){const gi=groups.findIndex(g=>g.includes(a)),gj=groups.findIndex(g=>g.includes(b));if(gi>=0&&gj>=0)order=[a,b]}}}
  groups.forEach(g=>{g.sid=VEC?(g.surf||[]).map(w=>({w,id:vid(w)})).filter(x=>x.id>=0):[]});
  return{p,groups,w,W:w.reduce((a,b)=>a+b,0),nums,neg,order,nLab,mv:meanVec(pws,A.__qs)};
 }
 function scorePoint(cp,win){
  if(cp.alts){let best={h:0,m:0};for(const a of cp.alts){const r=scorePoint(a,win);if(r.h>best.h||r.h===best.h&&r.m>best.m)best={...r,sub:a}}return best}
  if(cp.generic){return test(cp.generic,win.text)?{h:1,m:1}:{h:0,m:0}}
  if(!cp.groups.length)return{h:0,m:0};
  if(cp.nums.some(n=>!win.set.has(n)))return{h:0,m:0};
  let M=0,core=false;const hitIdx=[];
  if(cp.nLab&&win.anchor){let lab=false;for(let i=0;i<cp.nLab;i++)if(cp.groups[i].some(t=>has(t,win.set,win.list)||win.qc&&win.qc.has(t)))lab=true;if(!lab)return{h:0,m:0}}
  let soft=0,Ms=0;
  const wt=g=>g.phr&&g.phr.some(ph=>(' '+words(win.text).join(' ')+' ').includes(' '+ph+' '));
  cp.groups.forEach((g,i)=>{if(wt(g)||g.some(t=>has(t,win.set,win.list)||i<cp.nLab&&win.qc&&win.qc.has(t))){M+=cp.w[i];if(cp.w[i]>=1)core=true;hitIdx.push(i)}
   else if(VEC&&i>=cp.nLab&&g.sid.length&&win.sv&&win.sv.length){let best=0;for(const a of g.sid)for(const b of win.sv){if(a.w===b.w||opposite(a.w,b.w))continue;const c=vcos(a.id,b.id);if(c>best)best=c}
    if(best>=(cp.w[i]>1?T_SOFT+.12:T_SOFT)){M+=cp.w[i]*W_SOFT;Ms+=cp.w[i]*W_SOFT;soft++;if(cp.w[i]>=1)core=true;hitIdx.push(i)}}});
  const L=cp.groups.length,thr=L===1?1:L<=4?.5:.45;
  const need=Math.max(Math.min(1,cp.W),cp.W*thr);
  const hard=hitIdx.length-soft>0&&cp.groups.some((g,i)=>hitIdx.includes(i)&&cp.w[i]>=1&&(wt(g)||g.some(t=>has(t,win.set,win.list)||i<cp.nLab&&win.qc&&win.qc.has(t))));
  const sim0=VEC&&cp.mv&&win.mv?mcos(cp.mv,win.mv):0;
  if(!hard&&!(soft>=2&&sim0>=SIM_SOFT))core=false;
  const Mh=M-Ms;
  let h=M>=need-1e-9&&(core||cp.w.every(x=>x>=1))&&Mh>=need*HARD_FRAC-1e-9?1:M>0&&core&&M>=need*.5&&Mh>=need*HARD_FRAC*.6-1e-9?.5:0;
  const sim=VEC&&cp.mv&&win.mv?mcos(cp.mv,win.mv):0;
  if(h===.5&&sim>=SIM_UP)h=1;else if(h===0&&core&&sim>=SIM_PART)h=.5;
  return{h,m:M/cp.W+sim*.01,hitIdx,sim};
 }
 function opposed(cp,an){
  if(!cp.groups||cp.generic)return false;const pw=new Set(cp.groups.flatMap(g=>g.surf||[]));if(!pw.size)return false;const aw=new Set(an.ws);
  const near=w=>{const c=canon(w);for(const x of aw){if(canon(x)===c)return true;if(VEC){const a=vid(w),b=vid(x);if(a>=0&&b>=0&&!opposite(w,x)&&vcos(a,b)>=.6)return true}}return false};
  for(const w of pw){if(near(w))continue;for(const x of aw){if(x.length>2&&opposite(w,x)&&!pw.has(x))return true}}return false;
 }
 function negated(cp,an,hitIdx){
  if(cp.generic||cp.neg||an.down||!an.negAt.length||!hitIdx||!hitIdx.length)return false;
  const toks=new Set(hitIdx.flatMap(i=>cp.groups[i]));
  let hits=0,negs=0;
  an.list.forEach((t,k)=>{if(toks.has(t)){hits++;const p=an.pos[k];if(an.negAt.some(n=>n<p&&p-n<=3))negs++}});
  return hits>0&&negs>=Math.ceil(hits*.6);
 }
 function reversed([a,b],an){
  if(/\bby\b/i.test(an.text))return false;
  const pa=an.list.indexOf(a),pb=an.list.indexOf(b);
  return pa>=0&&pb>=0&&an.pos[pa]>an.pos[pb];
 }
 function terms(question){
  const m=String(question||'').match(/(?:differences? between|distinguish between|compare|difference between)\s+(?:a |an |the )?(.+?)\s+and\s+(?:a |an |the )?(.+?)(?=[,.?;]|\s+(?:giving|with|for|in|when|storage|interface)\b|$)/i);
  if(!m)return null;const t1=new Set(toks(m[1])),t2=new Set(toks(m[2]));const d1=[...t1].filter(x=>!t2.has(x)),d2=[...t2].filter(x=>!t1.has(x));
  if(!d1.length||!d2.length)return null;const ex=a=>a.flatMap(t=>ABBR[t]?[t,...toks(ABBR[t])]:[t]);return[ex(d1),ex(d2)];
 }
 function cmdOf(q){
  const s=String(q||'').toLowerCase();
  if(/\b(to what extent|how far|assess|evaluate|discuss|how (?:significant|important|successful|valid|convincing)|do you agree|validity)\b/.test(s))return 'extended';
  if(/\b(compare|distinguish|difference between|differ)\b/.test(s))return 'compare';
  if(/\b(explain|justify|why|analyse|analyze)\b/.test(s))return 'explain';
  if(/\b(describe|outline|summarise)\b/.test(s))return 'describe';
  if(/\b(state|identify|give|name|list|what is|define|which)\b/.test(s))return 'state';
  return 'explain';
 }
 function guessSubject(q,opts){if(opts.subject)return opts.subject;const t=String(q.topic||'');if(/^[A-F]\d$/.test(t))return 'it';return 'gen'}

 /* ---------- main marking ---------- */
 /* ---------- topic knowledge (notes, flashcards, mark schemes of the topic) ---------- */
 const KCACHE=new Map();
 function knowledge(text){
  if(!text)return null;const key=(VEC?'v':'n')+text.length+':'+text.slice(0,80);if(KCACHE.has(key))return KCACHE.get(key);
  const plain=String(text).replace(/<[^>]+>/g,' ').replace(/&amp;/g,'&').replace(/&[a-z]+;/g,' ');
  const terms=new Set();
  for(const w of words(plain)){if(STOP.has(w)||w.length<4)continue;const id=vid(w);if(/^\d{4}$/.test(w)||(VEC?(id<0||id>2500):w.length>=7))terms.add(canon(w))}
  (plain.match(/\b[A-Z][a-z]{2,}\b/g)||[]).forEach(n=>{const w=n.toLowerCase();if(!STOP.has(w))terms.add(canon(w))});
  const k={terms};KCACHE.set(key,k);if(KCACHE.size>200)KCACHE.delete(KCACHE.keys().next().value);return k;
 }
 function topicHits(list,kn,qset){const hit=new Set();for(const t of list){if(t[0]==='§'||qset.has(t))continue;if(kn.terms.has(t))hit.add(t)}return hit}
 function mark(q,answer,opts){
  opts=opts||{};
  const text=String(answer||'').trim(),nw=(text.match(/\S+/g)||[]).length;
  const scheme=(q.scheme||[]).filter(Boolean),marks=q.marks||1,cmd=cmdOf(q.question),subj=guessSubject(q,opts);
  const A=acr((q.question||'')+' '+scheme.join(' '));
  const qset=new Set(toks(q.question||''));const qcon=new Set(conceptsIn(words(q.question||'')).keys());Object.defineProperty(A,'__qw',{value:new Set(words(q.question||'').map(stem))});Object.defineProperty(A,'__qs',{value:new Set(words(q.question||'').map(stem))});
  const base={score:0,level:'',credited:[],missed:scheme.slice(),partial:[],modelAnswer:model(q),annot:[],strands:null,confidence:'high',command:cmd,flags:[]};
  if(nw<3)return Object.assign(base,{feedback:'There isn’t enough here to mark yet. Write your answer in full sentences, then mark it again.',nextStep:'Write at least one full sentence for each mark available.'});
  /* sentences, de-duplicated */
  const seenS=new Set();const sents=sentences(text);
  const an=sents.map(s=>{const a=analyse(s,A);const key=a.list.slice().sort().join(' ');a.dup=key.length>8&&seenS.has(key);seenS.add(key);return a});
  const allList=an.flatMap(a=>a.dup?[]:a.list),all={text,list:allList,set:new Set(allList),negAt:[],down:true};
  /* restated question / padding / keyword list */
  const content=allList.filter(t=>t[0]!=='§');
  const inQ=content.filter(t=>qset.has(t)).length;
  const restated=content.length>0&&inQ/content.length>=.75&&new Set(content).size<=qset.size+3;
  const stopShare=words(text).filter(w=>STOP.has(w)).length/Math.max(1,words(text).length);
  const stuffed=nw>=5&&stopShare<.07&&cmd!=='state';
  /* match every scheme point to its best sentence or pair of sentences */
  const cps=scheme.map(p=>compile(p,qset,A,qcon));
  const TT=terms(q.question);
  const anchorOf=p=>{if(!TT)return -1;const pt=new Set(toks(p).concat(words(p).map(w=>ABBR[w]?toks(ABBR[w]):[]).flat()));const a=TT[0].some(t=>pt.has(t)),b=TT[1].some(t=>pt.has(t));return a&&!b?0:b&&!a?1:-1};
  const tags=an.map(()=>[]);const annot_tags=i=>tags[i].filter(x=>x.h>0||x.contra);
  const res=cps.map((cp,pi)=>{
   let best={h:0,m:0,at:[]};
   const labHere=!cp.alts&&cp.nLab&&an.some(a=>{for(let i=0;i<cp.nLab;i++)if(cp.groups[i].some(t=>a.set.has(t)||a.qc.has(t)))return true;return false});
   an.forEach(a=>a.anchor=labHere);
   const tryWin=(win,at)=>{const r=scorePoint(cp,win);if(r.h>best.h||r.h===best.h&&r.m>best.m)best={...r,at,win}};
   an.forEach((a,i)=>{if(!a.dup)tryWin(a,[i])});
   if(best.h<1)for(let i=0;i+1<an.length;i++){const a=an[i],b=an[i+1];const win={text:a.text+' '+b.text,list:a.list.concat(b.list),set:new Set(a.list.concat(b.list)),qc:new Set([...a.qc,...b.qc]),anchor:labHere,negAt:[],down:true,sv:a.sv.concat(b.sv),mv:a.mv&&b.mv?a.mv.map((x,k)=>x+b.mv[k]):a.mv||b.mv};const r=scorePoint(cp,win);if(r.h>best.h){best={...r,at:[i,i+1],win}}}
   if(best.h<1&&cp.generic){const r=scorePoint(cp,all);if(r.h>best.h)best={...r,at:[]}}
   let contra=false;
   const cpx=best.sub||cp;
   if(best.h>0&&best.at.length===1&&negated(cpx,an[best.at[0]],best.hitIdx)){contra=true;best.h=0}
   if(best.h>0&&best.at.length===1&&cpx.order&&reversed(cpx.order,an[best.at[0]])){contra=true;best.h=0}
   if(best.h>0&&best.at.length===1&&opposed(cpx,an[best.at[0]])){contra=true;best.h=0}
   const ak=anchorOf(cp.p);if(best.h>0&&ak>=0&&best.at.length){let ws=new Set(best.at.flatMap(i=>an[i].list));if(best.at.length===1){const cls=an[best.at[0]].text.split(/[,;]|\band\s+(?=(?:a|an|the)\b)|\bwhereas\b|\bwhile\b|\bbut\b/i).map(c=>new Set(toks(c)));const ptk=new Set((cpx.groups||[]).flat());let bi=-1,bc=0;cls.forEach((c,i)=>{let n=0;c.forEach(t=>{if(ptk.has(t))n++});if(n>bc){bc=n;bi=i}});if(bi>=0)ws=cls[bi]}
   const own=TT[ak].some(t=>ws.has(t)),oth=TT[1-ak].some(t=>ws.has(t));if(oth&&!own){contra=true;best.h=0}}
   best.at.forEach(i=>tags[i].push({pi,h:best.h,contra}));
   if(contra)tags[best.at[0]].push({pi,h:0,contra:true});
   return{p:cp.p,h:best.h,contra,m:best.m,at:best.at};
  });
  const miscon=[];an.forEach((a,i)=>{const m=MISCON.find(x=>x[0].test(a.text));if(m){miscon.push({i,fix:m[1]});if(m[2])res.forEach(r=>{if(r.h>0&&r.at&&r.at.length&&r.at.every(j=>j===i)){r.h=0;r.contra=true}})}});
  /* one sentence can't earn the same idea twice: if two points share a sentence and overlap heavily, keep both only if the sentence is long */
  const credited=res.filter(r=>r.h>=1).map(r=>r.p),partial=res.filter(r=>r.h>0&&r.h<1).map(r=>r.p),missed=res.filter(r=>r.h<1).map(r=>r.p),contras=res.filter(r=>r.contra).map(r=>r.p);
  const rel=content.filter(t=>qset.has(t)).length;
  const KN=knowledge(opts.knowledge);const tHits=KN?topicHits(allList,KN,qset):new Set();const tUse=tHits.size;
  const offTopic=credited.length===0&&partial.length===0&&rel===0&&!an.some(a=>a.list.some(t=>t[0]==='§'&&cps.some(c=>(c.alts||[c]).some(x=>x.groups&&x.groups.some(g=>g.includes(t))))));
  /* writing features */
  const reasonN=count(REASON,text)+Math.round(count(ANAL,text)*.7),evalN=count(EVAL,text),judge=JUDGE.test(text),examples=test(EXAMPLE,text);
  const quotes=count(QUOTE,text),spec=count(SPECIFIC,text),tech=count(TECH,text);
  const evalN0=count(EVAL,text);let twoSided=CON.test(text)&&(PRO.test(text)||evalN0>=3);
  const paras=text.split(/\n\s*\n/).filter(s=>s.trim().length>40).length||1;
  const lastPart=an.slice(Math.floor(an.length*.6)).map(a=>a.text).join(' ');
  const endJudge=JUDGE.test(lastPart)||JUDGE.test(an[0].text);
  const reasonSents=an.filter(a=>test(REASON,a.text)).length;
  if(!twoSided){const ci=an.findIndex(a=>/^(however|but|on the other hand|although|whereas|despite|nevertheless|yet)\b|\b(however|on the other hand)\b/i.test(a.text));if(ci>0){const hitAt=res.filter(r=>r.h>0&&r.at).flatMap(r=>r.at);if(hitAt.some(i=>i<ci)&&hitAt.some(i=>i>=ci))twoSided=true}}
  /* annotations for every sentence */
  const annot=an.map((a,i)=>{const t=tags[i];let cls='none';const mc=miscon.find(m=>m.i===i);if(t.some(x=>x.contra))cls='neg';else if(t.some(x=>x.h>=1))cls='hit';else if(t.some(x=>x.h>0))cls='part';
   const extra=[];if(test(REASON,a.text))extra.push('reason');if(test(EVAL,a.text))extra.push('eval');if(JUDGE.test(a.text))extra.push('judge');if(test(QUOTE,a.text))extra.push('quote');if(test(EXAMPLE,a.text))extra.push('example');if(a.dup)extra.push('repeat');
   return{text:a.text,cls,fix:mc?mc.fix:'',pts:[...new Set(t.filter(x=>x.h>0||x.contra).map(x=>x.pi+1))],extra}});
  const flags=[];if(restated)flags.push('restated');if(stuffed)flags.push('list');if(contras.length)flags.push('contradiction');if(miscon.length)flags.push('misconception');if(an.some(a=>a.dup))flags.push('repeat');
  let score,level='',strands=null,caps=[];
  if(marks<8){
   let pts=credited.length+partial.length*.5;
   let extraValid=0;
   if(KN&&EXTRA_ON&&marks>=3&&pts<marks&&credited.length>=1&&!stuffed){an.forEach((a,i)=>{if(extraValid>=1||a.dup)return;if(annot_tags(i).length)return;if(a.ws.length<8)return;const th=topicHits(a.list,KN,qset);if(th.size>=EXTRA_MIN&&(test(REASON,a.text)||test(EXAMPLE,a.text)))extraValid+=.5});pts+=extraValid}
   if((cmd==='explain'||cmd==='describe'||cmd==='extended')&&marks>=4&&credited.length>=marks/2){const dev=annot.filter(a=>a.cls==='hit'&&(a.extra.includes('reason')||a.extra.includes('example')||a.text.split(/\s+/).length>=16)).length;pts=Math.min(Math.max(pts,credited.length+dev*.5),marks)}
   if(cmd==='explain'&&reasonN===0&&marks>=2&&nw<marks*9&&credited.length<marks&&!/what is meant by|define|definition/i.test(q.question||'')){if(pts>Math.ceil(marks/2))caps.push('explain');pts=Math.min(pts,Math.ceil(marks/2))}
   if(/\bcompare\b/i.test(q.question||'')&&marks>=3&&!COMPARE.test(text)){if(pts>marks-1)caps.push('compare');pts=Math.min(pts,marks-1)}
   if(cmd==='extended'&&marks>=4&&!twoSided){if(pts>marks-1)caps.push('onesided');pts=Math.min(pts,marks-1)}
   if(stuffed){if(pts>Math.floor(marks/2))caps.push('list');pts=Math.min(pts,Math.floor(marks/2))}
   score=Math.max(0,Math.min(marks,Math.floor(pts+(credited.length>=Math.max(1,Math.floor(marks/4))?PART_ROUND:0)+1e-9)));
   if(offTopic||restated)score=0;
  }else{
   const levels=opts.levels||[['Level 3 (top)'],['Level 2'],['Level 1']],N=levels.length;
   const big=marks>=20,tgt=opts.target||marks*30;
   const cov=scheme.length?(credited.length+partial.length*.5)/scheme.length:0;
   const S=v=>Math.max(0,Math.min(1,v));
   const eng=subj==='eng',hist=subj==='hist',psy=subj==='psy';
   const descrQ=cmd!=='extended'&&!/\bcompar/i.test(q.question||'');
   const nS=Math.max(1,an.length),dens=(x,per)=>S(x/Math.max(2,nS*per));
   const props=(text.match(/(?:^|[^.!?]\s)([A-Z][a-z]{2,})/g)||[]).length;
   const kexp=big?KN_BIG:KN_MID;
   let kn=descrQ?S(.85*S(cov*1.15)+.15*S(spec/3)):S(.7*S(cov*1.3)+.3*S(spec/(big?5:3)+(eng?quotes/(big?6:4):0)));
   if(KN)kn=Math.max(kn,S((1-KN_W)*kn+KN_W*S(tUse/kexp)));
   const anl=S(.65*Math.max(S(reasonN/(big?8:5)),dens(reasonSents,.6))+.35*(eng?Math.max(S(tech/(big?6:4)),dens(tech+quotes,.3)):Math.max(S((spec+reasonSents)/(big?8:5)),dens(spec+reasonSents,.5))));
   const ev=S(.55*Math.max(S(evalN/(big?7:4)),dens(evalN,.35))+.45*(twoSided||psy&&evalN>=2?1:0));
   const js=S(.5*(endJudge?1:judge?.6:0)+.25*S(paras/(big?4:3))+.25*S(nw/tgt));
   strands=[
    {k:'Knowledge',v:kn,tip:eng?'Use precise references and short embedded quotations.':'Cover more of the key points with precise, specific detail (names, dates, figures, studies).'},
    {k:eng?'Analysis of methods':'Analysis',v:anl,tip:eng?'Name the writer’s methods and explain the effect of specific words.':hist?'Explain how and why each factor caused the outcome, and link factors together.':'Develop each point: say why it matters using “because” or “this means”.'},
    {k:'Evaluation',v:ev,tip:psy?'Add strengths and limitations with evidence (research support, validity, ethics, alternatives).':'Weigh up both sides: counter-arguments, limitations and alternative views.'},
    {k:'Judgement and structure',v:js,tip:'Open with a clear argument, use paragraphs, and finish with a supported judgement.'}
   ];
   const descr=descrQ;
   const wts=descr?[.8,.1,0,.1]:eng?[.3,.3,.2,.2]:hist?[.35,.25,.2,.2]:psy?[.4,.15,.35,.1]:[.35,.25,.25,.15];
   if(descr){strands[2].v=Math.max(strands[2].v,.5);strands[3].v=Math.max(strands[3].v,S(.5+.5*S(nw/tgt)))}
   let comp=strands.reduce((a,s,i)=>a+s.v*wts[i],0);
   const lt=Math.min(tgt,marks<=12?marks*22:tgt)*(descr?.6:1);
   comp*=Math.min(1,.6+.4*nw/(lt*.6));
   comp=1-Math.pow(1-S(comp),1.25);
   let li=Math.min(N-1,Math.max(0,N-Math.ceil(comp*N)));
   const evaluative=cmd==='extended';
   const cap=(min,why)=>{if(li<min){li=min;caps.push(why)}};
   if(evaluative&&!endJudge&&!psy)cap(1,'judgement');
   if(evaluative&&!twoSided&&!psy)cap(Math.max(1,Math.ceil(N/2)-1),'onesided');
   if(psy&&evaluative&&evalN===0)cap(Math.ceil(N/2),'noeval');
   if(eng&&quotes===0&&props<4&&marks>=15&&!/\bintroduction\b/i.test(q.question||''))cap(Math.ceil(N/2),'quotes');
   if(/\bcompar/i.test(q.question||'')&&!COMPARE.test(text))cap(1,'compare');
   if(stuffed)cap(N-1,'list');
   if(nw<lt*.06)cap(N-1,'short');else if(nw<lt*.12)cap(Math.max(1,N-2),'short');else if(nw<lt*.3)cap(1,'short');
   const lo=Math.max(1,Math.floor(marks*(N-1-li)/N)+1),hi=Math.max(lo,Math.floor(marks*(N-li)/N));
   const frac=caps.length?.6:S(comp*N-(N-1-li));
   score=lo+Math.round(frac*(hi-lo));if(opts.debug)opts.debug.comp=comp;
   level=levels[li][0];
   if(offTopic||restated){score=0;level=''}
   if(!res.some((r,i)=>r.h>0&&!cps[i].generic))score=Math.min(score,1);
  }
  /* confidence in the mark */
  let confidence='high';
  const unmatchedLong=!offTopic&&nw>=Math.min(60,(opts.target||marks*25)*.5)&&credited.length<=scheme.length*.25;
  if(unmatchedLong||contras.length)confidence='low';else if(partial.length>credited.length||marks>=8)confidence='medium';
  const fb=feedback({miscon,q,score,marks,cmd,subj,credited,missed,partial,contras,caps,strands,reasonN,evalN,judge:endJudge,examples,quotes,nw,target:opts.target,offTopic,restated,stuffed});
  return{score,level,feedback:fb.text,nextStep:fb.next,credited,missed,partial,contradicted:contras,modelAnswer:model(q),annot,strands,confidence,command:cmd,flags,caps};
 }
 const CAPTXT={noeval:'There is no evaluation yet, so it can’t reach the higher levels.',judgement:'It can’t reach the top level without a clear, supported final judgement.',onesided:'It is one-sided, which holds the mark back: examiners reward weighing both sides.',quotes:'Without quotations or close references to the text, it can’t go above the middle levels.',compare:'The question asks you to compare, but the answer treats each side separately.',list:'It reads like a list of key words: examiners need developed sentences.',short:'It is too short for the marks available.',explain:'You named points but didn’t explain them, so only half the marks are available.'};
 function feedback(f){
  const p=f.score/f.marks;
  if(f.restated)return{text:'You’ve mostly repeated the question back. Examiners give no credit for that: add your own points.',next:'Start with a fact or idea that isn’t already in the question.'};
  if(f.offTopic)return{text:'Your answer doesn’t seem to match this question yet. Re-read the question, underline the key words, and use the terms from the topic.',next:'Underline the command word and topic in the question, then answer exactly that.'};
  const out=[];
  out.push(p>=.85?'Excellent: this is a top answer that covers almost everything the mark scheme rewards.':p>=.6?'Good answer with a solid core of creditworthy material.':p>=.35?'A reasonable start, but key content is missing or underdeveloped.':'This needs more relevant detail before it would score well.');
  if(f.miscon&&f.miscon.length)out.push(`Factual error: ${f.miscon[0].fix}`);
  else if(f.contras.length)out.push(`Careful: one of your sentences says the opposite of a mark-scheme point ("${f.contras[0]}"), so it earned nothing.`);
  f.caps.forEach(c=>{if(CAPTXT[c])out.push(CAPTXT[c])});
  let next='';
  if(f.marks>=8&&f.strands){
   const best=f.strands.slice().sort((a,b)=>b.v-a.v)[0],worst=f.strands.slice().sort((a,b)=>a.v-b.v)[0];
   if(best.v>=.55)out.push(`Strongest area: ${best.k.toLowerCase()}.`);
   next=f.caps.includes('judgement')?'Add a final paragraph that answers the question directly and says why.':f.caps.includes('quotes')?'Add two or three short quotations and analyse a key word in each.':f.caps.includes('onesided')?'Add a paragraph on the other side of the argument, then weigh it up.':worst.tip;
   if(f.missed.length&&!f.caps.length&&worst.v>.6)next=`To push higher, also cover “${f.missed[0]}”.`;
  }else{
   if(f.cmd==='explain'&&f.reasonN===0)next='Explain questions need reasons: link each point with “because” or “so”.';
   else if(f.missed.length&&p<1)next=`The quickest extra mark: ${cue(f.missed[0])}`;
   else if(/example/i.test(f.missed.join(' '))&&!f.examples)next='Add a specific example to back up your point.';
   if(p>=1)next='Full marks. Try a harder question or a longer answer on this topic.';
  }
  return{text:out.join(' '),next};
 }
 function cue(point){const t=String(point).split(/[:–—(]/)[0].trim();return `write about “${t.length>2?t:point}”.`}
 function model(q){const s=(q.scheme||[]).filter(Boolean);return s.length?`A full-mark answer would cover: ${s.join('; ')}.`:''}
 /* exam technique for each command word */
 function plan(q){
  const cmd=cmdOf(q.question),m=q.marks||1;
  if(cmd==='state')return `State (${m} mark${m>1?'s':''}): give ${m} separate, precise point${m>1?'s':''}. No explanation needed.`;
  if(cmd==='describe')return `Describe (${m} marks): make about ${Math.ceil(m/2)} point${m>2?'s':''}, each with a linked detail or example.`;
  if(cmd==='compare')return `Compare (${m} marks): for each feature, say how the two things differ, using “whereas” or “however”.`;
  if(cmd==='explain'&&m<8)return `Explain (${m} marks): make ${Math.max(1,Math.floor(m/2))} point${m>=4?'s':''}, and back each one with a reason using “because”, “so” or “this means”.`;
  return `Extended answer (${m} marks): open with your argument, write ${m>=20?'3–4':'2–3'} developed paragraphs with evidence, weigh up the other side, then finish with a supported judgement. Aim for about ${m>=20?m*25:m*30} words.`;
 }
 /* progressive hints: 1 = technique, 2 = cue words, 3 = one full point */
 function hint(q,n){
  if(n<=1)return plan(q);
  const qset=new Set(toks(q.question||'')),scheme=(q.scheme||[]).filter(Boolean);
  if(n===2){const cues=scheme.map(p=>{const t=words(p).filter(w=>!STOP.has(w)&&w.length>3&&!qset.has(canon(w)));return t.sort((a,b)=>b.length-a.length)[0]}).filter(Boolean);
   const u=[...new Set(cues)].slice(0,Math.min(5,Math.max(2,scheme.length-1)));
   return u.length?`Think about: ${u.join(', ')}.`:plan(q)}
  const pick=scheme[Math.floor(Math.random()*scheme.length)];
  return pick?`One point the examiner wants: “${pick}”. Now explain it in your own words.`:plan(q);
 }
 /* builds extra practice questions from flashcards */
 function fromCard(c){
  const [topic,term,def]=c;
  let parts=String(def).split(/;|:|\.\s|,\s(?=and |or |but |which |so )|\s–\s|\s—\s/).map(s=>s.replace(/\.$/,'').trim()).filter(s=>s.split(/\s+/).length>=2);
  if(!parts.length)parts=[def];
  parts=parts.slice(0,3);const marks=parts.length;
  const stems=[`Explain what is meant by "${term}".`,`Outline what is meant by "${term}".`,`What is meant by "${term}"? Give a clear definition.`];
  return{topic,marks,question:stems[Math.floor(Math.random()*stems.length)],scheme:parts,command:'Explain',generated:true};
 }
 function tune(o){if(o.T_SOFT)T_SOFT=o.T_SOFT;if(o.W_SOFT)W_SOFT=o.W_SOFT;if(o.SIM_UP)SIM_UP=o.SIM_UP;if(o.SIM_PART)SIM_PART=o.SIM_PART;if(o.SIM_SOFT)SIM_SOFT=o.SIM_SOFT;if(o.HARD_FRAC!==undefined)HARD_FRAC=o.HARD_FRAC;if(o.PART_ROUND!==undefined)PART_ROUND=o.PART_ROUND;for(const k of ['KN_W','KN_BIG','KN_MID','EXTRA_ON','EXTRA_MIN'])if(o[k]!==undefined)eval(k+'=o[k]')}
 async function loadVectors(url){try{if(typeof DecompressionStream==='undefined')return false;const t=await (await fetch(url)).text();const a=t.indexOf('\n'),b=t.indexOf('\n',a+1);const h=JSON.parse(t.slice(0,a));const bin=Uint8Array.from(atob(t.slice(b+1)),c=>c.charCodeAt(0));const ds=new Blob([bin]).stream().pipeThrough(new DecompressionStream('gzip'));const buf=await new Response(ds).arrayBuffer();useVectors({dim:h.dim,words:t.slice(a+1,b).split(' '),data:new Int8Array(buf)});return true}catch(e){return false}}
 function knowledgeFor(topic,{notes,cards,bank}={}){let t='';if(notes&&notes[topic])t+=notes[topic]+' ';(cards||[]).forEach(c=>{if(c[0]===topic)t+=c[1]+'. '+c[2]+' '});(bank||[]).forEach(b=>{if(b[0]===topic)t+=b[3].join('. ')+' '});return t}
 function nearWords(w,k){if(!VEC)return[];const a=vid(String(w).toLowerCase());if(a<0)return[];const out=[];for(let i=0;i<Math.min(VEC.n,30000);i++){if(i===a)continue;const c=vcos(a,i);if(c>.62){out.push([c,i])}}out.sort((x,y)=>y[0]-x[0]);const inv=[];for(const [c,i] of out.slice(0,k||6)){inv.push(i)}const names=[];if(inv.length){for(const [w2,i] of VEC.map){if(inv.includes(i))names.push(w2)}}return names}
 const util={known:w=>vid(String(w).toLowerCase())>=0,words,stem,canon,STOP,ABBR,embed:t=>meanVec(words(t)),cos:(a,b)=>a&&b?mcos(a,b):0,nearWords};
 return{mark,knowledgeFor,fromCard,hint,plan,cmdOf,useVectors,loadVectors,tune,util,hasVectors:()=>!!VEC,version:4};
})();

/* Results display shared by both sites */
MARKER.ui=(()=>{
 const E=v=>String(v==null?'':v).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'})[c]);
 const CSS=`.mk-next{border-left:4px solid var(--acc);background:var(--card);border-radius:0 12px 12px 0;padding:10px 14px;margin:12px 0}
.mk-h{font:700 15px Inter,system-ui,sans-serif;margin:16px 0 6px}
.mk-ann{background:var(--card);border-radius:14px;padding:12px 16px;line-height:1.95;margin:6px 0 4px;overflow-wrap:anywhere}
.mk-s{border-radius:4px;padding:1px 2px;-webkit-box-decoration-break:clone;box-decoration-break:clone}
.mk-hit{background:color-mix(in srgb,#12a36b 24%,transparent)}
.mk-part{background:color-mix(in srgb,#e0a800 30%,transparent)}
.mk-neg{background:color-mix(in srgb,#e5383b 18%,transparent);text-decoration:underline wavy #e5383b;text-underline-offset:4px}
.mk-none{color:var(--mut)}
.mk-b{display:inline-block;font:700 11px/1 Inter,system-ui,sans-serif;padding:3px 6px;border-radius:999px;margin:0 2px 0 4px;vertical-align:2px;color:#fff;background:#0f8a5b}
.mk-b.p{background:#9a6b00}.mk-b.n{background:#c62828}.mk-b.t{background:none;color:var(--acc);border:1px solid currentColor;font-weight:600}
.mk-fix{color:light-dark(#b3261e,#ff8a80);font-size:14px;margin:4px 0}
.mk-leg{font-size:13px;color:var(--mut);display:flex;gap:6px 14px;flex-wrap:wrap;margin-bottom:6px}
.mk-leg span::before{content:"";display:inline-block;width:12px;height:12px;border-radius:3px;margin-right:5px;vertical-align:-1px;background:var(--c)}
.mk-str{display:grid;gap:8px;margin:6px 0 4px}
.mk-row{display:grid;grid-template-columns:minmax(0,11em) minmax(0,1fr) 3.2em;gap:10px;align-items:center;font-size:14px}
.mk-bar{height:10px;border-radius:99px;background:var(--line);overflow:hidden}.mk-bar i{display:block;height:100%;border-radius:99px;background:var(--acc);transition:width .9s ease-out}
.mk-conf{font-size:14px;color:var(--mut);margin:8px 0}
.mk-hint{background:var(--card);border-radius:12px;padding:10px 14px;margin:10px 0 0}
.mk-hint b{color:var(--acc)}
@media (prefers-reduced-motion:reduce){.mk-bar i{transition:none}}`;
 if(typeof document!=='undefined'&&!document.getElementById('mk-css')){const st=document.createElement('style');st.id='mk-css';st.textContent=CSS;document.head.appendChild(st)}
 function annot(r,q){
  const badges=a=>{let b='';const hit=a.cls==='hit',part=a.cls==='part';
   a.pts.forEach(n=>{const p=(q.scheme||[])[n-1]||'';const ok=(r.credited||[]).includes(p),pa=(r.partial||[]).includes(p);
    b+=`<span class="mk-b${ok?'':pa?' p':' n'}" title="${E(p)}">${ok?'✓':pa?'½':'✗'}${n}</span>`});
   if(a.cls==='neg'&&!a.pts.length||a.fix&&a.cls!=='neg')b+='<span class="mk-b n">✗ error</span>';
   if((q.marks||0)>=6){if(a.extra.includes('eval'))b+='<span class="mk-b t">eval</span>';if(a.extra.includes('judge'))b+='<span class="mk-b t">judgement</span>'}
   if(a.extra.includes('repeat'))b+='<span class="mk-b t">repeat</span>';
   return b};
  const body=r.annot.map(a=>`<span class="mk-s mk-${a.cls}">${E(a.text)}</span>${badges(a)} `).join('');
  const fixes=r.annot.filter(a=>a.fix).map(a=>`<p class="mk-fix">✗ ${E(a.fix)}</p>`).join('');
  return `<p class="mk-h">Big John marked your answer</p><div class="mk-leg"><span style="--c:color-mix(in srgb,#12a36b 45%,transparent)">earned a mark</span><span style="--c:color-mix(in srgb,#e0a800 55%,transparent)">partly there</span><span style="--c:color-mix(in srgb,#e5383b 40%,transparent)">wrong</span><span style="--c:var(--line)">no credit</span></div><div class="mk-ann">${body}</div>${fixes}<p class="mk-leg" style="margin-top:2px">The numbers match the mark-scheme points below. Hover or tap a badge to see the point.</p>`;
 }
 function strands(r){
  if(!r.strands)return '';
  return `<p class="mk-h">Skills breakdown</p><div class="mk-str">${r.strands.map(s=>`<div class="mk-row"><span>${E(s.k)}</span><span class="mk-bar"><i style="width:${Math.round(s.v*100)}%"></i></span><span>${Math.round(s.v*100)}%</span></div>`).join('')}</div>`;
 }
 function html(r,q,ring){
  const li=a=>(a||[]).map(x=>`<li>${E(x)}</li>`).join('');
  const missedOnly=(r.missed||[]).filter(x=>!(r.partial||[]).includes(x));
  const conf=r.confidence==='low'?'<p class="mk-conf">Not sure about this one: I couldn’t match much of your answer to the mark scheme. If you used different wording, compare it with the mark scheme yourself.</p>':(q.marks||0)>=8?'<p class="mk-conf">Essay marks are an estimate. Check your answer against the level descriptors too.</p>':'';
  return `<div class="rtop">${ring?ring(r.score,q.marks):''}<p>${r.level?`<b>${E(r.level)}.</b> `:''}${E(r.feedback)}</p></div>${r.nextStep?`<div class="mk-next"><b>Next step:</b> ${E(r.nextStep)}</div>`:''}${strands(r)}${r.annot&&r.annot.length?annot(r,q):''}${r.credited.length?`<p class="mk-h">Credited</p><ul class="ok">${li(r.credited)}</ul>`:''}${(r.partial||[]).length?`<p class="mk-h">Partly there: add more detail</p><ul class="no">${li(r.partial)}</ul>`:''}${missedOnly.length?`<p class="mk-h">To gain more marks</p><ul class="no">${li(missedOnly)}</ul>`:''}${conf}<details><summary><b>What a full-mark answer covers</b></summary><p>${E(r.modelAnswer)}</p><p>${E(MARKER.plan(q))}</p></details>`;
 }
 function hintBtn(q,btn,box){
  let n=0;btn.onclick=()=>{n=Math.min(3,n+1);box.innerHTML=`<div class="mk-hint"><b>Hint ${n} of 3.</b> ${E(MARKER.hint(q,n))}</div>`;btn.textContent=n<3?`Another hint (${n+1} of 3)`:'No more hints';btn.disabled=n>=3};
 }
 return{html,hintBtn,css:CSS};
})();
/* load the word-meaning file in the background; marking works without it until it arrives */
if(typeof window!=='undefined'&&typeof document!=='undefined'&&window.fetch){
 const VEC=new URL('vec.txt',(document.currentScript&&document.currentScript.src)||location.href).href;
 const go=()=>MARKER.loadVectors(VEC).then(ok=>{const m=document.getElementById('mode');if(ok&&m&&!/meaning/.test(m.textContent))m.textContent+=' Word-meaning engine: on.';document.documentElement.dataset.vectors=ok?'on':'off'});
 if(document.readyState==='complete')setTimeout(go,800);else window.addEventListener('load',()=>setTimeout(go,800));
}
if(typeof module!=='undefined')module.exports=MARKER;

window.SUBJECTS=window.SUBJECTS||{};
SUBJECTS.hist={
name:'History',
boards:{
 AQA:{code:'7042',desc:'Component 1 Breadth study, Component 2 Depth study, plus a historical investigation (coursework).'},
 Edexcel:{code:'9HI0',desc:'Paper 1 Breadth with interpretations, Paper 2 Depth study, Paper 3 Themes in breadth, plus coursework.'},
 OCR:{code:'H505',desc:'Unit 1 British period, Unit 2 Non-British period, Unit 3 Thematic study, plus a topic-based essay.'}
},
facts:{
 AQA:[['2 × 2 h 30','exams, 80 marks each (40%)'],['20%','historical investigation'],['200 years','minimum span across your course'],['7042','AQA code']],
 Edexcel:[['3','exams: 30% / 20% / 30%'],['20%','coursework'],['20','marks a question'],['9HI0','Edexcel code']],
 OCR:[['3','exams: 25% / 15% / 40%'],['20%','topic-based essay'],['3,000–4,000','words of coursework'],['H505','OCR code']]
},
areas:[['SK','Exam skills',['AQA','Edexcel','OCR']],['BR','British history',['AQA','Edexcel','OCR']],['EU','European history',['AQA','Edexcel','OCR']],['WD','World history',['AQA','Edexcel','OCR']]],
topics:(()=>{const all={AQA:'SK',Edexcel:'SK',OCR:'SK'},b={AQA:'BR',Edexcel:'BR',OCR:'BR'},e={AQA:'EU',Edexcel:'EU',OCR:'EU'},w={AQA:'WD',Edexcel:'WD',OCR:'WD'};return[
 ['SRC','Source analysis',all],['INT','Interpretations',all],['ESS','Essay writing',all],['NEA','Coursework',all],
 ['TUD','The Tudors 1485–1603',b],['STU','The Stuarts 1603–1702',b],['MBR','Modern Britain c1900–2007',b],['EMP','The British Empire',b],
 ['RUS','Russia 1855–1964',e],['GER','Germany 1871–1990',e],['ITA','Italy and Fascism',e],['FRV','The French Revolution',e],
 ['USA','USA: civil rights 1850–2009',w],['CWR','The Cold War 1945–91',{AQA:'WD',OCR:'WD'}],['CHN','China 1936–97',w]
]})(),
qtypes:{
 AQA:[['para','Analytical paragraph (practice)','a focused task asking for ONE analytical paragraph (about 200 words) answering a causation, consequence, change or significance question with a judgement'],['interp','Interpretations (30 marks)','an AQA Component 1 Section A-style question: write three short historian-style extracts (clearly labelled as invented for practice) and ask "Using your understanding of the historical context, assess how convincing the arguments in these three extracts are in relation to…" (30 marks)'],['source','Sources (30 marks)','an AQA Component 2 Section A-style question: write three short primary sources (clearly labelled as invented for practice, each with provenance) and ask "With reference to these sources and your understanding of the historical context, assess the value of these three sources to an historian studying…" (30 marks)'],['essay','Essay (25 marks)','an AQA-style 25-mark essay ("‘[statement]’ Assess the validity of this view." or "To what extent…")'],['mcq','Quick-fire multiple choice','']],
 Edexcel:[['para','Analytical paragraph (practice)','a focused task asking for ONE analytical paragraph (about 200 words) with a judgement'],['interp','Interpretations (20 marks)','an Edexcel Paper 1 Section C-style question: write two short historian-style extracts (labelled as invented for practice) and ask "In the light of differing interpretations, how convincing do you find the view that…" (20 marks)'],['source','Sources (20 marks)','an Edexcel Paper 2 or 3 Section A-style source question: write one or two short primary sources (labelled as invented for practice, with provenance) and ask how far they could be used, or to assess their value, for an enquiry (20 marks)'],['essay','Essay (20 marks)','an Edexcel-style 20-mark essay ("How far…", "How significant…", "To what extent…")'],['mcq','Quick-fire multiple choice','']],
 OCR:[['para','Analytical paragraph (practice)','a focused task asking for ONE analytical paragraph (about 200 words) with a judgement'],['source','Source enquiry (30 marks)','an OCR Unit 1-style enquiry: write four short primary sources (labelled as invented for practice, with provenance) and ask "Using these four sources in their historical context, assess how far they support the view that…" (30 marks)'],['short','Short essay (10 marks)','an OCR Unit 2-style 10-mark question asking which of two factors was more important'],['interp','Interpretation (30 marks)','an OCR Unit 3-style question: write two historian-style interpretations (labelled as invented for practice) and ask which is more convincing (30 marks)'],['essay','Essay (20–25 marks)','an OCR-style essay: 20 marks (Units 1 and 2) or a 25-mark thematic essay across a long period (Unit 3)'],['mcq','Quick-fire multiple choice','']]
},
mock:{
 AQA:[[150,'Component 1: Breadth study (2 h 30)',80,'Section A one compulsory interpretations question on three extracts (30); Section B two essays from a choice of three (2 × 25).',null],[150,'Component 2: Depth study (2 h 30)',80,'Section A one compulsory question on three primary sources (30); Section B two essays from a choice of three (2 × 25).',null],[45,'One essay (45 minutes)',25,'One 25-mark essay.',null]],
 Edexcel:[[135,'Paper 1: Breadth with interpretations (2 h 15)',60,'Section A essay (20), Section B essay (20), Section C interpretations on two extracts (20).',null],[90,'Paper 2: Depth study (1 h 30)',40,'Section A source question on two sources (20), Section B essay (20).',null],[135,'Paper 3: Themes in breadth (2 h 15)',60,'Section A source question (20), Section B depth essay (20), Section C breadth essay (20).',null]],
 OCR:[[90,'Unit 1: British period study and enquiry (1 h 30)',50,'Section A source enquiry on four sources (30), Section B essay (20).',null],[60,'Unit 2: Non-British period study (1 hour)',30,'A short essay comparing two factors (10) and an essay (20).',null],[150,'Unit 3: Thematic study and interpretations (2 h 30)',80,'An interpretations question (30) and two thematic essays across the whole period (2 × 25).',null]]
},
levels:[['Level 5 (top)','Very good understanding of the question; well-organised, sustained analysis; precise, well-selected evidence; a fully substantiated judgement.'],['Level 4','Good understanding; analytical and well-organised with accurate evidence; a supported judgement, though some parts less developed.'],['Level 3','Some understanding; analysis mixed with description; relevant but uneven evidence; a partly supported judgement.'],['Level 2','Limited understanding; mostly descriptive; thin or sometimes inaccurate evidence; weak or assertive judgement.'],['Level 1','Very limited understanding; generalised, unsupported statements.']],
pri:{SRC:3,INT:3,ESS:3,NEA:1,TUD:2,STU:2,MBR:2,EMP:2,RUS:2,GER:2,ITA:2,FRV:2,USA:2,CWR:2,CHN:2},
technique:{
AQA:`<div class="topics"><div class="t"><h3>AQA History (7042)</h3><table class="stack"><thead><tr><th>Component</th><th>Structure</th></tr></thead><tbody>
<tr><td>1 Breadth study (2 h 30, 80 marks, 40%)</td><td>Section A: one compulsory question on three historians' extracts (30, AO3). Section B: two essays from three (2 × 25, AO1).</td></tr>
<tr><td>2 Depth study (2 h 30, 80 marks, 40%)</td><td>Section A: one compulsory question on three primary sources (30, AO2). Section B: two essays from three (2 × 25, AO1).</td></tr>
<tr><td>3 Historical investigation (40 marks, 20%)</td><td>A personal study of 3,500–4,500 words, set in about 100 years, not duplicating Components 1 or 2.</td></tr></tbody></table>
<p>Your three components must cover at least 200 years, and include British and non-British history.</p></div>
<div class="t"><h3>Assessment objectives</h3><ul><li><b>AO1:</b> knowledge and understanding to analyse and reach substantiated judgements.</li><li><b>AO2:</b> analyse and evaluate primary sources in context.</li><li><b>AO3:</b> analyse and evaluate interpretations.</li></ul></div></div>`,
Edexcel:`<div class="topics"><div class="t"><h3>Edexcel History (9HI0)</h3><table class="stack"><thead><tr><th>Paper</th><th>Structure</th></tr></thead><tbody>
<tr><td>Paper 1 Breadth with interpretations (2 h 15, 60 marks, 30%)</td><td>Section A essay; Section B essay; Section C interpretations question on two extracts.</td></tr>
<tr><td>Paper 2 Depth study (1 h 30, 40 marks, 20%)</td><td>Section A compulsory source question on two sources; Section B essay.</td></tr>
<tr><td>Paper 3 Themes in breadth with aspects in depth (2 h 15, 60 marks, 30%)</td><td>Section A source question; Section B depth essay; Section C breadth essay.</td></tr>
<tr><td>Coursework (20%)</td><td>One assignment on a centre-set question, assessing AO1 and AO3.</td></tr></tbody></table>
<p>Papers 1 and 2 come as eight linked <b>routes</b> (A–H): one Paper 1 option plus one of its two Paper 2 options. Paper 3 options are numbered 30–39.</p></div>
<div class="t"><h3>Assessment objectives</h3><ul><li><b>AO1:</b> knowledge and understanding to analyse and reach substantiated judgements.</li><li><b>AO2:</b> sources (Papers 2 and 3, Section A).</li><li><b>AO3:</b> interpretations (Paper 1 Section C and coursework).</li></ul></div></div>`,
OCR:`<div class="topics"><div class="t"><h3>OCR History A (H505)</h3><table class="stack"><thead><tr><th>Unit</th><th>Structure</th></tr></thead><tbody>
<tr><td>Unit group 1: British period study and enquiry (1 h 30, 50 marks, 25%)</td><td>A source-based enquiry and a period essay. Units Y101–Y113.</td></tr>
<tr><td>Unit group 2: Non-British period study (1 h, 30 marks, 15%)</td><td>A short essay and a longer essay. Units Y201–Y224.</td></tr>
<tr><td>Unit group 3: Thematic study and historical interpretations (2 h 30, 80 marks, 40%)</td><td>Interpretations of a depth study plus thematic essays covering at least 100 years. Units Y301–Y321.</td></tr>
<tr><td>Y100 Topic-based essay (40 marks, 20%)</td><td>3,000–4,000 words on a topic of your choice.</td></tr></tbody></table></div>
<div class="t"><h3>Assessment objectives</h3><ul><li><b>AO1:</b> knowledge and understanding to analyse and reach substantiated judgements.</li><li><b>AO2:</b> sources (Unit 1 enquiry).</li><li><b>AO3:</b> interpretations (Unit 3 and the topic-based essay).</li></ul></div></div>`
},
priorities:{
AQA:`<div class="topics"><div class="t"><h3><span>1</span>Highest priority</h3><ul><li><b>The 30-mark questions:</b> interpretations (Component 1) and sources (Component 2). Practise the exact AQA wording.</li><li><b>Your two options only.</b> Check your Component 1 letter (1A–1L) and Component 2 letter (2A–2T).</li></ul></div><div class="t"><h3><span>2</span>Then</h3><ul><li><b>25-mark essays:</b> "Assess the validity of this view" needs the named factor plus at least two others, weighed.</li><li>A <b>dated timeline</b> for each option, organised by theme.</li></ul></div></div>`,
Edexcel:`<div class="topics"><div class="t"><h3><span>1</span>Highest priority</h3><ul><li><b>Your route:</b> find your Paper 1 option (1A–1H) and Paper 2 option, and your Paper 3 option (30–39).</li><li><b>Paper 1 interpretations</b> and the <b>source questions</b> on Papers 2 and 3.</li></ul></div><div class="t"><h3><span>2</span>Then</h3><ul><li><b>Paper 3 breadth essays</b> cover long periods, so learn themes and turning points across the whole span.</li><li>20-mark essays: clear criteria and a judgement in every paragraph.</li></ul></div></div>`,
OCR:`<div class="topics"><div class="t"><h3><span>1</span>Highest priority</h3><ul><li><b>Unit 3 (40%):</b> the thematic essays need comparisons across at least 100 years. Learn turning points and patterns, not just events.</li><li><b>Your three unit codes:</b> one from each of Y101–Y113, Y201–Y224 and Y301–Y321.</li></ul></div><div class="t"><h3><span>2</span>Then</h3><ul><li><b>Unit 1 enquiry:</b> group the four sources by argument.</li><li><b>Unit 2:</b> the short 10-mark essay rewards a direct comparison of two factors.</li></ul></div></div>`
},
notes:{
SRC:`<p>Source questions test <b>AO2</b>: how valuable sources are for a particular enquiry. Always judge value for the purpose in the question.</p>
<ul><li><b>Provenance:</b> author, date, type, audience, purpose. Explain how each adds to or limits value.</li><li><b>Tone and emphasis:</b> language, exaggeration, omissions.</li><li><b>Content:</b> test it against your own knowledge of the context.</li><li><b>Value and limitations:</b> a biased source can still be valuable, e.g. as evidence of propaganda aims.</li></ul>
<div class="bd" data-b="AQA"><p><b>AQA Component 2 (30 marks):</b> "With reference to these sources and your understanding of the historical context, assess the value of these three sources to an historian studying…" Evaluate each source in turn. No overall ranking is required.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel Papers 2 and 3 Section A (20 marks):</b> questions ask how far the source(s) can be used, or their value, for an enquiry. Evaluate provenance and content, then reach a judgement on usefulness.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR Unit 1 enquiry (30 marks):</b> "Using these four sources in their historical context, assess how far they support the view that…" Group sources by argument, evaluate them, and reach a judgement on the view.</p></div>`,
INT:`<p>Interpretation questions test <b>AO3</b>: how convincing historians' arguments are.</p>
<ul><li><b>Identify each extract's overall argument</b> in one sentence, then its sub-arguments.</li><li><b>Test the arguments against your own knowledge:</b> what supports, challenges or is missing?</li><li><b>Use precise evidence</b> and reach a judgement on how convincing each is.</li><li><b>Avoid</b> commenting on the historian's background unless your board asks for it.</li></ul>
<div class="bd" data-b="AQA"><p><b>AQA Component 1 (30 marks):</b> "Using your understanding of the historical context, assess how convincing the arguments in these three extracts are in relation to…"</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel Paper 1 Section C (20 marks):</b> "In the light of differing interpretations, how convincing do you find the view that…?" Use both extracts and your own knowledge, then give an overall judgement on the view.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR Unit 3 (30 marks):</b> evaluate two interpretations of an issue from your depth study and judge which is more convincing.</p></div>`,
ESS:`<ul><li><b>Answer in your first line</b>, with your judgement and main criterion.</li><li><b>Paragraphs by factor or theme</b>, each opening with an analytical topic sentence.</li><li><b>Precise evidence:</b> dates, statistics, names, laws.</li><li><b>Weigh factors</b> and show how they link.</li><li><b>A substantiated conclusion</b> that follows from your argument.</li></ul>
<p><b>Second-order concepts:</b> cause, consequence, change and continuity, similarity and difference, significance.</p>
<div class="bd" data-b="AQA"><p><b>AQA (25 marks):</b> "Assess the validity of this view" needs the named factor in depth, weighed against at least two others.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel (20 marks):</b> mark schemes reward clear criteria for judgement; Paper 3 Section C essays span a long period, so compare across it.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR:</b> Unit 3 thematic essays (25 marks) need comparison across the whole period covered, not a sequence of events.</p></div>`,
NEA:`<div class="bd" data-b="AQA"><p><b>AQA historical investigation:</b> 3,500–4,500 words, 40 marks, 20%. Set in a context of about 100 years; must not duplicate Components 1 and 2; uses primary sources and interpretations.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel coursework:</b> 20%, a single assignment on a centre-set question, assessing AO1 and AO3 (interpretations).</p></div>
<div class="bd" data-b="OCR"><p><b>OCR Y100 topic-based essay:</b> 3,000–4,000 words, 40 marks, 20%, on a topic of your choice; a title proposal goes to OCR.</p></div>
<ul><li>Choose a debatable question with plenty of sources and historiography.</li><li>Evaluate sources and interpretations inside your argument, not in separate sections.</li><li>Footnote and keep a bibliography.</li></ul>`,
TUD:`<div class="bd" data-b="AQA"><p><b>AQA:</b> 1C The Tudors: England, 1485–1603 (breadth); 2D Religious conflict and the Church in England, c1529–c1570 (depth).</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel:</b> Route B Paper 1, 1B England, 1509–1603: authority, nation and religion; Paper 3 option 31 Rebellion and disorder under the Tudors, 1485–1603.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR:</b> Y106 England 1485–1558: the Early Tudors; Y107 England 1547–1603: the Later Tudors; Y306 Rebellion and Disorder under the Tudors 1485–1603.</p></div>
<table class="stack"><thead><tr><th>Ruler</th><th>Key events</th></tr></thead><tbody>
<tr><td>Henry VII (1485–1509)</td><td>Bosworth (1485); pretenders Lambert Simnel (Stoke, 1487) and Perkin Warbeck (1491–99); finance through crown lands, bonds and recognisances, Empson and Dudley; Medina del Campo (1489), Étaples (1492), Magnus Intercursus (1496); Arthur married Catherine of Aragon (1501).</td></tr>
<tr><td>Henry VIII (1509–47)</td><td>Wolsey (fell 1529); the "Great Matter"; break with Rome and Act of Supremacy (1534); Thomas Cromwell; dissolution of the monasteries (1536–40); Pilgrimage of Grace (1536).</td></tr>
<tr><td>Edward VI (1547–53)</td><td>Somerset then Northumberland; Books of Common Prayer (1549, 1552); Western and Kett's rebellions (1549); the Lady Jane Grey plot (1553).</td></tr>
<tr><td>Mary I (1553–58)</td><td>Catholic restoration; marriage to Philip of Spain; Wyatt's rebellion (1554); about 280 Protestants burned; loss of Calais (1558).</td></tr>
<tr><td>Elizabeth I (1558–1603)</td><td>Religious Settlement (1559); Northern Rebellion (1569); excommunication (1570); Ridolfi (1571), Throckmorton (1583) and Babington (1586) plots; Mary, Queen of Scots executed (1587); Armada (1588); Essex's rebellion (1601); Poor Law (1601); Nine Years' War in Ireland.</td></tr></tbody></table>
<p><b>Debates:</b> how secure was Henry VII? What caused the break with Rome? Was there a "mid-Tudor crisis"? How successful was the Elizabethan Settlement? Historians: G.R. Elton, Eamon Duffy, Christopher Haigh.</p>`,
STU:`<div class="bd" data-b="AQA"><p><b>AQA:</b> 1D Stuart Britain and the Crisis of Monarchy, 1603–1702 (breadth); 2E The English Revolution, 1625–1660 (depth).</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel:</b> Route C Paper 1, 1C Britain, 1625–1701: conflict, revolution and settlement.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR:</b> Y108 The Early Stuarts and the Origins of the Civil War 1603–1660.</p></div>
<ul><li><b>James I (1603–25):</b> divine right; Gunpowder Plot (1605); failed Great Contract (1610); favourites such as Buckingham; King James Bible (1611).</li>
<li><b>Charles I (1625–49):</b> Petition of Right (1628); Personal Rule (1629–40) with Ship Money and Laud's reforms; Scottish prayer book (1637) and the Bishops' Wars; Short and Long Parliaments (1640); Grand Remonstrance (1641); attempt on the Five Members (1642).</li>
<li><b>Civil Wars:</b> Edgehill (1642), Marston Moor (1644), Naseby (1645); the New Model Army (1645); Levellers and other radicals; trial and execution of Charles I (January 1649).</li>
<li><b>Interregnum:</b> Commonwealth; Cromwell as Lord Protector (1653–58).</li>
<li><b>Restoration and revolution:</b> Charles II (1660); James II (1685–88); the Glorious Revolution (1688); Bill of Rights (1689); Act of Settlement (1701).</li></ul>
<p><b>Debates:</b> long-term constitutional conflict (Whig) vs religion vs short-term mistakes (revisionists such as Conrad Russell).</p>`,
MBR:`<div class="bd" data-b="AQA"><p><b>AQA:</b> 1G Challenge and transformation: Britain, c1851–1964; 2M Wars and Welfare: Britain in Transition, 1906–1957; 2S The Making of Modern Britain, 1951–2007.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel:</b> Route H Paper 1, 1H Britain transformed, 1918–97.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR:</b> Y113 Britain 1930–1997.</p></div>
<ul><li><b>1906–39:</b> Liberal welfare reforms; the vote for women over 30 (1918) and equal franchise (1928); rise of Labour; General Strike (1926); Depression and the National Government (1931); appeasement.</li>
<li><b>1939–51:</b> the Second World War and the home front; the Beveridge Report (1942); Attlee's governments: NHS (1948), nationalisation, welfare state; Indian independence (1947).</li>
<li><b>1951–79:</b> affluence and consensus; Suez (1956); Wilson and the "permissive society" (e.g. 1967 abortion and sexual offences laws); EEC entry (1973); the Winter of Discontent (1978–79).</li>
<li><b>1979–2007:</b> Thatcher: privatisation, the Falklands (1982), the miners' strike (1984–85), the poll tax; Major: Maastricht (1992), Black Wednesday (1992); Blair: devolution, the Good Friday Agreement (1998), Iraq (2003).</li></ul>
<p><b>Debates:</b> was there a post-war consensus? How far did Thatcher transform Britain?</p>`,
EMP:`<div class="bd" data-b="AQA"><p><b>AQA:</b> 1J The British Empire, c1857–1967.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel:</b> Paper 3 option 35.1 Britain: losing and gaining an empire, 1763–1914.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR:</b> Y320 From Colonialism to Independence: The British Empire 1857–1965.</p></div>
<ul><li><b>India:</b> the Indian Rebellion (1857) and direct Crown rule (1858); the Amritsar massacre (1919); the independence movement (Gandhi, Congress, the Muslim League); independence and partition (1947).</li>
<li><b>Africa and expansion:</b> the Suez Canal opens (1869) and Britain buys shares (1875); the "Scramble for Africa" and the Berlin Conference (1884–85); the Boer War (1899–1902).</li>
<li><b>Dominions:</b> self-government for settler colonies; the Statute of Westminster (1931).</li>
<li><b>Decolonisation:</b> Palestine (1948); the Malayan Emergency; the Mau Mau rising in Kenya; the Suez Crisis (1956); Ghana's independence (1957); Macmillan's "wind of change" speech (1960); withdrawal from Aden (1967).</li></ul>
<p><b>Debates:</b> motives for expansion (economic, strategic, humanitarian, "men on the spot"); why decolonisation happened (nationalism, cost, US and UN pressure, changing British attitudes).</p>`,
RUS:`<div class="bd" data-b="AQA"><p><b>AQA:</b> 1H Tsarist and Communist Russia, 1855–1964; 2N Revolution and dictatorship: Russia, 1917–1953; 2T The Crisis of Communism: the USSR and the Soviet Empire, 1953–2000.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel:</b> Route E Paper 1, 1E Russia, 1917–91: from Lenin to Yeltsin; Route C Paper 2, 2C.2 Russia in revolution, 1894–1924; Paper 3 option 38.1 The making of modern Russia, 1855–1991.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR:</b> Y219 Russia 1894–1941; Y318 Russia and its Rulers 1855–1964.</p></div>
<ul><li><b>Alexander II (1855–81):</b> Crimean defeat; emancipation of the serfs (1861); zemstva (1864); opposition; assassinated (1881).</li>
<li><b>Alexander III (1881–94):</b> reaction, Russification, pogroms; industrialisation begins (later led by Witte).</li>
<li><b>Nicholas II (1894–1917):</b> war with Japan and the 1905 Revolution (Bloody Sunday, October Manifesto, the Dumas); Stolypin; the First World War; the February Revolution and abdication (1917).</li>
<li><b>1917:</b> the Provisional Government and Petrograd Soviet; the April Theses; the July Days; the Kornilov affair; the October Revolution.</li>
<li><b>Lenin (1917–24):</b> Brest-Litovsk (1918); Civil War and War Communism; Kronstadt and the NEP (1921).</li>
<li><b>Stalin (1924–53):</b> the power struggle; Five-Year Plans (from 1928); collectivisation and famine (1932–33); the Great Terror (1936–38); the Great Patriotic War.</li>
<li><b>Khrushchev (1953–64):</b> the Secret Speech (1956); the Virgin Lands scheme; the Cuban Missile Crisis (1962); removed (1964).</li>
<li><b>To 1991 (Edexcel, AQA 2T):</b> Brezhnev's stagnation; Gorbachev's glasnost and perestroika; the collapse of the USSR (1991); Yeltsin.</li></ul>
<p><b>Debates:</b> continuity vs change from tsars to communists; was 1917 inevitable? Lenin and Stalin compared. Historians: Richard Pipes, Orlando Figes, Sheila Fitzpatrick, Robert Service.</p>`,
GER:`<div class="bd" data-b="AQA"><p><b>AQA:</b> 1L The quest for political stability: Germany, 1871–1991; 2O Democracy and Nazism: Germany, 1918–1945.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel:</b> Route G Paper 1, 1G Germany and West Germany, 1918–89; Paper 2 options 2D.2 The unification of Germany, c1840–71 and 2E.2 The German Democratic Republic, 1949–90; Paper 3 option 37.2 Germany, 1871–1990: united, divided and reunited.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR:</b> Y221 Democracy and Dictatorships in Germany 1919–1963.</p></div>
<ul><li><b>Imperial Germany (1871–1918):</b> unification under Bismarck; the Kulturkampf; anti-socialist laws; Wilhelm II (from 1888) and Weltpolitik; the First World War and the 1918 revolution.</li>
<li><b>Weimar (1919–33):</b> the constitution (proportional representation, Article 48); Versailles (1919); the Spartacist rising (1919) and Kapp Putsch (1920); the Ruhr occupation and hyperinflation (1923); the Munich Putsch (1923); Stresemann (Rentenmark, Dawes Plan 1924, Locarno 1925, League of Nations 1926, Young Plan 1929); the Depression.</li>
<li><b>Nazi rise:</b> largest party in July 1932; Hitler Chancellor (30 January 1933); the Reichstag Fire and Enabling Act (1933); the Night of the Long Knives (1934); Führer (August 1934).</li>
<li><b>Nazi Germany:</b> terror and propaganda; economic policy (Schacht, the Four-Year Plan); youth, women, churches; the Nuremberg Laws (1935), Kristallnacht (1938), the Holocaust (Wannsee Conference, 1942).</li>
<li><b>After 1945:</b> the FRG and GDR (1949); Adenauer and the "economic miracle"; the Berlin Wall (1961–89); reunification (1990).</li></ul>
<p><b>Debates:</b> was Weimar doomed? How did Hitler come to power? Intentionalist vs structuralist views (Ian Kershaw's "working towards the Führer").</p>`,
ITA:`<div class="bd" data-b="AQA"><p><b>AQA:</b> 2L Italy and Fascism, c1900–1945.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel:</b> Route G Paper 2, 2G.1 The rise and fall of fascism in Italy, c1911–46.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR:</b> Y220 Italy 1896–1943.</p></div>
<ul><li><b>Liberal Italy:</b> Giolitti's governments; the weakness of parliamentary politics; entry into the First World War (1915) after the Treaty of London.</li>
<li><b>Post-war crisis:</b> the "mutilated victory"; D'Annunzio's occupation of Fiume (1919); the <i>biennio rosso</i> (1919–20); Fascist squads.</li>
<li><b>Mussolini's rise:</b> the March on Rome and appointment as Prime Minister (October 1922); the Acerbo Law (1923); the Matteotti murder (1924); dictatorship (1925–26).</li>
<li><b>Fascist Italy:</b> the Lateran Pacts with the Church (1929); the Battle for Grain and Quota 90; the corporate state; propaganda and the cult of the Duce; racial laws (1938).</li>
<li><b>Foreign policy and fall:</b> Abyssinia (1935–36); the Axis (1936) and Pact of Steel (1939); entry into the Second World War (June 1940); Mussolini dismissed (July 1943); the Salò Republic; executed (April 1945); Italy votes to become a republic (1946).</li></ul>
<p><b>Debates:</b> was Fascism a "parenthesis" in Italian history? How totalitarian was the regime?</p>`,
FRV:`<div class="bd" data-b="AQA"><p><b>AQA:</b> 2H France in Revolution, 1774–1815 (A-level only).</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel:</b> Route C Paper 2, 2C.1 France in revolution, 1774–99.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR:</b> Y213 The French Revolution and the rule of Napoleon 1774–1815.</p></div>
<ul><li><b>Causes:</b> Louis XVI (from 1774); royal debt and failed financial reform; Enlightenment ideas; the privileges of the first and second estates.</li>
<li><b>1789:</b> the Estates-General (May); the Tennis Court Oath (June); the storming of the Bastille (14 July); the Declaration of the Rights of Man (August); the October Days.</li>
<li><b>Constitutional monarchy to republic:</b> the Civil Constitution of the Clergy (1790); the flight to Varennes (1791); war with Austria (April 1792); monarchy abolished (September 1792); Louis XVI executed (January 1793).</li>
<li><b>The Terror (1793–94):</b> the Committee of Public Safety; Robespierre; his fall (Thermidor, July 1794).</li>
<li><b>Directory and Napoleon:</b> the Directory (1795–99); the coup of Brumaire (1799); the Consulate; Emperor (1804); defeat in Russia (1812); Waterloo (1815).</li></ul>
<p><b>Debates:</b> Marxist (class-based) vs revisionist (political and cultural) explanations of the Revolution.</p>`,
USA:`<div class="bd" data-b="AQA"><p><b>AQA:</b> 1K The making of a Superpower: USA, 1865–1975; 2J America: A Nation Divided, c1845–1877; 2Q The American Dream: reality and illusion, 1945–1980.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel:</b> Paper 3 option 39.1 Civil rights and race relations in the USA, 1850–2009; Route F Paper 1, 1F In search of the American Dream: the USA, c1917–96; Route H Paper 2, 2H.2 The USA, 1955–92: conformity and challenge.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR:</b> Y319 Civil Rights in the USA 1865–1992, covering African Americans, trade union and labour rights, Native Americans, and women; Y216 The USA in the 19th Century: Westward expansion and Civil War 1803–c.1890.</p></div>
<ul><li><b>Slavery and civil war:</b> Dred Scott (1857); the Civil War (1861–65); the Emancipation Proclamation (1863); the 13th (1865), 14th (1868) and 15th (1870) Amendments; the end of Reconstruction (1877).</li>
<li><b>Segregation:</b> Jim Crow; Plessy v Ferguson (1896); Booker T. Washington vs W.E.B. Du Bois; the NAACP (1909); the Great Migration; Marcus Garvey.</li>
<li><b>Civil rights movement:</b> Brown v Board (1954); Montgomery (1955–56); Little Rock (1957); sit-ins (1960); Freedom Rides (1961); Birmingham and the March on Washington (1963); the Civil Rights Act (1964); Selma and the Voting Rights Act (1965).</li>
<li><b>Black Power and after:</b> Malcolm X (killed 1965); the Black Panthers (1966); King killed (1968); affirmative action; the Los Angeles riots (1992); Obama elected (2008) and inaugurated (2009).</li>
<li><b>Other groups (OCR Y319):</b> women's suffrage (19th Amendment, 1920) and second-wave feminism; Native Americans from the reservation system and the Dawes Act (1887) to the American Indian Movement; labour rights from the Gilded Age to the New Deal.</li></ul>
<p><b>Debates:</b> the role of federal government and the Supreme Court vs grassroots activism; the importance of individuals such as King.</p>`,
CWR:`<div class="bd" data-b="AQA"><p><b>AQA:</b> 2R The Cold War, c1945–1991; 2K International Relations and Global Conflict, c1890–1941 covers the period before it.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR:</b> Y223 The Cold War in Europe 1941–1995; Y222 The Cold War in Asia 1945–1993.</p></div>
<ul><li><b>Origins (1945–49):</b> Yalta and Potsdam (1945); the Iron Curtain speech (1946); the Truman Doctrine and Marshall Plan (1947); the Berlin Blockade (1948–49); NATO (1949); the Soviet bomb (1949).</li>
<li><b>Expansion:</b> Communist victory in China (1949); the Korean War (1950–53); the Warsaw Pact (1955); Hungary (1956); Sputnik (1957).</li>
<li><b>Crises:</b> the Berlin Wall (1961); the Cuban Missile Crisis (1962); Vietnam; the Prague Spring (1968).</li>
<li><b>Détente:</b> SALT I (1972); the Helsinki Accords (1975); ended by the Soviet invasion of Afghanistan (1979).</li>
<li><b>End:</b> Reagan's "Second Cold War"; Gorbachev (from 1985); the INF Treaty (1987); the fall of the Berlin Wall (1989); the dissolution of the USSR (1991).</li></ul>
<p><b>Debates:</b> orthodox, revisionist and post-revisionist explanations (e.g. John Lewis Gaddis); why it ended.</p>`,
CHN:`<div class="bd" data-b="AQA"><p><b>AQA:</b> 2P The Transformation of China, 1936–1997.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel:</b> Route E Paper 2, 2E.1 Mao's China, 1949–76; Paper 3 option 38.2 The making of modern China, 1860–1997.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR:</b> Y317 China and its Rulers 1839–1989.</p></div>
<ul><li><b>Before 1949:</b> the Long March (1934–35); the Xi'an Incident (1936); war with Japan (1937–45); civil war; the People's Republic (1 October 1949).</li>
<li><b>Consolidation:</b> land reform; the Korean War; the First Five-Year Plan (1953–57); the Hundred Flowers (1956–57) and Anti-Rightist campaigns.</li>
<li><b>Great Leap Forward (1958–62):</b> communes, backyard furnaces, a catastrophic famine in which tens of millions died.</li>
<li><b>Cultural Revolution (1966–76):</b> Red Guards; the "Four Olds"; the cult of Mao; purges of Liu Shaoqi and Deng Xiaoping; Lin Biao's death (1971); Nixon's visit (1972).</li>
<li><b>After Mao:</b> his death and the arrest of the Gang of Four (1976); Deng's reforms (from 1978) and Special Economic Zones; Tiananmen Square (1989); Hong Kong's return (1997).</li></ul>
<div class="bd" data-b="Edexcel OCR"><p><b>Longer thematic units</b> (Edexcel 38.2 from 1860, OCR Y317 from 1839) also cover the Opium Wars, the Taiping Rebellion, the Boxer Rebellion (1900), the 1911 revolution and Republican China under Sun Yat-sen and Chiang Kai-shek.</p></div>`
},
bank:[
['SRC',8,'Explain how the provenance of a source can affect its value to a historian.',['Author','Date','Purpose and audience','Type','Example applied','Bias can still be valuable']],
['INT',8,'Explain how you should evaluate a historian’s interpretation in an exam.',['Identify argument','Test against knowledge','Support and challenge','Judge how convincing','Avoid irrelevant biography']],
['ESS',8,'Explain what makes a judgement in a history essay "substantiated".',['Clear answer','Precise evidence','Criteria for weighting','Counter-arguments','Conclusion follows from argument']],
['TUD',25,'‘The break with Rome was caused mainly by Henry VIII’s desire for an annulment.’ Assess the validity of this view.',['Great Matter and heir','Anne Boleyn','Royal supremacy','Church wealth','Reformers’ influence','Anticlericalism','Weighted judgement'],['AQA']],
['TUD',20,'How far did the nature of rebellion change in the years 1485–1603?',['Dynastic rebellions (Simnel, Warbeck)','Religious (Pilgrimage, Northern Rising)','Economic/social (Kett)','Faction (Essex)','Government response','Judgement across period'],['Edexcel']],
['TUD',20,'Assess the reasons why Elizabeth I faced threats from Catholics in the period 1558–1603.',['Religious Settlement','Mary, Queen of Scots','Papal bull 1570','Spain','Plots','Judgement'],['OCR']],
['STU',25,'To what extent was Charles I responsible for the outbreak of civil war in 1642?',['Personal Rule','Laud','Bishops’ Wars','Five Members','Pym','Irish rebellion','Judgement'],['AQA']],
['STU',20,'How far was religion the main cause of conflict between Crown and Parliament in the years 1625–42?',['Laudianism','Puritan opposition','Finance','Prerogative','Scotland/Ireland','Judgement'],['Edexcel','OCR']],
['MBR',25,'How far did the Attlee governments of 1945–51 transform Britain?',['NHS','Welfare state','Nationalisation','Continuities','India','Consensus debate','Judgement'],['AQA']],
['MBR',20,'How significant was Thatcherism in changing the British economy in the years 1979–97?',['Privatisation','Trade union reform','Monetarism','Deregulation','Continuities','Judgement'],['Edexcel','OCR']],
['EMP',25,'‘Economic motives were the main driver of British imperial expansion.’ Assess the validity of this view.',['Trade and investment','Strategic motives (Suez, India route)','Humanitarian/missionary','Men on the spot','Rivalry','Judgement'],['AQA','OCR']],
['EMP',20,'How far was the loss of the American colonies a turning point for the British Empire?',['Before 1783','Shift to Asia and Africa','Policy changes','Continuities','Judgement'],['Edexcel']],
['RUS',25,'‘The emancipation of the serfs did little to improve peasant lives.’ Assess the validity of this view.',['Legal freedom','Redemption payments','Mir','Land shortage','Unrest','Long-term change','Judgement'],['AQA','OCR']],
['RUS',20,'How far did the nature of Soviet government change in the years 1917–91?',['Lenin’s one-party state','Stalin’s dictatorship','Khrushchev','Brezhnev','Gorbachev','Continuity of party control','Judgement'],['Edexcel']],
['RUS',10,'Which was more important in the collapse of the Provisional Government: the war or the land question?',['War: losses, desertion','Land: peasant seizures','Comparison','Judgement'],['OCR']],
['GER',25,'‘The Weimar Republic was doomed from the start.’ Assess the validity of this view.',['Versailles','Constitution','Early crises','Stresemann','Depression','Backstairs intrigue','Judgement'],['AQA']],
['GER',20,'How far did the West German economic miracle depend on Allied support?',['Marshall Plan','Currency reform 1948','Erhard’s policies','Korean War boom','Labour supply','Judgement'],['Edexcel']],
['GER',20,'Assess the reasons why Hitler became Chancellor in January 1933.',['Depression','Nazi propaganda','Weimar weaknesses','Backstairs intrigue','Fear of communism','Judgement'],['OCR','Edexcel']],
['ITA',25,'To what extent was Mussolini’s rise to power due to the weakness of Liberal Italy?',['Liberal weaknesses','Mutilated victory','Biennio rosso','Fascist violence','King and elites','Judgement'],['AQA','Edexcel']],
['ITA',20,'Assess the reasons for the Lateran Pacts of 1929.',['Mussolini’s need for Church support','Resolving the Roman Question','Popularity','Church interests','Judgement'],['OCR']],
['FRV',25,'‘Financial crisis was the main cause of the French Revolution.’ Assess the validity of this view.',['Royal debt','Failed reform','Enlightenment ideas','Privilege','Political crisis 1787–89','Judgement'],['AQA']],
['FRV',20,'How far was the Terror the result of war?',['War pressures','Counter-revolution','Robespierre/ideology','Sans-culottes','Judgement'],['Edexcel','OCR']],
['USA',20,'How far was the Supreme Court the most important factor in advancing African American civil rights in the years 1850–2009?',['Plessy','Brown','Federal laws','Grassroots activism','Presidents','Judgement'],['Edexcel']],
['USA',25,'Assess the reasons why the civil rights movement achieved federal legislation in the mid-1960s.',['Nonviolent protest','King','Media','Kennedy/Johnson','Cold War pressure','Judgement'],['AQA','OCR']],
['USA',25,'Assess the view that Native Americans made less progress in civil rights than any other group in the period 1865–1992.',['Reservations, Dawes Act','Citizenship 1924','Termination','AIM and Red Power','Comparison with other groups','Judgement'],['OCR']],
['CWR',25,'‘The USA was mainly responsible for the start of the Cold War.’ Assess the validity of this view.',['Truman Doctrine','Marshall Plan','Atomic diplomacy','Soviet expansion','Berlin Blockade','Mutual mistrust','Judgement'],['AQA']],
['CWR',20,'Assess the reasons for the end of the Cold War in Europe.',['Gorbachev','Reagan','Economic collapse','Eastern European protest','Judgement'],['OCR']],
['CHN',25,'To what extent was the Great Leap Forward a failure?',['Famine','Unrealistic targets','Backyard furnaces','Infrastructure','Mao’s authority','Judgement'],['AQA','Edexcel']],
['CHN',25,'Assess the view that Mao was the most effective ruler of China in the period 1839–1989.',['Comparison with emperors','Nationalists','Deng','Unity and control','Economic outcomes','Judgement'],['OCR']]
],
mcq:[
['TUD','The Battle of Bosworth was in…',['1455','1485','1509','1536'],1],
['TUD','The Act of Supremacy was passed in…',['1529','1534','1547','1559'],1],
['TUD','Which pretender claimed to be Richard, Duke of York?',['Lambert Simnel','Perkin Warbeck','Thomas Wyatt','Robert Aske'],1],
['TUD','The Spanish Armada sailed in…',['1569','1587','1588','1601'],2],
['STU','Charles I was executed in…',['1642','1645','1649','1660'],2],
['STU','The Personal Rule lasted from…',['1625–40','1629–40','1640–49','1653–58'],1],
['STU','The Bill of Rights was passed in…',['1660','1688','1689','1701'],2],
['MBR','The NHS was founded in…',['1942','1945','1948','1951'],2],
['MBR','Britain joined the EEC in…',['1963','1967','1973','1979'],2],
['MBR','The General Strike took place in…',['1919','1926','1931','1945'],1],
['EMP','India became independent in…',['1919','1931','1947','1957'],2],
['EMP','The Berlin Conference on Africa was held in…',['1857','1869','1884–85','1899'],2],
['RUS','The serfs were emancipated in…',['1855','1861','1881','1905'],1],
['RUS','The New Economic Policy was introduced in…',['1918','1921','1924','1928'],1],
['RUS','Khrushchev’s Secret Speech was in…',['1953','1956','1961','1964'],1],
['GER','Hitler became Chancellor in…',['1923','1930','1933','1934'],2],
['GER','Who introduced the Rentenmark?',['Bismarck','Stresemann','Brüning','Schacht'],1],
['GER','The Nuremberg Laws were passed in…',['1933','1935','1938','1942'],1],
['ITA','The March on Rome took place in…',['1919','1922','1924','1929'],1],
['ITA','The Lateran Pacts were signed with…',['Germany','The Catholic Church','Britain','The Socialists'],1],
['FRV','The Bastille was stormed in…',['1774','1789','1792','1799'],1],
['FRV','Louis XVI was executed in…',['1789','1791','1793','1794'],2],
['USA','Brown v Board of Education was decided in…',['1896','1954','1964','1965'],1],
['USA','"Separate but equal" came from…',['Dred Scott','Plessy v Ferguson','Brown v Board','Roe v Wade'],1],
['USA','The 19th Amendment (1920) gave…',['Votes to African American men','Votes to women','Citizenship to Native Americans','Free speech'],1],
['CWR','The Berlin Wall was built in…',['1948','1953','1961','1968'],2],
['CWR','The USSR dissolved in…',['1989','1990','1991','1993'],2],
['CHN','The People’s Republic of China was declared in…',['1945','1949','1953','1958'],1],
['CHN','The Great Leap Forward began in…',['1949','1956','1958','1966'],2],
['SRC','Who a source was written for is its…',['Purpose','Audience','Tone','Date'],1],
['INT','AO3 assesses…',['Sources','Interpretations','Knowledge','Spelling'],1],
['NEA','AQA’s historical investigation is…',['2,000–3,000 words','3,500–4,500 words','5,000 words','1,500 words'],1,['AQA']],
['NEA','OCR’s topic-based essay is…',['1,500–2,000 words','3,000–4,000 words','5,000–6,000 words','No word limit'],1,['OCR']]
],
cards:[
['SRC','Provenance','Where a source comes from: author, date, type, audience and purpose.'],
['SRC','Value of a biased source','It can still be valuable, e.g. as evidence of the author’s views or propaganda aims.'],
['INT','Interpretation','A historian’s argument about the past, based on evidence and perspective.'],
['ESS','Second-order concepts','Cause, consequence, change and continuity, similarity and difference, significance.'],
['TUD','Bonds and recognisances','Henry VII’s financial agreements that made nobles pay if they misbehaved.'],
['TUD','Pilgrimage of Grace','Northern rebellion (1536) against the dissolution and religious change.'],
['TUD','Religious Settlement','Elizabeth’s 1559 Acts of Supremacy and Uniformity.'],
['STU','Ship Money','Naval tax Charles I extended to inland counties during the Personal Rule.'],
['STU','Grand Remonstrance','1641 list of Parliament’s grievances against Charles I.'],
['MBR','Beveridge Report','1942 report on tackling want, disease, ignorance, squalor and idleness.'],
['MBR','Winter of Discontent','1978–79 strikes that damaged Callaghan’s government.'],
['EMP','Wind of change','Macmillan’s 1960 speech accepting African nationalism.'],
['EMP','Statute of Westminster','1931 law giving the dominions legislative independence.'],
['RUS','Mir','The village commune controlling peasant land and taxes.'],
['RUS','October Manifesto','Nicholas II’s 1905 promise of civil rights and an elected Duma.'],
['RUS','NEP','New Economic Policy (1921): small private trade and sale of surplus grain allowed.'],
['GER','Article 48','Weimar clause letting the President rule by decree in an emergency.'],
['GER','Enabling Act','March 1933 law letting Hitler pass laws without the Reichstag.'],
['GER','Working towards the Führer','Kershaw: officials anticipated Hitler’s wishes, radicalising policy.'],
['ITA','Mutilated victory','Italian anger that the peace settlement after WW1 gave Italy too little.'],
['ITA','Acerbo Law','1923 law giving two-thirds of seats to the party with 25% of the vote.'],
['FRV','Tennis Court Oath','June 1789 vow by the Third Estate not to disband until France had a constitution.'],
['FRV','Committee of Public Safety','Body that ran the Terror (1793–94), dominated by Robespierre.'],
['USA','Jim Crow','Laws enforcing racial segregation in the southern US.'],
['USA','Dawes Act','1887 law breaking up Native American tribal land into individual plots.'],
['USA','Freedom Rides','1961 integrated bus journeys challenging segregation in interstate travel.'],
['CWR','Containment','US policy of stopping the spread of communism.'],
['CWR','Détente','Easing of Cold War tension in the 1970s.'],
['CWR','Post-revisionism','View that both superpowers contributed to the Cold War through mistrust.'],
['CHN','Hundred Flowers','1956–57 campaign inviting criticism, followed by the Anti-Rightist crackdown.'],
['CHN','Four Olds','Old customs, culture, habits and ideas: Red Guard targets.'],
['CHN','Special Economic Zones','Areas opened to foreign investment under Deng.'],
['NEA','Coursework weighting','Coursework is worth 20% of the A-level on AQA, Edexcel and OCR.'],
['NEA','Edexcel routes','Linked pairs of Paper 1 and Paper 2 options (A–H) sharing a theme.',['Edexcel']]
]
};

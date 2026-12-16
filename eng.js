window.SUBJECTS=window.SUBJECTS||{};
SUBJECTS.eng={
name:'English Literature',
boards:{
 'AQA-A':{code:'7712',group:'AQA',sub:'Specification A',desc:'Paper 1 Love through the ages, Paper 2 Texts in shared contexts (WW1 and its aftermath, or Modern times), plus coursework.'},
 'AQA-B':{code:'7717',group:'AQA',sub:'Specification B',desc:'Paper 1 Literary genres (tragedy or comedy), Paper 2 Texts and genres (crime, or political and social protest), plus coursework.'},
 Edexcel:{code:'9ET0',desc:'Drama, Prose and Poetry exams, plus coursework.'},
 OCR:{code:'H472',desc:'Drama and poetry pre-1900, Comparative and contextual study, plus coursework.'}
},
facts:{
 'AQA-A':[['3 h','Paper 1 (75 marks, 40%)'],['2 h 30','Paper 2 (75 marks, 40%)'],['20%','coursework'],['7712','AQA code']],
 'AQA-B':[['2 h 30','Paper 1 (75 marks, 40%)'],['3 h','Paper 2 (75 marks, 40%)'],['20%','coursework'],['7717','AQA code']],
 Edexcel:[['3','exams: 30% / 20% / 30%'],['20%','coursework'],['8','set texts in total'],['9ET0','Edexcel code']],
 OCR:[['2 h 30','each exam (60 marks, 40%)'],['20%','coursework'],['Closed','text exams'],['H472','OCR code']]
},
areas:[
 ['SK','Skills for every paper',['AQA-A','AQA-B','Edexcel','OCR']],
 ['LA','Paper 1 · Love through the ages',['AQA-A']],['SC','Paper 2 · Texts in shared contexts',['AQA-A']],
 ['LG','Paper 1 · Literary genres',['AQA-B']],['TG','Paper 2 · Texts and genres',['AQA-B']],
 ['DR','Component 1 · Drama',['Edexcel']],['PR','Component 2 · Prose',['Edexcel']],['PY','Component 3 · Poetry',['Edexcel']],
 ['C1','Component 01 · Drama and poetry pre-1900',['OCR']],['C2','Component 02 · Comparative and contextual study',['OCR']]
],
topics:(()=>{const all={'AQA-A':'SK','AQA-B':'SK',Edexcel:'SK',OCR:'SK'};return[
 ['AOS','Assessment objectives & your papers',all],['MTH','Methods & terminology',all],['CRT','Critical theory',all],['CTX','Using context',all],['UNS','Unseen texts & comparison',all],['NEA','Coursework (NEA)',all],
 ['LOV','Love through the ages',{'AQA-A':'LA'}],['WW1','WW1 and its aftermath',{'AQA-A':'SC'}],['MOD','Modern times: 1945 to the present',{'AQA-A':'SC'}],
 ['TRG','Aspects of tragedy',{'AQA-B':'LG'}],['COM','Aspects of comedy',{'AQA-B':'LG'}],['CRM','Elements of crime writing',{'AQA-B':'TG'}],['PSP','Political & social protest writing',{'AQA-B':'TG'}],
 ['DRM','Drama: Shakespeare & other drama',{Edexcel:'DR'}],['PRS','Prose: the six themes',{Edexcel:'PR'}],['PTY','Poetry: Poems of the Decade & named poets',{Edexcel:'PY'}],
 ['PRE','Pre-1900 drama & poetry pairing',{OCR:'C1'}],['AML','American literature 1880–1940',{OCR:'C2'}],['GTH','The Gothic',{OCR:'C2'}],['DYS','Dystopia',{OCR:'C2'}],['WIL','Women in literature',{OCR:'C2'}],['IMM','The immigrant experience',{OCR:'C2'}],
 ['OTH','Othello',{'AQA-A':'LA','AQA-B':'LG',Edexcel:'DR'}],['LER','King Lear',{'AQA-B':'LG',Edexcel:'DR'}],['HAM','Hamlet',{'AQA-B':'TG',Edexcel:'DR',OCR:'C1'}],['MFM','Measure for Measure',{'AQA-A':'LA',Edexcel:'DR',OCR:'C1'}],['TTS','The Taming of the Shrew',{'AQA-A':'LA','AQA-B':'LG',Edexcel:'DR'}],['TWN','Twelfth Night',{'AQA-B':'LG',Edexcel:'DR',OCR:'C1'}],['TMP','The Tempest',{OCR:'C1'}],
 ['GAT','The Great Gatsby',{'AQA-A':'LA','AQA-B':'LG',OCR:'C2'}],['TES','Tess of the d’Urbervilles',{'AQA-A':'LA','AQA-B':'LG',Edexcel:'PR'}],['WH','Wuthering Heights',{'AQA-A':'LA',Edexcel:'PR'}],['ATN','Atonement',{'AQA-A':'LA','AQA-B':'TG',Edexcel:'PR'}],
 ['FRK','Frankenstein',{Edexcel:'PR'}],['DRA','Dracula',{Edexcel:'PR',OCR:'C2'}],['HMT','The Handmaid’s Tale',{'AQA-A':'SC','AQA-B':'TG',Edexcel:'PR',OCR:'C2'}],['N84','Nineteen Eighty-Four',{OCR:'C2'}],['SCN','A Streetcar Named Desire',{'AQA-A':'SC',Edexcel:'DR'}],
 ['KEA','Keats',{'AQA-B':'LG',Edexcel:'PY'}],['ROS','Christina Rossetti',{Edexcel:'PY',OCR:'C1'}],['OWN','Wilfred Owen & WW1 poetry',{'AQA-A':'SC'}]
]})(),
qtypes:{
 'AQA-A':[['para','Analytical paragraph (practice)','a focused task asking for ONE analytical paragraph (about 200 words) on a specific moment, method or theme'],['essay','Essay (25 marks)','an AQA English Literature A-style 25-mark essay question (often "Explore the significance of…" or "‘[critical view]’ To what extent do you agree?")'],['unseen','Unseen comparison (25 marks)','an AQA A-style unseen task: write a short original poem or prose extract (labelled as written for practice) and ask the student to compare or explore it'],['mcq','Quick-fire multiple choice','']],
 'AQA-B':[['para','Analytical paragraph (practice)','a focused task asking for ONE analytical paragraph (about 200 words) on a specific moment, method or theme'],['essay','Essay (25 marks)','an AQA English Literature B-style 25-mark essay (often "Explore the significance of [genre element]…" or "‘[view]’ To what extent do you agree?")'],['unseen','Unseen extract (25 marks)','an AQA B Paper 2 Section A-style task: write a short original extract (labelled as written for practice) and ask the student to explore the significance of genre elements in it'],['mcq','Quick-fire multiple choice','']],
 Edexcel:[['para','Analytical paragraph (practice)','a focused task asking for ONE analytical paragraph (about 200 words) on a specific moment, method or theme'],['shk','Shakespeare essay (35 marks)','an Edexcel Component 1 Section A-style Shakespeare essay worth 35 marks, which rewards critical views (AO5)'],['drama','Other drama essay (25 marks)','an Edexcel Component 1 Section B-style essay on the other drama text, worth 25 marks'],['prose','Prose comparison (40 marks)','an Edexcel Component 2-style comparative essay on two prose texts linked by theme, worth 40 marks'],['poetry','Poetry essay (30 marks)','an Edexcel Component 3-style poetry essay worth 30 marks'],['mcq','Quick-fire multiple choice','']],
 OCR:[['para','Analytical paragraph (practice)','a focused task asking for ONE analytical paragraph (about 200 words) on a specific moment, method or theme'],['passage','Shakespeare passage (15 marks)','an OCR Component 01 Section 1(a)-style question: discuss a named passage, worth 15 marks (describe the passage rather than reproducing it)'],['prop','Shakespeare proposition essay (15 marks)','an OCR Component 01 Section 1(b)-style essay on a critical proposition about the whole play, worth 15 marks'],['comp','Comparative essay (30 marks)','an OCR-style 30-mark comparative essay (drama with poetry in Component 01, or two set texts in Component 02)'],['unseen','Unseen prose extract (30 marks)','an OCR Component 02 Task 1-style unseen task: write a short original prose extract (labelled as written for practice) in the student’s topic area and ask for close reading'],['mcq','Quick-fire multiple choice','']]
},
mock:{
 'AQA-A':[[180,'Paper 1: Love through the ages (3 hours)',75,'Section A Shakespeare (25), Section B unseen poetry comparison (25), Section C comparing a prose and a poetry text (25).',['LA','SK']],[150,'Paper 2: Texts in shared contexts (2 h 30)',75,'Section A one essay on a core set text (25), Section B an unseen prose extract (25) and an essay linking two texts (25).',['SC','SK']],[60,'One essay (1 hour)',25,'One 25-mark essay.',null]],
 'AQA-B':[[150,'Paper 1: Literary genres (2 h 30)',75,'Section A passage-based Shakespeare question (25), Section B Shakespeare essay (25), Section C essay linking two texts (25). Closed book.',['LG','SK']],[180,'Paper 2: Texts and genres (3 hours)',75,'Section A unseen extract (25), Section B essay on one set text (25), Section C essay linking two texts (25). Open book.',['TG','SK']],[60,'One essay (1 hour)',25,'One 25-mark essay.',null]],
 Edexcel:[[135,'Component 1: Drama (2 h 15)',60,'Section A Shakespeare essay (35), Section B other drama essay (25).',['DR']],[75,'Component 2: Prose (1 h 15)',40,'One comparative essay on two thematically linked prose texts (40).',['PR']],[135,'Component 3: Poetry (2 h 15)',60,'Section A post-2000 poetry comparison with an unseen poem (30), Section B specified poetry essay (30).',['PY']]],
 OCR:[[150,'Component 01: Drama and poetry pre-1900 (2 h 30)',60,'Section 1 Shakespeare: (a) passage 15 + (b) proposition essay 15; Section 2 comparing a pre-1900 drama and poetry text (30). Closed text.',['C1']],[150,'Component 02: Comparative and contextual study (2 h 30)',60,'Task 1 unseen prose extract close reading (30), Task 2 comparative essay on two set texts (30). Closed text.',['C2']],[60,'One essay (1 hour)',30,'One 30-mark comparative essay.',null]]
},
levels:[['Band 5 (top)','Perceptive, critical and assured; sophisticated argument; methods analysed with insight; context and critical views woven in; very precise written expression.'],['Band 4','Coherent and thorough; well-structured argument; thoughtful analysis of methods; context and other views used logically; accurate terminology.'],['Band 3','Straightforward and relevant; clear argument; some analysis of methods; relevant context and interpretations; generally clear writing.'],['Band 2','Simple and generalised; some relevant points; methods identified more than analysed; context and views loosely linked.'],['Band 1','Largely irrelevant or inaccurate; little argument; very limited reference to methods, context or interpretations.']],
pri:{AOS:3,MTH:3,CRT:2,CTX:2,UNS:2,NEA:1,LOV:3,WW1:2,MOD:2,TRG:3,COM:3,CRM:2,PSP:2,DRM:3,PRS:2,PTY:2,PRE:2,AML:2,GTH:2,DYS:2,WIL:2,IMM:2,OTH:2,LER:2,HAM:2,MFM:2,TTS:2,TWN:2,TMP:2,GAT:2,TES:2,WH:2,ATN:2,FRK:2,DRA:2,HMT:2,N84:2,SCN:2,KEA:2,ROS:2,OWN:2},
technique:(()=>{const aos=`<div class="t"><h3>The five assessment objectives (all boards)</h3><ul><li><b>AO1</b> – informed, personal and creative responses; literary concepts and terminology; coherent, accurate writing.</li><li><b>AO2</b> – analyse how meanings are shaped in texts (form, structure, language).</li><li><b>AO3</b> – the significance and influence of the contexts in which texts are written and received.</li><li><b>AO4</b> – connections across literary texts.</li><li><b>AO5</b> – different interpretations.</li></ul><p>Ofqual sets these, so they're identical across boards. Each paper weights them differently.</p></div>`;return{
'AQA-A':`<div class="topics">${aos}<div class="t"><h3>AQA English Literature A (7712)</h3><table class="stack"><thead><tr><th>Paper</th><th>Structure</th></tr></thead><tbody><tr><td>Paper 1: Love through the ages (3 h, 75 marks, 40%)</td><td>Section A Shakespeare (25); Section B unseen poetry comparison (25); Section C comparing a prose and a poetry set text (25). Open book for Section C only.</td></tr><tr><td>Paper 2: Texts in shared contexts (2 h 30, 75 marks, 40%)</td><td>Option 2A WW1 and its aftermath, or 2B Modern times. Section A core set text essay (25); Section B unseen prose extract (25) and comparing two texts (25). Open book.</td></tr><tr><td>NEA: Independent critical study (50 marks, 20%)</td><td>Comparative essay on two texts, one pre-1900.</td></tr></tbody></table></div></div>`,
'AQA-B':`<div class="topics">${aos}<div class="t"><h3>AQA English Literature B (7717)</h3><table class="stack"><thead><tr><th>Paper</th><th>Structure</th></tr></thead><tbody><tr><td>Paper 1: Literary genres (2 h 30, 75 marks, 40%)</td><td>Aspects of tragedy or Aspects of comedy. Section A passage-based Shakespeare question (25); Section B Shakespeare essay (25); Section C essay linking two texts (25). Closed book.</td></tr><tr><td>Paper 2: Texts and genres (3 h, 75 marks, 40%)</td><td>Elements of crime writing, or political and social protest writing. Section A unseen passage (25); Section B essay on one set text (25); Section C essay linking two texts (25). Open book.</td></tr><tr><td>NEA: Theory and independence (50 marks, 20%)</td><td>Two essays on two texts, one poetry and one prose, each linked to a section of the AQA Critical Anthology.</td></tr></tbody></table></div></div>`,
Edexcel:`<div class="topics">${aos}<div class="t"><h3>Edexcel English Literature (9ET0)</h3><table class="stack"><thead><tr><th>Component</th><th>Structure</th></tr></thead><tbody><tr><td>1 Drama (2 h 15, 60 marks, 30%)</td><td>Section A Shakespeare essay (35) using the Critical Anthology; Section B other drama essay (25). Open book (clean copies of drama texts).</td></tr><tr><td>2 Prose (1 h 15, 40 marks, 20%)</td><td>One comparative essay on two prose texts from one theme, at least one pre-1900. Open book.</td></tr><tr><td>3 Poetry (2 h 15, 60 marks, 30%)</td><td>Section A comparing an unseen modern poem with a poem from Poems of the Decade (30); Section B specified poetry (30). Open book.</td></tr><tr><td>Coursework (60 marks, 20%)</td><td>One comparative essay on two texts of your choice, advisory 2,500–3,000 words.</td></tr></tbody></table></div></div>`,
OCR:`<div class="topics">${aos}<div class="t"><h3>OCR English Literature (H472)</h3><table class="stack"><thead><tr><th>Component</th><th>Structure</th></tr></thead><tbody><tr><td>01 Drama and poetry pre-1900 (2 h 30, 60 marks, 40%)</td><td>Section 1 Shakespeare: (a) passage analysis 15 + (b) essay on a proposition about the whole play 15. Section 2 comparing a pre-1900 drama text and a pre-1900 poetry text (30). Closed text.</td></tr><tr><td>02 Comparative and contextual study (2 h 30, 60 marks, 40%)</td><td>Task 1 close reading of an unseen prose extract from your topic (30); Task 2 comparative essay on two set texts (30). Closed text.</td></tr><tr><td>03 Literature post-1900 NEA (40 marks, 20%)</td><td>Three post-1900 texts (prose, poetry, drama), one from 2000 or later. Task 1 close reading or re-creative writing (15); Task 2 comparative essay (25).</td></tr></tbody></table><div class="tip"><b>Closed text:</b> you can't take your books into either OCR exam, so learn short, flexible quotations.</div></div></div>`}})(),
priorities:{
'AQA-A':`<div class="topics"><div class="t"><h3><span>1</span>Highest priority</h3><ul><li><b>Love through the ages</b>: the whole of Paper 1 (40%), including the unseen poetry comparison.</li><li><b>Your Paper 2 option</b>: WW1 and its aftermath, or Modern times.</li><li>Your own set texts: ask your teacher which ones you study.</li></ul></div><div class="t"><h3><span>2</span>Then</h3><ul><li><b>Unseen texts</b>: an unseen poetry comparison in Paper 1 and an unseen prose extract in Paper 2.</li><li><b>Critical views and context</b> for AO5 and AO3.</li></ul></div></div>`,
'AQA-B':`<div class="topics"><div class="t"><h3><span>1</span>Highest priority</h3><ul><li><b>Your genre</b>: Aspects of tragedy or comedy for Paper 1, and crime or protest writing for Paper 2. Every question asks about the genre.</li><li><b>Your Shakespeare play</b>: two of the three Paper 1 questions.</li></ul></div><div class="t"><h3><span>2</span>Then</h3><ul><li><b>Unseen extract</b>: Paper 2 Section A.</li><li><b>Critical theory</b>: needed for your coursework (Critical Anthology).</li></ul></div></div>`,
Edexcel:`<div class="topics"><div class="t"><h3><span>1</span>Highest priority</h3><ul><li><b>Your Shakespeare play and the Critical Anthology</b>: 35 marks, the biggest single question.</li><li><b>Poems of the Decade</b>: practise comparing with unseen modern poems.</li></ul></div><div class="t"><h3><span>2</span>Then</h3><ul><li><b>Your prose theme</b>: comparison is the whole of Component 2.</li><li><b>Your other drama text</b> and <b>specified poetry</b>.</li></ul></div></div>`,
OCR:`<div class="topics"><div class="t"><h3><span>1</span>Highest priority</h3><ul><li><b>Your Shakespeare play</b>: passage analysis and proposition essay.</li><li><b>Your Component 02 topic</b>: unseen extract close reading plus comparison.</li></ul></div><div class="t"><h3><span>2</span>Then</h3><ul><li><b>Your pre-1900 drama and poetry pairing.</b></li><li><b>Memorise quotations</b>: both exams are closed text.</li></ul></div></div>`
},
notes:{
AOS:`<ul><li><b>Answer the question you're given.</b> Underline its key words and return to them in every paragraph.</li><li><b>Argue, don't narrate.</b> Topic sentences should make a point about the question, not retell the plot.</li><li><b>Short embedded quotations</b> (1–6 words) let you analyse closely while keeping your argument flowing.</li><li><b>Analyse methods:</b> what the writer does (form, structure, language) and the effect.</li><li><b>Plan for 5 minutes:</b> a thesis, 4–5 points, a quotation and a context or critical link for each.</li></ul>
<p>The paper structure for your board is in "How English Literature is marked" above.</p>`,
MTH:`<table class="stack"><thead><tr><th>Area</th><th>Terms to use precisely</th></tr></thead><tbody>
<tr><td>Narrative</td><td>first/third person; omniscient vs limited narrator; unreliable narrator; free indirect discourse; frame narrative; epistolary form; analepsis and prolepsis; linear vs fragmented structure</td></tr>
<tr><td>Drama</td><td>soliloquy; aside; dramatic irony; stage directions; stichomythia; blank verse vs prose; iambic pentameter; subplot; exposition, climax, denouement; tragic hero, hamartia, peripeteia, anagnorisis, catharsis, hubris</td></tr>
<tr><td>Poetry</td><td>enjambment; caesura; end-stopping; volta; sonnet forms; dramatic monologue; ballad; ode; elegy; free verse; metre; rhyme (full, half, internal); persona</td></tr>
<tr><td>Language</td><td>metaphor, simile, personification; symbolism; motif; semantic field; juxtaposition; irony; pathetic fallacy; foreshadowing; sibilance, plosives; lexis and syntax; register</td></tr></tbody></table>
<div class="tip"><b>Always link a term to its effect.</b> Naming a technique earns little on its own.</div>`,
CRT:`<ul><li><b>Marxist:</b> class, money, power, ideology.</li><li><b>Feminist:</b> representation of women, patriarchy, the male gaze, silencing.</li><li><b>Post-colonial:</b> race, empire, "the Other", orientalism (Said).</li><li><b>Psychoanalytic</b> (Freud, Lacan): the unconscious, repression, desire, the uncanny.</li><li><b>Ecocriticism:</b> nature, landscape, the environment.</li><li><b>Narrative theory:</b> how stories are built and told.</li><li><b>Literary value and the canon:</b> who decides which books matter.</li><li><b>Queer theory</b> and <b>reader-response</b>.</li></ul>
<div class="bd" data-b="AQA-B"><p><b>AQA B coursework</b> uses the AQA Critical Anthology. Its sections cover narrative theory, the canon (literary value), Marxist, feminist, post-colonial and eco-critical theory. Each NEA essay must link to one section.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel Component 1</b> uses the Shakespeare Critical Anthology (Tragedy or Comedy). Section A rewards critical views (AO5), and you can't take the anthology into the exam.</p></div>`,
CTX:`<ul><li><b>Context of production:</b> when, where and why the text was written; literary movements (Renaissance, Romantic, Victorian, Modernist, postmodern).</li><li><b>Context of reception:</b> how audiences then and now respond differently.</li><li><b>Generic context:</b> how the text uses or subverts genre conventions.</li><li><b>Literary context:</b> sources and influences.</li></ul>
<div class="tip"><b>Avoid bolted-on context.</b> Use one clause of context to explain why a method or idea matters.</div>`,
UNS:`<div class="bd" data-b="AQA-A"><p><b>AQA A:</b> Paper 1 Section B compares two unseen love poems; Paper 2 Section B includes an unseen prose extract from your option's period.</p></div>
<div class="bd" data-b="AQA-B"><p><b>AQA B:</b> Paper 2 Section A gives an unseen passage; you explore the significance of crime or protest elements in it.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel:</b> Component 3 Section A compares an unseen modern poem with a named poem from Poems of the Decade.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR:</b> Component 02 Task 1 is close reading of an unseen prose extract from your topic area (30 marks).</p></div>
<ul><li><b>Read twice:</b> first for meaning and tone, then for methods.</li><li><b>Speaker, situation, shift:</b> who is speaking, to whom, and what changes.</li><li><b>Form and structure first</b>, then 4–5 rich details analysed in depth.</li><li><b>Comparison:</b> organise by idea, not by text, comparing methods as well as themes.</li></ul>`,
NEA:`<div class="bd" data-b="AQA-A"><p><b>AQA A Independent critical study:</b> a comparative essay on two texts, one written before 1900. Set texts from the exam papers can't be used. 50 marks, 20%.</p></div>
<div class="bd" data-b="AQA-B"><p><b>AQA B Theory and independence:</b> two essays, on a poetry text and a prose text, each linked to a section of the AQA Critical Anthology. 50 marks, 20%.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel:</b> one comparative essay on two complete texts of your choice (not exam texts, not in translation), advisory 2,500–3,000 words. 60 marks, 20%.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR Literature post-1900:</b> three post-1900 texts (prose, poetry, drama), at least one from 2000 or later. Task 1: close reading (about 1,000 words) or re-creative writing (350–400 words) with commentary (600–650 words), 15 marks. Task 2: comparative essay (about 2,000 words), 25 marks. 40 marks, 20%.</p></div>
<ul><li>Write a question that allows debate, reference critics properly, and use your one round of general feedback well.</li></ul>`,
LOV:`<p><b>AQA A Paper 1 (3 hours, 75 marks, 40%).</b> You study one Shakespeare play and two comparative texts (one poetry, one prose, one of them pre-1900), and answer on two unseen love poems.</p>
<ul><li><b>Shakespeare (one):</b> Othello, The Taming of the Shrew, Measure for Measure, The Winter's Tale.</li>
<li><b>Poetry (one):</b> AQA Anthology of Love Poetry through the Ages: Pre-1900, or Post-1900.</li>
<li><b>Prose (one):</b> Persuasion, Jane Eyre, Wuthering Heights, The Awakening, Tess of the d'Urbervilles (all pre-1900); The Great Gatsby, A Room with a View, The Go-Between, Rebecca, Atonement, The Island of Missing Trees.</li></ul>
<p><b>Aspects to explore:</b> romantic love of many kinds; love and sex; love and loss; social conventions and taboos; love across time and across a life; jealousy and guilt; truth and deception; proximity and distance; marriage; approval and disapproval.</p>
<div class="tip"><b>Book rules:</b> Section C (prose and poetry) is open book with clean copies. The Shakespeare and unseen sections are not.</div>`,
WW1:`<p><b>AQA A Paper 2, Option 2A (open book).</b> Study one core set text and two comparative texts across drama, poetry and prose, one written after 2000.</p>
<ul><li><b>Core set texts:</b> Regeneration (Pat Barker), Birdsong (Sebastian Faulks); Oh! What a Lovely War (Joan Littlewood), Journey's End (R.C. Sherriff); Up the Line to Death (ed. Brian Gardner), Scars Upon My Heart (ed. Catherine Reilly).</li>
<li><b>Comparative prose:</b> Life Class, A Long Long Way, The First Casualty, Goodbye to All That, A Farewell to Arms, Strange Meeting, Wake, All Quiet on the Western Front, The Return of the Soldier.</li>
<li><b>Comparative drama:</b> The Accrington Pals, Blackadder Goes Forth, My Boy Jack, The Wipers Times.</li>
<li><b>Comparative poetry:</b> The Penguin Book of First World War Poetry, The Oxford Book of War Poetry, The War Poems of Wilfred Owen.</li></ul>
<p><b>Key ideas:</b> heroism vs futility, propaganda, trauma and shell shock, the home front, gender and war, memory and remembrance, writing during vs after the war.</p>`,
MOD:`<p><b>AQA A Paper 2, Option 2B (open book).</b></p>
<ul><li><b>Core set texts:</b> The Handmaid's Tale (Atwood), Waterland (Swift); Top Girls (Churchill), A Streetcar Named Desire (Williams); Feminine Gospels (Duffy), Skirrid Hill (Sheers).</li>
<li><b>Comparative prose:</b> Mr Loverman, Spies, One Flew Over the Cuckoo's Nest, The God of Small Things, The Help, The Color Purple, Oranges are not the Only Fruit, Revolutionary Road.</li>
<li><b>Comparative drama:</b> Translations, All My Sons, Our Country's Good, Cat on a Hot Tin Roof.</li>
<li><b>Comparative poetry:</b> Tony Harrison Selected Poems, Seamus Heaney New Selected Poems 1966–1987, Ted Hughes Birthday Letters, Sylvia Plath Ariel.</li></ul>
<p><b>Key ideas since 1945:</b> gender and sexuality, class, race, identity, power and freedom, family, the breakdown of certainty.</p>`,
TRG:`<p><b>AQA B Paper 1, Option 1A (closed book).</b> One Shakespeare play, a second drama text and one further text; one of the non-Shakespeare texts must be pre-1900.</p>
<ul><li><b>Shakespeare:</b> Othello or King Lear.</li><li><b>Other texts:</b> Richard II, Death of a Salesman, Tess of the d'Urbervilles, The Great Gatsby, Keats (Lamia, Isabella or The Pot of Basil, La Belle Dame sans Merci, The Eve of St Agnes), or the AQA tragedy poetry anthology.</li></ul>
<p><b>Aspects of tragedy:</b> the tragic hero and their flaw or error; the fall from greatness; villains and the forces against the hero; fate and chance; suffering; justice and morality; the role of the audience or reader; endings and restoration of order.</p>
<p><b>Aristotle's terms:</b> hamartia, peripeteia, anagnorisis, catharsis, hubris.</p>`,
COM:`<p><b>AQA B Paper 1, Option 1B (closed book).</b></p>
<ul><li><b>Shakespeare:</b> The Taming of the Shrew or Twelfth Night.</li><li><b>Other texts:</b> Emma, Chaucer's The Nun's Priest's Tale, She Stoops to Conquer, Small Island, The Importance of Being Earnest, or the AQA comedy poetry anthology.</li></ul>
<p><b>Aspects of comedy:</b> disguise and mistaken identity, the green world, misrule and festivity, romance and marriage, satire of class and social convention, outsiders excluded from happy endings, the darker edges of comedy.</p>`,
CRM:`<p><b>AQA B Paper 2, Option 2A (open book).</b> One post-2000 prose text, one pre-1900 poetry text and one further text.</p>
<ul><li><b>Post-2000 prose:</b> When Will There Be Good News? (Atkinson), Atonement (McEwan), Kala (Walsh, first exams 2027).</li><li><b>Pre-1900 poetry:</b> The Rime of the Ancient Mariner (Coleridge); selected poems by Crabbe, Browning and Wilde (Peter Grimes, The Laboratory, My Last Duchess, Porphyria's Lover, The Ballad of Reading Gaol).</li><li><b>Further texts:</b> Oliver Twist, Hamlet, The Murder of Roger Ackroyd, Brighton Rock.</li></ul>
<p><b>Elements of crime writing:</b> the crime and its causes and consequences; criminals, victims and detectives; justice and punishment; guilt and redemption; motive; the reader as detective.</p>`,
PSP:`<p><b>AQA B Paper 2, Option 2B (open book).</b> One post-2000 prose text, one poetry text and one further text; one must be pre-1900.</p>
<ul><li><b>Post-2000 prose:</b> Harvest (Crace), Brotherless Night (Ganeshananthan), The Kite Runner (Hosseini).</li><li><b>Poetry:</b> Blake, Songs of Innocence and of Experience; Tony Harrison, Selected Poems.</li><li><b>Further texts:</b> Hard Times, A Doll's House, Henry IV Part I, The Handmaid's Tale.</li></ul>
<p><b>Elements of protest writing:</b> power and powerlessness, rebellion, oppression, class, gender, institutions, the individual against the state, and whether resistance succeeds.</p>`,
DRM:`<p><b>Edexcel Component 1 (2 h 15, 60 marks, open book).</b></p>
<ul><li><b>Shakespeare tragedies:</b> Antony and Cleopatra, Hamlet, King Lear, Othello. <b>Comedies:</b> A Midsummer Night's Dream, Measure for Measure, The Taming of the Shrew, Twelfth Night.</li>
<li><b>Other drama, pre-1900:</b> Doctor Faustus (Marlowe), The Duchess of Malfi (Webster), The Importance of Being Earnest (Wilde), The Rover (Behn). <b>Post-1900:</b> Les Blancs (Hansberry), A Streetcar Named Desire (Williams), Sweat (Nottage), Waiting for Godot (Beckett).</li>
<li><b>Critical Anthology:</b> Shakespeare: A Critical Anthology (Tragedy or Comedy). Section A (35 marks) assesses AO5, so use critics' views. The anthology can't be taken into the exam.</li></ul>`,
PRS:`<p><b>Edexcel Component 2 (1 h 15, 40 marks, open book).</b> Two texts from one theme, at least one pre-1900, in one comparative essay.</p>
<table class="stack"><thead><tr><th>Theme</th><th>Pre-1900</th><th>Post-1900</th></tr></thead><tbody>
<tr><td>Childhood</td><td>Hard Times; What Maisie Knew</td><td>Atonement; The Color Purple</td></tr>
<tr><td>Colonisation and its Aftermath</td><td>Huckleberry Finn; Heart of Darkness</td><td>Home Fire; The Lonely Londoners</td></tr>
<tr><td>Crime and Detection</td><td>Lady Audley's Secret; The Moonstone</td><td>The Cutting Season; In Cold Blood</td></tr>
<tr><td>Science and Society</td><td>Frankenstein; The War of the Worlds</td><td>The Handmaid's Tale; Never Let Me Go</td></tr>
<tr><td>The Supernatural</td><td>Dracula; The Picture of Dorian Gray</td><td>Beloved; The Little Stranger</td></tr>
<tr><td>Women and Society</td><td>Tess of the d'Urbervilles; Wuthering Heights</td><td>Mrs Dalloway; A Thousand Splendid Suns</td></tr></tbody></table>
<p>This paper assesses AO1–AO4, so context (AO3) and connections (AO4) matter as much as analysis.</p>`,
PTY:`<p><b>Edexcel Component 3 (2 h 15, 60 marks, open book).</b></p>
<ul><li><b>Section A (30):</b> compare an unseen modern poem with a named poem from <i>Poems of the Decade: An Anthology of the Forward Books of Poetry 2002–2011</i>.</li>
<li><b>Section B (30):</b> one specified collection, either an anthology or a named poet from the same period: Medieval (Chaucer, The Wife of Bath's Prologue and Tale), Metaphysical (John Donne), Romantic (John Keats), Victorian (Christina Rossetti), Modernist (T.S. Eliot), the Movement (Philip Larkin, The Less Deceived).</li></ul>`,
PRE:`<p><b>OCR Component 01 Section 2 (30 marks, closed text).</b> Compare one pre-1900 drama with one pre-1900 poetry text.</p>
<ul><li><b>Drama (one):</b> Edward II (Marlowe), The Duchess of Malfi (Webster), She Stoops to Conquer (Goldsmith), A Doll's House (Ibsen), An Ideal Husband (Wilde).</li>
<li><b>Poetry (one):</b> Chaucer, The Merchant's Prologue and Tale; Milton, Paradise Lost Books 9 and 10; Coleridge, Selected Poems; Tennyson, Maud; Christina Rossetti, Selected Poems.</li></ul>
<p>OCR is updating these set texts for first teaching in September 2027. The current texts are assessed until June 2028.</p>`,
AML:`<p><b>OCR Component 02 topic.</b> Core set texts: <b>The Great Gatsby</b> (Fitzgerald), <b>The Grapes of Wrath</b> (Steinbeck). You compare one core text with another text from the topic list.</p><p><b>Key ideas:</b> the American Dream, wealth and poverty, the frontier and the city, modernity, race and class, the Jazz Age and the Depression.</p>`,
GTH:`<p><b>OCR Component 02 topic.</b> Core set texts: <b>The Bloody Chamber and Other Stories</b> (Angela Carter), <b>Dracula</b> (Stoker).</p><p><b>Gothic conventions:</b> isolated or decaying settings, the supernatural, transgression, the double, the uncanny, persecuted heroines, terror vs horror, the sublime, anxieties of the age (science, sexuality, empire, degeneration).</p>`,
DYS:`<p><b>OCR Component 02 topic.</b> Core set texts: <b>The Handmaid's Tale</b> (Atwood), <b>Nineteen Eighty-Four</b> (Orwell).</p><p><b>Dystopian conventions:</b> a society presented as ideal but oppressive; control through surveillance, language, religion or technology; loss of individuality; a protagonist who questions the system; the text as a warning.</p>`,
WIL:`<p><b>OCR Component 02 topic.</b> Core set texts: <b>Sense and Sensibility</b> (Austen), <b>Mrs Dalloway</b> (Woolf).</p><p><b>Key ideas:</b> marriage and money, women's education and work, the domestic sphere, the "angel in the house" and the "New Woman", voice and interiority, changing roles across time.</p>`,
IMM:`<p><b>OCR Component 02 topic.</b> Core set texts: <b>The Reluctant Fundamentalist</b> (Hamid), <b>Call It Sleep</b> (Henry Roth).</p><p><b>Key ideas:</b> identity and belonging, language, generational conflict, assimilation vs heritage, the American Dream, prejudice and suspicion.</p>`,
OTH:`<div class="bd" data-b="AQA-A AQA-B Edexcel"><p><b>Set for:</b> AQA A (Love through the ages), AQA B (Aspects of tragedy), Edexcel (Drama: tragedy).</p></div>
<p><b>Context:</b> first performed around 1604; source: a tale by Cinthio. Venice as a wealthy republic; Othello as an admired Moorish general who remains an outsider; Jacobean ideas about race, female chastity and honour.</p>
<p><b>Plot:</b> Iago, passed over for Cassio, manipulates Roderigo, Cassio and Othello, using Desdemona's handkerchief as false proof of her affair. Othello smothers Desdemona; Emilia exposes Iago and is killed; Othello kills himself.</p>
<p><b>Themes:</b> jealousy, appearance vs reality, race and otherness, reputation, love and possession, the power of language.</p>
<p><b>Methods:</b> Iago's soliloquies make the audience complicit; Othello's eloquent verse degrades into Iago's crude imagery; animal imagery; dramatic irony; "double time".</p>
<p><b>Key quotations:</b> "I am not what I am"; "O, beware, my lord, of jealousy; / It is the green-eyed monster"; "one that loved not wisely but too well".</p>
<p><b>Critics:</b> Coleridge on Iago's "motive-hunting of a motiveless malignity"; A.C. Bradley (noble Othello); F.R. Leavis (self-dramatising Othello); post-colonial and feminist readings.</p>`,
LER:`<div class="bd" data-b="AQA-B Edexcel"><p><b>Set for:</b> AQA B (Aspects of tragedy), Edexcel (Drama: tragedy).</p></div>
<p><b>Context:</b> around 1606, under James I, who wanted to unite his kingdoms. Divine right, primogeniture, duties of children to parents.</p>
<p><b>Plot:</b> Lear divides his kingdom by a love test and banishes Cordelia. Goneril and Regan turn him out; he goes mad in the storm with the Fool and Edgar (as Poor Tom). Edmund deceives Gloucester, who is blinded. Cordelia's army is defeated; she is hanged and Lear dies.</p>
<p><b>Themes:</b> nature and order, sight and blindness, "nothing", justice and the gods, kingship, madness and wisdom, suffering.</p>
<p><b>Key quotations:</b> "Nothing will come of nothing"; "I am a man / More sinned against than sinning"; "As flies to wanton boys are we to th' gods; / They kill us for their sport".</p>
<p><b>Critics and reception:</b> Nahum Tate's happy ending (1681); Bradley on redemption through suffering; Jan Kott's absurdist reading; feminist readings of Goneril and Regan.</p>`,
HAM:`<div class="bd" data-b="AQA-B Edexcel OCR"><p><b>Set for:</b> AQA B (Elements of crime writing), Edexcel (Drama: tragedy), OCR (Component 01 Shakespeare).</p></div>
<p><b>Context:</b> around 1600; revenge tragedy (Kyd's The Spanish Tragedy); Renaissance scepticism; the Ghost's uncertain nature in a Protestant culture that rejected purgatory.</p>
<p><b>Plot:</b> the Ghost reveals Claudius murdered Hamlet's father. Hamlet feigns madness, stages The Mousetrap, kills Polonius, and is sent to England. Ophelia goes mad and drowns. Laertes' poisoned duel kills Gertrude, Laertes, Claudius and Hamlet; Fortinbras takes the throne.</p>
<p><b>Themes:</b> revenge and delay, action vs thought, corruption, madness, mortality, women and sexuality, appearance vs reality. For AQA B, also crime, guilt and justice.</p>
<p><b>Key quotations:</b> "To be, or not to be"; "Something is rotten in the state of Denmark"; "Frailty, thy name is woman"; "The time is out of joint".</p>
<p><b>Critics:</b> Coleridge (excess of thought); Freud and Ernest Jones (Oedipal); Elaine Showalter on Ophelia; T.S. Eliot ("an artistic failure").</p>`,
MFM:`<div class="bd" data-b="AQA-A Edexcel OCR"><p><b>Set for:</b> AQA A (Love through the ages), Edexcel (Drama: comedy), OCR (Component 01 Shakespeare).</p></div>
<p><b>Context:</b> around 1604; a "problem play" mixing comedy and darker material; Jacobean concerns about authority, morality and the new king.</p>
<p><b>Plot:</b> Duke Vincentio leaves Vienna in Angelo's hands and stays disguised as a friar. Angelo condemns Claudio to death for getting Juliet pregnant. When Claudio's sister Isabella, a novice nun, pleads for him, Angelo demands she sleep with him. The Duke arranges a bed-trick with Mariana, Angelo's former fiancée. The Duke returns, exposes Angelo, orders marriages, and proposes to Isabella, who does not reply in the text.</p>
<p><b>Themes:</b> justice vs mercy, power and corruption, sexuality and law, hypocrisy, the role of women, uneasy comic endings.</p>
<p><b>Key quotation:</b> "Some rise by sin, and some by virtue fall".</p>`,
TTS:`<div class="bd" data-b="AQA-A AQA-B Edexcel"><p><b>Set for:</b> AQA A (Love through the ages), AQA B (Aspects of comedy), Edexcel (Drama: comedy).</p></div>
<p><b>Context:</b> early 1590s; patriarchal marriage, the "shrew" as a stock figure, debates about wifely obedience.</p>
<p><b>Plot:</b> an Induction frames the play as a performance for the drunk tinker Christopher Sly. In Padua, Baptista won't let Bianca marry until her elder sister Katherina does. Petruchio marries Katherina and "tames" her through deprivation and contradiction, while Lucentio, disguised as a tutor, wins Bianca. At the final wager, Katherina proves the most obedient wife and gives a long speech on wifely duty.</p>
<p><b>Themes:</b> marriage and money, gender and power, performance and disguise, social class, whether the ending is sincere or ironic.</p>
<p><b>Readings:</b> feminist responses range from seeing the play as misogynistic to reading Katherina's final speech as ironic or performative; the Induction frames everything as a play.</p>`,
TWN:`<div class="bd" data-b="AQA-B Edexcel OCR"><p><b>Set for:</b> AQA B (Aspects of comedy), Edexcel (Drama: comedy), OCR (Component 01 Shakespeare).</p></div>
<p><b>Context:</b> around 1601; Twelfth Night festivities and misrule; cross-dressing on an all-male stage.</p>
<p><b>Plot:</b> shipwrecked in Illyria, Viola disguises herself as Cesario and serves Duke Orsino, whom she loves; Orsino loves Olivia, who falls for Cesario. Maria, Sir Toby, Sir Andrew and Feste trick the steward Malvolio with a forged letter and lock him up as mad. Viola's twin Sebastian arrives and marries Olivia; Viola's identity is revealed and Orsino will marry her. Malvolio leaves vowing revenge.</p>
<p><b>Themes:</b> love and desire, gender and identity, disguise, festivity and its limits, folly and wisdom (Feste), social ambition.</p>
<p><b>Key quotations:</b> "If music be the food of love, play on"; "Some are born great, some achieve greatness, and some have greatness thrust upon 'em"; "I'll be revenged on the whole pack of you".</p>`,
TMP:`<div class="bd" data-b="OCR"><p><b>Set for:</b> OCR (Component 01 Shakespeare).</p></div>
<p><b>Context:</b> around 1610–11, among Shakespeare's last plays; travel writing and early colonial ventures in the Americas; masque and spectacle.</p>
<p><b>Plot:</b> Prospero, the overthrown Duke of Milan, lives on an island with his daughter Miranda, the spirit Ariel and Caliban. He raises a storm to bring his usurping brother Antonio and King Alonso ashore. Ferdinand and Miranda fall in love; Caliban plots with Stephano and Trinculo. Prospero forgives his enemies, frees Ariel, and gives up his magic.</p>
<p><b>Themes:</b> power and control, colonialism, forgiveness, illusion and theatre, freedom and servitude.</p>
<p><b>Key quotations:</b> "O brave new world / That has such people in't!"; "We are such stuff / As dreams are made on"; "this thing of darkness I / Acknowledge mine".</p>
<p><b>Readings:</b> post-colonial (Caliban as the colonised), Prospero as a figure for the playwright, feminist readings of Miranda.</p>`,
GAT:`<div class="bd" data-b="AQA-A AQA-B OCR"><p><b>Set for:</b> AQA A (Love through the ages), AQA B (Aspects of tragedy), OCR (American literature 1880–1940).</p></div>
<p><b>Context:</b> 1925; the Jazz Age after the First World War; Prohibition; old money vs new money; the American Dream; changing roles for women.</p>
<p><b>Plot:</b> Nick Carraway narrates his summer next to Jay Gatsby, who throws lavish parties to win back Daisy Buchanan, married to the brutal Tom (who has a mistress, Myrtle Wilson). After a confrontation at the Plaza Hotel, Daisy, driving Gatsby's car, kills Myrtle; George Wilson shoots Gatsby. Few come to the funeral.</p>
<p><b>Themes:</b> the corruption of the American Dream, wealth and class, love and illusion, time and the past, moral emptiness.</p>
<p><b>Methods:</b> Nick's limited, possibly unreliable narration; symbols (the green light, the valley of ashes, the eyes of Doctor T. J. Eckleburg); colour imagery; withheld backstory.</p>
<p><b>Key quotations:</b> "Her voice is full of money"; "So we beat on, boats against the current, borne back ceaselessly into the past."</p>`,
TES:`<div class="bd" data-b="AQA-A AQA-B Edexcel"><p><b>Set for:</b> AQA A (Love through the ages), AQA B (Aspects of tragedy), Edexcel (Prose: Women and Society).</p></div>
<p><b>Context:</b> 1891; subtitle "A Pure Woman Faithfully Presented" challenged Victorian sexual double standards; rural change; Darwinism and loss of faith; Hardy's Wessex.</p>
<p><b>Plot:</b> in seven "Phases", Tess is sent to claim kinship with the d'Urbervilles; Alec rapes or seduces her in The Chase and her baby Sorrow dies. At Talbothays dairy she falls for Angel Clare, who abandons her after her wedding-night confession. After labour at Flintcomb-Ash she returns to Alec; when Angel comes back, she kills Alec, flees with Angel, is arrested at Stonehenge and hanged.</p>
<p><b>Themes:</b> fate and chance, sexual double standards, nature, class, religion, injustice.</p>
<p><b>Key quotation:</b> "the President of the Immortals... had ended his sport with Tess".</p>`,
WH:`<div class="bd" data-b="AQA-A Edexcel"><p><b>Set for:</b> AQA A (Love through the ages), Edexcel (Prose: Women and Society).</p></div>
<p><b>Context:</b> 1847, by Emily Brontë as Ellis Bell. Gothic and Romantic influences; Yorkshire moors; inheritance law; class mobility.</p>
<p><b>Plot:</b> Lockwood hears from Nelly Dean how the foundling Heathcliff and Catherine Earnshaw love each other, but she marries Edgar Linton. Heathcliff returns wealthy and takes revenge across two generations; after his death the younger Cathy and Hareton find a gentler love.</p>
<p><b>Themes:</b> passionate love, revenge, nature vs culture, class, the supernatural, cycles across generations.</p>
<p><b>Key quotations:</b> "Whatever our souls are made of, his and mine are the same"; "I am Heathcliff!"</p>`,
ATN:`<div class="bd" data-b="AQA-A AQA-B Edexcel"><p><b>Set for:</b> AQA A (Love through the ages), AQA B (Elements of crime writing, post-2000 prose), Edexcel (Prose: Childhood).</p></div>
<p><b>Context:</b> 2001, by Ian McEwan; set in 1935, 1940 and 1999; the Second World War; class; metafiction.</p>
<p><b>Plot:</b> in 1935, 13-year-old Briony Tallis misreads encounters between her sister Cecilia and Robbie Turner, the housekeeper's son, and falsely accuses Robbie of a sexual assault on her cousin Lola. Robbie is imprisoned, then fights in France and retreats to Dunkirk; Briony trains as a nurse. A final section dated 1999 reveals that Briony is the novel's author, that Robbie and Cecilia died in 1940 and never reunited, and that the happy ending was her fictional act of atonement.</p>
<p><b>Themes:</b> guilt and atonement, the power and limits of storytelling, class, childhood and misunderstanding, love and war, truth and fiction.</p>
<p><b>Methods:</b> shifting perspectives, free indirect discourse, metafiction and an unreliable narrator revealed late.</p>`,
FRK:`<div class="bd" data-b="Edexcel"><p><b>Set for:</b> Edexcel (Prose: Science and Society).</p></div>
<p><b>Context:</b> 1818 (revised 1831), by Mary Shelley; Romanticism; galvanism and scientific ambition; Mary Wollstonecraft; Paradise Lost; subtitle "The Modern Prometheus".</p>
<p><b>Plot:</b> nested narratives (Walton → Victor → the Creature). Victor creates life and abandons the Creature, who is rejected by everyone, kills William and frames Justine, then demands a mate. Victor destroys the female; the Creature kills Clerval and Elizabeth; Victor pursues him to the Arctic and dies.</p>
<p><b>Themes:</b> creation and responsibility, ambition and knowledge, nature vs nurture, isolation, monstrosity, absent mothers.</p>
<p><b>Key quotations:</b> "I ought to be thy Adam, but I am rather the fallen angel"; "Beware; for I am fearless, and therefore powerful".</p>`,
DRA:`<div class="bd" data-b="Edexcel OCR"><p><b>Set for:</b> Edexcel (Prose: The Supernatural), OCR (The Gothic, core set text).</p></div>
<p><b>Context:</b> 1897, by Bram Stoker. Fears of degeneration, "reverse colonisation", the New Woman, sexuality, science vs superstition, new technology.</p>
<p><b>Plot:</b> told through diaries, letters and cuttings. Jonathan Harker escapes Dracula's castle; Dracula reaches Whitby and preys on Lucy, who becomes undead and is staked. Van Helsing's group pursues the Count after he attacks Mina, and kills him in Transylvania; Quincey Morris dies.</p>
<p><b>Themes:</b> sexuality and repression, gender roles (Lucy vs Mina), the foreign Other, modernity vs the ancient, blood and contamination, religion.</p>
<p><b>Key quotation:</b> "Welcome to my house! Enter freely and of your own will!"</p>`,
HMT:`<div class="bd" data-b="AQA-A AQA-B Edexcel OCR"><p><b>Set for:</b> AQA A (Modern times, core set text), AQA B (Political and social protest), Edexcel (Prose: Science and Society), OCR (Dystopia, core set text).</p></div>
<p><b>Context:</b> 1985, by Margaret Atwood; the rise of the religious right in the US; debates about reproductive rights; Atwood calls it speculative fiction, with everything drawn from historical precedent.</p>
<p><b>Plot:</b> in the theocratic Republic of Gilead, Offred is a Handmaid assigned to bear a child for the Commander and his wife Serena Joy. She recalls her daughter, her husband Luke and her friend Moira; begins secret meetings with the Commander and a relationship with Nick; learns of the Mayday resistance. A van takes her away at the end. The "Historical Notes", a lecture set in 2195, reframe her story.</p>
<p><b>Themes:</b> control of women's bodies, language and naming, memory and identity, religion as control, resistance and complicity, storytelling.</p>
<p><b>Methods:</b> fragmented first-person present tense; flashbacks; "Night" chapters; wordplay; the ironic academic frame.</p>`,
N84:`<div class="bd" data-b="OCR"><p><b>Set for:</b> OCR (Dystopia, core set text).</p></div>
<p><b>Context:</b> 1949, by George Orwell; totalitarianism (Stalin's USSR and Nazi Germany); post-war austerity; propaganda and surveillance.</p>
<p><b>Plot:</b> in Airstrip One, part of Oceania, Winston Smith works at the Ministry of Truth rewriting history for the Party, led by Big Brother. He begins a forbidden affair with Julia and trusts O'Brien, who claims to belong to the resistance. Both are arrested; O'Brien tortures Winston in the Ministry of Love and breaks him in Room 101. Winston betrays Julia and ends loving Big Brother. An appendix explains Newspeak.</p>
<p><b>Themes:</b> totalitarian power, surveillance, language and thought (Newspeak, doublethink), truth and history, individuality, love as rebellion.</p>`,
SCN:`<div class="bd" data-b="AQA-A Edexcel"><p><b>Set for:</b> AQA A (Modern times, core set text), Edexcel (Drama: other drama post-1900).</p></div>
<p><b>Context:</b> 1947, by Tennessee Williams. Post-war America; the decline of the Old South; immigrant working-class America; attitudes to gender, sexuality and mental illness.</p>
<p><b>Plot:</b> Blanche DuBois, having lost the family plantation Belle Reve, arrives at her sister Stella's New Orleans apartment and clashes with Stella's husband Stanley Kowalski. Her romance with Mitch fails when Stanley exposes her past. While Stella is in hospital giving birth, Stanley assaults Blanche. In the final scene Blanche is taken to a psychiatric institution.</p>
<p><b>Themes:</b> desire and death, illusion vs reality, Old South vs New America, masculinity and power, women's dependence, madness.</p>
<p><b>Methods:</b> "plastic theatre" (expressionist music, light and sound, such as the polka marking Blanche's memories); symbols (the paper lantern, bathing); eleven scenes.</p>`,
KEA:`<div class="bd" data-b="AQA-B"><p><b>AQA B (Aspects of tragedy):</b> Lamia; Isabella, or The Pot of Basil; La Belle Dame sans Merci; The Eve of St Agnes. These are narrative poems of doomed love, enchantment and death, not the famous odes.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel (Component 3, Romantic):</b> John Keats, Selected Poems (ed. Barnard), including the 1819 odes (Ode to a Nightingale, Ode on a Grecian Urn, To Autumn).</p></div>
<p><b>Keats (1795–1821):</b> a second-generation Romantic. Key ideas: beauty and transience, the imagination, love and death, the senses, "negative capability". Methods: rich sensuous imagery, narrative verse forms, the ode, medieval and classical settings.</p>
<p><b>Key quotation:</b> "Beauty is truth, truth beauty" (Ode on a Grecian Urn).</p>`,
ROS:`<div class="bd" data-b="Edexcel"><p><b>Edexcel (Component 3, Victorian):</b> Christina Rossetti, Selected Poems (ed. Roe).</p></div>
<div class="bd" data-b="OCR"><p><b>OCR (Component 01 pre-1900 poetry):</b> Christina Rossetti, Selected Poems. OCR has updated the poem list for first teaching in September 2027.</p></div>
<p><b>Rossetti (1830–1894):</b> Victorian, devoutly Anglican, linked to the Pre-Raphaelites. Key works: Goblin Market (temptation, sisterhood, desire), Remember (a sonnet on death and memory), In an Artist's Studio (the male gaze). Key ideas: faith and renunciation, love and loss, death, women's roles. Methods: religious imagery, the sonnet, repetition, ambiguity.</p>`,
OWN:`<div class="bd" data-b="AQA-A"><p><b>AQA A (WW1 and its aftermath):</b> The War Poems of Wilfred Owen (ed. Jon Stallworthy) is a comparative set text; Up the Line to Death and Scars Upon My Heart are core poetry anthologies.</p></div>
<p><b>Wilfred Owen (1893–1918):</b> Dulce et Decorum Est (a gas attack; attacks "the old Lie"), Anthem for Doomed Youth (a sonnet of mourning), Exposure (the cold as enemy), Futility, Strange Meeting. Methods: pararhyme (half-rhyme), graphic imagery, ironic use of traditional forms.</p>
<p><b>Wider WW1 poetry:</b> early patriotic verse (Rupert Brooke) vs protest (Owen, Sassoon); women's war poetry (in Scars Upon My Heart); poetry of the home front and mourning.</p>`
},
bank:[
['AOS',10,'Write an introduction for the essay: "‘Context matters more than language in shaping meaning.’ Discuss with reference to one text you have studied."',['Clear thesis that takes a position','Defines key terms','Signals line of argument','Names text and form','Hints at alternative view']],
['MTH',10,'Write an analytical paragraph on how dramatic irony shapes the audience’s response in a play you have studied.',['Identifies dramatic irony accurately','Embedded quotation','Audience knowledge vs character','Effect: tension, sympathy, complicity','Link to theme']],
['CRT',10,'Write a paragraph applying a feminist reading to a female character in a text you have studied.',['Explains lens briefly','Specific evidence','Patriarchy/agency','Limits of reading','Context']],
['UNS',10,'Explain how you would approach an unseen text in your exam, using an example.',['Speaker/situation/shift','Form and structure','Language and imagery','Tone and ambiguity','Link to topic/genre']],
['LOV',25,'Compare how the writers of your two comparative texts present love and loss.',['Both texts named','Methods compared','AO4 connections throughout','Context of each period','Different interpretations','Judgement']],
['WW1',25,'‘Writing about the First World War is more about memory than about combat.’ To what extent do you agree, with reference to your core set text?',['Memory/aftermath presented','Combat presented','Methods','Writing during vs after the war','Context','Judgement']],
['MOD',25,'Explore how your core set text presents the struggle for individual freedom.',['Individual vs society','Methods','Context post-1945','Interpretations','Judgement']],
['TRG',25,'‘In tragedy, the hero is always responsible for their own downfall.’ To what extent do you agree, in relation to two tragic texts you have studied?',['Hero’s choices and flaws','External forces','Aristotelian concepts','Comparison across texts','Context','Critical views','Judgement']],
['COM',25,'Explore the significance of disguise in your Shakespeare comedy.',['Disguise as plot device','Gender and identity','Dramatic irony','Festive misrule','Resolution','Critical views']],
['CRM',25,'‘In crime writing, victims are always presented as powerless.’ To what extent do you agree in relation to two crime texts you have studied?',['Victims presented','Agency of victims','Methods','Comparison','Genre conventions','Judgement']],
['PSP',25,'Explore the significance of resistance in two political and social protest texts you have studied.',['Forms of resistance','Success or failure','Power structures','Methods','Comparison','Context']],
['DRM',35,'Explore the presentation of power in your Shakespeare play. You must relate your discussion to relevant contextual factors and ideas from your critical reading.',['Power presented','Language and staging','Context','Critics from the Critical Anthology','Alternative interpretations','Judgement']],
['DRM',25,'Explore how your other drama text presents conflict between individuals and society.',['Conflict presented','Dramatic methods','Context','Judgement']],
['PRS',40,'Compare the ways in which the writers of your two prose texts present outsiders.',['Both texts named','Methods compared','Context of each','Connections throughout','Judgement']],
['PTY',30,'Compare how an unseen modern poem and a poem from Poems of the Decade present memory.',['Close analysis of both','Form and structure','Language','Comparison throughout','Personal response']],
['PRE',30,'Compare how your pre-1900 drama and poetry texts present the destructive power of desire.',['Drama methods','Poetry methods','Comparison throughout','Context','Critical views']],
['DYS',30,'Compare how your two dystopian texts present the control of language.',['Language control in each','Methods','Context','Connections','Judgement']],
['GTH',30,'Compare how your two Gothic texts use settings to create fear.',['Settings in each','Gothic conventions','Methods','Context','Connections']],
['OTH',25,'‘Othello is less a victim of Iago’s cunning than of his own insecurity.’ To what extent do you agree?',['Iago’s manipulation','Outsider status','Insecurity','Jealousy as flaw','Leavis vs Bradley','Context','Judgement']],
['LER',25,'Explore the significance of the storm in King Lear.',['Pathetic fallacy','Breakdown of order','Lear’s recognition','Fool and Poor Tom','Staging','Critics','Context']],
['HAM',25,'‘Hamlet’s delay is the result of thinking too much.’ How far do you agree?',['Soliloquies','Doubt about the Ghost','The Mousetrap','Prayer scene','Oedipal reading','Coleridge','Revenge conventions','Judgement']],
['HAM',15,'‘Hamlet is more interested in revenge than in justice.’ Discuss this view of the play as a whole.',['Revenge motives','Justice and morality','Specific scenes','Critical views','Judgement']],
['MFM',25,'Explore the presentation of justice and mercy in Measure for Measure.',['Angelo’s strict justice','Isabella’s plea for mercy','The Duke’s manipulation','Uneasy ending','Context','Critics']],
['TTS',25,'‘Katherina is tamed but not defeated.’ To what extent do you agree?',['Petruchio’s methods','Final speech','Irony vs sincerity','The Induction frame','Feminist readings','Judgement']],
['TWN',25,'Explore the significance of Malvolio in Twelfth Night.',['Puritan steward','Ambition','Gulling','Cruelty and comedy','Exclusion from ending','Critics']],
['TMP',15,'‘Prospero is a tyrant rather than a wise ruler.’ Discuss.',['Treatment of Ariel and Caliban','Control of others','Forgiveness','Post-colonial readings','Judgement']],
['GAT',25,'‘The Great Gatsby is more a critique of wealth than a love story.’ How far do you agree?',['Gatsby’s love as dream','Daisy’s voice','Old vs new money','Valley of ashes','American Dream','Narration','Judgement']],
['TES',25,'‘Tess is a victim of fate rather than society.’ To what extent do you agree?',['Chance events','Hardy’s fatalism','Double standards','Class/economics','Alec and Angel','Judgement']],
['WH',25,'Explore how Brontë presents revenge in Wuthering Heights.',['Heathcliff’s revenge','Second generation','Cycles','Ending','Narrators','Gothic','Class']],
['ATN',25,'Explore the significance of Briony as a narrator in Atonement.',['Child misreading','Adult retelling','Metafiction','Final section revelation','Guilt and atonement','Reader response']],
['FRK',25,'‘Victor, not the Creature, is the real monster.’ To what extent do you agree?',['Victor’s abandonment','Creature’s eloquence','Creature’s murders','Nature vs nurture','Context','Judgement']],
['DRA',25,'Explore the presentation of women in Dracula.',['Lucy','Mina','New Woman','Male group','Vampire women','Feminist readings','Epistolary form']],
['HMT',25,'Explore how Atwood presents language as a form of control in The Handmaid’s Tale.',['Renaming','Biblical language','Banned reading','Offred’s wordplay','Historical Notes','Precedents','Feminist reading']],
['N84',30,'Compare how Nineteen Eighty-Four and your other dystopian text present surveillance.',['Telescreens/Thought Police','Other text’s surveillance','Methods','Context','Connections']],
['SCN',25,'‘Blanche DuBois is a tragic heroine.’ To what extent do you agree?',['Fall from status','Flaws','Stanley','Society and women','Plastic theatre','Modern tragedy','Judgement']],
['KEA',25,'Explore how Keats presents the relationship between love and death.',['Specific poems','Imagery','Narrative/ode form','Romantic context','Interpretations']],
['ROS',30,'Explore Rossetti’s presentation of desire and renunciation.',['Goblin Market','Other poems','Religious imagery','Victorian context','Interpretations']],
['OWN',25,'Explore how Owen presents the reality of war.',['Graphic imagery','Irony','Pararhyme','Attack on propaganda','Context','Comparison with other poets']]
],
mcq:[
['MTH','A speech where a character alone on stage reveals thoughts is a…',['Aside','Soliloquy','Monologue to another','Stichomythia'],1],
['MTH','A sudden turn in argument in a sonnet is the…',['Caesura','Volta','Enjambment','Refrain'],1],
['MTH','A novel written in letters and diaries is…',['Epistolary','Picaresque','Bildungsroman','Allegorical'],0],
['MTH','Unrhymed iambic pentameter is called…',['Free verse','Blank verse','Heroic couplet','Ballad metre'],1],
['MTH','The tragic hero’s moment of recognition is…',['Peripeteia','Catharsis','Anagnorisis','Hubris'],2],
['AOS','Which AO is about different interpretations?',['AO2','AO3','AO4','AO5'],3],
['AOS','Which AO is about connections across texts?',['AO1','AO3','AO4','AO5'],2],
['CRT','"The Other" and orientalism are key to…',['Marxist criticism','Post-colonial criticism','Ecocriticism','Narrative theory'],1],
['LOV','Which Shakespeare play is NOT a choice for AQA A Love through the ages?',['Othello','The Winter’s Tale','Hamlet','Measure for Measure'],2],
['WW1','Which is a core set text for AQA A WW1 and its aftermath?',['Journey’s End','Atonement','The Kite Runner','Small Island'],0],
['MOD','Which is a core set text for AQA A Modern times?',['Top Girls','Birdsong','Hard Times','Dracula'],0],
['TRG','For AQA B Aspects of tragedy, the Shakespeare choice is…',['Hamlet or Macbeth','Othello or King Lear','Twelfth Night or Othello','Richard II or Hamlet'],1],
['COM','For AQA B Aspects of comedy, the Shakespeare choice is…',['Twelfth Night or The Taming of the Shrew','Much Ado or Twelfth Night','The Tempest or Twelfth Night','As You Like It or Much Ado'],0],
['CRM','Which Shakespeare play is set for AQA B crime writing?',['Macbeth','Othello','Hamlet','King Lear'],2],
['PSP','Which play is set for AQA B political and social protest?',['Henry IV Part I','Richard III','Julius Caesar','Coriolanus'],0],
['DRM','How many marks is the Edexcel Shakespeare essay worth?',['25','30','35','40'],2],
['PRS','Which Edexcel prose theme includes Frankenstein?',['The Supernatural','Science and Society','Crime and Detection','Childhood'],1],
['PTY','The Edexcel post-2000 anthology is called…',['Poems of the Decade','Worlds and Lives','Love Through the Ages','The Forward Book 2020'],0],
['PRE','OCR Component 01 is…',['Open book','Closed text','Coursework','Partly open book'],1],
['DYS','The OCR Dystopia core set texts are…',['Brave New World and 1984','The Handmaid’s Tale and 1984','Never Let Me Go and The Road','Frankenstein and 1984'],1],
['GTH','The OCR Gothic core set texts are…',['Frankenstein and Dracula','The Bloody Chamber and Dracula','Jane Eyre and Rebecca','Dracula and Dorian Gray'],1],
['OTH','Who says "I am not what I am"?',['Othello','Cassio','Iago','Roderigo'],2],
['LER','Who is disguised as Poor Tom?',['Edmund','Kent','Edgar','The Fool'],2],
['HAM','The play staged to test Claudius is called…',['The Spanish Tragedy','The Mousetrap','The Ghost','The Murder of Priam'],1],
['TWN','What disguise does Viola adopt?',['Cesario','Ganymede','Balthazar','Sebastian'],0],
['TMP','Who is Prospero’s spirit servant?',['Caliban','Ariel','Trinculo','Gonzalo'],1],
['GAT','Who narrates The Great Gatsby?',['Gatsby','Tom','Nick Carraway','Jordan Baker'],2],
['TES','Where is Tess arrested?',['Talbothays','Stonehenge','Sandbourne','Flintcomb-Ash'],1],
['ATN','In what year is the first part of Atonement set?',['1914','1935','1940','1999'],1],
['HMT','The Historical Notes are set in the year…',['1985','2045','2195','3001'],2],
['N84','Where does Winston Smith work?',['Ministry of Love','Ministry of Truth','Ministry of Plenty','Ministry of Peace'],1],
['SCN','Blanche’s family plantation is called…',['Elysian Fields','Belle Reve','Laurel','Moon Lake'],1],
['KEA','Which Keats poem is set for AQA B tragedy?',['Ode to a Nightingale','To Autumn','Lamia','Ode on Melancholy'],2],
['OWN','"Dulce et Decorum Est" was written by…',['Rupert Brooke','Siegfried Sassoon','Wilfred Owen','Jessie Pope'],2]
],
cards:[
['MTH','Hamartia','The tragic hero’s fatal flaw or error of judgement.'],
['MTH','Peripeteia','A sudden reversal of fortune in a tragedy.'],
['MTH','Anagnorisis','The moment a tragic hero recognises the truth.'],
['MTH','Stichomythia','Rapid exchanges of single lines between characters.'],
['MTH','Free indirect discourse','Third-person narration that takes on a character’s thoughts and voice.'],
['MTH','Enjambment','A sentence running over the end of a line of poetry.'],
['MTH','Caesura','A pause in the middle of a line of poetry.'],
['MTH','Volta','The turn in argument or tone in a sonnet.'],
['MTH','Dramatic monologue','A poem spoken by a persona to a silent listener.'],
['MTH','Metafiction','Fiction that draws attention to its own fictionality.'],
['AOS','AO2','Analyse ways in which meanings are shaped in literary texts.'],
['AOS','AO3','The significance and influence of contexts.'],
['AOS','AO5','Explore texts informed by different interpretations.'],
['CRT','Male gaze','Presenting women as objects seen from a heterosexual male perspective.'],
['CRT','The uncanny','Freud: something familiar made strange and disturbing.'],
['LOV','AQA A Paper 1 sections','A Shakespeare (25), B unseen poetry comparison (25), C prose and poetry comparison (25).'],
['WW1','Journey’s End','R.C. Sherriff’s 1928 play set in a dugout before the German spring offensive of 1918.'],
['TRG','Catharsis','Aristotle: the release of pity and fear the audience feels at a tragedy’s end.'],
['COM','Green world','A place of escape and transformation in comedy, away from the ordinary world.'],
['CRM','AQA B crime: required texts','One post-2000 prose text, one pre-1900 poetry text, one further text.'],
['DRM','Edexcel Critical Anthology','Essays on Shakespearean tragedy or comedy used for AO5 in Section A; not taken into the exam.'],
['PRS','Edexcel Prose requirement','Two texts from one theme, at least one pre-1900, compared in one essay.'],
['PRE','OCR Section 1(a) and 1(b)','(a) passage analysis, 15 marks; (b) proposition essay on the whole play, 15 marks.'],
['DYS','Doublethink','Orwell: holding two contradictory beliefs at once and accepting both.'],
['GTH','The sublime','Awe mixed with terror at something vast or powerful.'],
['OTH','The handkerchief','Othello’s first gift to Desdemona; Iago uses it as false "ocular proof".'],
['LER','The love test','Lear divides his kingdom according to his daughters’ declarations of love.'],
['HAM','Revenge tragedy','Genre of a wronged hero seeking vengeance, with a ghost, madness and a bloody ending.'],
['MFM','Bed-trick','Mariana secretly takes Isabella’s place with Angelo.'],
['TTS','The Induction','The frame in which the play is staged for Christopher Sly.'],
['TWN','Feste','Olivia’s fool, whose wit and songs comment on folly and time.'],
['TMP','Caliban','The island’s native inhabitant enslaved by Prospero, central to post-colonial readings.'],
['GAT','Valley of ashes','Industrial wasteland symbolising moral and social decay.'],
['TES','Wessex','Hardy’s fictional region of south-west England.'],
['ATN','Briony’s atonement','The final section reveals she wrote the lovers a reunion they never had.'],
['FRK','Frame narrative','A story within a story: Walton → Victor → Creature.'],
['DRA','Reverse colonisation','Fear that the colonised would invade and corrupt Britain (Arata).'],
['HMT','Speculative fiction','Atwood’s term: fiction with a historical precedent for everything.'],
['SCN','Plastic theatre','Williams’s use of music, light and sound to express inner states.'],
['OWN','Pararhyme','Half-rhyme where consonants match but vowels differ.']
]
};

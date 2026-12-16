window.SUBJECTS=window.SUBJECTS||{};
SUBJECTS.psy={
name:'Psychology',
boards:{
 AQA:{code:'7182',desc:'Three 2-hour papers: Introductory topics, Psychology in context, Issues and options.'},
 Edexcel:{code:'9PS0',desc:'Three papers: Foundations in psychology, Applications of psychology, Psychological skills.'},
 OCR:{code:'H567',desc:'Three 2-hour papers: Research methods, Psychological themes through core studies, Applied psychology.'}
},
facts:{
 AQA:[['3','papers, 2 hours each'],['96','marks a paper'],['33.3%','each paper'],['7182','AQA code']],
 Edexcel:[['3','papers'],['90 / 90 / 80','marks'],['35 / 35 / 30%','weighting'],['9PS0','Edexcel code']],
 OCR:[['3','papers, 2 hours each'],['90 / 105 / 105','marks'],['30 / 35 / 35%','weighting'],['H567','OCR code']]
},
areas:[
 ['P1','Paper 1 · Introductory topics',['AQA']],['P2','Paper 2 · Psychology in context',['AQA']],['P3','Paper 3 · Issues and options',['AQA']],
 ['E1','Paper 1 · Foundations in psychology',['Edexcel']],['E2','Paper 2 · Applications of psychology',['Edexcel']],['E3','Paper 3 · Psychological skills',['Edexcel']],
 ['O1','Component 01 · Research methods',['OCR']],['O2','Component 02 · Core studies',['OCR']],['O3','Component 03 · Applied psychology',['OCR']]
],
topics:[
 ['SI','Social influence',{AQA:'P1'}],['MEM','Memory',{AQA:'P1'}],['ATT','Attachment',{AQA:'P1'}],['CLN','Clinical psychology and mental health',{AQA:'P1'}],
 ['APP','Approaches in psychology',{AQA:'P2'}],['BIO','Biopsychology',{AQA:'P2'}],
 ['RM','Research methods and statistics',{AQA:'P2',Edexcel:'E3',OCR:'O1'}],
 ['ID','Issues and debates',{AQA:'P3',Edexcel:'E3',OCR:'O2'}],
 ['REL','Relationships',{AQA:'P3'}],['GEN','Gender',{AQA:'P3'}],['COG','Cognition and development',{AQA:'P3'}],['SCZ','Schizophrenia',{AQA:'P3'}],['EAT','Eating behaviour',{AQA:'P3'}],['STR','Stress',{AQA:'P3'}],['AGG','Aggression',{AQA:'P3'}],['FOR','Forensic psychology',{AQA:'P3'}],['ADD','Addiction',{AQA:'P3'}],
 ['SOC','Social psychology',{Edexcel:'E1'}],['CGN','Cognitive psychology',{Edexcel:'E1'}],['BPS','Biological psychology',{Edexcel:'E1'}],['LRN','Learning theories',{Edexcel:'E1'}],
 ['CLIN','Clinical psychology',{Edexcel:'E2'}],['CRIM','Criminological psychology',{Edexcel:'E2'}],['CHD','Child psychology',{Edexcel:'E2'}],['HLT','Health psychology',{Edexcel:'E2'}],
 ['REV','Review of studies',{Edexcel:'E3'}],
 ['CSS','Core studies: social',{OCR:'O2'}],['CSC','Core studies: cognitive',{OCR:'O2'}],['CSD','Core studies: developmental',{OCR:'O2'}],['CSB','Core studies: biological',{OCR:'O2'}],['CSI','Core studies: individual differences',{OCR:'O2'}],
 ['MH','Issues in mental health',{OCR:'O3'}],['OCH','Child psychology',{OCR:'O3'}],['CRP','Criminal psychology',{OCR:'O3'}],['ENV','Environmental psychology',{OCR:'O3'}],['SPX','Sport and exercise psychology',{OCR:'O3'}]
],
qtypes:{
 AQA:[['short','Short answer (1–6 marks)','an AQA-style short question worth 1 to 6 marks (identify, outline, explain, briefly evaluate)'],['app','Application (4–6 marks)','an AQA-style application question worth 4 to 6 marks built on a short scenario (stem) the student must refer to'],['essay','Extended (8 or 16 marks)','an AQA-style extended question worth 8 or 16 marks ("Discuss…", "Outline and evaluate…"), sometimes with a stem'],['mcq','Quick-fire multiple choice','']],
 Edexcel:[['short','Short answer (1–6 marks)','an Edexcel-style short question worth 1 to 6 marks (describe, explain, state)'],['ext','Extended (8–20 marks)','an Edexcel-style extended response worth 8, 12, 16 or 20 marks ("Evaluate…", "Assess…", "To what extent…"), sometimes with a scenario'],['mcq','Quick-fire multiple choice','']],
 OCR:[['short','Short answer (2–6 marks)','an OCR-style short-answer question worth 2 to 6 marks, often on a named core study or key research'],['ext','Extended response (10+ marks)','an OCR-style extended response worth 10 or more marks (e.g. evaluating a core study or applying a debate)'],['mcq','Multiple choice (like Component 01)','']]
},
mock:{
 AQA:[[120,'Paper 1: Introductory topics (2 hours)',96,'Four 24-mark sections: Social influence, Memory, Attachment, Clinical psychology and mental health. Mix of multiple choice, short answer and extended writing.',['P1']],[120,'Paper 2: Psychology in context (2 hours)',96,'Section A Approaches (24), Section B Biopsychology (24), Section C Research methods (48).',['P2']],[120,'Paper 3: Issues and options (2 hours)',96,'Section A Issues and debates (24), then three 24-mark option sections.',['P3']],[40,'Mini mock: one section (40 minutes)',24,'One 24-mark section mixing short answers and one extended question.',null]],
 Edexcel:[[135,'Paper 1: Foundations (2 h 15)',90,'Sections on social, cognitive, biological and learning theories (70 marks) and issues and debates (20 marks).',['E1']],[135,'Paper 2: Applications (2 h 15)',90,'Clinical psychology (54 marks, including a 20-mark extended response) and one option (36 marks).',['E2']],[120,'Paper 3: Psychological skills (2 hours)',80,'Research methods (24), review of studies (24), issues and debates (32).',['E3']],[45,'Mini mock (45 minutes)',30,'A short mixed set including one extended response.',null]],
 OCR:[[120,'Component 01: Research methods (2 hours)',90,'Section A 20 multiple-choice questions, Section B research design on a novel source, Section C data analysis.',['O1']],[120,'Component 02: Core studies (2 hours)',105,'Section A core studies, Section B areas, perspectives and debates, Section C practical applications.',['O2']],[120,'Component 03: Applied psychology (2 hours)',105,'Section A issues in mental health, Section B two options.',['O3']],[45,'Mini mock (45 minutes)',35,'A short mixed set including one extended response.',null]]
},
levels:[['Level 4 (top)','Accurate, well-detailed knowledge; thorough, effective evaluation or discussion; clear, coherent, well-organised; specialist terms used effectively.'],['Level 3','Evident knowledge with some minor detail missing; mostly effective discussion; mostly clear; terminology used appropriately.'],['Level 2','Some relevant knowledge; evaluation only partly effective; lacks clarity in places; terms sometimes misused.'],['Level 1','Limited, poorly organised knowledge; evaluation limited or absent; terminology absent or inappropriate.']],
pri:{SI:2,MEM:2,ATT:2,CLN:2,APP:2,BIO:2,RM:3,ID:3,REL:1,GEN:1,COG:1,SCZ:2,EAT:1,STR:1,AGG:2,FOR:2,ADD:1,SOC:2,CGN:2,BPS:2,LRN:2,CLIN:3,CRIM:2,CHD:2,HLT:2,REV:2,CSS:2,CSC:2,CSD:2,CSB:2,CSI:2,MH:3,OCH:1,CRP:1,ENV:1,SPX:1},
technique:{
AQA:`<div class="topics"><div class="t"><h3>AQA papers (7182)</h3>
<table class="stack"><thead><tr><th>Paper</th><th>Content</th><th>Marks</th></tr></thead><tbody>
<tr><td>Paper 1: Introductory topics (2 h)</td><td>Social influence; Memory; Attachment; Clinical psychology and mental health. 24 marks each.</td><td>96 (33.3%)</td></tr>
<tr><td>Paper 2: Psychology in context (2 h)</td><td>Approaches (24); Biopsychology (24); Research methods (48).</td><td>96 (33.3%)</td></tr>
<tr><td>Paper 3: Issues and options (2 h)</td><td>Issues and debates (24), plus one option from each group: Relationships / Gender / Cognition and development; Schizophrenia / Eating behaviour / Stress; Aggression / Forensic psychology / Addiction.</td><td>96 (33.3%)</td></tr></tbody></table>
<div class="tip"><b>Updated specification:</b> AQA changed the content from September 2025 (first A-level exams in 2027). Biological rhythms, Schaffer's stages, Zimbardo's prison study, Wundt and several other items were removed. These notes follow the updated version.</div></div>
<div class="t"><h3>Writing a 16-mark essay</h3><ul><li>About <b>6 marks AO1</b> (accurate description) and <b>10 marks AO3</b> (evaluation). With a stem, some marks move to AO2, so refer to the scenario throughout.</li><li>Aim for 3–4 developed evaluation points: point, evidence, explain why it matters, link back.</li><li>Issues and debates make strong evaluation points.</li><li>Roughly 400–480 words in about 20 minutes.</li></ul>
<p>At least 10% of marks across the A-level need maths skills, and research methods carries a large share of marks.</p></div></div>`,
Edexcel:`<div class="topics"><div class="t"><h3>Edexcel papers (9PS0)</h3>
<table class="stack"><thead><tr><th>Paper</th><th>Content</th><th>Marks</th></tr></thead><tbody>
<tr><td>Paper 1: Foundations in psychology (2 h 15)</td><td>Social, cognitive, biological, learning theories (70 marks); issues and debates (20 marks).</td><td>90 (35%)</td></tr>
<tr><td>Paper 2: Applications of psychology (2 h 15)</td><td>Clinical psychology (54 marks, including a 20-mark extended response); one option from criminological, child or health psychology (36 marks).</td><td>90 (35%)</td></tr>
<tr><td>Paper 3: Psychological skills (2 h)</td><td>Research methods (24); review of studies (24); issues and debates (32).</td><td>80 (30%)</td></tr></tbody></table>
<p>Papers 1 and 2 became 2 hours 15 minutes from the June 2026 series.</p></div>
<div class="t"><h3>What makes Edexcel different</h3><ul><li>Each topic has a named <b>classic study</b> and a choice of <b>contemporary studies</b>, a <b>key question</b> about society, and a <b>practical investigation</b> you carry out.</li><li>You need four inferential tests: <b>Mann-Whitney U, Wilcoxon, Spearman's rho and chi-squared</b>, plus significance levels p ≤ .10, .05 and .01.</li><li>Extended responses are level-marked: balance knowledge with judgement and reach a conclusion.</li></ul></div></div>`,
OCR:`<div class="topics"><div class="t"><h3>OCR papers (H567)</h3>
<table class="stack"><thead><tr><th>Component</th><th>Content</th><th>Marks</th></tr></thead><tbody>
<tr><td>01 Research methods (2 h)</td><td>Section A 20 multiple-choice questions; Section B research design and response on a novel source; Section C data analysis and interpretation. At least 30 marks test maths.</td><td>90 (30%)</td></tr>
<tr><td>02 Psychological themes through core studies (2 h)</td><td>Section A the 20 core studies; Section B areas, perspectives and debates; Section C practical applications to a novel source.</td><td>105 (35%)</td></tr>
<tr><td>03 Applied psychology (2 h)</td><td>Section A issues in mental health (compulsory); Section B two options from child, criminal, environmental, sport and exercise psychology.</td><td>105 (35%)</td></tr></tbody></table>
<div class="tip"><b>Course change:</b> OCR is replacing H567 with a new specification (H569) for first teaching in September 2027. H567's final exams are in June 2028.</div></div>
<div class="t"><h3>What makes OCR different</h3><ul><li>The 20 core studies are fixed, in 10 pairs (a classic and a contemporary study on the same key theme). Learn each one's aim, method, sample, results and conclusions.</li><li>Be ready to compare the paired studies and to evaluate each against areas, perspectives and debates.</li><li>Component 03 options each have six named pieces of key research.</li></ul></div></div>`
},
priorities:{
AQA:`<div class="topics"><div class="t"><h3><span>1</span>Highest priority</h3><ul><li><b>Research methods</b>: 48 of the 96 marks on Paper 2, plus maths across all papers.</li><li><b>Issues and debates</b>: compulsory on Paper 3 and useful evaluation everywhere.</li><li><b>Approaches</b> and <b>Biopsychology</b>: compulsory on Paper 2.</li></ul></div><div class="t"><h3><span>2</span>Then</h3><ul><li>The four Paper 1 topics, each worth 24 marks.</li><li>Your three Paper 3 options only. Ask your teacher which ones you study.</li></ul></div><div class="t"><h3><span>3</span>Watch out</h3><p>Older revision guides still include content AQA removed in 2025, like biological rhythms and Schaffer's stages. Don't waste time on it.</p></div></div>`,
Edexcel:`<div class="topics"><div class="t"><h3><span>1</span>Highest priority</h3><ul><li><b>Clinical psychology</b>: 54 marks on Paper 2, including a 20-mark extended response.</li><li><b>Research methods and the four statistical tests</b>: Paper 3 and throughout.</li><li><b>Issues and debates</b>: 20 marks on Paper 1 and 32 on Paper 3.</li></ul></div><div class="t"><h3><span>2</span>Then</h3><ul><li>The four Paper 1 topics, each with its classic study and your chosen contemporary study.</li><li>Your Paper 2 option (criminological, child or health).</li><li><b>Review of studies</b>: be able to compare the classic studies.</li></ul></div><div class="t"><h3><span>3</span>Check</h3><p>Ask your teacher which contemporary study you studied for each topic. You only need one per topic.</p></div></div>`,
OCR:`<div class="topics"><div class="t"><h3><span>1</span>Highest priority</h3><ul><li><b>The 20 core studies</b>: the whole of Component 02 is built on them.</li><li><b>Research methods</b>: all of Component 01, including multiple choice and maths.</li><li><b>Issues in mental health</b>: compulsory section of Component 03.</li></ul></div><div class="t"><h3><span>2</span>Then</h3><ul><li><b>Areas, perspectives and debates</b>: apply them to every core study.</li><li>Your two Component 03 options only, with their six pieces of key research each.</li></ul></div><div class="t"><h3><span>3</span>Check</h3><p>If you start the course in September 2027 or later, you'll be on the new H569 specification, which has fewer studies. These notes cover H567.</p></div></div>`
},
notes:{
SI:`<p><b>Types of conformity:</b> <b>internalisation</b> (genuine public and private acceptance) and <b>compliance</b> (going along publicly but not privately). <b>Explanations</b> (Deutsch &amp; Gerard 1955): <b>normative social influence</b> (wanting to be liked) and <b>informational social influence</b> (wanting to be right, especially when unsure).</p>
<p><b>Asch (1951):</b> students judged line lengths alongside confederates giving wrong answers. Conformity on critical trials was about 37%; 75% conformed at least once. <b>Variables:</b> group size (rose up to 3 confederates, then levelled off), unanimity (one dissenter sharply reduced conformity), task difficulty (harder tasks increased conformity).</p>
<p><b>Obedience: Milgram (1963):</b> 40 men told to give increasing "shocks". 65% went to the maximum 450V; all went to 300V. <b>Situational variables:</b> proximity (teacher and learner in the same room 40%; forcing the hand onto a plate 30%), location (run-down office 47.5%), uniform (experimenter replaced by an ordinary member of the public 20%).</p>
<p><b>Explanations:</b> agentic state (vs autonomous state; agentic shift) and legitimacy of authority. <b>Dispositional explanation:</b> the authoritarian personality (Adorno et al. 1950; F-scale).</p>
<p><b>Resistance to social influence:</b> social support (a dissenter or disobedient peer) and locus of control (Rotter 1966: people with an internal locus resist more).</p>
<p><b>Minority influence:</b> consistency, commitment and flexibility. Moscovici et al. (1969): a consistent minority calling blue slides "green" produced 8.42% agreement vs 1.25% for an inconsistent minority.</p>`,
MEM:`<p><b>Multi-store model</b> (Atkinson &amp; Shiffrin 1968): sensory register → attention → short-term memory → rehearsal → long-term memory. <b>STM:</b> capacity about 7±2 items (Miller 1956), duration about 18–30 seconds without rehearsal (Peterson &amp; Peterson 1959), coding mainly acoustic (Baddeley 1966). <b>LTM:</b> very large capacity, potentially lifelong duration (Bahrick et al. 1975), coding mainly semantic. Evaluation: case studies such as HM support separate stores; KF suggests STM is not a single store; the model is oversimplified.</p>
<p><b>Working memory model</b> (Baddeley &amp; Hitch 1974): <b>central executive</b> (allocates attention), <b>phonological loop</b> (phonological store and articulatory process), <b>visuo-spatial sketchpad</b>, and <b>episodic buffer</b> (added 2000). Evidence: dual-task studies, KF. Limitation: the central executive is vaguely defined.</p>
<p><b>Forgetting:</b> <b>interference</b> – proactive (old learning disrupts new) and retroactive (new disrupts old); <b>retrieval failure</b> due to absence of cues – context-dependent (Godden &amp; Baddeley 1975, divers on land vs underwater) and state-dependent (Carter &amp; Cassaday 1998).</p>
<p><b>Eyewitness testimony:</b> <b>leading questions</b> – Loftus &amp; Palmer (1974): "smashed" produced higher speed estimates (40.5 mph) than "contacted" (31.8 mph). <b>Post-event discussion</b> – Gabbert et al. (2003): 71% reported details they had not seen. <b>Anxiety</b> – weapon focus (Johnson &amp; Scott 1976) vs Yuille &amp; Cutshall (1986), where real witnesses to a shooting were accurate. <b>Cognitive interview</b> (Fisher &amp; Geiselman 1992): report everything, reinstate the context, reverse the order, change perspective.</p>`,
ATT:`<p><b>Animal studies:</b> Lorenz (1935) – imprinting in goslings within a critical period. Harlow (1958) – rhesus monkeys preferred a soft cloth "mother" to a wire one that gave milk; deprived monkeys later had social difficulties.</p>
<p><b>Explanations of attachment:</b> <b>learning theory</b> (classical and operant conditioning; "cupboard love") – challenged by Harlow and by infants attaching to people who don't feed them. <b>Bowlby's monotropic theory</b>: monotropy, social releasers, a critical period, the internal working model.</p>
<p><b>Ainsworth's Strange Situation</b> (Ainsworth &amp; Bell 1970): measures proximity seeking, exploration and secure-base behaviour, stranger anxiety, separation anxiety and reunion behaviour. Types: <b>secure</b> (about two-thirds in the original US sample), <b>insecure-avoidant</b> and <b>insecure-resistant</b>.</p>
<p><b>Cultural variations:</b> van IJzendoorn &amp; Kroonenberg (1988) – a meta-analysis of 32 studies in 8 countries. Secure attachment was most common everywhere, and variation within countries was 1.5 times greater than variation between them. Criticism: the Strange Situation may be an imposed etic.</p>
<p><b>Bowlby's theory of maternal deprivation:</b> separation vs deprivation; the critical period; effects on development, including affectionless psychopathy (44 thieves study, 1944).</p>
<p><b>Institutionalisation:</b> effects such as disinhibited attachment and intellectual delay. The <b>English and Romanian Adoptees project</b> (Rutter et al.) found children adopted before 6 months generally recovered well; later adoptees were more likely to show lasting difficulties.</p>
<p><b>Influence of early attachment on later relationships:</b> the internal working model; Hazan &amp; Shaver (1987) linked attachment type to adult romantic relationships.</p>`,
CLN:`<p>AQA retitled this topic from "Psychopathology" in 2025.</p>
<p><b>Definitions in the field of mental health:</b> deviation from social and cultural norms; deviation from ideal mental health (Jahoda 1958); statistical infrequency; failure to function adequately (Rosenhan &amp; Seligman 1989). Each has strengths and limitations, e.g. cultural relativism, subjectivity, rare traits that are desirable.</p>
<table class="stack"><thead><tr><th>Disorder</th><th>Characteristics</th><th>Explanation</th><th>Treatment</th></tr></thead><tbody>
<tr><td>Phobias</td><td>Behavioural (panic, avoidance), emotional (anxiety, fear), cognitive (selective attention, irrational beliefs)</td><td><b>Behavioural:</b> two-process model – acquired through classical conditioning (Little Albert, Watson &amp; Rayner 1920), maintained by operant conditioning (avoidance is negatively reinforced)</td><td><b>Systematic desensitisation</b> (relaxation, anxiety hierarchy, gradual exposure); <b>flooding</b></td></tr>
<tr><td>Depression</td><td>Behavioural (activity levels, sleep, eating), emotional (low mood, anger), cognitive (negative thinking)</td><td><b>Cognitive:</b> Beck's negative triad; Ellis's ABC model</td><td><b>CBT</b>, including Ellis's rational emotive behaviour therapy</td></tr>
<tr><td>OCD</td><td>Behavioural (compulsions, avoidance), emotional (anxiety, distress), cognitive (obsessive thoughts, insight)</td><td><b>Biological:</b> genetic (candidate genes, polygenic) and neural (e.g. serotonin, decision-making systems)</td><td><b>Drug therapy</b>, e.g. SSRIs</td></tr></tbody></table>`,
APP:`<ul><li><b>Learning approaches:</b> the behaviourist approach (classical conditioning, Pavlov; operant conditioning, Skinner: reinforcement and punishment) and social learning theory (Bandura: imitation, identification, vicarious reinforcement, and mediational processes – attention, retention, motor reproduction, motivation; Bobo doll studies).</li>
<li><b>Cognitive approach:</b> studying internal mental processes by inference; schemas; the use of models (theoretical and computer models).</li>
<li><b>Biological approach:</b> genes, biological structures and neurochemistry; genotype and phenotype; evolution; <b>cognitive neuroscience</b> (now part of this approach on the updated spec).</li>
<li><b>Psychodynamic approach:</b> the unconscious; id, ego, superego; defence mechanisms (repression, denial, displacement); psychosexual stages.</li>
<li><b>Humanistic psychology:</b> free will, self-actualisation, Maslow's hierarchy of needs, the self, congruence, conditions of worth (Rogers).</li>
<li><b>Comparison of approaches:</b> nature–nurture, determinism–free will, reductionism–holism, idiographic–nomothetic, scientific status.</li></ul>`,
BIO:`<ul><li><b>Nervous system:</b> central and peripheral (somatic and autonomic). <b>Neurons:</b> sensory, relay, motor. <b>Synaptic transmission:</b> neurotransmitters, excitation and inhibition.</li>
<li><b>Endocrine system:</b> glands and hormones. <b>Fight or flight:</b> the role of adrenaline.</li>
<li><b>Localisation of function:</b> motor, somatosensory, visual and auditory centres; language centres (Broca's and Wernicke's areas).</li>
<li><b>Hemispheric lateralisation and split-brain research</b> (Sperry 1968).</li>
<li><b>Plasticity and functional recovery after trauma</b>, e.g. Maguire et al. (2000) London taxi drivers.</li>
<li><b>Ways of studying the brain:</b> fMRI, EEG, event-related potentials, post-mortem examinations.</li></ul>
<div class="tip"><b>Removed in 2025:</b> biological rhythms (circadian, infradian, ultradian, pacemakers and zeitgebers) are no longer on the AQA specification.</div>`,
RM:`<div class="bd" data-b="AQA"><p><b>AQA:</b> experimental method and types of experiment; observation; self-report; correlations; case studies; content analysis (including coding). Aims, hypotheses, sampling methods, pilot studies, experimental designs, variables, control (including control groups), demand characteristics, investigator effects, ethics, peer review, implications for the economy. Measuring reliability and validity. Features of science (empirical method, objectivity, replicability, falsifiability, paradigms). Data handling: quantitative and qualitative, primary and secondary, meta-analysis, descriptive statistics, graphs, distributions. Inferential testing: the sign test, choosing a test, probability and significance, Type I and Type II errors. Thematic analysis is no longer on the AQA specification.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel:</b> data types, sampling, designs, hypotheses, self-report, experiments, observation, and additional methods (twin and adoption studies, animal research, case studies, brain scanning, content analysis, meta-analysis), control issues, validity and reliability, thematic analysis, conventions of published research, and ethics for human and animal research. <b>Statistics:</b> Mann-Whitney U and Wilcoxon (differences), Spearman's rho (correlation), chi-squared (nominal data); significance levels p ≤ .10, .05, .01; one- and two-tailed tests; observed vs critical values; Type I and II errors; levels of measurement.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR Component 01:</b> self-report, experiment, observation, correlation and case study methods; planning, conducting and analysing research; descriptive and inferential statistics; ethics. The paper opens with 20 multiple-choice questions, then asks you to design research around a novel source and analyse data. At least 30 marks test maths.</p></div>
<ul><li><b>Type I error:</b> a false positive (rejecting a true null hypothesis). <b>Type II error:</b> a false negative.</li><li><b>Ecological validity:</b> how far findings generalise to real life. <b>Reliability:</b> consistency (test–retest, inter-observer).</li><li><b>Designs:</b> independent groups (participant variables), repeated measures (order effects; counterbalancing), matched pairs.</li></ul>`,
ID:`<div class="bd" data-b="AQA"><p><b>AQA:</b> gender and culture in psychology (universality, bias, androcentrism, ethnocentrism, cultural relativism, etic and emic approaches); free will and determinism; the nature–nurture debate (including the interactionist approach); holism and reductionism; idiographic and nomothetic approaches; ethical implications of research studies and theory, including social sensitivity in psychological research.</p></div>
<div class="bd" data-b="Edexcel"><p><b>Edexcel:</b> ethical issues (human and animal research), practical issues in design, reductionism, comparing explanations, psychology as a science, cultural and gender issues, nature–nurture, how understanding has developed over time, issues of social control, the use of psychology in society, and socially sensitive research.</p></div>
<div class="bd" data-b="OCR"><p><b>OCR Component 02 Section B:</b> <b>areas</b> (social, cognitive, developmental, biological, individual differences), <b>perspectives</b> (behaviourist, psychodynamic) and <b>debates</b> (nature/nurture, free will/determinism, reductionism/holism, individual/situational explanations, usefulness of research, ethical considerations, conducting socially sensitive research, psychology as a science).</p></div>
<div class="tip"><b>Use this everywhere:</b> a debate applied to a specific study or theory is one of the strongest evaluation points you can make.</div>`,
REL:`<ul><li><b>Factors affecting attraction:</b> self-disclosure; physical attractiveness, including the matching hypothesis; filter theory (social demography, similarity in attitudes, complementarity).</li>
<li><b>Theories of romantic relationships:</b> social exchange theory; equity theory; Rusbult's investment model (satisfaction, comparison with alternatives, investment); Duck's phase model of relationship breakdown.</li>
<li><b>Online relationships</b>, including the use of deception.</li>
<li><b>Parasocial relationships:</b> levels of parasocial relationships, the absorption–addiction model, the attachment theory explanation.</li></ul>
<div class="tip"><b>Removed in 2025:</b> evolutionary explanations for partner preferences.</div>`,
GEN:`<ul><li><b>Sex and gender</b>, including gender identities (binary, non-binary, gender fluid).</li>
<li><b>The role of chromosomes and hormones</b> (e.g. testosterone, oestrogen, oxytocin).</li>
<li><b>Diversity in sex development:</b> Klinefelter's syndrome, Turner's syndrome and androgen insensitivity syndrome.</li>
<li><b>Biological explanations</b> of gender development.</li>
<li><b>Cognitive explanations:</b> Kohlberg's theory (gender identity, stability, constancy) and Martin and Halverson's gender schema theory.</li>
<li><b>Social learning theory</b> as applied to gender development; the influence of culture and media.</li>
<li><b>Gender incongruence:</b> biological and social explanations.</li></ul>
<div class="tip"><b>Changed in 2025:</b> AQA rewrote this topic. The Freudian explanation and androgyny are no longer listed. Use the updated terms, e.g. "gender incongruence" and "diversity in sex development".</div>`,
COG:`<ul><li><b>Piaget's theory:</b> schemas, assimilation, accommodation, equilibration; stages of intellectual development (sensorimotor, pre-operational, concrete operational, formal operational), including object permanence, conservation, egocentrism and class inclusion.</li>
<li><b>Vygotsky's theory:</b> the zone of proximal development and scaffolding.</li>
<li><b>Baillargeon's explanation of early infant abilities:</b> knowledge of the physical world; violation of expectation research.</li>
<li><b>Development of social cognition:</b> Selman's levels of perspective-taking; theory of mind; the role of the mirror neuron system.</li></ul>`,
SCZ:`<ul><li><b>Diagnosis:</b> positive symptoms (e.g. hallucinations, delusions) and negative symptoms (e.g. speech poverty, avolition); issues in diagnosis, such as co-morbidity, symptom overlap, and culture and gender bias.</li>
<li><b>Biological explanations:</b> genetics (family and twin studies; Gottesman 1991), the dopamine hypothesis, neural correlates.</li>
<li><b>Psychological explanations:</b> family dysfunction (e.g. double-bind theory, expressed emotion) and cognitive explanations (dysfunctional thought processing).</li>
<li><b>Drug therapy:</b> typical and atypical antipsychotics.</li>
<li><b>Psychological therapies:</b> cognitive behaviour therapy and family therapy.</li>
<li><b>The interactionist approach:</b> the diathesis–stress model.</li></ul>
<div class="tip"><b>Removed in 2025:</b> classification, reliability and validity as separate content, and token economies.</div>`,
EAT:`<ul><li><b>Explanations for food preferences:</b> the evolutionary explanation (including neophobia and taste aversion) and the role of learning.</li>
<li><b>Neural and hormonal mechanisms</b> in controlling eating behaviour (e.g. the hypothalamus, ghrelin, leptin).</li>
<li><b>Explanations for anorexia nervosa:</b> biological (genetic and neural) and psychological (family systems theory, social learning theory, cognitive theory).</li>
<li><b>Explanations for obesity:</b> biological (genetic and neural) and psychological (e.g. restraint theory, disinhibition, the boundary model).</li></ul>
<div class="tip"><b>Removed in 2025:</b> explanations for the success and failure of dieting. If any of this topic feels personal, talk to someone you trust.</div>`,
STR:`<ul><li><b>The physiology of stress:</b> the general adaptation syndrome, the hypothalamic–pituitary–adrenal system, the sympathomedullary pathway, the role of cortisol.</li>
<li><b>The role of stress in illness:</b> immunosuppression and cardiovascular disorders.</li>
<li><b>Sources of stress:</b> life changes, daily hassles, workplace stress (workload and control).</li>
<li><b>Measuring stress:</b> self-report scales (e.g. the Social Readjustment Rating Scale, the Hassles and Uplifts Scale) and physiological measures (e.g. skin conductance).</li>
<li><b>Individual differences:</b> Type A and Type B personality, hardiness.</li>
<li><b>Managing and coping with stress:</b> drug therapy, stress inoculation therapy, biofeedback; gender differences in coping; social support.</li></ul>`,
AGG:`<ul><li><b>Neural and hormonal mechanisms:</b> the limbic system, serotonin, testosterone.</li>
<li><b>Genetic factors:</b> twin and adoption studies; the MAOA gene.</li>
<li><b>The ethological explanation:</b> innate releasing mechanisms and fixed action patterns.</li>
<li><b>Evolutionary explanations</b> of human aggression.</li>
<li><b>Social psychological explanations:</b> the frustration–aggression hypothesis, social learning theory, de-individuation.</li>
<li><b>Institutional aggression in prisons:</b> dispositional (importation) and situational (deprivation) explanations.</li>
<li><b>Media influences:</b> films, television, computer games; desensitisation, disinhibition, cognitive priming.</li></ul>`,
FOR:`<ul><li><b>Defining and measuring crime:</b> official statistics, victim surveys, offender surveys.</li>
<li><b>Offender profiling:</b> the <b>typology</b> approach (organised and disorganised types) and the <b>data-driven</b> approach (investigative psychology; geographical profiling).</li>
<li><b>Biological explanations:</b> genetic and neural explanations.</li>
<li><b>Psychological explanations:</b> Eysenck's theory of the criminal personality; cognitive explanations (level of moral reasoning, cognitive distortions such as hostile attribution bias and minimalisation); differential association theory.</li>
<li><b>Dealing with offending behaviour:</b> custodial sentencing, behaviour modification in custody, anger management, restorative justice.</li></ul>
<div class="tip"><b>Changed in 2025:</b> "top-down" and "bottom-up" profiling are now called the typology and data-driven approaches. Lombroso's atavistic form, psychodynamic explanations and recidivism were removed.</div>`,
ADD:`<ul><li><b>Describing addiction:</b> physical and psychological dependence, tolerance, withdrawal syndrome.</li>
<li><b>Risk factors:</b> genetic vulnerability, personality, social influences (including stress, family and peers).</li>
<li><b>Explanations for nicotine addiction:</b> brain neurochemistry (including dopamine) and learning theory (including cue reactivity).</li>
<li><b>Explanations for gambling addiction:</b> learning theory (partial and variable reinforcement) and cognitive theory (cognitive bias).</li>
<li><b>Reducing addiction:</b> drug therapy; behavioural interventions (aversion therapy, covert sensitisation); cognitive behaviour therapy.</li>
<li><b>Applying behaviour change theory:</b> Prochaska's six-stage model.</li></ul>
<div class="tip"><b>Removed in 2025:</b> the theory of planned behaviour.</div>`,
SOC:`<p><b>Content:</b> obedience (including Milgram's variations), prejudice (e.g. social identity theory, realistic conflict theory), and individual, situational and cultural factors affecting obedience and prejudice. Methods: questionnaires and interviews.</p>
<p><b>Classic study: Sherif et al. – Robbers Cave.</b> Boys at a summer camp were split into two groups; competition produced hostility, and superordinate goals later reduced it. Supports realistic conflict theory.</p>
<p><b>Contemporary study (one of):</b> Burger (2009), a partial replication of Milgram; Reicher &amp; Haslam (2006), the BBC prison study; Cohrs et al. (2012), personality and prejudice.</p>
<p><b>Key question examples:</b> how can we reduce prejudice in crowds or riots? How can social psychology explain heroism?</p>`,
CGN:`<p><b>Content:</b> the working memory model, the multi-store model, types of long-term memory (episodic, semantic, procedural), reconstructive memory (Bartlett), the case of HM, experiments.</p>
<p><b>Classic study: Baddeley (1966b)</b> – acoustic and semantic similarity in short- and long-term memory.</p>
<p><b>Contemporary study (one of):</b> Schmolck et al. (2002); Steyvers &amp; Hemmer (2012); Sebastián &amp; Hernández-Gil (2012).</p>
<p><b>Key question examples:</b> memory and dementia; working memory and dyslexia.</p>`,
BPS:`<p><b>Content:</b> the central nervous system and neurotransmitters, the effects of recreational drugs, brain structure and aggression, evolution and natural selection, hormones; the psychodynamic explanation of aggression as a comparison. Methods: correlations, brain scanning, twin and adoption studies.</p>
<p><b>Classic study: Raine et al. (1997)</b> – PET scans of murderers pleading not guilty by reason of insanity showed differences in brain activity (e.g. reduced prefrontal activity) compared with controls.</p>
<p><b>Contemporary study (one of):</b> Li et al. (2013); Brendgen et al. (2005); Van den Oever et al. (2008).</p>
<p><b>Key question examples:</b> using drug therapy to treat addiction; implications if aggression is mainly due to nature.</p>`,
LRN:`<p><b>Content:</b> classical conditioning, operant conditioning, social learning theory (including Bandura's Bobo doll studies), the acquisition and treatment of phobias. Methods: observation; the chi-squared test.</p>
<p><b>Classic study: Watson &amp; Rayner (1920)</b> – Little Albert was conditioned to fear a white rat by pairing it with a loud noise; the fear generalised to similar objects.</p>
<p><b>Contemporary study (one of):</b> Becker et al. (2002); Bastian et al. (2011); Capafóns et al. (1998).</p>
<p><b>Key question examples:</b> can role models influence eating behaviour? Treating fear of flying.</p>`,
CLIN:`<p><b>Content:</b> defining and diagnosing mental disorder; DSM and ICD; reliability and validity of diagnosis; <b>schizophrenia</b> and <b>one other disorder</b> (depression, anorexia nervosa or OCD), each with explanations and two treatments; case studies and interviews as methods.</p>
<p><b>Classic study: Rosenhan (1973)</b> – "On being sane in insane places": pseudo-patients were admitted to psychiatric hospitals after reporting hearing voices, and staff did not detect that they were sane.</p>
<p><b>Contemporary studies:</b> Carlsson et al. (2000) for schizophrenia, plus one study for your other disorder (your teacher will choose from the specification list).</p>
<p><b>Key question examples:</b> how do societies define mental disorder? Mental health in the workplace.</p>`,
CRIM:`<p><b>Content:</b> explanations of crime and anti-social behaviour, the cognitive interview, eyewitness testimony, jury decision-making, two treatments for offenders.</p>
<p><b>Classic study: Loftus &amp; Palmer (1974)</b> – verb wording ("smashed" vs "contacted") affected speed estimates and false memories of broken glass.</p>
<p><b>Contemporary study (one of):</b> Bradbury &amp; Williams (2013); Valentine &amp; Mesout (2009); Howells et al. (2005).</p>
<p><b>Key question examples:</b> is eyewitness testimony too unreliable to use? Should jury bias lead to juries being abolished?</p>`,
CHD:`<p><b>Content:</b> attachment (Bowlby, Ainsworth's Strange Situation), deprivation and privation, day care, cross-cultural research, autism, meta-analysis as a method.</p>
<p><b>Classic study: van IJzendoorn &amp; Kroonenberg (1988)</b> – a meta-analysis of Strange Situation studies across cultures.</p>
<p><b>Contemporary study (one of):</b> Cassibba et al. (2013); Gagnon-Oosterwaal et al. (2012); Li et al. (2013).</p>
<p><b>Key question examples:</b> what should parents consider when choosing day care? Is international adoption good for a child?</p>`,
HLT:`<p><b>Content:</b> addiction and dependency; biological and learning explanations for alcohol, heroin and nicotine addiction; treatments (including aversion therapy); anti-drug campaigns.</p>
<p><b>Classic study: Olds &amp; Milner (1954)</b> – rats pressed a lever for electrical stimulation of areas of the brain, identifying "reward" areas.</p>
<p><b>Contemporary study (one of):</b> Mundt et al. (2012); Dixit et al. (2012); Pengpid et al. (2012).</p>
<p><b>Key question examples:</b> how can people be encouraged to stop smoking? Government intervention vs freedom of choice.</p>`,
REV:`<p><b>Review of studies (Paper 3 Section B):</b> draw on and compare the classic studies from Topics 1–5 (Sherif, Baddeley, Raine, Watson &amp; Rayner, Rosenhan), evaluate them using issues and debates, and apply these skills to unseen material.</p>
<ul><li>Compare methods, samples, ethics, validity and reliability across classic studies.</li><li>Link each to issues and debates, e.g. Raine to nature–nurture and reductionism; Rosenhan to social control and the medical model.</li></ul>`,
CSS:`<table class="stack"><thead><tr><th>Key theme</th><th>Classic</th><th>Contemporary</th></tr></thead><tbody>
<tr><td>Responses to people in authority</td><td>Milgram (1963) – obedience</td><td>Bocchiaro et al. (2012) – disobedience and whistle-blowing</td></tr>
<tr><td>Responses to people in need</td><td>Piliavin et al. (1969) – Subway Samaritan</td><td>Levine et al. (2001) – cross-cultural altruism</td></tr></tbody></table>
<p>For each study know the aim, method, sample, procedure, results and conclusions, and evaluate it on validity, reliability, ethics, sampling, generalisability and the debates.</p>`,
CSC:`<table class="stack"><thead><tr><th>Key theme</th><th>Classic</th><th>Contemporary</th></tr></thead><tbody>
<tr><td>Memory</td><td>Loftus &amp; Palmer (1974) – eyewitness testimony</td><td>Grant et al. (1998) – context-dependent memory</td></tr>
<tr><td>Attention</td><td>Moray (1959) – auditory attention</td><td>Simons &amp; Chabris (1999) – visual inattention</td></tr></tbody></table>`,
CSD:`<table class="stack"><thead><tr><th>Key theme</th><th>Classic</th><th>Contemporary</th></tr></thead><tbody>
<tr><td>External influences on children's behaviour</td><td>Bandura et al. (1961) – transmission of aggression</td><td>Chaney et al. (2004) – Funhaler study</td></tr>
<tr><td>Moral development</td><td>Kohlberg (1968) – stages of moral development</td><td>Lee et al. (1997) – evaluations of lying and truth-telling</td></tr></tbody></table>`,
CSB:`<table class="stack"><thead><tr><th>Key theme</th><th>Classic</th><th>Contemporary</th></tr></thead><tbody>
<tr><td>Regions of the brain</td><td>Sperry (1968) – split-brain study</td><td>Casey et al. (2011) – neural correlates of delay of gratification</td></tr>
<tr><td>Brain plasticity</td><td>Blakemore &amp; Cooper (1970) – impact of early visual experience</td><td>Maguire et al. (2000) – taxi drivers</td></tr></tbody></table>`,
CSI:`<table class="stack"><thead><tr><th>Key theme</th><th>Classic</th><th>Contemporary</th></tr></thead><tbody>
<tr><td>Understanding disorders</td><td>Freud (1909) – Little Hans</td><td>Baron-Cohen et al. (1997) – autism in adults</td></tr>
<tr><td>Measuring differences</td><td>Gould (1982) – bias in IQ testing</td><td>Hancock et al. (2011) – language of psychopaths</td></tr></tbody></table>`,
MH:`<p><b>Section A of Component 03 (compulsory).</b> Key research:</p>
<ul><li><b>The historical context of mental health:</b> Rosenhan (1973), "On being sane in insane places".</li>
<li><b>The medical model:</b> Gottesman et al. (2010), disorders in offspring with two psychiatrically ill parents.</li>
<li><b>Alternatives to the medical model:</b> Szasz (2011), "The myth of mental illness: 50 years later".</li></ul>
<p>Be ready to define abnormality, discuss how disorders are categorised, explain biological and alternative explanations, and evaluate them using debates such as nature–nurture and reductionism.</p>`,
OCH:`<table class="stack"><thead><tr><th>Topic</th><th>Key research</th></tr></thead><tbody>
<tr><td>Intelligence</td><td>Van Leeuwen et al. (2008) – twin-family study of general IQ</td></tr>
<tr><td>Pre-adult brain development</td><td>Barkley-Levenson &amp; Galván (2014) – expected value in the adolescent brain</td></tr>
<tr><td>Perceptual development</td><td>Gibson &amp; Walk (1960) – the visual cliff</td></tr>
<tr><td>Cognitive development and education</td><td>Wood et al. (1976) – the role of tutoring in problem-solving</td></tr>
<tr><td>Development of attachment</td><td>Ainsworth &amp; Bell (1970) – the Strange Situation</td></tr>
<tr><td>Impact of advertising on children</td><td>Johnson &amp; Young (2002) – gendered voices in children's advertising</td></tr></tbody></table>`,
CRP:`<table class="stack"><thead><tr><th>Topic</th><th>Key research</th></tr></thead><tbody>
<tr><td>What makes a criminal?</td><td>Raine et al. (1997) – brain abnormalities in murderers (PET)</td></tr>
<tr><td>Collection and processing of forensic evidence</td><td>Hall &amp; Player (2008) – emotional context and fingerprint analysis</td></tr>
<tr><td>Collection of evidence</td><td>Memon &amp; Higham (1999) – review of the cognitive interview</td></tr>
<tr><td>Psychology and the courtroom</td><td>Dixon et al. (2002) – accent and context in perceptions of guilt</td></tr>
<tr><td>Crime prevention</td><td>Wilson &amp; Kelling (1982) – broken windows</td></tr>
<tr><td>Effect of imprisonment</td><td>Haney et al. (1973) – simulated prison study</td></tr></tbody></table>`,
ENV:`<table class="stack"><thead><tr><th>Topic</th><th>Key research</th></tr></thead><tbody>
<tr><td>Stressors in the environment</td><td>Black &amp; Black (2007) – aircraft noise and stress</td></tr>
<tr><td>Biological rhythms</td><td>Czeisler et al. (1982) – rotating shift-work schedules</td></tr>
<tr><td>Recycling and conservation</td><td>Lord (1994) – motivating recycling behaviour</td></tr>
<tr><td>Ergonomics and human factors</td><td>Drews &amp; Doig (2014) – a configural vital-signs display for ICU nurses</td></tr>
<tr><td>Psychological effects of the built environment</td><td>Ulrich (1984) – a view through a window and recovery from surgery</td></tr>
<tr><td>Territory and personal space</td><td>Wells (2000) – office clutter or meaningful personal displays</td></tr></tbody></table>`,
SPX:`<table class="stack"><thead><tr><th>Topic</th><th>Key research</th></tr></thead><tbody>
<tr><td>Arousal and anxiety</td><td>Fazey &amp; Hardy (1988) – the inverted-U hypothesis</td></tr>
<tr><td>Exercise and mental health</td><td>Lewis et al. (2014) – mood after social dance in Parkinson's disease</td></tr>
<tr><td>Motivation</td><td>Munroe-Chandler et al. (2008) – imagery and self-confidence in youth soccer players</td></tr>
<tr><td>Personality</td><td>Kroll &amp; Crenshaw (1970) – personality profiles of four athletic groups</td></tr>
<tr><td>Performing with others</td><td>Smith et al. (1979) – coach effectiveness training</td></tr>
<tr><td>Audience effects</td><td>Zajonc et al. (1969) – social enhancement and impairment in cockroaches</td></tr></tbody></table>`
},
bank:[
['SI',4,'Explain the difference between normative and informational social influence.',['NSI: conforming to be liked/accepted','Linked to compliance: public not private change','ISI: conforming because you believe others are right','Linked to internalisation, ambiguous situations']],
['SI',6,'Outline and evaluate the agentic state explanation of obedience.',['Agentic state: acting on behalf of authority, not responsible','Autonomous state; agentic shift','Support: Milgram participants who said the experimenter was responsible','Limitation: does not explain why some disobey','Alternative: legitimacy of authority / authoritarian personality']],
['SI',16,'Discuss research into situational variables affecting obedience.',['Proximity: same room 40%, touch 30%','Location: run-down office 47.5%','Uniform: ordinary person 20%','Supports situational explanation','Lab tasks lack realism / demand characteristics','Ethical issues: deception, harm','Cross-cultural replications vary','Ignores dispositional factors']],
['SI',4,'Explain how consistency and commitment can lead to minority influence.',['Consistency over time and between members','Makes majority rethink','Commitment shows confidence (augmentation principle)','Leads to deeper processing / internalisation']],
['MEM',3,'Outline the capacity and duration of short-term memory.',['Capacity about 7±2 (Miller)','Duration about 18–30 seconds without rehearsal','Peterson & Peterson trigrams']],
['MEM',6,'Explain how the cognitive interview could improve eyewitness accuracy.',['Report everything','Reinstate the context','Reverse the order','Change perspective','Each linked to a memory process (cues, schema)','Evaluation: time-consuming / more incorrect info']],
['MEM',16,'Discuss the working memory model.',['Central executive','Phonological loop: store + articulatory process','Visuo-spatial sketchpad','Episodic buffer','Support: KF, dual-task studies','Central executive vague','Lab tasks low ecological validity']],
['MEM',4,'Distinguish between proactive and retroactive interference.',['Proactive: old disrupts new','Example','Retroactive: new disrupts old','Example']],
['ATT',16,'Discuss Bowlby’s monotropic theory of attachment.',['Monotropy','Critical period','Social releasers','Internal working model','Support: Lorenz, Hazan & Shaver','Many infants form multiple attachments','Socially sensitive implications for mothers','Temperament hypothesis alternative']],
['ATT',6,'Outline findings of research into cultural variations in attachment.',['van IJzendoorn & Kroonenberg meta-analysis','32 studies, 8 countries','Secure most common everywhere','Variation within cultures 1.5x between','Imposed etic criticism']],
['ATT',4,'Outline what the English and Romanian Adoptees project found.',['Children adopted from Romanian institutions','Adopted before 6 months generally recovered','Later adoptees more likely to show disinhibited attachment','Lower IQ / lasting difficulties']],
['CLN',4,'Outline the two-process model of phobias.',['Acquisition by classical conditioning','Neutral stimulus paired with fear (Little Albert)','Maintenance by operant conditioning','Avoidance negatively reinforced']],
['CLN',16,'Discuss the cognitive approach to treating depression.',['CBT: identify irrational thoughts','Challenge/dispute them','Ellis REBT disputing','Behavioural activation/homework','Evidence of effectiveness comparable to drugs','Needs motivation','Ignores circumstances','Cost/time']],
['APP',4,'Outline two mediational processes in social learning theory.',['Attention','Retention','Motor reproduction','Motivation']],
['APP',8,'Evaluate the humanistic approach.',['Free will, positive view','Applications: counselling/client-centred therapy','Untestable concepts','Culture bias (individualist)','Limited empirical evidence']],
['BIO',4,'Explain the process of synaptic transmission.',['Action potential reaches presynaptic terminal','Vesicles release neurotransmitter','Diffuses across synapse to receptors','Excitatory or inhibitory effect']],
['BIO',8,'Outline and evaluate split-brain research.',['Sperry 1968','Information to one hemisphere only','Left: language; right: visual-spatial','Small, unusual sample','Lab tasks','Supports lateralisation']],
['RM',2,'Explain what is meant by a Type I error.',['Rejecting a true null hypothesis','False positive / more likely with lenient p level']],
['RM',3,'Explain one strength and one limitation of a repeated measures design.',['No participant variables','Fewer participants','Order effects – counterbalancing']],
['RM',4,'Explain how a researcher could measure inter-observer reliability.',['Two observers record independently','Same behavioural categories','Compare/correlate tallies','About 0.8+ agreement shows reliability']],
['ID',16,'Discuss the nature–nurture debate in psychology.',['Nature: genetic influences','Nurture: environment/learning','Twin studies/heritability','Interactionist approach','Diathesis–stress','Epigenetics','Difficult to separate','Implications: determinism, social sensitivity']],
['ID',4,'Explain what is meant by alpha bias and beta bias.',['Alpha: exaggerates differences','Example','Beta: minimises differences','Example'],['AQA']],
['REL',16,'Discuss Rusbult’s investment model.',['Satisfaction','Comparison with alternatives','Investment size','Commitment predicts stability','Explains staying in abusive relationships','Meta-analysis support (Le & Agnew)','Self-report data','Correlational']],
['GEN',8,'Outline and evaluate Kohlberg’s theory of gender development.',['Gender identity','Gender stability','Gender constancy','Supporting evidence','Gender-typed behaviour before constancy','Methodological issues']],
['SCZ',16,'Discuss the dopamine hypothesis as an explanation of schizophrenia.',['Hyperdopaminergia (subcortex)','Hypodopaminergia (prefrontal cortex)','Support: drug effects, antipsychotics','Brain scanning evidence','Other neurotransmitters (glutamate)','Cause or effect','Reductionist']],
['STR',8,'Outline and evaluate hardiness as an individual difference in stress.',['Commitment','Challenge','Control','Supporting research','Overlap with neuroticism','Correlational']],
['AGG',16,'Discuss the frustration–aggression hypothesis.',['Frustration leads to aggression','Displacement, catharsis','Berkowitz: aggressive cues','Supporting evidence','Catharsis not supported','Not all frustration leads to aggression']],
['FOR',8,'Outline and evaluate the typology approach to offender profiling.',['Organised vs disorganised','Stages of profile construction','Based on interviews with murderers','Small sample','Only suits some crimes','Research questions the distinction']],
['ADD',8,'Explain how learning theory accounts for gambling addiction.',['Variable ratio reinforcement','Resistant to extinction','Near misses','Vicarious reinforcement','Ignores cognitive factors']],
['COG',8,'Outline and evaluate Piaget’s concept of egocentrism.',['Pre-operational stage','Three mountains task','Hughes policeman doll','Task meaningfulness','Underestimates children']],
['SOC',8,'Describe the procedure and findings of Sherif et al.’s Robbers Cave study.',['Boys at a summer camp','Two groups formed separately','Competition stage produced hostility','Superordinate goals reduced conflict','Supports realistic conflict theory']],
['SOC',16,'Evaluate social identity theory as an explanation of prejudice.',['Social categorisation, identification, comparison','In-group favouritism','Minimal group studies (Tajfel)','Explains prejudice without competition','Reductionist / ignores individual differences','Comparison with realistic conflict theory','Judgement']],
['CGN',12,'Evaluate the multi-store model of memory.',['Separate stores, rehearsal','HM case study support','Baddeley coding evidence','Oversimplified STM/LTM','Rehearsal not always needed','Judgement']],
['BPS',12,'Evaluate Raine et al.’s (1997) study.',['PET scans','Murderers pleading NGRI','Reduced prefrontal activity','Matched controls','Not cause-and-effect','Small specific sample','Ethical/social implications']],
['LRN',8,'Explain how systematic desensitisation treats phobias.',['Counter-conditioning','Relaxation training','Anxiety hierarchy','Gradual exposure','Reciprocal inhibition']],
['CLIN',20,'Evaluate the reliability and validity of diagnosing mental disorders, referring to schizophrenia.',['DSM/ICD','Inter-rater reliability issues','Rosenhan (1973)','Symptom overlap/co-morbidity','Culture and gender bias','Improvements in classification','Judgement']],
['CRIM',12,'Assess how far eyewitness testimony can be trusted.',['Loftus & Palmer leading questions','Post-event information','Anxiety and weapon focus','Real-world studies with accurate witnesses','Cognitive interview improves accuracy','Judgement']],
['CHD',12,'Evaluate the effects of day care on children’s development.',['Social development benefits','Aggression findings','Quality of care matters','Correlational research','Cultural differences','Judgement']],
['HLT',12,'Evaluate aversion therapy as a treatment for addiction.',['Classical conditioning','Drug paired with unpleasant effect','Short-term success','Relapse','Ethical issues','Comparison with other treatments']],
['CSS',10,'Compare Milgram (1963) and Bocchiaro et al. (2012).',['Both: responses to authority','Milgram: obedience lab study','Bocchiaro: disobedience/whistle-blowing','Methods and samples compared','Ethical comparison','What each shows about situation vs individual']],
['CSC',6,'Outline the method and findings of Grant et al. (1998).',['Context-dependent memory','Studied article in silent or noisy condition','Tested in matching or mismatching condition','Recall better when contexts matched']],
['CSD',10,'Evaluate Bandura et al. (1961) in terms of ethics and validity.',['Controlled lab experiment','Children exposed to aggressive model','Ethical concerns: distress, learned aggression','Low ecological validity','Standardised procedure / reliability','Usefulness']],
['CSB',6,'Outline the findings of Maguire et al. (2000).',['Taxi drivers had larger posterior hippocampi','Smaller anterior hippocampi','Correlated with years of experience','Evidence of plasticity']],
['CSI',10,'Discuss the usefulness of Freud’s (1909) Little Hans study.',['Case study depth','Supports Oedipus complex claim','Single child, father as data source','Subjective interpretation','Alternative explanation (classical conditioning)','Usefulness for psychoanalysis']],
['MH',10,'Discuss the medical model of mental illness.',['Biological causes (genes, neurochemistry)','Gottesman et al. (2010) evidence','Drug treatments','Reductionist','Alternatives: Szasz','Labelling/social control']],
['OCH',6,'Outline the visual cliff study (Gibson & Walk 1960).',['Infants crawled on a glass surface','Apparent drop','Most refused to cross','Depth perception may be innate/early']],
['CRP',6,'Outline the broken windows theory (Wilson & Kelling 1982).',['Visible disorder signals no one cares','Encourages more crime','Fixing minor disorder prevents escalation','Applications to policing']],
['ENV',6,'Outline Ulrich’s (1984) study.',['Surgery patients','Window view of trees vs brick wall','Tree view: shorter stays, fewer painkillers','Built environment affects recovery']],
['SPX',6,'Explain the inverted-U hypothesis.',['Performance increases with arousal','Up to an optimum','Beyond it performance drops','Fazey & Hardy']]
],
mcq:[
['SI','In Milgram’s original study, what percentage went to 450V?',['35%','50%','65%','100%'],2],
['SI','Conforming publicly but not privately is called…',['Internalisation','Compliance','Informational influence','Minority influence'],1],
['SI','Moscovici’s blue–green slides study investigated…',['Obedience','Minority influence','Social roles','Locus of control'],1],
['MEM','Who found STM duration of about 18 seconds?',['Miller','Bahrick','Peterson & Peterson','Baddeley'],2],
['MEM','The episodic buffer was added to the working memory model in…',['1968','1974','2000','2012'],2],
['MEM','Better recall in the same environment as learning shows…',['State-dependent forgetting','Context-dependent forgetting','Proactive interference','Retroactive interference'],1],
['ATT','Harlow’s monkeys preferred…',['The wire mother with milk','The cloth mother','Their peers','No mother'],1],
['ATT','The English and Romanian Adoptees project was led by…',['Rutter','Bowlby','Ainsworth','Lorenz'],0],
['CLN','Jahoda’s criteria define…',['Statistical infrequency','Ideal mental health','Social norms','Failure to function'],1],
['CLN','SSRIs work by…',['Blocking dopamine','Increasing serotonin availability','Reducing adrenaline','Increasing GABA'],1],
['APP','Learning by seeing someone else rewarded is…',['Negative reinforcement','Vicarious reinforcement','Punishment','Classical conditioning'],1],
['BIO','Which area is responsible for speech production?',['Wernicke’s area','Broca’s area','Motor cortex','Occipital lobe'],1],
['BIO','Which method has the best temporal resolution?',['fMRI','EEG','Post-mortem','PET'],1],
['RM','A false negative is a…',['Type I error','Type II error','Demand characteristic','Investigator effect'],1],
['RM','The usual significance level in psychology is…',['p ≤ 0.01','p ≤ 0.05','p ≤ 0.10','p ≤ 0.5'],1],
['RM','Selecting every 10th person on a list is…',['Random sampling','Stratified sampling','Systematic sampling','Opportunity sampling'],2],
['RM','Which test is for a correlation with ordinal data?',['Chi-squared','Mann-Whitney U','Spearman’s rho','Wilcoxon'],2],
['RM','Which test is for a difference with nominal data?',['Chi-squared','Spearman’s rho','Wilcoxon','Pearson’s r'],0],
['ID','Exaggerating differences between men and women is…',['Beta bias','Alpha bias','Androcentrism','Ethnocentrism'],1,['AQA']],
['SCZ','Concordance for schizophrenia in identical twins (Gottesman) was about…',['17%','33%','48%','90%'],2],
['FOR','The AQA term for "bottom-up" profiling is…',['Typology approach','Data-driven approach','Top-down approach','Atavistic approach'],1],
['GEN','Which is NOT listed under diversity in sex development on the AQA spec?',['Klinefelter’s syndrome','Turner’s syndrome','Androgen insensitivity syndrome','Down’s syndrome'],3],
['SOC','The Edexcel classic study for social psychology is…',['Milgram (1963)','Sherif et al. (Robbers Cave)','Asch (1951)','Zimbardo (1973)'],1],
['CGN','The Edexcel classic study for cognitive psychology is…',['Baddeley (1966b)','Loftus & Palmer (1974)','Bartlett (1932)','Peterson & Peterson (1959)'],0],
['BPS','The Edexcel classic study for biological psychology is…',['Sperry (1968)','Raine et al. (1997)','Maguire et al. (2000)','Olds & Milner (1954)'],1],
['LRN','The Edexcel classic study for learning theories is…',['Bandura (1961)','Watson & Rayner (1920)','Skinner (1948)','Pavlov (1927)'],1],
['CLIN','The Edexcel classic study for clinical psychology is…',['Rosenhan (1973)','Carlsson et al. (2000)','Gottesman (1991)','Beck (1967)'],0],
['HLT','Olds & Milner (1954) studied…',['Memory in rats','Reward areas of the brain','Smoking cessation','Alcohol dependence'],1],
['CSS','Which study is paired with Piliavin et al. (1969) in OCR?',['Bocchiaro et al. (2012)','Levine et al. (2001)','Grant et al. (1998)','Chaney et al. (2004)'],1],
['CSC','Simons & Chabris (1999) studied…',['Auditory attention','Visual inattention','Context-dependent memory','Eyewitness memory'],1],
['CSD','The Funhaler study was by…',['Bandura et al.','Chaney et al.','Lee et al.','Kohlberg'],1],
['CSB','Casey et al. (2011) studied…',['Split brains','Taxi drivers','Delay of gratification','Kittens’ visual experience'],2],
['CSI','Hancock et al. (2011) studied…',['IQ testing bias','Language of psychopaths','Autism in adults','Little Hans'],1],
['MH','Szasz (2011) is key research for…',['The medical model','Alternatives to the medical model','Historical context','Child psychology'],1],
['CRP','Haney et al. (1973) is key research for…',['Crime prevention','Effect of imprisonment','Courtroom','Forensic evidence'],1],
['SPX','Zajonc et al. (1969) studied audience effects in…',['Athletes','Children','Cockroaches','Rats'],2]
],
cards:[
['SI','Normative social influence','Conforming to be liked or accepted by the group. Linked to compliance.'],
['SI','Informational social influence','Conforming because you believe the group is right. Linked to internalisation.'],
['SI','Agentic state','Acting on behalf of an authority figure and so not feeling responsible for your actions.'],
['SI','Legitimacy of authority','We obey people we see as having a legitimate right to give orders.'],
['SI','Locus of control','Rotter: belief about whether events are controlled by yourself (internal) or outside forces (external).'],
['MEM','Multi-store model','Sensory register → STM → LTM; attention and rehearsal move information between stores.'],
['MEM','Coding in STM and LTM','STM mainly acoustic, LTM mainly semantic (Baddeley 1966).'],
['MEM','Episodic buffer','WMM component that integrates information and links to LTM (added 2000).'],
['MEM','Cognitive interview','Report everything, reinstate context, reverse order, change perspective.'],
['ATT','Monotropy','Bowlby: infants form one special attachment.'],
['ATT','Internal working model','A mental template from the first attachment that shapes later relationships.'],
['ATT','Disinhibited attachment','Being equally friendly to familiar people and strangers.'],
['CLN','Two-process model','Phobias acquired by classical conditioning and maintained by operant conditioning.'],
['CLN','Negative triad','Beck: negative views of the self, the world and the future.'],
['APP','Vicarious reinforcement','Learning through seeing another person rewarded.'],
['APP','Conditions of worth','Rogers: conditions others place on us that block self-actualisation.'],
['BIO','Plasticity','The brain’s ability to change structure and function through experience.'],
['BIO','Lateralisation','Some functions are controlled more by one hemisphere than the other.'],
['RM','Operationalisation','Clearly defining variables so they can be measured.'],
['RM','Type II error','Accepting the null hypothesis when it is false (false negative).'],
['RM','Falsifiability','Popper: a scientific theory must be capable of being proved false.'],
['RM','Mann-Whitney U','Test of difference, independent groups, ordinal data.'],
['RM','Wilcoxon','Test of difference, repeated measures, ordinal data.'],
['ID','Cultural relativism','Behaviour must be understood within the culture it comes from.'],
['ID','Diathesis–stress model','A vulnerability plus an environmental trigger leads to a disorder.'],
['ID','Idiographic approach','Studying individuals in depth, e.g. case studies.'],
['REL','Matching hypothesis','We are attracted to people of similar physical attractiveness.'],
['GEN','Gender constancy','Kohlberg: understanding that gender stays the same across time and situations.'],
['SCZ','Avolition','Reduced motivation to start and keep up goal-directed activity.'],
['STR','HPA axis','Hypothalamus → pituitary (ACTH) → adrenal cortex (cortisol).'],
['AGG','De-individuation','Loss of personal identity in a crowd or uniform, reducing inhibitions.'],
['FOR','Data-driven approach','AQA’s term for bottom-up profiling: building a profile from statistical analysis of crime data.'],
['ADD','Cue reactivity','Cues linked to a drug trigger cravings through conditioning.'],
['SOC','Realistic conflict theory','Prejudice arises from competition between groups for resources.'],
['SOC','Superordinate goal','A goal that requires cooperation between groups, reducing conflict.'],
['CGN','Reconstructive memory','Bartlett: memory is rebuilt using schemas rather than replayed exactly.'],
['LRN','Chi-squared','Test of difference or association for nominal (category) data.'],
['CLIN','DSM and ICD','The two main classification systems used to diagnose mental disorders.'],
['CRIM','Jury decision-making','Factors such as accent, attractiveness and pre-trial publicity that can bias verdicts.'],
['CSS','Bocchiaro et al. (2012)','Studied disobedience and whistle-blowing in response to an unethical request.'],
['CSD','Lee et al. (1997)','Compared Chinese and Canadian children’s evaluations of lying and truth-telling.'],
['CSB','Blakemore & Cooper (1970)','Kittens raised seeing only horizontal or vertical lines showed matching visual deficits.'],
['MH','Rosenhan (1973)','Sane pseudo-patients were admitted to psychiatric hospitals and not detected by staff.']
]
};

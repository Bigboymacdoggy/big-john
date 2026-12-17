/* BTEC IT (AAQ) Unit 3: Website Development, for Big John.
   Content areas from the Pearson Level 3 AAQ IT specification (first teaching 2025):
   A1 purpose and principles, A2 planning from a client brief, B1 design, B2 assets,
   C1 HTML/CSS/JavaScript, C2 development processes, C3 testing. Internally assessed (coursework). */
window.SUBJECTS=window.SUBJECTS||{};
SUBJECTS.web={
name:'BTEC IT Unit 3: Website Development',
boards:null,
topics:[
 ['WA1','Purpose and principles of websites'],
 ['WA2','Planning a website from a client brief'],
 ['WB1','Website design and wireframes'],
 ['WB2','Asset management'],
 ['WC1','HTML, CSS and JavaScript'],
 ['WC2','Development processes: accessibility, SEO, publishing'],
 ['WC3','Testing and review']
],
pri:{WA1:2,WA2:3,WB1:3,WB2:2,WC1:3,WC2:3,WC3:3},
levels:null,
technique:{Pearson:`<div class="topics"><div class="t"><h3>How Unit 3 is assessed</h3><ul>
<li><b>Coursework, not an exam:</b> Unit 3 is internally assessed. You get a client brief and produce research, a site map, wireframes and designs, assets, a working website, and test evidence.</li>
<li><b>Learning aim A:</b> research the client’s purpose, audience and technical needs, look at existing sites, consider legal and ethical constraints, and produce a site map. Thorough research and a site map that fully meets the brief reach Distinction.</li>
<li><b>Learning aim B:</b> wireframes, design ideas (colour, typography, layout) and well-managed assets. Distinction needs comprehensive designs that clearly justify how they meet the client’s needs.</li>
<li><b>Learning aim C:</b> build the site with HTML, CSS and JavaScript, apply accessibility and SEO, test functionality and usability, and act on feedback. Distinction needs a site that comprehensively meets the brief with consistent, accessible design.</li>
<li><b>Justify everything:</b> examiners reward the reason behind each choice: “I used a high-contrast navy and white scheme because the audience includes older users with weaker eyesight”.</li>
<li><b>AI tools:</b> if you use any AI tool, you must say how you used it.</li>
</ul></div></div>`},
priorities:{Pearson:`<div class="topics"><div class="t"><h3>What to focus on</h3><ul>
<li><b>Planning from the brief:</b> purpose, audience, personas, site map and legal constraints underpin every later mark.</li>
<li><b>Justified design:</b> wireframes for desktop and mobile, with reasons linked to the audience.</li>
<li><b>Accessibility and testing:</b> WCAG, semantic HTML, alt text, a test plan with expected and actual results, and evidence you fixed problems.</li>
<li><b>Responsive CSS and purposeful JavaScript:</b> media queries, flexbox or grid, and interactivity that helps the user rather than decoration.</li>
</ul></div></div>`},
notes:{
WA1:`<p><b>Purposes of websites:</b> e-commerce (selling online, e.g. shopping cart and checkout), information (news, council or school sites), promotion (marketing a business, band or event), entertainment (games, streaming), and often a mix of these.</p>
<p><b>Target audience:</b> described by demographics such as age, location, interests, income and ability. A user persona is a fictional but realistic profile of a typical user, with goals, frustrations and tech skills, used to guide design decisions.</p>
<p><b>Page layout:</b> consistent header, navigation, main content and footer; a clear visual hierarchy so the most important content is seen first; white space so pages are not cluttered; layouts that adapt to screen size.</p>
<p><b>Navigation:</b> menus, breadcrumbs, search, and links that are clearly labelled and consistent on every page. Users should reach key content in about three clicks.</p>
<p><b>Design principles:</b> typography (readable fonts, sensible sizes, limited number of fonts), colour (brand colours, contrast, colour meaning), consistency, and content written for the audience.</p>
<p><b>User experience (UX):</b> how easy and pleasant the site is to use. It covers accessibility, consistency, user-friendliness, speed and motion (animation should be purposeful and respect reduced-motion settings).</p>
<p><b>Static vs dynamic sites:</b> static pages show the same content to everyone; dynamic sites change content using scripts and databases, e.g. a shop showing stock and a basket.</p>
<p><b>Cross-browser compatibility:</b> the site must work in Chrome, Safari, Firefox and Edge and on different devices; test in each and use standard HTML and CSS.</p>
<p><b>Search engine optimisation (SEO):</b> making pages rank higher in search results using relevant keywords, page titles, meta descriptions, headings, alt text, fast loading, mobile-friendliness and good links.</p>`,
WA2:`<p><b>Client brief:</b> the document describing what the client wants. Identify the purpose, the target audience, required content and features, deadlines and technical needs (devices, hosting, budget, maintenance).</p>
<p><b>Research:</b> review existing and competitor websites, noting strengths and weaknesses; gather content and resources; find out what users expect.</p>
<p><b>Legal constraints:</b> copyright (Copyright, Designs and Patents Act 1988: only use assets you own, are licensed or are free to use, e.g. Creative Commons with attribution); data protection (UK GDPR and Data Protection Act 2018 for forms, cookies and personal data, with a privacy notice); digital accessibility (Equality Act 2010 requires reasonable adjustments; public sector sites must meet accessibility regulations).</p>
<p><b>Ethical considerations:</b> inclusive content and images, honest information, not misleading users, respecting privacy, and avoiding dark patterns.</p>
<p><b>Site map:</b> a diagram of all pages and how they link, usually a hierarchy from the home page. It shows the structure, helps plan navigation and checks every requirement in the brief has a page.</p>`,
WB1:`<p><b>Wireframes:</b> simple, low-detail layouts of each page showing where elements go (header, navigation, images, text, buttons) without final colours or content. They can be hand-drawn or made with tools such as Figma, Balsamiq or PowerPoint. Low-fidelity wireframes are quick sketches; high-fidelity mockups look like the finished page.</p>
<p><b>Why wireframe:</b> agree layout with the client before building, spot problems early, and design separate desktop and mobile layouts.</p>
<p><b>Design ideas:</b> mood boards, colour palettes (with hex codes), font choices, logo and style guide, all justified against the audience and purpose.</p>
<p><b>Fitness for purpose:</b> a good design meets the client’s requirements, suits the audience, is accessible, and is realistic to build.</p>`,
WB2:`<p><b>Assets:</b> all the content a website uses: written text, images, logos, icons, audio and video.</p>
<p><b>Creating and sourcing:</b> create your own (photos, graphics, written copy) or source from licensed or royalty-free libraries, keeping an asset log with source, licence and permission.</p>
<p><b>Preparing assets:</b> crop and resize images to the size displayed, compress them to load quickly, and choose suitable formats.</p>
<p><b>File formats:</b> JPEG for photographs (lossy, small); PNG for graphics needing transparency or sharp edges (lossless); SVG for logos and icons (vector, scales without blurring); WebP for small, high-quality web images; MP4 for video; GIF for simple animation.</p>
<p><b>Organisation:</b> sensible folders (images, css, js, video) and naming conventions (lowercase, no spaces, descriptive names such as hero-cakes.jpg) so files are easy to find and links do not break.</p>`,
WC1:`<p><b>HTML (HyperText Markup Language):</b> structures content using elements such as headings (h1–h6), paragraphs, links (a), images (img with alt), lists, tables and forms. Every page needs a doctype, html, head (title, meta) and body.</p>
<p><b>CSS (Cascading Style Sheets):</b> controls presentation such as colour, fonts, spacing and layout. External style sheets keep the look consistent across all pages and separate content from style. Selectors target elements, classes (.) and IDs (#).</p>
<p><b>Responsive design:</b> the layout adapts to the screen size using a viewport meta tag, flexible units (%, rem), flexbox and CSS grid, and media queries such as @media (max-width: 600px).</p>
<p><b>JavaScript:</b> adds interactivity by responding to events (click, input) and changing the page through the DOM. Common features: image sliders, accordions, tabs, animation, form validation, shopping carts and interactive maps.</p>`,
WC2:`<p><b>Accessibility standards:</b> the Web Content Accessibility Guidelines (WCAG) from the W3C are organised around four principles: perceivable, operable, understandable and robust. Examples: alt text, captions, sufficient colour contrast (at least 4.5:1 for normal text), keyboard navigation, visible focus, resizable text and clear labels on form fields.</p>
<p><b>Semantic HTML:</b> using elements that describe their meaning, such as header, nav, main, article, section and footer, and correct heading order. It helps screen readers and search engines understand the page.</p>
<p><b>SEO in development:</b> a unique title and meta description per page, one h1, keywords in headings, descriptive link text, alt text, fast loading (compressed images) and mobile-friendly layouts.</p>
<p><b>Validation:</b> checking code against W3C standards with the HTML and CSS validators to catch errors.</p>
<p><b>Self-review:</b> regularly checking your work against the brief and fixing issues, and recording changes.</p>
<p><b>Publishing:</b> buying a domain name, choosing hosting, and uploading files (e.g. by FTP or a hosting dashboard such as GitHub Pages), then testing the live site.</p>`,
WC3:`<p><b>Functionality testing:</b> checking that everything works: all links, navigation, images, forms and validation, JavaScript features, and layout on different screen sizes and browsers.</p>
<p><b>Usability testing:</b> real users try tasks and give feedback on accessibility, navigation, clarity and overall user experience.</p>
<p><b>Test plan:</b> a table with test number, what is tested, test data or action, expected result, actual result, pass/fail and action taken. Use normal, boundary and erroneous data for forms.</p>
<p><b>Accessibility testing:</b> automated checkers (e.g. WAVE, Lighthouse), keyboard-only navigation, screen reader checks and contrast checkers.</p>
<p><b>Acting on feedback:</b> record feedback, decide which changes to make, implement them, retest, and explain how the final site meets the brief.</p>`
},
cards:[
 ['WA1','E-commerce website','A website that sells products or services online, usually with a catalogue, shopping cart, secure checkout and payment.'],
 ['WA1','Target audience','The group of people a website is designed for, described by demographics such as age, interests, location and ability.'],
 ['WA1','User persona','A fictional but realistic profile of a typical user, with goals, needs, frustrations and tech skills, used to guide design.'],
 ['WA1','Demographics','Characteristics of a group of users such as age, gender, income, location and education.'],
 ['WA1','User experience (UX)','How easy, efficient and pleasant a website is to use, including accessibility, consistency and speed.'],
 ['WA1','Visual hierarchy','Arranging elements by size, colour and position so users see the most important content first.'],
 ['WA1','Static website','A site whose pages show the same fixed content to every visitor until a developer edits the files.'],
 ['WA1','Dynamic website','A site whose content changes depending on the user or data, using scripts and often a database.'],
 ['WA1','Cross-browser compatibility','A website looking and working correctly in different browsers such as Chrome, Safari, Firefox and Edge.'],
 ['WA1','Search engine optimisation (SEO)','Techniques to make a site rank higher in search results, such as keywords, meta descriptions, headings and fast loading.'],
 ['WA1','Breadcrumb navigation','A trail of links showing where the user is in the site, e.g. Home > Shop > Cakes.'],
 ['WA1','White space','Empty space around content that makes pages less cluttered and easier to read.'],
 ['WA1','Typography','The choice and arrangement of fonts, sizes, line spacing and weights to make text readable and on-brand.'],
 ['WA2','Client brief','A document from the client describing what the website must do: purpose, audience, content, features, constraints and deadlines.'],
 ['WA2','Site map','A diagram showing all the pages of a website and how they link together, usually as a hierarchy from the home page.'],
 ['WA2','Competitor analysis','Reviewing similar websites to identify features and design ideas that work well and weaknesses to avoid.'],
 ['WA2','Copyright','Legal protection that stops others copying or using original work such as images and text without permission.'],
 ['WA2','Creative Commons','Licences that let creators allow others to use their work under conditions, such as giving attribution.'],
 ['WA2','Privacy notice','A page explaining what personal data a website collects, why, how long it is kept and users’ rights.'],
 ['WA2','Cookie consent','Asking users for permission before setting non-essential cookies, as required by UK data protection law.'],
 ['WA2','Equality Act 2010','UK law requiring organisations to make reasonable adjustments, including making websites accessible to disabled users.'],
 ['WA2','Technical requirements','What the site needs to run: devices and browsers supported, hosting, domain, budget, security and maintenance.'],
 ['WB1','Wireframe','A simple layout plan of a web page showing where elements go, without final colours, images or content.'],
 ['WB1','Low-fidelity wireframe','A quick, rough sketch of a page layout using boxes and lines, used early to try ideas.'],
 ['WB1','High-fidelity mockup','A detailed design that looks like the finished page, with real colours, fonts and images.'],
 ['WB1','Mood board','A collection of images, colours, fonts and textures that shows the intended look and feel of a site.'],
 ['WB1','Colour palette','The set of colours used on a site, usually recorded as hex codes, chosen to suit the brand and audience.'],
 ['WB1','Style guide','A document setting out fonts, colours, logo use and component styles so the site stays consistent.'],
 ['WB1','Prototype','An interactive model of the website used to test the design with users before full development.'],
 ['WB2','Asset','Any content used on a website, such as text, images, logos, icons, audio and video.'],
 ['WB2','Asset log','A record of every asset used, with its file name, source, licence or permission and how it was edited.'],
 ['WB2','JPEG','A lossy image format best for photographs, giving small file sizes.'],
 ['WB2','PNG','A lossless image format best for graphics, screenshots and images needing transparency.'],
 ['WB2','SVG','A vector image format for logos and icons that scales to any size without losing quality.'],
 ['WB2','WebP','A modern image format giving smaller files than JPEG or PNG at similar quality.'],
 ['WB2','Image compression','Reducing an image’s file size so pages load faster, using lossy or lossless methods.'],
 ['WB2','Naming convention','A consistent way of naming files, e.g. lowercase with hyphens and no spaces, so links work and files are easy to find.'],
 ['WB2','Royalty-free image','An image you can use without paying each time, under the terms of its licence.'],
 ['WC1','HTML','HyperText Markup Language: the code that structures web page content using elements such as headings, paragraphs and links.'],
 ['WC1','HTML element','A part of a page defined by tags, e.g. <p>text</p>, possibly with attributes such as href or alt.'],
 ['WC1','Attribute','Extra information inside an HTML tag, such as src and alt on an image or href on a link.'],
 ['WC1','CSS','Cascading Style Sheets: code that controls how a page looks, such as colours, fonts, spacing and layout.'],
 ['WC1','External style sheet','A separate .css file linked to every page so styles are consistent and changed in one place.'],
 ['WC1','CSS class selector','A selector beginning with a full stop (e.g. .button) that styles every element with that class.'],
 ['WC1','CSS ID selector','A selector beginning with # that styles one unique element.'],
 ['WC1','Responsive design','Designing pages so the layout adapts to different screen sizes, from phones to desktops.'],
 ['WC1','Media query','A CSS rule that applies styles only when a condition is met, e.g. @media (max-width: 600px).'],
 ['WC1','Viewport meta tag','The tag <meta name="viewport" content="width=device-width, initial-scale=1"> that makes pages scale correctly on phones.'],
 ['WC1','Flexbox','A CSS layout method that arranges items in a row or column and distributes space between them.'],
 ['WC1','CSS grid','A CSS layout method that places content in rows and columns at the same time.'],
 ['WC1','JavaScript','A programming language that runs in the browser to make pages interactive.'],
 ['WC1','DOM','Document Object Model: the browser’s model of the page that JavaScript uses to read and change elements.'],
 ['WC1','Event listener','JavaScript that waits for an event such as a click and then runs a function.'],
 ['WC1','Accordion','A JavaScript feature where sections of content expand and collapse when their headings are clicked.'],
 ['WC1','Image slider','A feature that shows a series of images one at a time, changing automatically or with arrows.'],
 ['WC1','Form validation','Checking user input (e.g. a valid email or a required field) before a form is submitted.'],
 ['WC2','WCAG','Web Content Accessibility Guidelines from the W3C, based on four principles: perceivable, operable, understandable, robust.'],
 ['WC2','W3C','World Wide Web Consortium: the organisation that sets standards for HTML, CSS and accessibility.'],
 ['WC2','Alt text','A text description of an image in the alt attribute, read by screen readers and shown if the image fails to load.'],
 ['WC2','Semantic HTML','Using elements that describe their meaning, such as header, nav, main, article and footer.'],
 ['WC2','Colour contrast','The difference in brightness between text and background; WCAG asks for at least 4.5:1 for normal text.'],
 ['WC2','Keyboard accessibility','Being able to use every link and control with the keyboard alone, with a visible focus outline.'],
 ['WC2','Screen reader','Software that reads page content aloud for blind and visually impaired users.'],
 ['WC2','Meta description','A short summary of a page in its HTML head, often shown under the title in search results.'],
 ['WC2','Code validation','Checking HTML and CSS against W3C standards using validators to find errors.'],
 ['WC2','Domain name','The address people type to reach a website, such as example.co.uk.'],
 ['WC2','Web hosting','A service that stores website files on a server connected to the internet so people can visit the site.'],
 ['WC2','FTP','File Transfer Protocol: used to upload website files to a hosting server (SFTP is the secure version).'],
 ['WC3','Functionality testing','Checking that every feature works as intended, such as links, forms, buttons and scripts.'],
 ['WC3','Usability testing','Watching real users complete tasks on the site to see how easy it is to use.'],
 ['WC3','Test plan','A table listing each test, the test data, expected result, actual result and any action taken.'],
 ['WC3','Normal, boundary and erroneous data','Test data that is valid, at the edge of what is allowed, and invalid, used to check form validation.'],
 ['WC3','Broken link','A link that leads to a missing page or file, usually showing a 404 error.'],
 ['WC3','Lighthouse','A tool in Chrome that audits a page for performance, accessibility, SEO and best practice.'],
 ['WC3','User feedback','Comments from test users or the client used to improve the website before release.']
],
mcq:[
 ['WA1','Which website purpose describes a site whose main job is to sell products online?',['Information','E-commerce','Entertainment','Promotion'],1],
 ['WA1','A fictional profile of a typical user is called a…',['Wireframe','Site map','User persona','Style guide'],2],
 ['WA1','Which helps a site rank higher in search results?',['Removing alt text','Search engine optimisation','Using only images for text','Very large image files'],1],
 ['WA1','A site whose content changes for each user using scripts and a database is…',['Static','Dynamic','Semantic','Offline'],1],
 ['WA2','A diagram showing all pages of a website and how they link is a…',['Wireframe','Mood board','Site map','Test plan'],2],
 ['WA2','Which UK law protects images and text from being copied without permission?',['Computer Misuse Act 1990','Copyright, Designs and Patents Act 1988','Equality Act 2010','Data Protection Act 2018'],1],
 ['WA2','Which law covers how a contact form stores personal data?',['Copyright, Designs and Patents Act 1988','Data Protection Act 2018 / UK GDPR','Computer Misuse Act 1990','Equality Act 2010'],1],
 ['WA2','Which law means websites should be accessible to disabled users?',['Equality Act 2010','Computer Misuse Act 1990','Copyright, Designs and Patents Act 1988','Freedom of Information Act 2000'],0],
 ['WB1','A rough layout of a page with boxes and no final colours is a…',['High-fidelity mockup','Low-fidelity wireframe','Style guide','Site map'],1],
 ['WB1','A collection of images, colours and fonts showing the intended look is a…',['Mood board','Test plan','Asset log','Persona'],0],
 ['WB2','Which format is best for a logo that must scale without blurring?',['JPEG','SVG','GIF','MP4'],1],
 ['WB2','Which format is best for a photograph on a web page?',['SVG','JPEG','TXT','PNG-8'],1],
 ['WB2','Which file name follows good web naming conventions?',['My Photo 1.JPG','hero-cakes.jpg','IMG 0034 (final).jpeg','Photo!.jpg'],1],
 ['WB2','Why should images be compressed for the web?',['To add transparency','To load pages faster','To improve SEO keywords only','To make them vector images'],1],
 ['WC1','Which language controls the colours and layout of a page?',['HTML','CSS','SQL','Python'],1],
 ['WC1','Which language adds interactivity such as accordions and sliders?',['CSS','HTML','JavaScript','XML'],2],
 ['WC1','Which HTML attribute gives an image a text description?',['src','href','alt','class'],2],
 ['WC1','Which CSS feature applies styles only on small screens?',['Media query','ID selector','Alt text','Meta description'],0],
 ['WC1','In CSS, .menu selects…',['The element with ID menu','Every element with class menu','Every menu element','Nothing'],1],
 ['WC1','Which tag creates a link?',['<link>','<a>','<href>','<url>'],1],
 ['WC1','What does the DOM let JavaScript do?',['Compress images','Read and change page elements','Host the website','Validate CSS'],1],
 ['WC2','WCAG is published by…',['Google','The W3C','Pearson','The ICO'],1],
 ['WC2','Which is an example of semantic HTML?',['<div class="top">','<nav>','<span>','<b>'],1],
 ['WC2','The minimum WCAG contrast ratio for normal body text (level AA) is…',['2:1','3:1','4.5:1','10:1'],2],
 ['WC2','Which protocol is traditionally used to upload files to a web server?',['SMTP','FTP','POP3','DNS'],1],
 ['WC2','The four WCAG principles are perceivable, operable, understandable and…',['Responsive','Robust','Reliable','Readable'],1],
 ['WC3','Checking that every link goes to the right page is…',['Usability testing','Functionality testing','Competitor analysis','Wireframing'],1],
 ['WC3','Entering “abc” into an age field to check validation uses…',['Normal data','Boundary data','Erroneous data','Extreme data only'],2],
 ['WC3','Watching real users try to complete tasks is…',['Usability testing','Code validation','Unit testing','Compression'],0],
 ['WC3','Which column in a test plan records what really happened?',['Expected result','Actual result','Test data','Test number'],1]
],
bank:[
// ---------------- A1 Purpose and principles
['WA1',2,'Identify two purposes of a website.',['E-commerce/selling products','Providing information','Promotion/marketing','Entertainment','Education','Social interaction/community']],
['WA1',2,'Give two features of an e-commerce website.',['Product catalogue/search','Shopping cart/basket','Secure checkout and payment','Customer accounts/order tracking','Reviews']],
['WA1',2,'State two ways a target audience can be described.',['Age','Location','Interests','Income','Accessibility needs/ability','Tech skills']],
['WA1',4,'Explain why a web developer creates user personas.',['Persona is a fictional profile of a typical user','Shows the user’s goals, needs and frustrations','Helps make design decisions focused on real users','e.g. larger text/simple navigation for older users','Keeps the team focused on the audience']],
['WA1',4,'Explain why consistent navigation is important on a website.',['Users know where to find the menu on every page','Easier and quicker to find content','Reduces confusion and frustration','Improves user experience so users stay on the site']],
['WA1',4,'Explain the difference between a static and a dynamic website.',['Static: same fixed content for every visitor','Changed only by editing the files','Dynamic: content changes based on user/data','Uses scripts and often a database, e.g. shopping basket']],
['WA1',4,'Explain two ways typography affects the usability of a website.',['Readable font choice e.g. sans-serif on screens','Font size large enough/resizable','Line spacing and length aid reading','Limited number of fonts gives consistency/hierarchy']],
['WA1',4,'Explain how colour can be used effectively on a website.',['Matches brand identity','Colour meanings e.g. red for warnings/sale','High contrast between text and background for readability','Not relying on colour alone for meaning (colour blindness)']],
['WA1',4,'Explain why cross-browser compatibility matters.',['Users use different browsers and devices','Pages may display differently/features may not work','Lost customers or poor reputation if site breaks','Test in each browser and use standard code']],
['WA1',4,'Explain two techniques that improve a website’s search engine ranking.',['Relevant keywords in titles/headings/content','Unique title and meta description','Fast loading e.g. compressed images','Mobile-friendly/responsive','Alt text and descriptive links','Quality backlinks']],
['WA1',6,'Explain how the design of a website for young children should differ from one for business professionals.',['Children: bright colours, large buttons, images/icons','Simple words and navigation, audio/animation','Safety: no data collection/ads','Professionals: clean, minimal, muted colours','Information-dense, quick access/search','Credible, formal tone']],
['WA1',6,'Explain how user experience (UX) can be improved on a website.',['Clear consistent navigation','Fast loading','Accessible design e.g. contrast, alt text, keyboard','Responsive on all devices','Clear calls to action','Feedback e.g. form messages; minimal clutter']],
['WA1',4,'Explain why motion and animation should be used carefully on websites.',['Can draw attention to important content','Too much distracts/slows the page','Can trigger motion sickness or seizures','Respect reduced-motion settings; avoid flashing']],
['WA1',9,'A local bakery wants a website to promote its products and take orders. Discuss the principles the developer should consider.',['Purpose: promotion and e-commerce','Audience: local customers, range of ages','Layout and visual hierarchy: products and order button prominent','Navigation simple and consistent','Colour/typography matching brand, readable','Accessibility and responsiveness for phones','SEO e.g. local keywords','Security of payments; conclusion']],
['WA1',2,'State two features of good page layout.',['Consistent header/footer','Clear visual hierarchy','White space','Grid/column structure','Important content above the fold']],
['WA1',4,'Explain what is meant by visual hierarchy, using an example.',['Arranging elements so the most important are seen first','Using size, colour, contrast and position','e.g. large heading then subheading then body text','Guides users to key actions e.g. Buy now button']],
['WA1',4,'Explain why websites should be designed mobile-first.',['Most users browse on phones','Forces focus on essential content','Easier to scale up to larger screens','Google uses mobile-first indexing for SEO']],
// ---------------- A2 Planning from a client brief
['WA2',2,'State two things a developer should identify from a client brief.',['Purpose of the website','Target audience','Content and features required','Deadline','Budget/technical requirements']],
['WA2',2,'Give two reasons for researching existing websites before designing.',['Find ideas/features that work well','Identify weaknesses to avoid','Understand user expectations','Stand out from competitors']],
['WA2',3,'State three items that should appear on a site map.',['Home page','Every main page and sub-page','Links/hierarchy between pages','Page names']],
['WA2',4,'Explain why a site map is produced before building a website.',['Shows all pages and how they link','Plans navigation structure','Checks all client requirements are covered','Client can approve structure before development']],
['WA2',4,'Explain how copyright law affects the images used on a website.',['Copyright, Designs and Patents Act 1988','Cannot use images without permission','Use own images, licensed or royalty-free/Creative Commons','Attribute where required; risk of being sued/fined']],
['WA2',4,'Explain how data protection law affects a website with a contact form.',['Data Protection Act 2018/UK GDPR','Only collect data needed','Privacy notice explaining use','Keep data secure e.g. HTTPS','Consent for marketing/cookies']],
['WA2',4,'Explain why websites must be accessible, with reference to the law.',['Equality Act 2010 requires reasonable adjustments','Disabled users must be able to use the site','Public sector accessibility regulations','Wider audience and better SEO']],
['WA2',4,'Explain two ethical issues a developer should consider when planning a website.',['Inclusive content and images representing diverse users','Honest information/not misleading','Avoid dark patterns/manipulative design','Respect privacy, e.g. minimal tracking']],
['WA2',4,'Explain what is meant by technical requirements in a client brief.',['What the site needs to work','Devices/browsers supported','Hosting, domain, budget','Features e.g. payments, maintenance and security']],
['WA2',6,'Describe how a developer should research a client’s needs before designing a website.',['Read the brief and identify purpose/audience','Interview/questionnaire with client','Research target audience and create personas','Review competitor websites','Gather content and assets','Identify legal/technical constraints']],
['WA2',4,'Explain the purpose of an asset and content list in planning.',['Lists all text, images, video needed per page','Shows who provides each item','Records sources and permissions','Avoids missing content before deadline']],
['WA2',4,'Explain why cookies require user consent on UK websites.',['Cookies can track users/store personal data','UK GDPR/PECR require consent for non-essential cookies','Users must be told what cookies do','Essential cookies e.g. basket do not need consent']],
['WA2',9,'A charity has asked you to build a website to raise awareness and collect donations. Discuss what you would consider when planning the site.',['Purpose: information and donations','Audience and personas','Content needed and who supplies it','Site map and navigation','Accessibility/Equality Act','Data protection and secure payments','Copyright of images','Technical needs, budget, hosting; conclusion']],
['WA2',4,'Explain how a competitor analysis helps a developer.',['Identify common features users expect','Find good design ideas','Spot weaknesses to improve on','Helps make site distinctive']],
// ---------------- B1 Design
['WB1',2,'State two items that should be shown on a wireframe.',['Header/logo position','Navigation','Content areas/text blocks','Image placeholders','Buttons/forms','Footer']],
['WB1',2,'Give two tools that can be used to create wireframes.',['Pen and paper','Figma','Balsamiq','Adobe XD','PowerPoint/Word drawing tools']],
['WB1',4,'Explain the purpose of a wireframe.',['Plans the layout of each page','Shows where elements go without detail','Lets the client approve layout early','Cheaper to change than code; guides development']],
['WB1',4,'Explain the difference between a low-fidelity wireframe and a high-fidelity mockup.',['Low-fidelity: rough sketch, boxes and lines','Quick to make and change','High-fidelity: looks like final page, real colours/fonts/images','Used for client sign-off before build']],
['WB1',4,'Explain why separate wireframes are made for mobile and desktop.',['Screen sizes differ','Layout changes e.g. columns stack on mobile','Navigation may become a hamburger menu','Ensures responsive design is planned']],
['WB1',4,'Explain how a mood board helps the design process.',['Collects colours, fonts, images and textures','Shows look and feel','Helps agree style with client','Keeps design consistent']],
['WB1',4,'Explain why designers record colours as hex codes in a style guide.',['Exact colour reproduced everywhere','Consistency across pages','Easy to use in CSS','Others can follow the brand']],
['WB1',6,'Describe how you would justify your design choices for a client.',['Link each choice to purpose/audience','Colour and font choices explained','Layout and navigation reasons','Accessibility considerations','Reference client feedback','Compare alternatives considered']],
['WB1',4,'Explain what is meant by fitness for purpose in website design.',['Design meets client requirements','Suits the target audience','Accessible and usable','Realistic to build within time/budget']],
['WB1',9,'Discuss the benefits and drawbacks of getting client feedback on designs before building the website.',['Client confirms design meets needs','Reduces costly changes later','Builds trust','Time taken waiting for feedback','Client may keep changing mind/scope creep','Need clear sign-off','Conclusion']],
['WB1',4,'Explain the role of a prototype in website design.',['Interactive model of the site','Test navigation and layout with users','Find problems before building','Gather feedback']],
// ---------------- B2 Assets
['WB2',2,'State two types of asset used on a website.',['Text/written content','Images/photos','Logos/icons','Video','Audio']],
['WB2',2,'Give two features of the PNG file format.',['Lossless compression','Supports transparency','Good for graphics/screenshots/logos','Larger than JPEG for photos']],
['WB2',4,'Explain why images should be resized and compressed before use on a website.',['Large files slow page loading','Users on mobile data/slow connections','Slow pages lose users and hurt SEO','Resize to display size; compress to reduce file size']],
['WB2',4,'Explain the difference between lossy and lossless compression for web images.',['Lossy removes some data permanently','Much smaller files, slight quality loss e.g. JPEG','Lossless keeps all data e.g. PNG','Larger files but no quality loss']],
['WB2',4,'Explain why SVG is suitable for logos and icons.',['Vector format','Scales to any size without blurring','Small file size','Can be styled/animated with CSS']],
['WB2',4,'Explain why a developer should keep an asset log.',['Records source of each asset','Proves permission/licence (copyright)','Tracks edits made','Makes files easy to find/replace']],
['WB2',4,'Explain good practice for organising website files.',['Separate folders e.g. images, css, js','Consistent naming: lowercase, hyphens, no spaces','Descriptive names','Prevents broken links on servers that are case-sensitive']],
['WB2',4,'Explain two ways of sourcing images legally for a website.',['Create your own photos/graphics','Royalty-free/stock libraries with licence','Creative Commons with attribution','Images supplied by client with permission']],
['WB2',6,'Describe how video assets should be prepared for a website.',['Edit/trim to needed length','Compress and choose MP4 format','Suitable resolution','Add captions/subtitles for accessibility','Don’t autoplay with sound','Consider hosting e.g. YouTube embed']],
['WB2',4,'Explain why written content should be written for the target audience.',['Appropriate reading level/vocabulary','Tone matches brand','Clear and concise for skimming','Includes keywords for SEO']],
// ---------------- C1 HTML, CSS, JavaScript
['WC1',1,'State what HTML stands for.',['HyperText Markup Language']],
['WC1',1,'State what CSS stands for.',['Cascading Style Sheets']],
['WC1',2,'Give the purpose of HTML and the purpose of CSS.',['HTML structures content','CSS controls presentation/appearance']],
['WC1',2,'Identify two attributes of the img element.',['src (file path)','alt (text description)','width/height','loading="lazy"']],
['WC1',3,'Write the HTML for a link to contact.html that displays the text “Contact us”.',['<a> element','href="contact.html"','Link text Contact us between tags']],
['WC1',4,'Explain the benefits of using an external CSS file.',['One file linked to every page','Consistent styling across site','Change design in one place','Smaller HTML files/cached by browser']],
['WC1',4,'Explain the difference between a class selector and an ID selector in CSS.',['Class starts with .','Can be applied to many elements','ID starts with #','Unique to one element per page']],
['WC1',4,'Explain how media queries make a website responsive.',['CSS rules that apply at certain screen widths','e.g. @media (max-width: 600px)','Change layout e.g. columns stack, menu collapses','Same HTML works on phones and desktops']],
['WC1',4,'Explain why the viewport meta tag is needed for mobile devices.',['Tells browser to match the device width','Prevents page appearing zoomed out','Allows media queries to work properly','width=device-width, initial-scale=1']],
['WC1',4,'Explain the difference between flexbox and CSS grid.',['Flexbox: one-dimensional (row or column)','Good for navigation bars/aligning items','Grid: two-dimensional rows and columns','Good for whole page layouts']],
['WC1',4,'Explain how JavaScript can improve a website’s interactivity.',['Responds to user events e.g. clicks','Changes page content through the DOM without reloading','Features e.g. sliders, accordions, tabs','Form validation gives instant feedback']],
['WC1',4,'Explain how JavaScript form validation helps users.',['Checks input before submitting','Instant error messages','Prevents invalid data e.g. wrong email format','Saves time; must still validate on server']],
['WC1',4,'Explain how an accordion feature benefits users of an FAQ page.',['Shows questions with answers hidden','Click to expand answer','Less scrolling, page less cluttered','Users find relevant answer quickly']],
['WC1',4,'Explain how a shopping cart works using JavaScript.',['Add to basket button triggers event','Stores items and quantities e.g. array/localStorage','Updates total and basket count on page','Remove/update items before checkout']],
['WC1',6,'Describe the basic structure of an HTML5 web page.',['<!DOCTYPE html>','<html lang="en"> root element','<head> with meta charset, viewport, title, link to CSS','<body> containing visible content','Semantic sections e.g. header, nav, main, footer','Script tag for JavaScript']],
['WC1',4,'Explain what is meant by the DOM.',['Document Object Model','Tree of all elements on the page','JavaScript uses it to find elements','and change content/styles/attributes']],
['WC1',4,'Explain why images should have width and height or responsive CSS such as max-width: 100%.',['Prevents layout shifting while loading','Images scale down on small screens','Do not overflow container','Better user experience']],
['WC1',2,'Identify two JavaScript events.',['click','submit','input/keyup','mouseover','load','change']],
['WC1',9,'Discuss the use of JavaScript features on a website for a holiday company.',['Image slider shows destinations','Interactive map of locations','Tabs/accordions organise information','Booking form validation','Too much script slows loading','Must remain accessible/keyboard usable','Works if JS fails/cross-browser','Conclusion']],
['WC1',4,'Explain why CSS units such as rem and % are used in responsive design.',['Relative units scale with screen/font size','Layouts adapt to different devices','Respect user’s browser text size','Fixed px can overflow on small screens']],
// ---------------- C2 Development processes
['WC2',2,'State the four principles of WCAG.',['Perceivable','Operable','Understandable','Robust']],
['WC2',2,'Give two examples of semantic HTML elements.',['<header>','<nav>','<main>','<article>','<section>','<footer>']],
['WC2',4,'Explain why alt text should be added to images.',['Screen readers read it to visually impaired users','Shown if image fails to load','Helps search engines understand images (SEO)','Decorative images use empty alt']],
['WC2',4,'Explain the benefits of using semantic HTML.',['Describes meaning of content','Screen readers can navigate by landmarks/headings','Search engines understand structure','Code easier to read and maintain']],
['WC2',4,'Explain two ways to make a website usable for people who cannot use a mouse.',['All controls reachable with keyboard/Tab','Visible focus outline','Skip to content link','Logical tab order; no keyboard traps']],
['WC2',4,'Explain why colour contrast is important for accessibility.',['Low contrast is hard to read','Affects visually impaired/colour-blind users and bright sunlight','WCAG AA: 4.5:1 for normal text','Check with a contrast checker']],
['WC2',4,'Explain how forms can be made accessible.',['Label element linked to each input','Clear error messages','Don’t rely on colour alone','Keyboard usable and logical order']],
['WC2',4,'Explain the purpose of validating HTML and CSS code.',['Checks code against W3C standards','Finds errors e.g. unclosed tags','Improves cross-browser compatibility','Supports accessibility and SEO']],
['WC2',4,'Explain the steps needed to publish a website.',['Register a domain name','Choose web hosting','Upload files e.g. via FTP/hosting dashboard','Test the live site and links']],
['WC2',4,'Explain why a website should use HTTPS.',['Encrypts data between browser and server','Protects form data/passwords/payments','Browsers warn about non-HTTPS sites','Improves trust and SEO']],
['WC2',6,'Describe how SEO can be built into a website during development.',['Unique page titles','Meta descriptions','One h1 and logical headings with keywords','Alt text and descriptive link text','Fast loading e.g. compressed images','Mobile-friendly; sitemap.xml/clean URLs']],
['WC2',4,'Explain the purpose of self-review during website development.',['Check progress against client brief','Find and fix errors early','Record changes/decisions','Improve quality before testing']],
['WC2',9,'Discuss how a developer can make sure a website meets accessibility standards.',['Follow WCAG principles','Semantic HTML and heading order','Alt text and captions','Contrast and resizable text','Keyboard navigation','Automated tools e.g. WAVE/Lighthouse','Testing with real users/screen readers','Conclusion']],
['WC2',4,'Explain the difference between a domain name and web hosting.',['Domain: address users type e.g. shop.co.uk','Points to the server via DNS','Hosting: server space that stores the files','Both needed to publish a site']],
['WC2',2,'Give two reasons for following HTML5 standards.',['Works consistently across browsers','Better accessibility','Easier to maintain','Future-proof/valid code']],
// ---------------- C3 Testing
['WC3',2,'Give two things that should be checked in functionality testing.',['All links work','Forms submit/validate correctly','Images display','JavaScript features work','Layout on different screen sizes/browsers']],
['WC3',2,'State two columns that should be in a website test plan.',['Test number','Description/what is tested','Test data/action','Expected result','Actual result','Pass/fail and action taken']],
['WC3',4,'Explain the difference between functionality testing and usability testing.',['Functionality: does each feature work correctly','e.g. links, forms, scripts','Usability: is the site easy to use for real users','e.g. navigation, clarity, accessibility']],
['WC3',4,'Explain why a website should be tested on different devices and browsers.',['Browsers render code differently','Screen sizes affect layout','Features may not work everywhere','Ensures all users have a good experience']],
['WC3',4,'Explain how normal, boundary and erroneous data are used to test a form.',['Normal: valid typical data accepted e.g. age 25','Boundary: edge values e.g. 18 and 99','Erroneous: invalid data rejected e.g. “abc”','Checks validation messages work']],
['WC3',4,'Explain how user feedback can be gathered and used to improve a website.',['Questionnaires/interviews/observation','Users complete set tasks','Identify problems e.g. hard to find contact page','Prioritise and make changes, then retest']],
['WC3',4,'Explain how automated tools can help test a website.',['e.g. Lighthouse, WAVE, link checkers, validators','Quickly find accessibility/performance/SEO issues','Consistent and repeatable','But cannot replace testing with real users']],
['WC3',6,'Describe how you would test the accessibility of a website.',['Run automated checker e.g. WAVE/Lighthouse','Navigate with keyboard only','Use a screen reader','Check colour contrast','Check alt text and headings','Zoom to 200%/test with users']],
['WC3',9,'Evaluate the importance of testing before a website is published.',['Finds broken links/errors before users do','Checks requirements of brief met','Accessibility and legal compliance','Cross-device problems fixed','Protects client reputation/sales','Takes time and cost','Some issues only found after launch so keep monitoring','Conclusion']],
['WC3',4,'Explain why the actual result is recorded separately from the expected result in a test plan.',['Shows whether the test passed','Evidence of what really happened','Identifies errors to fix','Supports retesting after changes']],
['WC3',12,'A client asks you to evaluate how well your finished website meets their brief. Explain how you would carry out and present this evaluation.',['Revisit each requirement in the brief','Evidence from test plan results','User and client feedback','Accessibility and performance results e.g. Lighthouse scores','Strengths of the site with reasons','Weaknesses and limitations','Improvements made and future improvements','Justified overall judgement']],
['WC3',4,'Explain what retesting is and why it is needed.',['Running tests again after fixing errors','Confirms the fix works','Checks the change did not break something else','Evidence of improvement']]
]
};

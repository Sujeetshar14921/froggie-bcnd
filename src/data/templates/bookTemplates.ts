import type { ProjectFile } from '../../types/domain.js';
import type { SeedTemplateRecord } from '../defaultTemplates.js';
import { toCachedTexEquation, toCachedTexText } from './templateTexHelpers.js';

export type BookLayoutStyle =
  | 'tech-handbook'
  | 'graduate-monograph'
  | 'classic-novel'
  | 'field-manual'
  | 'editorial-showcase';

export interface BookBlueprint {
  id: string;
  name: string;
  description: string;
  category: string;
  style: BookLayoutStyle;
  accentHex: string;
  secondaryHex: string;
  seriesLabel: string;
  bookTitle: string;
  authorLine: string;
  chapterNumberLabel: string;
  chapterTitle: string;
  epigraphQuote: string;
  epigraphSource: string;
  leadParagraph: string;
  bodyParagraphOne: string;
  calloutTitle: string;
  calloutBody: string;
  sectionTwoTitle: string;
  bodyParagraphTwo: string;
  formulaOrListingTitle: string;
  formulaOrListingBody: string;
  comparisonTitle: string;
  comparisonRows: Array<[string, string, string]>;
  chapterTwoTitle: string;
  chapterTwoBody: string;
}

function buildBookTex(bp: BookBlueprint): {
  texSource: string;
  files: ProjectFile[];
  folders: string[];
} {
  const esc = toCachedTexText;
  const headerBanner =
    bp.style === 'classic-novel'
      ? [
          '\\begin{center}',
          `  {\\footnotesize\\scshape\\color{bkMuted} ${esc(bp.seriesLabel)}} \\\\[8pt]`,
          `  {\\fontsize{17}{21}\\selectfont\\sffamily ${esc(bp.bookTitle)}} \\\\[4pt]`,
          `  {\\footnotesize\\itshape by ${esc(bp.authorLine)}}`,
          '\\end{center}',
          '\\vspace{4pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.8pt}}\\vspace{6pt}',
          '\\begin{center}',
          `  {\\small\\bfseries\\color{bkAccent} ${esc(bp.chapterNumberLabel)}} \\\\[3pt]`,
          `  {\\large\\bfseries ${esc(bp.chapterTitle)}}`,
          '\\end{center}',
        ]
      : bp.style === 'tech-handbook' || bp.style === 'editorial-showcase'
        ? [
            '\\begin{tcolorbox}[colback=bkAccent,colframe=bkAccent,arc=3pt,left=12pt,right=12pt,top=10pt,bottom=10pt]',
            `  {\\scriptsize\\bfseries\\color{white!80} ${esc(bp.seriesLabel)} \\hfill ${esc(bp.chapterNumberLabel)}} \\\\[4pt]`,
            `  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} ${esc(bp.chapterTitle)}} \\\\[3pt]`,
            `  {\\small\\color{white!90} From {\\footnotesize\\itshape ${esc(bp.bookTitle)}} \\textbullet{} ${esc(bp.authorLine)}}`,
            '\\end{tcolorbox}',
          ]
        : [
            '\\noindent{\\color{bkAccent}\\rule{\\linewidth}{2.2pt}}\\\\[6pt]',
            `{\\scriptsize\\bfseries\\color{bkAccent} ${esc(bp.seriesLabel)} \\hfill ${esc(bp.chapterNumberLabel)}} \\\\[4pt]`,
            `{\\fontsize{17}{21}\\selectfont\\sffamily ${esc(bp.chapterTitle)}} \\\\[3pt]`,
            `{\\small\\color{bkMuted} {\\footnotesize\\itshape ${esc(bp.bookTitle)}} by ${esc(bp.authorLine)}} \\\\[4pt]`,
            '\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{4pt}',
          ];

  const chapterOneContent = [
    '% Chapter 1 Opener & Core Sections',
    ...headerBanner,
    '\\vspace{4pt}',
    '\\begin{quote}',
    `  {\\footnotesize\\itshape\\color{bkMuted} "${esc(bp.epigraphQuote)}" \\textemdash{} \\upshape\\textbf{${esc(bp.epigraphSource)}}}`,
    '\\end{quote}',
    '\\vspace{2pt}',
    `\\noindent{\\large\\bfseries\\color{bkAccent} ${esc(bp.leadParagraph).charAt(0)}}${esc(bp.leadParagraph).slice(1)}`,
    '',
    '\\vspace{5pt}',
    esc(bp.bodyParagraphOne),
    '',
    '\\vspace{5pt}',
    `\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.8pt,arc=3pt,left=9pt,right=9pt,top=6pt,bottom=6pt,title={\\small\\bfseries\\color{white} ${esc(bp.calloutTitle)}}]`,
    `  {\\footnotesize ${esc(bp.calloutBody)}}`,
    '\\end{tcolorbox}',
    '',
    `\\section*{${esc(bp.sectionTwoTitle)}}`,
    esc(bp.bodyParagraphTwo),
    '',
    '\\begin{tcolorbox}[colback=white,colframe=bkMuted!45,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]',
    `  {\\footnotesize\\bfseries\\color{bkAccent} ${esc(bp.formulaOrListingTitle)}} \\\\[3pt]`,
    bp.formulaOrListingBody.includes('\\itshape')
      ? `  ${esc(bp.formulaOrListingBody)}`
      : `  {\\small\\ttfamily ${toCachedTexEquation(bp.formulaOrListingBody.replace(/\{\\small\\ttfamily\s*/g, '').replace(/\}$/, bp.formulaOrListingBody.startsWith('{\\small\\ttfamily') ? '' : ''))}}`,
    '\\end{tcolorbox}',
    '',
    `\\noindent{\\footnotesize\\bfseries\\color{bkAccent} ${esc(bp.comparisonTitle)}}\\vspace{3pt}`,
    '\\begin{center}',
    '{\\footnotesize',
    '\\begin{tabularx}{\\linewidth}{@{}l X r@{}}',
    '\\toprule',
    '\\textbf{Concept} & \\textbf{Architectural Tradeoff / Property} & \\textbf{Reference} \\\\',
    '\\midrule',
    ...bp.comparisonRows.map((r) => `\\textbf{${esc(r[0])}} & ${esc(r[1])} & ${esc(r[2])} \\\\`),
    '\\bottomrule',
    '\\end{tabularx}}',
    '\\end{center}',
    '',
    '\\vfill',
    '\\noindent{\\color{bkMuted!40}\\rule{\\linewidth}{0.4pt}}\\\\[2pt]',
    `{\\scriptsize\\color{bkMuted} ${esc(bp.bookTitle)} \\hfill ${esc(bp.chapterNumberLabel)} \\textbullet{} Page \\thepage}`,
  ].join('\n');

  const chapterTwoContent = [
    '% Modular Chapter 2 Continuation',
    '\\clearpage',
    '{\\scriptsize\\bfseries\\color{bkAccent} CHAPTER TWO} \\\\[2pt]',
    `{\\large\\bfseries ${esc(bp.chapterTwoTitle)}}`,
    '\\vspace{6pt}\\noindent{\\color{bkAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}',
    esc(bp.chapterTwoBody),
    '',
    '\\begin{tcolorbox}[colback=bkSoft,colframe=bkAccent,boxrule=0.7pt,arc=3pt]',
    '  \\textbf{\\small Summary Exercises \\& Key Readings}\\\\[3pt]',
    '  {\\footnotesize 1. Analyze failure boundaries under sustained load peaks. 2. Implement a deterministic test harness verifying state invariants across restarts.}',
    '\\end{tcolorbox}',
  ].join('\n');

  const texSource = [
    `% Froggie Book Template: ${bp.name}`,
    '\\documentclass[10pt,a4paper]{article}',
    '\\usepackage[top=0.58in,bottom=0.52in,left=0.68in,right=0.68in]{geometry}',
    '\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}',
    '',
    `\\definecolor{bkAccent}{HTML}{${bp.accentHex.replace('#', '')}}`,
    `\\definecolor{bkSoft}{HTML}{${bp.secondaryHex.replace('#', '')}}`,
    '\\definecolor{bkMuted}{HTML}{475569}',
    '\\definecolor{bkInk}{HTML}{171D16}',
    '',
    '\\hypersetup{colorlinks=true,linkcolor=bkAccent,urlcolor=bkAccent}',
    '\\titleformat{\\section}{\\normalsize\\bfseries\\color{bkAccent}}{}{0em}{}',
    '\\titlespacing*{\\section}{0pt}{8pt}{3pt}',
    '\\setlength{\\parskip}{4pt}',
    '\\setlength{\\parindent}{0pt}',
    '\\pagestyle{empty}',
    '',
    '\\begin{document}',
    '\\color{bkInk}',
    '\\input{chapters/chapter-01.tex}',
    '\\input{chapters/chapter-02.tex}',
    '\\end{document}',
  ].join('\n');

  const files: ProjectFile[] = [
    { path: 'main.tex', content: texSource },
    { path: 'chapters/chapter-01.tex', content: chapterOneContent },
    { path: 'chapters/chapter-02.tex', content: chapterTwoContent },
  ];

  return { texSource, files, folders: ['chapters'] };
}

const BOOK_BLUEPRINTS: BookBlueprint[] = [
  {
    id: 'bk-oreilly-systems',
    name: 'Distributed Systems Handbook',
    description: 'Engineering handbook chapter spread with dark crimson header, callout tips, protocol math, and table.',
    category: 'Book • Engineering',
    style: 'tech-handbook',
    accentHex: '#BE123C',
    secondaryHex: '#FFF1F2',
    seriesLabel: 'FROGGIE ENGINEERING SERIES',
    bookTitle: 'Designing Resilient Distributed Backends',
    authorLine: 'Sujeet Kumar',
    chapterNumberLabel: 'CHAPTER 01',
    chapterTitle: 'Replication, Leases, and Failure Detectors',
    epigraphQuote: 'A distributed system is one in which the failure of a computer you didn\'t even know existed can render your own unreadable.',
    epigraphSource: 'Leslie Lamport',
    leadParagraph:
      'Every production datastore must confront a fundamental reality of commodity networks: packets drop silently, clocks drift across hypervisors, and garbage collection pauses mimic crashed replicas. Relying on naive wall-clock timeouts eventually triggers split-brain writes during cascading network asymmetry.',
    bodyParagraphOne:
      'Instead of assuming synchronized physical hardware, resilient architectures bound clock uncertainty explicitly using fencing tokens and monotonic term counters. Storage engines inspect monotonic epochs on every disk commit rather than trusting caller assertions.',
    calloutTitle: 'Design Principle: Fencing Over Mutual Trust',
    calloutBody:
      'Never grant write exclusivity via client leases alone. Pair every lease acquisition with a monotonically increasing fencing epoch verified atomically by the storage layer before committing mutations.',
    sectionTwoTitle: 'Bounded Quorum Read Optimization',
    bodyParagraphTwo:
      'Leaderless read paths cut tail latency dramatically across multi-region users by reading quorum versions in parallel and triggering lightweight read-repair asynchronously for lagging followers.',
    formulaOrListingTitle: 'Fencing Epoch & Majority Intersection Invariant',
    formulaOrListingBody:
      '\\[ |Q_w| + |Q_r| > N \\quad \\text{and} \\quad \\text{epoch}(m_{\\text{new}}) > \\max_{s \\in Q_r} \\text{epoch}(s) \\]',
    comparisonTitle: 'Table 1.1: Consistency & Availability Spectrum',
    comparisonRows: [
      ['Linearizable Lease', 'Zero stale reads; fails during full minority partition', 'Ch. 3'],
      ['Read-Your-Writes', 'Session tokens pin replicas while tolerating WAN lag', 'Ch. 5'],
      ['CRDT Eventual', 'Offline-first conflict-free lattice convergence', 'Ch. 9'],
    ],
    chapterTwoTitle: 'Consensus Logs & Snapshotting Compaction',
    chapterTwoBody:
      'Long-lived consensus logs cannot grow unbounded across years of cluster uptime. Snapshot compaction checkpoints materialized B-Tree state atomically and truncates stale prefix frames cleanly.',
  },
  {
    id: 'bk-springer-graduate',
    name: 'Graduate Math & Theory Textbook',
    description: 'Royal blue academic textbook chapter featuring formal definitions, theorems, proofs, and comparative tables.',
    category: 'Book • Textbook',
    style: 'graduate-monograph',
    accentHex: '#1D4ED8',
    secondaryHex: '#EFF6FF',
    seriesLabel: 'GRADUATE TEXTS IN COMPUTATION',
    bookTitle: 'Convex Optimization & Statistical Learning Theory',
    authorLine: 'Prof. Elena Weber',
    chapterNumberLabel: 'CHAPTER 01',
    chapterTitle: 'Duality, Subgradients, and Strong Convexity',
    epigraphQuote: 'The watershed optimization divide is not between linearity and nonlinearity, but between convexity and nonconvexity.',
    epigraphSource: 'R. Tyrrell Rockafellar',
    leadParagraph:
      'In modern machine learning and control systems, objective surfaces combine smooth empirical risk terms with non-differentiable L1 sparsity regularizers. Classical gradient descent loses convergence guarantees whenever sharp kinks appear along active parameter faces.',
    bodyParagraphOne:
      'Subdifferential calculus generalizes classical tangent hyperplanes cleanly to any closed convex function. Whenever the objective enjoys $\\mu$-strong convexity, proximal gradient trajectories enjoy geometric linear convergence.',
    calloutTitle: 'Theorem 1.2 (Slater Strong Duality Condition)',
    calloutBody:
      'If a primal convex problem admits at least one strictly feasible interior point $x^*$ satisfying $g_i(x^*) < 0$ for all inequality constraints, zero duality gap holds: $p^* = d^*$.',
    sectionTwoTitle: 'Proximal Mapping Properties',
    bodyParagraphTwo:
      'Splitting algorithms decouple smooth loss steps from closed-form proximal shrinkage operators, enabling scalable optimization across million-dimensional sparse matrices.',
    formulaOrListingTitle: 'Fenchel Conjugate & Moreau Envelope',
    formulaOrListingBody:
      '\\[ f^*(y) = \\sup_{x \\in \\text{dom } f} \\big(\\langle y, x \\rangle - f(x)\\big), \\qquad M_{\\lambda f}(x) = \\inf_u \\left\\{ f(u) + \\frac{1}{2\\lambda}\\|u - x\\|_2^2 \\right\\} \\]',
    comparisonTitle: 'Table 1.1: First-Order Convergence Rates',
    comparisonRows: [
      ['Subgradient Method', '$O(1/\\sqrt{k})$ rate for general Lipschitz convex functions', 'Sec. 1.3'],
      ['Nesterov Accelerated', 'Optimal $O(1/k^2)$ rate on $L$-smooth convex landscapes', 'Sec. 2.1'],
      ['L-BFGS Quasi-Newton', 'Superlinear curvature capture on moderate dimensions', 'Sec. 4.2'],
    ],
    chapterTwoTitle: 'Mirror Descent on Probability Simplices',
    chapterTwoBody:
      'Replacing Euclidean squared distance with Kullback-Leibler Bregman divergences naturally yields multiplicative weight updates scaling logarithmically with feature dimension.',
  },
  {
    id: 'bk-classic-hardcover',
    name: 'Classic Editorial Literary Edition',
    description: 'Timeless monochrome book typography with centered title header, Roman chapter styling, and epigraph.',
    category: 'Book • Classic Prose',
    style: 'classic-novel',
    accentHex: '#1F2937',
    secondaryHex: '#F9FAFB',
    seriesLabel: 'THE EDITORIAL COLLECTED EDITIONS',
    bookTitle: 'The Architecture of Silent Machines',
    authorLine: 'Ananya Deshmukh',
    chapterNumberLabel: 'CHAPTER I',
    chapterTitle: 'Letters from the Clockwork Foundry',
    epigraphQuote: 'Craft endures long after the noise of hurried fashion falls quiet.',
    epigraphSource: 'Foundry Notebooks, 1928',
    leadParagraph:
      'Before steel towers lined the harbor mist, watchmakers along the eastern canal measured time not by electrical pulses, but by the patient tension of coiled brass springs and hand-lapped sapphire bearings. Every gear carried the subtle signature file mark of its maker.',
    bodyParagraphOne:
      'When electric telegraph lines first bridged two port cities separated by mountain ranges, skeptics marveled not at the wire itself, but at how synchronized timetables altered ordinary human expectation forever.',
    calloutTitle: 'Editorial Note: Margin Annotation Tradition',
    calloutBody:
      'Early mechanical printers reserved generous inner and outer page margins not merely for visual poise, but so scholars could converse directly with the text in ink.',
    sectionTwoTitle: 'The Discipline of Precision Instruments',
    bodyParagraphTwo:
      'Through shifting centuries of industrial craft, the tools grew smaller and swifter while the fundamental tension stayed unchanged: balancing complexity of mechanism against clarity of purpose.',
    formulaOrListingTitle: 'Chronometer Calibration Ratio (Archival Ledger)',
    formulaOrListingBody:
      '{\\small\\itshape Deviation per solar cycle stayed within $\\pm 0.4$ seconds across temperature swings from $4^\\circ\\text{C}$ to $32^\\circ\\text{C}$ after bimetallic balance compensation.}',
    comparisonTitle: 'Historical Printing Milestones',
    comparisonRows: [
      ['Movable Metal Type', 'Standardized folio signatures and running headers', 'Ch. I'],
      ['Linotype Composition', 'High-speed newspaper and monograph publishing', 'Ch. IV'],
      ['Digital TeX Typesetting', 'Knuth-Plass optimal line-breaking boxes and glue', 'Ch. VII'],
    ],
    chapterTwoTitle: 'Of Knuth, Boxes, and Optical Kerning',
    chapterTwoBody:
      'Centuries after the foundry era, Donald Knuth formalized the aesthetic rules of movable lead into mathematical penalty optimization, preserving classic typography for digital manuscripts.',
  },
  {
    id: 'bk-ml-field-manual',
    name: 'Deep Learning & AI Field Manual',
    description: 'Violet technical manual covering Transformer attention math, scaling laws, and memory benchmarks.',
    category: 'Book • AI/ML Book',
    style: 'field-manual',
    accentHex: '#6D28D9',
    secondaryHex: '#F5F3FF',
    seriesLabel: 'MODERN AI FIELD MANUAL',
    bookTitle: 'Transformers Inside Out: Inference & Alignment',
    authorLine: 'Siddharth Verma',
    chapterNumberLabel: 'CHAPTER 01',
    chapterTitle: 'Attention Mechanics, KV Caching & Quantization',
    epigraphQuote: 'Hardware-aware algorithmic design unlocks orders of magnitude more intelligence than scaling flops blindly.',
    epigraphSource: 'Systems ML Review',
    leadParagraph:
      'Autoregressive transformer decoding operates in two starkly different hardware regimes: compute-bound prompt prefill and memory-bandwidth-bound token generation. Understanding this transition explains why KV-cache compression dominates real-world serving costs.',
    bodyParagraphOne:
      'Grouped-Query Attention (GQA) shares key-value projection heads across multiple query groups, trimming memory footprint sharply while preserving multi-head representational richness.',
    calloutTitle: 'Engineering Tip: PagedAttention Memory Allocation',
    calloutBody:
      'Storing KV states in contiguous fixed-size blocks wastes up to 60\\% of VRAM due to internal fragmentation. Virtual memory paging packs concurrent user requests tightly near 96\\% utilization.',
    sectionTwoTitle: 'Scaled Dot-Product Mechanics',
    bodyParagraphTwo:
      'FlashAttention fuses softmax normalization inside SRAM tiles so large $N \\times N$ attention matrices never materialize in slow HBM global GPU memory.',
    formulaOrListingTitle: 'Multi-Head Causal Self-Attention Tensor Identity',
    formulaOrListingBody:
      '\\[ \\text{Attention}(Q, K, V) = \\text{softmax}\\left(\\frac{Q K^\\top}{\\sqrt{d_k}} + M_{\\text{causal}}\\right) V \\]',
    comparisonTitle: 'Table 1.1: LLM Inference Optimizations',
    comparisonRows: [
      ['Multi-Head Naive', 'High KV bandwidth pressure per decoded token', 'Ch. 2'],
      ['Grouped-Query (GQA-8)', '8x smaller KV footprint with minimal perplexity shift', 'Ch. 3'],
      ['FP8 KV + Speculative', '2.8x throughput boost with exact distribution verify', 'Ch. 6'],
    ],
    chapterTwoTitle: 'Retrieval Grounding & Tool-Calling Loops',
    chapterTwoBody:
      'Combining parametric weights with transactional RAG retrieval grounds outputs in verifiable workspace records and keeps domain updates instant without retraining.',
  },
  {
    id: 'bk-algorithms-compendium',
    name: 'Algorithms & Data Structures Book',
    description: 'Teal competitive & systems algorithms volume with recurrences, complexity tables, and proof boxes.',
    category: 'Book • Algorithms',
    style: 'graduate-monograph',
    accentHex: '#0F766E',
    secondaryHex: '#F0FDFA',
    seriesLabel: 'ALGORITHMIC COMPENDIUM SERIES',
    bookTitle: 'Data Structures & Graph Algorithms in Practice',
    authorLine: 'Karan Mehta',
    chapterNumberLabel: 'CHAPTER 01',
    chapterTitle: 'Amortized Analysis & Dynamic Graph Connectivity',
    epigraphQuote: 'Simple structures with deep invariants routinely outperform clever optimizations lacking worst-case bounds.',
    epigraphSource: 'Robert Tarjan',
    leadParagraph:
      'Amortized complexity measures average operation cost across worst-case sequences rather than judging isolated spikes prematurely. Potential-function proofs certify fast average runtime across resizing hash tables, Fibonacci heaps, and splay trees.',
    bodyParagraphOne:
      'By associating non-negative stored credit $\\Phi(D_i)$ with data structure invariants, expensive occasional rebuilds are prepaid cleanly by preceding cheap steps.',
    calloutTitle: 'Invariant Proof: Path Compression + Union by Rank',
    calloutBody:
      'Disjoint-Set Forests require only $O(m \\alpha(n))$ time over $m$ queries, where inverse Ackermann $\\alpha(n) \\le 4$ for every physically conceivable input size.',
    sectionTwoTitle: 'Potential Method Formulation',
    bodyParagraphTwo:
      'Designing compact pointer layouts inside contiguous arrays harnesses CPU L1 cache prefetching far better than scattered heap nodes.',
    formulaOrListingTitle: 'Amortized Cost Telescope Identity',
    formulaOrListingBody:
      '\\[ \\hat{c}_i = c_i + \\Phi(D_i) - \\Phi(D_{i-1}) \\implies \\sum_{i=1}^m c_i = \\sum_{i=1}^m \\hat{c}_i + \\Phi(D_0) - \\Phi(D_m) \\]',
    comparisonTitle: 'Table 1.1: Priority Queue Complexity Bounds',
    comparisonRows: [
      ['Binary Array Heap', 'Cache-friendly $O(\\log n)$ push/pop; simple indexing', 'Sec. 2.1'],
      ['Binomial / Pairing', '$O(1)$ amortized decrease-key for Dijkstra graphs', 'Sec. 3.4'],
      ['Radix / Van Emde Boas', '$O(\\log \\log U)$ integer keys for bounded weights', 'Sec. 5.2'],
    ],
    chapterTwoTitle: 'Shortest Paths, Negative Cycles & Flows',
    chapterTwoBody:
      'Max-flow min-cut duality reduces bipartite matching, scheduling, and network capacity problems cleanly into level-graph Dinic augmentations.',
  },
  {
    id: 'bk-architecture-patterns',
    name: 'Cloud Architecture & Patterns Guide',
    description: 'Ocean blue software architecture handbook with event-driven tradeoff tables and callouts.',
    category: 'Book • Architecture',
    style: 'tech-handbook',
    accentHex: '#0369A1',
    secondaryHex: '#F0F9FF',
    seriesLabel: 'CLOUD ARCHITECTURE PLAYBOOK',
    bookTitle: 'Event-Driven Systems & Clean Modular Monoliths',
    authorLine: 'Vikram Deshmukh',
    chapterNumberLabel: 'CHAPTER 01',
    chapterTitle: 'Boundaries First: Monoliths, Outboxes & Queues',
    epigraphQuote: 'Make the deployment boundary serve operational scale, not premature organizational vanity.',
    epigraphSource: 'Production Architecture Notes',
    leadParagraph:
      'Splitting early systems into dozens of network microservices before stabilizing domain seams turns simple schema changes into multi-repo lockstep deployments. Disciplined modular monoliths achieve clean isolation inside single atomic database transactions.',
    bodyParagraphOne:
      'When external side effects such as search indexing or email dispatch are required, the Transactional Outbox guarantees zero lost events even if brokers flicker offline.',
    calloutTitle: 'Architecture Rule: Modular First, Distributed When Measured',
    calloutBody:
      'Isolate feature modules via explicit TypeScript facade contracts first. Extract standalone services only when independent scaling profiles or burst isolation justify network RPC overhead.',
    sectionTwoTitle: 'Idempotent Consumers & Dead-Letter Queues',
    bodyParagraphTwo:
      'At-least-once delivery queues assume consumers handle duplicate payloads gracefully via deterministic idempotency keys.',
    formulaOrListingTitle: 'Reliability Formula for Cascading Dependencies',
    formulaOrListingBody:
      '\\[ A_{\\text{chain}} = \\prod_{i=1}^k A_i \\quad \\text{(Synchronous chain degrades exponentially with } k \\text{ hops)} \\]',
    comparisonTitle: 'Table 1.1: Inter-Module Communication',
    comparisonRows: [
      ['In-Process Facade', 'Zero serialization; single SQL transaction ACID rollback', 'Ch. 2'],
      ['PostgreSQL Outbox', 'Durable async indexing via same DB commit log', 'Ch. 4'],
      ['SSE Streaming Endpoint', 'Zero-polling real-time LLM & status event delivery', 'Ch. 7'],
    ],
    chapterTwoTitle: 'Observability, Circuit Breakers & Graceful Fallbacks',
    chapterTwoBody:
      'Every external AI, payment, or mail integration must wrap timeouts cleanly and degrade to deterministic local fallbacks whenever upstream APIs stall.',
  },
  {
    id: 'bk-minimal-essay-series',
    name: 'Minimalist Swiss Design Monograph',
    description: 'High-contrast monochrome essay book with structured grid typography and editorial annotations.',
    category: 'Book • Design',
    style: 'graduate-monograph',
    accentHex: '#171D16',
    secondaryHex: '#F4F4F5',
    seriesLabel: 'ESSAYS ON VISUAL CLARITY',
    bookTitle: 'Grid Systems & Functional Digital Typography',
    authorLine: 'Maya Nair',
    chapterNumberLabel: 'ESSAY 01',
    chapterTitle: 'Silence, Proportion, and Spatial Rhythm',
    epigraphQuote: 'Typography exists to honor content, never to entertain itself at the reader\'s expense.',
    epigraphSource: 'Robert Bringhurst',
    leadParagraph:
      'Great interfaces feel effortless because visual weight communicates hierarchy before a user reads a single sentence. Stripping decorative borders allows alignment, subtle surface contrast, and clean typographic scale to guide attention cleanly.',
    bodyParagraphOne:
      'Josef Muller-Brockmann demonstrated that strict modular column grids turn complex data sheets into calm, scannable compositions across posters and technical books alike.',
    calloutTitle: 'Rule of Visual Restraint',
    calloutBody:
      'Reserve strong accent hues strictly for primary calls-to-action or error diagnostics. Neutral surface elevation separates containers far better than heavy borders.',
    sectionTwoTitle: 'Typographic Measure & Line Height',
    bodyParagraphTwo:
      'Optimal prose lines span 55 to 75 characters with 1.4x–1.55x line height so eye sweeps return to the left rail without skipping rows.',
    formulaOrListingTitle: 'Modular Ratio & Paper Proportions',
    formulaOrListingBody:
      '\\[ \\text{ISO A4 Ratio} = \\sqrt{2} : 1 \\approx 1.414 \\quad (210\\text{ mm} \\times 297\\text{ mm}) \\]',
    comparisonTitle: 'Grid Typographic Benchmarks',
    comparisonRows: [
      ['Display Heading', 'Tight tracking (-0.02em) with high contrast weight', 'Pt. I'],
      ['Editorial Body', '60-68ch column width for effortless long-form scanning', 'Pt. II'],
      ['Tabular Numerals', 'Monospaced figures aligned vertically inside financial columns', 'Pt. III'],
    ],
    chapterTwoTitle: 'Color Systems Across Light & Dark Surfaces',
    chapterTwoBody:
      'True dark interfaces avoid pure #000000 void contrast in favor of layered charcoal elevations paired with muted emerald accents.',
  },
  {
    id: 'bk-startup-playbook',
    name: 'Startup Engineering & Product Playbook',
    description: 'Emerald green founder/operator book chapter with GTM frameworks, SaaS KPI table, and action callouts.',
    category: 'Book • Product/Startup',
    style: 'tech-handbook',
    accentHex: '#059669',
    secondaryHex: '#ECFDF5',
    seriesLabel: 'THE BUILDER PLAYBOOK',
    bookTitle: 'Zero to Product-Market Fit for AI Platforms',
    authorLine: 'Rohan Kapoor',
    chapterNumberLabel: 'CHAPTER 01',
    chapterTitle: 'Finding Acute Pain Before Writing Infrastructure',
    epigraphQuote: 'Make something ten users love obsessively before optimizing for ten thousand strangers.',
    epigraphSource: 'Paul Graham',
    leadParagraph:
      'Engineering founders routinely over-invest in multi-region Kubernetes clusters before validating whether five real job seekers or operators complete the core workflow cleanly without assistance. Speed of feedback beats premature scale every week.',
    bodyParagraphOne:
      'Instrument the single aha-moment action first—such as compiling a zero-error ATS resume PDF or completing one realistic mock interview—and remove every unnecessary friction step.',
    calloutTitle: 'Operator Checklist: Weekly Validation Cadence',
    calloutBody:
      'Talk directly to 5 active users weekly, watch unscripted sessions, fix the top onboarding blocker within 48 hours, and verify activation lift quantitatively.',
    sectionTwoTitle: 'Unit Economics for AI Applications',
    bodyParagraphTwo:
      'Deterministic local matching (`<5ms`) paired with smart prompt caching cuts LLM inference spend by 60–80\\% while feeling instantaneous.',
    formulaOrListingTitle: 'SaaS Retention & Activation Leverage',
    formulaOrListingBody:
      '\\[ \\text{Net Dollar Retention} = \\frac{\\text{ARR}_{\\text{start}} + \\text{Expansion} - \\text{Churn}}{\\text{ARR}_{\\text{start}}} \\times 100\\% \\]',
    comparisonTitle: 'Table 1.1: Stage Metrics Thresholds',
    comparisonRows: [
      ['Day-1 Activation', '>45\\% complete primary export or core workflow', 'Ch. 2'],
      ['30-Day Retention', 'Organic repeat usage driven by streaks & job pipeline', 'Ch. 4'],
      ['Gross Margin (AI)', '>72\\% after hybrid local intent routing & RAG cache', 'Ch. 6'],
    ],
    chapterTwoTitle: 'Pricing, Distribution & Compounding Loops',
    chapterTwoBody:
      'Word-of-mouth growth accelerates when generated outputs (shared templates, portfolios, interview scores) showcase authentic utility cleanly.',
  },
  {
    id: 'bk-math-lecture-vol',
    name: 'Linear Algebra & Calculus Book',
    description: 'Navy university mathematics textbook chapter with theorem boxes, spectral decompositions, and problem sets.',
    category: 'Book • Mathematics',
    style: 'graduate-monograph',
    accentHex: '#1E3A8A',
    secondaryHex: '#EFF6FF',
    seriesLabel: 'UNIVERSITY MATHEMATICS LECTURES',
    bookTitle: 'Applied Linear Algebra & Spectral Analysis',
    authorLine: 'Dr. Arvind Narayanan',
    chapterNumberLabel: 'CHAPTER 01',
    chapterTitle: 'Singular Value Decomposition & Low-Rank Geometry',
    epigraphQuote: 'Linear algebra is the silent engine behind every bridge, search ranker, and neural network.',
    epigraphSource: 'Gilbert Strang',
    leadParagraph:
      'Every real matrix $A \\in \\mathbb{R}^{m \\times n}$ maps the unit hypersphere into a hyper-ellipse whose orthogonal principal axes correspond directly to singular vectors. Truncating tiny singular values unlocks optimal compressed approximations cleanly.',
    bodyParagraphOne:
      'Unlike eigendecomposition, SVD exists universally for rectangular matrices of arbitrary rank, powering PCA dimensionality reduction, semantic embeddings, and pseudoinverse solvers.',
    calloutTitle: 'Theorem 1.1 (Eckart-Young-Mirsky Optimal Approximation)',
    calloutBody:
      'Among all rank-$k$ matrices $B$, the truncated SVD $A_k = \\sum_{i=1}^k \\sigma_i u_i v_i^\\top$ uniquely minimizes both spectral and Frobenius approximation errors: $\\|A - A_k\\|_F^2 = \\sum_{i > k} \\sigma_i^2$.',
    sectionTwoTitle: 'Four Fundamental Subspaces',
    bodyParagraphTwo:
      'Orthogonal complements link row space to nullspace and column space to left nullspace, characterizing exact vs. least-squares solutions.',
    formulaOrListingTitle: 'Reduced SVD & Moore-Penrose Pseudoinverse',
    formulaOrListingBody:
      '\\[ A = U \\Sigma V^\\top, \\qquad A^+ = V \\Sigma^+ U^\\top, \\qquad \\hat{x}_{\\text{LS}} = A^+ b \\]',
    comparisonTitle: 'Table 1.1: Matrix Factorizations Guide',
    comparisonRows: [
      ['QR (Householder)', 'Numerically stable least-squares regression & Gram-Schmidt', 'Ch. 2'],
      ['Cholesky ($L L^\\top$)', '2x faster symmetric positive-definite Gaussian solves', 'Ch. 3'],
      ['Full / Randomized SVD', 'Rank-deficient compression and embedding dimensionality', 'Ch. 5'],
    ],
    chapterTwoTitle: 'Positive Semidefinite Matrices & Kernel Geometry',
    chapterTwoBody:
      'Symmetric PSD covariance matrices define valid inner products in reproducing kernel Hilbert spaces, guaranteeing global optima in quadratic forms.',
  },
  {
    id: 'bk-organic-chemistry',
    name: 'Science & Chemistry Reference Book',
    description: 'Amber-accented laboratory reference volume covering thermodynamics, kinetics, and safety notes.',
    category: 'Book • Natural Science',
    style: 'field-manual',
    accentHex: '#B45309',
    secondaryHex: '#FFFBEB',
    seriesLabel: 'PHYSICAL & CHEMICAL SCIENCES SERIES',
    bookTitle: 'Chemical Kinetics, Catalysis & Equilibrium',
    authorLine: 'Dr. Kavita Iyer',
    chapterNumberLabel: 'CHAPTER 01',
    chapterTitle: 'Transition States & Catalytic Free Energy Barriers',
    epigraphQuote: 'Thermodynamics determines where a reaction wishes to settle; kinetics dictates whether we live to see it.',
    epigraphSource: 'Physical Chemistry Lecture I',
    leadParagraph:
      'While negative Gibbs free energy $\\Delta G < 0$ predicts spontaneous reaction feasibility, high activation barriers can lock metastable molecules unchanged for centuries at room temperature. Catalysts lower transition-state enthalpy without altering equilibrium ratios.',
    bodyParagraphOne:
      'Surface adsorption on heterogeneous metal nanoparticles stabilizes reactive intermediates across multi-step hydrogenation and reforming cycles.',
    calloutTitle: 'Laboratory Safety Protocol: Exothermic Runaways',
    calloutBody:
      'Verify thermal dissipation rates prior to scaling batch reactants beyond 100 mL; cooling capacity scales with surface area ($r^2$) whereas heat release scales with volume ($r^3$).',
    sectionTwoTitle: 'Eyring Transition-State Rate Law',
    bodyParagraphTwo:
      'Temperature dependence follows Arrhenius scaling across moderate thermal intervals, enabling clean extraction of activation entropy.',
    formulaOrListingTitle: 'Gibbs Activation Free Energy Relationship',
    formulaOrListingBody:
      '\\[ k(T) = \\frac{\\kappa k_B T}{h} \\exp\\left(-\\frac{\\Delta G^\\ddagger}{R T}\\right) = A e^{-E_a / RT} \\]',
    comparisonTitle: 'Table 1.1: Catalytic Activation Profiles',
    comparisonRows: [
      ['Uncatalyzed Gas Phase', 'High thermal barrier; slow yield at $300\\text{ K}$', 'Sec. 1.2'],
      ['Homogeneous Organometallic', 'High chiral selectivity in liquid solvent phase', 'Sec. 3.1'],
      ['Zeolite Heterogeneous', 'Rapid catalyst separation and thermal robustness', 'Sec. 4.4'],
    ],
    chapterTwoTitle: 'Enzyme Kinetics & Michaelis-Menten Saturation',
    chapterTwoBody:
      'Biological catalysts achieve billion-fold rate accelerations at physiological pH via electrostatic pre-organization inside active binding pockets.',
  },
  {
    id: 'bk-history-chronicle',
    name: 'Modern Computing Chronicle',
    description: 'Plum editorial book format blending historical narrative, archival callouts, and milestone tables.',
    category: 'Book • History & Essays',
    style: 'editorial-showcase',
    accentHex: '#7E22CE',
    secondaryHex: '#FAF5FF',
    seriesLabel: 'ANNALS OF COMPUTATION',
    bookTitle: 'From Vacuum Tubes to Photonic Compilers',
    authorLine: 'Neha Choudhary',
    chapterNumberLabel: 'PART ONE',
    chapterTitle: 'The Birth of Stored-Program Architectures',
    epigraphQuote: 'Any sufficiently clean abstraction looks indistinguishable from magic until you read its assembly trace.',
    epigraphSource: 'Archive Reflections',
    leadParagraph:
      'Early mechanical calculators required physical plugboard rewiring whenever engineers switched between artillery tables and Fourier series. Treating instructions as mutable integers inside the same addressable memory unlocked modern general-purpose computing.',
    bodyParagraphOne:
      'Within two decades, symbolic assemblers and Grace Hopper\'s early compilers freed human programmers from memorizing octal opcodes, sparking the software engineering profession.',
    calloutTitle: 'Archival Note: Grace Hopper\'s 1952 Compiler Vision',
    calloutBody:
      'Critics insisted computers could only perform arithmetic until early A-0 linker experiments proved machines could reliably translate mathematical prose into optimized machine code.',
    sectionTwoTitle: 'Hardware Waves & Software Abstractions',
    bodyParagraphTwo:
      'Whenever transistor density hit thermal walls, architectural shifts toward multi-core caches and specialized accelerators kept computational progress advancing.',
    formulaOrListingTitle: 'Amdahl Parallel Speedup Bound',
    formulaOrListingBody:
      '\\[ S_{\\text{latency}}(s) = \\frac{1}{(1 - p) + \\frac{p}{s}} \\quad \\text{(Serial fraction } (1-p) \\text{ caps asymptotic gains)} \\]',
    comparisonTitle: 'Turning-Point Computing Eras',
    comparisonRows: [
      ['Stored-Program Mainframes', 'Unified memory for instructions and floating data', '1945--65'],
      ['Unix & Portable C', 'Portable kernels and composable pipe tools', '1970--90'],
      ['Cloud & AI Accelerators', 'High-throughput parallel tensor compute fabrics', '2010--26'],
    ],
    chapterTwoTitle: 'Unix Philosophy & Composability Across Decades',
    chapterTwoBody:
      'Writing small single-purpose tools communicating over structured streams allowed Unix utilities engineered fifty years ago to thrive untouched in modern containers.',
  },
  {
    id: 'bk-security-redteam',
    name: 'AppSec & Red-Team Field Guide',
    description: 'Deep crimson dark-accent security book with threat breakdown tables, hardening rules, and audit equations.',
    category: 'Book • Cybersecurity',
    style: 'tech-handbook',
    accentHex: '#991B1B',
    secondaryHex: '#FEF2F2',
    seriesLabel: 'PRACTICAL APPLICATION SECURITY',
    bookTitle: 'Hardening Modern APIs Against Abuse',
    authorLine: 'Tanvi Deshpande',
    chapterNumberLabel: 'CHAPTER 01',
    chapterTitle: 'Eliminating Injection, SSRF & Traversal Surfaces',
    epigraphQuote: 'Security bugs hide in the unstated assumptions between parser boundaries.',
    epigraphSource: 'OWASP Field Manual',
    leadParagraph:
      'Every external boundary—whether a JSON payload, a `.zip` archive uploaded by an end user, or a URL preview fetcher—represents an untrusted state machine. Defending production servers requires normalizing inputs strictly into canonical representations prior to validation.',
    bodyParagraphOne:
      'Checking raw filenames with naive substring checks (`includes("..")`) routinely breaks against URL-encoded slashes or mixed Windows separators; enforce canonical path splitting instead.',
    calloutTitle: 'Hardening Rule: Sandbox Untrusted Subprocesses',
    calloutBody:
      'Whenever invoking external converters or TeX engines, isolate temp working directories per request, strip shell interpolation via `execFile`, and disable shell-escape directives.',
    sectionTwoTitle: 'Defense-in-Depth Validation',
    bodyParagraphTwo:
      'Validate binary headers by magic bytes (`%PDF-`, `ZIP PK 0x50 0x4B`) rather than trusting client-supplied `Content-Type` headers.',
    formulaOrListingTitle: 'Path Canonicalization Guard Invariant',
    formulaOrListingBody:
      '{\\small\\ttfamily normalize(raw) -> reject null/drive/dot-dot segments -> restrict extension allowlist -> resolve inside mkdtemp}',
    comparisonTitle: 'Table 1.1: Common Boundary Hardening',
    comparisonRows: [
      ['ZIP / Archive Uploads', 'Inflate bomb caps + dot-dot central directory rejection', 'Ch. 2'],
      ['Auth Brute Force', 'Atomic multi-bucket Postgres RPC + adaptive Turnstile', 'Ch. 4'],
      ['XSS / Link Schemes', 'Allow only `https:`, `http:`, `mailto:` & base64 raster checks', 'Ch. 6'],
    ],
    chapterTwoTitle: 'Row-Level Security & Multi-Tenant AI RAG Isolation',
    chapterTwoBody:
      'Never rely solely on application filters in shared vector tables; enforce `user\\_id = auth.uid()` directly inside PostgreSQL RLS and SECURITY DEFINER retrieval functions.',
  },
  {
    id: 'bk-frontend-craft',
    name: 'Design Systems & Frontend Book',
    description: 'Terracotta frontend engineering guide covering design tokens, state architecture, and accessibility.',
    category: 'Book • Frontend Craft',
    style: 'field-manual',
    accentHex: '#C2410C',
    secondaryHex: '#FFF7ED',
    seriesLabel: 'MODERN WEB ARCHITECTURE',
    bookTitle: 'Scalable UI Systems in React & TypeScript',
    authorLine: 'Maya Nair',
    chapterNumberLabel: 'CHAPTER 01',
    chapterTitle: 'Predictable State, Code Splitting & Fluid Motion',
    epigraphQuote: 'Fast software feels trustworthy because it respects human rhythm and zero-jank responsiveness.',
    epigraphSource: 'Frontend Craft Notes',
    leadParagraph:
      'Feature-rich web applications degrade quickly when massive third-party viewers like PDF workers load eagerly on the landing route. Separating marketing pages from lazy-loaded studio chunks keeps initial bundles lean while preserving near-instant transitions.',
    bodyParagraphOne:
      'Normalizing UI tokens (`primary`, `surface-container`, `outline-variant`) across CSS variables eliminates dark-mode contrast drift and centralizes theme updates.',
    calloutTitle: 'Performance Rule: Lazy Heavy Viewers Behind Suspense',
    calloutBody:
      'Defer heavy binary decoders (`pdfjs-dist`, canvas analyzers) via dynamic `React.lazy()` routes so authentication and home views stay sub-second even on 3G links.',
    sectionTwoTitle: 'Accessible Interactive Controls',
    bodyParagraphTwo:
      'Semantic `role="tablist"`, keyboard shortcuts (`Ctrl+Enter`, `Esc`), and clear focus rings turn power tools into effortless workflows.',
    formulaOrListingTitle: 'Web Vitals Engineering Targets',
    formulaOrListingBody:
      '\\[ \\text{LCP} < 1.8\\text{ s}, \\quad \\text{INP} < 100\\text{ ms}, \\quad \\text{CLS} < 0.05 \\]',
    comparisonTitle: 'Table 1.1: State Boundaries in React Apps',
    comparisonRows: [
      ['Server Cache (RTK Query)', 'Tag invalidation & optimistic UI patching for API state', 'Ch. 2'],
      ['Undo/Redo History Slice', 'Bounded 40-snapshot document stacks with instant restore', 'Ch. 4'],
      ['Command Event Bus', 'Sub-5ms cross-route pub/sub queuing for voice actions', 'Ch. 8'],
    ],
    chapterTwoTitle: 'Building Zero-Scroll Jank Resizable Panels',
    chapterTwoBody:
      'Temporarily pausing CSS width transitions while dragging pointer edges keeps 120Hz frame pacing locked tightly to cursor coordinates.',
  },
  {
    id: 'bk-economics-policy',
    name: 'Economics & Policy Treatise',
    description: 'Slate quantitative policy monograph with macro equilibrium models, elasticity matrix, and formal structure.',
    category: 'Book • Economics',
    style: 'classic-novel',
    accentHex: '#334155',
    secondaryHex: '#F8FAFC',
    seriesLabel: 'QUANTITATIVE POLICY MONOGRAPHS',
    bookTitle: 'Monetary Frameworks & Labor Productivity',
    authorLine: 'Raghavendra Singhania',
    chapterNumberLabel: 'CHAPTER 01',
    chapterTitle: 'Inflation Expectations & Supply-Side Shocks',
    epigraphQuote: 'Long-run growth depends overwhelmingly on productivity; monetary rules merely prevent costly nominal detours.',
    epigraphSource: 'Macroeconomics Lecture Notes',
    leadParagraph:
      'Supply-chain bottlenecks and energy price spikes present central banks with stark short-run tradeoffs between stabilizing output gaps and anchoring inflation expectations. Empirical credibility determines whether temporary price shocks spill over into multi-year wage indexing.',
    bodyParagraphOne:
      'Panel econometrics across 34 industrial economies reveal that transparent forward policy rules shorten disinflation episodes markedly compared to discretionary rate pivots.',
    calloutTitle: 'Policy Benchmark: Taylor Rule Reaction Baseline',
    calloutBody:
      'Responding more than one-for-one ($\\phi_\\pi > 1$) to persistent core inflation prevents falling real policy rates from amplifying demand instability.',
    sectionTwoTitle: 'Dynamic Equilibrium Model',
    bodyParagraphTwo:
      'Forward-looking pricing curves link current marginal costs and discounted future output paths cleanly.',
    formulaOrListingTitle: 'New Keynesian Phillips Curve Relation',
    formulaOrListingBody:
      '\\[ \\pi_t = \\beta \\mathbb{E}_t[\\pi_{t+1}] + \\kappa x_t + u_t, \\qquad i_t = r^* + \\phi_\\pi (\\pi_t - \\pi^*) + \\phi_y x_t \\]',
    comparisonTitle: 'Table 1.1: Empirical Policy Regimes',
    comparisonRows: [
      ['Flexible Inflation Target', 'Low inflation variance with moderate output buffer', 'Sec. 1.2'],
      ['Nominal GDP Level Path', 'Automatic makeup following severe supply contractions', 'Sec. 3.1'],
      ['Fiscal Rule + Capex', 'Offsets cyclical troughs while shielding public R\\&D', 'Sec. 5.3'],
    ],
    chapterTwoTitle: 'Skill-Biased Technological Change & Wage Dispersion',
    chapterTwoBody:
      'Analyzing automation impacts across task-level census datasets isolates where AI tools complement junior workers versus displacing routine administration.',
  },
  {
    id: 'bk-poetry-anthology',
    name: 'Modern Anthology & Verse Volume',
    description: 'Forest green framed literary anthology spread with paired verse, commentary margin notes, and table.',
    category: 'Book • Literature',
    style: 'editorial-showcase',
    accentHex: '#065F46',
    secondaryHex: '#ECFDF5',
    seriesLabel: 'BILINGUAL LITERARY ANTHOLOGY',
    bookTitle: 'Monsoon Letters & Collected Verses',
    authorLine: 'Zoya Khan',
    chapterNumberLabel: 'FOLIO I',
    chapterTitle: 'The River Crossing & Commentary',
    epigraphQuote: 'Every language carries a distinct cadence of memory; translation is building a bridge without sinking either bank.',
    epigraphSource: 'Foreword on Craft',
    leadParagraph:
      'Rain arrives along the western ghats not quietly, but with sudden brass percussion across tiled courtyards and stone railway platforms. In this opening folio, original lyric stanzas sit alongside critical notes exploring meter, alliteration, and seasonal imagery.',
    bodyParagraphOne:
      'Keeping line lengths disciplined preserves stanza symmetry across facing pages while footnotes illuminate regional idioms for international readers.',
    calloutTitle: 'Poetics Note: Meter & Enjambment Balance',
    calloutBody:
      'Line breaks function as breath punctuation; pausing at unexpected nouns sharpens visual contrast far better than heavy end punctuation.',
    sectionTwoTitle: 'Selected Stanza & Structural Analysis',
    bodyParagraphTwo:
      'Read aloud, alternating short three-beat phrases with expansive seven-beat lines recreates the steady swell and recede of coastal tides.',
    formulaOrListingTitle: 'Opening Quartet — Monsoon Platforms',
    formulaOrListingBody:
      '{\\small\\itshape Lantern light fractures across damp basalt stone, / Distant iron whistles answer thunder over ridge, / Blank pages open wide beneath warm cedar lamp, / Waiting for first ink to name the coming storm.}',
    comparisonTitle: 'Folio Structure & Edition Map',
    comparisonRows: [
      ['Folio I: Monsoon Platforms', 'Twelve lyric poems + rhythmic scansion commentary', 'pp. 1--28'],
      ['Folio II: Night Trains', 'Epistolary prose-poems and archival sketches', 'pp. 29--64'],
      ['Folio III: Translation Notes', 'Bilingual glossary & acoustic meter appendix', 'pp. 65--92'],
    ],
    chapterTwoTitle: 'Folio II: Essays on Acoustic Cadence',
    chapterTwoBody:
      'When adapting oral meter into printed page geometry, clean whitespace between stanzas honors silent pauses just as musical rests structure symphonies.',
  },
];

export function getBookSeedTemplates(): SeedTemplateRecord[] {
  return BOOK_BLUEPRINTS.map((bp) => {
    const built = buildBookTex(bp);
    return {
      id: bp.id,
      name: bp.name,
      description: bp.description,
      category: bp.category,
      document_kind: 'book',
      thumbnail_url: null,
      tex_source: built.texSource,
      files: built.files,
      entry_file: 'main.tex',
      folders: built.folders,
      accent_hex: bp.accentHex,
      secondary_hex: bp.secondaryHex,
      supports_photo: false,
      is_published: true,
    };
  });
}

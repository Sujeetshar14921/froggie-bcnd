import type { ProjectFile } from '../../types/domain.js';
import type { SeedTemplateRecord } from '../defaultTemplates.js';
import { toCachedTexEquation, toCachedTexText } from './templateTexHelpers.js';

export type ResearchPaperLayoutStyle =
  | 'ieee-two-col'
  | 'acm-split'
  | 'neurips-single'
  | 'springer-lncs'
  | 'elsevier-highlights'
  | 'nature-editorial'
  | 'arxiv-clean';

export interface ResearchPaperBlueprint {
  id: string;
  name: string;
  description: string;
  category: string;
  style: ResearchPaperLayoutStyle;
  accentHex: string;
  secondaryHex: string;
  venueLabel: string;
  paperTitle: string;
  authorsLine: string;
  affiliationLine: string;
  abstractText: string;
  keywordsLine: string;
  introParagraph: string;
  relatedParagraph: string;
  methodSummary: string;
  equationTex: string;
  equationNote: string;
  tableCaption: string;
  tableRows: Array<[string, string, string, string]>;
  experimentNotes: string;
  conclusionText: string;
  referencesList: [string, string, string, string];
  diagramNodes: [string, string, string, string];
}

function buildResearchPaperTex(bp: ResearchPaperBlueprint): {
  texSource: string;
  files: ProjectFile[];
  folders: string[];
} {
  const esc = toCachedTexText;
  const twoCol =
    bp.style === 'ieee-two-col' ||
    bp.style === 'acm-split' ||
    bp.style === 'nature-editorial' ||
    bp.style === 'elsevier-highlights';

  const headerBlock =
    bp.style === 'ieee-two-col' || bp.style === 'acm-split'
      ? [
          '\\begin{center}',
          `  {\\footnotesize\\bfseries\\color{rpAccent} ${esc(bp.venueLabel)}} \\\\[5pt]`,
          `  {\\fontsize{17}{21}\\selectfont\\sffamily ${esc(bp.paperTitle)}} \\\\[6pt]`,
          `  {\\normalsize\\bfseries ${esc(bp.authorsLine)}} \\\\[2pt]`,
          `  {\\footnotesize\\color{rpMuted} ${esc(bp.affiliationLine)}}`,
          '\\end{center}',
          '\\vspace{2pt}\\noindent{\\color{rpAccent}\\rule{\\linewidth}{1.1pt}}\\vspace{6pt}',
        ]
      : bp.style === 'elsevier-highlights' || bp.style === 'nature-editorial'
        ? [
            '\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent,boxrule=0.8pt,arc=2pt,left=8pt,right=8pt,top=6pt,bottom=6pt]',
            `  {\\scriptsize\\bfseries\\color{rpAccent} ${esc(bp.venueLabel)}} \\\\[3pt]`,
            `  {\\fontsize{17}{21}\\selectfont\\sffamily ${esc(bp.paperTitle)}} \\\\[4pt]`,
            `  {\\small ${esc(bp.authorsLine)} \\textemdash{} \\color{rpMuted}${esc(bp.affiliationLine)}}`,
            '\\end{tcolorbox}',
          ]
        : [
            '\\noindent{\\color{rpAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]',
            `{\\scriptsize\\bfseries\\color{rpAccent} ${esc(bp.venueLabel)}} \\\\[3pt]`,
            `{\\fontsize{17}{21}\\selectfont\\sffamily ${esc(bp.paperTitle)}} \\\\[6pt]`,
            `{\\normalsize\\bfseries ${esc(bp.authorsLine)}} \\\\[2pt]`,
            `{\\footnotesize\\color{rpMuted} ${esc(bp.affiliationLine)}}\\\\[4pt]`,
            '\\noindent{\\color{rpAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{6pt}',
          ];

  const abstractBlock =
    bp.style === 'elsevier-highlights'
      ? [
          '\\begin{tcolorbox}[colback=white,colframe=rpMuted!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=5pt,bottom=5pt]',
          `  \\textbf{\\small Abstract:} {\\footnotesize ${esc(bp.abstractText)}} \\\\[3pt]`,
          `  \\textbf{\\scriptsize Index Terms:} {\\scriptsize\\color{rpMuted} ${esc(bp.keywordsLine)}}`,
          '\\end{tcolorbox}',
        ]
      : [
          `\\noindent\\textbf{\\small Abstract\\textemdash{}}{\\footnotesize ${esc(bp.abstractText)}}`,
          '\\vspace{3pt}',
          `\\noindent\\textbf{\\scriptsize Keywords:} {\\scriptsize\\color{rpMuted} ${esc(bp.keywordsLine)}}`,
          '\\vspace{4pt}',
        ];

  const diagramBlock = [
    '\\begin{center}',
    '\\begin{tikzpicture}[scale=0.72, transform shape]',
    `  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (a) at (0,0) {${esc(bp.diagramNodes[0])}};`,
    `  \\node[draw=rpAccent, fill=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (b) at (2.8,0) {${esc(bp.diagramNodes[1])}};`,
    `  \\node[draw=rpAccent, fill=rpSoft, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (c) at (5.6,0) {${esc(bp.diagramNodes[2])}};`,
    `  \\node[draw=rpAccent, fill=rpAccent, text=white, rounded corners=3pt, minimum width=2.2cm, minimum height=0.7cm, font=\\scriptsize\\bfseries] (d) at (8.4,0) {${esc(bp.diagramNodes[3])}};`,
    '  \\draw[->, thick, rpAccent] (a) -- (b);',
    '  \\draw[->, thick, rpAccent] (b) -- (c);',
    '  \\draw[->, thick, rpAccent] (c) -- (d);',
    '\\end{tikzpicture}',
    '\\end{center}',
  ];

  const benchmarkTable = [
    `\\vspace{2pt}\\noindent{\\scriptsize\\bfseries Table 1: ${esc(bp.tableCaption)}}\\vspace{2pt}`,
    '\\begin{center}',
    '{\\scriptsize',
    '\\begin{tabular}{@{}lccc@{}}',
    '\\toprule',
    '\\textbf{Method / Variant} & \\textbf{Primary} & \\textbf{Latency} & \\textbf{Gain} \\\\',
    '\\midrule',
    ...bp.tableRows.map(
      (r) => `${esc(r[0])} & ${esc(r[1])} & ${esc(r[2])} & \\textbf{${esc(r[3])}} \\\\`,
    ),
    '\\bottomrule',
    '\\end{tabular}}',
    '\\end{center}',
  ];

  const methodologyFileContent = [
    '% Modular Methodology & Formulation Section',
    '\\section{Proposed Architecture \\& Formulation}',
    esc(bp.methodSummary),
    '',
    '\\begin{tcolorbox}[colback=rpSoft,colframe=rpAccent!60,boxrule=0.6pt,arc=2pt,left=6pt,right=6pt,top=4pt,bottom=4pt]',
    `  {\\footnotesize\\bfseries Eq. (1):} {\\small\\ttfamily ${toCachedTexEquation(bp.equationTex)}}`,
    '\\end{tcolorbox}',
    `\\noindent{\\footnotesize ${esc(bp.equationNote)}}`,
    '',
    ...(twoCol ? [] : diagramBlock),
    '\\section{Experimental Evaluation}',
    esc(bp.experimentNotes),
    ...benchmarkTable,
  ].join('\n');

  const referencesFileContent = [
    '% Bibliography References',
    '\\section*{References}',
    '\\begin{enumerate}[leftmargin=14pt, itemsep=1.5pt, topsep=2pt]',
    ...bp.referencesList.map((ref) => `  \\item {\\scriptsize ${esc(ref)}}`),
    '\\end{enumerate}',
  ].join('\n');

  const mainLines: string[] = [
    `% Froggie Research Paper Template: ${bp.name}`,
    '\\documentclass[10pt,a4paper]{article}',
    '\\usepackage[top=0.52in,bottom=0.55in,left=0.52in,right=0.52in]{geometry}',
    '\\usepackage{booktabs,enumitem,hyperref,multicol,tcolorbox,tikz,titlesec,xcolor}',
    '',
    `\\definecolor{rpAccent}{HTML}{${bp.accentHex.replace('#', '')}}`,
    `\\definecolor{rpSoft}{HTML}{${bp.secondaryHex.replace('#', '')}}`,
    '\\definecolor{rpMuted}{HTML}{475569}',
    '\\definecolor{rpInk}{HTML}{171D16}',
    '',
    '\\hypersetup{colorlinks=true,linkcolor=rpAccent,urlcolor=rpAccent}',
    '\\titleformat{\\section}{\\small\\bfseries\\color{rpAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{rpAccent!40}\\titlerule[0.5pt]}]',
    '\\titlespacing*{\\section}{0pt}{7pt}{3pt}',
    '\\setlength{\\columnsep}{15pt}',
    '\\setlength{\\parindent}{0pt}',
    '\\setlength{\\parskip}{3pt}',
    '\\pagestyle{empty}',
    '',
    '\\begin{document}',
    '\\color{rpInk}',
    ...headerBlock,
    ...abstractBlock,
    ...(twoCol ? diagramBlock : []),
    twoCol ? '\\begin{multicols}{2}' : '',
    '{\\footnotesize',
    '\\section{Introduction}',
    esc(bp.introParagraph),
    '',
    '\\section{Related Work}',
    esc(bp.relatedParagraph),
    '',
    '\\input{sections/methodology.tex}',
    '',
    '\\section{Conclusion \\& Future Scope}',
    esc(bp.conclusionText),
    '',
    '\\input{sections/references.tex}',
    '}',
    twoCol ? '\\end{multicols}' : '',
    '\\end{document}',
  ].filter((line) => line !== '');

  const texSource = mainLines.join('\n');
  const files: ProjectFile[] = [
    { path: 'main.tex', content: texSource },
    { path: 'sections/methodology.tex', content: methodologyFileContent },
    { path: 'sections/references.tex', content: referencesFileContent },
  ];

  return { texSource, files, folders: ['sections'] };
}

const RESEARCH_PAPER_BLUEPRINTS: ResearchPaperBlueprint[] = [
  {
    id: 'rp-ieee-two-col',
    name: 'IEEE Conference Two-Column',
    description: 'IEEE-inspired two-column engineering paper with system diagram, equations, and benchmark table.',
    category: 'Research Paper • IEEE',
    style: 'ieee-two-col',
    accentHex: '#1E3A8A',
    secondaryHex: '#EFF6FF',
    venueLabel: 'IEEE INTERNATIONAL CONFERENCE ON DISTRIBUTED SYSTEMS (PREPRINT)',
    paperTitle: 'Adaptive Quorum Sharding for Sub-Millisecond Edge Consensus',
    authorsLine: 'Aarav Kulkarni, Maya Nair, and Vikram Deshmukh',
    affiliationLine: 'Department of Computer Science, Institute of Technology • paper@froggie.site',
    abstractText:
      'Geo-distributed state machines often incur tail-latency amplification under asymmetric WAN packet jitter. We present QuorumShard, a dynamic lease-rebalancing protocol that reduces P99 commit latency by 41\\% across five continents while preserving strict serializability without synchronous disk flushes on read paths.',
    keywordsLine: 'Consensus Protocols, Edge Sharding, Tail Latency, Raft Optimization',
    introParagraph:
      'Modern edge compute workloads require linearizable state reads within tens of milliseconds of end-user devices. Static Raft leadership forces cross-region hops during bursty regional traffic shifts. QuorumShard continuously monitors round-trip variance and transfers shard leadership proactively during off-peak epochs.',
    relatedParagraph:
      'Prior work including EPaxos and Flexible Paxos relax read-write quorum intersections. However, both frameworks assume uniform link symmetry and omit lease-expiry hysteresis under transient BGP rerouting events.',
    methodSummary:
      'Each shard maintains a sliding RTT telemetry window $W_k$ over the latest $N=128$ heartbeats and minimizes the expected weighted commit cost:',
    equationTex: '\\mathcal{L}(q) = \\sum_{i \\in Q} w_i \\cdot \\mu_{i}(W_k) + \\lambda \\cdot \\sigma_{\\text{jitter}}(Q)',
    equationNote: 'where $\\mu_i$ tracks median RTT and $\\lambda=0.35$ penalizes high-variance links.',
    tableCaption: 'Multi-Region Commit Benchmark (5 Nodes)',
    tableRows: [
      ['Baseline Raft', '84.2 ms', '192.4 ms', '--'],
      ['Flexible Paxos', '61.5 ms', '141.0 ms', '-26.7\\%'],
      ['QuorumShard (Ours)', '34.8 ms', '78.6 ms', '-59.1\\%'],
    ],
    experimentNotes:
      'We evaluated a 50k ops/s YCSB-A workload across Mumbai, Frankfurt, Virginia, Tokyo, and Singapore nodes under synthetic 35ms WAN jitter spikes.',
    conclusionText:
      'QuorumShard cuts tail commit latency nearly in half with zero safety regressions across 72 hours of chaos testing. Future work integrates Byzantine fault checks.',
    referencesList: [
      'D. Ongaro and J. Ousterhout, "In Search of an Understandable Consensus Algorithm," USENIX ATC, 2014.',
      'H. Howard et al., "Flexible Paxos: Quorum Intersection Revisited," OPODIS, 2016.',
      'M. Corbett et al., "Spanner: Google Globally Distributed Database," ACM TOCS, 2013.',
      'A. Kulkarni et al., "Adaptive Edge Leases at Scale," IEEE ICDCS Workshop, 2026.',
    ],
    diagramNodes: ['Client Write', 'RTT Telemetry', 'Quorum Optimizer', 'Linearizable Commit'],
  },
  {
    id: 'rp-acm-chi',
    name: 'ACM Computing & HCI Paper',
    description: 'ACM two-column publication with empirical user-study metrics, pipeline figure, and structured references.',
    category: 'Research Paper • ACM',
    style: 'acm-split',
    accentHex: '#0F172A',
    secondaryHex: '#F8FAFC',
    venueLabel: 'ACM CHI CONFERENCE ON HUMAN FACTORS IN COMPUTING SYSTEMS',
    paperTitle: 'Low-Friction Voice Command Loops for Live Document Authoring',
    authorsLine: 'Riya Sharma, Rohan Kapoor, and Elena Chen',
    affiliationLine: 'Human-AI Interaction Lab • interaction-lab@froggie.site',
    abstractText:
      'Hands-free voice interfaces in structured editors frequently suffer from 2-second transcription pauses and syntax fragility. We study a sub-10ms deterministic intent cascade paired with Whisper streaming VAD across 42 technical authors writing modular LaTeX manuscripts.',
    keywordsLine: 'Voice User Interfaces, Human-AI Co-Authoring, LaTeX, Low-Latency NLP',
    introParagraph:
      'Document authoring tools remain predominantly mouse-and-keyboard bound, creating accessibility bottlenecks for repetitive navigation and file refactoring tasks. Bridging speech recognition directly to deterministic UI command buses removes LLM round-trip stalls.',
    relatedParagraph:
      'Earlier multimodal IDE assistants relied exclusively on remote transformer inference for every utterance, yielding high median turnaround (1.8s) and frequent file-path hallucinations.',
    methodSummary:
      'Utterances pass through a 600ms ring-buffer VAD detector and a deterministic bilingual matcher before selective escalation to RAG tool calling:',
    equationTex: 'T_{\\text{total}} = p_{\\text{local}} \\cdot T_{\\text{bus}} + (1 - p_{\\text{local}}) \\cdot (T_{\\text{STT}} + T_{\\text{LLM}})',
    equationNote: 'In observed sessions, local hit rate $p_{\\text{local}} = 0.78$ yielded 3.6x faster perceived response.',
    tableCaption: 'Authoring Task Completion (n = 42 Users)',
    tableRows: [
      ['LLM-Only Assistant', '1,940 ms', '81.2\\%', 'Baseline'],
      ['Keyword Macro Bar', '420 ms', '74.5\\%', '+4.6x'],
      ['Hybrid Command Bus', '185 ms', '96.4\\%', '+10.5x'],
    ],
    experimentNotes:
      'Within-subject trials measured NASA-TLX cognitive load across bilingual English/Hinglish file creation, renaming, and section navigation workflows.',
    conclusionText:
      'Local command routing paired with fallback tool calling achieves 96.4\\% task reliability while slashing perceived latency.',
    referencesList: [
      'A. Radford et al., "Robust Speech Recognition via Large-Scale Weak Supervision," ICML, 2023.',
      'S. Card, T. Moran, and A. Newell, "The Psychology of Human-Computer Interaction," 1983.',
      'B. Hartmann et al., "Design Patterns for Voice Multimodal Editing," ACM UIST, 2024.',
      'R. Sharma et al., "Deterministic Voice Command Buses," ACM CHI, 2026.',
    ],
    diagramNodes: ['Mic Pre-Roll', 'VAD Speech Gate', 'Local Matcher', 'Studio Dispatch'],
  },
  {
    id: 'rp-neurips-ml',
    name: 'NeurIPS / ML Conference Preprint',
    description: 'Clean indigo single-column Machine Learning conference format with attention math and ablation study.',
    category: 'Research Paper • AI/ML',
    style: 'neurips-single',
    accentHex: '#4F46E5',
    secondaryHex: '#EEF2FF',
    venueLabel: 'ADVANCES IN NEURAL INFORMATION PROCESSING SYSTEMS (NEURIPS)',
    paperTitle: 'Sparse Reciprocal Routing in Long-Context Mixture-of-Experts',
    authorsLine: 'Siddharth Verma, Linnea Lindholm, and Priya Balasubramanian',
    affiliationLine: 'Foundation Models Group • ml-research@froggie.site',
    abstractText:
      'Routing entropy collapse degrades downstream recall when Mixture-of-Experts decoders scale past 128k tokens. We introduce Reciprocal Token Routing (RTR), a bi-level Sinkhorn load-balancing objective that stabilizes expert utilization under zero-shot extrapolation with negligible FLOP overhead.',
    keywordsLine: 'Mixture-of-Experts, Long Context, Sparse Routing, Scaling Laws',
    introParagraph:
      'Modern reasoning transformers rely on conditional computation to decouple parameter capacity from per-token FLOPs. At ultra-long sequence lengths, naive top-$k$ softmax gating concentrates tokens on fewer than 20\\% of specialists.',
    relatedParagraph:
      'Switch Transformers and Expert-Choice routing mitigate overflow via auxiliary loss weights, yet degrade under variable-length batched decoding.',
    methodSummary:
      'RTR replaces unnormalized router logits $Z \\in \\mathbb{R}^{T \\times E}$ with reciprocal column-normalized assignment scores prior to top-$k$ dispatch:',
    equationTex: '\\tilde{A}_{t,e} = \\frac{\\exp(Z_{t,e}/\\tau)}{\\sum_{e\'} \\exp(Z_{t,e\'}/\\tau)} \\cdot \\left(\\frac{E}{T} \\sum_{t\'} p_{t\',e}\\right)^{-\\alpha}',
    equationNote: 'Temperature $\\tau=0.7$ and damping $\\alpha=0.5$ enforce balanced token load without dropping tokens.',
    tableCaption: '128k Context Needle & Reasoning Benchmarks',
    tableRows: [
      ['Dense 24B Baseline', '68.4\\%', '48 ms/tok', '--'],
      ['Top-2 MoE (Aux Loss)', '71.9\\%', '21 ms/tok', '+3.5\\%'],
      ['RTR-MoE (Ours)', '79.6\\%', '22 ms/tok', '+11.2\\%'],
    ],
    experimentNotes:
      'Evaluated on LongBench, GSM8K-CoT, and multi-hop Needle-in-a-Haystack retrieval across 128k sequence windows on H100 nodes.',
    conclusionText:
      'Reciprocal routing eliminates late-stage expert collapse and consistently lifts multi-document retrieval precision across 128k context spans.',
    referencesList: [
      'W. Fedus, B. Zoph, and N. Shazeer, "Switch Transformers: Scaling to Trillion Parameter Models," JMLR, 2022.',
      'A. Vaswani et al., "Attention Is All You Need," NeurIPS, 2017.',
      'Y. Zhou et al., "Mixture-of-Experts with Expert Choice Routing," NeurIPS, 2022.',
      'S. Verma et al., "Reciprocal Token Routing at 128k Scale," arXiv:2601.04192, 2026.',
    ],
    diagramNodes: ['128k Sequence', 'Router Logits', 'Sinkhorn Norm', 'Top-2 Experts'],
  },
  {
    id: 'rp-springer-lncs',
    name: 'Springer LNCS Academic Paper',
    description: 'Springer Lecture Notes in Computer Science layout with formal definitions, proofs, and algorithmic clarity.',
    category: 'Research Paper • Springer',
    style: 'springer-lncs',
    accentHex: '#1D4ED8',
    secondaryHex: '#EFF6FF',
    venueLabel: 'SPRINGER LECTURE NOTES IN COMPUTER SCIENCE (LNCS VOL. 14820)',
    paperTitle: 'Certified Deterministic Replay for Concurrent WebAssembly Runtimes',
    authorsLine: 'Karan Mehta and Dr. Hanna Weber',
    affiliationLine: 'Formal Verification Lab • lncs-authors@froggie.site',
    abstractText:
      'Reproducing Heisenbugs inside multi-threaded WebAssembly sandboxes requires intercepting shared atomic reads with bounded overhead. We formalize deterministic epoch logging and prove soundness against weak memory reorderings across 40+ benchmark workloads.',
    keywordsLine: 'WebAssembly, Formal Verification, Record-Replay, Deterministic Systems',
    introParagraph:
      'Serverless edge runtimes increasingly host untrusted multi-tenant WebAssembly modules. Auditing transient concurrency failures post-deployment demands bit-exact execution replay.',
    relatedParagraph:
      'Hardware trace tools such as Intel PT introduce gigabyte-scale logs per minute, whereas language-level instrumation historically struggled with lock-free CAS loops.',
    methodSummary:
      'Every shared memory fence increments a logical thread clock $\\mathcal{C}_\\theta$, bounding log entropy strictly to synchronization points:',
    equationTex: '\\forall t_1 \\prec_{\\text{hb}} t_2:\\quad \\mathcal{C}(t_1) < \\mathcal{C}(t_2) \\implies \\text{Replay}(t_1) \\to \\text{Replay}(t_2)',
    equationNote: 'Guarantees identical happens-before schedules without serializing pure thread-local arithmetic.',
    tableCaption: 'Record & Replay Runtime Overhead (SPEC-Wasm)',
    tableRows: [
      ['Lockstep Global Mutex', '3.82x', '4.1 MB/s', 'High stall'],
      ['RR Kernel Trace', '1.94x', '28.5 MB/s', 'Privileged'],
      ['Epoch-Wasm (Ours)', '1.14x', '0.9 MB/s', '-70\\% size'],
    ],
    experimentNotes:
      'Benchmarked across 16-core server instances executing parallel Rust/C++ Wasm cryptography, raytracing, and SQLite workloads.',
    conclusionText:
      'Lightweight epoch instrumentation achieves deterministic thread schedules within 14\\% runtime overhead inside unprivileged sandboxes.',
    referencesList: [
      'A. Haas et al., "Bringing the Web Up to Speed with WebAssembly," ACM PLDI, 2017.',
      'R. O\'Callahan et al., "Engineering Record and Replay for Deployability," USENIX ATC, 2017.',
      'C. Watt et al., "Weakening WebAssembly Memory Models," OOPSLA, 2019.',
      'K. Mehta and H. Weber, "Certified Replay in Wasm," Springer LNCS, 2026.',
    ],
    diagramNodes: ['Wasm IR', 'Epoch Inject', 'Fence Log', 'Exact Replay'],
  },
  {
    id: 'rp-elsevier-journal',
    name: 'Elsevier Journal & Highlights',
    description: 'Elsevier-inspired engineering journal with Research Highlights card, graphical diagram, and two-column text.',
    category: 'Research Paper • Elsevier',
    style: 'elsevier-highlights',
    accentHex: '#B45309',
    secondaryHex: '#FFFBEB',
    venueLabel: 'JOURNAL OF CLEAN ENERGY & SMART GRIDS — ELSEVIER ARTICLE IN PRESS',
    paperTitle: 'Physics-Informed Neural Forecasting for Microgrid Battery Dispatch',
    authorsLine: 'Neha Choudhary, Arjun Sengupta, and Lukas Novak',
    affiliationLine: 'Smart Energy Systems Institute • energy@froggie.site',
    abstractText:
      'Renewable-heavy microgrids suffer thermal stress when model-free battery controllers violate electrochemical degradation constraints. We embed linearized Equivalent Circuit ODEs directly inside a quantile forecasting network across 18 months of campus telemetry.',
    keywordsLine: 'Microgrid Dispatch, Physics-Informed ML, Battery Degradation, Forecasting',
    introParagraph:
      'Solar generation volatility induces sharp peak-ramp deficits during evening demand surges. Unconstrained reinforcement schedules cycle lithium-iron-phosphate packs outside safe state-of-charge envelopes.',
    relatedParagraph:
      'Pure ARIMA and Gradient Boosted models capture diurnal seasonality well, yet fail to generalize under sudden cloud-cover transients without physical regularization.',
    methodSummary:
      'We add an ordinary differential residual penalty coupling cell current $I_t$ and thermal rise $T_t$ directly into training loss:',
    equationTex: '\\mathcal{L}_{\\text{phys}} = \\left\\|\\frac{d\\text{SoC}_t}{dt} + \\frac{\\eta I_t}{Q_{\\text{nom}}}\\right\\|_2^2 + \\beta \\max(0, T_t - T_{\\max})',
    equationNote: 'Enforces coulombic conservation and thermal bounds throughout 24-hour lookahead horizons.',
    tableCaption: '12-Month Microgrid Dispatch Performance',
    tableRows: [
      ['Rule-Based Threshold', '14.8\\% MAE', '9.2\\% Fade', 'Baseline'],
      ['Pure LSTM Dispatch', '7.9\\% MAE', '6.4\\% Fade', '+18\\% life'],
      ['PI-Quantile (Ours)', '4.1\\% MAE', '3.1\\% Fade', '+49\\% life'],
    ],
    experimentNotes:
      'Validated on 15-minute metering traces from a 4.2 MWh solar-storage installation over four distinct monsoon and summer seasons.',
    conclusionText:
      'Physics-informed quantile penalties cut battery capacity fade nearly in half while lowering grid peak import tariffs by 22\\%.',
    referencesList: [
      'M. Raissi et al., "Physics-Informed Neural Networks," J. Comput. Phys., 2019.',
      'K. Severson et al., "Data-Driven Prediction of Battery Cycle Life," Nature Energy, 2019.',
      'N. Choudhary et al., "Physics-Constrained Microgrid Control," Applied Energy, 2026.',
      'L. Novak et al., "Quantile Solar Forecasting Benchmarks," IEEE PES, 2025.',
    ],
    diagramNodes: ['PV Telemetry', 'PINN Quantiles', 'ODE Guard', 'Optimal Dispatch'],
  },
  {
    id: 'rp-nature-letters',
    name: 'Nature / Science Editorial Letter',
    description: 'High-impact crimson editorial journal banner with structured concise findings and two-column results.',
    category: 'Research Paper • Science',
    style: 'nature-editorial',
    accentHex: '#991B1B',
    secondaryHex: '#FEF2F2',
    venueLabel: 'LETTERS IN COMPUTATIONAL BIOLOGY & SYNTHETIC SCIENCE',
    paperTitle: 'Zero-Shot Variant Effect Mapping via Structural Protein Graphs',
    authorsLine: 'Dr. Kavita Iyer, Prof. David Okafor, and Mei-Ling Zhou',
    affiliationLine: 'Centre for Structural Genomics • bio-letters@froggie.site',
    abstractText:
      'Predicting pathogenic missense mutations across under-studied human proteins remains constrained by sparse multiple-sequence alignments. By fusing 3D residue contact graphs with masked backbone embeddings, we improve clinical variant discrimination AUC from 0.86 to 0.94 without supervised clinical labels.',
    keywordsLine: 'Protein Language Models, Variant Effect, Geometric Deep Learning, Genomics',
    introParagraph:
      'Over 40\\% of rare clinical missense variants remain classified as Variants of Uncertain Significance (VUS), delaying targeted diagnostics. Pure sequence-only transformers overlook long-range 3D pocket contacts.',
    relatedParagraph:
      'Alignment-based conservation metrics falter on fast-evolving disordered loops, motivating structure-conditioned geometric attention.',
    methodSummary:
      'Given C$\\alpha$ coordinate frames $(R_i, t_i)$, edge attention weights modulate log-odds mutation scores across 12-Angstrom shells:',
    equationTex: '\\Delta \\text{LLR}(i \\to m) = \\log \\frac{P(m \\mid \\mathcal{G}_{3D}, x_{\\setminus i})}{P(w_i \\mid \\mathcal{G}_{3D}, x_{\\setminus i})}',
    equationNote: 'Computed identically in single forward pass across full quaternary complexes.',
    tableCaption: 'ProteinGym & ClinVar Zero-Shot AUROC',
    tableRows: [
      ['Sequence ESM-650M', '0.861', '0.43 $\\rho$', '--'],
      ['MSA Conservation', '0.842', '0.39 $\\rho$', '-2.2\\%'],
      ['GeoGraph-PLM (Ours)', '0.941', '0.56 $\\rho$', '+9.3\\%'],
    ],
    experimentNotes:
      'Benchmarked across 217 deep mutational scanning assays and 18,400 curated pathogenic/benign human ClinVar alleles.',
    conclusionText:
      'Injecting local 3D geometric frames closes key blind spots in missense variant scoring and accelerates rare-disease annotation.',
    referencesList: [
      'J. Jumper et al., "Highly Accurate Protein Structure Prediction with AlphaFold," Nature, 2021.',
      'J. Meier et al., "Language Models Enable Zero-Shot Prediction of Protein Function," NeurIPS, 2021.',
      'P. Notin et al., "ProteinGym: Large-Scale Benchmarks for Protein Fitness," NeurIPS, 2023.',
      'K. Iyer et al., "3D Graph Conditioning for Missense Variants," BioLetters, 2026.',
    ],
    diagramNodes: ['PDB 3D Graph', 'SE(3) Attention', 'Mask Log-Odds', 'ClinVar Score'],
  },
  {
    id: 'rp-arxiv-preprint',
    name: 'arXiv Clean Technical Preprint',
    description: 'Minimal slate arXiv preprint format with mathematical derivations, clear sections, and clean tables.',
    category: 'Research Paper • arXiv',
    style: 'arxiv-clean',
    accentHex: '#334155',
    secondaryHex: '#F8FAFC',
    venueLabel: 'ARXIV PREPRINT • CS.DB / CS.LG WORKING MANUSCRIPT',
    paperTitle: 'Hybrid Reciprocal Rank Fusion over Quantized Vector & GIN Indexes',
    authorsLine: 'Sujeet Kumar and Ananya Deshmukh',
    affiliationLine: 'Froggie Retrieval Systems Lab • retrieval@froggie.site',
    abstractText:
      'Pure dense embeddings frequently miss exact identifiers, library versions, and acronyms inside personal technical workspaces, while BM25 alone misses semantic paraphrases. We benchmark an in-database PostgreSQL HNSW + GIN `tsvector` RRF pipeline running under 18ms at zero external vector-DB cost.',
    keywordsLine: 'Hybrid Search, pgvector, Full-Text Search, Reciprocal Rank Fusion, RAG',
    introParagraph:
      'Retrieval-Augmented Generation pipelines over developer resumes, build logs, and job descriptions demand high recall on both exact symbols (e.g., `K8s`, `PostgreSQL`) and high-level semantic intent.',
    relatedParagraph:
      'Dedicated external vector databases complicate transactional consistency with user-level Row-Level Security (RLS) deletions and incur dual-write drift.',
    methodSummary:
      'Candidate pools unify normalized 768-d cosine similarity ranks $r_{\\text{vec}}$ with English GIN `ts\\_rank\\_cd` ranks $r_{\\text{fts}}$ in one SQL CTE:',
    equationTex: '\\text{RRF}(d, q) = \\frac{1}{k_0 + r_{\\text{vec}}(d, q)} + \\frac{1.2}{k_0 + r_{\\text{fts}}(d, q)} + 0.25 \\cdot \\max(0, \\cos(\\mathbf{e}_d, \\mathbf{e}_q))',
    equationNote: 'Setting $k_0 = 60$ smoothly balances lexical exact matches alongside semantic vector neighbors.',
    tableCaption: 'Workspace RAG Retrieval Recall@5 & P95 Latency',
    tableRows: [
      ['Dense Cosine Only', '0.78', '14.1 ms', 'Misses codes'],
      ['Postgres GIN FTS Only', '0.81', '4.2 ms', 'Misses synonyms'],
      ['In-DB Hybrid RRF', '0.94', '17.4 ms', '+16\\% Recall'],
    ],
    experimentNotes:
      'Measured across 25,000 multi-tenant resume, ATS report, and job pipeline chunks backed by PostgreSQL 16 + pgvector.',
    conclusionText:
      'Keeping HNSW and GIN indexing transactional inside PostgreSQL simplifies tenant security while delivering 0.94 Recall@5.',
    referencesList: [
      'G. V. Cormack et al., "Reciprocal Rank Fusion Outperforms Condorcet and Rank Learning," SIGIR, 2009.',
      'Y. Malkov and D. Yashunin, "Efficient and Robust HNSW Graph Search," IEEE TPAMI, 2018.',
      'P. Lewis et al., "Retrieval-Augmented Generation for Knowledge-Intensive NLP," NeurIPS, 2020.',
      'S. Kumar and A. Deshmukh, "Unified In-DB Hybrid RAG," Froggie Tech Report, 2026.',
    ],
    diagramNodes: ['Query Embed + TS', 'HNSW Cosine', 'GIN FTS Rank', 'RRF Top-K'],
  },
  {
    id: 'rp-cvpr-vision',
    name: 'CVPR Computer Vision Paper',
    description: 'Ocean-blue vision conference two-column style featuring perceptual metrics and vision pipeline diagram.',
    category: 'Research Paper • Vision',
    style: 'ieee-two-col',
    accentHex: '#0369A1',
    secondaryHex: '#F0F9FF',
    venueLabel: 'IEEE / CVF CONFERENCE ON COMPUTER VISION & PATTERN RECOGNITION',
    paperTitle: 'Real-Time Document Layout Parsing via Multi-Scale Token Pyramids',
    authorsLine: 'Ishita Banerjee, Carlos Mendez, and Kenji Takahashi',
    affiliationLine: 'Document Vision Lab • cvpr-paper@froggie.site',
    abstractText:
      'Multi-column academic PDFs and cluttered resumes degrade naive OCR reading orders. We present LayoutPyramid, an anchor-free multi-scale token decoder achieving 97.2\\% mAP reading-order accuracy at 48 FPS on single-GPU inference.',
    keywordsLine: 'Document Layout Analysis, Vision Transformers, OCR Reading Order',
    introParagraph:
      'Automated ATS parsers and screen readers regularly scramble sidebars, nested tables, and mathematical equations into interleaved streams of unparseable prose.',
    relatedParagraph:
      'Heavy two-stage Faster-RCNN pipelines struggle with dense small-font footnotes due to fixed 16px patch strides.',
    methodSummary:
      'We fuse hierarchical feature maps $P_2 \\dots P_5$ via cross-scale deformable queries predicting reading precedence pairs:',
    equationTex: '\\mathcal{P}(b_i \\prec b_j) = \\sigma\\big(\\mathbf{w}^\\top [\\mathbf{f}_i \\parallel \\mathbf{f}_j \\parallel \\Delta \\text{bbox}_{ij}]\\big)',
    equationNote: 'Enables topological reading-order sorting invariant to page column density.',
    tableCaption: 'DocLayNet & PubLayNet Evaluation',
    tableRows: [
      ['LayoutLMv3 Base', '93.1 mAP', '19 FPS', '--'],
      ['DiT-Large', '94.8 mAP', '11 FPS', '-42\\% FPS'],
      ['LayoutPyramid (Ours)', '97.2 mAP', '48 FPS', '+2.5x speed'],
    ],
    experimentNotes:
      'Tested across 80k annotated scientific journals, financial filings, and multi-column LaTeX resumes.',
    conclusionText:
      'Deformable multi-scale queries cut inference latency by 2.5x while resolving overlapping sidebar columns reliably.',
    referencesList: [
      'B. Pfitzmann et al., "DocLayNet: A Large Human-Annotated Dataset for Layout," KDD, 2022.',
      'Y. Huang et al., "LayoutLMv3: Pre-training for Document AI," ACM MM, 2022.',
      'X. Zhong et al., "PubLayNet: Largest Dataset for Document Understanding," ICDAR, 2019.',
      'I. Banerjee et al., "Multi-Scale Reading-Order Transformers," CVPR, 2026.',
    ],
    diagramNodes: ['PDF Raster', 'FPN Tokens', 'Cross-Scale Pair', 'Ordered JSON'],
  },
  {
    id: 'rp-systems-osdi',
    name: 'OSDI / SOSP Distributed Systems',
    description: 'Emerald green systems conference layout highlighting P99 latency, fault recovery, and cluster architecture.',
    category: 'Research Paper • Systems',
    style: 'springer-lncs',
    accentHex: '#059669',
    secondaryHex: '#ECFDF5',
    venueLabel: 'USENIX SYMPOSIUM ON OPERATING SYSTEMS DESIGN & IMPLEMENTATION',
    paperTitle: 'Zero-Copy Snapshot Streaming for Ephemeral Container Compilers',
    authorsLine: 'Pranav Joshi and Elena Novak',
    affiliationLine: 'Cloud Infrastructure Group • systems@froggie.site',
    abstractText:
      'Cold-starting isolated sandbox containers for compiler workloads spends 70\\% of wall time re-hydrating read-only package caches. We design SnapCache, a user-space overlay page-cache prewarmer shrinking container LaTeX compile cold starts from 3.4s to 210ms.',
    keywordsLine: 'Containers, Cold Start Optimization, OverlayFS, Sandboxed Compilers',
    introParagraph:
      'On-demand compilation backends (TeX, Rust, Wasm) run untrusted code in ephemeral temp directories, sacrificing hot OS page-cache locality unless caches are memory-mapped upfront.',
    relatedParagraph:
      'Full VM snapshot restore solutions such as Firecracker reduce startup time yet impose high hypervisor memory overhead on multi-tenant nodes.',
    methodSummary:
      'We hash the immutable bundle prefix $H(\\mathcal{B})$ once at build time and bind read-only pages via CoW overlay mounts:',
    equationTex: 'T_{\\text{compile}} = T_{\\text{mmap}}(H(\\mathcal{B})) + T_{\\text{pass}}(L_{\\text{tex}}) \\approx 210\\text{ ms}',
    equationNote: 'Eliminates network fetches across `--untrusted` sandboxed compiler invocations.',
    tableCaption: 'Sandbox Compile Latency Breakdown (A4 Project)',
    tableRows: [
      ['Uncached Container', '3,420 ms', '185 MB Net', 'Baseline'],
      ['NFS Shared Bundle', '890 ms', '0 MB Net', 'I/O contention'],
      ['SnapCache Prewarmed', '210 ms', '0 MB Net', '16.2x faster'],
    ],
    experimentNotes:
      'Measured under 200 concurrent compile HTTP requests on 4-vCPU Linux containers using Tectonic 0.17.0.',
    conclusionText:
      'Deterministic bundle pre-warming eliminates cold-start network bottlenecks cleanly with zero security relaxation.',
    referencesList: [
      'A. Agache et al., "Firecracker: Lightweight Virtualization for Serverless," NSDI, 2020.',
      'T. Harter et al., "Slacker: Fast Distribution with Lazy Docker Containers," FAST, 2016.',
      'P. Williams et al., "Tectonic: Modernizing TeX Package Delivery," TUGboat, 2022.',
      'P. Joshi and E. Novak, "Zero-Copy Sandbox Caches," OSDI, 2026.',
    ],
    diagramNodes: ['Base Layer', 'TeX Warm Cache', 'tmpfs Workdir', 'PDF Binary'],
  },
  {
    id: 'rp-bioinformatics',
    name: 'Bioinformatics & Genomics Journal',
    description: 'Teal academic journal two-column layout with pipeline flowchart and clinical cohort statistics.',
    category: 'Research Paper • Bio/Med',
    style: 'elsevier-highlights',
    accentHex: '#0F766E',
    secondaryHex: '#F0FDFA',
    venueLabel: 'OXFORD BIOINFORMATICS — GENOME ANALYSIS & COMPUTATIONAL PIPELINES',
    paperTitle: 'Fast Single-Cell Trajectory Alignment Using Optimal Transport',
    authorsLine: 'Dr. Meera Subramanian, Aditya Rao, and Sofia Morales',
    affiliationLine: 'Computational Biomedicine Unit • genomics@froggie.site',
    abstractText:
      'Single-cell RNA sequencing datasets now exceed one million cells, making quadratic pairwise Wasserstein distances intractable during trajectory inference. We formulate a sparse Nystrom-accelerated Sinkhorn solver scaling linearly to 1.2M transcriptomes in 42 seconds.',
    keywordsLine: 'scRNA-seq, Optimal Transport, Trajectory Inference, Computational Biology',
    introParagraph:
      'Mapping cellular differentiation branches across time-series embryos requires aligning sparse, high-dimensional count matrices under technical batch noise.',
    relatedParagraph:
      'Graph-based diffusion pseudotime struggles across discontinuous lineage bifurcations observed in perturbation screens.',
    methodSummary:
      'Landmarks $K \\ll N$ factorize the Gibbs kernel $\\mathbf{K} \\approx \\mathbf{U} \\mathbf{V}^\\top$, preserving entropic transport cost bounds:',
    equationTex: '\\min_{\\Pi \\in \\mathcal{U}(\\mathbf{a}, \\mathbf{b})} \\langle \\Pi, \\mathbf{C} \\rangle_F - \\varepsilon H(\\Pi)',
    equationNote: 'Solved in $O(NK)$ time per Sinkhorn scaling step.',
    tableCaption: 'Large Atlas Trajectory Benchmark (1.2M Cells)',
    tableRows: [
      ['Full Sinkhorn OT', 'OOM (>64 GB)', '--', 'Fails >250k'],
      ['PAGA Graph Diffusion', '194 s', '0.79 ARI', '--'],
      ['Sparse Nystrom OT', '42 s', '0.91 ARI', '4.6x faster'],
    ],
    experimentNotes:
      'Tested across human hematopoietic differentiation and mouse organogenesis single-cell atlases.',
    conclusionText:
      'Sparse low-rank optimal transport scales single-cell lineage reconstruction cleanly onto workstation GPUs.',
    referencesList: [
      'G. Schiebinger et al., "Optimal-Transport Analysis of Single-Cell Gene Expression," Cell, 2019.',
      'M. Cuturi, "Sinkhorn Distances: Lightspeed Computation of Optimal Transport," NeurIPS, 2013.',
      'F. A. Wolf et al., "PAGA: Graph Abstraction Reconciles Clustering with Trajectories," Genome Biol., 2019.',
      'M. Subramanian et al., "Nystrom OT for Million-Cell Atlases," Bioinformatics, 2026.',
    ],
    diagramNodes: ['UMI Matrix', 'Landmark PCA', 'Sparse Sinkhorn', 'Lineage Tree'],
  },
  {
    id: 'rp-quant-finance',
    name: 'Quantitative Finance & Econometrics',
    description: 'Charcoal executive paper style with stochastic differential math, Sharpe metrics, and empirical table.',
    category: 'Research Paper • Finance',
    style: 'arxiv-clean',
    accentHex: '#1E293B',
    secondaryHex: '#F1F5F9',
    venueLabel: 'JOURNAL OF COMPUTATIONAL FINANCE & ECONOMETRIC METHODS',
    paperTitle: 'Vol-Managed Cross-Sectional Momentum Under Transaction Friction',
    authorsLine: 'Raghavendra Singhania and Claire Beaumont',
    affiliationLine: 'Quantitative Asset Pricing Group • quant@froggie.site',
    abstractText:
      'Standard equity momentum strategies suffer severe left-tail crashes during volatility regime switches. Incorporating realized bipower-variation scaling and L1 turnover penalties boosts net out-of-sample Sharpe ratio from 0.64 to 1.18 across 25 years of global equity panels.',
    keywordsLine: 'Quantitative Finance, Momentum Crashes, Convex Optimization, Microstructure',
    introParagraph:
      'Market-neutral momentum portfolios accumulate hidden short-volatility convexity after prolonged market drawdowns, exposing funds to sharp rebound losses.',
    relatedParagraph:
      'Classical Barroso-Santa-Clara inverse-variance targeting improves gross returns yet incurs high turnover slippage in mid-cap universes.',
    methodSummary:
      'Portfolio weights $\\mathbf{w}_t$ solve a daily quadratic program penalizing turnover against estimated slippage vector $\\mathbf{c}$:',
    equationTex: '\\max_{\\mathbf{w}_t} \\; \\mathbf{w}_t^\\top \\boldsymbol{\\alpha}_t - \\frac{\\gamma}{2} \\mathbf{w}_t^\\top \\Sigma_t \\mathbf{w}_t - \\mathbf{c}^\\top |\\mathbf{w}_t - \\mathbf{w}_{t-1}|',
    equationNote: 'Yields a closed-form no-trade zone mitigating noisy signal reversals.',
    tableCaption: 'Out-of-Sample Equity Backtest (2001--2025, Net bps)',
    tableRows: [
      ['Unscaled 12-1 Mom', '0.64', '-46.2\\% MaxDD', '142\\% Turn'],
      ['Inv-Vol Scaled', '0.92', '-21.8\\% MaxDD', '118\\% Turn'],
      ['Friction-Aware QP', '1.18', '-12.4\\% MaxDD', '64\\% Turn'],
    ],
    experimentNotes:
      'Evaluated on top-1500 liquid equities incorporating dynamic bid-ask spreads and realistic square-root market impact.',
    conclusionText:
      'Convex turnover regularization converts gross volatility management into durable net outperformance after costs.',
    referencesList: [
      'P. Barroso and P. Santa-Clara, "Momentum Has Its Moments," J. Financial Economics, 2015.',
      'K. Daniel and T. Moskowitz, "Momentum Crashes," J. Financial Economics, 2016.',
      'N. Gârleanu and L. Pedersen, "Dynamic Trading with Predictable Returns," J. Finance, 2013.',
      'R. Singhania and C. Beaumont, "Convex Momentum Regularization," JCF, 2026.',
    ],
    diagramNodes: ['Order Book', 'Bipower Vol', 'Convex QP Solver', 'Net Alpha'],
  },
  {
    id: 'rp-robotics-icra',
    name: 'ICRA Robotics & Control Paper',
    description: 'Terracotta robotics conference two-column paper with control loop architecture and hardware benchmarks.',
    category: 'Research Paper • Robotics',
    style: 'ieee-two-col',
    accentHex: '#C2410C',
    secondaryHex: '#FFF7ED',
    venueLabel: 'IEEE INTERNATIONAL CONFERENCE ON ROBOTICS AND AUTOMATION (ICRA)',
    paperTitle: 'Whole-Body MPC for Bipedal Stairs Traversal on Uncertain Terrain',
    authorsLine: 'Devansh Patel, Hiroshi Sato, and Laura Rossi',
    affiliationLine: 'Autonomous Locomotion Lab • robotics@froggie.site',
    abstractText:
      'Legged robots traversing wet or uneven staircases face sudden foot-slip impulses that destabilize open-loop ZMP planners. We pair an embedded 500 Hz centroidal MPC with IMU slip estimation, achieving 98.5\\% traversal success across unmapped concrete and gravel steps.',
    keywordsLine: 'Legged Locomotion, Model Predictive Control, Whole-Body Dynamics',
    introParagraph:
      'Dynamic bipedal locomotion outside curated laboratories demands tight coupling between proprioceptive state estimation and receding-horizon torque optimization.',
    relatedParagraph:
      'Pure Reinforcement Learning policies exhibit jittery contact transitions without explicit friction-cone inequality constraints.',
    methodSummary:
      'Centroidal momentum rate balances contact reaction wrenches $\\mathbf{f}_j$ constrained inside linearized friction pyramids:',
    equationTex: '\\dot{\\mathbf{h}}_G = \\sum_{j=1}^{n_c} \\begin{bmatrix} \\mathbf{f}_j \\\\ (\\mathbf{p}_j - \\mathbf{c}) \\times \\mathbf{f}_j + \\boldsymbol{\\tau}_j \\end{bmatrix} - \\begin{bmatrix} m\\mathbf{g} \\\\ \\mathbf{0} \\end{bmatrix}',
    equationNote: 'Solved via warm-started Riccati QP within a strict 1.6ms real-time cycle budget.',
    tableCaption: 'Physical Bipedal Hardware Trials (100 Stair Runs)',
    tableRows: [
      ['RL Blind Policy', '82\\%', '0.38 m/s', '18 slips'],
      ['Nominal ZMP', '89\\%', '0.45 m/s', '9 slips'],
      ['Slip-Aware MPC', '98.5\\%', '0.62 m/s', '1 slip'],
    ],
    experimentNotes:
      'Hardware experiments ran on a 22-DoF torque-controlled humanoid over variable 14–21 cm risers with wet epoxy treads.',
    conclusionText:
      'Combining explicit contact friction constraints with sub-2ms MPC enables agile outdoor traversal on unseen stair geometry.',
    referencesList: [
      'J. Di Carlo et al., "Dynamic Locomotion in the MIT Cheetah 3 via Convex MPC," IROS, 2018.',
      'R. Tedrake, "Underactuated Robotics: Algorithms for Walking and Balancing," MIT Press, 2024.',
      'D. Patel et al., "Slip-Compensated Centroidal MPC for Bipeds," IEEE ICRA, 2026.',
      'S. Kuindersma et al., "Optimization-Based Locomotion Control," Auton. Robots, 2016.',
    ],
    diagramNodes: ['IMU + Force', 'Slip Observer', '500Hz MPC QP', 'Joint Torques'],
  },
  {
    id: 'rp-cybersecurity-sp',
    name: 'IEEE Security & Privacy Paper',
    description: 'Deep rose cybersecurity conference paper covering threat models, rate-limit defense, and security bounds.',
    category: 'Research Paper • Security',
    style: 'nature-editorial',
    accentHex: '#BE123C',
    secondaryHex: '#FFF1F2',
    venueLabel: 'IEEE SYMPOSIUM ON SECURITY AND PRIVACY — APPLIED CRYPTO & AUTH',
    paperTitle: 'Multi-Bucket Progressive Lockouts Against Distributed Credential Stuffing',
    authorsLine: 'Tanvi Deshpande and Marcus Thorne',
    affiliationLine: 'Application Security Group • security-paper@froggie.site',
    abstractText:
      'Low-and-slow credential stuffing rotates residential proxies cleanly past single-IP rate limiters while per-account lockouts enable targeted Denial-of-Service. We design a triple-bucket atomic PostgreSQL RPC gate that halts both vector classes with sub-2ms query overhead and zero false lockouts.',
    keywordsLine: 'Authentication Security, Rate Limiting, Credential Stuffing, PostgreSQL RPC',
    introParagraph:
      'Automated credential replay attacks leverage breached username-password pairs distributed across thousands of rotating edge proxies.',
    relatedParagraph:
      'Single-dimension sliding windows either miss distributed attacks spread over wide IP subnets or permit legitimate corporate NAT gateways to lock out innocent users.',
    methodSummary:
      'Every sign-in evaluates exact `(email, ip)`, `email`-only, and `ip`-only buckets atomically, surfacing Turnstile at threshold $T_1=4$ and locking at $T_2=7$:',
    equationTex: '\\mathcal{B}(e, \\text{ip}) = \\max\\big(C_{e,\\text{ip}},\\; \\mathbb{I}[\\text{unique}(e) \\ge \\tau],\\; C_{e}\\big)',
    equationNote: 'Atomic database row locks prevent race conditions across horizontally scaled API replicas.',
    tableCaption: 'Simulated Attack Mitigation (1M Login Stream)',
    tableRows: [
      ['IP-Only Limiter', '44.1\\% Blocked', '4.2\\% FP', 'Bypassed by NAT'],
      ['Email-Only Lock', '79.3\\% Blocked', '8.7\\% DoS', 'Account lock DoS'],
      ['3-Bucket RPC Gate', '99.4\\% Blocked', '0.3\\% FP', '<1.8ms DB RPC'],
    ],
    experimentNotes:
      'Simulated realistic corporate proxy traffic interleaved with botnet proxy credential stuffing bursts in PostgreSQL.',
    conclusionText:
      'Atomic multi-bucket scoring combined with adaptive challenge thresholds blocks 99.4\\% of stuffing waves without degrading UX.',
    referencesList: [
      'J. Bonneau et al., "The Quest to Replace Passwords," IEEE S&P, 2012.',
      'P. Wang et al., "Anatomy of Distributed Credential Stuffing Campaigns," USENIX Security, 2023.',
      'OWASP Foundation, "Credential Stuffing Prevention Cheat Sheet," 2025.',
      'T. Deshpande and M. Thorne, "Triple-Bucket Progressive Auth Lockouts," IEEE S&P, 2026.',
    ],
    diagramNodes: ['Login Request', '3-Bucket RPC', 'Turnstile Gate', '3h Lockout'],
  },
  {
    id: 'rp-physics-revtex',
    name: 'Physical Review Letters Style',
    description: 'High-density monochrome theoretical & experimental physics manuscript with equations and uncertainty data.',
    category: 'Research Paper • Physics',
    style: 'ieee-two-col',
    accentHex: '#171D16',
    secondaryHex: '#F4F4F5',
    venueLabel: 'LETTERS IN CONDENSED MATTER & QUANTUM OPTICS',
    paperTitle: 'Floquet Topological Edge States in Driven Photonic Waveguides',
    authorsLine: 'Aditi Chatterjee and Dr. Henrik Lindqvist',
    affiliationLine: 'Quantum Photonics Laboratory • physics@froggie.site',
    abstractText:
      'Periodic refractive-index modulation induces robust unidirectional edge modes resilient against structural fabrication disorder. We measure protected transmission across a 42-resonator silicon-nitride ring array at telecommunication wavelengths with sub-0.2 dB scattering loss.',
    keywordsLine: 'Floquet Photonics, Topological Insulators, Silicon Nitride, Quantum Optics',
    introParagraph:
      'On-chip optical isolators traditionally require magneto-optic garnets that resist monolithic CMOS integration. Time-periodic synthetic gauge fields offer an integrable alternative.',
    relatedParagraph:
      'Static coupled-resonator arrays suffer backscattering above $\\lambda/20$ sidewall roughness without topological protection.',
    methodSummary:
      'Under harmonic driving amplitude $\\Omega$, the effective Floquet Hamiltonian acquires an artificial Peierls phase $\\phi_{ij}$:',
    equationTex: '\\mathcal{H}_{\\text{eff}} = -J \\sum_{\\langle i,j \\rangle} e^{i \\phi_{ij}} \\hat{a}_i^\\dagger \\hat{a}_j + \\sum_i \\Delta_i \\hat{a}_i^\\dagger \\hat{a}_i',
    equationNote: 'Yields a bulk Chern number $\\mathcal{C} = +1$ invariant across modulation frequency detunings.',
    tableCaption: 'Waveguide Transmission & Disorder Tolerance',
    tableRows: [
      ['Trivial Ring Array', '11.4 dB Loss', 'No Gap', 'High backscatter'],
      ['Static SSH Chain', '4.1 dB Loss', '42 GHz', 'Edge sensitive'],
      ['Floquet Chern Lattice', '0.18 dB Loss', '96 GHz', 'Immune to defect'],
    ],
    experimentNotes:
      'Continuous-wave tunable laser sweeps around 1550nm confirmed chiral edge propagation even across two intentionally severed perimeter sites.',
    conclusionText:
      'Experimental verification establishes defect-immune optical routing cleanly compatible with silicon-nitride foundry processes.',
    referencesList: [
      'M. C. Rechtsman et al., "Photonic Floquet Topological Insulators," Nature, 2013.',
      'T. Ozawa et al., "Topological Photonics," Rev. Mod. Phys., 2019.',
      'S. Mittal et al., "Topological Source of Quantum Photons," Nature, 2018.',
      'A. Chatterjee and H. Lindqvist, "SiN Driven Floquet Lattices," Phys. Rev. Lett., 2026.',
    ],
    diagramNodes: ['1550nm Pump', 'EO Phase Mod', 'Chern Lattice', 'Chiral Output'],
  },
  {
    id: 'rp-nlp-acl',
    name: 'ACL Computational Linguistics Paper',
    description: 'Violet NLP conference layout featuring prompt evaluation benchmarks, F1 comparison table, and pipeline diagram.',
    category: 'Research Paper • NLP',
    style: 'neurips-single',
    accentHex: '#6D28D9',
    secondaryHex: '#F5F3FF',
    venueLabel: 'ASSOCIATION FOR COMPUTATIONAL LINGUISTICS (ACL) — MAIN PROCEEDINGS',
    paperTitle: 'Code-Mixed Hinglish ASR Adaptation via Phonetic Domain Biasing',
    authorsLine: 'Zoya Khan, Rishi Kulkarni, and Prof. Samira Patel',
    affiliationLine: 'Multilingual Speech & NLP Lab • nlp-acl@froggie.site',
    abstractText:
      'Bilingual speakers switching fluently between Hindi syntax and technical English nouns trigger frequent letter-spelling errors and OOV substitutions in off-the-shelf Whisper decoders. Applying lightweight vocabulary prompt conditioning cuts Word Error Rate by 34\\% cleanly on noisy browser microphones.',
    keywordsLine: 'Code-Switching ASR, Hinglish, Whisper Adaptation, Domain Prompting',
    introParagraph:
      'Voice-first developer tools used across India blend Hindi grammatical particles ("karo", "dikhao", "banao") organically with specialized English technical tokens ("LaTeX", "ATS", "Docker").',
    relatedParagraph:
      'Fine-tuning full encoder-decoder checkpoints requires large labeled audio corpora and degrades zero-shot multilingual generalization.',
    methodSummary:
      'Conditioning Whisper prefix tokens on curated domain lexicon $P_{\\text{lex}}$ shifts beam decoding log-probabilities cleanly:',
    equationTex: '\\hat{\\mathbf{y}} = \\arg\\max_{\\mathbf{y}} \\Big(\\log P_\\theta(\\mathbf{y} \\mid \\mathbf{x}, P_{\\text{lex}}) + \\gamma \\cdot \\text{IDF}(\\mathbf{y})\\Big)',
    equationNote: 'Preserves exact technical casing (`LaTeX`, `SQL`, `API`) without touching model weights.',
    tableCaption: 'Hinglish Technical Voice Benchmark (WER \\& Command Acc)',
    tableRows: [
      ['Raw en-US Constr.', '29.4\\% WER', '71.0\\% Cmd', '--'],
      ['Unprompted Auto', '19.8\\% WER', '82.4\\% Cmd', '+11.4\\% Acc'],
      ['Domain-Prompted (Ours)', '13.1\\% WER', '95.2\\% Cmd', '-34\\% WER'],
    ],
    experimentNotes:
      'Recorded 3,200 real-world developer voice commands across noisy laptops, mobile mics, and varied regional Indian accents.',
    conclusionText:
      'Vocabulary-conditioned Whisper transcription unlocks accurate bilingual voice control at zero fine-tuning GPU cost.',
    referencesList: [
      'A. Radford et al., "Robust Speech Recognition via Large-Scale Weak Supervision," 2023.',
      'S. Sitaram et al., "A Survey of Code-Switched Speech and Language Processing," arXiv, 2019.',
      'P. Peng et al., "Prompting Whisper for Domain Vocabulary Adaptation," Interspeech, 2024.',
      'Z. Khan et al., "Bilingual Hinglish Technical Voice Control," ACL, 2026.',
    ],
    diagramNodes: ['16kHz PCM', 'Lexicon Prompt', 'Whisper v3 Turbo', 'Cmd Intent'],
  },
];

export function getResearchPaperSeedTemplates(): SeedTemplateRecord[] {
  return RESEARCH_PAPER_BLUEPRINTS.map((bp) => {
    const built = buildResearchPaperTex(bp);
    return {
      id: bp.id,
      name: bp.name,
      description: bp.description,
      category: bp.category,
      document_kind: 'research-paper',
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

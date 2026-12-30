import type { ProjectFile } from '../../types/domain.js';
import type { SeedTemplateRecord } from '../defaultTemplates.js';
import { toCachedTexText } from './templateTexHelpers.js';

export type PresentationLayoutStyle =
  | 'top-banner'
  | 'left-rail'
  | 'dark-obsidian'
  | 'swiss-grid'
  | 'executive-split';

export interface PresentationBlueprint {
  id: string;
  name: string;
  description: string;
  category: string;
  style: PresentationLayoutStyle;
  accentHex: string;
  secondaryHex: string;
  deckTag: string;
  slideTitle: string;
  slideSubtitle: string;
  presenterLine: string;
  kpis: Array<{ value: string; label: string }>;
  bulletColumnTitle: string;
  bullets: [string, string, string, string];
  chartTitle: string;
  chartBars: Array<{ label: string; widthPct: number; displayVal: string }>;
  slideTwoTitle: string;
  slideTwoSubtitle: string;
  architectureNodes: [string, string, string, string];
  slideTwoTakeaways: [string, string, string];
}

function buildPresentationTex(bp: PresentationBlueprint): {
  texSource: string;
  files: ProjectFile[];
  folders: string[];
} {
  const esc = toCachedTexText;
  const isDark = bp.style === 'dark-obsidian';
  const canvasText = isDark ? 'white' : 'prInk';
  const cardBg = isDark ? 'prDarkCard' : 'white';
  const cardBorder = isDark ? 'prAccent!70' : 'prAccent!35';

  const slideOneHeader =
    isDark
      ? [
          '\\begin{tikzpicture}[remember picture,overlay]',
          '  \\fill[prDarkBg] (current page.south west) rectangle (current page.north east);',
          '  \\fill[prAccent] (current page.north west) rectangle ([yshift=-0.12in]current page.north east);',
          '  \\fill[prAccent!18] ([xshift=7.0in,yshift=-5.4in]current page.north west) circle (1.8in);',
          '\\end{tikzpicture}',
        ]
      : bp.style === 'left-rail'
        ? [
            '\\begin{tikzpicture}[remember picture,overlay]',
            '  \\fill[prSoft] (current page.south west) rectangle (current page.north east);',
            '  \\fill[prAccent] (current page.north west) rectangle ([xshift=0.35in]current page.south west);',
            '  \\fill[white] ([xshift=0.48in,yshift=-0.2in]current page.north west) rectangle ([xshift=-0.22in,yshift=0.22in]current page.south east);',
            '\\end{tikzpicture}',
          ]
        : bp.style === 'top-banner' || bp.style === 'executive-split'
          ? [
              '\\begin{tikzpicture}[remember picture,overlay]',
              '  \\fill[prSoft] (current page.south west) rectangle (current page.north east);',
              '  \\fill[prAccent] (current page.north west) rectangle ([yshift=-1.08in]current page.north east);',
              '\\end{tikzpicture}',
            ]
          : [
              '\\begin{tikzpicture}[remember picture,overlay]',
              '  \\fill[white] (current page.south west) rectangle (current page.north east);',
              '  \\fill[prAccent] (current page.north west) rectangle ([yshift=-0.14in]current page.north east);',
              '  \\fill[prSoft] ([yshift=-1.18in]current page.north west) rectangle ([yshift=-1.21in]current page.north east);',
              '\\end{tikzpicture}',
            ];

  const titleColor =
    bp.style === 'top-banner' || bp.style === 'executive-split' || isDark ? 'white' : 'prInk';
  const subtitleColor =
    bp.style === 'top-banner' || bp.style === 'executive-split'
      ? 'white!85'
      : isDark
        ? 'prSoft!90'
        : 'prMuted';

  const kpiRow = bp.kpis
    .map(
      (k) =>
        `\\begin{minipage}[t]{0.31\\textwidth}\\begin{tcolorbox}[colback=${cardBg},colframe=${cardBorder},boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt]{\\fontsize{17}{20}\\selectfont\\sffamily\\color{prAccent} ${esc(k.value)}}\\\\[2pt]{\\footnotesize\\bfseries\\color{${canvasText}} ${esc(k.label)}}\\end{tcolorbox}\\end{minipage}`,
    )
    .join('\\hfill\n');

  const maxBarWidth = 2.05;
  const chartBlock = [
    `\\begin{tcolorbox}[colback=${cardBg},colframe=${cardBorder},boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} ${esc(bp.chartTitle)}}]`,
    '  \\begin{tikzpicture}[scale=1]',
    ...bp.chartBars.flatMap((bar, idx) => {
      const y = (bp.chartBars.length - 1 - idx) * 0.54;
      const w = Math.max(0.28, (bar.widthPct / 100) * maxBarWidth);
      return [
        `    \\node[anchor=west,font=\\scriptsize\\bfseries,text=${canvasText}] at (0,${y + 0.14}) {${esc(bar.label)}};`,
        `    \\fill[${isDark ? 'prDarkBg' : 'prSoft'}, rounded corners=2pt] (1.35,${y}) rectangle (${(1.35 + maxBarWidth).toFixed(2)},${y + 0.28});`,
        `    \\fill[prAccent, rounded corners=2pt] (1.35,${y}) rectangle (${(1.35 + w).toFixed(2)},${y + 0.28});`,
        `    \\node[anchor=west,font=\\scriptsize\\bfseries,text=prAccent] at (${(1.42 + maxBarWidth).toFixed(2)},${y + 0.14}) {${esc(bar.displayVal)}};`,
      ];
    }),
    '  \\end{tikzpicture}',
    '\\end{tcolorbox}',
  ].join('\n');

  const bulletsCard = [
    `\\begin{tcolorbox}[colback=${cardBg},colframe=${cardBorder},boxrule=0.8pt,arc=4pt,left=8pt,right=8pt,top=6pt,bottom=6pt,title={\\footnotesize\\bfseries\\color{white} ${esc(bp.bulletColumnTitle)}}]`,
    '  \\begin{itemize}[leftmargin=12pt, itemsep=4pt, topsep=2pt]',
    ...bp.bullets.map(
      (b) => `    \\item {\\footnotesize\\color{${canvasText}} ${esc(b)}}`,
    ),
    '  \\end{itemize}',
    '\\end{tcolorbox}',
  ].join('\n');

  const leftInset = bp.style === 'left-rail' ? '0.68in' : '0.45in';
  const bodyWidth = bp.style === 'left-rail' ? '8.45in' : '8.70in';
  const topSpace =
    bp.style === 'top-banner' || bp.style === 'executive-split' ? '0.22in' : '0.26in';

  const slideTwoContent = [
    '% Slide 2 Modular Content',
    '\\clearpage',
    ...slideOneHeader,
    `\\vspace*{${topSpace}}`,
    `\\noindent\\hspace*{${leftInset}}\\begin{minipage}{${bodyWidth}}`,
    `  {\\scriptsize\\bfseries\\color{${isDark || bp.style === 'top-banner' || bp.style === 'executive-split' ? 'white!80' : 'prAccent'}} ${esc(bp.deckTag)} \\textbullet{} SLIDE 2 OF 2} \\\\[3pt]`,
    `  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{${titleColor}} ${esc(bp.slideTwoTitle)}} \\\\[3pt]`,
    `  {\\small\\color{${subtitleColor}} ${esc(bp.slideTwoSubtitle)}}`,
    '\\end{minipage}',
    '',
    '\\vspace{0.26in}',
    `\\noindent\\hspace*{${leftInset}}\\begin{minipage}{${bodyWidth}}`,
    `  \\begin{tcolorbox}[colback=${cardBg},colframe=${cardBorder},boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=8pt,bottom=8pt]`,
    '    \\begin{center}',
    '    \\begin{tikzpicture}[scale=0.88, transform shape]',
    `      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s1) at (0,0) {${esc(bp.architectureNodes[0])}};`,
    `      \\node[draw=prAccent, fill=white, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s2) at (2.8,0) {${esc(bp.architectureNodes[1])}};`,
    `      \\node[draw=prAccent, fill=prSoft, text=prInk, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s3) at (5.6,0) {${esc(bp.architectureNodes[2])}};`,
    `      \\node[draw=prAccent, fill=prAccent, text=white, rounded corners=4pt, minimum width=2.0cm, minimum height=0.8cm, font=\\footnotesize\\bfseries] (s4) at (8.4,0) {${esc(bp.architectureNodes[3])}};`,
    '      \\draw[->, line width=1.2pt, prAccent] (s1) -- (s2);',
    '      \\draw[->, line width=1.2pt, prAccent] (s2) -- (s3);',
    '      \\draw[->, line width=1.2pt, prAccent] (s3) -- (s4);',
    '    \\end{tikzpicture}',
    '    \\end{center}',
    '  \\end{tcolorbox}',
    '  \\vspace{0.14in}',
    `  \\begin{tcolorbox}[colback=${cardBg},colframe=${cardBorder},boxrule=0.8pt,arc=4pt,left=10pt,right=10pt,top=7pt,bottom=7pt,title={\\footnotesize\\bfseries\\color{white} Execution Roadmap \\& Next Steps}]`,
    '    \\begin{itemize}[leftmargin=12pt, itemsep=5pt]',
    ...bp.slideTwoTakeaways.map((t) => `      \\item {\\small\\color{${canvasText}} ${esc(t)}}`),
    '    \\end{itemize}',
    '  \\end{tcolorbox}',
    '\\end{minipage}',
    '',
    '\\vfill',
    `\\noindent\\hspace*{${leftInset}}{\\scriptsize\\bfseries\\color{${isDark ? 'prSoft!75' : 'prMuted'}} ${esc(bp.presenterLine)} \\hfill Slide 2 / 2}`,
    '\\vspace*{0.18in}',
  ].join('\n');

  const texSource = [
    `% Froggie 16:9 Presentation Deck Template: ${bp.name}`,
    '\\documentclass[10pt]{article}',
    '\\usepackage[paperwidth=9.6in,paperheight=5.4in,margin=0in]{geometry}',
    '\\usepackage{booktabs,enumitem,hyperref,tcolorbox,tikz,xcolor}',
    '',
    `\\definecolor{prAccent}{HTML}{${bp.accentHex.replace('#', '')}}`,
    `\\definecolor{prSoft}{HTML}{${bp.secondaryHex.replace('#', '')}}`,
    '\\definecolor{prInk}{HTML}{171D16}',
    '\\definecolor{prMuted}{HTML}{475569}',
    '\\definecolor{prDarkBg}{HTML}{0F172A}',
    '\\definecolor{prDarkCard}{HTML}{1E293B}',
    '',
    '\\setlength{\\parindent}{0pt}',
    '\\setlength{\\parskip}{0pt}',
    '\\pagestyle{empty}',
    '',
    '\\begin{document}',
    ...slideOneHeader,
    `\\vspace*{${topSpace}}`,
    `\\noindent\\hspace*{${leftInset}}\\begin{minipage}{${bodyWidth}}`,
    `  {\\scriptsize\\bfseries\\color{${isDark || bp.style === 'top-banner' || bp.style === 'executive-split' ? 'white!80' : 'prAccent'}} ${esc(bp.deckTag)}} \\\\[4pt]`,
    `  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{${titleColor}} ${esc(bp.slideTitle)}} \\\\[4pt]`,
    `  {\\small\\color{${subtitleColor}} ${esc(bp.slideSubtitle)}}`,
    '\\end{minipage}',
    '',
    `\\vspace{${bp.style === 'top-banner' || bp.style === 'executive-split' ? '0.26in' : '0.22in'}}`,
    `\\noindent\\hspace*{${leftInset}}\\begin{minipage}{${bodyWidth}}`,
    kpiRow,
    '  \\vspace{0.14in}',
    '  \\begin{minipage}[t]{0.49\\textwidth}',
    bulletsCard,
    '  \\end{minipage}\\hfill',
    '  \\begin{minipage}[t]{0.48\\textwidth}',
    chartBlock,
    '  \\end{minipage}',
    '\\end{minipage}',
    '',
    '\\vfill',
    `\\noindent\\hspace*{${leftInset}}{\\scriptsize\\bfseries\\color{${isDark ? 'prSoft!75' : 'prMuted'}} ${esc(bp.presenterLine)} \\hfill Slide 1 / 2}`,
    '\\vspace*{0.18in}',
    '\\input{slides/slide-02.tex}',
    '\\end{document}',
  ].join('\n');

  const files: ProjectFile[] = [
    { path: 'main.tex', content: texSource },
    { path: 'slides/slide-02.tex', content: slideTwoContent },
  ];

  return { texSource, files, folders: ['slides'] };
}

const PRESENTATION_BLUEPRINTS: PresentationBlueprint[] = [
  {
    id: 'pr-metropolis-slate',
    name: 'Metropolis Tech Keynote',
    description: 'Clean 16:9 keynote slide deck with dark slate top banner, 3 KPI callouts, highlights, and benchmark plot.',
    category: 'Presentation • Keynote',
    style: 'top-banner',
    accentHex: '#1E293B',
    secondaryHex: '#F8FAFC',
    deckTag: 'ENGINEERING ARCHITECTURE SUMMIT 2026',
    slideTitle: 'Sub-Millisecond Edge Inference at Scale',
    slideSubtitle: 'Cutting P99 API turnaround latency across global regions with hybrid caching',
    presenterLine: 'Sujeet Kumar $\\cdot$ Principal Systems Architect',
    kpis: [
      { value: '14.2 ms', label: 'Median Vector + FTS Lookup' },
      { value: '99.98\\%', label: 'Production Uptime SLA' },
      { value: '3.6x', label: 'Faster End-User Turnaround' },
    ],
    bulletColumnTitle: 'Key Platform Wins',
    bullets: [
      'Unified PostgreSQL pgvector HNSW + GIN search eliminates dual-write sync drift.',
      'Deterministic <5ms local command routing bypasses remote LLM queuing overhead.',
      'Sandbox Tectonic compilation compiles multi-file LaTeX cleanly inside 350ms.',
      'Progressive 3-bucket RPC rate limiters neutralize automated credential bursts.',
    ],
    chartTitle: 'Latency Reduction by Engine Stage',
    chartBars: [
      { label: 'Legacy Cloud', widthPct: 92, displayVal: '1,940 ms' },
      { label: 'Cached API', widthPct: 48, displayVal: '490 ms' },
      { label: 'Edge Hybrid', widthPct: 16, displayVal: '185 ms' },
    ],
    slideTwoTitle: 'End-to-End Request Flow & Sandboxing',
    slideTwoSubtitle: 'Zero-trust validation before downstream LLM or compiler execution',
    architectureNodes: ['Browser Edge', 'Zod + JWT', 'Hybrid RAG', 'Stream Response'],
    slideTwoTakeaways: [
      'Keep hot lookup indexes inside transactional database engines unless proven otherwise.',
      'Pre-warm container compiler bundles during Docker build to remove cold-start fetches.',
      'Protect destructive agent mutations behind explicit user confirmation endpoints.',
    ],
  },
  {
    id: 'pr-indigo-ai-summit',
    name: 'Indigo AI & LLM Summit Deck',
    description: 'Indigo 16:9 presentation format for AI/ML talks, model benchmarks, and RAG pipeline spotlights.',
    category: 'Presentation • AI/ML Talk',
    style: 'left-rail',
    accentHex: '#4F46E5',
    secondaryHex: '#EEF2FF',
    deckTag: 'APPLIED AI & AGENT INFRASTRUCTURE TRACK',
    slideTitle: 'Grounded Tool-Calling Agents with Hybrid RAG',
    slideSubtitle: 'Replacing fragile hallucinated answers with strict RRF citation pipelines',
    presenterLine: 'Siddharth Verma $\\cdot$ ML Infrastructure Lead',
    kpis: [
      { value: '0.94', label: 'Recall@5 Hybrid Retrieval' },
      { value: '22 Tools', label: 'Typed Schema Actions' },
      { value: '0\\%', label: 'Cross-Tenant Leak (RLS)' },
    ],
    bulletColumnTitle: 'Agent Design Architecture',
    bullets: [
      '768-d embeddings paired with English tsvector GIN catch exact symbols & semantics.',
      'Iterative 5-step tool loop streams real-time progress events over HTTP SSE.',
      'Deprecated open-weight LLM IDs automatically migrate across live Groq model fallback.',
      'Surgical AST diff limits isolate LaTeX syntax repairs to single broken lines.',
    ],
    chartTitle: 'Retrieval Accuracy Benchmark (Recall@5)',
    chartBars: [
      { label: 'BM25 Only', widthPct: 72, displayVal: '78\\%' },
      { label: 'Dense Vector', widthPct: 76, displayVal: '81\\%' },
      { label: 'Hybrid RRF', widthPct: 94, displayVal: '94\\%' },
    ],
    slideTwoTitle: 'Safety Gates & Tool Loop Lifecycle',
    slideTwoSubtitle: 'Deterministic execution guarantees over open-weight language models',
    architectureNodes: ['User Voice', 'RRF Top-5', 'Groq Tool Loop', 'Confirmed Action'],
    slideTwoTakeaways: [
      'Reject agent-asserted deletion flags server-side; require explicit user confirmation POSTs.',
      'Log token latency and fallback paths transparently per request.',
      'Stream incremental UI state updates cleanly via SSE events.',
    ],
  },
  {
    id: 'pr-emerald-startup-pitch',
    name: 'Emerald Startup Seed Pitch Deck',
    description: 'Vibrant emerald 16:9 investor pitch slide highlighting traction KPIs, problem/solution, and ARR chart.',
    category: 'Presentation • Pitch Deck',
    style: 'top-banner',
    accentHex: '#059669',
    secondaryHex: '#ECFDF5',
    deckTag: 'SEED INVESTOR PRESENTATION • FROGGIE AI SMART STUDIO',
    slideTitle: 'The AI Career & LaTeX Operating System',
    slideSubtitle: 'From multi-file LaTeX resumes & research papers to proctored voice mock interviews',
    presenterLine: 'Founding Team $\\cdot$ hello@froggie.site',
    kpis: [
      { value: '90+', label: 'Live LaTeX Templates' },
      { value: '12 Langs', label: 'Multilingual AI Voice' },
      { value: '72\\%', label: 'Gross Margin on Inference' },
    ],
    bulletColumnTitle: 'Market Pain & Product Edge',
    bullets: [
      'Technical applicants struggle between rigid word templates and steep Overleaf syntax.',
      'Unified studio links JD ATS audits directly to LaTeX edits and job pipeline rounds.',
      'Voice Copilot executes cross-page commands in Hindi, Hinglish, and English instantly.',
      'Zero external vector DB spend via in-database Supabase pgvector + FTS fusion.',
    ],
    chartTitle: 'Quarterly Active User Growth Trajectory',
    chartBars: [
      { label: 'Q1 Pilot', widthPct: 26, displayVal: '2.4k MAU' },
      { label: 'Q2 Beta', widthPct: 54, displayVal: '8.8k MAU' },
      { label: 'Q3 Growth', widthPct: 88, displayVal: '19.5k MAU' },
    ],
    slideTwoTitle: 'Go-To-Market & Defensible Moat',
    slideTwoSubtitle: 'Compounding retention loop across daily practice streaks and job tracking',
    architectureNodes: ['Free Templates', 'LaTeX Studio', 'ATS + Interview', 'Pro Workspace'],
    slideTwoTakeaways: [
      'Template gallery drives high organic university SEO & word-of-mouth adoption.',
      'Habit-forming streaks and interview history anchor high 90-day retention.',
      'Enterprise university licenses monetize placement cells and research labs.',
    ],
  },
  {
    id: 'pr-crimson-systems-talk',
    name: 'Crimson Systems Architecture Deck',
    description: 'High-impact crimson 16:9 systems architecture presentation with P99 SLA bars and cluster pipeline.',
    category: 'Presentation • Systems',
    style: 'executive-split',
    accentHex: '#B91C1C',
    secondaryHex: '#FEF2F2',
    deckTag: 'DISTRIBUTED STORAGE & RELIABILITY TALK',
    slideTitle: 'Eliminating Tail Latency in Multi-Region Clusters',
    slideSubtitle: 'Adaptive Quorum Sharding & Lease Failover Without Downtime',
    presenterLine: 'Vikram Deshmukh $\\cdot$ Staff Storage Engineer',
    kpis: [
      { value: '-59\\%', label: 'P99 Commit Latency Drop' },
      { value: '50k/s', label: 'Sustained YCSB Throughput' },
      { value: '0', label: 'Split-Brain Violations (72h)' },
    ],
    bulletColumnTitle: 'Operational Failure Remedies',
    bullets: [
      'Sliding RTT windows catch congested cross-ocean routes before leader elections fail.',
      'Fencing epoch headers reject stale paused leaders inside atomic storage commits.',
      'Bounded lease transfers shift active shard leaders quietly during low-traffic slots.',
      'Chaos test suite verifies packet loss, clock skew, and disk slowdowns daily.',
    ],
    chartTitle: 'P99 Commit Latency Across Regions',
    chartBars: [
      { label: 'Vanilla Raft', widthPct: 95, displayVal: '192 ms' },
      { label: 'Flex Paxos', widthPct: 68, displayVal: '141 ms' },
      { label: 'QuorumShard', widthPct: 38, displayVal: '78 ms' },
    ],
    slideTwoTitle: 'Consensus Control Plane Pipeline',
    slideTwoSubtitle: 'Decoupled heartbeat telemetry feeding real-time shard lease weights',
    architectureNodes: ['Client Req', 'RTT Profiler', 'Epoch Lease', 'Disk Commit'],
    slideTwoTakeaways: [
      'Measure P99 and P99.9 latency exclusively rather than optimizing deceptive means.',
      'Separate data durability fences from volatile wall-clock timeouts.',
      'Automate deterministic failure injection continuously in CI pipelines.',
    ],
  },
  {
    id: 'pr-obsidian-dark-code',
    name: 'Obsidian Dark Developer Deck',
    description: 'Full dark-mode 16:9 developer keynote deck with glowing emerald metrics and sharp architecture blocks.',
    category: 'Presentation • Dark Mode',
    style: 'dark-obsidian',
    accentHex: '#10B981',
    secondaryHex: '#0F172A',
    deckTag: 'DEVELOPER TOOLS DEEP DIVE • LIVE DEMO DECK',
    slideTitle: 'Building Voice-Controlled Web Workspaces',
    slideSubtitle: 'Zero-Jank 16kHz PCM Ring Buffers, Whisper STT & Cross-Route Command Buses',
    presenterLine: 'Maya Nair $\\cdot$ Principal Frontend Architect',
    kpis: [
      { value: '600 ms', label: 'Circular Audio Pre-Roll' },
      { value: '16 kHz', label: 'Mono PCM Studio Stream' },
      { value: '<5 ms', label: 'Local UI Bus Dispatch' },
    ],
    bulletColumnTitle: 'Browser Audio Engineering Stack',
    bullets: [
      'AudioWorklet + ring buffer captures crisp leading syllables before speech gate opens.',
      'Sub-5ms intent router executes Redux file/folder mutations immediately offline.',
      'Speech synthesis normalization prevents TTS from spelling uppercase acronyms aloud.',
      'Resizable corner handles track 120Hz pointer motion with CSS transition pause.',
    ],
    chartTitle: 'Voice Command Success vs. Latency',
    chartBars: [
      { label: 'Browser STT', widthPct: 68, displayVal: '69\\% Acc' },
      { label: 'LLM Fallback', widthPct: 86, displayVal: '86\\% Acc' },
      { label: 'Whisper + Bus', widthPct: 96, displayVal: '96\\% Acc' },
    ],
    slideTwoTitle: 'Browser Audio Capture & Action Execution',
    slideTwoSubtitle: 'Parallel acoustic VAD gate + optimistic Redux UI updates',
    architectureNodes: ['Mic Stream', 'VAD Pre-Roll', 'Whisper Turbo', 'UI Action Bus'],
    slideTwoTakeaways: [
      'Encode raw 16kHz PCM WAV directly to bypass browser codec variance across OS.',
      'Prepend queued route commands seamlessly on component mount.',
      'Support hands-free interrupt so users speak naturally anytime.',
    ],
  },
  {
    id: 'pr-navy-thesis-defense',
    name: 'Navy PhD Thesis Defense Deck',
    description: 'Formal dark navy academic 16:9 defense slides with contributions matrix and quantitative evaluation.',
    category: 'Presentation • Thesis Defense',
    style: 'top-banner',
    accentHex: '#1E3A8A',
    secondaryHex: '#EFF6FF',
    deckTag: 'DOCTORAL DISSERTATION FINAL DEFENSE',
    slideTitle: 'Privacy-Preserving Neural Compression at the Edge',
    slideSubtitle: 'Theoretical Utility Guarantees & Real Embedded Microcontroller Validation',
    presenterLine: 'Aarav Kulkarni $\\cdot$ Advisor: Prof. R. Subramanian',
    kpis: [
      { value: '78\\%', label: 'Uplink Bandwidth Saved' },
      { value: 'eps=1.2', label: 'Formal DP Guarantee' },
      { value: '3 Papers', label: 'NeurIPS / SenSys / IEEE' },
    ],
    bulletColumnTitle: 'Dissertation Thesis Contributions',
    bullets: [
      'Proved minimax lower bounds for heterogeneous quantized sketch aggregation.',
      'Engineered zero-heap C++ inference kernels verified on 60 sensor devices.',
      'Reduced cellular radio duty cycles by 4.1x across continuous wearable trials.',
      'Open-sourced reproducible evaluation benchmarks used by four partner labs.',
    ],
    chartTitle: 'Privacy-Utility Recall Comparison',
    chartBars: [
      { label: 'Baseline DP', widthPct: 64, displayVal: '74.2\\% F1' },
      { label: 'FedAvg Naive', widthPct: 79, displayVal: '86.5\\% F1' },
      { label: 'SketchDP (Ours)', widthPct: 91, displayVal: '92.8\\% F1' },
    ],
    slideTwoTitle: 'Research Synthesis & Enduring Impact',
    slideTwoSubtitle: 'Connecting mathematical privacy theorems with constrained silicon',
    architectureNodes: ['Sensor Raw', 'Local DP Sketch', 'Secure Agg', 'Global Model'],
    slideTwoTakeaways: [
      'Differential privacy noise drops sharply when structural sketch bases align with gradients.',
      'Zero-allocation runtime guarantees real-time deadlines on low-power MCUs.',
      'Future extension scales cleanly to federated foundation model LoRA adapters.',
    ],
  },
  {
    id: 'pr-amber-boardroom-qbr',
    name: 'Amber Boardroom QBR Deck',
    description: 'Executive amber & charcoal quarterly business review deck with revenue bars and strategic metrics.',
    category: 'Presentation • Business QBR',
    style: 'executive-split',
    accentHex: '#B45309',
    secondaryHex: '#FFFBEB',
    deckTag: 'QUARTERLY EXECUTIVE BOARD REVIEW • FY 2026 Q4',
    slideTitle: 'Enterprise Expansion & Platform Velocity',
    slideSubtitle: 'Q4 Operational Execution, Net Dollar Retention \\& Unit Economics',
    presenterLine: 'Raghavendra Singhania $\\cdot$ VP Strategy \\& Finance',
    kpis: [
      { value: '\\$4.8M', label: 'Annual Recurring Revenue' },
      { value: '124\\%', label: 'Net Dollar Retention' },
      { value: '11 mo', label: 'CAC Payback Window' },
    ],
    bulletColumnTitle: 'Q4 Strategic Highlights',
    bullets: [
      'Closed 18 university career centers with multi-year annual prepaid agreements.',
      'Support ticket volume declined 38\\% following Copilot interactive onboarding launch.',
      'Cloud compiler compute cost per PDF fell to \\$0.0004 via pre-warmed caches.',
      'NPS climbed from +41 to +62 across technical power-user cohorts.',
    ],
    chartTitle: 'ARR Segment Mix Growth',
    chartBars: [
      { label: 'Individual Pro', widthPct: 58, displayVal: '\\$1.8M' },
      { label: 'University Hub', widthPct: 86, displayVal: '\\$2.4M' },
      { label: 'Enterprise API', widthPct: 32, displayVal: '\\$0.6M' },
    ],
    slideTwoTitle: 'FY 2027 Strategic Priorities & Execution',
    slideTwoSubtitle: 'Scaling institutional adoption while protecting 75\\% gross margin floor',
    architectureNodes: ['Campus SEO', 'Team Seats', 'LMS Integration', 'Renewals'],
    slideTwoTakeaways: [
      'Double down on university placement portals covering 50+ partner campuses.',
      'Launch SOC-2 Type II automated audit compliance for enterprise HR integrations.',
      'Maintain strict AI inference cost discipline via model routing.',
    ],
  },
  {
    id: 'pr-teal-cloud-deepdive',
    name: 'Teal Cloud & Infrastructure Deck',
    description: 'Modern teal left-rail 16:9 cloud infrastructure slides with multi-region metrics and failover architecture.',
    category: 'Presentation • Cloud/DevOps',
    style: 'left-rail',
    accentHex: '#0F766E',
    secondaryHex: '#F0FDFA',
    deckTag: 'CLOUD NATIVE RELIABILITY SUMMIT',
    slideTitle: 'Zero-Downtime Multi-Region Container Sandboxes',
    slideSubtitle: 'Cutting Container Cold Starts 16x with Pre-Warmed Overlay Layers',
    presenterLine: 'Pranav Joshi $\\cdot$ Principal Infrastructure Engineer',
    kpis: [
      { value: '210 ms', label: 'Warm Compile Cold-Start' },
      { value: '0 MB', label: 'Runtime Bundle Egress' },
      { value: '45\\%', label: 'Cluster Compute Savings' },
    ],
    bulletColumnTitle: 'Container Optimization Tactics',
    bullets: [
      'Bake compiler format caches cleanly at Docker build time via `--untrusted` warmup.',
      'Run unprivileged rootless tempdirs per compile request with 30s hard kill bounds.',
      'Serve cached binary template PDFs directly from in-memory `ETag` buffers.',
      'Isolate bursty uploads cleanly with user-scoped sliding-window rate limiters.',
    ],
    chartTitle: 'Container Startup Latency Comparison',
    chartBars: [
      { label: 'Fresh Image', widthPct: 96, displayVal: '3,420 ms' },
      { label: 'EFS Mount', widthPct: 45, displayVal: '890 ms' },
      { label: 'Warm Cache', widthPct: 14, displayVal: '210 ms' },
    ],
    slideTwoTitle: 'Sandboxed Compile Pipeline Architecture',
    slideTwoSubtitle: 'Defense-in-depth container execution without sacrificing response speed',
    architectureNodes: ['Sanitize Path', 'mkdtemp Dir', 'Tectonic -C', 'Stream Base64'],
    slideTwoTakeaways: [
      'Eliminating live package downloads stabilizes sandboxed reliability completely.',
      'Automatic `finally` workspace cleanup prevents ephemeral disk bloat.',
      'Single-stage Debian bookworm-slim image stays compact and auditable.',
    ],
  },
  {
    id: 'pr-swiss-minimal-deck',
    name: 'Minimal Swiss Design Studio Deck',
    description: 'High-contrast monochrome Swiss typographic 16:9 slide format with bold typographic proportions.',
    category: 'Presentation • Design Minimal',
    style: 'swiss-grid',
    accentHex: '#171D16',
    secondaryHex: '#F4F4F5',
    deckTag: 'SWISS GRAPHIC DESIGN SYSTEM REVIEW',
    slideTitle: 'Functional Simplicity in Complex Tools',
    slideSubtitle: 'How strict typographic grids organize multi-file IDEs and data tables effortlessly',
    presenterLine: 'Rohan Kapoor $\\cdot$ Staff Product Designer',
    kpis: [
      { value: '4 Tokens', label: 'Core Surface Elevations' },
      { value: '1.414', label: 'A4 Proportional Discipline' },
      { value: 'AAA', label: 'WCAG Text Contrast Floor' },
    ],
    bulletColumnTitle: 'Design Rules Applied',
    bullets: [
      'Eliminate heavy decorative drop shadows; use clean hairline dividers and padding.',
      'Reserve emerald accents strictly for primary workflow calls-to-action.',
      'Keep tabular numbers strictly monospaced across ATS and financial columns.',
      'Deliver zero-flash dark mode palettes preserving comfortable eye contrast.',
    ],
    chartTitle: 'Usability Task Time (Seconds)',
    chartBars: [
      { label: 'Cluttered Toolbar', widthPct: 88, displayVal: '54 s' },
      { label: 'Card Bento Grid', widthPct: 52, displayVal: '31 s' },
      { label: 'Editorial Rail', widthPct: 24, displayVal: '14 s' },
    ],
    slideTwoTitle: 'Modular Grid Layout Composition',
    slideTwoSubtitle: 'Aligning code trees, tabs, and live A4 canvases on shared baselines',
    architectureNodes: ['Type Scale', 'Grid Gutter', 'Token Theme', 'Fluid Canvas'],
    slideTwoTakeaways: [
      'Whitespace creates immediate visual breathing room around dense technical inputs.',
      'Consistent keyboard focus outlines benefit both keyboard pros and screen readers.',
      'Fewer competing chrome controls boost primary task completion dramatically.',
    ],
  },
  {
    id: 'pr-violet-research-spotlight',
    name: 'Violet Conference Paper Spotlight',
    description: 'Violet 16:9 oral conference presentation summarizing hypothesis, ablations, and takeaways cleanly.',
    category: 'Presentation • Research Talk',
    style: 'left-rail',
    accentHex: '#6D28D9',
    secondaryHex: '#F5F3FF',
    deckTag: 'ACL / NEURIPS ORAL SPOTLIGHT • 12-MINUTE TALK',
    slideTitle: 'Reciprocal Token Routing for 128k Contexts',
    slideSubtitle: 'Solving Expert Collapse in Long-Horizon Sparse Transformers',
    presenterLine: 'Zoya Khan $\\cdot$ Foundation Models Lab',
    kpis: [
      { value: '+11.2\\%', label: 'LongBench Multi-Hop Lift' },
      { value: '128k', label: 'Stable Context Window' },
      { value: '<2\\%', label: 'Sinkhorn Compute Overhead' },
    ],
    bulletColumnTitle: 'Spotlight Insights',
    bullets: [
      'Standard top-k softmax collapses onto <20\\% of experts past 64k sequence lengths.',
      'Damped Sinkhorn column normalization restores entropy across every layer.',
      'Zero token dropping eliminates information loss on critical retrieval needles.',
      'Compatible cleanly with FlashAttention-3 kernels and existing pretrained models.',
    ],
    chartTitle: '128k Long-Context Accuracy',
    chartBars: [
      { label: 'Dense 24B', widthPct: 68, displayVal: '68.4\\%' },
      { label: 'Aux-Loss MoE', widthPct: 72, displayVal: '71.9\\%' },
      { label: 'RTR-MoE (Ours)', widthPct: 86, displayVal: '79.6\\%' },
    ],
    slideTwoTitle: 'Ablation Study & Open Checkpoint Release',
    slideTwoSubtitle: 'Consistent empirical gains across GSM8K, LongBench & Code Retrieval',
    architectureNodes: ['128k Tokens', 'Router Logits', 'RTR Balance', 'Expert Dispatch'],
    slideTwoTakeaways: [
      'Simple Sinkhorn re-weighting stabilizes long-context extrapolation reliably.',
      'Outperforms dense baselines at less than half active inference FLOPs per token.',
      'Checkpoints and evaluation scripts released under MIT license.',
    ],
  },
  {
    id: 'pr-royal-product-roadmap',
    name: 'Royal Blue Product Launch Deck',
    description: 'Royal blue 16:9 product strategy & roadmap presentation with milestone visuals and adoption metrics.',
    category: 'Presentation • Roadmap',
    style: 'top-banner',
    accentHex: '#1D4ED8',
    secondaryHex: '#EFF6FF',
    deckTag: '2026--2027 PRODUCT LAUNCH & ROADMAP BRIEFING',
    slideTitle: 'Unified Authoring Studio: H2 Product Releases',
    slideSubtitle: 'Expanding from Career Resumes to Full Academic & Technical Publishing',
    presenterLine: 'Neha Choudhary $\\cdot$ Head of Product',
    kpis: [
      { value: '60 New', label: 'Paper / Book / Deck Bundles' },
      { value: '100\\%', label: 'Voice Control Coverage' },
      { value: '4.9/5', label: 'Beta User Satisfaction' },
    ],
    bulletColumnTitle: 'H2 Launch Highlights',
    bullets: [
      '15 IEEE/ACM/Nature Research Paper templates ready out-of-the-box with `.bib` support.',
      '15 Book & Monograph templates plus 15 Academic Dissertation & Lab suites.',
      '15 native 16:9 LaTeX Presentation decks compiling crisp widescreen PDFs.',
      'Stretchable Copilot panel with live Froggie branding across all workspace routes.',
    ],
    chartTitle: 'User Feature Adoption Forecast',
    chartBars: [
      { label: 'Resumes/CLs', widthPct: 90, displayVal: '18,200' },
      { label: 'Papers/Academic', widthPct: 68, displayVal: '11,400' },
      { label: 'Presentations', widthPct: 56, displayVal: '8,900' },
    ],
    slideTwoTitle: 'H1--H2 Quarterly Rollout Architecture',
    slideTwoSubtitle: 'Phased engineering delivery from core engine to university partnerships',
    architectureNodes: ['Core Studio', 'Voice Copilot', '60 New Bundles', 'Team Collab'],
    slideTwoTakeaways: [
      'Q1: Hardened auth, real Tectonic PDF engine & multi-file Overleaf ZIP importer.',
      'Q2: Hybrid RAG Copilot + Whisper Hinglish automation across all 7 routes.',
      'Q3--Q4: Multi-domain academic template ecosystem & campus licensing.',
    ],
  },
  {
    id: 'pr-forest-university-lecture',
    name: 'University CS Lecture Deck',
    description: 'Deep forest green academic lecture slides featuring formal definitions, theorems, and worked complexity bars.',
    category: 'Presentation • Lecture Slides',
    style: 'executive-split',
    accentHex: '#065F46',
    secondaryHex: '#ECFDF5',
    deckTag: 'CS-304 ALGORITHMS LECTURE 07 • GRADUATE/UNDERGRAD',
    slideTitle: 'Amortized Complexity & Potential Functions',
    slideSubtitle: 'How Expensive Occasional Rebuilds Maintain $O(1)$ Average Step Costs',
    presenterLine: 'Prof. Arvind Narayanan $\\cdot$ Dept. of Computer Science',
    kpis: [
      { value: '$O(1)$', label: 'Amortized Dynamic Array Push' },
      { value: '$O(\\alpha(n))$', label: 'Disjoint-Set Union-Find' },
      { value: '$\\Phi \\ge 0$', label: 'Non-Negative Potential Guard' },
    ],
    bulletColumnTitle: 'Key Lecture Theorems',
    bullets: [
      'Worst-case analysis overestimates sequence runtime when bursts are rare.',
      'Aggregate method divides total sequence work cleanly over $n$ operations.',
      'Accounting method banks excess credits on cheap ops to pay future rebuilds.',
      'Potential $\\Phi(D_i)$ generalizes credit to arbitrary structural transformations.',
    ],
    chartTitle: 'Amortized vs. Naive Copy Operations ($n=1024$)',
    chartBars: [
      { label: 'Fixed Growth (+10)', widthPct: 92, displayVal: '52,000 copies' },
      { label: 'Linear (+64)', widthPct: 44, displayVal: '8,192 copies' },
      { label: '2x Doubling', widthPct: 12, displayVal: '1,023 copies' },
    ],
    slideTwoTitle: 'Worked Example: Dynamic Table Doubling Proof',
    slideTwoSubtitle: 'Defining $\\Phi(T) = 2 \\cdot \\text{size}(T) - \\text{cap}(T)$ step-by-step',
    architectureNodes: ['Insert ($c=1$)', 'Buffer Half', 'Hit Full Cap', '2x Copy ($\\Phi \\to 0$)'],
    slideTwoTakeaways: [
      'Right before expansion, size equals cap, storing exact potential credit $\\Phi = n$.',
      'Expansion consumes all stored potential $\\Phi$ cleanly, paying off the $n$ copy steps.',
      'Practice Problem: Prove $\\Phi$ holds when shrinking only below 25\\% capacity!',
    ],
  },
  {
    id: 'pr-rose-security-briefing',
    name: 'Zero-Trust Security Audit Briefing',
    description: 'Deep rose CISO security briefing slide deck with risk breakdown bars, defenses, and audit metrics.',
    category: 'Presentation • Security',
    style: 'top-banner',
    accentHex: '#BE123C',
    secondaryHex: '#FFF1F2',
    deckTag: 'QUARTERLY APPLICATION SECURITY & CISO AUDIT',
    slideTitle: 'Hardening Auth, Compilers & Multi-Tenant RAG',
    slideSubtitle: 'Zero-Critical-Findings Report Across Penetration \\& Attack Simulations',
    presenterLine: 'Tanvi Deshpande $\\cdot$ Staff Application Security Lead',
    kpis: [
      { value: '99.4\\%', label: 'Stuffing Waves Blocked' },
      { value: '0', label: 'Critical / High Open CVEs' },
      { value: '100\\%', label: 'RLS Table Coverage' },
    ],
    bulletColumnTitle: 'Implemented Security Controls',
    bullets: [
      'Atomic 3-bucket Postgres lockout stops credential stuffing + distributed brute force.',
      'Turnstile bot gates trigger seamlessly after 4 failed login checks per bucket.',
      'Custom ZIP/PDF magic-byte guards reject oversized archives and dot-dot traversals.',
      'Subprocess TeX compiles execute isolated without shell escapes or network abuse.',
    ],
    chartTitle: 'Vulnerability Closure Velocity (Q1--Q3)',
    chartBars: [
      { label: 'Critical', widthPct: 8, displayVal: '0 Open' },
      { label: 'Medium', widthPct: 18, displayVal: '2 Tracked' },
      { label: 'Mitigated SLA', widthPct: 96, displayVal: '98.5\\% <24h' },
    ],
    slideTwoTitle: 'Defense-in-Depth Architecture Layers',
    slideTwoSubtitle: 'Every boundary validates schemas, origins, and tenant ownership independently',
    architectureNodes: ['Helmet/CORS', 'Turnstile/RPC', 'Zod + MagicBytes', 'Postgres RLS'],
    slideTwoTakeaways: [
      'Never rely on frontend auth checks alone; enforce strict JWT + RLS everywhere.',
      'Destructive Copilot tool paths require secondary confirmation signatures.',
      'Audit logs capture login anomalies with client IP metadata continuously.',
    ],
  },
  {
    id: 'pr-terracotta-design-critique',
    name: 'Design System & UX Critique Deck',
    description: 'Terracotta design critique slide format showcasing UX audit scores, ergonomics, and polish takeaways.',
    category: 'Presentation • UX Design',
    style: 'swiss-grid',
    accentHex: '#C2410C',
    secondaryHex: '#FFF7ED',
    deckTag: 'PRODUCT UX CRITIQUE & DESIGN AUDIT #14',
    slideTitle: 'Streamlining Multi-Document Workflows',
    slideSubtitle: 'Cutting Navigation Clicks Across Studio, Templates \\& Job Tracker',
    presenterLine: 'Karan Mehta $\\cdot$ Senior Product Designer',
    kpis: [
      { value: '-48\\%', label: 'Clicks to Launch Project' },
      { value: '4.8 / 5', label: 'Template Clarity Score' },
      { value: '120 Hz', label: 'Smooth Split Drag Motion' },
    ],
    bulletColumnTitle: 'UX Audit Improvements',
    bullets: [
      'Replaced buried dropdown wizards with visual live-rendered template galleries.',
      'Centered active document filename cleanly inside minimal editorial top toolbar.',
      'Added stretchable AI Copilot corner grips so users read wide tables comfortably.',
      'Eliminated jarring loader flashes by guarding minimum smooth overlay durations.',
    ],
    chartTitle: 'User Delight Benchmark Post-Redesign',
    chartBars: [
      { label: 'Onboarding Flow', widthPct: 89, displayVal: '89\\% CSAT' },
      { label: 'LaTeX Studio', widthPct: 94, displayVal: '94\\% CSAT' },
      { label: 'Job Scheduler', widthPct: 91, displayVal: '91\\% CSAT' },
    ],
    slideTwoTitle: 'Interaction Polish & Responsive Ergonomics',
    slideTwoSubtitle: 'Seamless transitions between desktop multi-pane studio and mobile tabs',
    architectureNodes: ['Discover', 'Choose Grid', 'Edit Live PDF', 'Export Ready'],
    slideTwoTakeaways: [
      'Every primary document kind uses appropriate canvas ratio (A4 vs. 16:9 slide).',
      'Inline confirmation pills avoid destructive modal fatigue while preventing mistakes.',
      'Micro-feedback toasts confirm background autosaves quietly.',
    ],
  },
  {
    id: 'pr-ocean-data-analytics',
    name: 'Ocean Data Engineering & BI Deck',
    description: 'Ocean cyan 16:9 analytics and data engineering presentation highlighting ETL throughput and metrics.',
    category: 'Presentation • Data/Analytics',
    style: 'left-rail',
    accentHex: '#0E7490',
    secondaryHex: '#ECFEFF',
    deckTag: 'DATA PLATFORM & REAL-TIME ANALYTICS REVIEW',
    slideTitle: 'Unified Practice & Readiness Telemetry Engine',
    slideSubtitle: 'Tracking 365-Day Streaks, ATS Score Progression & Interview Mastery',
    presenterLine: 'Ishita Banerjee $\\cdot$ Staff Data Engineer',
    kpis: [
      { value: '1.2M', label: 'Daily Practice Events Logged' },
      { value: '365-Day', label: 'Real-Time Streak Heatmaps' },
      { value: '<18 ms', label: 'Dashboard Aggregate P95' },
    ],
    bulletColumnTitle: 'Telemetry Pipeline Design',
    bullets: [
      'UTC-normalized daily activity buckets prevent timezone midnight streak resets.',
      'Materialized snapshot API combines ATS deltas, job rounds, and interview scores.',
      'Async RAG indexing keeps usage analytics writes strictly off critical request paths.',
      'Automated chart rendering surfaces weak interview topics directly into practice goals.',
    ],
    chartTitle: 'Candidate Interview Score Progression',
    chartBars: [
      { label: 'Week 1 Mock', widthPct: 58, displayVal: '58\\% Avg' },
      { label: 'Week 3 Mock', widthPct: 76, displayVal: '76\\% Avg' },
      { label: 'Week 6 Final', widthPct: 92, displayVal: '92\\% Avg' },
    ],
    slideTwoTitle: 'Analytical Aggregation & Storage Topology',
    slideTwoSubtitle: 'Clean SQL aggregations pairing operational Postgres tables with vector memory',
    architectureNodes: ['User Events', 'Daily Upsert', 'Growth Snap', 'Visual Trends'],
    slideTwoTakeaways: [
      'Idempotent daily log counters count resume edits, ATS checks, and interviews fairly.',
      'Expose clean readiness progression deltas rather than raw noisy event dumps.',
      'Link analytics directly to next-step practice recommendations.',
    ],
  },
];

export function getPresentationSeedTemplates(): SeedTemplateRecord[] {
  return PRESENTATION_BLUEPRINTS.map((bp) => {
    const built = buildPresentationTex(bp);
    return {
      id: bp.id,
      name: bp.name,
      description: bp.description,
      category: bp.category,
      document_kind: 'presentation',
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

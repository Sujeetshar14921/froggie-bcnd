import type { ProjectFile } from '../../types/domain.js';
import type { SeedTemplateRecord } from '../defaultTemplates.js';
import { toCachedTexEquation, toCachedTexText } from './templateTexHelpers.js';

export type AcademicLayoutStyle =
  | 'university-crest'
  | 'lab-protocol'
  | 'syllabus-grid'
  | 'exam-formal'
  | 'proposal-matrix';

export interface AcademicBlueprint {
  id: string;
  name: string;
  description: string;
  category: string;
  style: AcademicLayoutStyle;
  accentHex: string;
  secondaryHex: string;
  institutionLine: string;
  docTitle: string;
  metaLeftLabel: string;
  metaLeftValue: string;
  metaRightLabel: string;
  metaRightValue: string;
  highlightBoxTitle: string;
  highlightBoxText: string;
  sectionOneTitle: string;
  sectionOneBody: string;
  sectionTwoTitle: string;
  bulletItems: [string, string, string];
  tableTitle: string;
  tableHeaders: [string, string, string];
  tableRows: Array<[string, string, string]>;
  equationTex: string;
  closingSectionTitle: string;
  closingBody: string;
  appendixTitle: string;
  appendixBody: string;
}

function buildAcademicTex(bp: AcademicBlueprint): {
  texSource: string;
  files: ProjectFile[];
  folders: string[];
} {
  const esc = toCachedTexText;
  const topHeader =
    bp.style === 'exam-formal'
      ? [
          '\\begin{tcolorbox}[colback=white,colframe=acAccent,boxrule=1.2pt,arc=0pt,left=10pt,right=10pt,top=8pt,bottom=8pt]',
          `  {\\scriptsize\\bfseries\\color{acAccent} ${esc(bp.institutionLine)}} \\\\[3pt]`,
          `  {\\fontsize{17}{21}\\selectfont\\sffamily ${esc(bp.docTitle)}} \\\\[5pt]`,
          `  {\\footnotesize \\textbf{${esc(bp.metaLeftLabel)}:} ${esc(bp.metaLeftValue)} \\hfill \\textbf{${esc(bp.metaRightLabel)}:} ${esc(bp.metaRightValue)}}`,
          '\\end{tcolorbox}',
        ]
      : bp.style === 'university-crest' || bp.style === 'syllabus-grid'
        ? [
            '\\begin{tcolorbox}[colback=acAccent,colframe=acAccent,arc=3pt,left=11pt,right=11pt,top=9pt,bottom=9pt]',
            `  {\\scriptsize\\bfseries\\color{white!85} ${esc(bp.institutionLine)}} \\\\[3pt]`,
            `  {\\fontsize{17}{21}\\selectfont\\sffamily\\color{white} ${esc(bp.docTitle)}} \\\\[4pt]`,
            `  {\\footnotesize\\color{white!90} \\textbf{${esc(bp.metaLeftLabel)}:} ${esc(bp.metaLeftValue)} \\hfill \\textbf{${esc(bp.metaRightLabel)}:} ${esc(bp.metaRightValue)}}`,
            '\\end{tcolorbox}',
          ]
        : [
            '\\noindent{\\color{acAccent}\\rule{\\linewidth}{2pt}}\\\\[4pt]',
            `{\\scriptsize\\bfseries\\color{acAccent} ${esc(bp.institutionLine)}} \\\\[3pt]`,
            `{\\fontsize{17}{21}\\selectfont\\sffamily ${esc(bp.docTitle)}} \\\\[4pt]`,
            `{\\footnotesize\\color{acMuted} \\textbf{${esc(bp.metaLeftLabel)}:} ${esc(bp.metaLeftValue)} \\hfill \\textbf{${esc(bp.metaRightLabel)}:} ${esc(bp.metaRightValue)}} \\\\[4pt]`,
            '\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}',
          ];

  const appendixContent = [
    '% Modular Appendix & Verification Sheet',
    '\\clearpage',
    '{\\scriptsize\\bfseries\\color{acAccent} SUPPORTING APPENDIX} \\\\[2pt]',
    `{\\large\\bfseries ${esc(bp.appendixTitle)}}`,
    '\\vspace{5pt}\\noindent{\\color{acAccent}\\rule{\\linewidth}{0.7pt}}\\vspace{8pt}',
    esc(bp.appendixBody),
    '',
    '\\begin{tcolorbox}[colback=acSoft,colframe=acAccent,boxrule=0.7pt,arc=3pt]',
    '  {\\footnotesize\\bfseries Verification Checklist:} {\\footnotesize Ensure all equations, citations, datasets, and ethical disclosures are reviewed before formal department submission.}',
    '\\end{tcolorbox}',
  ].join('\n');

  const texSource = [
    `% Froggie Academic Document Template: ${bp.name}`,
    '\\documentclass[10pt,a4paper]{article}',
    '\\usepackage[top=0.5in,bottom=0.5in,left=0.58in,right=0.58in]{geometry}',
    '\\usepackage{booktabs,enumitem,hyperref,tabularx,tcolorbox,tikz,titlesec,xcolor}',
    '',
    `\\definecolor{acAccent}{HTML}{${bp.accentHex.replace('#', '')}}`,
    `\\definecolor{acSoft}{HTML}{${bp.secondaryHex.replace('#', '')}}`,
    '\\definecolor{acMuted}{HTML}{475569}',
    '\\definecolor{acInk}{HTML}{171D16}',
    '',
    '\\hypersetup{colorlinks=true,linkcolor=acAccent,urlcolor=acAccent}',
    '\\titleformat{\\section}{\\small\\bfseries\\color{acAccent}}{\\thesection.}{0.45em}{}[\\vspace{1pt}{\\color{acAccent!40}\\titlerule[0.5pt]}]',
    '\\titlespacing*{\\section}{0pt}{7pt}{3pt}',
    '\\setlength{\\parskip}{3.5pt}',
    '\\setlength{\\parindent}{0pt}',
    '\\pagestyle{empty}',
    '',
    '\\begin{document}',
    '\\color{acInk}',
    ...topHeader,
    '\\vspace{5pt}',
    '\\begin{tcolorbox}[colback=acSoft,colframe=acAccent!70,boxrule=0.6pt,arc=2pt,left=8pt,right=8pt,top=5pt,bottom=5pt]',
    `  {\\footnotesize\\bfseries\\color{acAccent} ${esc(bp.highlightBoxTitle)}:} {\\footnotesize ${esc(bp.highlightBoxText)}}`,
    '\\end{tcolorbox}',
    '',
    `\\section{${esc(bp.sectionOneTitle)}}`,
    `{\\footnotesize ${esc(bp.sectionOneBody)}}`,
    '',
    `\\section{${esc(bp.sectionTwoTitle)}}`,
    '\\begin{itemize}[leftmargin=14pt, itemsep=2pt, topsep=2pt]',
    ...bp.bulletItems.map((b) => `  \\item {\\footnotesize ${esc(b)}}`),
    '\\end{itemize}',
    '',
    '\\begin{tcolorbox}[colback=white,colframe=acAccent!45,boxrule=0.5pt,arc=2pt,left=7pt,right=7pt,top=4pt,bottom=4pt]',
    `  {\\footnotesize\\bfseries\\color{acAccent} Key Formulation:} {\\small\\ttfamily ${toCachedTexEquation(bp.equationTex)}}`,
    '\\end{tcolorbox}',
    '',
    `\\vspace{2pt}\\noindent{\\footnotesize\\bfseries\\color{acAccent} ${esc(bp.tableTitle)}}\\vspace{3pt}`,
    '\\begin{center}',
    '{\\footnotesize',
    '\\begin{tabularx}{\\linewidth}{@{}l X r@{}}',
    '\\toprule',
    `\\textbf{${esc(bp.tableHeaders[0])}} & \\textbf{${esc(bp.tableHeaders[1])}} & \\textbf{${esc(bp.tableHeaders[2])}} \\\\`,
    '\\midrule',
    ...bp.tableRows.map((r) => `\\textbf{${esc(r[0])}} & ${esc(r[1])} & ${esc(r[2])} \\\\`),
    '\\bottomrule',
    '\\end{tabularx}}',
    '\\end{center}',
    '',
    `\\section{${esc(bp.closingSectionTitle)}}`,
    `{\\footnotesize ${esc(bp.closingBody)}}`,
    '',
    '\\input{sections/appendix.tex}',
    '\\end{document}',
  ].join('\n');

  const files: ProjectFile[] = [
    { path: 'main.tex', content: texSource },
    { path: 'sections/appendix.tex', content: appendixContent },
  ];

  return { texSource, files, folders: ['sections'] };
}

const ACADEMIC_BLUEPRINTS: AcademicBlueprint[] = [
  {
    id: 'ac-phd-dissertation',
    name: 'PhD Dissertation Proposal',
    description: 'Navy doctoral dissertation chapter & committee proposal with research timeline and formal hypothesis.',
    category: 'Academic • PhD Thesis',
    style: 'university-crest',
    accentHex: '#1E3A8A',
    secondaryHex: '#EFF6FF',
    institutionLine: 'SCHOOL OF COMPUTING • DOCTORAL DISSERTATION COMMITTEE PROSPECTUS',
    docTitle: 'Verifiable Edge Intelligence for Privacy-Preserving Telemetry',
    metaLeftLabel: 'Candidate',
    metaLeftValue: 'Aarav Kulkarni (PhD Scholar)',
    metaRightLabel: 'Advisor',
    metaRightValue: 'Prof. R. Subramanian • Oct 2026',
    highlightBoxTitle: 'Central Thesis Statement',
    highlightBoxText:
      'Differential-privacy sketch aggregation combined with compact neural surrogates lowers edge uplink bandwidth by 78\\% while guaranteeing rigorous $(\\varepsilon, \\delta)$-privacy bounds.',
    sectionOneTitle: 'Motivation & Research Gap',
    sectionOneBody:
      'Millions of clinical wearables stream continuous sensor frames that risk leaking biometric identities when transmitted raw to centralized data lakes. Existing federated averaging rounds saturate constrained cellular links and break under intermittent connectivity.',
    sectionTwoTitle: 'Core Dissertation Contributions',
    bulletItems: [
      'Chapter 2 establishes tight sample-complexity bounds for quantized sketch updates under non-IID device drift.',
      'Chapter 3 implements an embedded zero-allocation C++/Wasm inference runtime tested across 60 sensor nodes.',
      'Chapter 4 validates formal privacy-utility curves on three multi-center benchmark health cohorts.',
    ],
    tableTitle: 'Table 1: Doctoral Milestone Schedule (2025--2027)',
    tableHeaders: ['Phase', 'Deliverable & Target Venue', 'Status / Target'],
    tableRows: [
      ['Phase I', 'Preliminary Exam & Sketch Bound Proofs (NeurIPS Workshop)', 'Completed'],
      ['Phase II', 'Multi-Node Testbed & Systems Artifact (ACM SenSys)', 'In Progress'],
      ['Phase III', 'Full Dissertation Defense & Open Benchmark Suite', 'May 2027'],
    ],
    equationTex: '\\Pr[\\mathcal{M}(D) \\in S] \\le e^{\\varepsilon} \\Pr[\\mathcal{M}(D\') \\in S] + \\delta',
    closingSectionTitle: 'Broader Impact & Data Availability',
    closingBody:
      'All simulator kernels and synthetic benchmark traces will be released under permissive Apache-2.0 licensing following thesis defense.',
    appendixTitle: 'Committee Signatures & Ethical Compliance Note',
    appendixBody:
      'All experiments operate exclusively on de-identified open datasets approved under Institutional Review Board Protocol #2026-CS-19.',
  },
  {
    id: 'ac-masters-thesis',
    name: "Master's Thesis Prospectus",
    description: 'Teal MS thesis planning document with methodology overview, milestone table, and evaluation metrics.',
    category: 'Academic • MS Thesis',
    style: 'proposal-matrix',
    accentHex: '#0F766E',
    secondaryHex: '#F0FDFA',
    institutionLine: 'DEPARTMENT OF COMPUTER SCIENCE • MASTER OF SCIENCE THESIS PROPOSAL',
    docTitle: 'Retrieval-Augmented Test Generation for Typed API Backends',
    metaLeftLabel: 'Author',
    metaLeftValue: 'Riya Sharma (MS Track)',
    metaRightLabel: 'Committee',
    metaRightValue: 'Dr. L. Novak, Dr. M. Rao',
    highlightBoxTitle: 'Executive Summary',
    highlightBoxText:
      'This thesis pairs static TypeScript AST dependency graphs with repository-wide RAG retrieval to synthesize regression tests covering uncovered edge guards automatically.',
    sectionOneTitle: 'Problem Definition',
    sectionOneBody:
      'Prompting general coding models with a single source file misses cross-module Zod validators, database RPC constraints, and auth rate-limiter policies. Grounding prompt synthesis inside static symbol neighborhoods minimizes compile-broken mock hallucinations.',
    sectionTwoTitle: 'Research Objectives',
    bulletItems: [
      'Construct a lightweight AST dependency extractor linking route handlers to schema validators cleanly.',
      'Benchmark test pass rate and branch coverage against 15 open-source Express + TypeScript microservices.',
      'Quantify CI execution latency budgets under sub-10s pull-request verification gates.',
    ],
    tableTitle: 'Experimental Baseline Comparison Matrix',
    tableHeaders: ['Approach', 'Context Strategy', 'Expected Coverage Gain'],
    tableRows: [
      ['Zero-Shot LLM Prompt', 'Current file snippet only', '+8.4\\% Branch Cov'],
      ['BM25 File Retrieval', 'Top-5 lexically similar files', '+16.1\\% Branch Cov'],
      ['AST + Hybrid RAG', 'Call-graph + schema + semantic chunking', '+27.8\\% Branch Cov'],
    ],
    equationTex: '\\text{CoverageLift} = \\frac{B_{\\text{after}} - B_{\\text{before}}}{B_{\\text{total}} - B_{\\text{before}}} \\times 100\\%',
    closingSectionTitle: 'Conclusion & Timeline',
    closingBody:
      'Final empirical validation concludes by Semester 4 Week 10, leaving four weeks dedicated to thesis manuscript polishing and open-source artifact packaging.',
    appendixTitle: 'Extended Experimental Datasets',
    appendixBody:
      'Target repositories encompass authentication gateways, payment webhooks, and document pipeline workers with deterministic seed tests.',
  },
  {
    id: 'ac-engineering-lab',
    name: 'Engineering Lab Experiment Report',
    description: 'Ocean blue laboratory experiment report with apparatus details, measured readings table, and error propagation.',
    category: 'Academic • Lab Report',
    style: 'lab-protocol',
    accentHex: '#0369A1',
    secondaryHex: '#F0F9FF',
    institutionLine: 'FACULTY OF ELECTRICAL & SYSTEMS ENGINEERING • LAB EXPERIMENT #04',
    docTitle: 'Step-Response & PID Damping Characterization of DC Servo Loops',
    metaLeftLabel: 'Lab Group',
    metaLeftValue: 'Team B4 (Roll: 24CS108, 24CS112)',
    metaRightLabel: 'Course Code',
    metaRightValue: 'EE-304 Control Systems Lab',
    highlightBoxTitle: 'Experiment Objective',
    highlightBoxText:
      'Identify electromechanical armature time constants empirically and tune discrete PID gains achieving under 5\\% overshoot with settling time below 180 ms.',
    sectionOneTitle: 'Apparatus & Experimental Setup',
    sectionOneBody:
      'A 24V brushed permanent-magnet servo coupled to a 2,048-PPR optical quadrature encoder was sampled at 1 kHz through a hardware Timer ISR. Step reference inputs (0 -> 60 rad/s) were logged cleanly over USB serial telemetry.',
    sectionTwoTitle: 'Key Laboratory Observations',
    bulletItems: [
      'Pure proportional control ($K_p = 1.4$) produced 24.6\\% overshoot and persistent steady-state offset under friction.',
      'Adding derivative filtering ($K_d = 0.08$) damped high-frequency encoder quantization jitter smoothly.',
      'Integral anti-windup clamping prevented saturation rebound after brief external torque stalls.',
    ],
    tableTitle: 'Table 1: Closed-Loop Step Response Readings (Target = 60 rad/s)',
    tableHeaders: ['Controller Tuning', 'Measured Metrics', 'Overshoot / Settle'],
    tableRows: [
      ['P-Only ($K_p=1.4$)', 'Rise 48ms; steady error 2.8 rad/s', '24.6\\% / 410 ms'],
      ['PI ($K_p=1.1, K_i=3.8$)', 'Zero steady error; mild ringing', '14.2\\% / 290 ms'],
      ['Tuned PID + Anti-Windup', 'Critically damped smooth settle', '3.8\\% / 145 ms'],
    ],
    equationTex: 'u[k] = K_p e[k] + K_i T_s \\sum_{j=0}^{k} e[j] + K_d \\frac{e[k] - e[k-1]}{T_s}',
    closingSectionTitle: 'Error Analysis & Conclusion',
    closingBody:
      'Experimental overshoot matched simulated second-order transfer models within 1.2\\%, confirming parameter calibration accuracy.',
    appendixTitle: 'Raw Sensor Calibration Logs',
    appendixBody:
      'Encoder quadrature counts verified against tachometer strobe reference across 200--3,000 RPM steady states.',
  },
  {
    id: 'ac-course-syllabus',
    name: 'University Course Syllabus',
    description: 'Emerald green faculty course syllabus with instructor office hours, weekly schedule, and grading rubric.',
    category: 'Academic • Syllabus',
    style: 'syllabus-grid',
    accentHex: '#059669',
    secondaryHex: '#ECFDF5',
    institutionLine: 'DEPARTMENT OF COMPUTER SCIENCE • AUTUMN SEMESTER 2026',
    docTitle: 'CS-412: Distributed Systems, Consensus & AI Infrastructure',
    metaLeftLabel: 'Instructor',
    metaLeftValue: 'Prof. Vikram Deshmukh',
    metaRightLabel: 'Schedule',
    metaRightValue: 'Tue/Thu 10:30 AM • Room LH-204',
    highlightBoxTitle: 'Course Description & Prerequisites',
    highlightBoxText:
      'Covers network partitions, Raft consensus, storage engines, vector indexing, and fault-tolerant backend design. Prerequisites: Operating Systems (CS-301) and Data Structures.',
    sectionOneTitle: 'Learning Outcomes',
    sectionOneBody:
      'Students build a replicated fault-tolerant key-value engine and an observability pipeline from scratch, mastering deterministic simulation testing and strict failure-mode analysis.',
    sectionTwoTitle: 'Course Policies & Academic Integrity',
    bulletItems: [
      'Programming labs may be discussed conceptually; submitted source code and proofs must be original individual work.',
      'Late lab budget grants 3 cumulative slip days across the term with zero penalty prior to final exam week.',
      'Weekly office hours run Wednesday 4:00--6:00 PM in CSE-312 and via department discussion forum.',
    ],
    tableTitle: 'Semester Modules & Grading Breakdown',
    tableHeaders: ['Week / Module', 'Core Topics & Readings', 'Weight'],
    tableRows: [
      ['Weeks 1--4', 'RPCs, Logical Clocks, Lamport Timestamps \\& Labs 1--2', '25\\% (Labs)'],
      ['Weeks 5--9', 'Raft Consensus, Leases, Compaction \\& Midterm Exam', '30\\% (Midterm)'],
      ['Weeks 10--14', 'Sharded Transactions, Hybrid RAG Indexing \\& Capstone Project', '45\\% (Project/Final)'],
    ],
    equationTex: '\\text{Final Score} = 0.25\\,L + 0.30\\,M + 0.45\\,(P + F)',
    closingSectionTitle: 'Required Texts & Resources',
    closingBody:
      'Core readings follow Kleppmann (Designing Data-Intensive Applications) plus original SOSP/OSDI papers posted weekly on the portal.',
    appendixTitle: 'Lab Submission Environment Guide',
    appendixBody:
      'All automated grading tests run inside deterministic Linux containers targeting Go 1.23 and TypeScript Node 22.',
  },
  {
    id: 'ac-problem-set',
    name: 'STEM Problem Set & Solutions',
    description: 'Clean monochrome homework & assignment sheet with student metadata header, proofs, and rubric.',
    category: 'Academic • Assignment',
    style: 'exam-formal',
    accentHex: '#1F2937',
    secondaryHex: '#F9FAFB',
    institutionLine: 'MATH-302 • PROBABILITY, RANDOM PROCESSES & GRAPH THEORY',
    docTitle: 'Problem Set 3: Markov Chains, Martingales & Tail Bounds',
    metaLeftLabel: 'Student / ID',
    metaLeftValue: 'Name: ___________________ (ID: ________)',
    metaRightLabel: 'Due Date',
    metaRightValue: 'Friday, 11:59 PM • Max: 100 pts',
    highlightBoxTitle: 'Submission Instructions',
    highlightBoxText:
      'Show all intermediate conditioning steps clearly. Justify every exchange of expectation and summation explicitly.',
    sectionOneTitle: 'Problem 1: Random Walk Hitting Time (30 pts)',
    sectionOneBody:
      'Consider a symmetric random walk $S_n = \\sum_{i=1}^n X_i$ where $X_i \\in \\{-1, +1\\}$ independently with $P(X_i=1)=p > 1/2$. Prove that $(1-p)/p$ yields a bounded martingale $M_n = ((1-p)/p)^{S_n}$ and compute the exact probability of hitting $+b$ before $-a$.',
    sectionTwoTitle: 'Problem 2 & 3 Breakdown',
    bulletItems: [
      '(35 pts) Derive the Chernoff upper tail bound for sums of independent Bernoulli trials with mean $\\mu$.',
      '(20 pts) Determine stationary distribution $\\pi P = \\pi$ and mixing rate for the 5-node barbell Markov chain.',
      '(15 pts) Implement Monte Carlo verification across $10^5$ trials reporting empirical 95\\% confidence intervals.',
    ],
    tableTitle: 'Problem Grading Rubric Breakdown',
    tableHeaders: ['Problem', 'Key Proof / Computation Criterion', 'Points'],
    tableRows: [
      ['Q1 (Martingale)', 'Correct stopping time verification via Optional Stopping', '30 pts'],
      ['Q2 (Chernoff)', 'Moment generating function optimization over $t > 0$', '35 pts'],
      ['Q3 (Stationary)', 'Spectral gap & empirical simulation error comparison', '35 pts'],
    ],
    equationTex: '\\Pr\\big(X \\ge (1+\\delta)\\mu\\big) \\le \\left(\\frac{e^{\\delta}}{(1+\\delta)^{1+\\delta}}\\right)^{\\mu}',
    closingSectionTitle: 'Bonus Challenge (+10 Extra Credit)',
    closingBody:
      'Generalize the Chernoff inequality to negatively correlated sampling without replacement using coupling arguments.',
    appendixTitle: 'Reference Formulas Sheet',
    appendixBody:
      'Jensen Inequality: $\\varphi(\\mathbb{E}[X]) \\le \\mathbb{E}[\\varphi(X)]$ holds for any convex real function $\\varphi$.',
  },
  {
    id: 'ac-grant-proposal',
    name: 'Research Grant & Fellowship Proposal',
    description: 'Indigo funded research grant template with Specific Aims box, budget breakdown, and broader impact.',
    category: 'Academic • Grant Proposal',
    style: 'university-crest',
    accentHex: '#4F46E5',
    secondaryHex: '#EEF2FF',
    institutionLine: 'NATIONAL COMPUTING FELLOWSHIP • RESEARCH GRANT APPLICATION',
    docTitle: 'Open Accessibility Tools for Multilingual STEM Document Authoring',
    metaLeftLabel: 'Principal Investigator',
    metaLeftValue: 'Dr. Kavita Iyer, Dept. of CSE',
    metaRightLabel: 'Requested Budget',
    metaRightValue: '\\$185,000 (24 Months)',
    highlightBoxTitle: 'Specific Aims Summary',
    highlightBoxText:
      'Build open browser-to-LaTeX voice accessibility infrastructure empowering motor-impaired researchers to author equation-heavy manuscripts cleanly in native languages.',
    sectionOneTitle: 'Project Rationale & Significance',
    sectionOneBody:
      'STEM publishing depends heavily on delicate LaTeX punctuation braces that impose high physical keystroke strain and exclude blind or motor-impaired scholars globally. Bridging neural speech decoding directly with syntax-safe TeX AST patching removes major authoring barriers.',
    sectionTwoTitle: 'Work Packages & Methodology',
    bulletItems: [
      'WP1: Open phonetic corpus for English + Indian regional scientific terminology across mathematics and CS.',
      'WP2: Real-time AST diagnostic repair preventing syntax-breaking edits when modifying equations by voice.',
      'WP3: Longitudinal accessibility evaluation with 60 graduate researchers across three partner universities.',
    ],
    tableTitle: '24-Month Grant Budget Summary',
    tableHeaders: ['Category', 'Allocation Description', 'Amount'],
    tableRows: [
      ['Graduate Fellows (2)', 'Two PhD research assistants @ 24 months stipends', '\\$96,000'],
      ['Compute & Datasets', 'Whisper ASR annotation trials & cloud evaluation nodes', '\\$42,000'],
      ['Equipment \\& Travel', 'Accessibility hardware kits \\& ACL/CHI dissemination', '\\$47,000'],
    ],
    equationTex: '\\text{Throughput Gain} = \\frac{\\text{Equations Authored/hr (Voice)}}{\\text{Baseline Keystrokes/Equation}}',
    closingSectionTitle: 'Intellectual Merit & Broader Impacts',
    closingBody:
      'All phonetic lexicons, TeX diagnostic validators, and benchmark datasets will be published openly for university disability centers.',
    appendixTitle: 'Prior Support & Infrastructure Readiness',
    appendixBody:
      'Applicant lab maintains dedicated GPU clusters and open Tectonic WASM/container authoring sandboxes.',
  },
  {
    id: 'ac-exam-question-paper',
    name: 'Formal Examination Question Paper',
    description: 'High-contrast institutional midterm/final exam sheet with time box, instructions, and sectioned questions.',
    category: 'Academic • Exam Paper',
    style: 'exam-formal',
    accentHex: '#171D16',
    secondaryHex: '#F4F4F5',
    institutionLine: 'INSTITUTE OF TECHNOLOGY • END-SEMESTER EXAMINATION (SET-A)',
    docTitle: 'CS-204: Operating Systems, Concurrency & Virtual Memory',
    metaLeftLabel: 'Time Allowed',
    metaLeftValue: '180 Minutes • Roll No: ____________',
    metaRightLabel: 'Maximum Marks',
    metaRightValue: '100 Marks (Closed Book)',
    highlightBoxTitle: 'Candidate Instructions',
    highlightBoxText:
      'Attempt ALL questions from Section A and any FOUR questions from Section B. Non-programmable calculators only. Label page diagrams cleanly.',
    sectionOneTitle: 'Section A: Short Conceptual Analysis (40 Marks)',
    sectionOneBody:
      'Explain clearly in 4--6 sentences per sub-part: (a) Why does a TLB shootdown across 16 CPU cores stall page-table invalidations? (b) Contrast copy-on-write `fork()` memory accounting vs. `posix\\_spawn()`. (c) Distinguish deadlock avoidance from starvation.',
    sectionTwoTitle: 'Section B: Analytical & Systems Design (15 Marks Each)',
    bulletItems: [
      'Q1: Design a bounded lock-free MPSC ring buffer citing exact acquire/release memory fences.',
      'Q2: Compute effective memory access latency for a 4-level x86-64 page walk at 98.5\\% TLB hit rate.',
      'Q3: Trace Multi-Level Feedback Queue scheduling timeline across 3 CPU-bound and 2 I/O-bound jobs.',
    ],
    tableTitle: 'Question Paper Marks Distribution Matrix',
    tableHeaders: ['Section', 'Topics Tested & Blooms Level', 'Marks'],
    tableRows: [
      ['Section A (Q1--Q4)', 'Processes, Signals, TLB Mechanics \\& Scheduling', '40 Marks'],
      ['Section B (Q5--Q7)', 'Synchronization Locks, Deadlocks \\& Page Replacement', '45 Marks'],
      ['Section C (Q8)', 'Crash-Consistent Journaling File System Design', '15 Marks'],
    ],
    equationTex: '\\text{EMAT} = h_{\\text{TLB}}(t_{\\text{TLB}} + t_{\\text{mem}}) + (1 - h_{\\text{TLB}})(t_{\\text{TLB}} + 5\\,t_{\\text{mem}})',
    closingSectionTitle: 'End of Question Paper Note',
    closingBody:
      'State any reasonable scheduling tie-breaking assumptions explicitly in your answer booklet before deriving quantitative numbers.',
    appendixTitle: 'Instructor Answer Key Outline',
    appendixBody:
      'Attach grading rubric weights and partial-credit checkpoints cleanly inside this modular file when generating answer keys.',
  },
  {
    id: 'ac-peer-review-report',
    name: 'Journal Peer-Review Referee Report',
    description: 'Amber-accented scientific peer-review evaluation form with scorecard table and itemized revision guide.',
    category: 'Academic • Peer Review',
    style: 'proposal-matrix',
    accentHex: '#B45309',
    secondaryHex: '#FFFBEB',
    institutionLine: 'ANONYMOUS REFEREE EVALUATION • MANUSCRIPT #JMLR-2026-841',
    docTitle: 'Referee Report: Quantized Graph Attention Networks at Edge',
    metaLeftLabel: 'Recommendation',
    metaLeftValue: 'Minor Revision Required',
    metaRightLabel: 'Confidence',
    metaRightValue: '4 / 5 (High Familiarity)',
    highlightBoxTitle: 'Overall Summary & Assessment',
    highlightBoxText:
      'The manuscript introduces a sound integer-only neighborhood softmax approximation with compelling ARM Cortex-M7 speedups, needing tighter ablation details on 16-layer over-smoothing.',
    sectionOneTitle: 'Strengths of the Submission',
    sectionOneBody:
      'The paper tackles a genuinely practical bottleneck in microcontroller GNN inference. Theoretical quantization error bounds in Section 3 are cleanly proved, and hardware latency measurements on real STM32 targets avoid simulator artifacts.',
    sectionTwoTitle: 'Required Revision Action Items',
    bulletItems: [
      'Major #1: Include runtime energy (mJ/graph) measurements alongside throughput in Table 2.',
      'Minor #1: Clarify why shift-approximation bias plateaus cleanly beyond bit-width $b=6$.',
      'Minor #2: Fix equation numbering mismatch between Eq. (4) and Appendix Lemma B.1.',
    ],
    tableTitle: 'Editorial Evaluation Scorecard',
    tableHeaders: ['Dimension', 'Reviewer Justification', 'Rating (1--5)'],
    tableRows: [
      ['Technical Soundness', 'Proofs complete; solid real-hardware verification', '4.5 / 5'],
      ['Novelty \\& Clarity', 'Clean fixed-point attention kernel, readable prose', '4.0 / 5'],
      ['Reproducibility', 'Weights and C source promising release post-accept', '4.0 / 5'],
    ],
    equationTex: '\\|\\hat{\\alpha}_{ij} - \\alpha_{ij}\\|_1 \\le C \\cdot 2^{-b} \\cdot \\sqrt{d_{\\text{head}}}',
    closingSectionTitle: 'Final Decision Justification',
    closingBody:
      'Pending inclusion of energy measurements and minor notation fixes, this manuscript makes a strong, publishable contribution.',
    appendixTitle: 'Confidential Note to Action Editor',
    appendixBody:
      'No plagiarism concerns or undeclared conflicts of interest observed during detailed line-by-line audit.',
  },
  {
    id: 'ac-capstone-design',
    name: 'Senior Capstone Design Spec',
    description: 'Crimson senior engineering capstone specification with requirements matrix, formula, and verification plan.',
    category: 'Academic • Capstone Spec',
    style: 'lab-protocol',
    accentHex: '#B91C1C',
    secondaryHex: '#FEF2F2',
    institutionLine: 'B.TECH SENIOR CAPSTONE PROJECT • SYSTEM DESIGN SPECIFICATION',
    docTitle: 'Autonomous Solar-Powered Agricultural Weed Detection Rover',
    metaLeftLabel: 'Team Roster',
    metaLeftValue: 'Devansh Patel, Aditi Roy, Karan S.',
    metaRightLabel: 'Sponsor',
    metaRightValue: 'AgriTech Robotics Capstone',
    highlightBoxTitle: 'System Scope & Operational Target',
    highlightBoxText:
      'Deliver a 4-wheel differential rover identifying broadleaf weeds at >93\\% precision under outdoor sunlight and operating 6 continuous hours on a 48V LiFePO4 battery.',
    sectionOneTitle: 'Hardware & Embedded Software Architecture',
    sectionOneBody:
      'A Jetson Orin Nano runs TensorRT-quantized YOLOv8 detection at 30 FPS over dual stereo cameras, dispatching solenoid actuator triggers over CAN-FD to an STM32 motor controller at 200 Hz.',
    sectionTwoTitle: 'Key Engineering Verification Tests',
    bulletItems: [
      'IP65 dust/splash enclosure verification under simulated 20 mm/hr irrigation spray.',
      'Closed-loop row-following accuracy within $\\pm 3.5$ cm RMS error across uneven soil.',
      'Battery runtime audit confirming >6.2h autonomous duty cycle including actuator firing.',
    ],
    tableTitle: 'Requirements Traceability Matrix',
    tableHeaders: ['Req ID', 'Engineering Constraint & Metric Target', 'Verification'],
    tableRows: [
      ['REQ-01', 'Detect target weeds cleanly under 90k lux glare (>93\\% F1)', 'Field Plot A'],
      ['REQ-02', 'Actuator latency < 35 ms from frame capture to nozzle valve', 'Oscilloscope'],
      ['REQ-03', 'Emergency RF kill-switch stops motors within < 150 ms', 'Safety Bench'],
    ],
    equationTex: '\\Delta t_{\\text{fire}} = t_{\\text{cam}} + t_{\\text{TRT}} + t_{\\text{CAN}} \\le 32\\text{ ms}',
    closingSectionTitle: 'Risk Register & Mitigation',
    closingBody:
      'Optical mud occlusion on camera lenses is mitigated via air-knife wiper bursts every 15 minutes and fallback IMU odometry.',
    appendixTitle: 'Bill of Materials & Wiring Schematic Notes',
    appendixBody:
      'Full KiCad schematics and CAN bus DBC message definitions are documented cleanly in the team repository.',
  },
  {
    id: 'ac-literature-matrix',
    name: 'Systematic Literature Review Matrix',
    description: 'Violet graduate seminar literature survey comparing papers across methods, datasets, and limitations.',
    category: 'Academic • Lit Survey',
    style: 'proposal-matrix',
    accentHex: '#6D28D9',
    secondaryHex: '#F5F3FF',
    institutionLine: 'GRADUATE RESEARCH SEMINAR • SYSTEMATIC LITERATURE SYNTHESIS',
    docTitle: 'A Comparative Survey of Long-Horizon LLM Agent Benchmarks',
    metaLeftLabel: 'Reviewer',
    metaLeftValue: 'Siddharth Verma',
    metaRightLabel: 'Studies Audited',
    metaRightValue: 'N = 48 Papers (2022--2026)',
    highlightBoxTitle: 'PRISMA Screening Summary',
    highlightBoxText:
      'Screened 312 candidate ArXiv/ACL/NeurIPS papers -> removed 194 duplicates/short notes -> retained 48 reproducible agent benchmarks.',
    sectionOneTitle: 'Taxonomy of Agent Evaluation Axes',
    sectionOneBody:
      'Early agent benchmarks scored single-turn function syntax, missing multi-step error recovery, tool schema drift, and destructive guardrails. Contemporary suites stress deterministic state verification inside containerized sandboxes.',
    sectionTwoTitle: 'Recurring Open Gaps Across Literature',
    bulletItems: [
      'Data Contamination: 62\\% of static web benchmarks leak solutions into pretraining mixes.',
      'Cost-Normalized Scoring: Few benchmarks penalize excessive 40-step token loops cleanly.',
      'Safety Confirmation: Quantitative testing of human-in-the-loop approval gates remains sparse.',
    ],
    tableTitle: 'Comparative Literature Matrix (Representative Studies)',
    tableHeaders: ['Paper / Venue', 'Core Contribution \\& Env', 'Key Limitation'],
    tableRows: [
      ['ReAct (ICLR 2023)', 'Interleaved Chain-of-Thought + search tool traces', 'Lacks rollback verification'],
      ['SWE-bench (ICLR 2024)', 'Real GitHub Python issue patches + unit suite', 'Heavy Docker latency'],
      ['WebArena (ICLR 2024)', 'Self-hosted web clones for UI agent actions', 'Fragile DOM selectors'],
    ],
    equationTex: '\\text{EfficiencyScore} = \\frac{\\text{Pass@1}}{\\log_{10}(\\text{TokensUsed} + 10)}',
    closingSectionTitle: 'Research Agenda Forward',
    closingBody:
      'Future benchmarks should grade verification pass rates normalized against median wall latency and destructive action safety.',
    appendixTitle: 'Complete PRISMA Keyword Search Strings',
    appendixBody:
      'Boolean search strings run across Semantic Scholar, ACL Anthology, and IEEE Xplore up through Q4 2026.',
  },
  {
    id: 'ac-statement-of-purpose',
    name: 'Graduate Statement of Purpose (SoP)',
    description: 'Clean cyan-bordered academic Statement of Purpose highlighting research fit, publications, and goals.',
    category: 'Academic • Admissions SoP',
    style: 'proposal-matrix',
    accentHex: '#0E7490',
    secondaryHex: '#F0F9FF',
    institutionLine: 'GRADUATE ADMISSIONS • STATEMENT OF PURPOSE (PHD / MS CS)',
    docTitle: 'Statement of Purpose: Systems Verification & Reliable AI',
    metaLeftLabel: 'Applicant',
    metaLeftValue: 'Ananya Deshmukh',
    metaRightLabel: 'Target Program',
    metaRightValue: 'PhD in Computer Science (Fall 2027)',
    highlightBoxTitle: 'Research Vision Statement',
    highlightBoxText:
      'My objective is to bridge formal static program verification with modern language agents so automated software engineering tools carry machine-checked safety guarantees.',
    sectionOneTitle: 'Academic Preparation & Research Trajectory',
    sectionOneBody:
      'During my undergraduate thesis on deterministic TypeScript test harnesses, I discovered how frequently ungrounded LLM code patches break cross-file invariants. Building Froggie Studio\'s single-hunk LaTeX repair engine taught me to constrain generative outputs mathematically rather than trusting raw completion text.',
    sectionTwoTitle: 'Why Your Department & Faculty Alignment',
    bulletItems: [
      'Systems Verification Lab aligns cleanly with my interest in sandboxed compiler telemetry and replay.',
      'Recent faculty work on hybrid database retrieval parallels my PostgreSQL HNSW/FTS indexing engine.',
      'Long-term ambition: Advance verified developer tools as a principal systems researcher or faculty member.',
    ],
    tableTitle: 'Summary of Selected Research Artifacts & Output',
    tableHeaders: ['Artifact / Role', 'Technical Contribution Summary', 'Year / Outcome'],
    tableRows: [
      ['Froggie AI Engine', 'Single-hunk LaTeX AST fixer + Hybrid RAG engine', '2026 (Open Code)'],
      ['Distributed Systems RA', 'Raft lease failover profiler reducing P99 tail latency', '2025 (Preprint)'],
      ['Algorithms TA Lead', 'Mentored 180 undergraduates in proofs \\& C++ labs', '2024--2025'],
    ],
    equationTex: '\\text{Verified AI} = \\text{Neural Synthesis} \\cap \\text{Formal Invariant Guards}',
    closingSectionTitle: 'Conclusion',
    closingBody:
      'Thank you for considering my application; I welcome the opportunity to contribute rigor and production systems curiosity to your research group.',
    appendixTitle: 'Referees & Academic Transcript Summary',
    appendixBody:
      'CGPA: 9.42 / 10.0 • Letters enclosed from Dr. R. Subramanian, Dr. M. Rao, and Engineering Lead.',
  },
  {
    id: 'ac-internship-progress',
    name: 'Research Internship Progress Report',
    description: 'Slate formal internship summary report detailing weekly milestones, technical deliverables, and mentor review.',
    category: 'Academic • Internship Report',
    style: 'lab-protocol',
    accentHex: '#334155',
    secondaryHex: '#F8FAFC',
    institutionLine: 'SUMMER UNDERGRADUATE RESEARCH FELLOWSHIP (SURF) • FINAL REPORT',
    docTitle: 'Optimizing PDF Incremental Parsing & Interactive Hotspots',
    metaLeftLabel: 'Intern Fellow',
    metaLeftValue: 'Pranav Joshi (Pre-Final B.Tech)',
    metaRightLabel: 'Host Mentor',
    metaRightValue: 'Dr. Elena Novak • 12 Weeks',
    highlightBoxTitle: 'Internship Executive Outcome',
    highlightBoxText:
      'Cut browser PDF re-render jitter by 64\\% via ResizeObserver DPI scaling and shipped coordinate-accurate clickable hyperlink overlays.',
    sectionOneTitle: 'Technical Scope & Implementation',
    sectionOneBody:
      'Large multi-page PDF documents re-rendered blindly on every React parent state tick caused noticeable canvas flicker. Decoupling PDF binary decoding into memoized page canvases with deferred cleanup eliminated visible flashes cleanly.',
    sectionTwoTitle: 'Key Engineering Deliverables',
    bulletItems: [
      'Authored non-blocking annotation coordinate mapper supporting external `https:` and `mailto:` hotspots.',
      'Built pre-compiled Docker Tectonic bundle cache cutting cold compile startup time to ~350ms.',
      'Expanded Vitest unit test coverage across LaTeX parsers and path-traversal guards.',
    ],
    tableTitle: '12-Week Milestone Completion Tracker',
    tableHeaders: ['Sprint Window', 'Milestone Focus', 'Status'],
    tableRows: [
      ['Weeks 1--4', 'Audit legacy canvas flicker & profile PDF.js worker memory', 'Delivered'],
      ['Weeks 5--8', 'Ship clickable link overlays + dark-mode CSS invert filter', 'Delivered'],
      ['Weeks 9--12', 'Benchmark compile pipeline & present final lab seminar', 'Approved'],
    ],
    equationTex: '\\text{Scale}_{\\text{device}} = \\text{clamp}(1.0, \\text{DPR}, 2.5) \\times \\frac{W_{\\text{css}}}{W_{\\text{page}}}',
    closingSectionTitle: 'Mentor Evaluation Summary',
    closingBody:
      'Demonstrated strong full-stack TypeScript ownership, methodical root-cause debugging, and clean documentation habits throughout the 12-week fellowship.',
    appendixTitle: 'Committed Pull Requests & Verification Notes',
    appendixBody:
      'All feature modules verified via automated unit tests (`vitest`) and strict `tsc --noEmit` production checks.',
  },
  {
    id: 'ac-colloquium-abstract',
    name: 'Department Seminar & Colloquium Brief',
    description: 'Forest green academic seminar flyer & talk brief featuring speaker bio card, abstract, and schedule.',
    category: 'Academic • Colloquium',
    style: 'university-crest',
    accentHex: '#065F46',
    secondaryHex: '#ECFDF5',
    institutionLine: 'DEPARTMENT OF COMPUTER SCIENCE • DISTINGUISHED COLLOQUIUM SERIES',
    docTitle: 'Invited Talk: Deterministic Testing of Production Distributed Systems',
    metaLeftLabel: 'Speaker',
    metaLeftValue: 'Dr. Meera Subramanian (Principal Engineer)',
    metaRightLabel: 'Venue & Time',
    metaRightValue: 'Auditorium 101 • Thu 4:00 PM',
    highlightBoxTitle: 'Talk Abstract',
    highlightBoxText:
      'How deterministic simulation engines uncover subtle race conditions, clock-skew split brains, and silent disk corruptions in seconds—long before production outages occur.',
    sectionOneTitle: 'Why Real Networks Hide Bugs Until Year Two',
    sectionOneBody:
      'Standard integration suites pass cleanly under local loopback localhost speeds yet shatter under asymmetric packet reordering, paused virtual machines, and partial disk stalls. Replacing real wall clocks and RNG sockets with seeded virtual clocks turns rare Heisenbugs into 1-second unit tests.',
    sectionTwoTitle: 'Key Audience Takeaways',
    bulletItems: [
      'Architecting abstract time/network/disk adapters enabling 1,000x faster deterministic fault injection.',
      'Debugging rare partial-write failures reproducibly using a single 64-bit random seed.',
      'Applying continuous fuzzing properties to state machines, consensus logs, and rate limiters.',
    ],
    tableTitle: 'Colloquium Agenda & Q\\&A Schedule',
    tableHeaders: ['Time Slot', 'Session Segment', 'Location'],
    tableRows: [
      ['4:00 -- 4:10 PM', 'Faculty Introduction \\& Refreshments', 'CS Main Lobby'],
      ['4:10 -- 5:00 PM', 'Keynote Technical Presentation + Live Demo', 'Auditorium 101'],
      ['5:00 -- 5:30 PM', 'Graduate Student Open Q\\&A Roundtable', 'Seminar Room 2B'],
    ],
    equationTex: '\\text{Trace}(\\text{Run}) = \\mathcal{F}(\\text{Seed}_{64},\\; \\text{FaultSchedule},\\; \\text{BinaryVersion})',
    closingSectionTitle: 'About the Speaker',
    closingBody:
      'Dr. Meera Subramanian leads storage correctness engineering with 14+ years building consensus databases and automated verification tooling.',
    appendixTitle: 'Recommended Pre-Talk Reading List',
    appendixBody:
      'Optional pre-reading: FoundationDB Deterministic Simulation Testing (SIGMOD 2021).',
  },
  {
    id: 'ac-ieee-poster-brief',
    name: 'Conference Extended Abstract Brief',
    description: 'Terracotta compact two-part conference extended abstract & poster summary with metric comparison table.',
    category: 'Academic • Extended Abstract',
    style: 'proposal-matrix',
    accentHex: '#C2410C',
    secondaryHex: '#FFF7ED',
    institutionLine: 'SYMPOSIUM ON APPLIED AI ENGINEERING • POSTER EXTENDED ABSTRACT',
    docTitle: 'Speech-to-AST Repair: Low-Latency Coding & Document Accessibility',
    metaLeftLabel: 'Authors',
    metaLeftValue: 'Sujeet Kumar \\& Froggie Research',
    metaRightLabel: 'Poster Booth',
    metaRightValue: 'Track B • Poster #P-42',
    highlightBoxTitle: '20-Second Elevator Summary',
    highlightBoxText:
      'Pairing WebAudio VAD ring-buffer capture with Groq Whisper (`whisper-large-v3-turbo`) and deterministic client command matching enables hands-free LaTeX & app workflows under 185ms.',
    sectionOneTitle: 'System Overview & Architecture',
    sectionOneBody:
      'Instead of streaming raw every-word transcripts into slow multi-turn LLM pipelines, common navigation, file creation, rename, and compilation utterances resolve via local sub-5ms pattern dispatchers while analytical queries escalate smoothly to Hybrid RAG.',
    sectionTwoTitle: 'Core Design Insights Demonstrated at Booth P-42',
    bulletItems: [
      'Pre-roll PCM ring buffer preserves opening consonant syllables clipped by naive mic triggers.',
      'Whisper segment `no\\_speech\\_prob` filtering eliminates phantom "Thank you." hallucinations.',
      'Queued cross-page command bus drains queued UI mutations immediately upon target page mount.',
    ],
    tableTitle: 'Poster Benchmark Summary',
    tableHeaders: ['Pipeline Mode', 'Observed Turnaround Latency', 'Success Rate'],
    tableRows: [
      ['Browser WebSpeech Only', 'Inconsistent Hinglish spelling', '69.4\\%'],
      ['Cloud LLM Every Turn', '1,920 ms median response', '86.0\\%'],
      ['Pre-Roll Whisper + Local Bus', '185 ms local / 780 ms LLM', '96.4\\%'],
    ],
    equationTex: '\\text{Latency}_{\\text{perceived}} = T_{\\text{VAD}} + T_{\\text{encode}} + \\min(T_{\\text{local}}, T_{\\text{RAG}})',
    closingSectionTitle: 'Live Interactive Demo Available',
    closingBody:
      'Visit Poster #P-42 with test microphones to evaluate bilingual Hinglish commands on real multi-file LaTeX projects.',
    appendixTitle: 'QR Code & Artifact Repository Reference',
    appendixBody:
      'Full evaluation benchmarks and Vitest voice capture unit suites are open inside the companion repository.',
  },
  {
    id: 'ac-honors-term-paper',
    name: "Honors Term Paper & Bibliography",
    description: 'Charcoal formal humanities/CS honors term paper with thesis statement, critical analysis, and sources.',
    category: 'Academic • Term Paper',
    style: 'exam-formal',
    accentHex: '#1E293B',
    secondaryHex: '#F1F5F9',
    institutionLine: 'HONORS COLLEGE SEMINAR • CRITICAL INQUIRY TERM PAPER',
    docTitle: 'Algorithmic Transparency & High-Stakes Hiring Screeners',
    metaLeftLabel: 'Student',
    metaLeftValue: 'Neha Choudhary (Honors Track)',
    metaRightLabel: 'Faculty Reader',
    metaRightValue: 'Prof. Claire Beaumont',
    highlightBoxTitle: 'Central Thesis Statement',
    highlightBoxText:
      'Opaque automated resume screeners conflate formatting quirks with candidate competence; interpretable rubric breakdowns paired with counterfactual explanations foster fairness and candidate agency.',
    sectionOneTitle: 'Historical Context of Automated Screening',
    sectionOneBody:
      'Early Applicant Tracking Systems converted two-column graphic resumes unpredictably into garbled plaintext tokens, silently penalizing qualified applicants over column styling rather than technical depth.',
    sectionTwoTitle: 'Criteria for Accountable Hiring Scoring',
    bulletItems: [
      'Explainability: Every score deduction should cite explicit JD keywords or missing quantification.',
      'No Synthetic Hallucination: Optimization tools must flag unproven skills requiring candidate confirmation.',
      'Format Resilience: Parsing both semantic sections and raw machine-readable PDF layouts transparently.',
    ],
    tableTitle: 'Audit Comparison of Screening Paradigms',
    tableHeaders: ['Screener Design', 'Transparency to Applicant', 'Fairness Risk'],
    tableRows: [
      ['Black-Box Neural Ranker', 'Zero score attribution or feedback', 'High proxy drift'],
      ['Naive Exact-Keyword Count', 'Gameable via hidden white-text stuffing', 'High false negatives'],
      ['Auditable Multi-Axis Rubric', 'Transparent weights + skill proof checks', 'Low / Verifiable'],
    ],
    equationTex: '\\text{AuditScore} = 0.35\\,S_{\\text{skills}} + 0.25\\,S_{\\text{exp}} + 0.20\\,S_{\\text{proj}} + 0.20\\,S_{\\text{edu/fmt}}',
    closingSectionTitle: 'Conclusion & Annotated Sources',
    closingBody:
      'Designing hiring technology around inspectable rubrics aligns institutional efficiency directly with candidate dignity and verifiable skill demonstration.',
    appendixTitle: 'Annotated Bibliography Notes',
    appendixBody:
      '1. Barocas & Selbst (2016), "Big Data\'s Disparate Impact," California Law Review. 2. Binns (2018), "Fairness in Machine Learning: Lessons from Political Philosophy."',
  },
];

export function getAcademicSeedTemplates(): SeedTemplateRecord[] {
  return ACADEMIC_BLUEPRINTS.map((bp) => {
    const built = buildAcademicTex(bp);
    return {
      id: bp.id,
      name: bp.name,
      description: bp.description,
      category: bp.category,
      document_kind: 'academic',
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

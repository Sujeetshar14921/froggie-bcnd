import assert from 'node:assert/strict';
import test from 'node:test';
import { runAtsAnalysisEngine } from '../src/services/atsEngine.js';
import type { ResumeDocument } from '../src/types/domain.js';

test('ATS engine handles skills boundaries cleanly without mock bias', async () => {
  const doc: ResumeDocument = {
    id: 'test-resume-1',
    title: 'Sample_Candidate',
    template: 'classic',
    sectionOrder: ['personal', 'links', 'summary', 'experience', 'skills', 'education'],
    sectionLabels: {},
    updatedAt: new Date().toISOString(),
    data: {
      personal: {
        fullName: 'Priya Verma',
        headline: 'Backend Developer',
        email: 'priya@example.com',
        phone: '+91 99999 88888',
        location: 'Pune',
        photoUrl: '',
      },
      links: [{ label: 'GitHub', url: 'https://github.com/priya' }],
      summary: 'Built TypeScript and PostgreSQL services for fintech workflows.',
      education: [{ school: 'IIT Pune', degree: 'B.Tech CS', period: '2020-2024', gpa: '8.7' }],
      experience: [
        {
          role: 'Software Engineer',
          company: 'Acme Corp',
          period: '2024-2026',
          bullets: 'Engineered REST APIs in TypeScript reducing p95 latency by 30%.',
        },
      ],
      projects: [],
      skills: {
        languages: 'TypeScript, C++',
        frameworks: 'gRPC, React',
        tools: 'PostgreSQL',
      },
      certifications: [],
      achievements: [],
      custom: [],
    },
  };

  const jd = [
    'Software Engineer — Fintech Team',
    'Requirements:',
    '- Strong proficiency in TypeScript, PostgreSQL, and Docker',
    '- Experience building REST APIs',
    'Nice to have:',
    '- Go or Kubernetes experience is good to have',
  ].join('\n');

  const result = await runAtsAnalysisEngine({
    doc,
    jobDescription: jd,
    acceptedIds: [],
  });

  // C++ and gRPC sit on the languages/frameworks boundary and are not in experience bullets
  assert.ok(result.listedNotProven.includes('C++'), 'Should detect C++ as unproven');
  assert.ok(result.listedNotProven.includes('gRPC'), 'Should detect gRPC as unproven');

  // "good to have" must NOT count as "Go" inside must-have section
  const goKeyword = result.keywordDetails.find((k) => k.term === 'Go');
  assert.ok(goKeyword, 'Go should be recognized in nice-to-have section');
  assert.equal(goKeyword.importance, 'nice-to-have');

  // Ensure no hardcoded Aarav/Postman mock leaks into suggestions
  for (const s of result.suggestions) {
    assert.equal(s.beforeText.includes('14 payment endpoints'), false);
  }
});

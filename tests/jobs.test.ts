import assert from 'node:assert/strict';
import type { AddressInfo } from 'node:net';
import test from 'node:test';

process.env.NODE_ENV = 'test';
process.env.SUPABASE_URL = '';
process.env.SUPABASE_ANON_KEY = '';
process.env.SUPABASE_SERVICE_ROLE_KEY = '';

const { createApp } = await import('../src/app.js');
const {
  computeNextRoundAt,
  inferStatusFromRoundName,
  sanitizeHttpUrl,
  summarizeJobApplications,
} = await import('../src/services/jobRepo.js');
import type { JobApplication } from '../src/types/domain.js';

test('jobRepo utilities infer round stages, sanitize links, and compute next scheduled round', () => {
  assert.equal(sanitizeHttpUrl('careers.example.com/jobs/1'), 'https://careers.example.com/jobs/1');
  assert.equal(sanitizeHttpUrl('javascript:alert(1)'), null);

  assert.equal(inferStatusFromRoundName('OA / HackerRank Test', 'applied'), 'assessment');
  assert.equal(inferStatusFromRoundName('Recruiter Phone Screen', 'applied'), 'screening');
  assert.equal(inferStatusFromRoundName('HR Final Round', 'interviewing'), 'hr');
  assert.equal(inferStatusFromRoundName('Technical Round 1', 'applied'), 'interviewing');

  const nextAt = computeNextRoundAt(
    [
      {
        id: 'r1',
        name: 'Applied',
        status: 'cleared',
        updatedAt: '2026-12-20T10:00:00.000Z',
      },
      {
        id: 'r2',
        name: 'Technical Round 2',
        status: 'scheduled',
        scheduledAt: '2026-12-31T10:00:00.000Z',
        updatedAt: '2026-12-28T10:00:00.000Z',
      },
      {
        id: 'r3',
        name: 'Technical Round 1',
        status: 'scheduled',
        scheduledAt: '2026-12-30T08:00:00.000Z',
        updatedAt: '2026-12-28T10:00:00.000Z',
      },
    ],
    'interviewing',
  );
  assert.equal(nextAt, '2026-12-30T08:00:00.000Z');
  assert.equal(
    computeNextRoundAt(
      [
        {
          id: 'r1',
          name: 'Technical Round 1',
          status: 'scheduled',
          scheduledAt: '2026-12-30T08:00:00.000Z',
          updatedAt: '2026-12-28T10:00:00.000Z',
        },
      ],
      'rejected',
    ),
    null,
  );
});

test('summarizeJobApplications aggregates counts and excludes closed jobs from upcoming interview highlights', () => {
  const sampleJobs: JobApplication[] = [
    {
      id: 'j1',
      company: 'Razorpay',
      role: 'Frontend Engineer',
      status: 'applied',
      appliedDate: '2026-12-27',
      notes: '',
      rounds: [{ id: 'a1', name: 'Applied', status: 'cleared', updatedAt: '2026-12-27T10:00:00.000Z' }],
      createdAt: '2026-12-27T10:00:00.000Z',
      updatedAt: '2026-12-27T10:00:00.000Z',
    },
    {
      id: 'j2',
      company: 'Flipkart',
      role: 'SDE 1',
      status: 'interviewing',
      appliedDate: '2026-12-24',
      notes: '',
      rounds: [
        {
          id: 'b1',
          name: 'Machine Coding Round',
          status: 'scheduled',
          scheduledAt: '2026-12-30T11:30:00.000Z',
          meetingUrl: 'https://meet.google.com/abc-defg-hij',
          updatedAt: '2026-12-28T09:00:00.000Z',
        },
      ],
      createdAt: '2026-12-24T10:00:00.000Z',
      updatedAt: '2026-12-28T09:00:00.000Z',
    },
    {
      id: 'j3',
      company: 'Old Co',
      role: 'Intern',
      status: 'rejected',
      appliedDate: '2026-12-10',
      notes: '',
      rounds: [
        {
          id: 'c1',
          name: 'Old Screen',
          status: 'scheduled',
          scheduledAt: '2026-12-29T06:00:00.000Z',
          updatedAt: '2026-12-20T09:00:00.000Z',
        },
      ],
      createdAt: '2026-12-10T10:00:00.000Z',
      updatedAt: '2026-12-20T09:00:00.000Z',
    },
    {
      id: 'j4',
      company: 'Stripe',
      role: 'Software Engineer',
      status: 'offer',
      appliedDate: '2026-12-01',
      notes: '',
      rounds: [{ id: 'd1', name: 'Final Round', status: 'cleared', updatedAt: '2026-12-25T10:00:00.000Z' }],
      createdAt: '2026-12-01T10:00:00.000Z',
      updatedAt: '2026-12-25T10:00:00.000Z',
    },
  ];

  const summary = summarizeJobApplications(sampleJobs);
  assert.equal(summary.totalApplications, 4);
  assert.equal(summary.appliedCount, 1);
  assert.equal(summary.inProgressCount, 1);
  assert.equal(summary.offersCount, 1);
  assert.equal(summary.rejectedCount, 1);
  assert.equal(summary.scheduledCount, 1);
  assert.equal(summary.nextScheduledJob?.company, 'Flipkart');
  assert.equal(summary.nextScheduledJob?.roundName, 'Machine Coding Round');
});

test('/api/jobs enforces authentication on GET and POST', async () => {
  const app = createApp();
  const server = app.listen(0);
  await new Promise<void>((resolve) => server.once('listening', resolve));
  const { port } = server.address() as AddressInfo;
  const baseUrl = `http://127.0.0.1:${port}`;

  try {
    const listRes = await fetch(`${baseUrl}/api/jobs`);
    assert.equal(listRes.status, 401);

    const createRes = await fetch(`${baseUrl}/api/jobs`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ company: 'Acme', role: 'SWE' }),
    });
    assert.equal(createRes.status, 401);
  } finally {
    await new Promise<void>((resolve, reject) => {
      server.close((err) => (err ? reject(err) : resolve()));
    });
  }
});

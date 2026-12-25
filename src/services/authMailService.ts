import tls from 'node:tls';
import { env } from '../config/env.js';

export interface ConfirmationEmailPayload {
  toEmail: string;
  fullName: string;
  confirmationUrl: string;
}

function escapeHtml(text: string): string {
  return text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

export function buildConfirmationEmailMessage(
  fromAddress: string,
  payload: ConfirmationEmailPayload,
): { subject: string; rawMime: string } {
  const safeName = escapeHtml(payload.fullName || 'there');
  const safeUrl = escapeHtml(payload.confirmationUrl);
  const subject = 'Confirm your Froggie email to activate login';
  const boundary = `froggie-boundary-${Date.now()}`;

  const textBody = [
    `Hi ${payload.fullName || 'there'},`,
    '',
    'Thanks for signing up for Froggie! Please confirm your email address by opening the link below before logging in with your email and password:',
    '',
    payload.confirmationUrl,
    '',
    'If you did not create this account, you can safely ignore this email.',
  ].join('\r\n');

  const htmlBody = [
    '<div style="font-family:Inter,Arial,sans-serif;max-width:560px;margin:0 auto;padding:24px;border:1px solid #e2e8f0;border-radius:12px;color:#171d16;background:#ffffff;">',
    '  <h2 style="margin:0 0 12px;color:#14532d;font-size:20px;">Confirm your Froggie account</h2>',
    `  <p style="margin:0 0 14px;line-height:1.55;">Hi <strong>${safeName}</strong>,</p>`,
    '  <p style="margin:0 0 18px;line-height:1.55;">Please confirm your email address so you can log in to Froggie using your email and password:</p>',
    `  <p style="margin:0 0 20px;"><a href="${safeUrl}" style="display:inline-block;padding:12px 22px;background:#166534;color:#ffffff;text-decoration:none;border-radius:8px;font-weight:600;">Confirm Email Address</a></p>`,
    '  <p style="margin:0 0 8px;font-size:12px;color:#475569;">Or copy this link into your browser:</p>',
    `  <p style="margin:0 0 18px;font-size:12px;word-break:break-all;color:#334155;">${safeUrl}</p>`,
    '  <p style="margin:0;font-size:12px;color:#64748b;">If you did not create an account on Froggie, you can ignore this message.</p>',
    '</div>',
  ].join('\r\n');

  const rawMime = [
    `From: "Froggie Auth" <${fromAddress}>`,
    `To: <${payload.toEmail}>`,
    `Subject: ${subject}`,
    'MIME-Version: 1.0',
    `Content-Type: multipart/alternative; boundary="${boundary}"`,
    '',
    `--${boundary}`,
    'Content-Type: text/plain; charset="utf-8"',
    'Content-Transfer-Encoding: 8bit',
    '',
    textBody,
    '',
    `--${boundary}`,
    'Content-Type: text/html; charset="utf-8"',
    'Content-Transfer-Encoding: 8bit',
    '',
    htmlBody,
    '',
    `--${boundary}--`,
    '',
  ].join('\r\n');

  return { subject, rawMime };
}

async function sendSmtpCommand(
  socket: tls.TLSSocket,
  command: string | null,
  expectedCodePrefix: string,
): Promise<string> {
  return new Promise((resolve, reject) => {
    let buffer = '';
    const timeout = setTimeout(() => {
      cleanup();
      reject(new Error(`SMTP timeout waiting for ${expectedCodePrefix}`));
    }, 12000);

    const onData = (chunk: Buffer) => {
      buffer += chunk.toString('utf8');
      const lines = buffer.split(/\r?\n/).filter(Boolean);
      const lastLine = lines[lines.length - 1] ?? '';
      if (/^\d{3}\s/.test(lastLine)) {
        cleanup();
        if (!lastLine.startsWith(expectedCodePrefix)) {
          reject(new Error(`SMTP error: ${lastLine}`));
          return;
        }
        resolve(buffer);
      }
    };

    const onError = (err: Error) => {
      cleanup();
      reject(err);
    };

    const cleanup = () => {
      clearTimeout(timeout);
      socket.off('data', onData);
      socket.off('error', onError);
    };

    socket.on('data', onData);
    socket.on('error', onError);
    if (command !== null) {
      socket.write(`${command}\r\n`);
    }
  });
}

/** Sends an email confirmation link directly via configured Gmail / TLS SMTP server. */
export async function sendConfirmationEmailViaSmtp(
  payload: ConfirmationEmailPayload,
): Promise<void> {
  if (!env.isGmailSmtpConfigured) {
    throw new Error('Gmail SMTP credentials are not configured.');
  }

  const { host, port, user, pass, from } = env.smtp;
  const fromEmail = from || user;
  const { rawMime } = buildConfirmationEmailMessage(fromEmail, payload);

  const socket = tls.connect({ host, port, servername: host });
  await new Promise<void>((resolve, reject) => {
    socket.once('secureConnect', () => resolve());
    socket.once('error', reject);
  });

  try {
    await sendSmtpCommand(socket, null, '220');
    await sendSmtpCommand(socket, 'EHLO froggie.local', '250');
    await sendSmtpCommand(socket, 'AUTH LOGIN', '334');
    await sendSmtpCommand(socket, Buffer.from(user, 'utf8').toString('base64'), '334');
    await sendSmtpCommand(socket, Buffer.from(pass, 'utf8').toString('base64'), '235');
    await sendSmtpCommand(socket, `MAIL FROM:<${fromEmail}>`, '250');
    await sendSmtpCommand(socket, `RCPT TO:<${payload.toEmail}>`, '250');
    await sendSmtpCommand(socket, 'DATA', '354');
    const dotStuffed = rawMime.replace(/^\./gm, '..');
    await sendSmtpCommand(socket, `${dotStuffed}\r\n.`, '250');
    await sendSmtpCommand(socket, 'QUIT', '221').catch(() => {});
  } finally {
    socket.end();
  }
}

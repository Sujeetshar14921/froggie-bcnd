import crypto from 'node:crypto';
import net from 'node:net';
import tls from 'node:tls';
import { env } from '../config/env.js';

export interface ConfirmationEmailPayload {
  toEmail: string;
  fullName: string;
  confirmationUrl: string;
}

export interface PasswordResetOtpEmailPayload {
  toEmail: string;
  fullName: string;
  otpCode: string;
  resetUrl?: string;
}

function escapeHtml(text: string): string {
  return text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function buildMultipartEmailMessage(params: {
  fromAddress: string;
  toEmail: string;
  subject: string;
  textBody: string;
  htmlBody: string;
}): { subject: string; rawMime: string } {
  const boundary = `froggie-boundary-${Date.now()}-${crypto.randomBytes(4).toString('hex')}`;
  const senderDomain = params.fromAddress.split('@')[1] || 'froggie.site';
  const messageId = `<${Date.now()}.${crypto.randomBytes(6).toString('hex')}@${senderDomain}>`;

  const rawMime = [
    `From: "Froggie Auth" <${params.fromAddress}>`,
    `To: <${params.toEmail}>`,
    `Subject: ${params.subject}`,
    `Date: ${new Date().toUTCString()}`,
    `Message-ID: ${messageId}`,
    'MIME-Version: 1.0',
    `Content-Type: multipart/alternative; boundary="${boundary}"`,
    '',
    `--${boundary}`,
    'Content-Type: text/plain; charset="utf-8"',
    'Content-Transfer-Encoding: 8bit',
    '',
    params.textBody,
    '',
    `--${boundary}`,
    'Content-Type: text/html; charset="utf-8"',
    'Content-Transfer-Encoding: 8bit',
    '',
    params.htmlBody,
    '',
    `--${boundary}--`,
    '',
  ].join('\r\n');

  return { subject: params.subject, rawMime };
}

export function buildConfirmationEmailMessage(
  fromAddress: string,
  payload: ConfirmationEmailPayload,
): { subject: string; rawMime: string } {
  const safeName = escapeHtml(payload.fullName || 'there');
  const safeUrl = escapeHtml(payload.confirmationUrl);
  const subject = 'Confirm your Froggie email to activate login';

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

  return buildMultipartEmailMessage({
    fromAddress,
    toEmail: payload.toEmail,
    subject,
    textBody,
    htmlBody,
  });
}

export function buildPasswordResetOtpEmailMessage(
  fromAddress: string,
  payload: PasswordResetOtpEmailPayload,
): { subject: string; rawMime: string } {
  const safeName = escapeHtml(payload.fullName || 'there');
  const safeOtp = escapeHtml(payload.otpCode);
  const safeUrl = payload.resetUrl ? escapeHtml(payload.resetUrl) : '';
  const subject = `${payload.otpCode} is your Froggie password reset OTP`;

  const textBody = [
    `Hi ${payload.fullName || 'there'},`,
    '',
    `Your Froggie password reset OTP code is: ${payload.otpCode}`,
    '',
    'Enter this OTP on the Froggie Forgot Password screen to set a new password.',
    ...(payload.resetUrl ? ['', 'Or open this direct recovery link:', payload.resetUrl] : []),
    '',
    'If you did not request a password reset, you can safely ignore this email.',
  ].join('\r\n');

  const htmlBody = [
    '<div style="font-family:Inter,Arial,sans-serif;max-width:560px;margin:0 auto;padding:24px;border:1px solid #e2e8f0;border-radius:12px;color:#171d16;background:#ffffff;">',
    '  <h2 style="margin:0 0 12px;color:#14532d;font-size:20px;">Password Reset OTP</h2>',
    `  <p style="margin:0 0 14px;line-height:1.55;">Hi <strong>${safeName}</strong>,</p>`,
    '  <p style="margin:0 0 14px;line-height:1.55;">Use this verification OTP on Froggie to reset your password:</p>',
    `  <div style="margin:0 0 18px;padding:16px 20px;background:#f0fdf4;border:1px solid #bbf7d0;border-radius:10px;text-align:center;font-family:monospace;font-size:28px;font-weight:700;letter-spacing:6px;color:#14532d;">${safeOtp}</div>`,
    ...(safeUrl
      ? [
          `  <p style="margin:0 0 16px;"><a href="${safeUrl}" style="display:inline-block;padding:10px 18px;background:#166534;color:#ffffff;text-decoration:none;border-radius:8px;font-weight:600;font-size:14px;">Or Reset via Direct Link</a></p>`,
        ]
      : []),
    '  <p style="margin:0;font-size:12px;color:#64748b;">This OTP expires automatically. If you did not request a reset, you can ignore this email.</p>',
    '</div>',
  ].join('\r\n');

  return buildMultipartEmailMessage({
    fromAddress,
    toEmail: payload.toEmail,
    subject,
    textBody,
    htmlBody,
  });
}

async function sendSmtpCommand(
  socket: net.Socket | tls.TLSSocket,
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
      if (!buffer.endsWith('\n')) return;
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

async function connectSmtpTransport(host: string, port: number): Promise<tls.TLSSocket> {
  if (port === 465) {
    const socket = tls.connect({ host, port, servername: host });
    await new Promise<void>((resolve, reject) => {
      socket.once('secureConnect', () => resolve());
      socket.once('error', reject);
    });
    await sendSmtpCommand(socket, null, '220');
    await sendSmtpCommand(socket, 'EHLO froggie.local', '250');
    return socket;
  }

  const plainSocket = net.connect({ host, port });
  await new Promise<void>((resolve, reject) => {
    plainSocket.once('connect', () => resolve());
    plainSocket.once('error', reject);
  });
  await sendSmtpCommand(plainSocket, null, '220');
  await sendSmtpCommand(plainSocket, 'EHLO froggie.local', '250');
  await sendSmtpCommand(plainSocket, 'STARTTLS', '220');

  const upgraded = tls.connect({ socket: plainSocket, servername: host });
  await new Promise<void>((resolve, reject) => {
    upgraded.once('secureConnect', () => resolve());
    upgraded.once('error', reject);
  });
  await sendSmtpCommand(upgraded, 'EHLO froggie.local', '250');
  return upgraded;
}

async function sendRawMimeViaSmtp(toEmail: string, rawMime: string): Promise<void> {
  if (!env.isGmailSmtpConfigured) {
    throw new Error('Gmail/SMTP credentials are not configured.');
  }

  const { host, port, user, pass, from } = env.smtp;
  const fromEmail = from || user;
  const socket = await connectSmtpTransport(host, port);

  try {
    await sendSmtpCommand(socket, 'AUTH LOGIN', '334');
    await sendSmtpCommand(socket, Buffer.from(user, 'utf8').toString('base64'), '334');
    await sendSmtpCommand(socket, Buffer.from(pass, 'utf8').toString('base64'), '235');
    await sendSmtpCommand(socket, `MAIL FROM:<${fromEmail}>`, '250');
    await sendSmtpCommand(socket, `RCPT TO:<${toEmail}>`, '250');
    await sendSmtpCommand(socket, 'DATA', '354');
    const dotStuffed = rawMime.replace(/^\./gm, '..');
    await sendSmtpCommand(socket, `${dotStuffed}\r\n.`, '250');
    await sendSmtpCommand(socket, 'QUIT', '221').catch(() => {});
  } finally {
    socket.end();
  }
}

/** Sends an email confirmation link directly via configured Gmail / TLS SMTP server. */
export async function sendConfirmationEmailViaSmtp(
  payload: ConfirmationEmailPayload,
): Promise<void> {
  const fromEmail = env.smtp.from || env.smtp.user;
  const { rawMime } = buildConfirmationEmailMessage(fromEmail, payload);
  await sendRawMimeViaSmtp(payload.toEmail, rawMime);
}

/** Sends a password reset OTP (with fallback link) via configured Gmail / TLS SMTP server. */
export async function sendPasswordResetOtpEmailViaSmtp(
  payload: PasswordResetOtpEmailPayload,
): Promise<void> {
  const fromEmail = env.smtp.from || env.smtp.user;
  const { rawMime } = buildPasswordResetOtpEmailMessage(fromEmail, payload);
  await sendRawMimeViaSmtp(payload.toEmail, rawMime);
}

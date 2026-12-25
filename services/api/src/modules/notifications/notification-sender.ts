import { Inject, Injectable, Optional } from '@nestjs/common';
import { createSign } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { CONFIG } from '../../config/config';
import type { AppConfig } from '../../config/config';
import { LOGGER } from '../../common/logger.module';
import type { Logger } from '../../common/logger';

/**
 * Outbound notification senders. HTTP-only (stdlib `fetch`), one adapter per
 * provider behind an interface; nothing here logs message content beyond ids.
 * Unconfigured senders are inert no-ops (dev/test); deployed config requires
 * the backing env vars (see config.ts), so a deployed boot never silently
 * drops a crisis notification.
 */
export interface PushMessage {
  token: string;
  title: string;
  body: string;
  alertId: string;
  step: string;
}
export interface EmailMessage {
  to: string;
  subject: string;
  text: string;
}
export interface SmsMessage {
  to: string;
  body: string;
}
export interface PushSender {
  send(m: PushMessage): Promise<void>;
}
export interface EmailSender {
  send(m: EmailMessage): Promise<void>;
}
export interface SmsSender {
  send(m: SmsMessage): Promise<void>;
}
type FetchFn = typeof fetch;
/** Test seam: HTTP implementation. Nest provides global fetch when unbound. */
export const FETCH_FN = Symbol('FETCH_FN');

async function postJson(fetchFn: FetchFn, url: string, body: unknown, headers: Record<string, string>, what: string): Promise<void> {
  const res = await fetchFn(url, {
    method: 'POST',
    headers: { 'content-type': 'application/json', ...headers },
    body: JSON.stringify(body),
  });
  if (!res.ok) throw new Error(`${what} failed: HTTP ${res.status}`);
}

interface ServiceAccount {
  project_id: string;
  client_email: string;
  private_key: string;
}

/** `env://VAR` holds the JSON text; any other ref is a file path. */
export function loadServiceAccount(ref: string, env: NodeJS.ProcessEnv = process.env): ServiceAccount {
  const text = ref.startsWith('env://')
    ? env[ref.slice('env://'.length)] ?? ''
    : readFileSync(ref, 'utf8');
  const parsed = JSON.parse(text) as ServiceAccount;
  if (!parsed.project_id || !parsed.client_email || !parsed.private_key) {
    throw new Error('FCM service account missing project_id/client_email/private_key');
  }
  return parsed;
}

function b64url(input: Buffer | string): string {
  return Buffer.from(input).toString('base64url');
}

/** FCM v1 send: OAuth2 service-account JWT exchange, then per-token POST. */
@Injectable()
export class FcmPushSender implements PushSender {
  constructor(
    @Inject(CONFIG) private readonly config: AppConfig,
    @Inject(LOGGER) private readonly logger: Logger,
    @Optional() @Inject(FETCH_FN) private readonly fetchFn: FetchFn = fetch,
  ) {}

  private accessToken(sa: ServiceAccount): string {
    const now = Math.floor(Date.now() / 1000);
    const unsigned = `${b64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }))}.${b64url(
      JSON.stringify({
        iss: sa.client_email,
        scope: 'https://www.googleapis.com/auth/firebase.messaging',
        aud: 'https://oauth2.googleapis.com/token',
        iat: now,
        exp: now + 3600,
      }),
    )}`;
    const sig = createSign('RSA-SHA256').update(unsigned).sign(sa.private_key);
    return `${unsigned}.${b64url(sig)}`;
  }

  async send(m: PushMessage): Promise<void> {
    if (!this.config.fcmServiceAccountRef) return;
    const sa = loadServiceAccount(this.config.fcmServiceAccountRef);
    const jwt = this.accessToken(sa);
    const tokenRes = await this.fetchFn('https://oauth2.googleapis.com/token', {
      method: 'POST',
      headers: { 'content-type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        assertion: jwt,
      }),
    });
    if (!tokenRes.ok) throw new Error(`FCM token exchange failed: HTTP ${tokenRes.status}`);
    const { access_token } = (await tokenRes.json()) as { access_token: string };
    await postJson(
      this.fetchFn,
      `https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`,
      {
        message: {
          token: m.token,
          notification: { title: m.title, body: m.body },
          data: { alertId: m.alertId, step: m.step },
        },
      },
      { authorization: `Bearer ${access_token}` },
      'FCM send',
    );
    this.logger.info({ alertId: m.alertId, step: m.step }, 'push sent');
  }
}

@Injectable()
export class SendGridEmailSender implements EmailSender {
  constructor(
    @Inject(CONFIG) private readonly config: AppConfig,
    @Inject(LOGGER) private readonly logger: Logger,
    @Optional() @Inject(FETCH_FN) private readonly fetchFn: FetchFn = fetch,
  ) {}

  async send(m: EmailMessage): Promise<void> {
    if (!this.config.sendgridApiKey || !this.config.notificationFromEmail) return;
    await postJson(
      this.fetchFn,
      'https://api.sendgrid.com/v3/mail/send',
      {
        personalizations: [{ to: [{ email: m.to }] }],
        from: { email: this.config.notificationFromEmail },
        subject: m.subject,
        content: [{ type: 'text/plain', value: m.text }],
      },
      { authorization: `Bearer ${this.config.sendgridApiKey}` },
      'SendGrid send',
    );
    this.logger.info({ to: m.to }, 'email sent');
  }
}

/** Provider-agnostic SMS: POST {to, body} to SMS_WEBHOOK_URL with bearer key. */
@Injectable()
export class WebhookSmsSender implements SmsSender {
  constructor(
    @Inject(CONFIG) private readonly config: AppConfig,
    @Inject(LOGGER) private readonly logger: Logger,
    @Optional() @Inject(FETCH_FN) private readonly fetchFn: FetchFn = fetch,
  ) {}

  async send(m: SmsMessage): Promise<void> {
    if (!this.config.smsWebhookUrl || !this.config.smsProviderKey) return;
    await postJson(
      this.fetchFn,
      this.config.smsWebhookUrl,
      { to: m.to, body: m.body },
      { authorization: `Bearer ${this.config.smsProviderKey}` },
      'SMS send',
    );
    this.logger.info({ to: m.to }, 'sms sent');
  }
}

import { dispatchEscalation } from '../../src/modules/crisis/escalation.processor';
import {
  loadServiceAccount,
  SendGridEmailSender,
  WebhookSmsSender,
} from '../../src/modules/notifications/notification-sender';
import type { AppConfig } from '../../src/config/config';

const logger = { info: () => {}, warn: () => {}, error: () => {} };

function config(over: Partial<AppConfig> = {}): AppConfig {
  return {
    notificationFromEmail: 'alerts@solace.example',
    sendgridApiKey: 'sg-test',
    smsWebhookUrl: 'https://sms.example/send',
    smsProviderKey: 'sms-key',
    organisationSmsNumber: '+8801000000000',
    ...over,
  } as AppConfig;
}

describe('notification senders (HTTP shape)', () => {
  it('SendGrid: posts expected payload, no-op when unconfigured', async () => {
    const calls: Array<[string, RequestInit]> = [];
    const fetchFn = (async (url: string, init: RequestInit) => {
      calls.push([url, init]);
      return { ok: true, status: 202 };
    }) as unknown as typeof fetch;
    const sender = new SendGridEmailSender(config(), logger as never, fetchFn);
    await sender.send({ to: 't@example.org', subject: 's', text: 'body' });
    expect(calls).toHaveLength(1);
    expect(calls[0][0]).toBe('https://api.sendgrid.com/v3/mail/send');
    const body = JSON.parse(calls[0][1].body as string);
    expect(body.from.email).toBe('alerts@solace.example');
    expect(body.personalizations[0].to[0].email).toBe('t@example.org');

    const off = new SendGridEmailSender(config({ sendgridApiKey: null }), logger as never, fetchFn);
    await off.send({ to: 't@example.org', subject: 's', text: 'body' });
    expect(calls).toHaveLength(1);
  });

  it('SMS webhook: bearer auth, throws on HTTP error', async () => {
    const ok = (async () => ({ ok: true, status: 200 })) as unknown as typeof fetch;
    await new WebhookSmsSender(config(), logger as never, ok).send({ to: '+1', body: 'x' });
    const bad = (async () => ({ ok: false, status: 500 })) as unknown as typeof fetch;
    await expect(
      new WebhookSmsSender(config(), logger as never, bad).send({ to: '+1', body: 'x' }),
    ).rejects.toThrow(/HTTP 500/);
  });

  it('loadServiceAccount: env:// ref parses JSON, rejects incomplete', () => {
    const json = JSON.stringify({ project_id: 'p', client_email: 'a@b', private_key: 'k' });
    expect(loadServiceAccount('env://SA', { SA: json } as NodeJS.ProcessEnv).project_id).toBe('p');
    expect(() => loadServiceAccount('env://SA', { SA: '{}' } as NodeJS.ProcessEnv)).toThrow();
  });
});

describe('dispatchEscalation', () => {
  function makeDeps(over: { therapist?: { id: string; email: string | null } | null; cfg?: AppConfig; pushFail?: boolean; smsFail?: boolean } = {}) {
    const sent = { push: [] as string[], email: 0, sms: [] as string[], flags: [] as string[] };
    const repo = {
      findActiveTherapist: async () => (over.therapist === undefined ? { id: 'th1', email: 't@example.org' } : over.therapist),
      therapistDeviceTokens: async () => ['tok1', 'tok2'],
      createSafetyFlag: async (_u: string, r: string) => { sent.flags.push(r); },
    };
    const push = {
      send: async (m: { token: string }) => {
        if (over.pushFail) throw new Error('fcm down');
        sent.push.push(m.token);
      },
    };
    const email = { send: async () => { sent.email++; } };
    const sms = {
      send: async (m: { to: string; body: string }) => {
        if (over.smsFail) throw new Error('sms down');
        sent.sms.push(`${m.to}|${m.body}`);
      },
    };
    return {
      sent,
      deps: { repo, push, email, sms, config: over.cfg ?? config(), logger } as never,
    };
  }

  it('t0: pushes every therapist device + email, no SMS, no flag', async () => {
    const { sent, deps } = makeDeps();
    await dispatchEscalation(deps, { alertId: 'a1', userId: 'p1', step: 't0' });
    expect(sent.push).toEqual(['tok1', 'tok2']);
    expect(sent.email).toBe(1);
    expect(sent.sms).toHaveLength(0);
    expect(sent.flags).toHaveLength(0);
  });

  it('t6h: neutral organisation SMS with callback number only', async () => {
    const { sent, deps } = makeDeps();
    await dispatchEscalation(deps, { alertId: 'a1', userId: 'p1', step: 't6h' });
    expect(sent.sms).toEqual(['+8801000000000|[Solace] A user needs support. Callback: +8801000000000']);
  });

  it('t6h SMS failure / missing org number -> safety flag', async () => {
    const a = makeDeps({ smsFail: true });
    await dispatchEscalation(a.deps, { alertId: 'a1', userId: 'p1', step: 't6h' });
    expect(a.sent.flags).toEqual(['sms_delivery_failed']);
    const b = makeDeps({ cfg: config({ organisationSmsNumber: null }) });
    await dispatchEscalation(b.deps, { alertId: 'a1', userId: 'p1', step: 't6h' });
    expect(b.sent.flags).toEqual(['sms_delivery_failed']);
    expect(b.sent.sms).toHaveLength(0);
  });

  it('no therapist: nothing sent except t6h SMS path', async () => {
    const { sent, deps } = makeDeps({ therapist: null });
    await dispatchEscalation(deps, { alertId: 'a1', userId: 'p1', step: 't30' });
    expect(sent.push).toHaveLength(0);
    expect(sent.email).toBe(0);
  });
});

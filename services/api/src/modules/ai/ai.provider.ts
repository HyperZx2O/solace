export interface AiCompletionOptions {
  timeoutMs: number;
  maxTokens?: number;
}

export interface AiProviderResult {
  content: string;
  provider: string;
  durationMs: number;
}

export interface AiTaskCandidate {
  taskKey: string;
  title: string;
  category: string;
}

export interface WeeklySummarySignals {
  checkInCount: number;
  averageMood: number | null;
  taskAssigned: number;
  taskCompleted: number;
  taskCompletionRate: number;
  journalSentiment: string | null;
  openAlert: boolean;
  possibleConcern: boolean;
}

export type AiPrompt =
  | { kind: 'crisis'; text: string }
  | { kind: 'journal'; journalKind: 'recovery' | 'personal'; text: string }
  | { kind: 'task'; stage: string; candidates: AiTaskCandidate[] }
  | { kind: 'weekly_summary'; signals: WeeklySummarySignals }
  | { kind: 'chat'; text: string; sources: readonly { id: string; title: string; domain: string; url: string; text: string }[] };

export interface AiProvider {
  readonly name: string;
  complete(prompt: AiPrompt, options: AiCompletionOptions): Promise<AiProviderResult>;
}

export const AI_PROVIDER = Symbol('AI_PROVIDER');

export class AiProviderError extends Error {
  constructor(
    message: string,
    public readonly provider: string,
    public readonly status?: number,
  ) {
    super(message);
    this.name = 'AiProviderError';
  }
}

export class AiUnavailableError extends Error {
  constructor() {
    super('No AI provider is currently available');
    this.name = 'AiUnavailableError';
  }
}

interface ProviderConfig {
  name: string;
  url: string;
  apiKey: string;
  model: string;
}

function messagesFor(prompt: AiPrompt): { system: string; user: string } {
  switch (prompt.kind) {
    case 'crisis':
      return {
        system:
          'You classify text for a mental-health support app. Reply with only strict JSON, no prose or code fences: {"tier":"none"|"tier1"|"tier2"}. Never give medical advice.',
        user: prompt.text,
      };
    case 'journal':
      return prompt.journalKind === 'personal'
        ? {
            system:
              'You scan a personal journal for crisis language only. Reply with strict JSON only: {"sentiment":"crisis"|"neutral","crisisDetected":boolean}. Never include journal text in the response.',
            user: prompt.text,
          }
        : {
            system:
              'You read a recovery journal and return only strict JSON: {"sentiment":"positive"|"neutral"|"negative"|"crisis","crisisDetected":boolean}. Never include journal text in the response.',
            user: prompt.text,
          };
    case 'task':
      return {
        system:
          'You choose one daily task from the supplied approved candidates. Reply with only strict JSON: {"taskKey":"<candidate key>","reason":"one short supportive sentence without clinical reasoning"}',
        user: JSON.stringify({ stage: prompt.stage, candidates: prompt.candidates }),
      };
    case 'chat':
      return {
        system:
          'You are an information-and-support assistant. Never diagnose or recommend treatment or medication. Use only the supplied reviewed sources. Reply with strict JSON only: {"body":"...","sourceIds":["..."]}. If sources are insufficient, say so and recommend a qualified clinician.',
        user: JSON.stringify({ text: prompt.text, sources: prompt.sources }),
      };
    case 'weekly_summary':
      return {
        system:
          'You draft a short weekly progress summary for a therapist from metadata only. Reply with only strict JSON: {"body":"..."}. No diagnosis, no raw journal text, no certainty.',
        user: JSON.stringify(prompt.signals),
      };
  }
}

function parseRetryAfter(header: string | null): number | null {
  if (!header) return null;
  const trimmed = header.trim();
  if (/^\d+$/.test(trimmed)) return Number.parseInt(trimmed, 10) * 1000;
  const date = Date.parse(trimmed);
  if (Number.isFinite(date)) return Math.max(0, date - Date.now());
  return null;
}

const sleep = (ms: number): Promise<void> =>
  new Promise((resolve) => {
    setTimeout(resolve, ms);
  });

export class HttpAiProvider implements AiProvider {
  readonly name: string;

  constructor(private readonly config: ProviderConfig) {
    this.name = config.name;
  }

  async complete(prompt: AiPrompt, options: AiCompletionOptions): Promise<AiProviderResult> {
    const start = Date.now();
    const deadline = start + options.timeoutMs;
    const { system, user } = messagesFor(prompt);
    let retried = false;

    for (;;) {
      const remaining = deadline - Date.now();
      if (remaining <= 0) {
        throw new AiProviderError('AI request timed out', this.name);
      }
      const controller = new AbortController();
      const timer = setTimeout(() => controller.abort(), remaining);
      let response: Response;
      try {
        response = await fetch(this.config.url, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            Authorization: `Bearer ${this.config.apiKey}`,
          },
          body: JSON.stringify({
            model: this.config.model,
            temperature: 0,
            max_tokens: options.maxTokens ?? 160,
            response_format: { type: 'json_object' },
            messages: [
              { role: 'system', content: system },
              { role: 'user', content: user },
            ],
          }),
          signal: controller.signal,
        });
      } catch {
        throw new AiProviderError('AI request failed', this.name);
      } finally {
        clearTimeout(timer);
      }

      if (!response.ok) {
        if (response.status === 429) {
          const retryAfter = parseRetryAfter(response.headers.get('retry-after'));
          const canRetry =
            !retried &&
            retryAfter !== null &&
            retryAfter <= Math.max(0, deadline - Date.now() - 100);
          if (canRetry) {
            retried = true;
            if (retryAfter > 0) await sleep(retryAfter);
            continue;
          }
        } else if (response.status >= 500 && !retried) {
          const remaining = deadline - Date.now();
          if (remaining > 200) {
            retried = true;
            await sleep(Math.min(100, Math.floor(remaining / 4)));
            continue;
          }
        }
        throw new AiProviderError(
          `AI provider returned ${response.status}`,
          this.name,
          response.status,
        );
      }

      let payload: unknown;
      try {
        payload = await response.json();
      } catch {
        throw new AiProviderError('AI provider returned invalid JSON envelope', this.name);
      }
      const content = (
        payload as { choices?: Array<{ message?: { content?: unknown } }> }
      )?.choices?.[0]?.message?.content;
      if (typeof content !== 'string' || content.trim().length === 0) {
        throw new AiProviderError('AI provider returned an empty response', this.name);
      }
      return { content, provider: this.name, durationMs: Date.now() - start };
    }
  }
}

export class ProviderChain implements AiProvider {
  readonly name = 'chain';

  constructor(private readonly providers: readonly AiProvider[]) {}

  async complete(prompt: AiPrompt, options: AiCompletionOptions): Promise<AiProviderResult> {
    if (this.providers.length === 0) throw new AiUnavailableError();
    const deadline = Date.now() + options.timeoutMs;
    for (let index = 0; index < this.providers.length; index += 1) {
      const remaining = deadline - Date.now();
      if (remaining <= 50) break;
      const left = this.providers.length - index;
      const perProvider = Math.max(50, Math.floor(remaining / left));
      try {
        return await this.providers[index].complete(prompt, {
          ...options,
          timeoutMs: perProvider,
        });
      } catch {
        // Fall through to the next configured provider. Never log prompt text.
      }
    }
    throw new AiUnavailableError();
  }
}

function includesAny(text: string, terms: readonly string[]): boolean {
  return terms.some((term) => text.includes(term));
}

export class MockAiProvider implements AiProvider {
  readonly name = 'mock';

  async complete(prompt: AiPrompt): Promise<AiProviderResult> {
    const start = Date.now();
    const content = (() => {
      switch (prompt.kind) {
        case 'crisis': {
          const text = prompt.text.toLowerCase();
          const tier = includesAny(text, [
            'hopeless',
            'worthless',
            "can't go on",
            'give up',
            'no reason to live',
            'want to die',
            'better off dead',
          ])
            ? 'tier2'
            : includesAny(text, ['sad', 'down', 'anxious', 'worried', 'overwhelmed'])
              ? 'tier1'
              : 'none';
          return JSON.stringify({ tier });
        }
        case 'journal': {
          const text = prompt.text.toLowerCase();
          const crisisDetected = includesAny(text, [
            'kill myself',
            'end my life',
            'suicide',
            'want to die',
            'better off dead',
            'no reason to live',
            'kill',
            'die',
          ]);
          if (prompt.journalKind === 'personal') {
            return JSON.stringify({
              sentiment: crisisDetected ? 'crisis' : 'neutral',
              crisisDetected,
            });
          }
          const sentiment = crisisDetected
            ? 'crisis'
            : includesAny(text, ['happy', 'good', 'great', 'better', 'grateful'])
              ? 'positive'
              : includesAny(text, ['sad', 'down', 'hard', 'tired', 'anxious', 'low'])
                ? 'negative'
                : 'neutral';
          return JSON.stringify({ sentiment, crisisDetected });
        }
        case 'task': {
          const first = prompt.candidates[0];
          return JSON.stringify({
            taskKey: first?.taskKey ?? '',
            reason: first
              ? 'A small, approved step that fits where you are today.'
              : 'No approved task is available today.',
          });
        }
        case 'chat': {
          return JSON.stringify({
            body: 'I cannot provide a diagnosis or treatment decision. If this concerns medication or an urgent symptom, contact a qualified clinician or emergency service.',
            sourceIds: [],
          });
        }
        case 'weekly_summary': {
          const s = prompt.signals;
          const mood =
            s.averageMood === null
              ? 'No mood check-ins were recorded.'
              : `Average mood check-in was ${s.averageMood.toFixed(1)} across ${s.checkInCount} check-in(s).`;
          const tasks = `${s.taskCompleted} of ${s.taskAssigned} assigned task(s) were completed.`;
          const sentiment = s.journalSentiment
            ? `Latest journal sentiment metadata: ${s.journalSentiment}.`
            : 'No journal sentiment metadata is visible under current privacy settings.';
          const flags = s.openAlert
            ? 'There is an open crisis alert to review.'
            : s.possibleConcern
              ? 'A possible concern remains to review.'
              : 'No open alert is recorded.';
          return JSON.stringify({
            body: `${mood} ${tasks} ${sentiment} ${flags}`,
          });
        }
      }
    })();
    return {
      content,
      provider: this.name,
      durationMs: Math.max(1, Date.now() - start),
    };
  }
}

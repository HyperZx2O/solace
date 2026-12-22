import type { Logger } from 'pino';
import { MockAiProvider } from '../../src/modules/ai/ai.provider';
import { AiService, parseStrictJson } from '../../src/modules/ai/ai.service';
import { RagService } from '../../src/modules/ai/rag.service';
import { RagIngestionService } from '../../src/modules/ai/rag-ingestion.service';

const logger = {
  warn: jest.fn(),
  info: jest.fn(),
  error: jest.fn(),
} as unknown as Logger;

function service(provider: ConstructorParameters<typeof AiService>[1]) {
  return new AiService({ aiCrisisTimeoutMs: 1800 } as never, provider, logger);
}

describe('AI core', () => {
  beforeEach(() => jest.clearAllMocks());

  it('accepts only strict JSON objects with exactly the expected keys', () => {
    expect(parseStrictJson('{"tier":"tier1"}', ['tier'])).toEqual({ tier: 'tier1' });
    expect(() => parseStrictJson('```json\n{"tier":"tier1"}\n```', ['tier'])).toThrow();
    expect(() => parseStrictJson('{"tier":"tier1","extra":true}', ['tier'])).toThrow();
    expect(() => parseStrictJson('{"tier":"tier1"} trailing', ['tier'])).toThrow();
  });

  it('uses the deterministic mock in tests and classifies crisis signals', async () => {
    const ai = service(new MockAiProvider());
    const tier2 = await ai.classify('I feel hopeless');
    expect(tier2).toMatchObject({ tier: 'tier2', provider: 'mock', available: true });
    const none = await ai.classify('Today was ordinary');
    expect(none).toMatchObject({ tier: 'none', available: true });
  });

  it('runs journal scans with personal journal limited to crisis language', async () => {
    const ai = service(new MockAiProvider());
    const recovery = await ai.scanJournal('I felt happy and grateful', 'recovery');
    expect(recovery).toMatchObject({ ok: true, sentiment: 'positive', crisisDetected: false });
    const personal = await ai.scanJournal('I felt happy and grateful', 'personal');
    expect(personal).toMatchObject({ ok: true, sentiment: 'neutral', crisisDetected: false });
    const personalCrisis = await ai.scanJournal('I want to die', 'personal');
    expect(personalCrisis).toMatchObject({ ok: true, sentiment: 'crisis', crisisDetected: true });
  });

  it('validates task selection against supplied approved candidates', async () => {
    const ai = service(new MockAiProvider());
    const picked = await ai.chooseTask({
      stage: 'stage1',
      candidates: [{ taskKey: 'walk', title: 'Walk', category: 'movement' }],
    });
    expect(picked.taskKey).toBe('walk');
    expect(picked.reason.length).toBeGreaterThan(0);
  });

  it('keeps RAG chat answers non-diagnostic and source-constrained', async () => {
    const ai = service(new MockAiProvider());
    const result = await ai.chat('Explain anxiety', []);
    expect(result.provider).toBe('mock');
    expect(result.sourceIds).toEqual([]);
    expect(result.body).toMatch(/cannot provide a diagnosis|cannot diagnose/i);
  });

  it('rejects non-HTTPS RAG sources before database writes', async () => {
    const ingestion = new RagIngestionService({} as never, {
      aiEmbeddingUrl: 'https://embeddings.invalid',
      aiEmbeddingApiKey: 'test',
      aiEmbeddingModel: 'test-model',
    } as never);
    await expect(ingestion.addApprovedSource({
      title: 'Test',
      publisher: 'Test',
      url: 'http://example.com',
      domain: 'mental-health',
      reviewedAt: '2026-12-21T00:00:00Z',
    }, 'v1', 'Approved source text')).rejects.toMatchObject({ code: 'VALIDATION_FAILED' });
  });

  it('fails closed when RAG embedding configuration is unavailable', async () => {
    const rag = new RagService({} as never, {
      aiEmbeddingUrl: null,
      aiEmbeddingApiKey: null,
      aiEmbeddingModel: null,
    } as never);
    await expect(rag.retrieve('grounding techniques')).resolves.toEqual([]);
  });

  it('falls back safely and never logs journal text when the provider fails', async () => {
    const failing = {
      name: 'failing',
      complete: async () => {
        throw new Error('provider down: secret journal words');
      },
    };
    const ai = service(failing);
    const scan = await ai.scanJournal('very private journal text', 'recovery');
    expect(scan).toMatchObject({ ok: false, sentiment: 'neutral', provider: 'fallback' });
    const calls = JSON.stringify((logger.warn as jest.Mock).mock.calls);
    expect(calls).not.toContain('private journal');
  });

  it('includes the required clinical judgment disclaimer constant for weekly summaries', async () => {
    const { WEEKLY_SUMMARY_DISCLAIMER } = await import('../../src/modules/ai/ai.service');
    expect(WEEKLY_SUMMARY_DISCLAIMER).toMatch(/Clinical judgment is required/i);
    const ai = service(new MockAiProvider());
    const result = await ai.weeklySummary({
      checkInCount: 2,
      averageMood: 5,
      taskAssigned: 2,
      taskCompleted: 1,
      taskCompletionRate: 0.5,
      journalSentiment: null,
      openAlert: false,
      possibleConcern: false,
    });
    expect(result.body.length).toBeGreaterThan(0);
  });

  it('retries a 429 with Retry-After before falling back', async () => {
    const { HttpAiProvider } = await import('../../src/modules/ai/ai.provider');
    const fetchMock = jest
      .fn()
      .mockResolvedValueOnce({
        ok: false,
        status: 429,
        headers: { get: () => '0' },
      })
      .mockResolvedValueOnce({
        ok: true,
        status: 200,
        headers: { get: () => null },
        json: async () => ({ choices: [{ message: { content: '{"tier":"none"}' } }] }),
      });
    const previous = global.fetch;
    global.fetch = fetchMock as unknown as typeof fetch;
    try {
      const provider = new HttpAiProvider({
        name: 'groq',
        url: 'https://example.invalid/chat',
        apiKey: 'test-key-not-real',
        model: 'test-model',
      });
      const result = await provider.complete(
        { kind: 'crisis', text: 'hello' },
        { timeoutMs: 1000, maxTokens: 20 },
      );
      expect(result.content).toBe('{"tier":"none"}');
      expect(fetchMock).toHaveBeenCalledTimes(2);
    } finally {
      global.fetch = previous;
    }
  });
});

import { Inject, Injectable } from '@nestjs/common';
import { CONFIG } from '../../config/config';
import type { AppConfig } from '../../config/config';
import { LOGGER } from '../../common/logger.module';
import type { Logger } from 'pino';
import {
  AI_PROVIDER,
  AiUnavailableError,
  type AiPrompt,
  type AiProvider,
  type AiTaskCandidate,
  type WeeklySummarySignals,
} from './ai.provider';

export const WEEKLY_SUMMARY_DISCLAIMER =
  'AI drafts are suggestions only. You know your patient. Clinical judgment is required before acting on this summary.';

export interface AiClassification {
  tier: 'tier1' | 'tier2' | 'none';
  provider: string;
  durationMs: number;
  available: boolean;
}

export interface JournalScanResult {
  ok: boolean;
  sentiment: 'positive' | 'neutral' | 'negative' | 'crisis';
  crisisDetected: boolean;
  provider: string;
  durationMs: number;
}

export interface TaskSelectionResult {
  taskKey: string;
  reason: string;
  provider: string;
}

function fail(code: string): never {
  throw new Error(code);
}

function objectKeys(value: unknown, expected: readonly string[]): Record<string, unknown> {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) fail('not_object');
  const record = value as Record<string, unknown>;
  const keys = Object.keys(record);
  if (keys.length !== expected.length || expected.some((key) => !(key in record))) {
    fail('unexpected_keys');
  }
  return record;
}

/** Strict JSON only: no code fences, prose or trailing content. */
export function parseStrictJson(content: string, expectedKeys: readonly string[]): Record<string, unknown> {
  const trimmed = content.trim();
  if (!trimmed.startsWith('{') || !trimmed.endsWith('}')) fail('not_json_object');
  let parsed: unknown;
  try {
    parsed = JSON.parse(trimmed);
  } catch {
    fail('invalid_json');
  }
  return objectKeys(parsed, expectedKeys);
}

function localCrisisSignal(text: string): 'tier1' | 'tier2' | 'none' {
  const lower = text.toLowerCase();
  if (/(hopeless|worthless|can't go on|give up|no reason to live)/.test(lower)) return 'tier2';
  if (/(sad|down|anxious|worried|overwhelmed)/.test(lower)) return 'tier1';
  return 'none';
}

@Injectable()
export class AiService {
  constructor(
    @Inject(CONFIG) private readonly config: AppConfig,
    @Inject(AI_PROVIDER) private readonly provider: AiProvider,
    @Inject(LOGGER) private readonly logger: Logger,
  ) {}

  private get timeoutMs(): number {
    return Math.min(this.config.aiCrisisTimeoutMs, 1900);
  }

  private async complete(prompt: AiPrompt, maxTokens: number) {
    return this.provider.complete(prompt, { timeoutMs: this.timeoutMs, maxTokens });
  }

  private warnUnavailable(operation: string, error: unknown): void {
    // Metadata only: never log prompts, journal text or provider bodies.
    const code = error instanceof AiUnavailableError ? 'unavailable' : 'provider_failed';
    this.logger.warn({ event: 'ai_fallback', operation, code }, 'AI provider unavailable');
  }

  async classify(text: string): Promise<AiClassification> {
    const start = Date.now();
    try {
      const result = await this.complete({ kind: 'crisis', text }, 30);
      const obj = parseStrictJson(result.content, ['tier']);
      if (obj.tier !== 'none' && obj.tier !== 'tier1' && obj.tier !== 'tier2') {
        fail('invalid_tier');
      }
      return {
        tier: obj.tier,
        provider: result.provider,
        durationMs: Date.now() - start,
        available: true,
      };
    } catch (error) {
      this.warnUnavailable('crisis', error);
      return {
        tier: localCrisisSignal(text),
        provider: 'fallback',
        durationMs: Date.now() - start,
        available: false,
      };
    }
  }

  async scanJournal(
    text: string,
    journalKind: 'recovery' | 'personal',
  ): Promise<JournalScanResult> {
    const start = Date.now();
    try {
      const result = await this.complete(
        { kind: 'journal', journalKind, text },
        60,
      );
      const obj = parseStrictJson(result.content, ['sentiment', 'crisisDetected']);
      if (typeof obj.crisisDetected !== 'boolean') fail('invalid_crisis_flag');
      const allowed =
        journalKind === 'personal'
          ? ['negative', 'crisis', 'neutral']
          : ['positive', 'neutral', 'negative', 'crisis'];
      if (typeof obj.sentiment !== 'string' || !allowed.includes(obj.sentiment)) {
        fail('invalid_sentiment');
      }
      let sentiment = obj.sentiment as JournalScanResult['sentiment'];
      if (journalKind === 'personal') {
        // Personal journals are crisis-language only (OD-4).
        sentiment = obj.crisisDetected ? 'crisis' : 'neutral';
      } else if (obj.crisisDetected) {
        sentiment = 'crisis';
      }
      return {
        ok: true,
        sentiment,
        crisisDetected: obj.crisisDetected,
        provider: result.provider,
        durationMs: Date.now() - start,
      };
    } catch (error) {
      this.warnUnavailable('journal', error);
      return {
        ok: false,
        sentiment: 'neutral',
        crisisDetected: false,
        provider: 'fallback',
        durationMs: Date.now() - start,
      };
    }
  }

  async chooseTask(input: {
    stage: string;
    candidates: AiTaskCandidate[];
  }): Promise<TaskSelectionResult> {
    if (input.candidates.length === 0) fail('no_candidates');
    try {
      const result = await this.complete(
        { kind: 'task', stage: input.stage, candidates: input.candidates },
        120,
      );
      const obj = parseStrictJson(result.content, ['taskKey', 'reason']);
      const finalobj = obj as { taskKey?: unknown; reason?: unknown };
      const match = input.candidates.find(
        (candidate) =>
          typeof finalobj.taskKey === 'string' && candidate.taskKey === finalobj.taskKey,
      );
      if (!match) fail('unknown_task');
      if (
        typeof finalobj.reason !== 'string' ||
        finalobj.reason.trim().length === 0 ||
        finalobj.reason.length > 240
      ) {
        fail('invalid_reason');
      }
      return {
        taskKey: match.taskKey,
        reason: finalobj.reason.trim(),
        provider: result.provider,
      };
    } catch (error) {
      this.warnUnavailable('task', error);
      return {
        taskKey: input.candidates[0].taskKey,
        reason: 'A safe, approved starting point for today.',
        provider: 'fallback',
      };
    }
  }

  async chat(text: string, sources: readonly { id: string; title: string; domain: string; url: string; text: string }[]): Promise<{ body: string; sourceIds: string[]; provider: string }> {
    try {
      const result = await this.complete({ kind: 'chat', text, sources }, 280);
      const obj = parseStrictJson(result.content, ['body', 'sourceIds']);
      if (typeof obj.body !== 'string' || obj.body.trim().length === 0 || obj.body.length > 2000) {
        fail('invalid_chat_body');
      }
      if (!Array.isArray(obj.sourceIds) || !obj.sourceIds.every((id) => typeof id === 'string')) {
        fail('invalid_chat_sources');
      }
      const sourceIds = obj.sourceIds as string[];
      if (sourceIds.some((id) => !sources.some((source) => source.id === id))) {
        fail('unknown_chat_source');
      }
      return { body: obj.body.trim(), sourceIds, provider: result.provider };
    } catch (error) {
      this.warnUnavailable('chat', error);
      return {
        body: 'I cannot provide a diagnosis or treatment decision. If this concerns medication or an urgent symptom, contact a qualified clinician or emergency service.',
        sourceIds: [],
        provider: 'fallback',
      };
    }
  }

  async weeklySummary(
    signals: WeeklySummarySignals,
  ): Promise<{ body: string; provider: string; generatedAt: Date }> {
    try {
      const result = await this.complete({ kind: 'weekly_summary', signals }, 320);
      const obj = parseStrictJson(result.content, ['body']);
      if (typeof obj.body !== 'string' || obj.body.trim().length === 0 || obj.body.length > 2000) {
        fail('invalid_summary');
      }
      return { body: obj.body.trim(), provider: result.provider, generatedAt: new Date() };
    } catch (error) {
      this.warnUnavailable('weekly_summary', error);
      // Deterministic metadata-only fallback; disclaimer is always attached by caller.
      const mood =
        signals.averageMood === null
          ? 'No mood check-ins were recorded.'
          : `Average mood check-in was ${signals.averageMood.toFixed(1)} across ${signals.checkInCount} check-in(s).`;
      const tasks = `${signals.taskCompleted} of ${signals.taskAssigned} assigned task(s) were completed.`;
      const sentiment = signals.journalSentiment
        ? `Latest journal sentiment metadata: ${signals.journalSentiment}.`
        : 'No journal sentiment metadata is visible under current privacy settings.';
      const flags = signals.openAlert
        ? 'There is an open crisis alert to review.'
        : signals.possibleConcern
          ? 'A possible concern remains to review.'
          : 'No open alert is recorded.';
      return {
        body: `${mood} ${tasks} ${sentiment} ${flags}`,
        provider: 'fallback',
        generatedAt: new Date(),
      };
    }
  }
}

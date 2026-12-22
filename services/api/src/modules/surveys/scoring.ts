import {
  GAD7_BANDS,
  GAD7_FURTHER_EVALUATION_THRESHOLD,
  GAD7_ITEMS,
  GAD7_KEY,
  IESR_ITEMS,
  IESR_KEY,
  IESR_SUBSCALES,
  PCL5_CUT_POINT,
  PCL5_DSM5_RULE,
  PCL5_ITEMS,
  PCL5_KEY,
  PCL5_SELF_HARM_ITEM_KEY,
  PHQ9_ITEMS,
  PHQ9_ITEM9_KEY,
  PHQ9_KEY,
  SURVEY_KEYS,
  surveyItemKey,
} from './definitions';
import type { SurveyItemDefinition } from './definitions';

/** Phase 3: a retake inside 14 days is rejected. */
export const RETAKE_COOLDOWN_DAYS = 14;
export const RETAKE_COOLDOWN_MS = RETAKE_COOLDOWN_DAYS * 24 * 60 * 60 * 1000;

export class SurveyResponseError extends Error {
  constructor(public readonly problems: readonly string[]) {
    super(problems.join('; '));
    this.name = 'SurveyResponseError';
  }
}

/**
 * Boundary validation for an answer set. Every item is required, every value is
 * an integer inside the item's range, and an unknown key is rejected rather than
 * silently dropped. Pure: the HTTP layer maps the thrown error to 400.
 */
export function validateResponses(
  items: readonly SurveyItemDefinition[],
  responses: unknown,
): Record<string, number> {
  if (responses === null || typeof responses !== 'object' || Array.isArray(responses)) {
    throw new SurveyResponseError(['responses must be an object keyed by item']);
  }

  const record = responses as Record<string, unknown>;
  const allowed = new Set(items.map((item) => item.key));
  const problems: string[] = [];

  for (const key of Object.keys(record)) {
    if (!allowed.has(key)) {
      problems.push(`unknown answer "${key}"`);
    }
  }

  const scores: Record<string, number> = {};
  for (const item of items) {
    const value = record[item.key];
    if (value === undefined) {
      problems.push(`missing answer "${item.key}"`);
      continue;
    }
    if (typeof value !== 'number' || !Number.isInteger(value)) {
      problems.push(`answer "${item.key}" must be an integer`);
      continue;
    }
    if (value < item.min || value > item.max) {
      problems.push(`answer "${item.key}" must be between ${item.min} and ${item.max}`);
      continue;
    }
    scores[item.key] = value;
  }

  if (problems.length > 0) {
    throw new SurveyResponseError(problems);
  }
  return scores;
}

/** Server-side only. Nothing in this interface belongs in a patient DTO. */
export interface StoredClinicalScore {
  band: string | null;
  furtherEvaluation: boolean;
  cutPoint: typeof PCL5_CUT_POINT | null;
  provisionalPositive: boolean;
  selfHarmReview: boolean;
  subscaleTotals: Record<string, number> | null;
  subscaleMeans: Record<string, number> | null;
}

export interface ScoringOutcome {
  scores: Record<string, number>;
  totalScore: number;
  /** OD-10: item 9 > 0 is a possible concern, never a Tier 2 or Tier 3 alert. */
  possibleConcern: boolean;
  phq9Item9: number | null;
  /** False for missing or unclear answers; routing flags are then off. */
  complete: boolean;
  /** Stored only. Never copy into a patient-facing response DTO. */
  clinical: StoredClinicalScore;
}

export interface ScoreOptions {
  /** Missing/unclear answers are tolerated but always default to lower severity. */
  allowPartial?: boolean;
}

function emptyClinical(): StoredClinicalScore {
  return {
    band: null,
    furtherEvaluation: false,
    cutPoint: null,
    provisionalPositive: false,
    selfHarmReview: false,
    subscaleTotals: null,
    subscaleMeans: null,
  };
}

/** Incomplete data gets the lowest band, no flags and zeroed subscale values. */
function lowerSeverityClinical(surveyKey: string): StoredClinicalScore {
  const clinical = emptyClinical();
  if (surveyKey === GAD7_KEY) {
    clinical.band = GAD7_BANDS[0].label;
  }
  if (surveyKey === IESR_KEY) {
    clinical.subscaleTotals = Object.fromEntries(
      Object.keys(IESR_SUBSCALES).map((key) => [key, 0]),
    );
    clinical.subscaleMeans = { ...clinical.subscaleTotals };
  }
  return clinical;
}

/** An incomplete answer set never produces a routing flag. */
export function routingFlag(complete: boolean, flag: boolean): boolean {
  return complete && flag;
}

function collectScores(
  items: readonly SurveyItemDefinition[],
  responses: unknown,
  allowPartial: boolean,
): { scores: Record<string, number>; complete: boolean } {
  if (!allowPartial) {
    return { scores: validateResponses(items, responses), complete: true };
  }

  if (responses === null || typeof responses !== 'object' || Array.isArray(responses)) {
    throw new SurveyResponseError(['responses must be an object keyed by item']);
  }
  const record = responses as Record<string, unknown>;
  const allowed = new Set(items.map((item) => item.key));
  const unknown = Object.keys(record).filter((key) => !allowed.has(key));
  if (unknown.length > 0) {
    throw new SurveyResponseError(unknown.map((key) => `unknown answer "${key}"`));
  }

  const scores: Record<string, number> = {};
  let complete = true;
  for (const item of items) {
    const value = record[item.key];
    if (
      typeof value === 'number' &&
      Number.isInteger(value) &&
      value >= item.min &&
      value <= item.max
    ) {
      scores[item.key] = value;
    } else {
      complete = false;
    }
  }
  return { scores, complete };
}

function countAtOrAbove(
  itemNumbers: readonly number[],
  threshold: number,
  scores: Record<string, number>,
): number {
  return itemNumbers.filter((number) => (scores[surveyItemKey(number)] ?? 0) >= threshold).length;
}

function storedClinical(
  surveyKey: string,
  totalScore: number,
  scores: Record<string, number>,
  complete: boolean,
): StoredClinicalScore {
  if (!complete) return lowerSeverityClinical(surveyKey);

  switch (surveyKey) {
    case GAD7_KEY: {
      const band = GAD7_BANDS.find(
        (candidate) => totalScore >= candidate.min && totalScore <= candidate.max,
      );
      return {
        ...emptyClinical(),
        band: band?.label ?? GAD7_BANDS[0].label,
        furtherEvaluation: routingFlag(complete, totalScore >= GAD7_FURTHER_EVALUATION_THRESHOLD),
      };
    }
    case PCL5_KEY: {
      const { clusters, ratingThreshold } = PCL5_DSM5_RULE;
      const met = (cluster: { items: readonly number[]; minimum: number }): boolean =>
        countAtOrAbove(cluster.items, ratingThreshold, scores) >= cluster.minimum;
      return {
        ...emptyClinical(),
        cutPoint: PCL5_CUT_POINT,
        provisionalPositive: routingFlag(
          complete,
          met(clusters.B) && met(clusters.C) && met(clusters.D) && met(clusters.E),
        ),
        selfHarmReview: routingFlag(complete, (scores[PCL5_SELF_HARM_ITEM_KEY] ?? 0) > 0),
      };
    }
    case IESR_KEY: {
      const subscaleTotals: Record<string, number> = {};
      const subscaleMeans: Record<string, number> = {};
      for (const [name, itemNumbers] of Object.entries(IESR_SUBSCALES)) {
        const sum = itemNumbers.reduce(
          (total, number) => total + (scores[surveyItemKey(number)] ?? 0),
          0,
        );
        subscaleTotals[name] = sum;
        subscaleMeans[name] = sum / itemNumbers.length;
      }
      return { ...emptyClinical(), subscaleTotals, subscaleMeans };
    }
    default:
      return emptyClinical();
  }
}

/**
 * Server-side scoring. The client never sends a score. Severity bands,
 * cut-points, provisional flags and subscale means are stored only: they are
 * never exposed in a patient-facing DTO and never drive crisis routing.
 *
 * ASSUMPTION (OD-10 is "needs clinical confirmation"): any non-zero answer to
 * PHQ-9 item 9 raises `possibleConcern`. The flag is informational and creates
 * no alert and no crisis event.
 */
export function scoreSurvey(
  surveyKey: string,
  items: readonly SurveyItemDefinition[],
  responses: unknown,
  options: ScoreOptions = {},
): ScoringOutcome {
  if (!SURVEY_KEYS.has(surveyKey)) {
    throw new SurveyResponseError([`unknown survey key "${surveyKey}"`]);
  }
  const { scores, complete } = collectScores(items, responses, options.allowPartial === true);
  const totalScore = items.reduce((sum, item) => sum + (scores[item.key] ?? 0), 0);
  const phq9Item9 =
    surveyKey === PHQ9_KEY && Object.prototype.hasOwnProperty.call(scores, PHQ9_ITEM9_KEY)
      ? (scores[PHQ9_ITEM9_KEY] as number)
      : null;

  return {
    scores,
    totalScore,
    possibleConcern: routingFlag(complete, phq9Item9 !== null && phq9Item9 > 0),
    phq9Item9,
    complete,
    clinical: storedClinical(surveyKey, totalScore, scores, complete),
  };
}

/** Pure per-instrument entry points; each validates against its own items. */
export function scorePhq9(responses: unknown, options: ScoreOptions = {}): ScoringOutcome {
  return scoreSurvey(PHQ9_KEY, PHQ9_ITEMS, responses, options);
}

export function scoreGad7(responses: unknown, options: ScoreOptions = {}): ScoringOutcome {
  return scoreSurvey(GAD7_KEY, GAD7_ITEMS, responses, options);
}

export function scorePcl5(responses: unknown, options: ScoreOptions = {}): ScoringOutcome {
  return scoreSurvey(PCL5_KEY, PCL5_ITEMS, responses, options);
}

export function scoreIesr(responses: unknown, options: ScoreOptions = {}): ScoringOutcome {
  return scoreSurvey(IESR_KEY, IESR_ITEMS, responses, options);
}

export function retakeAvailableAt(lastCompletedAt: Date | null): Date | null {
  if (!lastCompletedAt) return null;
  return new Date(lastCompletedAt.getTime() + RETAKE_COOLDOWN_MS);
}

export function retakeAllowed(lastCompletedAt: Date | null, now: Date): boolean {
  const availableAt = retakeAvailableAt(lastCompletedAt);
  return availableAt === null || now.getTime() >= availableAt.getTime();
}

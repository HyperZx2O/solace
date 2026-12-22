import {
  GAD7_BANDS,
  GAD7_FURTHER_EVALUATION_THRESHOLD,
  GAD7_ITEMS,
  GAD7_KEY,
  IESR_ITEMS,
  IESR_KEY,
  IESR_SUBSCALES,
  PCL5_CUT_POINT,
  PCL5_ITEMS,
  PCL5_KEY,
  PHQ9_ITEMS,
  PHQ9_ITEM9_KEY,
  PHQ9_KEY,
  SCALE_A,
  SCALE_B,
  SCALE_C,
  SURVEY_DEFINITIONS,
  parseSurveyItems,
} from '../../src/modules/surveys/definitions';
import type { SurveyItemDefinition } from '../../src/modules/surveys/definitions';
import {
  RETAKE_COOLDOWN_DAYS,
  SurveyResponseError,
  retakeAllowed,
  retakeAvailableAt,
  routingFlag,
  scoreGad7,
  scoreIesr,
  scorePcl5,
  scorePhq9,
  scoreSurvey,
  validateResponses,
} from '../../src/modules/surveys/scoring';

const all = (items: readonly SurveyItemDefinition[], value: number): Record<string, number> =>
  Object.fromEntries(items.map((item) => [item.key, value]));

const zeros = (): Record<string, number> => all(PHQ9_ITEMS, 0);

describe('PHQ-9 definition', () => {
  it('has the nine standard items on a 0-3 scale', () => {
    expect(PHQ9_ITEMS).toHaveLength(9);
    expect(PHQ9_ITEMS.map((item) => item.key)).toEqual([
      'q1',
      'q2',
      'q3',
      'q4',
      'q5',
      'q6',
      'q7',
      'q8',
      'q9',
    ]);
    for (const item of PHQ9_ITEMS) {
      expect(item.min).toBe(0);
      expect(item.max).toBe(3);
      expect(item.prompt.length).toBeGreaterThan(0);
    }
  });

  it('parses the stored JSON shape and rejects a malformed definition', () => {
    expect(parseSurveyItems(PHQ9_ITEMS.map((item) => ({ ...item })))).toHaveLength(9);
    expect(() => parseSurveyItems({ not: 'an array' })).toThrow();
    expect(() => parseSurveyItems([{ key: 'q1' }])).toThrow();
  });
});

describe('survey scoring (REQ-SURV-01, OD-10)', () => {
  it('sums item scores server-side', () => {
    const responses = { ...zeros(), q1: 3, q2: 2, q3: 1 };
    const outcome = scoreSurvey(PHQ9_KEY, PHQ9_ITEMS, responses);
    expect(outcome.totalScore).toBe(6);
    expect(outcome.scores).toEqual(responses);
  });

  it('accepts the maximum total of 27', () => {
    const responses = all(PHQ9_ITEMS, 3);
    expect(scoreSurvey(PHQ9_KEY, PHQ9_ITEMS, responses).totalScore).toBe(27);
  });

  it('raises possible concern for any non-zero item 9, and nothing else', () => {
    const zero = scoreSurvey(PHQ9_KEY, PHQ9_ITEMS, zeros());
    expect(zero.possibleConcern).toBe(false);
    expect(zero.phq9Item9).toBe(0);

    const positive = scoreSurvey(PHQ9_KEY, PHQ9_ITEMS, { ...zeros(), [PHQ9_ITEM9_KEY]: 1 });
    expect(positive.possibleConcern).toBe(true);
    expect(positive.phq9Item9).toBe(1);
  });

  it('never raises possible concern for a different instrument', () => {
    const outcome = scoreSurvey('gad7', PHQ9_ITEMS, { ...zeros(), [PHQ9_ITEM9_KEY]: 3 });
    expect(outcome.possibleConcern).toBe(false);
    expect(outcome.phq9Item9).toBeNull();
  });

  it.each([
    [
      'a missing answer',
      (() => {
        const responses = zeros();
        delete responses.q4;
        return responses;
      })(),
    ],
    ['an out-of-range answer', { ...zeros(), q1: 4 }],
    ['a negative answer', { ...zeros(), q2: -1 }],
    ['a non-integer answer', { ...zeros(), q3: 1.5 }],
    ['an unknown key', { ...zeros(), q10: 1 }],
  ])('rejects %s', (_label, responses) => {
    expect(() => validateResponses(PHQ9_ITEMS, responses)).toThrow(SurveyResponseError);
  });

  it('rejects a non-object answer set', () => {
    expect(() => validateResponses(PHQ9_ITEMS, [])).toThrow(SurveyResponseError);
    expect(() => validateResponses(PHQ9_ITEMS, null)).toThrow(SurveyResponseError);
  });
});

describe('instrument definitions', () => {
  it('marks every stem and item as pending clinical review', () => {
    expect(SURVEY_DEFINITIONS.map((survey) => survey.key)).toEqual([
      PHQ9_KEY,
      'baseline',
      GAD7_KEY,
      PCL5_KEY,
      IESR_KEY,
    ]);
    for (const survey of SURVEY_DEFINITIONS) {
      expect(survey.status).toBe('pending_clinical_review');
      for (const item of survey.items) {
        expect(item.status).toBe('pending_clinical_review');
      }
    }
  });

  it('uses scales A, B and C for the right instruments', () => {
    expect(SURVEY_DEFINITIONS.find((survey) => survey.key === PHQ9_KEY)?.scale).toBe('A');
    expect(SURVEY_DEFINITIONS.find((survey) => survey.key === GAD7_KEY)?.scale).toBe('A');
    expect(SURVEY_DEFINITIONS.find((survey) => survey.key === 'baseline')?.scale).toBe('C');
    expect(SURVEY_DEFINITIONS.find((survey) => survey.key === PCL5_KEY)?.scale).toBe('B');
    expect(SURVEY_DEFINITIONS.find((survey) => survey.key === IESR_KEY)?.scale).toBe('B');
    expect(SCALE_A.map((option) => option.label)).toEqual([
      'Not at all',
      'A few days',
      'More than half the days',
      'Nearly every day',
    ]);
    expect(SCALE_B.map((option) => option.label)).toEqual([
      'Not at all',
      'A little bit',
      'Moderately',
      'Quite a bit',
      'Extremely',
    ]);
    expect(SCALE_C.map((option) => option.label)).toEqual([
      'Not at all equipped',
      'Slightly equipped',
      'Somewhat equipped',
      'Quite equipped',
      'Very equipped',
    ]);
    for (const items of [GAD7_ITEMS, PCL5_ITEMS, IESR_ITEMS]) {
      for (const item of items) {
        expect(item.min).toBe(0);
        expect(item.max).toBe(items === GAD7_ITEMS ? 3 : 4);
      }
    }
  });

  it('keeps the supplied IES-R subscale membership and duplicate item text', () => {
    expect(IESR_ITEMS).toHaveLength(22);
    expect(IESR_SUBSCALES.intrusion).toEqual([1, 2, 3, 6, 9, 14, 16, 20]);
    expect(IESR_SUBSCALES.avoidance).toEqual([5, 7, 8, 11, 12, 13, 17, 22]);
    expect(IESR_SUBSCALES.hyperarousal).toEqual([4, 10, 15, 18, 19, 21]);
    expect([...Object.values(IESR_SUBSCALES).flat()].sort((a, b) => a - b)).toEqual(
      Array.from({ length: 22 }, (_, index) => index + 1),
    );
    expect(IESR_ITEMS[15].prompt).toBe('Dreams about it');
    expect(IESR_ITEMS[19].prompt).toBe('Dreams about it');
  });
});

describe('exact totals and stored clinical results', () => {
  it('totals all four instruments at their maximum', () => {
    expect(scorePhq9(all(PHQ9_ITEMS, 3)).totalScore).toBe(27);
    expect(scoreGad7(all(GAD7_ITEMS, 3)).totalScore).toBe(21);
    expect(scorePcl5(all(PCL5_ITEMS, 4)).totalScore).toBe(80);
    expect(scoreIesr(all(IESR_ITEMS, 4)).totalScore).toBe(88);
  });

  it('dispatches by survey key and matches the per-instrument functions', () => {
    const gad7 = { ...all(GAD7_ITEMS, 1), q1: 3, q7: 2 };
    expect(scoreSurvey(GAD7_KEY, GAD7_ITEMS, gad7)).toEqual(scoreGad7(gad7));
    const pcl5 = { ...all(PCL5_ITEMS, 1), q16: 4 };
    expect(scoreSurvey(PCL5_KEY, PCL5_ITEMS, pcl5)).toEqual(scorePcl5(pcl5));
    const iesr = all(IESR_ITEMS, 2);
    expect(scoreSurvey(IESR_KEY, IESR_ITEMS, iesr)).toEqual(scoreIesr(iesr));
  });

  it('stores GAD-7 bands and the >=10 further-evaluation marker only', () => {
    const expected = [
      [4, 'minimal', false],
      [5, 'mild', false],
      [9, 'mild', false],
      [10, 'moderate', true],
      [14, 'moderate', true],
      [15, 'severe', true],
      [21, 'severe', true],
    ] as const;
    expect(GAD7_BANDS.map((band) => band.label)).toEqual(['minimal', 'mild', 'moderate', 'severe']);
    expect(GAD7_FURTHER_EVALUATION_THRESHOLD).toBe(10);
    for (const [total, band, furtherEvaluation] of expected) {
      const responses = all(GAD7_ITEMS, 0);
      let remaining = total;
      for (const item of GAD7_ITEMS) {
        responses[item.key] = Math.min(3, remaining);
        remaining -= responses[item.key];
      }
      const outcome = scoreGad7(responses);
      expect(outcome.totalScore).toBe(total);
      expect(outcome.clinical.band).toBe(band);
      expect(outcome.clinical.furtherEvaluation).toBe(furtherEvaluation);
    }
    expect(scoreGad7(all(GAD7_ITEMS, 3)).clinical.subscaleMeans).toBeNull();
  });

  it('stores IES-R totals and subscale means using the supplied membership', () => {
    const responses = all(IESR_ITEMS, 1);
    for (const number of IESR_SUBSCALES.intrusion) {
      responses[`q${number}`] = 3;
    }
    const outcome = scoreIesr(responses);
    expect(outcome.totalScore).toBe(38);
    expect(outcome.clinical.subscaleTotals).toEqual({
      intrusion: 24,
      avoidance: 8,
      hyperarousal: 6,
    });
    expect(outcome.clinical.subscaleMeans).toEqual({
      intrusion: 3,
      avoidance: 1,
      hyperarousal: 1,
    });
  });

  it('applies the PCL-5 DSM-5 provisional rule and stores the cut-point', () => {
    const positive = scorePcl5({
      ...all(PCL5_ITEMS, 0),
      q1: 2,
      q6: 2,
      q8: 2,
      q9: 2,
      q15: 2,
      q16: 2,
    });
    expect(positive.clinical.provisionalPositive).toBe(true);
    expect(positive.clinical.selfHarmReview).toBe(true);
    expect(positive.clinical.cutPoint).toEqual(PCL5_CUT_POINT);

    const belowThreshold = scorePcl5({
      ...all(PCL5_ITEMS, 1),
      q1: 1,
      q6: 1,
      q8: 1,
      q9: 1,
      q15: 1,
      q16: 1,
    });
    expect(belowThreshold.clinical.provisionalPositive).toBe(false);
    // Item 16 is flagged for review on any endorsement, unlike the >=2 rule.
    expect(belowThreshold.clinical.selfHarmReview).toBe(true);
    expect(scorePcl5(all(PCL5_ITEMS, 0)).clinical.selfHarmReview).toBe(false);

    const missingClusterE = scorePcl5({
      ...all(PCL5_ITEMS, 0),
      q1: 2,
      q6: 2,
      q8: 2,
      q9: 2,
      q15: 2,
    });
    expect(missingClusterE.clinical.provisionalPositive).toBe(false);
  });

  it('defaults partial or unclear answers to lower severity and no routing flag', () => {
    const partialPcl5 = scorePcl5({ q1: 4, q16: 4 }, { allowPartial: true });
    expect(partialPcl5.complete).toBe(false);
    expect(partialPcl5.clinical.cutPoint).toBeNull();
    expect(partialPcl5.clinical.provisionalPositive).toBe(false);
    expect(partialPcl5.clinical.selfHarmReview).toBe(false);

    const partialGad7 = scoreGad7({ q1: 3 }, { allowPartial: true });
    expect(partialGad7.complete).toBe(false);
    expect(partialGad7.clinical.band).toBe('minimal');
    expect(partialGad7.clinical.furtherEvaluation).toBe(false);

    const partialIesr = scoreIesr({ q1: 4 }, { allowPartial: true });
    expect(partialIesr.clinical.subscaleMeans).toEqual({
      intrusion: 0,
      avoidance: 0,
      hyperarousal: 0,
    });

    expect(routingFlag(false, true)).toBe(false);
    expect(routingFlag(true, true)).toBe(true);
    expect(
      scoreSurvey(PHQ9_KEY, PHQ9_ITEMS, { q9: 3 }, { allowPartial: true }).possibleConcern,
    ).toBe(false);
    expect(() =>
      scoreSurvey(PCL5_KEY, PCL5_ITEMS, { q1: 4, extra: 1 }, { allowPartial: true }),
    ).toThrow(SurveyResponseError);
  });

  it('rejects unknown survey keys and answer keys', () => {
    expect(() => scoreSurvey('not-a-survey', PHQ9_ITEMS, zeros())).toThrow(SurveyResponseError);
    expect(() => scoreSurvey(GAD7_KEY, GAD7_ITEMS, { ...all(GAD7_ITEMS, 0), q99: 1 })).toThrow(
      SurveyResponseError,
    );
  });
});

describe('REQ-SURV-03: 14-day retake cooldown', () => {
  const completed = new Date('2026-03-01T12:00:00.000Z');
  const dayMs = 24 * 60 * 60 * 1000;

  it('allows a first retake when there is no earlier result', () => {
    expect(retakeAllowed(null, completed)).toBe(true);
    expect(retakeAvailableAt(null)).toBeNull();
  });

  it('rejects a retake one millisecond before the cooldown ends', () => {
    const justBefore = new Date(completed.getTime() + RETAKE_COOLDOWN_DAYS * dayMs - 1);
    expect(retakeAllowed(completed, justBefore)).toBe(false);
  });

  it('allows a retake exactly at the cooldown boundary', () => {
    const boundary = new Date(completed.getTime() + RETAKE_COOLDOWN_DAYS * dayMs);
    expect(retakeAllowed(completed, boundary)).toBe(true);
    expect(retakeAvailableAt(completed)).toEqual(boundary);
  });
});

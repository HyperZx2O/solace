/**
 * Survey definitions. PHQ-9, GAD-7, PCL-5 and IES-R wording and response scales.
 * Every item and stem carries pending-clinical-review status; this is definition
 * metadata, not a clinical decision. Bands, cut-points, provisional flags and
 * subscale results are server-side only and are never part of a patient DTO.
 */
export const PENDING_CLINICAL_REVIEW = 'pending_clinical_review' as const;

export const CLINICAL_REVIEW_METADATA = {
  status: PENDING_CLINICAL_REVIEW,
} as const;

export type ReviewStatus = typeof PENDING_CLINICAL_REVIEW;
export type SurveyScale = 'A' | 'B' | 'C';

export interface SurveyItemDefinition {
  key: string;
  prompt: string;
  min: number;
  max: number;
  status: ReviewStatus;
}

export interface SurveyDefinition {
  key: string;
  title: string;
  version: number;
  scale: SurveyScale;
  items: readonly SurveyItemDefinition[];
  status: ReviewStatus;
}

/** Scale A (PHQ-9, GAD-7) and scale B (PCL-5, IES-R), verbatim labels. */
export const SCALE_A = [
  { value: 0, label: 'Not at all' },
  { value: 1, label: 'A few days' },
  { value: 2, label: 'More than half the days' },
  { value: 3, label: 'Nearly every day' },
] as const;

export const SCALE_B = [
  { value: 0, label: 'Not at all' },
  { value: 1, label: 'A little bit' },
  { value: 2, label: 'Moderately' },
  { value: 3, label: 'Quite a bit' },
  { value: 4, label: 'Extremely' },
] as const;

/** Scale C (baseline outcome question). */
export const SCALE_C = [
  { value: 0, label: 'Not at all equipped' },
  { value: 1, label: 'Slightly equipped' },
  { value: 2, label: 'Somewhat equipped' },
  { value: 3, label: 'Quite equipped' },
  { value: 4, label: 'Very equipped' },
] as const;

const scaleAItem = (key: string, prompt: string): SurveyItemDefinition => ({
  ...CLINICAL_REVIEW_METADATA,
  key,
  prompt,
  min: 0,
  max: 3,
});

const scaleBItem = (key: string, prompt: string): SurveyItemDefinition => ({
  ...CLINICAL_REVIEW_METADATA,
  key,
  prompt,
  min: 0,
  max: 4,
});

export const PHQ9_ITEMS: readonly SurveyItemDefinition[] = [
  scaleAItem('q1', 'Little interest or pleasure in doing things'),
  scaleAItem('q2', 'Feeling down, depressed, or hopeless'),
  scaleAItem('q3', 'Trouble falling or staying asleep, or sleeping too much'),
  scaleAItem('q4', 'Feeling tired or having little energy'),
  scaleAItem('q5', 'Poor appetite or overeating'),
  scaleAItem(
    'q6',
    'Feeling bad about yourself, or that you are a failure or have let yourself or your family down',
  ),
  scaleAItem(
    'q7',
    'Trouble concentrating on things, such as reading the newspaper or watching television',
  ),
  scaleAItem(
    'q8',
    'Moving or speaking so slowly that other people could have noticed, or the opposite: being so fidgety or restless that you have been moving around a lot more than usual',
  ),
  scaleAItem('q9', 'Thoughts that you would be better off dead or of hurting yourself in some way'),
];

export const GAD7_ITEMS: readonly SurveyItemDefinition[] = [
  scaleAItem('q1', 'Feeling nervous anxious or on edge'),
  scaleAItem('q2', 'Not being able to stop or control worrying'),
  scaleAItem('q3', 'Worrying too much about different things'),
  scaleAItem('q4', 'Trouble relaxing'),
  scaleAItem('q5', 'Being so restless that it is hard to sit still'),
  scaleAItem('q6', 'Becoming easily annoyed or irritable'),
  scaleAItem('q7', 'Feeling afraid that something awful might happen'),
];

export const PCL5_ITEMS: readonly SurveyItemDefinition[] = [
  scaleBItem('q1', 'Repeated unwanted upsetting memories of the event'),
  scaleBItem('q2', 'Repeated upsetting dreams about the event'),
  scaleBItem('q3', 'Acting or feeling as if the event were happening again'),
  scaleBItem('q4', 'Feeling very upset when something reminds you of it'),
  scaleBItem('q5', 'Strong physical reactions when reminded'),
  scaleBItem('q6', 'Avoiding memories thoughts or feelings about the event'),
  scaleBItem('q7', 'Avoiding people places conversations or things that remind you of it'),
  scaleBItem('q8', 'Trouble remembering important parts of the event'),
  scaleBItem('q9', 'Strong negative beliefs about yourself'),
  scaleBItem('q10', 'Blaming yourself or others for the event'),
  scaleBItem('q11', 'Persistent negative feelings such as fear guilt or shame'),
  scaleBItem('q12', 'Less interest in activities you used to enjoy'),
  scaleBItem('q13', 'Feeling distant or cut off from other people'),
  scaleBItem('q14', 'Trouble feeling positive feelings such as happiness or love'),
  scaleBItem('q15', 'Irritable behaviour angry outbursts or aggression'),
  scaleBItem('q16', 'Risky or self-destructive behaviour'),
  scaleBItem('q17', 'Feeling on guard or watchful'),
  scaleBItem('q18', 'Feeling jumpy or easily startled'),
  scaleBItem('q19', 'Difficulty concentrating'),
  scaleBItem('q20', 'Trouble falling or staying asleep'),
];

export const IESR_ITEMS: readonly SurveyItemDefinition[] = [
  scaleBItem('q1', 'Reminders brought back feelings about it'),
  scaleBItem('q2', 'Trouble staying asleep'),
  scaleBItem('q3', 'Other things kept making me think about it'),
  scaleBItem('q4', 'Feeling irritable and angry'),
  scaleBItem('q5', 'Avoided letting myself get upset when reminded'),
  scaleBItem('q6', 'Feeling as if it had not happened or was not real'),
  scaleBItem('q7', 'Staying away from reminders'),
  scaleBItem('q8', 'Trying not to think about it'),
  scaleBItem('q9', 'Pictures about it popping into my mind'),
  scaleBItem('q10', 'Feeling jumpy and easily startled'),
  scaleBItem('q11', 'Knowing I had feelings about it but not dealing with them'),
  scaleBItem('q12', 'Feeling numb'),
  scaleBItem('q13', 'Acting or feeling as if I was back at that time'),
  scaleBItem('q14', 'Waves of strong feelings about it'),
  scaleBItem('q15', 'Trouble falling asleep'),
  scaleBItem('q16', 'Dreams about it'),
  scaleBItem('q17', 'Trying to remove it from memory'),
  scaleBItem('q18', 'Trouble concentrating'),
  scaleBItem('q19', 'Physical reactions when reminded'),
  scaleBItem('q20', 'Dreams about it'),
  scaleBItem('q21', 'Feeling watchful and on guard'),
  scaleBItem('q22', 'Trying not to talk about it'),
];

export const BASELINE_SURVEY: SurveyDefinition = {
  ...CLINICAL_REVIEW_METADATA,
  key: 'baseline',
  title: 'Baseline outcome question',
  version: 1,
  scale: 'C',
  items: [
    {
      ...CLINICAL_REVIEW_METADATA,
      key: 'q1',
      prompt: 'How equipped do you feel to manage things between therapy sessions right now?',
      min: 0,
      max: 4,
    },
  ],
};

export const PHQ9_SURVEY: SurveyDefinition = {
  ...CLINICAL_REVIEW_METADATA,
  key: 'phq9',
  title: 'Patient Health Questionnaire-9',
  version: 1,
  scale: 'A',
  items: PHQ9_ITEMS,
};

export const GAD7_SURVEY: SurveyDefinition = {
  ...CLINICAL_REVIEW_METADATA,
  key: 'gad7',
  title: 'Generalized Anxiety Disorder-7',
  version: 1,
  scale: 'A',
  items: GAD7_ITEMS,
};

export const PCL5_SURVEY: SurveyDefinition = {
  ...CLINICAL_REVIEW_METADATA,
  key: 'pcl5',
  title: 'PTSD Checklist for DSM-5',
  version: 1,
  scale: 'B',
  items: PCL5_ITEMS,
};

export const IESR_SURVEY: SurveyDefinition = {
  ...CLINICAL_REVIEW_METADATA,
  key: 'iesr',
  title: 'Impact of Event Scale-Revised',
  version: 1,
  scale: 'B',
  items: IESR_ITEMS,
};

export const SURVEY_DEFINITIONS: readonly SurveyDefinition[] = [
  PHQ9_SURVEY,
  BASELINE_SURVEY,
  GAD7_SURVEY,
  PCL5_SURVEY,
  IESR_SURVEY,
];

export const PHQ9_KEY = PHQ9_SURVEY.key;
export const GAD7_KEY = GAD7_SURVEY.key;
export const PCL5_KEY = PCL5_SURVEY.key;
export const IESR_KEY = IESR_SURVEY.key;
export const PHQ9_ITEM9_KEY = 'q9';
export const PCL5_SELF_HARM_ITEM_KEY = 'q16';

export const SURVEY_KEYS: ReadonlySet<string> = new Set(
  SURVEY_DEFINITIONS.map((survey) => survey.key),
);

export const surveyItemKey = (itemNumber: number): string => `q${itemNumber}`;

/** Server-only thresholds. They are stored, never returned to patients. */
export const PHQ9_MAX_SCORE = 27;
export const GAD7_MAX_SCORE = 21;
export const GAD7_FURTHER_EVALUATION_THRESHOLD = 10;
export const GAD7_BANDS = [
  { min: 0, max: 4, label: 'minimal' },
  { min: 5, max: 9, label: 'mild' },
  { min: 10, max: 14, label: 'moderate' },
  { min: 15, max: 21, label: 'severe' },
] as const;

export const PCL5_MAX_SCORE = 80;
export const PCL5_CUT_POINT = { min: 31, max: 33, label: 'probable PTSD' } as const;
export const PCL5_DSM5_RULE = {
  ratingThreshold: 2,
  clusters: {
    B: { items: [1, 2, 3, 4, 5], minimum: 1 },
    C: { items: [6, 7], minimum: 1 },
    D: { items: [8, 9, 10, 11, 12, 13, 14], minimum: 2 },
    E: { items: [15, 16, 17, 18, 19, 20], minimum: 2 },
  },
} as const;

export const IESR_MAX_SCORE = 88;
/** Authoritative subscale membership; item text duplication is intentional. */
export const IESR_SUBSCALES = {
  intrusion: [1, 2, 3, 6, 9, 14, 16, 20],
  avoidance: [5, 7, 8, 11, 12, 13, 17, 22],
  hyperarousal: [4, 10, 15, 18, 19, 21],
} as const;

/**
 * Survey items are stored as JSONB. A malformed definition means the server's
 * own data is corrupt, so fail loudly (500) instead of accepting answers that
 * cannot be scored against a real instrument. Legacy rows without a status get
 * the pending-review marker; it is never a clinical decision.
 */
export function parseSurveyItems(value: unknown): SurveyItemDefinition[] {
  if (!Array.isArray(value)) {
    throw new Error('Survey items must be an array');
  }
  return value.map((raw, index) => {
    if (raw === null || typeof raw !== 'object' || Array.isArray(raw)) {
      throw new Error(`Survey item ${index} is not an object`);
    }
    const item = raw as Record<string, unknown>;
    if (
      typeof item.key !== 'string' ||
      item.key.length === 0 ||
      typeof item.prompt !== 'string' ||
      item.prompt.length === 0 ||
      typeof item.min !== 'number' ||
      !Number.isInteger(item.min) ||
      typeof item.max !== 'number' ||
      !Number.isInteger(item.max) ||
      item.min > item.max
    ) {
      throw new Error(`Survey item ${index} is malformed`);
    }
    return {
      ...CLINICAL_REVIEW_METADATA,
      key: item.key,
      prompt: item.prompt,
      min: item.min,
      max: item.max,
    };
  });
}

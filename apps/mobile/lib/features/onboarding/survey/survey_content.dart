import 'package:flutter/foundation.dart';

/// Instruments used by the patient onboarding and later scheduled blocks.
/// Wording is a plain-language paraphrase, `pending_clinical_review`.
enum SurveyInstrument { phq9, baseline, pcl5, gad7, iesr }

enum AnswerScale { a, b, c }

enum PclCluster { b, c, d, e }

enum IesrSubscale { intrusion, avoidance, hyperarousal }

@immutable
class SurveyItem {
  const SurveyItem(
    this.id,
    this.textKey, {
    this.scale = AnswerScale.a,
    this.cluster,
    this.subscale,
    this.unscored = false,
    this.clinicalFlag = false,
  });

  final String id;
  final String textKey;
  final AnswerScale scale;
  final PclCluster? cluster;
  final IesrSubscale? subscale;
  final bool unscored;
  final bool clinicalFlag;
}

@immutable
class SurveyBlock {
  const SurveyBlock({
    required this.instrument,
    required this.stemKey,
    required this.items,
    required this.estimatedMinutes,
    this.functionalKey,
    this.eventKey,
    this.scheduledDay,
    this.optIn = false,
  });

  final SurveyInstrument instrument;
  final String stemKey;
  final List<SurveyItem> items;
  final int estimatedMinutes;
  final String? functionalKey;
  final String? eventKey;
  final int? scheduledDay;
  final bool optIn;

  List<SurveyItem> get scoredItems =>
      items.where((item) => !item.unscored).toList(growable: false);

  int get maxScore => scoredItems.fold<int>(
    0,
    (sum, item) => sum + (item.scale == AnswerScale.a ? 3 : 4),
  );

  SurveyItem? item(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }
}

/// Default layout. Set to true only after the team chooses grouped screens:
/// four to five items sharing one answer row.
const bool surveyGroupedLayout = false;

const String surveyStatusPendingReview = 'pending_clinical_review';

const int surveyItemSeconds = 12;

List<SurveyBlock> get onboardingBlocks => <SurveyBlock>[
  SurveyBlock(
    instrument: SurveyInstrument.phq9,
    stemKey: 'surveyPhq9Stem',
    estimatedMinutes: 3,
    functionalKey: 'surveyFunctionalQuestion',
    items: <SurveyItem>[
      for (var i = 1; i <= 9; i++)
        SurveyItem('q$i', 'surveyPhq9Q$i', clinicalFlag: i == 9),
      const SurveyItem(
        'functional',
        'surveyFunctionalQuestion',
        unscored: true,
      ),
    ],
  ),
  const SurveyBlock(
    instrument: SurveyInstrument.baseline,
    stemKey: 'surveyBaselineStem',
    estimatedMinutes: 1,
    items: <SurveyItem>[
      SurveyItem('q1', 'surveyBaselineQ1', scale: AnswerScale.c),
    ],
  ),
];

List<SurveyBlock> get scheduledBlocks => <SurveyBlock>[
  SurveyBlock(
    instrument: SurveyInstrument.pcl5,
    stemKey: 'surveyPcl5Stem',
    estimatedMinutes: 8,
    scheduledDay: 2,
    items: <SurveyItem>[
      for (var i = 1; i <= 20; i++)
        SurveyItem(
          'q$i',
          'surveyPcl5Q$i',
          scale: AnswerScale.b,
          cluster: _pclCluster(i),
          clinicalFlag: i == 16,
        ),
    ],
  ),
  SurveyBlock(
    instrument: SurveyInstrument.gad7,
    stemKey: 'surveyGad7Stem',
    estimatedMinutes: 3,
    scheduledDay: 4,
    optIn: true,
    functionalKey: 'surveyFunctionalQuestion',
    items: <SurveyItem>[
      for (var i = 1; i <= 7; i++) SurveyItem('q$i', 'surveyGad7Q$i'),
      const SurveyItem(
        'functional',
        'surveyFunctionalQuestion',
        unscored: true,
      ),
    ],
  ),
  SurveyBlock(
    instrument: SurveyInstrument.iesr,
    stemKey: 'surveyIesrStem',
    estimatedMinutes: 8,
    scheduledDay: 7,
    eventKey: 'surveyIesrEvent',
    items: <SurveyItem>[
      for (var i = 1; i <= 22; i++)
        SurveyItem(
          'q$i',
          'surveyIesrQ$i',
          scale: AnswerScale.b,
          subscale: _iesrSubscale(i),
        ),
    ],
  ),
];

PclCluster _pclCluster(int item) {
  if (item <= 5) return PclCluster.b;
  if (item <= 7) return PclCluster.c;
  if (item <= 14) return PclCluster.d;
  return PclCluster.e;
}

IesrSubscale _iesrSubscale(int item) {
  if (const <int>[1, 2, 3, 6, 9, 14, 16, 20].contains(item)) {
    return IesrSubscale.intrusion;
  }
  if (const <int>[5, 7, 8, 11, 12, 13, 17, 22].contains(item)) {
    return IesrSubscale.avoidance;
  }
  return IesrSubscale.hyperarousal;
}

/// Answer option keys, in display order. Labels live in the ARB files.
List<String> optionKeys(AnswerScale scale) => switch (scale) {
  AnswerScale.a => const <String>[
    'surveyScaleA0',
    'surveyScaleA1',
    'surveyScaleA2',
    'surveyScaleA3',
  ],
  AnswerScale.b => const <String>[
    'surveyScaleB0',
    'surveyScaleB1',
    'surveyScaleB2',
    'surveyScaleB3',
    'surveyScaleB4',
  ],
  AnswerScale.c => const <String>[
    'surveyScaleC0',
    'surveyScaleC1',
    'surveyScaleC2',
    'surveyScaleC3',
    'surveyScaleC4',
  ],
};

int optionValue(AnswerScale scale, int index) => index;

String blockKey(SurveyInstrument instrument) => instrument.name;

/// Looks up a saved block by its persisted instrument name.
SurveyBlock? blockByKey(String key) {
  for (final block in <SurveyBlock>[...onboardingBlocks, ...scheduledBlocks]) {
    if (block.instrument.name == key) return block;
  }
  return null;
}

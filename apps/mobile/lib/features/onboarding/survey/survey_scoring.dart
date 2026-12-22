import 'package:flutter/foundation.dart';

import 'survey_content.dart';

/// Scores are stored for the server and clinician only. No getter here feeds
/// a user-facing widget: results copy is plain language with no numbers.
@immutable
class SurveyScore {
  const SurveyScore({
    required this.instrument,
    required this.total,
    required this.max,
    required this.answered,
    required this.itemCount,
    required this.item9Positive,
    required this.pcl5Provisional,
    required this.clusterTotals,
    required this.subscaleMeans,
    required this.answers,
  });

  final SurveyInstrument instrument;
  final int total;
  final int max;
  final int answered;
  final int itemCount;
  final bool item9Positive;
  final bool pcl5Provisional;
  final Map<PclCluster, int> clusterTotals;
  final Map<IesrSubscale, double> subscaleMeans;
  final Map<String, int> answers;

  bool get complete => answered == itemCount;
  Map<String, dynamic> toJson() => <String, dynamic>{
    'instrument': instrument.name,
    'total': total,
    'max': max,
    'answered': answered,
    'itemCount': itemCount,
    'complete': complete,
    'item9Positive': item9Positive,
    'pcl5Provisional': pcl5Provisional,
    'clusterTotals': clusterTotals.map((k, v) => MapEntry(k.name, v)),
    'subscaleMeans': subscaleMeans.map((k, v) => MapEntry(k.name, v)),
    'answers': answers,
  };
}

/// Pure scoring. Unknown keys are ignored; answers outside the scale are
/// ignored and counted as unanswered, so partial results stay low.
SurveyScore scoreSurvey(SurveyBlock block, Map<String, int> rawAnswers) {
  final scored = block.scoredItems;
  final valid = <String, int>{};
  for (final item in scored) {
    final value = rawAnswers[item.id];
    final upper = item.scale == AnswerScale.a ? 3 : 4;
    if (value != null && value >= 0 && value <= upper) valid[item.id] = value;
  }

  final total = valid.values.fold<int>(0, (sum, value) => sum + value);
  final item9 = valid['q9'];
  final item9Positive =
      block.instrument == SurveyInstrument.phq9 && item9 != null && item9 >= 1;

  final clusters = <PclCluster, int>{for (final c in PclCluster.values) c: 0};
  final clusterCounts = <PclCluster, int>{
    for (final c in PclCluster.values) c: 0,
  };
  if (block.instrument == SurveyInstrument.pcl5) {
    for (final item in scored) {
      final value = valid[item.id];
      if (value == null || item.cluster == null) continue;
      clusters[item.cluster!] = clusters[item.cluster!]! + value;
      clusterCounts[item.cluster!] = clusterCounts[item.cluster!]! + 1;
    }
  }

  final subscaleSums = <IesrSubscale, int>{
    for (final s in IesrSubscale.values) s: 0,
  };
  final subscaleCounts = <IesrSubscale, int>{
    for (final s in IesrSubscale.values) s: 0,
  };
  if (block.instrument == SurveyInstrument.iesr) {
    for (final item in scored) {
      final value = valid[item.id];
      if (value == null || item.subscale == null) continue;
      subscaleSums[item.subscale!] = subscaleSums[item.subscale!]! + value;
      subscaleCounts[item.subscale!] = subscaleCounts[item.subscale!]! + 1;
    }
  }
  final means = <IesrSubscale, double>{
    for (final s in IesrSubscale.values)
      s: subscaleCounts[s] == 0 || subscaleSums[s] == 0
          ? 0.0
          : subscaleSums[s]! / subscaleCounts[s]!,
  };

  var provisional = false;
  if (block.instrument == SurveyInstrument.pcl5 &&
      valid.length == scored.length) {
    int atLeastTwo(PclCluster cluster) => scored
        .where((i) => i.cluster == cluster && (valid[i.id] ?? 0) >= 2)
        .length;
    provisional =
        atLeastTwo(PclCluster.b) >= 1 &&
        atLeastTwo(PclCluster.c) >= 1 &&
        atLeastTwo(PclCluster.d) >= 2 &&
        atLeastTwo(PclCluster.e) >= 2;
  }

  return SurveyScore(
    instrument: block.instrument,
    total: total,
    max: block.maxScore,
    answered: valid.length,
    itemCount: scored.length,
    item9Positive: item9Positive,
    pcl5Provisional: provisional,
    clusterTotals: clusters,
    subscaleMeans: means,
    answers: Map<String, int>.unmodifiable(valid),
  );
}

/// Published bands are stored server-side only. These constants exist so the
/// client can omit them from results copy; they are never rendered.
const Map<int, String> phq9Bands = <int, String>{
  0: 'minimal',
  1: 'mild',
  2: 'moderate',
  3: 'moderately_severe',
  4: 'severe',
};

const Map<int, String> gad7Bands = <int, String>{
  0: 'minimal',
  1: 'mild',
  2: 'moderate',
  3: 'severe',
};

const int pcl5ProbablePtsdLow = 31;
const int pcl5ProbablePtsdHigh = 33;
const int gad7FurtherEvaluation = 10;

enum RestrictionDecision { none, mostRestrictiveDisclosed }

/// SAFE DEFAULT — clinical reviewer has not decided stage mapping (see
/// apps/mobile/README.md, "Clinical reviewer decisions"). Everyone starts in
/// Stage 1; the app never shows a stage number to a patient.
int stageFor(Iterable<SurveyScore> scores) => 1;

/// SAFE DEFAULT — restriction applies only with a positive item 9 answer and
/// no connected therapist. Partial or unclear results always default lower.
RestrictionDecision restrictionFor(
  SurveyScore score, {
  required bool therapistConnected,
}) {
  if (!score.complete || !score.item9Positive || therapistConnected) {
    return RestrictionDecision.none;
  }
  return RestrictionDecision.mostRestrictiveDisclosed;
}

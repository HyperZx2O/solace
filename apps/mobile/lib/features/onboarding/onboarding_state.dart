import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/logging.dart';
import 'survey/survey_content.dart';

enum TherapistMode { none, email, code }

/// All six consent items. The two safety items are locked on in onboarding.
const List<String> consentItems = <String>[
  'mood_task_data',
  'journal_storage',
  'journal_ai_analysis',
  'crisis_detection',
  'tier3_therapist_alert',
  'therapist_data_sharing',
];

const List<String> requiredConsentItems = <String>[
  'crisis_detection',
  'tier3_therapist_alert',
];

const String consentTextVersion = 'onboarding-consent-v1';

/// Bump when disclaimer copy changes: stored acknowledgments with an older
/// version are discarded and the step must be re-acknowledged.
const String disclaimerTextVersion = 'disclaimer-v1';

@immutable
class OnboardingState {
  const OnboardingState({
    this.ready = false,
    this.step = 0,
    this.under18 = false,
    this.postponed = false,
    this.consents = const <String, bool>{},
    this.consentRecordedAt = const <String, String>{},
    this.answers = const <String, int>{},
    this.completedBlocks = const <String>{},
    this.activeBlock = 'phq9',
    this.questionIndex = 0,
    this.eventName = '',
    this.firstName = '',
    this.categories = const <String>{},
    this.reminderMinutes = 9 * 60,
    this.therapistMode = TherapistMode.none,
    this.therapistValue = '',
    this.item9FlaggedAt,
    this.restrictionAck = false,
    this.disclaimerAck = false,
    this.disclaimerAckAt,
    this.onboardingCompletedAt,
    this.savedAt,
  });

  final bool ready;
  final int step;
  final bool under18;
  final bool postponed;
  final Map<String, bool> consents;

  /// ISO timestamp per item, paired with [consentTextVersion] in [toJson].
  final Map<String, String> consentRecordedAt;
  final Map<String, int> answers;
  final Set<String> completedBlocks;
  final String activeBlock;
  final int questionIndex;
  final String eventName;
  final String firstName;
  final Set<String> categories;
  final int reminderMinutes;
  final TherapistMode therapistMode;
  final String therapistValue;
  final DateTime? item9FlaggedAt;
  final bool restrictionAck;
  final bool disclaimerAck;
  final DateTime? disclaimerAckAt;
  final DateTime? onboardingCompletedAt;
  final DateTime? savedAt;

  bool get hasProgress =>
      answers.isNotEmpty || consents.isNotEmpty || step > 0 || postponed;

  bool consent(String item) =>
      consents[item] ?? requiredConsentItems.contains(item);

  static String answerKey(SurveyInstrument instrument, String itemId) =>
      '${instrument.name}:$itemId';

  int? answer(SurveyInstrument instrument, String itemId) =>
      answers[answerKey(instrument, itemId)];

  Map<String, int> answersFor(SurveyBlock block) => <String, int>{
    for (final item in block.scoredItems)
      if (answers.containsKey(answerKey(block.instrument, item.id)))
        item.id: answers[answerKey(block.instrument, item.id)]!,
  };

  OnboardingState copyWith({
    bool? ready,
    int? step,
    bool? under18,
    bool? postponed,
    Map<String, bool>? consents,
    Map<String, String>? consentRecordedAt,
    Map<String, int>? answers,
    Set<String>? completedBlocks,
    String? activeBlock,
    int? questionIndex,
    String? eventName,
    String? firstName,
    Set<String>? categories,
    int? reminderMinutes,
    TherapistMode? therapistMode,
    String? therapistValue,
    DateTime? item9FlaggedAt,
    bool? restrictionAck,
    bool? disclaimerAck,
    DateTime? disclaimerAckAt,
    DateTime? onboardingCompletedAt,
    DateTime? savedAt,
  }) {
    return OnboardingState(
      ready: ready ?? this.ready,
      step: step ?? this.step,
      under18: under18 ?? this.under18,
      postponed: postponed ?? this.postponed,
      consents: consents ?? this.consents,
      consentRecordedAt: consentRecordedAt ?? this.consentRecordedAt,
      answers: answers ?? this.answers,
      completedBlocks: completedBlocks ?? this.completedBlocks,
      activeBlock: activeBlock ?? this.activeBlock,
      questionIndex: questionIndex ?? this.questionIndex,
      eventName: eventName ?? this.eventName,
      firstName: firstName ?? this.firstName,
      categories: categories ?? this.categories,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      therapistMode: therapistMode ?? this.therapistMode,
      therapistValue: therapistValue ?? this.therapistValue,
      item9FlaggedAt: item9FlaggedAt ?? this.item9FlaggedAt,
      restrictionAck: restrictionAck ?? this.restrictionAck,
      disclaimerAck: disclaimerAck ?? this.disclaimerAck,
      disclaimerAckAt: disclaimerAckAt ?? this.disclaimerAckAt,
      onboardingCompletedAt:
          onboardingCompletedAt ?? this.onboardingCompletedAt,
      savedAt: savedAt ?? this.savedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'version': 1,
    'step': step,
    'under18': under18,
    'postponed': postponed,
    'consents': consents,
    'consentRecordedAt': consentRecordedAt,
    'consentTextVersion': consentTextVersion,
    'answers': answers,
    'completedBlocks': completedBlocks.toList(),
    'activeBlock': activeBlock,
    'questionIndex': questionIndex,
    'eventName': eventName,
    'firstName': firstName,
    'categories': categories.toList(),
    'reminderMinutes': reminderMinutes,
    'therapistMode': therapistMode.name,
    'therapistValue': therapistValue,
    'item9FlaggedAt': item9FlaggedAt?.toIso8601String(),
    'restrictionAck': restrictionAck,
    'disclaimerAck': disclaimerAck,
    'disclaimerAckAt': disclaimerAckAt?.toIso8601String(),
    'disclaimerTextVersion': disclaimerTextVersion,
    'onboardingCompletedAt': onboardingCompletedAt?.toIso8601String(),
    'savedAt': savedAt?.toIso8601String(),
  };

  static OnboardingState fromJson(Map<String, dynamic> json) {
    String? date(String key) => json[key] as String?;
    final ackValid =
        json['disclaimerTextVersion'] == disclaimerTextVersion &&
        (json['disclaimerAck'] as bool? ?? false);
    final rawStep = json['step'] as int? ?? 0;
    final completed = json['onboardingCompletedAt'] != null;
    return OnboardingState(
      ready: true,
      // Unacknowledged states resume before the disclaimer step so the
      // acknowledgment cannot be skipped by restoring an old save.
      step: (!ackValid && !completed && rawStep > 1) ? 1 : rawStep,
      under18: json['under18'] as bool? ?? false,
      postponed: json['postponed'] as bool? ?? false,
      consents:
          (json['consents'] as Map<String, dynamic>? ?? <String, dynamic>{})
              .map((key, value) => MapEntry(key, value as bool)),
      consentRecordedAt:
          (json['consentRecordedAt'] as Map<String, dynamic>? ??
                  <String, dynamic>{})
              .map((key, value) => MapEntry(key, value as String)),
      answers: (json['answers'] as Map<String, dynamic>? ?? <String, dynamic>{})
          .map((key, value) => MapEntry(key, (value as num).toInt())),
      completedBlocks:
          (json['completedBlocks'] as List<dynamic>? ?? <dynamic>[])
              .map((e) => e as String)
              .toSet(),
      activeBlock: json['activeBlock'] as String? ?? 'phq9',
      questionIndex: json['questionIndex'] as int? ?? 0,
      eventName: json['eventName'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      categories: (json['categories'] as List<dynamic>? ?? <dynamic>[])
          .map((e) => e as String)
          .toSet(),
      reminderMinutes: json['reminderMinutes'] as int? ?? 540,
      therapistMode: TherapistMode.values.firstWhere(
        (mode) => mode.name == json['therapistMode'],
        orElse: () => TherapistMode.none,
      ),
      therapistValue: json['therapistValue'] as String? ?? '',
      item9FlaggedAt: DateTime.tryParse(date('item9FlaggedAt') ?? ''),
      restrictionAck: json['restrictionAck'] as bool? ?? false,
      disclaimerAck: ackValid,
      disclaimerAckAt: ackValid ? DateTime.tryParse(date('disclaimerAckAt') ?? '') : null,
      onboardingCompletedAt: DateTime.tryParse(
        date('onboardingCompletedAt') ?? '',
      ),
      savedAt: DateTime.tryParse(date('savedAt') ?? ''),
    );
  }
}

/// Encrypted at rest: flutter_secure_storage uses Android Keystore / iOS
/// Keychain. Survey answers, consents and free text never go to a log line.
abstract class OnboardingPersistence {
  Future<OnboardingState?> read();
  Future<void> write(OnboardingState state);
}

class SecureOnboardingPersistence implements OnboardingPersistence {
  SecureOnboardingPersistence({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const key = 'solace.onboarding.v1';
  final FlutterSecureStorage _storage;

  @override
  Future<OnboardingState?> read() async {
    final raw = await _storage.read(key: key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      if (decoded['version'] != 1) return null;
      return OnboardingState.fromJson(decoded);
    } catch (_) {
      // Corrupt local state is discarded; the user starts fresh rather than
      // being shown answers we cannot verify.
      return null;
    }
  }

  @override
  Future<void> write(OnboardingState state) =>
      _storage.write(key: key, value: jsonEncode(state.toJson()));
}

final onboardingPersistenceProvider = Provider<OnboardingPersistence>(
  (ref) => SecureOnboardingPersistence(),
);

/// Single owner of onboarding state. Every mutation is persisted before the
/// UI advances, so a cold start resumes from the last saved answer.
class OnboardingNotifier extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  OnboardingPersistence get _persistence =>
      ref.read(onboardingPersistenceProvider);

  Future<void> restore() async {
    final saved = await _persistence.read();
    state = (saved ?? const OnboardingState()).copyWith(ready: true);
  }

  Future<void> update(OnboardingState next) async {
    final stamped = next.copyWith(ready: true, savedAt: DateTime.now());
    state = stamped;
    await _persistence.write(stamped);
  }

  Future<void> postpone() =>
      update(state.copyWith(postponed: true, savedAt: DateTime.now()));

  Future<void> recordAnswer(
    SurveyBlock block,
    String itemId,
    int value, {
    int? questionIndex,
    bool item9Positive = false,
  }) async {
    final answers = Map<String, int>.from(state.answers);
    answers[OnboardingState.answerKey(block.instrument, itemId)] = value;
    var flaggedAt = state.item9FlaggedAt;
    if (item9Positive) {
      flaggedAt = DateTime.now();
      // Event only. No answer, score or free text is logged.
      logInfo('onboarding.safety_flag recorded');
    }
    await update(
      state.copyWith(
        answers: answers,
        questionIndex: questionIndex ?? state.questionIndex,
        item9FlaggedAt: flaggedAt,
      ),
    );
  }
}

final onboardingProvider =
    NotifierProvider<OnboardingNotifier, OnboardingState>(
      OnboardingNotifier.new,
    );

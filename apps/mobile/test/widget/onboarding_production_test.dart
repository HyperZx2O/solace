import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:solace/app/providers.dart';
import 'package:solace/features/crisis/crisis_screen.dart';
import 'package:solace/features/grounding/grounding_screen.dart';
import 'package:solace/features/onboarding/account_screen.dart';
import 'package:solace/features/onboarding/consent_screen.dart';
import 'package:solace/features/onboarding/disclaimer_screen.dart';
import 'package:solace/features/onboarding/onboarding_state.dart';
import 'package:solace/features/onboarding/prefs_screen.dart';
import 'package:solace/features/onboarding/restriction_screen.dart';
import 'package:solace/features/onboarding/results_screen.dart';
import 'package:solace/features/onboarding/survey_screen.dart';
import 'package:solace/features/onboarding/therapist_screen.dart';
import 'package:solace/features/onboarding/under18_screen.dart';
import 'package:solace/features/onboarding/welcome_screen.dart';
import 'package:solace/l10n/app_localizations.dart';
import 'package:solace/l10n/app_localizations_en.dart';

import '../onboarding/fakes.dart';

ProviderContainer _container(OnboardingState state, {bool online = true}) {
  return ProviderContainer(
    overrides: [
      onboardingPersistenceProvider.overrideWithValue(
        MemoryOnboardingPersistence(state),
      ),
      isOnlineProvider.overrideWith((_) => online),
    ],
  );
}

Widget _wrap(
  ProviderContainer container,
  Widget child, {
  List<GoRoute> extraRoutes = const <GoRoute>[],
}) {
  final router = GoRouter(
    initialLocation: '/',
    routes: <GoRoute>[
      GoRoute(path: '/', builder: (_, _) => child),
      GoRoute(path: '/crisis', builder: (_, _) => const CrisisScreen()),
      GoRoute(
        path: '/grounding/box',
        builder: (_, _) => const GroundingScreen(id: 'box'),
      ),
      ...extraRoutes,
    ],
  );
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    ),
  );
}

void main() {
  final l10n = AppLocalizationsEn();

  final screens = <String, Widget>{
    'welcome': const WelcomeScreen(),
    'account': const AccountScreen(),
    'under18': const Under18Screen(),
    'disclaimer': const DisclaimerScreen(),
    'consent': const ConsentScreen(),
    'restriction': const RestrictionScreen(),
    'survey': const SurveyScreen(),
    'results': const ResultsScreen(),
    'prefs': const PrefsScreen(),
    'therapist': const TherapistPromptScreen(),
    'transition': const SurveyTransitionScreen(),
  };

  testWidgets('each production onboarding screen renders', (tester) async {
    for (final entry in screens.entries) {
      final container = _container(readyState);
      await tester.pumpWidget(_wrap(container, entry.value));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: entry.key);
      container.dispose();
    }
  });

  testWidgets('fresh install restore marks ready instead of loading forever', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        onboardingPersistenceProvider.overrideWithValue(
          MemoryOnboardingPersistence(),
        ),
      ],
    );
    await tester.pumpWidget(_wrap(container, const WelcomeScreen()));
    await tester.pumpAndSettle();
    expect(container.read(onboardingProvider).ready, isTrue);
    expect(find.text(l10n.welcomeContinue), findsOneWidget);
    container.dispose();
  });

  testWidgets('restriction acknowledgement gates continue', (tester) async {
    final container = _container(readyState.copyWith(step: 3));
    await tester.pumpWidget(_wrap(container, const RestrictionScreen()));
    await tester.pump();
    ElevatedButton button() =>
        tester.widget<ElevatedButton>(find.byType(ElevatedButton).first);
    expect(button().onPressed, isNull);
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    expect(button().onPressed, isNotNull);
    container.dispose();
  });

  testWidgets('disclaimer acknowledgement gates continue', (tester) async {
    final container = _container(readyState.copyWith(step: 2));
    await tester.pumpWidget(_wrap(container, const DisclaimerScreen()));
    await tester.pump();
    ElevatedButton button() =>
        tester.widget<ElevatedButton>(find.byType(ElevatedButton).first);
    expect(button().onPressed, isNull);
    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    expect(button().onPressed, isNotNull);
    final state = container.read(onboardingProvider);
    expect(state.disclaimerAck, isTrue);
    expect(state.disclaimerAckAt, isNotNull);
    container.dispose();
  });

  test('stale disclaimer version resets ack and caps step', () {
    final restored = OnboardingState.fromJson(<String, dynamic>{
      'version': 1,
      'step': 6,
      'disclaimerAck': true,
      'disclaimerTextVersion': 'disclaimer-v0',
    });
    expect(restored.disclaimerAck, isFalse);
    expect(restored.step, 1);

    final current = OnboardingState.fromJson(
      const OnboardingState(disclaimerAck: true, step: 6).toJson(),
    );
    expect(current.disclaimerAck, isTrue);
    expect(current.step, 6);
  });

  testWidgets('item 9 overlay appears at rating 1 and logs an event', (
    tester,
  ) async {
    final state = readyState.copyWith(step: 4, questionIndex: 8);
    final container = _container(state);
    await tester.pumpWidget(_wrap(container, const SurveyScreen()));
    await tester.pumpAndSettle();
    expect(find.text(l10n.surveyPhq9Q9), findsOneWidget);
    await tester.tap(find.text(l10n.surveyScaleA1));
    await tester.pumpAndSettle();
    expect(find.text(l10n.surveyItem9Title), findsOneWidget);
    expect(container.read(onboardingProvider).item9FlaggedAt, isNotNull);
    await tester.tap(find.text(l10n.surveyItem9Continue));
    await tester.pumpAndSettle();
    expect(find.text(l10n.surveyItem9Title), findsNothing);
    container.dispose();
  });

  testWidgets('help now postpones onboarding and opens grounding', (
    tester,
  ) async {
    final container = _container(readyState);
    await tester.pumpWidget(_wrap(container, const WelcomeScreen()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l10n.welcomeHelpNow));
    await tester.pump();
    await tester.tap(find.text(l10n.welcomeHelpNow));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(container.read(onboardingProvider).postponed, isTrue);
    container.dispose();
  });

  testWidgets('interactive controls have semantic labels', (tester) async {
    for (final entry in screens.entries) {
      final container = _container(readyState);
      await tester.pumpWidget(_wrap(container, entry.value));
      await tester.pump();
      for (final button in tester.widgetList<IconButton>(
        find.byType(IconButton),
      )) {
        expect(
          button.tooltip,
          isNotNull,
          reason: '${entry.key}: icon button without label',
        );
      }
      container.dispose();
    }
  });

  testWidgets('crisis and grounding work with no network', (tester) async {
    final container = _container(readyState, online: false);
    await tester.pumpWidget(_wrap(container, const CrisisScreen()));
    await tester.pump();
    expect(find.text(l10n.crisisHeadline), findsWidgets);
    expect(tester.takeException(), isNull);
    container.dispose();

    final second = _container(readyState, online: false);
    await tester.pumpWidget(_wrap(second, const GroundingScreen(id: 'box')));
    await tester.pump();
    expect(find.text(l10n.groundingTitle), findsWidgets);
    expect(tester.takeException(), isNull);
    second.dispose();
  });
}

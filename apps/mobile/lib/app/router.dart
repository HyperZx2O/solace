import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';

import '../auth/auth_screens.dart';
import '../auth/session.dart';
import '../design/motion/motion.dart';
import '../features/chat/chat_screen.dart';
import '../features/crisis/crisis_screen.dart';
import '../features/grounding/grounding_screen.dart';
import '../features/home/home_screen.dart';
import '../features/home/task_checkin_sheets.dart';
import '../features/journals/journals_screens.dart';
import '../features/onboarding/account_screen.dart';
import '../features/onboarding/disclaimer_screen.dart';
import '../features/onboarding/onboarding_screens.dart';
import '../features/onboarding/scheduled_survey_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/safety_plan/safety_plan_screen.dart';
import '../features/therapist/therapist_screens.dart';
import '../features/lock/biometric_lock.dart';
import '../features/open/open_screen.dart';
import 'patient_shell.dart';
import 'therapist_shell.dart';

/// Shell tab page with a shorter transition on desktop (crisp native feel);
/// mobile keeps the default 300ms fade-rise.
Page<dynamic> _solacePage(BuildContext context, Widget child) {
  final desktop = MediaQuery.sizeOf(context).width >= 900;
  final duration = desktop
      ? const Duration(milliseconds: 200)
      : const Duration(milliseconds: 300);
  return CustomTransitionPage<dynamic>(
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Motion.entrance,
        reverseCurve: Curves.easeInCubic,
      );
      if (MediaQuery.sizeOf(context).width >= 900) {
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.985, end: 1).animate(curved),
            child: child,
          ),
        );
      }
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.02),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Role-aware router. Patients never see `/t/*`; therapists never see patient
/// onboarding or home. Role comes from the server (`/v1/auth/me`).
GoRouter buildRouter(AuthSession session, {bool demoMode = true}) {
  return GoRouter(
    refreshListenable: session,
    initialLocation: demoMode ? '/home' : '/open',
    redirect: (context, state) {
      final path = state.matchedLocation;
      if (session.expired &&
          path != '/login' &&
          path != '/signup' &&
          path != '/open') {
        return '/login';
      }
      final isTherapistRoute = path.startsWith('/t/');
      final isPatientRoute =
          !isTherapistRoute &&
          (path == '/home' ||
              path.startsWith('/onboarding/') ||
              path.startsWith('/journal') ||
              path.startsWith('/settings') ||
              path.startsWith('/history') ||
              path == '/connection' ||
              path == '/chat' ||
              path.startsWith('/task') ||
              path == '/safety-plan');
      if (isTherapistRoute && session.role != AppRole.therapist) {
        return '/home';
      }
      if (isPatientRoute && session.role == AppRole.therapist) {
        return '/t/pending';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/open', builder: (_, _) => const OpenScreen()),
      GoRoute(path: '/crisis', builder: (_, _) => const CrisisScreen()),
      GoRoute(
        path: '/grounding/:id',
        builder: (_, s) =>
            GroundingScreen(id: s.pathParameters['id'] ?? '54321'),
      ),
      GoRoute(
        path: '/lock',
        builder: (context, _) => BiometricLockOverlay(
          onUnlock: _biometricUnlock,
          onUsePasscode: () => context.go('/login'),
        ),
      ),
      GoRoute(
        path: '/onboarding/welcome',
        builder: (_, _) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/onboarding/account',
        builder: (_, _) => const AccountScreen(),
      ),
      GoRoute(
        path: '/onboarding/under18',
        builder: (_, _) => const Under18Screen(),
      ),
      GoRoute(
        path: '/onboarding/disclaimer',
        builder: (_, _) => const DisclaimerScreen(),
      ),
      GoRoute(
        path: '/onboarding/consent',
        builder: (_, _) => const ConsentScreen(),
      ),
      GoRoute(
        path: '/onboarding/restriction',
        builder: (_, _) => const RestrictionScreen(),
      ),
      GoRoute(
        path: '/onboarding/survey',
        builder: (_, _) => const SurveyScreen(),
      ),
      GoRoute(
        path: '/onboarding/survey/transition',
        builder: (_, _) => const SurveyTransitionScreen(),
      ),
      GoRoute(
        path: '/onboarding/survey/closing',
        builder: (_, _) => const SurveyClosingScreen(),
      ),
      GoRoute(
        path: '/onboarding/results',
        builder: (_, _) => const ResultsScreen(),
      ),
      GoRoute(
        path: '/onboarding/prefs',
        builder: (_, _) => const PrefsScreen(),
      ),
      GoRoute(
        path: '/onboarding/therapist',
        builder: (_, _) => const TherapistPromptScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => CallbackShortcuts(
          bindings: patientShortcuts(context),
          child: PatientShell(child: child),
        ),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, _) =>
                _solacePage(context, const HomeScreen()),
          ),
          GoRoute(
            path: '/scheduled-survey',
            builder: (_, s) => ScheduledSurveyScreen(
              instrumentName: s.uri.queryParameters['instrument'],
            ),
          ),
          GoRoute(
            path: '/task/:id',
            builder: (_, s) =>
                TaskDetailScreen(id: s.pathParameters['id'] ?? ''),
          ),
          GoRoute(
            path: '/journal/recovery',
            pageBuilder: (context, _) =>
                _solacePage(context, const RecoveryJournalScreen()),
          ),
          GoRoute(
            path: '/journal/personal',
            builder: (_, _) => const PersonalJournalScreen(),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, _) =>
                _solacePage(context, const SettingsScreen()),
          ),
          GoRoute(
            path: '/settings/privacy',
            builder: (_, _) => const PrivacyScreen(),
          ),
          GoRoute(
            path: '/settings/export',
            builder: (_, _) => const ExportScreen(),
          ),
          GoRoute(
            path: '/settings/delete',
            builder: (_, _) => const DeleteAccountScreen(),
          ),
          GoRoute(
            path: '/settings/pause',
            builder: (_, _) => const PauseScreen(),
          ),
          GoRoute(
            path: '/history/mood',
            pageBuilder: (context, _) =>
                _solacePage(context, const MoodHistoryScreen()),
          ),
          GoRoute(
            path: '/history/tasks',
            builder: (_, _) => const TaskHistoryScreen(),
          ),
          GoRoute(path: '/chat', builder: (_, _) => const ChatScreen()),
          GoRoute(
            path: '/connection',
            builder: (_, _) => const ConnectionScreen(),
          ),
          GoRoute(
            path: '/safety-plan',
            builder: (_, _) => const SafetyPlanScreen(),
          ),
        ],
      ),
      // Therapist role (Phase 4).
      GoRoute(
        path: '/t/welcome',
        builder: (_, _) => const TherapistWelcomeScreen(),
      ),
      GoRoute(
        path: '/t/onboarding/account',
        builder: (_, _) => const TherapistAccountScreen(),
      ),
      GoRoute(
        path: '/t/onboarding/dsa',
        builder: (_, _) => const TherapistDsaScreen(),
      ),
      GoRoute(
        path: '/t/onboarding/crisis',
        builder: (_, _) => const TherapistCrisisRespScreen(),
      ),
      GoRoute(
        path: '/t/onboarding/ai',
        builder: (_, _) => const TherapistAiScreen(),
      ),
      GoRoute(
        path: '/t/onboarding/contact',
        builder: (_, _) => const TherapistContactScreen(),
      ),
      GoRoute(
        path: '/t/pending',
        builder: (_, _) => const TherapistPendingScreen(),
      ),
      GoRoute(
        path: '/t/invites/accept',
        builder: (_, _) => const TherapistInviteAcceptScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => CallbackShortcuts(
          bindings: therapistShortcuts(context),
          child: TherapistShell(child: child),
        ),
        routes: [
          GoRoute(
            path: '/t/patients',
            pageBuilder: (context, _) =>
                _solacePage(context, const TherapistPatientListScreen()),
          ),
          GoRoute(
            path: '/t/patients/:id',
            builder: (_, s) =>
                TherapistPatientDetailScreen(id: s.pathParameters['id'] ?? ''),
          ),
          GoRoute(
            path: '/t/alerts/:id',
            builder: (_, s) =>
                TherapistAlertScreen(id: s.pathParameters['id'] ?? ''),
          ),
          GoRoute(
            path: '/t/settings',
            pageBuilder: (context, _) =>
                _solacePage(context, const TherapistSettingsScreen()),
          ),
        ],
      ),
      GoRoute(path: '/reauth', builder: (_, _) => const ReauthScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: '/signup',
        builder: (_, state) => SignupScreen(
          initialRole: state.uri.queryParameters['role'] == 'therapist'
              ? 'therapist'
              : 'patient',
        ),
      ),
    ],
  );
}

/// Real device unlock. No biometric enrolled/hardware → allow through
/// (there is no lock configured on this device to satisfy); a cancelled
/// or failed prompt stays locked.
Future<bool> _biometricUnlock() async {
  final auth = LocalAuthentication();
  try {
    if (defaultTargetPlatform == TargetPlatform.linux) {
      // local_auth has no Linux implementation. Fail closed; the lock
      // screen's passcode action routes to full sign-in instead.
      return false;
    }
    if (defaultTargetPlatform == TargetPlatform.windows) {
      // Windows Hello may be a PIN rather than biometrics. Never fail open:
      // no device-supported credential means the user must sign in again.
      if (!await auth.isDeviceSupported()) return false;
      return await auth.authenticate(
        localizedReason: 'Unlock Solace',
        options: const AuthenticationOptions(biometricOnly: false),
      );
    }
    if (!await auth.canCheckBiometrics) return true;
    if ((await auth.getAvailableBiometrics()).isEmpty) return true;
    return await auth.authenticate(localizedReason: 'Unlock Solace');
  } on PlatformException catch (e) {
    return e.code.contains('NoBiometricEnrolled') ||
        e.code.contains('noBiometricEnrolled');
  } catch (_) {
    return false;
  }
}

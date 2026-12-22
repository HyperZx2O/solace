import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/modal.dart';
import '../../app/providers.dart';
import '../../auth/session.dart';
import '../../data/local/database.dart';
import '../../config/build_mode.dart';
import '../../data/session_store.dart';
import '../../design/motion/motion.dart';
import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';
import '../../design/widgets/surfaces.dart';
import '../../l10n/app_localizations.dart';
import '../onboarding/onboarding_state.dart';
import '../../sync/queue_item.dart';
import '../../sync/sync_runtime.dart';
import '../home/task_checkin_sheets.dart';

/// Enqueues an encrypted-at-rest sync copy; local previews stay in session
/// until journal persistence screens read back from the API.
Future<void> _enqueueJournal(
  WidgetRef ref, {
  required String kind,
  required String text,
}) async {
  final runtime = ref.read(syncRuntimeProvider);
  if (runtime == null) return;
  await runtime.enqueue(
    QueueItem(
      clientId: newClientId(),
      kind: 'journal_entry',
      payload: queuePayload(<String, dynamic>{
        'kind': kind,
        'text': text,
        'clientCreatedAt': DateTime.now().toUtc().toIso8601String(),
        'analysisAllowed': ref
            .read(onboardingProvider)
            .consent('journal_ai_analysis'),
      }),
      clientCreatedAt: DateTime.now().toUtc(),
    ),
  );
}

/// Desktop split: editor left, this-session entries right (≥1100dp).
/// Below that the editor alone, as on mobile.
class _JournalDesktopSplit extends StatelessWidget {
  const _JournalDesktopSplit({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 1100) return child;
        return Row(
          children: [
            Expanded(child: child),
            const VerticalDivider(width: 24, color: hairline),
            SizedBox(width: 340, child: _JournalEntriesPane()),
          ],
        );
      },
    );
  }
}

class _JournalEntriesPane extends ConsumerWidget {
  const _JournalEntriesPane();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final entries = ref.watch(sessionStoreProvider).journals.reversed.toList();
    if (entries.isEmpty) {
      return Center(
        child: Text(
          'No entries yet on this device.',
          style: theme.textTheme.labelSmall,
        ),
      );
    }
    return ListView.separated(
      itemCount: entries.length,
      separatorBuilder: (_, _) => const Divider(height: 24, color: hairline),
      itemBuilder: (context, i) {
        final e = entries[i];
        final d = e.createdAt;
        final stamp =
            '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(stamp, style: theme.textTheme.labelSmall),
            const SizedBox(height: 6),
            Text(e.text, style: theme.textTheme.labelLarge),
          ],
        );
      },
    );
  }
}

class RecoveryJournalScreen extends ConsumerStatefulWidget {
  const RecoveryJournalScreen({super.key, this.locked = false});

  final bool locked;

  @override
  ConsumerState<RecoveryJournalScreen> createState() =>
      _RecoveryJournalScreenState();
}

class _RecoveryJournalScreenState extends ConsumerState<RecoveryJournalScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    HapticFeedback.selectionClick();
    ref.read(sessionStoreProvider.notifier).addJournal(text);
    unawaited(_enqueueJournal(ref, kind: 'recovery', text: text));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Saved. Syncing when possible.')),
      );
    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: const Text('Recovery journal')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(gutter),
          child: _JournalDesktopSplit(
            child: widget.locked
                ? const Center(
                    child: Text(
                      'Locked (Level 2+)',
                      style: TextStyle(color: body_muted),
                    ),
                  )
                : Reveal(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'A private page for what today was like. No one else reads this unless you choose to share it.',
                          style: TextStyle(color: body_muted),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            maxLines: null,
                            expands: true,
                            textAlignVertical: TextAlignVertical.top,
                            decoration: const InputDecoration(
                              hintText: 'Start anywhere.',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _controller,
                          builder: (context, value, _) => PrimaryPill(
                            label: 'Save entry',
                            onPressed: value.text.trim().isEmpty ? null : _save,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class PersonalJournalScreen extends ConsumerStatefulWidget {
  const PersonalJournalScreen({super.key});

  @override
  ConsumerState<PersonalJournalScreen> createState() =>
      _PersonalJournalScreenState();
}

class _PersonalJournalScreenState extends ConsumerState<PersonalJournalScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    HapticFeedback.selectionClick();
    ref.read(sessionStoreProvider.notifier).addJournal(text);
    unawaited(_enqueueJournal(ref, kind: 'personal', text: text));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Saved. Syncing when possible.')),
      );
    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: const Text('Personal journal')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(gutter),
          child: _JournalDesktopSplit(
            child: Reveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'This field is personal. It is never shared with a therapist.',
                    style: TextStyle(color: body_muted),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      maxLines: null,
                      expands: true,
                      maxLength: 20000,
                      textAlignVertical: TextAlignVertical.top,
                      decoration: const InputDecoration(
                        hintText: 'Only you can read this.',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _controller,
                    builder: (context, value, _) => PrimaryPill(
                      label: 'Save entry',
                      onPressed: value.text.trim().isEmpty ? null : _save,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.read(authSessionProvider);
    final isTherapist = session.role == AppRole.therapist;
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            Reveal(
              child: Padding(
                padding: const EdgeInsets.all(gutter),
                child: GlassSurface(
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 20,
                        backgroundColor: bot_sage_deep,
                        child: Icon(Icons.person, color: heading, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isTherapist ? 'Therapist' : 'Patient',
                              style: const TextStyle(color: heading),
                            ),
                            Text(
                              session.isDemo
                                  ? 'Local demo account, no network'
                                  : 'Encrypted local data',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.verified, color: bot_leaf, size: 18),
                    ],
                  ),
                ),
              ),
            ),
            _SettingsTile(
              icon: Icons.shield_outlined,
              label: 'Safety plan',
              onTap: () => context.push('/safety-plan'),
            ),
            _SettingsTile(
              icon: Icons.lock_outline,
              label: 'Privacy and access log',
              onTap: () => context.push('/settings/privacy'),
            ),
            _SettingsTile(
              icon: Icons.download_outlined,
              label: 'Export my data',
              onTap: () => context.push('/settings/export'),
            ),
            _SettingsTile(
              icon: Icons.pause_circle_outline,
              label: 'Pause data processing',
              onTap: () => context.push('/settings/pause'),
            ),
            _SettingsTile(
              icon: Icons.link,
              label: 'Therapist connection',
              onTap: () => context.push('/connection'),
            ),
            const Divider(),
            if (demoUiAllowed) ...[
              SwitchListTile(
                value: isTherapist,
                onChanged: (value) {
                  HapticFeedback.selectionClick();
                  ref
                      .read(authSessionProvider)
                      .enterDemo(
                        role: value ? AppRole.therapist : AppRole.patient,
                      );
                  context.go(value ? '/t/patients' : '/home');
                },
                secondary: const Icon(Icons.swap_horiz, color: heading),
                title: const Text('Therapist demo'),
                subtitle: Text(
                  'Switch the demo account between patient and therapist.',
                  style: Theme.of(context).textTheme.labelSmall!,
                ),
              ),
              const Divider(),
            ],
            Padding(
              padding: const EdgeInsets.all(gutter),
              child: OutlinePill(
                label: 'Sign out',
                icon: Icons.logout,
                onPressed: () async {
                  ref.read(sessionStoreProvider.notifier).clear();
                  await ref.read(authSessionProvider).logout();
                  if (!context.mounted) return;
                  context.go('/open');
                },
              ),
            ),
            const Divider(),
            _SettingsTile(
              icon: Icons.delete_outline,
              label: 'Delete account',
              onTap: () => context.push('/settings/delete'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: body_muted),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right, color: body_muted),
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
    );
  }
}

Future<void> _postRequest(
  BuildContext context,
  WidgetRef ref,
  String path,
  String successMessage, {
  Map<String, dynamic>? body,
}) async {
  final l10n = AppLocalizations.of(context);
  try {
    await ref.read(authSessionProvider).dio.post<dynamic>(path, data: body);
    if (context.mounted) _toast(context, successMessage);
  } catch (_) {
    if (context.mounted) _toast(context, l10n.requestFailed);
  }
}

class PrivacyScreen extends ConsumerStatefulWidget {
  const PrivacyScreen({super.key});

  @override
  ConsumerState<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends ConsumerState<PrivacyScreen> {
  int _entryCount = -1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ref
          .read(authSessionProvider)
          .dio
          .get<dynamic>('/v1/privacy/access-log');
      final data = (res.data as Map<String, dynamic>)['data'];
      final count = data is List ? data.length : 0;
      if (mounted) setState(() => _entryCount = count);
    } catch (_) {
      if (mounted) setState(() => _entryCount = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InfoScreen(
      title: 'Privacy and access log',
      body: _entryCount > 0
          ? '$_entryCount access entries are listed. Each entry contains a time and data type only.'
          : l10n.privacyNoAccess,
      actionLabel: 'Refresh',
      onAction: _load,
    );
  }
}

class ExportScreen extends ConsumerWidget {
  const ExportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _InfoScreen(
      title: 'Export',
      body:
          'Request an export of your data. The download link works for 24 hours. '
          'Crisis records and consent history are included where retained.',
      actionLabel: 'Request export',
      onAction: () => _postRequest(
        context,
        ref,
        '/v1/privacy/exports',
        l10n.exportRequested,
        body: <String, dynamic>{'clientId': newClientId()},
      ),
    );
  }
}

class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  String? _requestId;
  bool _confirmed = false;

  Future<void> _requestDelete() async {
    modalOpen.value++;
    final bool? confirmed;
    try {
      confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: hero_base,
          title: const Text('Request account deletion?'),
          content: const Text(
            'Nothing is erased instantly. You will need to confirm a second time; '
            'until then you can stop. Consent records are retained.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
    } finally {
      modalOpen.value--;
    }
    if (confirmed != true || !mounted) return;
    try {
      final res = await ref
          .read(authSessionProvider)
          .dio
          .post<dynamic>(
            '/v1/account/deletion-requests',
            data: <String, dynamic>{'clientId': newClientId()},
          );
      final data = (res.data as Map<String, dynamic>?)?['data'];
      final id = data is Map<String, dynamic> ? data['id'] as String? : null;
      if (!mounted) return;
      if (id == null) {
        _toast(context, AppLocalizations.of(context).requestFailed);
        return;
      }
      setState(() => _requestId = id);
    } catch (_) {
      if (mounted) {
        _toast(context, AppLocalizations.of(context).requestFailed);
      }
    }
  }

  Future<void> _confirmDeletion() async {
    final id = _requestId;
    if (id == null) return;
    try {
      await ref
          .read(authSessionProvider)
          .dio
          .post<dynamic>('/v1/account/deletion-requests/$id/confirm');
      if (!mounted) return;
      setState(() => _confirmed = true);
    } catch (_) {
      if (mounted) {
        _toast(context, AppLocalizations.of(context).requestFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_confirmed) {
      return const _InfoScreen(
        title: 'Delete account',
        body:
            'Deletion confirmed. Your account will be deleted according to '
            'the retention rules; consent records are kept as required.',
      );
    }
    if (_requestId != null) {
      return _InfoScreen(
        title: 'Delete account',
        body:
            'Step 1 requested. Confirm now to schedule deletion — you can '
            'also just leave this screen and nothing happens.',
        actionLabel: 'Confirm deletion',
        destructive: true,
        onAction: _confirmDeletion,
      );
    }
    return _InfoScreen(
      title: 'Delete account',
      body:
          'Two-step. Step 1 requests deletion; step 2 confirms. Consent records '
          'are kept for legal requirements; clinical content follows retention rules.',
      actionLabel: 'Request deletion',
      destructive: true,
      onAction: _requestDelete,
    );
  }
}

class PauseScreen extends ConsumerStatefulWidget {
  const PauseScreen({super.key});

  @override
  ConsumerState<PauseScreen> createState() => _PauseScreenState();
}

class _PauseScreenState extends ConsumerState<PauseScreen> {
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final session = ref.read(authSessionProvider);
    if (session.isDemo) return;
    try {
      final res = await session.dio.get<dynamic>('/v1/privacy/pause');
      final data = (res.data as Map<String, dynamic>?)?['data'];
      if (mounted && data is Map<String, dynamic>) {
        setState(() => _paused = data['paused'] == true);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InfoScreen(
      title: 'Pause data processing',
      body: _paused
          ? 'Processing is currently paused and your account is read-only. '
                'Crisis numbers and grounding stay available. Resume when '
                'you are ready.'
          : 'Pausing makes your account read-only. Crisis numbers and grounding '
                'stay available. Crisis monitoring follows what you consented to.',
      actionLabel: _paused ? 'Resume processing' : 'Pause processing',
      onAction: () async {
        await _postRequest(
          context,
          ref,
          '/v1/privacy/pause',
          _paused ? 'Processing resumed.' : l10n.pauseRequested,
          body: <String, dynamic>{'paused': !_paused},
        );
        await _load();
      },
    );
  }
}

class MoodHistoryScreen extends ConsumerStatefulWidget {
  const MoodHistoryScreen({super.key});

  @override
  ConsumerState<MoodHistoryScreen> createState() => _MoodHistoryScreenState();
}

class _MoodHistoryScreenState extends ConsumerState<MoodHistoryScreen> {
  List<Map<String, dynamic>> _checkIns = <Map<String, dynamic>>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final session = ref.read(authSessionProvider);
    if (session.isDemo) {
      final local = ref.read(sessionStoreProvider).checkIns;
      if (mounted) {
        setState(() {
          _checkIns = <Map<String, dynamic>>[
            for (final at in local)
              <String, dynamic>{'createdAt': at.toIso8601String()},
          ];
          _loading = false;
        });
      }
      return;
    }
    try {
      final res = await session.dio.get<dynamic>(
        '/v1/check-ins',
        queryParameters: <String, dynamic>{'days': 30},
      );
      final data = (res.data as Map<String, dynamic>)['data'];
      final items = (data as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .toList();
      if (mounted) setState(() => _checkIns = items);
      await _writeCache(items);
    } catch (_) {
      final cached = await _readCache();
      if (mounted) setState(() => _checkIns = cached);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _writeCache(List<Map<String, dynamic>> items) async {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    try {
      await db.transaction(() async {
        await db.delete(db.moodHistoryCache).go();
        for (final item in items) {
          final created = DateTime.tryParse('${item['clientCreatedAt'] ?? ''}');
          final received =
              DateTime.tryParse(
                '${item['serverReceivedAt'] ?? item['createdAt'] ?? ''}',
              ) ??
              created;
          if (created == null || received == null) continue;
          final words = item['feelingWords'];
          await db
              .into(db.moodHistoryCache)
              .insert(
                MoodHistoryCacheCompanion.insert(
                  checkInId: '${item['id'] ?? item['clientId'] ?? ''}',
                  clientId: '${item['clientId'] ?? ''}',
                  mood: (item['mood'] as num?)?.toInt() ?? 0,
                  feelingWords: Value(
                    words is List ? jsonEncode(words) : '${words ?? '[]'}',
                  ),
                  bodySignal: Value(item['bodySignal'] as String?),
                  clientCreatedAt: created,
                  serverReceivedAt: received,
                ),
              );
        }
      });
    } catch (_) {
      // Cache is best-effort; the remote list already rendered.
    }
  }

  Future<List<Map<String, dynamic>>> _readCache() async {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return <Map<String, dynamic>>[];
    try {
      final rows = await db.select(db.moodHistoryCache).get();
      return <Map<String, dynamic>>[
        for (final row in rows)
          <String, dynamic>{'createdAt': row.clientCreatedAt.toIso8601String()},
      ];
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  @override
  Widget build(BuildContext context) {
    return _InfoScreen(
      title: '30-day mood',
      body: _loading
          ? 'Loading…'
          : _checkIns.isEmpty
          ? 'No data yet. Check in once and your own pattern appears here. No scores, no streak pressure.'
          : '${_checkIns.length} check-ins in the last 30 days.',
      actionLabel: 'Check in',
      onAction: () async {
        await showCheckInSheet(context);
        await _load();
      },
    );
  }
}

class TaskHistoryScreen extends ConsumerStatefulWidget {
  const TaskHistoryScreen({super.key});

  @override
  ConsumerState<TaskHistoryScreen> createState() => _TaskHistoryScreenState();
}

class _TaskHistoryScreenState extends ConsumerState<TaskHistoryScreen> {
  List<Map<String, dynamic>> _tasks = <Map<String, dynamic>>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ref
          .read(authSessionProvider)
          .dio
          .get<dynamic>('/v1/tasks/history');
      final data = (res.data as Map<String, dynamic>)['data'];
      if (mounted) {
        setState(() {
          _tasks = (data as List<dynamic>)
              .whereType<Map<String, dynamic>>()
              .toList();
        });
      }
    } catch (_) {
      if (mounted) setState(() => _tasks = <Map<String, dynamic>>[]);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final completed = _tasks
        .where((task) => task['completedAt'] != null)
        .length;
    return _InfoScreen(
      title: 'Task history',
      body: _loading
          ? 'Loading…'
          : _tasks.isEmpty
          ? 'No data yet. Tasks you finish will be listed here.'
          : '$completed completed of ${_tasks.length} recent tasks.',
      actionLabel: 'Go to today',
      onAction: () => context.go('/home'),
    );
  }
}

class ConnectionScreen extends ConsumerStatefulWidget {
  const ConnectionScreen({super.key});

  @override
  ConsumerState<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends ConsumerState<ConnectionScreen> {
  List<Map<String, dynamic>> _pending = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _active = <Map<String, dynamic>>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ref
          .read(authSessionProvider)
          .dio
          .get<dynamic>('/v1/patient/connections/pending');
      final data = (res.data as Map<String, dynamic>)['data'];
      if (mounted) {
        setState(() {
          _pending = (data as List<dynamic>)
              .whereType<Map<String, dynamic>>()
              .toList();
        });
      }
    } catch (_) {
      if (mounted) setState(() => _pending = <Map<String, dynamic>>[]);
    }
    try {
      final res = await ref
          .read(authSessionProvider)
          .dio
          .get<dynamic>('/v1/patient/connections');
      final data = (res.data as Map<String, dynamic>)['data'];
      if (mounted) {
        setState(() {
          _active = (data as List<dynamic>)
              .whereType<Map<String, dynamic>>()
              .toList();
        });
      }
    } catch (_) {
      if (mounted) setState(() => _active = <Map<String, dynamic>>[]);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstPending = _pending.isEmpty ? null : _pending.first;
    return _InfoScreen(
      title: 'Therapist connection',
      body: _loading
          ? 'Loading…'
          : _pending.isNotEmpty
          ? '${_pending.length} pending connection request(s). Only what you agreed to is shared after you confirm.'
          : _active.isNotEmpty
          ? 'You are connected to a therapist. Only the data types you agreed to are shared.'
          : 'No therapist connected. Connection needs a code from a therapist, and only the data types you agreed to are shared after you confirm.',
      actionLabel: firstPending == null
          ? 'Enter connection code'
          : 'Confirm connection',
      onAction: () async {
        if (firstPending == null) {
          context.go('/onboarding/therapist');
          return;
        }
        try {
          await ref
              .read(authSessionProvider)
              .dio
              .post<dynamic>(
                '/v1/patient/connections/${firstPending['id']}/confirm',
              );
          await _load();
        } catch (_) {}
      },
    );
  }
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class _InfoScreen extends StatelessWidget {
  const _InfoScreen({
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.destructive = false,
  });

  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(gutter),
          child: Reveal(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassSurface(
                  child: Text(body, style: const TextStyle(color: body_muted)),
                ),
                const SizedBox(height: 24),
                if (actionLabel != null && onAction != null)
                  destructive
                      ? OutlinePill(label: actionLabel!, onPressed: onAction)
                      : PrimaryPill(label: actionLabel!, onPressed: onAction),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

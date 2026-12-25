import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/desktop_shell.dart';
import '../../auth/session.dart';
import '../../config/build_mode.dart';
import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';
import '../../design/widgets/surfaces.dart';

/// Inline load failure with retry (therapist screens fetch in initState and
/// previously swallowed errors into empty states).
class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          OutlinePill(label: 'Try again', onPressed: onRetry),
        ],
      ),
    );
  }
}

class TherapistWelcomeScreen extends ConsumerWidget {
  const TherapistWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: const Text('For therapists')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'What this platform is and is not',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              const Text(
                'Solace supports patients between sessions. It is not an emergency service, and it does not replace your clinical judgment.',
              ),
              const SizedBox(height: 12),
              const Text(
                'You see nothing until a patient confirms the connection. You can only see the data types the patient agreed to share.',
                style: TextStyle(color: body_muted),
              ),
              const SizedBox(height: 12),
              const Text(
                'Before connecting you complete a short onboarding: licence details, the Data Sharing Agreement, crisis responsibilities, how the AI works, and the emergency-contact statement.',
                style: TextStyle(color: body_muted),
              ),
              const Spacer(),
              PrimaryPill(
                label: 'Continue',
                onPressed: () => context.push('/t/onboarding/account'),
              ),
              const SizedBox(height: 8),
              AccentLink(
                label: 'Sign out',
                onPressed: () async {
                  await ref.read(authSessionProvider).logout();
                  if (context.mounted) context.go('/login');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TherapistAccountScreen extends ConsumerStatefulWidget {
  const TherapistAccountScreen({super.key});

  @override
  ConsumerState<TherapistAccountScreen> createState() =>
      _TherapistAccountScreenState();
}

class _TherapistAccountScreenState
    extends ConsumerState<TherapistAccountScreen> {
  final _licence = TextEditingController();
  final _body = TextEditingController();
  final _country = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _licence.dispose();
    _body.dispose();
    _country.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final licence = _licence.text.trim();
    final body = _body.text.trim();
    final country = _country.text.trim();
    if (licence.isEmpty || body.isEmpty || country.isEmpty) {
      setState(() => _error = 'Please complete all fields.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final session = ref.read(authSessionProvider);
      if (!session.isDemo) {
        await session.dio.post<dynamic>(
          '/v1/therapist/onboarding',
          data: <String, dynamic>{
            'licenceNumber': licence,
            'professionalBody': body,
            'countryOfPractice': country,
          },
        );
      }
      if (!mounted) return;
      context.push('/t/onboarding/dsa');
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not save your details. Try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: const Text('Account and licence')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _licence,
                decoration: const InputDecoration(labelText: 'Licence number'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _body,
                decoration: const InputDecoration(
                  labelText: 'Professional body',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _country,
                decoration: const InputDecoration(
                  labelText: 'Country of practice',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your licence number is encrypted at rest and only used for verification.',
                style: TextStyle(color: body_muted),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: bot_clay)),
              ],
              const SizedBox(height: 24),
              PrimaryPill(
                label: _busy ? 'Saving…' : 'Continue',
                onPressed: _busy ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TherapistDsaScreen extends StatefulWidget {
  const TherapistDsaScreen({super.key});
  @override
  State<TherapistDsaScreen> createState() => _TherapistDsaScreenState();
}

class _TherapistDsaScreenState extends State<TherapistDsaScreen> {
  final _ctrl = ScrollController();
  bool _reachedEnd = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      if (_ctrl.position.pixels >= _ctrl.position.maxScrollExtent - 8) {
        if (!_reachedEnd) setState(() => _reachedEnd = true);
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: const Text('Data Sharing Agreement')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: _ctrl,
                padding: const EdgeInsets.all(gutter),
                children: const [
                  Text('Scroll to the end to accept.'),
                  SizedBox(height: 1200),
                  Text('End of agreement.'),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(gutter),
              child: PrimaryPill(
                label: 'Accept',
                onPressed: _reachedEnd
                    ? () => context.push('/t/onboarding/crisis')
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TherapistCrisisRespScreen extends StatefulWidget {
  const TherapistCrisisRespScreen({super.key});
  @override
  State<TherapistCrisisRespScreen> createState() =>
      _TherapistCrisisRespScreenState();
}

class _TherapistCrisisRespScreenState extends State<TherapistCrisisRespScreen> {
  bool _checked = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: const Text('Crisis responsibilities')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CheckboxListTile(
                value: _checked,
                onChanged: (v) => setState(() => _checked = v ?? false),
                title: const Text('I acknowledge the crisis responsibilities.'),
              ),
              const Spacer(),
              PrimaryPill(
                label: 'Continue',
                onPressed: _checked
                    ? () => context.push('/t/onboarding/ai')
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TherapistAiScreen extends StatelessWidget {
  const TherapistAiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: const Text('How the AI works')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'AI drafts are suggestions only. You know your patient. Clinical judgment is required before acting on any summary.',
              ),
              const SizedBox(height: 12),
              const Text(
                'The AI helps pick a daily task, explains why that task was chosen, and drafts a weekly summary from check-in and task metadata. It never diagnoses and never replaces your assessment.',
                style: TextStyle(color: body_muted),
              ),
              const SizedBox(height: 12),
              const Text(
                'Personal journal entries are never shared with you or sent to a summary. Only crisis-language checks run on them.',
                style: TextStyle(color: body_muted),
              ),
              const Spacer(),
              PrimaryPill(
                label: 'Continue',
                onPressed: () => context.push('/t/onboarding/contact'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TherapistContactScreen extends ConsumerStatefulWidget {
  const TherapistContactScreen({super.key});

  @override
  ConsumerState<TherapistContactScreen> createState() =>
      _TherapistContactScreenState();
}

class _TherapistContactScreenState
    extends ConsumerState<TherapistContactScreen> {
  bool _checked = false;
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final session = ref.read(authSessionProvider);
      if (!session.isDemo) {
        await session.dio.post<dynamic>(
          '/v1/therapist/acknowledgements',
          data: <String, dynamic>{
            'dsa': true,
            'crisisResponsibilities': true,
            'emergencyStatement': true,
          },
        );
      }
      if (!mounted) return;
      context.go('/t/pending');
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not save your acknowledgement. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: const Text('Emergency-contact statement')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'I understand that if a patient triggers an urgent crisis alert, I am responsible for reviewing it and following my professional emergency protocol. Solace does not contact emergency services for me.',
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                value: _checked,
                onChanged: (v) => setState(() => _checked = v ?? false),
                title: const Text(
                  'I acknowledge the emergency-contact statement.',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: bot_clay)),
              ],
              const Spacer(),
              PrimaryPill(
                label: _busy ? 'Saving…' : 'Finish onboarding',
                onPressed: _checked && !_busy ? _submit : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TherapistPendingScreen extends ConsumerStatefulWidget {
  const TherapistPendingScreen({super.key});

  @override
  ConsumerState<TherapistPendingScreen> createState() =>
      _TherapistPendingScreenState();
}

class _TherapistPendingScreenState
    extends ConsumerState<TherapistPendingScreen> {
  String _status = 'pending';
  String? _code;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final session = ref.read(authSessionProvider);
    if (session.isDemo) {
      if (mounted) {
        setState(() {
          _status = 'pending';
          _code = 'DEMO-THER-APIS-T001';
          _loading = false;
        });
      }
      return;
    }
    try {
      final res = await session.dio.get<dynamic>('/v1/therapist/profile');
      final data = (res.data as Map<String, dynamic>)['data'];
      if (data is Map<String, dynamic> && mounted) {
        setState(() {
          _status = data['verificationStatus'] as String? ?? 'pending';
          _code = data['connectionCode'] as String?;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: const Text('Verification')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(gutter),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _status == 'verified' || _status == 'expired_grace'
                          ? 'Your licence is verified.'
                          : 'Your licence is being verified. This usually takes one working day.',
                    ),
                    if (_code != null) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Your connection code. Share it with a patient so they can connect with you.',
                        style: TextStyle(color: body_muted),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        _code!,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                    const Spacer(),
                    PrimaryPill(
                      label: 'I have an invite',
                      onPressed: () => context.push('/t/invites/accept'),
                    ),
                    const SizedBox(height: 8),
                    OutlinePill(label: 'Refresh status', onPressed: _load),
                  ],
                ),
        ),
      ),
    );
  }
}

class TherapistInviteAcceptScreen extends ConsumerStatefulWidget {
  const TherapistInviteAcceptScreen({super.key});

  @override
  ConsumerState<TherapistInviteAcceptScreen> createState() =>
      _TherapistInviteAcceptScreenState();
}

class _TherapistInviteAcceptScreenState
    extends ConsumerState<TherapistInviteAcceptScreen> {
  final _token = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  Future<void> _accept() async {
    final token = _token.text.trim();
    if (token.isEmpty) {
      setState(() => _error = 'Enter the invite code from your patient.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final session = ref.read(authSessionProvider);
      if (!session.isDemo) {
        await session.dio.post<dynamic>(
          '/v1/therapist/invites/accept',
          data: <String, dynamic>{'token': token},
        );
      }
      if (!mounted) return;
      context.go('/t/patients');
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'That invite could not be accepted. Check the code and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: const Text('Accept invite')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Enter the invite code your patient shared with you.'),
              const SizedBox(height: 8),
              const Text(
                'No patient data is shown until the patient confirms the connection.',
                style: TextStyle(color: body_muted),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _token,
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'Invite code'),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: bot_clay)),
              ],
              const Spacer(),
              PrimaryPill(
                label: _busy ? 'Accepting…' : 'Accept invite',
                onPressed: _busy ? null : _accept,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TherapistPatientListScreen extends ConsumerStatefulWidget {
  const TherapistPatientListScreen({super.key});

  @override
  ConsumerState<TherapistPatientListScreen> createState() =>
      _TherapistPatientListScreenState();
}

class _TherapistPatientListScreenState
    extends ConsumerState<TherapistPatientListScreen> {
  List<Map<String, dynamic>> _patients = <Map<String, dynamic>>[];
  Map<String, int> _alertCounts = <String, int>{};
  bool _loading = true;
  bool _error = false;

  static const _groupOrder = <String>[
    'needsAttention',
    'checkInWhenYouCan',
    'progressingWell',
    'noRecentActivity',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = false;
      });
    }
    final session = ref.read(authSessionProvider);
    if (session.isDemo) {
      if (mounted) {
        setState(() {
          _patients = <Map<String, dynamic>>[
            <String, dynamic>{
              'displayName': 'Demo patient',
              'patientId': 'demo-patient',
              'groupKey': 'needsAttention',
              'group': 'Needs Attention',
              'lastCheckInAt': 'Today',
            },
          ];
          _alertCounts = <String, int>{'demo-patient': 1};
          _loading = false;
        });
      }
      return;
    }
    const groupLabels = <String, String>{
      'needsAttention': 'Needs attention',
      'checkInWhenYouCan': 'Check in when you can',
      'progressingWell': 'Progressing well',
      'noRecentActivity': 'No recent activity',
    };
    try {
      final res = await session.dio.get<dynamic>('/v1/therapist/patients');
      final data = (res.data as Map<String, dynamic>)['data'];
      final patients = <Map<String, dynamic>>[];
      if (data is Map<String, dynamic>) {
        for (final entry in groupLabels.entries) {
          final group = data[entry.key];
          if (group is! List<dynamic>) continue;
          for (final item in group.whereType<Map<String, dynamic>>()) {
            patients.add(<String, dynamic>{
              ...item,
              'groupKey': entry.key,
              'group': entry.value,
            });
          }
        }
      }
      if (mounted) setState(() => _patients = patients);
    } catch (_) {
      if (mounted) {
        setState(() {
          _patients = <Map<String, dynamic>>[];
          _error = true;
        });
      }
    }
    try {
      final res = await session.dio.get<dynamic>('/v1/therapist/alerts');
      final data = (res.data as Map<String, dynamic>)['data'];
      final counts = <String, int>{};
      if (data is List<dynamic>) {
        for (final a in data.whereType<Map<String, dynamic>>()) {
          final state = a['state'] as String?;
          if (state == 'resolved' || state == 'closed') continue;
          final pid = (a['userId'] ?? a['patientId']) as String?;
          if (pid != null) counts[pid] = (counts[pid] ?? 0) + 1;
        }
      }
      if (mounted) setState(() => _alertCounts = counts);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(
        title: const Text('Patients'),
        actions: [
          if (demoUiAllowed)
            IconButton(
              tooltip: 'Switch to patient',
              onPressed: () {
                ref.read(authSessionProvider).enterDemo();
                context.go('/home');
              },
              icon: const Icon(Icons.person_outline),
            ),
          IconButton(
            tooltip: 'Therapist settings',
            onPressed: () => context.push('/t/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error
            ? Center(
                child: _LoadError(
                  message: "Couldn't load your patients. Check your connection and try again.",
                  onRetry: _load,
                ),
              )
            : _patients.isEmpty
            ? const Center(child: Text('No patients yet'))
            : ListView(
                children: [
                  for (final groupKey in _groupOrder)
                    if (_patients.any((p) => p['groupKey'] == groupKey)) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                        child: Text(
                          _patients.firstWhere(
                                (p) => p['groupKey'] == groupKey,
                              )['group']
                              as String,
                          style: const TextStyle(
                            color: body_muted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      for (final patient in _patients.where(
                        (p) => p['groupKey'] == groupKey,
                      ))
                        ListTile(
                          title: Text(
                            patient['displayName'] as String? ?? 'Patient',
                          ),
                          subtitle: Text(
                            '${patient['lastCheckInAt'] ?? 'No recent activity'}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if ((_alertCounts[patient['patientId'] ??
                                          patient['id']] ??
                                      0) >
                                  0)
                                Badge(
                                  backgroundColor: bot_clay,
                                  label: Text(
                                    '${_alertCounts[patient['patientId'] ?? patient['id']]}',
                                    style: const TextStyle(color: on_media),
                                  ),
                                ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                          onTap: () {
                            final patientId =
                                patient['patientId'] as String? ??
                                patient['id'] as String;
                            context.push('/t/patients/$patientId');
                          },
                        ),
                    ],
                ],
              ),
      ),
    );
  }
}

class TherapistPatientDetailScreen extends ConsumerStatefulWidget {
  const TherapistPatientDetailScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<TherapistPatientDetailScreen> createState() =>
      _TherapistPatientDetailScreenState();
}

class _TherapistPatientDetailScreenState
    extends ConsumerState<TherapistPatientDetailScreen> {
  Map<String, dynamic>? _detail;
  bool _detailError = false;
  String? _alertId;
  String? _summaryBody;
  String? _summaryDisclaimer;
  bool _summaryLoading = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final session = ref.read(authSessionProvider);
    if (session.isDemo) {
      if (mounted) {
        setState(() {
          _detail = <String, dynamic>{
            'displayName': 'Demo patient',
            'connectedSince': '2026-11-01',
            'taskCompletionRate': 0.5,
            'moodSeries': <dynamic>[5, 6, 5],
          };
          _alertId = 'demo-alert';
          _summaryBody = 'Average mood check-in was steady across 3 check-in(s). 2 of 4 assigned task(s) were completed. No open alert is recorded.';
          _summaryDisclaimer = 'AI drafts are suggestions only. You know your patient. Clinical judgment is required before acting on this summary.';
          _summaryLoading = false;
          _loading = false;
        });
      }
      return;
    }
    try {
      final res = await session.dio.get<dynamic>(
        '/v1/therapist/patients/${widget.id}',
      );
      final data = (res.data as Map<String, dynamic>)['data'];
      if (mounted) {
        setState(
          () =>
              _detail = (data as Map<String, dynamic>).cast<String, dynamic>(),
        );
      }
    } catch (_) {
      if (mounted) setState(() => _detailError = true);
    }
    try {
      final res = await session.dio.get<dynamic>('/v1/therapist/alerts');
      final data = (res.data as Map<String, dynamic>)['data'];
      final alerts = (data as List<dynamic>).whereType<Map<String, dynamic>>();
      final matching = alerts.where(
        (alert) => (alert['userId'] ?? alert['patientId']) == widget.id,
      );
      if (mounted && matching.isNotEmpty) {
        setState(() => _alertId = matching.first['id'] as String?);
      }
    } catch (_) {}
    try {
      final res = await session.dio.get<dynamic>(
        '/v1/therapist/patients/${widget.id}/summary',
      );
      final data = (res.data as Map<String, dynamic>)['data'];
      if (data is Map<String, dynamic> && mounted) {
        setState(() {
          _summaryBody = data['body'] as String?;
          _summaryDisclaimer = data['disclaimer'] as String?;
          _summaryLoading = false;
        });
      } else if (mounted) {
        setState(() => _summaryLoading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _summaryLoading = false);
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(
        title: Text(detail?['displayName'] as String? ?? 'Patient'),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(gutter),
                children: [
                  if (detail != null) ...[
                    Text('Connected since ${detail['connectedSince'] ?? '—'}'),
                    const SizedBox(height: 12),
                    Text(
                      'Tasks completed: ${(((detail['taskCompletionRate'] as num?) ?? 0) * 100).round()}%',
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Mood check-ins: ${((detail['moodSeries'] as List<dynamic>?) ?? <dynamic>[]).length}',
                    ),
                    const SizedBox(height: 8),
                    _MoodSparkline(series: detail['moodSeries']),
                    if (detail['journalSentiment'] != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Journal sentiment: ${detail['journalSentiment']}',
                        style: const TextStyle(color: body_muted),
                      ),
                    ],
                    const SizedBox(height: 24),
                    const Text(
                      'Weekly summary',
                      style: TextStyle(color: body_muted),
                    ),
                    const SizedBox(height: 8),
                    if (_summaryLoading)
                      const LinearProgressIndicator()
                    else if (_summaryBody != null)
                      GlassSurface(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'AI draft',
                              style: Theme.of(context).textTheme.labelSmall!,
                            ),
                            const SizedBox(height: 4),
                            Text(_summaryBody!),
                            if (_summaryDisclaimer != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                _summaryDisclaimer!,
                                style: Theme.of(context).textTheme.labelSmall!,
                              ),
                            ],
                          ],
                        ),
                      )
                    else
                      const Text(
                        'No summary available yet.',
                        style: TextStyle(color: body_muted),
                      ),
                  ] else if (_detailError)
                    _LoadError(
                      message: "Couldn't load this patient. Check your connection and try again.",
                      onRetry: _load,
                    )
                  else
                    const Text('No patient data available.'),
                  if (_alertId != null) ...[
                    const SizedBox(height: 24),
                    PrimaryPill(
                      label: 'Open alert',
                      icon: Icons.notifications_active_outlined,
                      onPressed: () => context.push('/t/alerts/$_alertId'),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

/// Last-14 check-ins sparkline. Real API items are `{date, mood}` maps;
/// demo data is raw numbers. Mood scale is 1–5.
class _MoodSparkline extends StatelessWidget {
  const _MoodSparkline({required this.series});

  final Object? series;

  @override
  Widget build(BuildContext context) {
    final values = ((series as List<dynamic>?) ?? <dynamic>[])
        .map(
          (e) => e is num
              ? e.toDouble()
              : e is Map
              ? ((e['mood'] ?? e['value']) as num?)?.toDouble()
              : null,
        )
        .whereType<double>()
        .toList();
    if (values.isEmpty) return const SizedBox.shrink();
    final recent = values.length > 14
        ? values.sublist(values.length - 14)
        : values;
    return SizedBox(
      height: 56,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final v in recent)
            Expanded(
              child: Container(
                height: 56 * (v / 5).clamp(0.12, 1.0),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: bot_sage,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class TherapistAlertScreen extends ConsumerStatefulWidget {
  const TherapistAlertScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<TherapistAlertScreen> createState() =>
      _TherapistAlertScreenState();
}

class _TherapistAlertScreenState extends ConsumerState<TherapistAlertScreen> {
  final _checked = <String>{};
  Map<String, dynamic>? _alert;
  bool _resolved = false;
  bool _loadError = false;
  bool _acknowledged = false;
  DateTime? _undoDeadline;
  Timer? _undoTimer;

  @override
  void dispose() {
    _undoTimer?.cancel();
    super.dispose();
  }

  void _startUndoClock(DateTime deadline) {
    _undoDeadline = deadline;
    _undoTimer?.cancel();
    _undoTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      if (DateTime.now().isAfter(deadline)) _undoTimer?.cancel();
    });
  }

  bool get _undoActive =>
      _acknowledged &&
      !_resolved &&
      _undoDeadline != null &&
      DateTime.now().isBefore(_undoDeadline!);

  static const _steps = <(String, String)>[
    ('patientContacted', 'I spoke with the patient'),
    ('safetyAssessed', 'Patient confirmed they are currently safe'),
    ('planAgreed', 'Follow-up plan is in place'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (ref.read(authSessionProvider).isDemo) {
      if (mounted) {
        setState(
          () => _alert = <String, dynamic>{
            'elapsedSeconds': 120,
            'state': 'acknowledged',
            'tier': 'urgent',
          },
        );
      }
      return;
    }
    try {
      final res = await ref
          .read(authSessionProvider)
          .dio
          .get<dynamic>('/v1/therapist/alerts/${widget.id}');
      final data = (res.data as Map<String, dynamic>)['data'];
      if (mounted) {
        setState(() {
          _alert = (data as Map<String, dynamic>).cast<String, dynamic>();
          final checklist = _alert!['checklist'];
          if (checklist is Map<String, dynamic>) {
            _checked.addAll(
              checklist.entries.where((e) => e.value == true).map((e) => e.key),
            );
          }
          _resolved =
              _alert!['state'] == 'resolved' || _alert!['state'] == 'closed';
          _acknowledged = _alert!['state'] == 'acknowledged';
          final dl = _alert!['undoDeadline'] as String?;
          if (_acknowledged && dl != null) {
            final parsed = DateTime.tryParse(dl);
            if (parsed != null) _startUndoClock(parsed);
          }
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadError = true);
    }
  }

  Future<void> _acknowledge() async {
    if (ref.read(authSessionProvider).isDemo) {
      setState(() => _acknowledged = true);
      _startUndoClock(DateTime.now().add(const Duration(seconds: 60)));
      return;
    }
    try {
      final res = await ref
          .read(authSessionProvider)
          .dio
          .post<dynamic>('/v1/therapist/alerts/${widget.id}/review');
      final data = (res.data as Map<String, dynamic>?)?['data'];
      final dl = data is Map<String, dynamic>
          ? data['undoDeadline'] as String?
          : null;
      final deadline =
          DateTime.tryParse(dl ?? '') ??
          DateTime.now().add(const Duration(seconds: 60));
      if (mounted) {
        setState(() {
          _acknowledged = true;
          _alert = {...?_alert, 'state': 'acknowledged'};
        });
        _startUndoClock(deadline);
      }
    } catch (_) {}
  }

  Future<void> _undo() async {
    if (ref.read(authSessionProvider).isDemo) {
      setState(() => _acknowledged = false);
      _undoTimer?.cancel();
      return;
    }
    try {
      await ref
          .read(authSessionProvider)
          .dio
          .post<dynamic>('/v1/therapist/alerts/${widget.id}/review/undo');
      if (mounted) {
        setState(() {
          _acknowledged = false;
          _alert = {...?_alert, 'state': 'delivered'};
        });
        _undoTimer?.cancel();
      }
    } catch (_) {}
  }

  Future<void> _resolve() async {
    if (ref.read(authSessionProvider).isDemo) {
      if (mounted) setState(() => _resolved = true);
      return;
    }
    try {
      final session = ref.read(authSessionProvider);
      // Review first; then resolve. Both are server-checked.
      await session.dio.post<dynamic>(
        '/v1/therapist/alerts/${widget.id}/review',
      );
      await session.dio.post<dynamic>(
        '/v1/therapist/alerts/${widget.id}/resolve',
        data: <String, dynamic>{
          'checklist': <String, bool>{
            for (final (key, _) in _steps) key: _checked.contains(key),
          },
        },
      );
      if (mounted) setState(() => _resolved = true);
    } catch (_) {}
  }

  String get _tierLabel => switch (_alert?['tier'] as String?) {
    'tier3' || 'urgent' => 'Urgent alert',
    'tier2' => 'Needs attention',
    'tier1' => 'Check-in alert',
    final t? => t,
    null => 'Alert',
  };

  String get _stateLabel => switch (_alert?['state'] as String?) {
    'detected' || 'dispatched' => 'Sent to you',
    'delivered' => 'Delivered',
    'acknowledged' => 'Acknowledged',
    'patient_contacted' => 'Patient contacted',
    'resolved' => 'Resolved',
    'closed' => 'Closed',
    final s? => s,
    null => 'Loading…',
  };

  String get _elapsedLabel {
    final secs = (_alert?['elapsedSeconds'] as num?)?.toInt() ?? 0;
    final m = secs ~/ 60;
    final s = secs % 60;
    return m > 0 ? '$m:${s.toString().padLeft(2, '0')}' : '${s}s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: Text(_tierLabel)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Open for $_elapsedLabel · $_stateLabel',
                style: const TextStyle(color: body_muted),
              ),
              const SizedBox(height: 12),
              Text(
                'This does not replace clinical judgment.',
                style: Theme.of(context).textTheme.labelSmall!,
              ),
              const SizedBox(height: 16),
              for (final (key, label) in _steps)
                CheckboxListTile(
                  value: _checked.contains(key),
                  onChanged: _resolved
                      ? null
                      : (v) => setState(() {
                          if (v ?? false) {
                            _checked.add(key);
                          } else {
                            _checked.remove(key);
                          }
                        }),
                  title: Text(label),
                ),
              if (_loadError && _alert == null) ...[
                const SizedBox(height: 16),
                _LoadError(
                  message: "Couldn't load this alert. Check your connection and try again.",
                  onRetry: _load,
                ),
              ],
              if (!_resolved && !_acknowledged) ...[
                const SizedBox(height: 16),
                OutlinePill(
                  label: 'Acknowledge alert',
                  onPressed: _acknowledge,
                ),
              ],
              if (_undoActive) ...[
                const SizedBox(height: 12),
                OutlinePill(
                  label:
                      'Undo acknowledgement '
                      '(${_undoDeadline!.difference(DateTime.now()).inSeconds}s)',
                  onPressed: _undo,
                ),
              ],
              const Spacer(),
              PrimaryPill(
                label: _resolved ? 'Resolved' : 'Resolve',
                onPressed:
                    _steps.every((step) => _checked.contains(step.$1)) &&
                        !_resolved
                    ? _resolve
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TherapistSettingsScreen extends ConsumerStatefulWidget {
  const TherapistSettingsScreen({super.key});

  @override
  ConsumerState<TherapistSettingsScreen> createState() =>
      _TherapistSettingsScreenState();
}

class _TherapistSettingsScreenState
    extends ConsumerState<TherapistSettingsScreen> {
  Map<String, dynamic>? _profile;
  bool _error = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = false;
      });
    }
    final session = ref.read(authSessionProvider);
    if (session.isDemo) {
      if (mounted) {
        setState(() {
          _profile = <String, dynamic>{
            'verificationStatus': 'verified',
            'connectionCode': 'DE00-C0DE-0000-0001',
          };
          _loading = false;
        });
      }
      return;
    }
    try {
      final res = await session.dio.get<dynamic>('/v1/therapist/profile');
      final data = (res.data as Map<String, dynamic>)['data'];
      if (mounted) {
        setState(() {
          _profile = (data as Map<String, dynamic>).cast<String, dynamic>();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = true;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: const Text('Therapist settings')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error
            ? Center(
                child: _LoadError(
                  message: "Couldn't load your profile. Check your connection and try again.",
                  onRetry: _load,
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(gutter),
                children: [
                  const ListTile(
                    title: Text('Crisis notifications'),
                    subtitle: Text('Always on (locked)'),
                    trailing: Icon(Icons.lock),
                  ),
                  ListTile(
                    title: const Text('Verification'),
                    subtitle: Text(
                      (_profile?['verificationStatus'] as String?) ?? '—',
                    ),
                  ),
                  ListTile(
                    title: const Text('Connection code'),
                    subtitle: Text(
                      (_profile?['connectionCode'] as String?) ?? 'Unavailable',
                    ),
                  ),
                  const ListTile(
                    title: Text('MFA'),
                    subtitle: Text('Strongly encouraged'),
                  ),
                ],
              ),
      ),
    );
  }
}

class ReauthScreen extends ConsumerStatefulWidget {
  const ReauthScreen({super.key});

  @override
  ConsumerState<ReauthScreen> createState() => _ReauthScreenState();
}

class _ReauthScreenState extends ConsumerState<ReauthScreen> {
  final _password = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final session = ref.read(authSessionProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    bool ok;
    if (session.isDemo) {
      ok = _password.text.isNotEmpty;
    } else if (session.email == null) {
      ok = false;
    } else {
      ok = await session.login(session.email!, _password.text);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = ok ? null : 'Incorrect password. Try again.';
    });
    if (ok) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      body: SafeArea(
        child: DesktopMeasure(
          maxWidth: 480,
          child: Padding(
            padding: const EdgeInsets.all(gutter),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Re-authenticate to continue',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                  onSubmitted: (_) => _submit(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: bot_clay)),
                ],
                const SizedBox(height: 16),
                PrimaryPill(
                  label: _busy ? 'Checking…' : 'Continue',
                  onPressed: _busy ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

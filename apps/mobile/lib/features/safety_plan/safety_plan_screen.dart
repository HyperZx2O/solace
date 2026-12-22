import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../auth/session.dart';
import '../../data/local/database.dart';
import '../../data/session_store.dart';
import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';
import '../../l10n/app_localizations.dart';
import '../../sync/queue_item.dart';
import '../../sync/sync_runtime.dart';

/// Safety plan view/edit. Offline: read-only.
class SafetyPlanScreen extends ConsumerStatefulWidget {
  const SafetyPlanScreen({super.key, this.readOnly = false});

  final bool readOnly;

  @override
  ConsumerState<SafetyPlanScreen> createState() => _SafetyPlanScreenState();
}

class _SafetyPlanScreenState extends ConsumerState<SafetyPlanScreen> {
  final _fields = List<TextEditingController>.generate(
    5,
    (_) => TextEditingController(),
  );
  bool _shared = false;
  bool _dirty = false;
  List<String> _initial = const [];
  bool _initialShared = false;

  @override
  void initState() {
    super.initState();
    for (final c in _fields) {
      c.addListener(_onFieldChanged);
    }
    _load();
  }

  void _onFieldChanged() {
    if (!mounted) return;
    var dirty = _shared != _initialShared;
    for (var i = 0; i < _fields.length && !dirty; i++) {
      dirty = i >= _initial.length || _fields[i].text != _initial[i];
    }
    if (dirty != _dirty) setState(() => _dirty = dirty);
  }

  void _captureInitial() {
    _initial = [for (final c in _fields) c.text];
    _initialShared = _shared;
    _dirty = false;
  }

  Future<void> _loadFromCache() async {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    final cached = await db.select(db.safetyPlanCache).get();
    if (cached.isEmpty || !mounted) return;
    final plan = cached.first;
    _fields[0].text = plan.field1 ?? '';
    _fields[1].text = plan.field2 ?? '';
    _fields[2].text = plan.field3 ?? '';
    _fields[3].text = plan.field4 ?? '';
    _fields[4].text = plan.field5 ?? '';
    if (mounted) setState(() => _shared = plan.sharedWithTherapist);
    _captureInitial();
  }

  Future<void> _load() async {
    if (ref.read(authSessionProvider).isDemo) {
      final plan = ref.read(sessionStoreProvider).plan;
      for (var i = 0; i < _fields.length; i++) {
        _fields[i].text = plan.fields[i];
      }
      _shared = plan.shared;
      _captureInitial();
      return;
    }
    if (widget.readOnly) {
      await _loadFromCache();
      return;
    }
    try {
      final res = await ref
          .read(authSessionProvider)
          .dio
          .get<dynamic>('/v1/safety-plan');
      final data =
          (res.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
      if (!mounted) return;
      for (var i = 0; i < _fields.length; i++) {
        _fields[i].text = (data['field${i + 1}'] as String?) ?? '';
      }
      setState(() => _shared = data['sharedWithTherapist'] as bool? ?? false);
      _captureInitial();
    } catch (_) {
      // Offline read-only uses the encrypted cache. Never invent values.
      await _loadFromCache();
    }
  }

  @override
  void dispose() {
    for (final c in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _writeCache(Map<String, String> fields) async {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    final now = DateTime.now();
    await db
        .into(db.safetyPlanCache)
        .insertOnConflictUpdate(
          SafetyPlanCacheCompanion.insert(
            id: const Value(1),
            field1: Value(fields['field1']),
            field2: Value(fields['field2']),
            field3: Value(fields['field3']),
            field4: Value(fields['field4']),
            field5: Value(fields['field5']),
            sharedWithTherapist: Value(_shared),
            updatedAt: now,
            fetchedAt: now,
          ),
        );
  }

  void _finish(String message) {
    if (!mounted) return;
    setState(_captureInitial);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  Future<void> _save() async {
    final fields = <String, String>{
      for (var i = 0; i < _fields.length; i++)
        'field${i + 1}': _fields[i].text.trim(),
    };
    final session = ref.read(authSessionProvider);
    if (session.isDemo) {
      ref
          .read(sessionStoreProvider.notifier)
          .saveSafetyPlan(
            SafetyPlan(
              field1: fields['field1'] ?? '',
              field2: fields['field2'] ?? '',
              field3: fields['field3'] ?? '',
              field4: fields['field4'] ?? '',
              field5: fields['field5'] ?? '',
              shared: _shared,
            ),
          );
      _finish('Saved on this device.');
      return;
    }
    try {
      await session.dio.put<dynamic>('/v1/safety-plan', data: fields);
      await session.dio.put<dynamic>(
        '/v1/safety-plan/sharing',
        data: <String, dynamic>{'sharedWithTherapist': _shared},
      );
      await _writeCache(fields);
      _finish('Saved securely.');
    } catch (_) {
      await _writeCache(fields);
      final runtime = ref.read(syncRuntimeProvider);
      if (runtime != null) {
        unawaited(
          runtime.enqueue(
            QueueItem(
              clientId: newClientId(),
              kind: 'safety_plan',
              payload: queuePayload(<String, dynamic>{
                'fields': fields,
                'sharedWithTherapist': _shared,
              }),
              clientCreatedAt: DateTime.now().toUtc(),
            ),
          ),
        );
      }
      _finish('Saved on this device. Will sync when possible.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: widget.readOnly || !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || !mounted) return;
        final nav = Navigator.of(context);
        final leave = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text('Your safety plan edits were not saved.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Keep editing'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Discard'),
              ),
            ],
          ),
        );
        if (leave == true && mounted) {
          setState(() => _dirty = false);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) nav.pop();
          });
        }
      },
      child: Scaffold(
        backgroundColor: hero_base,
        appBar: AppBar(title: Text(l10n.crisisSafetyPlanTitle)),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(gutter, gutter, gutter, 24),
            children: [
              Text(
                'Stored encrypted. Only fields 1, 2, 3 and 5 can be shared; field 4 stays private.',
                style: Theme.of(context).textTheme.labelSmall!,
              ),
              const SizedBox(height: 12),
              if (widget.readOnly)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Read-only while offline.',
                    style: TextStyle(color: body_muted),
                  ),
                ),
              for (var i = 0; i < _fields.length; i++) ...[
                TextField(
                  controller: _fields[i],
                  readOnly: widget.readOnly,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: safetyPlanLabels[i],
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SwitchListTile(
                value: _shared,
                onChanged: widget.readOnly
                    ? null
                    : (v) {
                        setState(() => _shared = v);
                        _onFieldChanged();
                      },
                title: const Text('Share with therapist'),
                subtitle: Text(
                  'Your private note is never shared.',
                  style: Theme.of(context).textTheme.labelSmall!,
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: widget.readOnly
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(gutter, 8, gutter, gutter),
                  child: PrimaryPill(label: 'Save', onPressed: _save),
                ),
              ),
      ),
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../design/tokens.g.dart';
import '../design/widgets/buttons.dart';
import '../config/env.dart';
import 'update_check.dart';

/// Opt-in update notice. Setting `UPDATE_MANIFEST_URL` enables checking a
/// static version manifest at launch. No user or health data is sent.
class UpdateNotice extends StatefulWidget {
  const UpdateNotice({super.key, required this.env});

  final Env env;

  @override
  State<UpdateNotice> createState() => _UpdateNoticeState();
}

class _UpdateNoticeState extends State<UpdateNotice> {
  UpdateInfo? _info;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    // The verified-download flow installs APKs. Desktop updates need a
    // platform-specific manifest and installer flow.
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final info = await checkForUpdate(
      updateManifestUrl: widget.env.updateManifestUrl,
      currentVersion: widget.env.appVersion,
    );
    if (mounted && info != null) setState(() => _info = info);
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    if (_dismissed || info == null) return const SizedBox.shrink();
    return MaterialBanner(
      backgroundColor: hero_base,
      content: Text('Update available: ${info.version}'),
      actions: <Widget>[
        TextButton(
          onPressed: () => setState(() => _dismissed = true),
          child: const Text('Later'),
        ),
        PrimaryPill(
          label: 'Download',
          onPressed: () async {
            // The downloaded artifact is offered only after SHA-256 matches.
            // Installation itself remains an explicit Android user action.
            final verified = await downloadVerifiedUpdate(info);
            if (verified == null) return;
            await launchUrl(verified.uri, mode: LaunchMode.externalApplication);
          },
        ),
      ],
    );
  }
}

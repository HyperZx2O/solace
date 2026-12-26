import 'package:flutter/foundation.dart';

import 'env.dart';

/// Demo affordances are compiled out of release builds — unless the build
/// explicitly opted into demo mode with `--dart-define=DEMO_MODE=true`
/// (showcase builds), in which case the demo seams must stay reachable
/// (role switch, demo login) exactly like in debug. Tests run in debug,
/// so they still exercise the demo seams.
bool get demoUiAllowed =>
    kDebugMode || kProfileMode || Env.fromDefines().demoMode;

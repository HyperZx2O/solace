import 'package:flutter/foundation.dart';

/// Demo affordances are compiled out of release builds. Tests run in debug,
/// so they still exercise the demo seams.
bool get demoUiAllowed => kDebugMode || kProfileMode;

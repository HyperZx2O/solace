# Solace — Android app (Flutter)

Trauma-recovery companion app. Patient + therapist roles, one binary. Android MVP — APK releases on GitHub Releases (Phase 15).

Read `docs/TECHNICAL.md` (phases + ADRs), `docs/requirements.md`, `docs/architecture.md` and `docs/copy.md` before touching code. The spec is `docs/PRODUCT.md`; where it and any plan disagree, the spec wins until an Open Decision resolves it.

## Prerequisites

- **Flutter 3.47 stable** (pinned; machine verified: 3.47.7 at `C:\src\flutter`)
- **Java 17 minimum** (machine: Temurin 21)
- Android SDK **platform 36** + **build-tools 36.0.0**, **NDK 28.2.13676358**
- Gradle 9.3.1 / AGP 9.1.0 / Kotlin 2.4.0 (pinned in `android/`)
- minSdk 24 — targetSdk/compileSdk 36 (pinned in `android/app/build.gradle.kts`)

## Configuration (`--dart-define`)

No secrets belong in the app; these are non-secret values only (Global rule 4).

| Define | Required | Notes |
|---|---|---|
| `API_BASE_URL` | yes | Backend base URL. Debug builds fail fast without it |
| `DEMO_MODE` | no (default `true`) | Boots straight into a local demo patient. Set `false` for real auth |
| `APP_ENV` | no (default `dev`) | `dev` / `staging` / `prod` |
| `APP_VERSION` | no (default from pubspec) | Settings display + device registration |
| `UPDATE_MANIFEST_URL` | no | FD-8 update notice; unset disables it. Manifest JSON needs `version`, `url`, `sha256`. |
| `RESOURCES_VERIFIED_AT` | no | Bundled crisis-resource verification date |
| `GOOGLE_OAUTH_ENABLED` | no (default `false`) | Shows Google buttons only when server and app are configured |

Example run:

```
flutter run \
  --dart-define=API_BASE_URL=https://staging.example.org \
  --dart-define=APP_ENV=staging
```

Missing `API_BASE_URL` in a debug build stops startup with a clear message by design.

## Demo preview

The app ships as a fully navigable placeholder — no backend calls, no invented metrics or testimonials. `DEMO_MODE` defaults to `true`, so a fresh install boots directly into the local demo patient space at `/home`; nothing patient-facing is behind an auth gate.

- Demo account: `demo@Solace.app` / `Solace` (accepted offline when demo mode is on).
- Settings has a reversible patient ↔ therapist switch, plus **Sign out of demo** which returns to the offline floor.
- Crisis numbers, grounding content and the companion creature are real assets, never placeholders.

Motion is part of the demo build: page transitions, staggered reveals, press/hover feedback, a botanical backdrop, a breathing orb and a living companion. All animation is transform/opacity only and falls back under reduced motion.

End-to-end smoke test (Maestro, Android):

```
cd apps/mobile
maestro test .maestro/smoke.yaml --device emulator-5554
```

The flow covers home, check-in sheet, grounding, task + help sheet, safety plan, all four shell tabs, and the demo role switch through therapist detail and alert.

## Build, run, test

```
flutter pub get
flutter gen-l10n            # after editing lib/l10n/*.arb (generate: true automates on build)
flutter analyze             # zero warnings is the gate
dart format --set-exit-if-changed .
flutter test
flutter build apk --debug   # 311s on this machine, last measured
```

Emulator for device checks: AVD `Solace_api36`.

## Windows build

Requires a Windows host with Visual Studio 2022 C++ build tools, including the
C++ ATL component (`Microsoft.VisualStudio.Component.VC.ATL`, needed by
`flutter_local_notifications_windows`), and OpenSSL (SQLCipher Windows build
prerequisite, e.g. `choco install openssl` or `winget install
ShiningLight.OpenSSL.Dev`).
Everything stays local; the all-in-one local script is
`tools/build-windows.ps1 -ApiBaseUrl https://...` (builds, zips, checksums
into `apps/mobile/build/windows-local/`). Flutter is found on PATH, via
`FLUTTER_ROOT`, or in common install folders. `-Debug` without `-ApiBaseUrl`
builds offline demo mode (`APP_ENV=dev`, `DEMO_MODE=true`) so the exe starts.
Release still requires an `https://` URL. CI signs and verifies the Windows
exe with `signtool` (PFX from `WINDOWS_CERTIFICATE_BASE64` +
`WINDOWS_CERTIFICATE_PASSWORD` secrets, SHA-256 timestamped). Release fails
without those secrets. Manual equivalent:

```powershell
cd apps/mobile
$env:OPENSSL_ROOT_DIR = "C:\Program Files\OpenSSL-Win64"
flutter build windows --debug `
  --dart-define=API_BASE_URL=https://example.invalid `
  --dart-define=APP_ENV=dev `
  --dart-define=DEMO_MODE=true
flutter build windows --release `
  --dart-define=API_BASE_URL=https://api.example.org `
  --dart-define=APP_ENV=prod `
  --dart-define=DEMO_MODE=false
```

Windows cannot be built from a Linux/macOS host; CI (`windows-build` job)
compiles it on `windows-latest`. Release output lands in
`build/windows/x64/runner/Release/`.

## Linux build

Builds natively on a Linux host (clang/cmake/ninja/GTK3 + libsecret +
static OpenSSL — see [`docs/LINUX_BUILD.md`](../../docs/LINUX_BUILD.md) for
the OpenSSL recipe and gotchas). Local script, never uploads:

```bash
./tools/build-linux.sh --api-base-url https://your-api-host
```

Output: `apps/mobile/build/linux/x64/release/bundle/` (`solace` binary),
packaged tarball + SHA-256 in `apps/mobile/build/linux-local/`.

## Design tokens

Source of truth: `packages/design-tokens/tokens.json` (DTCG, extracted from `apps/landing/app/flowstate.css :root`). Regenerate both outputs after any edit:

```
cd packages/design-tokens && npm install && npm run build
```

Output `dist/tokens.css` (landing) and `../../apps/mobile/lib/design/tokens.g.dart` (app). Both are committed; never hand-edit. CI fails if regeneration produces a diff (Phase 13). Coverage and naming are tested in `test/design/tokens_test.dart`.

## Release (Phase 15)

Distribution is GitHub Releases only (no Play Store, no AAB). Signed
split APKs are built locally with your own keystore (kept outside the
repo) via `tools/build-release.sh`, which verifies signatures, scans
for secrets, checks 16 KB alignment, writes `release-checksums.txt`,
and emits `update-manifest.json` when `UPDATE_BASE_URL` is set.

```bash
API_BASE_URL=https://your-api UPDATE_BASE_URL=https://your-release-base \
  ./tools/build-release.sh   # from repo root; uploads nothing
# Attach apps/mobile/target/app-*-release.apk + release-checksums.txt
# (+ update-manifest.json) to a GitHub draft release manually.
```

- `allowBackup="false"`; `network_security_config.xml` locks cleartext.
- `scan-secrets.ps1` verifies built bundle.

## Phase checklist

See `docs/TECHNICAL.md`. Phase 0–14 verified; Phase 15 (release) requires signing key.

## Clinical reviewer decisions (onboarding)

Two routing decisions are deliberately **not** implemented. Until a named clinical reviewer signs off, the app uses these safe defaults, which are enforced by tests:

| Decision | Safe default | Code to change |
| --- | --- | --- |
| Stage mapping (Stages 1–3) | Everyone starts in Stage 1. No stage number is shown to a patient. | `lib/features/onboarding/survey/survey_scoring.dart`, `stageFor()` |
| Severity routing for restrictions | The most restrictive disclosed level applies only with a positive PHQ-9 item 9 answer **and** no connected therapist. Partial or unclear results default lower. | `lib/features/onboarding/survey/survey_scoring.dart`, `restrictionFor()` |

Also pending clinical review before public release:

- All PHQ-9, GAD-7, PCL-5 and IES-R item wording is a **plain-language paraphrase**, stored in `lib/l10n/app_en.arb` and `app_bn.arb` with `status: pending_clinical_review`. Check each string against the official forms.
- Every Bangla survey string is currently the English text, marked `pending_validation`. A Bangladeshi clinician must translate and approve it.
- Instrument licences: PHQ-9 is copyrighted by Pfizer and free for clinicians; a commercial app needs written permission. PCL-5 is stated to be public domain but restricted to qualified professionals. GAD-7 and IES-R licence terms are not confirmed.
- Baseline outcome question wording is assumed to match the weekly measure; confirm before release.
- PCL-5 item 16 is flagged for clinical review as a possible self-harm trigger. The DSM-5 provisional flag and the 31–33 cut-point are **stored only** and never used for routing.
- Regenerate survey strings after editing the ARB files: `python3 tool/gen_onboarding_l10n.py`.

Totals, clusters, subscale means, published bands and provisional flags are calculated and stored for the server/clinician. Results copy contains no numbers, totals, subscales or severity labels. An item 9 answer of "A few days" or higher opens a dismissible overlay immediately, records a local safety flag and logs an event with no answer content.

## Known limitations (MVP)

- Onboarding answers and consent choices are encrypted locally and survive cold start. Survey sync resolves instruments via `GET /v1/surveys/by-key/{key}` (`lib/sync/api_sender.dart`); entries created offline drain through the sync queue on reconnect.
- No root/tampering detection (recorded limitation; revisit before public release).
- No crash reporting (FD-7): local redacted logs only.
- Biometric lock falls back to device passcode when biometrics unavailable.


Work is phase-gated: see the Phase Checklist in `docs/TECHNICAL.md`. Phases 0–14 are implemented; Phase 15 (signed release) is pending a signing key. The 2026-11-12 audit P0/P1 items (crisis placeholder data, type system, persistence claims, FLAG_SECURE) have since been addressed in code; a fresh audit + real-device QA pass against the release commit is still required before release.

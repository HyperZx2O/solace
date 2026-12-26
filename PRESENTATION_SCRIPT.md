# Solace — Judges' presentation script (~4 minutes)

Demo build: Linux demo bundle (or Android demo APK). Everything below runs
offline in demo mode — no network, no login needed. Start with the app already
open on patient Home.

---

## 0:00 — Hook (30s)

> "Your therapist works with you once a week. We work with you every day.
> Solace is a trauma-recovery companion for the days *between* therapy
> sessions — daily check-ins, one manageable task, a private journal, and
> crisis help that's always one tap away. And it does all of that offline."

## 0:30 — Crisis + grounding, the safety floor (45s)

Tap **Get help now** on Home.

> "First, the safety floor. These are real, verified Bangladesh crisis
> numbers — Kaan Pete Roi and 999 — available offline, no login, in under a
> second. Tap once and you're dialing. Grounding tools live right here:
> 5-4-3-2-1 senses, box breathing — fully offline content."

(Tap a grounding chip, let it run 5 seconds, back out.)

## 1:15 — The daily loop (60s)

Home → **Start check-in** sheet → pick a mood word → describe in one line.

> "Check-in takes ten seconds. No scores, no streaks, no guilt metrics —
> language matters in trauma recovery, so patients never see numbers."

Complete today's **task** → **Did this help?** → answer either way.

> "One task a day, sized to what a person can actually do. The system —
> not the app — decides what's assigned; the phone never makes clinical
> decisions."

Journal → write one line → Save.

> "Journal entries are encrypted on-device and sync when a connection
> returns. Safety plan stays available offline too."

## 2:15 — Therapist view (60s)

Bottom nav → **Settings** → **Therapist demo** switch ON.

> "Same app, therapist role — one binary, role decided by the server.
> Patients are grouped server-side: needs attention, check in when you can,
> progressing well, no recent activity. The badge is an open alert."

Tap demo patient → show mood sparkline + weekly summary.

> "The summary is an AI draft — it says so, right on screen. Clinical
> judgment stays with the therapist."

**Open alert** → **Acknowledge alert** → tick the 3 checklist items → **Resolve**.

> "Crisis detection is deterministic rules first — Tier-3 language triggers
> regardless of whether any AI provider is up. AI only *adds* signals and
> drafts. Escalation timers run on the server at 0, 30 minutes, 2 and
> 6 hours, and survive restarts because Postgres holds the state."

## 3:15 — Architecture + privacy (45s)

> "Three things we engineered deliberately. One: the server owns every
> safety decision — alert state, restrictions, task selection — the client
> is untrusted and only displays. Two: privacy is structural, not promised —
> SQLCipher on device, AES-GCM field encryption on the server, append-only
> consent and audit tables the API's own database role cannot rewrite, and
> no analytics or trackers anywhere. Three: offline-first by design,
> because our users include people with terrible connectivity on their
> worst days."

## 4:00 — Close + roadmap (30s)

> "One Flutter codebase runs Android, Windows and Linux from the shared
> Dart layer — 169 app tests and 215 backend tests green in CI tonight.
> Before public launch, the scheduled gates are clinical review of the
> screening instruments, legal review, and cloud deployment — engineering
> is done; validation is the remaining step, which is exactly the order a
> health product should do it in. Solace: support between sessions, safety
> underneath everything. Thank you — happy to take questions."

---

## Fallbacks

- **App freezes / device dies:** play the screen recording; narrate from step 0:30.
- **Judge asks to try themselves:** hand over the device in demo mode; point at Get help now first.
- **Network questions:** nothing in this demo needs network — say so once, early.

## Q&A cheat sheet (one line each)

- *Why not just an LLM chatbot?* Deterministic Tier-3 rules run first and independently; AI is advisory-only (classification, draft summaries), never the safety decision.
- *Is this medical advice?* No — companion between sessions, disclaimers in onboarding, no scores/labels shown to patients.
- *Clinical validity?* Instruments are plain-language paraphrases pending named clinical reviewer sign-off; conservative routing defaults (Stage 1 for everyone, restrictive only on positive item-9 + no therapist) enforced until then. Stated openly in the repo.
- *Privacy?* On-device SQLCipher, server AES-GCM, append-only DB grants, therapist sees data only via active patient-confirmed connection, no analytics.
- *Offline?* Crisis, grounding, safety plan, journal drafts, check-in queue all work offline; sync drains on reconnect with client-id dedupe.
- *Who hosts it?* Backend is a containerised NestJS monolith (Postgres + Redis); deployment is the next ops step — the demo runs the identical stack locally.
- *Therapist gets alert how?* Server escalation queue → push/email/SMS dispatch (FCM/SendGrid/SMS adapters built, provider keys are the deployment step).
- *Why Flutter?* One codebase, three platforms, native shells; demo runs identically on Android/Windows/Linux.
- *Business model?* Not yet — hackathon MVP; therapist-invite model means supply-side onboarding is patient-driven.
- *What's genuinely finished vs planned?* Finished: app, API, landing, CI, packaging. Planned: clinical/legal gates, cloud deployment, mobile push client wiring.

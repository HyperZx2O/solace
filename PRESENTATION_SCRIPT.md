# Solace — presentation script (~4 min, word-for-word)

Format: single presenter, live demo on this device (demo build running).
`[tap …]` = do this while speaking the line. Total spoken ≈ 520 words.

Setup before judges arrive: app open on patient Home, demo mode.

---

## 0:00 — The story (45s)

> "Let me tell you about Thursday night.
>
> Imagine someone in trauma recovery. Her therapist is wonderful — on
> Tuesdays. Tuesday, she talks. Wednesday, she tries. Thursday, 2 a.m.,
> everything she practiced feels very far away. Her next session is five
> days away. She doesn't know a crisis line by heart, she has no network
> worth mentioning, and she's ashamed to wake anyone up.
>
> That gap — between Tuesday and next Tuesday — is where recovery is won
> or lost. And until now, almost nothing digital was designed for it."

## 0:45 — Introduction (20s)

> "Solace is built for exactly that gap: a companion for the days between
> therapy sessions. Let me walk through one evening with it."

## 1:05 — The evening routine (75s)

`[tap Start check-in, pick a mood word]`

> "Evening check-in. Ten seconds. Notice what's *not* here — no score, no
> streak, no red badge telling her she failed. Language matters when
> someone is already blaming themselves."

`[complete today's task → Did this help? → answer]`

> "One task a day, sized to a bad day, not a good one. And notice the
> buttons are equal — yes it helped, no it didn't. We don't nudge answers
> in a trauma app."

`[open Journal, type one line, Save]`

> "The journal saves encrypted on this device and syncs when a connection
> returns — because Thursday-night connectivity can't be assumed."

## 2:20 — The hard night (45s)

`[tap Get help now]`

> "But some nights are worse. One tap — no login, no network — and she's
> looking at real, verified crisis numbers: Kaan Pete Roi, and 999. These
> work in airplane mode, because we designed for the worst moment, not
> the demo moment."

`[tap 5-4-3-2-1 grounding chip, let it run 5s, back]`

> "Grounding techniques live right there too — same offline content."

## 3:05 — Her therapist's side (50s)

`[bottom nav → Settings → Therapist demo switch ON]`

> "Now flip to Thursday morning — her therapist opens the same app.
> Patients are grouped by the server: needs attention, check in when you
> can, progressing well, no recent activity. See the badge? That's an open
> alert from last night."

`[tap demo patient → mood sparkline → Open alert]`

> "The weekly summary is labeled an AI draft, on screen, because it is
> one. And when crisis language is detected, deterministic rules fire
> *before* any AI is consulted — the alert exists even if every AI
> provider is down. Acknowledge, three checklist items, resolve —
> thirty seconds of a therapist's morning that otherwise would have
> waited until Tuesday."

## 3:55 — Close (35s)

> "One codebase runs Solace on Android, Windows and Linux. The server —
> never the phone — makes every safety decision, and consent records are
> append-only by database design, not by promise. 169 app tests and 215
> backend tests pass in CI. Before public launch come the gates every
> health product owes its users: clinical review of our screening
> questions, legal review, and cloud deployment.
>
> Tuesday's therapist is still irreplaceable. Solace just makes sure
> Thursday doesn't have to be survived alone. Thank you."

---

## Appendix — Q&A one-liners (not part of the 4 minutes)

- *Why not just an LLM chatbot?* Deterministic Tier-3 rules run first, independently of AI; AI only adds signals and drafts, never decides safety.
- *Clinical validity?* Instruments are paraphrases pending named clinical-reviewer sign-off; conservative defaults enforced meanwhile. Open in the repo.
- *Privacy?* SQLCipher on device, AES-GCM on server, append-only consent/audit DB grants, therapist sees data only via patient-confirmed connection, zero analytics.
- *Offline?* Crisis, grounding, safety plan, journal drafts, check-in queue — all offline-first by design spec.
- *Finished vs planned?* Finished: app (3 platforms), API, landing, packaging, CI. Planned: clinical/legal gates, cloud hosting, mobile push wiring.

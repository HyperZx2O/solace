# Changelog

## [Unreleased]

- Crisis escalation dispatch implemented: therapist push (FCM v1) + email (SendGrid) at every step, neutral organisation SMS at t6h via webhook sender, `sms_delivery_failed` safety flag on failure.
- Staging bootstrap script (`scripts/init-staging-db.sh`) added; security headers + `TRUST_PROXY_HOPS` support; SMS/email env vars separated in `.env.example`.

## [0.1.0]

- CP1: auth/sessions, consent (append-only), PHQ-9 surveys with server scoring, encrypted safety plan, devices/notification preferences. CP2–CP5 modules present, hardening ongoing.

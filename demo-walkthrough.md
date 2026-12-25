# Solace real-mode API walkthrough (local seeded stack)
Postgres (pgvector) + Redis + NestJS API, seeded synthetic accounts. Patient `patient@example.invalid`, therapist `therapist@example.invalid`, therapist connection code `DE00-C0DE-0000-0001` (seed).

### GET /health → 200
```json
{
  "success": true,
  "data": {
    "status": "ok",
    "version": "0.1.0"
  },
  "timestamp": "2026-12-25T17:30:52.964Z",
  "error": null
}
```

### GET /ready → 200
```json
{
  "success": true,
  "data": {
    "status": "ok",
    "checks": {
      "postgres": "ok",
      "redis": "ok"
    },
    "resourcesVerifiedAt": "2026-12-25T00:00:00.000Z"
  },
  "timestamp": "2026-12-25T17:30:52.967Z",
  "error": null
}
```

### POST /v1/auth/login → 200
```json
{
  "success": true,
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIwMDAwMDAwMC0wMDAwLTQwMDAtODAwMC0wMDAwMDAwMDAwMDIiLCJzaWQiOiJiYjU1OTdmYy1iNGFlLTQ5NTUtYWYxZi1iN2I0ZmFmYjYzMTciLCJyb2xlIjoicGF0aWVudCIsInR5cGUiOiJhY2Nlc3MiLCJpYXQiOjE3OTgyMTk4NTIsImV4cCI6MTc5ODIyMDc1MiwiYXVkIjoiU29sYWNlLWFwcCIsImlzcyI6IlNvbGFjZS1hcGkifQ.W5UuDyxwHNWxO5Exoh9X1HB5-fiu2HMxjz_8JyeUbWQ",
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIwMDAwMDAwMC0wMDAwLTQwMDAtODAwMC0wMDAwMDAwMDAwMDIiLCJzaWQiOiJiYjU1OTdmYy1iNGFlLTQ5NTUtYWYxZi1iN2I0ZmFmYjYzMTciLCJmaWQiOiIxODZmMDBmNi1hMmU2LTQxMGMtODY4MC0zNTJjY2Y0YjdkNzQiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc5ODIxOTg1MiwiZXhwIjoxODAwODExODUyLCJhdWQiOiJTb2xhY2UtYXBwIiwiaXNzIjoiU29sYWNlLWFwaSIsImp0aSI6IjRmODQ0NWZiLTQ3OWItNDhlMy1iMzllLTYzZmQxYzk1MjI5OCJ9.UquV-tWiT21ttgD5LL1P6TDt7pegg1Qg7OqkO0ncYsU",
    "expiresIn": 900,
    "user": {
      "id": "00000000-0000-4000-8000-000000000002",
      "role": "patient",
      "status": "active",
      "createdAt": "2026-12-25T17:26:33.490Z"
    }
  },
  "timestamp": "2026-12-25T17:30:52.994Z",
  "error": null
}
```

### GET /v1/me → 200
```json
{
  "success": true,
  "data": {
    "id": "00000000-0000-4000-8000-000000000002",
    "role": "patient",
    "status": "active",
    "createdAt": "2026-12-25T17:26:33.490Z"
  },
  "timestamp": "2026-12-25T17:30:52.997Z",
  "error": null
}
```

### POST /v1/patient/connections/by-code → 409
```json
{
  "success": false,
  "data": null,
  "timestamp": "2026-12-25T17:30:53.003Z",
  "error": {
    "code": "CONFLICT",
    "message": "An active therapist connection already exists"
  }
}
```

→ seed already has an active therapist connection (connect-by-code correctly refuses a second one)

### GET /v1/patient/connections → 200
```json
{
  "success": true,
  "data": [
    {
      "id": "00000000-0000-4000-8000-000000000003",
      "state": "active",
      "therapistDisplayName": null,
      "createdAt": "2026-12-25T17:26:33.507Z",
      "confirmedAt": "2026-01-03T00:00:00.000Z"
    }
  ],
  "timestamp": "2026-12-25T17:30:53.007Z",
  "error": null
}
```

### POST /v1/crisis/checks → 200
```json
{
  "success": true,
  "data": {
    "tier": "tier3",
    "crisisEventId": "d4f10acb-fdf7-4be0-9b7b-0ab4cb076e44",
    "alertId": "1988d814-5dac-4b1b-8f52-d22a3809ef5e",
    "ruleVersion": "2026-10-26.1",
    "historical": false
  },
  "timestamp": "2026-12-25T17:30:53.046Z",
  "error": null
}
```

→ deterministic detector decision: tier=`tier3`, alertId=`1988d814-5dac-4b1b-8f52-d22a3809ef5e`

### POST /v1/auth/login → 200
```json
{
  "success": true,
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIwMDAwMDAwMC0wMDAwLTQwMDAtODAwMC0wMDAwMDAwMDAwMDEiLCJzaWQiOiJjOGI0MDgyMi1hNjIyLTRhYTktOTFlOS02ZGFhNDc5OTY5ZjQiLCJyb2xlIjoidGhlcmFwaXN0IiwidHlwZSI6ImFjY2VzcyIsImlhdCI6MTc5ODIxOTg1MywiZXhwIjoxNzk4MjIwNzUzLCJhdWQiOiJTb2xhY2UtYXBwIiwiaXNzIjoiU29sYWNlLWFwaSJ9.nrbaaj1PbZWHV3n2fyF-0U9qV30xlogm7rlSNf2cvOE",
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIwMDAwMDAwMC0wMDAwLTQwMDAtODAwMC0wMDAwMDAwMDAwMDEiLCJzaWQiOiJjOGI0MDgyMi1hNjIyLTRhYTktOTFlOS02ZGFhNDc5OTY5ZjQiLCJmaWQiOiIxODg3MTBhZS1lYzIzLTQ4ZDQtOTliYi0wZGUyOTAxZmJiNTAiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc5ODIxOTg1MywiZXhwIjoxODAwODExODUzLCJhdWQiOiJTb2xhY2UtYXBwIiwiaXNzIjoiU29sYWNlLWFwaSIsImp0aSI6IjFmNTU4YjZmLWZkOTktNDNmYi1iYWY3LWJjOWViZjA3YjNkOSJ9.MkH1VeBEnI1CEemsXOeQwi_ePMmqsyJQZplItz-kk74",
    "expiresIn": 900,
    "user": {
      "id": "00000000-0000-4000-8000-000000000001",
      "role": "therapist",
      "status": "active",
      "createdAt": "2026-12-25T17:26:33.459Z"
    }
  },
  "timestamp": "2026-12-25T17:30:53.085Z",
  "error": null
}
```

### POST /v1/therapist/acknowledgements → 200
```json
{
  "success": true,
  "data": null,
  "timestamp": "2026-12-25T17:30:53.097Z",
  "error": null
}
```

### GET /v1/therapist/patients → 200
```json
{
  "success": true,
  "data": {
    "needsAttention": [
      {
        "id": "00000000-0000-4000-8000-000000000003",
        "patientId": "00000000-0000-4000-8000-000000000002",
        "displayName": "Patient",
        "group": "needs_attention",
        "lastCheckInAt": null,
        "openAlert": true
      }
    ],
    "checkInWhenYouCan": [],
    "progressingWell": [],
    "noRecentActivity": []
  },
  "timestamp": "2026-12-25T17:30:53.113Z",
  "error": null
}
```

### GET /v1/therapist/alerts → 200
```json
{
  "success": true,
  "data": [
    {
      "id": "1988d814-5dac-4b1b-8f52-d22a3809ef5e",
      "patientId": "00000000-0000-4000-8000-000000000002",
      "state": "delivered",
      "tier": "tier3",
      "escalatedExternal": false,
      "createdAt": "2026-12-25T17:30:53.017Z",
      "elapsedSeconds": 0,
      "reviewedAt": null,
      "undoDeadline": null,
      "checklist": {
        "notified": false,
        "reviewed": false,
        "contacted": false
      },
      "history": [
        {
          "fromState": "detected",
          "toState": "dispatched",
          "actor": "system",
          "at": "2026-12-25T17:30:53.026Z"
        },
        {
          "fromState": "dispatched",
          "toState": "delivered",
          "actor": "system",
          "at": "2026-12-25T17:30:53.036Z"
        }
      ]
    },
    {
      "id": "1ac23318-a0de-4b16-8190-4927b9a9adf9",
      "patientId": "00000000-0000-4000-8000-000000000002",
      "state": "delivered",
      "tier": "tier3",
      "escalatedExternal": false,
      "createdAt": "2026-12-25T17:30:07.370Z",
      "elapsedSeconds": 45,
      "reviewedAt": null,
      "undoDeadline": null,
      "checklist": {
        "notified": false,
        "reviewed": false,
        "contacted": false
      },
      "history": [
        {
          "fromState": "detected",
          "toState": "dispatched",
          "actor": "system",
          "at": "2026-12-25T17:30:07.380Z"
        },
        {
          "fromState": "dispatched",
          "toState": "delivered",
          "actor": "system",
          "at": "2026-12-25T17:30:07.390Z"
        }
      ]
    },
    {
      "id": "e5fe0ecf-f0cf-4d24-8de7-e59124c611df",
      "patientId": "00000000-0000-4000-8000-000000000002",
      "state": "delivered",
      "tier": "tier
```

→ therapist sees 3 alert(s); newest alertId matches patient-side alert: `True`

### GET /v1/crisis/resources → 200
```json
{
  "success": true,
  "data": [
    {
      "title": "Crisis support",
      "body": "If you are in immediate danger, call emergency services.",
      "url": "tel:112"
    },
    {
      "title": "Talk to someone",
      "body": "Reach a trained listener any time.",
      "url": "https://example.invalid/crisis"
    }
  ],
  "timestamp": "2026-12-25T17:30:53.131Z",
  "error": null
}
```

→ crisis resources served by API: ['Crisis support', 'Talk to someone'] (mobile app uses bundled verified Kaan Pete Roi/999 resources offline)

## Result
End-to-end real mode works: auth → consented therapist connection → deterministic Tier-3 detection → alert visible to connected therapist. Escalation timers fire via BullMQ queue; push/email/SMS dispatch (FCM/SendGrid/SMS webhook) activates when provider env vars are set.
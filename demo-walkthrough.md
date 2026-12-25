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
  "timestamp": "2026-12-25T18:30:13.220Z",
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
  "timestamp": "2026-12-25T18:30:13.222Z",
  "error": null
}
```

### POST /v1/auth/login → 200
```json
{
  "success": true,
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIwMDAwMDAwMC0wMDAwLTQwMDAtODAwMC0wMDAwMDAwMDAwMDIiLCJzaWQiOiIzMjUyYzY1OS0wNGFlLTRiOTQtYjRiNC00MWIwMzk3N2U1YmEiLCJyb2xlIjoicGF0aWVudCIsInR5cGUiOiJhY2Nlc3MiLCJpYXQiOjE3OTgyMjM0MTMsImV4cCI6MTc5ODIyNDMxMywiYXVkIjoiU29sYWNlLWFwcCIsImlzcyI6IlNvbGFjZS1hcGkifQ.gHaxnRikJ7qbyHnAnpaRxnOkq1k4IrBi1JOwa4AQ8mI",
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIwMDAwMDAwMC0wMDAwLTQwMDAtODAwMC0wMDAwMDAwMDAwMDIiLCJzaWQiOiIzMjUyYzY1OS0wNGFlLTRiOTQtYjRiNC00MWIwMzk3N2U1YmEiLCJmaWQiOiI0OWFhMDQ0Zi0zMTk2LTQzZjQtYjYzYS1iMmZlNGIzNzZlMzYiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc5ODIyMzQxMywiZXhwIjoxODAwODE1NDEzLCJhdWQiOiJTb2xhY2UtYXBwIiwiaXNzIjoiU29sYWNlLWFwaSIsImp0aSI6IjY0NGFiYTRkLWEyZWEtNDRlYy1hMzRiLWY3MWNlYzIyZmY4OCJ9.r7AjPciCZNI5t4L0SyhTnlswlpO5Rt9wkKSDcvxLpD4",
    "expiresIn": 900,
    "user": {
      "id": "00000000-0000-4000-8000-000000000002",
      "role": "patient",
      "status": "active",
      "createdAt": "2026-12-25T17:26:33.490Z"
    }
  },
  "timestamp": "2026-12-25T18:30:13.287Z",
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
  "timestamp": "2026-12-25T18:30:13.293Z",
  "error": null
}
```

### POST /v1/patient/connections/by-code → 409
```json
{
  "success": false,
  "data": null,
  "timestamp": "2026-12-25T18:30:13.305Z",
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
  "timestamp": "2026-12-25T18:30:13.310Z",
  "error": null
}
```

### POST /v1/crisis/checks → 200
```json
{
  "success": true,
  "data": {
    "tier": "tier3",
    "crisisEventId": "bade476a-e062-4975-a2bb-a8a6c25bd92f",
    "alertId": "6f77122d-6436-4126-99f2-d107073a15f9",
    "ruleVersion": "2026-10-26.1",
    "historical": false
  },
  "timestamp": "2026-12-25T18:30:13.345Z",
  "error": null
}
```

→ deterministic detector decision: tier=`tier3`, alertId=`6f77122d-6436-4126-99f2-d107073a15f9`

### POST /v1/auth/login → 200
```json
{
  "success": true,
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIwMDAwMDAwMC0wMDAwLTQwMDAtODAwMC0wMDAwMDAwMDAwMDEiLCJzaWQiOiIyZjgyZDhlMS1kNTE2LTRiNDAtOGI3ZC1mNzcyMjVlZTU5YTEiLCJyb2xlIjoidGhlcmFwaXN0IiwidHlwZSI6ImFjY2VzcyIsImlhdCI6MTc5ODIyMzQxMywiZXhwIjoxNzk4MjI0MzEzLCJhdWQiOiJTb2xhY2UtYXBwIiwiaXNzIjoiU29sYWNlLWFwaSJ9.K6Qtxi8YSY_43l6LUZ-xMYAaAcjn03wXBHqZ7xX-QnE",
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIwMDAwMDAwMC0wMDAwLTQwMDAtODAwMC0wMDAwMDAwMDAwMDEiLCJzaWQiOiIyZjgyZDhlMS1kNTE2LTRiNDAtOGI3ZC1mNzcyMjVlZTU5YTEiLCJmaWQiOiJlYWNiYTI1Zi05ZWJhLTQwYzYtYTc5NS00NTUzYTcwYjBhYWUiLCJ0eXBlIjoicmVmcmVzaCIsImlhdCI6MTc5ODIyMzQxMywiZXhwIjoxODAwODE1NDEzLCJhdWQiOiJTb2xhY2UtYXBwIiwiaXNzIjoiU29sYWNlLWFwaSIsImp0aSI6IjcxNjY4YTViLTQ0MmMtNGYwMS1hYTQzLWE0NGQwNWRmNDRlNSJ9.d6BRFKQ5G2f1292_SvEpKQk3e5RH8ET4pxB8l5phkXc",
    "expiresIn": 900,
    "user": {
      "id": "00000000-0000-4000-8000-000000000001",
      "role": "therapist",
      "status": "active",
      "createdAt": "2026-12-25T17:26:33.459Z"
    }
  },
  "timestamp": "2026-12-25T18:30:13.378Z",
  "error": null
}
```

### POST /v1/therapist/acknowledgements → 200
```json
{
  "success": true,
  "data": null,
  "timestamp": "2026-12-25T18:30:13.387Z",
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
  "timestamp": "2026-12-25T18:30:13.410Z",
  "error": null
}
```

### GET /v1/therapist/alerts → 200
```json
{
  "success": true,
  "data": [
    {
      "id": "6f77122d-6436-4126-99f2-d107073a15f9",
      "patientId": "00000000-0000-4000-8000-000000000002",
      "state": "delivered",
      "tier": "tier3",
      "escalatedExternal": false,
      "createdAt": "2026-12-25T18:30:13.322Z",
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
          "at": "2026-12-25T18:30:13.332Z"
        },
        {
          "fromState": "dispatched",
          "toState": "delivered",
          "actor": "system",
          "at": "2026-12-25T18:30:13.340Z"
        }
      ]
    },
    {
      "id": "1988d814-5dac-4b1b-8f52-d22a3809ef5e",
      "patientId": "00000000-0000-4000-8000-000000000002",
      "state": "delivered",
      "tier": "tier3",
      "escalatedExternal": false,
      "createdAt": "2026-12-25T17:30:53.017Z",
      "elapsedSeconds": 3560,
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
      "tier": "ti
```

→ therapist sees 4 alert(s); newest alertId matches patient-side alert: `True`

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
  "timestamp": "2026-12-25T18:30:13.426Z",
  "error": null
}
```

→ crisis resources served by API: ['Crisis support', 'Talk to someone'] (mobile app uses bundled verified Kaan Pete Roi/999 resources offline)

## Result
End-to-end real mode works: auth → consented therapist connection → deterministic Tier-3 detection → alert visible to connected therapist. Escalation timers fire via BullMQ queue; push/email/SMS dispatch (FCM/SendGrid/SMS webhook) activates when provider env vars are set.
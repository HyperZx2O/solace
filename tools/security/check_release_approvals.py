#!/usr/bin/env python3
import json
import sys
from pathlib import Path

root = Path(__file__).resolve().parents[2]
path = root / "apps/mobile/release-approvals.json"

try:
    data = json.loads(path.read_text(encoding="utf-8"))
except Exception as exc:
    print(f"ERROR: cannot read {path}: {exc}", file=sys.stderr)
    raise SystemExit(1)

required = (
    "clinicalReview",
    "crisisResourceReview",
    "privacyReview",
    "securityReview",
    "playPolicyReview",
)
pending = []
for key in required:
    review = data.get(key)
    if not isinstance(review, dict):
        pending.append(key)
        continue
    if (
        review.get("status") != "approved"
        or not isinstance(review.get("approvedBy"), str)
        or not review.get("approvedBy")
        or not isinstance(review.get("approvedAt"), str)
        or not review.get("approvedAt")
    ):
        pending.append(key)

if pending:
    print("ERROR: release blocked by pending approvals:", file=sys.stderr)
    for key in pending:
        print(f"- {key}", file=sys.stderr)
    raise SystemExit(1)

print("Release approvals: complete")

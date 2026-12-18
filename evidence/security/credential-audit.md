# Credential and repository audit

Scan executed 2026-12-19 with Gitleaks `v8.30.1` in an ephemeral container against all Git refs (`--all --full-history`). It examined 10 reachable commits and approximately 10.49 MB.

Gitleaks reported 17 heuristic candidates: one JWT-shaped sanitizer test fixture and 16 generic API-key patterns in imported test fixtures, API documentation examples, a requirements table, and a client-secret unit test. Sanitized context showed fixed test/documentation placeholders and mock values; no live AWS access key, personal token, password, or provider credential was identified. Candidate values are deliberately omitted from this evidence. The original history remains intact; no history rewrite or unrelated source edit was made.

The repository is public. GitHub Secret Scanning and push protection are disabled, and this workstation token could not inspect packages or credential-validity data. The scan therefore cannot prove whether an external token previously exposed outside the scanned Git refs was revoked and replaced. No real credential was found here to rotate. Administrator confirmation is still required for any previously exposed external credential that is not represented in this repository history.

The pre-existing `evidence/task-2.3/deployment.png` was not modified or included. The separate public homepage baseline is `evidence/phase-4/before.png`; it contains no authenticated data, account UI, or patient record.

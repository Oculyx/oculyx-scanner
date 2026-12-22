---
name: triage-findings
description: Triage open P0/P1 cloud, SaaS, and identity findings and SLA breaches via the Oculyx Remote MCP server. Use when asked to review security posture, prioritize critical/high findings, investigate an alert, or file remediation tickets.
---

# Triage Open Findings & SLA Breaches (`oculyx`)

Use this workflow when triaging open security posture findings from an Oculyx organization over MCP.

## Guardrails

- **Read-only by default:** Inspect findings, asset props, and coverage gaps first.
- **Confirm before mutations:** Never call `create_ticket`, `request_suppression`, or `trigger_scan` without explicit human confirmation summarizing the exact target finding IDs and parameters.
- **Respect coverage gaps:** Always inspect `list_coverage_gaps` before declaring an account or region clean. A missing permission is a coverage gap, never a resolved finding.

## Workflow

1. **Fetch posture context**
   - Call `get_posture_summary` to retrieve open counts by severity, connected accounts, and last scan timestamps.
   - Call `list_coverage_gaps` to identify any connections or regions with recent collector errors.

2. **Pull P0/P1 open findings**
   - Call `list_findings` with `status: "open"`, `severity: "critical"`, `limit: 50`.
   - Call `list_findings` with `status: "open"`, `severity: "high"`, `limit: 50`.
   - Prioritize findings that:
     1. Expose data or control planes publicly (S3/Storage/BigQuery public access, `0.0.0.0/0` SSH/RDP/SQL, Flexible TLS, unauthenticated Access apps).
     2. Affect root/admin identities, MFA enforcement, or long-lived static credentials.
     3. Have exceeded or are approaching their remediation SLA (`firstSeen` oldest first).

3. **Deep-dive top findings**
   - For each priority finding (top 5–10), call `get_finding_details(findingId)` to inspect:
     - Exact normalized `asset.props` and `tags` (owner, environment, service).
     - Lifecycle history (newly opened vs. recurring regression).
     - Existing suppressions or linked tickets.
   - Call `get_remediation_guide(findingId)` to gather concrete CLI verification and remediation steps.

4. **Produce a crisp triage brief**
   - Group findings by **P0 (Immediate / Public Exposure or Root Identity)**, **P1 (High / Overdue SLA)**, and **Coverage Gaps**.
   - Include for each item: `findingId`, `ruleId`, `provider`, `assetName`, `region`, key misconfigured `asset.props` fields, and recommended action (`Fix in Terraform`, `Create ticket`, or `Time-bound suppression`).

5. **Execute approved follow-ups**
   - Only after the user approves:
     - File linked tickets via `create_ticket(findingId, title, priority)`.
     - Request risk acceptance via `request_suppression(findingId, reasonCategory, justification, expiresAt)` — always prefer a finite `expiresAt` ISO-8601 date.

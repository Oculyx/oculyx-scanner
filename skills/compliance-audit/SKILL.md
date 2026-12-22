---
name: compliance-audit
description: Prepare SOC 2, ISO/IEC 27001:2022, and NIST CSF 2.0 compliance readiness and gap reports from live Oculyx findings and coverage gaps via the Oculyx Remote MCP server.
---

# Prepare Compliance Gap Reports (`oculyx`)

Use this workflow when preparing for a SOC 2, ISO 27001, or NIST CSF 2.0 audit, reviewing control readiness, or auditing exception hygiene.

## Guardrails

- **Never count a coverage gap as a passing control:** If a collector failed due to missing permissions or API throttling, mark the affected controls as **Partial / Unknown Coverage** and list the exact collector errors.
- **Distinguish suppressed vs. resolved findings:** Auditors require visibility into every active suppression, its justification, approver, and expiration date.
- **Cite verbatim evidence:** Always reference exact `ruleId`, `findingId`, `connectionId`, and last scan UTC timestamps.

## Workflow

1. **Gather baseline catalog & posture state**
   - Read the MCP resource `oculyx://baseline/rules` to inspect every rule's compliance mappings (`soc2`, `iso27001`, `nist-csf-2`).
   - Call `get_posture_summary` to capture connected accounts, total assets, and last scan timestamps.

2. **Audit coverage completeness first**
   - Call `list_coverage_gaps(limit=50)` across the organization (or scoped to a `connectionId`).
   - Record every connection, collector prefix, and region with errors. Flag any framework controls backed by those asset types as **Partial Coverage**.

3. **Collect open and suppressed findings**
   - Call `list_findings(status="open", limit=200)` to list every active control failure.
   - Call `list_findings(status="suppressed", limit=200)` to audit active risk acceptances and compensating controls.
   - For high-severity open or suppressed findings, call `get_finding_details(findingId)` to verify suppression justifications, expiry timestamps, and ownership tags.

4. **Map findings to the requested framework**
   - Group failures by control ID (for example: SOC 2 `CC6.1`, `CC6.2`, `CC6.6`, `CC6.7`, `CC7.2`; ISO 27001 `A.5.15`, `A.8.5`, `A.8.20`, `A.8.24`; NIST CSF 2.0 `PR.AA-01`, `PR.DS-01`, `DE.CM-09`).
   - Clearly separate:
     1. **Failing controls** (open findings mapped to the control)
     2. **Suppressed / accepted exceptions** (with justification & expiry review)
     3. **Partial coverage warnings** (collector gaps requiring permission updates)

5. **Deliver an auditor-ready Markdown report**
   - Include:
     - Scope (connections, providers, scan timestamp)
     - Executive summary table (passing / failing / partial controls)
     - Prioritized remediation checklist (P0/P1 blockers first)
     - Coverage gap remediation notes (e.g., updating customer IAM/WIF read-only roles)
   - Remind the user they can generate a tamper-evident **SHA-256 Auditor Evidence Pack** directly from the Oculyx `/compliance` page once blockers are closed.

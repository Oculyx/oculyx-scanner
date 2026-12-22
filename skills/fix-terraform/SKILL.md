---
name: fix-terraform
description: Map live Oculyx cloud, SaaS, and identity findings to local Terraform/OpenTofu modules, apply least-privilege fixes, validate with shift-left eval-iac, and verify resolution via Oculyx MCP trigger_scan.
---

# Remediate Live Oculyx Findings in Terraform (`oculyx`)

Use this workflow when fixing live Oculyx posture findings in a local Terraform or OpenTofu repository.

## Guardrails

- **Never apply cloud changes directly from the agent** (`terraform apply` or mutating cloud CLIs) unless explicitly instructed by the user. Prepare clean, reviewable `.tf` diffs and PRs.
- **Confirm before triggering scans:** Ask for user confirmation before calling `trigger_scan(connectionId)`.
- **Preserve least privilege & intent:** Keep existing tags, naming conventions, and module inputs intact while closing the misconfiguration.

## Workflow

1. **Identify target finding(s)**
   - Call `list_findings(status="open")` (optionally scoped by `severity` or `connectionId`) or inspect a specific `findingId` supplied by the user.
   - Call `get_finding_details(findingId)` to capture:
     - `ruleId`, `provider`, `asset.type`, `asset.name`, `asset.nativeId`, `asset.region`, and `asset.props`.
   - Call `get_remediation_guide(findingId)` to inspect the baseline remediation requirements and verification criteria.

2. **Locate the matching Terraform resource locally**
   - Search local `.tf` / `.tfvars` files for the resource name, ARN/ID, bucket/zone/server identifier, or module tag values from `asset.props`.
   - Verify whether the resource is declared directly or instantiated through a shared module (check impact on sibling environments before editing a shared module).

3. **Draft and apply the minimal least-privilege fix**
   - Update the Terraform resource configuration to satisfy the Oculyx Baseline rule (for example: adding `aws_s3_bucket_public_access_block`, setting `http_tokens = "required"` for IMDSv2, switching Cloudflare `ssl = "strict"`, removing `0.0.0.0/0` SSH/SQL rules, or replacing static keys with Workload Identity Federation).
   - Format and validate locally:
     ```sh
     terraform fmt -recursive
     terraform validate
     ```

4. **Shift-left verification before opening a PR**
   - If the workspace has `terraform plan` and `oculyx-scanner` available:
     ```sh
     terraform plan -out=tfplan.binary
     terraform show -json tfplan.binary > tfplan.json
     oculyx-scanner eval-iac --plan tfplan.json --fail-on high
     ```
   - Confirm the targeted `ruleId` no longer fails on the planned resource and no new findings were introduced.

5. **Post-apply verification via Oculyx MCP**
   - Once the user merges and applies the Terraform change, ask to run `trigger_scan(connectionId)` for the affected connection.
   - After the scan completes, re-check `get_finding_details(findingId)` to confirm status transitioned from `open` to `resolved`.

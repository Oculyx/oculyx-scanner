# Oculyx Scanner CLI & Agent Skills

Official release binaries and AI coding-agent skills for **Oculyx** — an agentless, strictly read-only cloud, SaaS, and identity security posture scanner covering AWS, Microsoft Azure, Google Cloud, Cloudflare, GitHub, GitLab, Okta, Microsoft Entra ID, and Google Workspace, plus shift-left Terraform plan scanning (`eval-iac`).

- Website: https://oculyx.app
- Documentation: https://docs.oculyx.app
- CLI Reference: https://docs.oculyx.app/reference/cli
- Shift-Left IaC Guide: https://docs.oculyx.app/guides/shift-left-iac

## Install `oculyx-scanner` (Linux & macOS)

```sh
curl -fsSL https://raw.githubusercontent.com/Oculyx/oculyx-scanner/main/install.sh | bash
```

All downloads are verified against `checksums.txt` (SHA-256). Windows `amd64` archives are available directly on the [Releases](https://github.com/Oculyx/oculyx-scanner/releases) page.

## Quick usage

```sh
# Shift-left Terraform plan scan with SARIF 2.1.0 output
terraform show -json tfplan > tfplan.json
oculyx-scanner eval-iac --plan tfplan.json --format sarif --fail-on high --out oculyx-iac.sarif

# List all 137 embedded Oculyx Baseline rules
oculyx-scanner rules

# Local read-only cloud scan
oculyx-scanner scan --profile readonly-prod --out aws-scan.json
```

## AI Agent Skills (Claude Code, Cursor, Windsurf)

Copy the bundled skills in `skills/` (`triage-findings`, `fix-terraform`, `compliance-audit`) to pair your coding agent with the [Oculyx Remote MCP Server](https://docs.oculyx.app/reference/mcp-server):

```sh
git clone --depth 1 https://github.com/Oculyx/oculyx-scanner.git /tmp/oculyx-scanner
mkdir -p ~/.claude/skills/oculyx
cp -R /tmp/oculyx-scanner/skills/* ~/.claude/skills/oculyx/
rm -rf /tmp/oculyx-scanner
```

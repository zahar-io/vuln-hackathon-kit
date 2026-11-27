#!/usr/bin/env bash
# Run Cloudflare's security-audit skill on a target repo with Claude Code.
# Usage: scripts/audit.sh <path-to-target-repo> [budget-usd] [scope text]
set -euo pipefail
T="${1:?target repo path}"; B="${2:-15}"; SCOPE="${3:-the whole repository}"
cd "$T"
npx -y skills add https://github.com/cloudflare/security-audit-skill --skill security-audit --yes >/dev/null
claude -p "Use the security-audit skill to audit this repository. Scope: $SCOPE. Stay strictly inside it. Write outputs to ./audit/. For every confirmed finding add a runnable PoC script and a minimal patch with a test that fails before and passes after." \
  --max-budget-usd "$B" --output-format json > audit-run.json
echo "Done. Report: $T/audit/REPORT.md"

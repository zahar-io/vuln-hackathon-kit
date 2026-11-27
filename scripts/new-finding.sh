#!/usr/bin/env bash
# Start a finding from the template. Usage: scripts/new-finding.sh <your-name> <short-title>
set -euo pipefail
N="${1:?name}"; S="${2:?short-title}"; D="$(cd "$(dirname "$0")/.." && pwd)/findings/$N"
mkdir -p "$D"; I=$(printf "%02d" $(( $(ls "$D"/[0-9][0-9]-*.md 2>/dev/null | wc -l) + 1 )))
F="$D/$I-$S.md"; { echo "Status: draft"; echo; cat "$D/../../REPORT_TEMPLATE.md"; } > "$F"
printf '#!/usr/bin/env bash\n# PoC for %s against the unmodified target\n' "$S" > "$D/$I-$S.poc.sh"; chmod +x "$D/$I-$S.poc.sh"
echo "$F"

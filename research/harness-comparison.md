# Harness comparison

Researched and tested 27 Nov 2026.

| Harness | Verdict | Why |
|---|---|---|
| [Cloudflare security-audit skill](https://github.com/cloudflare/security-audit-skill) | **Main** | Recon → hunters per class → disprove → re-verify. Tested on a planted-bug app: found every planted bug plus one we didn't plant, held back what it couldn't prove. ~9 min, ~$4. Its sandbox blocks the network: allow it if the rules permit. |
| [raptor](https://github.com/gadievron/raptor) | **Second opinion** | Claude Code + Semgrep/CodeQL + fuzzing; `/validate` runs an 8-stage exploitability check. Needs Docker. |
| [NebuSec vega-skill](https://github.com/NebuSec/vega-skill) | **Try tonight** | The hosts' own agent skill for Claude Code and Codex. Using the sponsors' tools scores points. |
| Snyk | Skip for hunting | No official Claude skill; their route is the Snyk MCP server + `/snyk-fix`, good for dependency/container scans, needs an account. ([Snyk's list of security skills](https://snyk.io/articles/top-claude-skills-cybersecurity-hacking-vulnerability-scanning)) |
| [Buttercup](https://github.com/trailofbits/buttercup) (AIxCC 2nd) | Skip | Fuzzing-heavy, needs 8 cores / 16 GB / 100 GB, too slow to set up in 5 hours |
| [pentest-harness](https://github.com/S1N6H/pentest-harness) | Skip | Workspace UI, no validation built in |

**If the target is an AI agent:** the harness is us. Use the skill's AI-AND-LLM hunting file, plus Codex as a second model to replay every finding (agents are random, so report a success rate over N runs).

**One command:** `scripts/audit.sh <target-repo> [budget-usd] [scope]`

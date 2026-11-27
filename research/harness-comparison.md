# Harness comparison

**Harness comparison (27 Nov)**

🥇 [Cloudflare security-audit skill](https://github.com/cloudflare/security-audit-skill): **main**
Recon → hunters per class → disprove → re-verify. Tested on a planted-bug app: found every planted bug plus one I didn't plant, held back what it couldn't prove. ~9 min, $4. Its sandbox blocks the network, so allow it if the rules let us.

🥈 [raptor](https://github.com/gadievron/raptor): **second opinion**
Claude Code + Semgrep/CodeQL + fuzzing, /validate does an 8-stage exploitability check. Needs Docker.

🔎 **Snyk**: **skip for hunting**
No official Claude skill. Their route is the Snyk MCP server + /snyk-fix: great for dependency/container scans, needs a Snyk account. Useful only if the target is "find vulnerable deps". [Snyk's own list of security skills](https://snyk.io/articles/top-claude-skills-cybersecurity-hacking-vulnerability-scanning)

🧪 [Buttercup](https://blog.trailofbits.com/2025/08/09/trail-of-bits-buttercup-wins-2nd-place-in-aixcc-challenge/) (AIxCC 2nd, open source): **skip**. Fuzzing-heavy, built for C/Java and long runs, too slow to set up in 5 hours.

🧰 [pentest-harness](https://github.com/S1N6H/pentest-harness): **skip**. A workspace UI, no validation built in.

**If the target is an AI agent** (Fabraix-style), the harness is us: the skill's AI-AND-LLM hunting file + Codex as a second model to replay every jailbreak.

Got a better one? Drop it here and I'll test it tonight.


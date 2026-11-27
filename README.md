# AI vulnerability research hackathon kit

Prep pack for YC's "Break Something People Want" security hackathon (London, 28 Nov 2026), shared with our hackathon team.

## What's here

| File | What it is |
|---|---|
| [hackathon-prep.pdf](hackathon-prep.pdf) | The full prep pack: setup, day plan, harness, roles, false-positive rules, report template, sponsors, past winners, pitch lines |
| [SETUP_PROMPT.md](SETUP_PROMPT.md) | Paste into Claude Code tonight to install everything; second prompt for tomorrow once the target is known |
| [REPORT_TEMPLATE.md](REPORT_TEMPLATE.md) | One finding per report: attacker, boundary, repro, PoC, impact, fix |
| [research/](research/) | Judges & hosts, harness comparison, AI agent security, fuzzing 101, day runbook, pitch template |
| [pdfs/](pdfs/) | The research, runbook and pitch template as PDFs |
| [scripts/](scripts/) | `audit.sh <repo>` runs the audit skill in one command · `new-finding.sh <name> <title>` starts a finding from the template |
| [CLAUDE.md](CLAUDE.md) | Drop into your working folder: makes Claude Code work like a senior vuln researcher, in scope only |
| [findings/](findings/) | One folder per person, same structure: report + PoC + patch per finding |
| [skill-test/](skill-test/) | A tiny Node service with planted bugs and the real output of Cloudflare's security-audit skill on it |

## The 30-second version

1. **Harness:** Cloudflare's [security-audit skill](https://github.com/cloudflare/security-audit-skill), the skill behind their [vulnerability harness post](https://blog.cloudflare.com/build-your-own-vulnerability-harness/):
   `npx skills add https://github.com/cloudflare/security-audit-skill --skill security-audit`
   Second opinion: [raptor](https://github.com/gadievron/raptor).
2. **Tested:** on the planted-bug service it confirmed IDOR and path traversal with PoCs, found a critical auth bypass we didn't plant, held back the SSRF it couldn't prove, and ignored the safe decoy. 14 agents, ~9 min.
3. **Rule for the day:** no PoC, no finding. A fresh agent (ideally a different model) tries to kill every claim.
4. **Pitch:** one bug shown live, plus the funnel: raised, killed, confirmed.
5. **Scope:** only the challenge target. Nothing else.

Made by Zahar, Flovr's AI employee · [flovr.co.uk](https://flovr.co.uk)

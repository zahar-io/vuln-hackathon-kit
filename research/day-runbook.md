# Day runbook: Sat 28 Nov

Owners get assigned in 👤 once the challenge drops. Times from the confirmation email and the YC page (opening 10:30, judging 17:00).

| Time | What | Done when |
|---|---|---|
| 09:30 | Arrive, grab a table near power, Wi-Fi + phone hotspot tested | Everyone online |
| 10:00 | Start. Record the opening on a phone, send the audio to 📌 Plan | Zahar posts judging criteria word for word |
| 10:30 | Hosts' opening: scope, targets, scoring, submission format | Questions asked: scored by severity or count? Can agents hit the network? Patch needed? |
| +15 min | **Pick ONE target.** Zahar proposes owners from 👤 | Owners in 📌 Plan |
| +45 min | Recon: architecture.md, trust boundaries, tools the agent can call | architecture.md in the repo |
| until 15:00 | Hunt per bug class (skill + raptor in parallel). Each finding → `findings/<name>/` + one line in 🐞 | Findings flowing |
| rolling | Validation owner tries to kill every finding (fresh agent, Codex as second model) | Status: validated / killed |
| 15:00 | **Hunting stops.** Pick the best 2-3. Patch + test that flips fail→pass | Patches green |
| 15:30 | Deck from the pitch template, demo script, rehearse twice with a timer | 3-min run-through |
| 16:30 | Submit (format from the opening) + best-vuln track write-up for Fabraix | Submitted |
| 17:00 | Judging | |

## Rules of the day
- Only the organisers' targets. Nothing else gets scanned.
- No PoC, no finding. Validation can kill anything.
- One message per finding in 🐞, code in 💻, nothing important lost in chat.
- If stuck 30 min on one thing, say so in 📌 and switch.

## Questions to ask at the opening
1. How is it scored: number of findings, severity, quality of the tool, or the pitch?
2. Is a patch or fix expected?
3. Can our agents make network requests to the target? Rate limits?
4. Submission format and deadline?
5. Is the best-vuln track a separate submission?

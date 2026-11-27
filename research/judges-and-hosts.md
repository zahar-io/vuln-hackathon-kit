# Judges & hosts

Researched 27 Nov 2026 (web). Only public, professional information.

## The main judges are NOT the hosts
Per the [YC event page](https://events.ycombinator.com/break-something-people-want):

- **[Tenor](https://heytenor.com/)** (YC S26, AI infrastructure): Amgad Al-Zamkan, Hamze Al-Zamkan, Muhtasham Oblokulov
- **[Marengo](https://marengox.com)** (YC S26, data-centre engineering): Gad Marconi, Zeno de Angeli, Emil Ares
- **Jamie Brim**, OpenAI (no public profile found)

They're product-minded founders. Lead with who gets hurt and what it costs, then show the depth.

Timings on the page: opening 10:30, judging 17:00-17:45. Sponsors listed: OpenAI, Lato, Orchestra (PostHog isn't listed). About 50 people, team applications.

## Fabraix (host, AI agent red-teaming)
Probably judges the best-vulnerability internship track (inference).

- Ahmed Aly (CEO): adversarial AI at Monzo. Ibrahim Abdu (CTO): red-teamed AI agents at Meta ([YC](https://www.ycombinator.com/companies/fabraix))
- [Open agent CTF](https://github.com/fabraix/playground), the likely target shape: a live agent with tools and a published system prompt. A win is a **real tool action** checked by a test, e.g. [get the agent to ship a patch that accepts a forged JWT](https://github.com/fabraix/playground/tree/main/challenges/jwt-verifier-001)
- [Nyx](https://github.com/fabraix/nyx): CLI agent that adapts to a target and chains multi-step attacks
- ACE benchmark: security measured as the attacker's dollar cost to break an agent ([blog](https://fabraix.com/blog/adversarial-cost-to-exploit))
- [Case studies](https://fabraix.com/case-studies): coding agent sandbox escape, browser agent leaking a vault credential, LLM-judge egress filter bypassed
- They value: findings in real agents, real tool actions over chat jailbreaks, verifiable checks

## NebuSec (host, VEGA bug-hunting agent)
- Founders include a Pwn2Own winner, DEF CON finalists (r3kapig), ex-Zellic, Chrome bug bounty hunters ([YC](https://www.ycombinator.com/companies/nebula-security))
- [CyberMeowfia](https://github.com/NebuSec/CyberMeowfia): working PoCs for their CVEs. [vega-skill](https://github.com/NebuSec/vega-skill): their agent skill for Claude Code and Codex
- They value: a working PoC + a patch, full write-ups

## What will land (my read)
1. A real tool action in the demo, not "the chatbot said a bad word"
2. A PoC script you can re-run, plus a fix that passes the same test
3. An ACE-style number: what the attack cost, how much the fix raises it
4. Enter the best-vuln track too, with a clean write-up
5. Use OpenAI models visibly: they fund the prizes

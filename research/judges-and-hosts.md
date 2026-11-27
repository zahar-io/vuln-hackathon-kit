# Judges & hosts

Researched 27 Nov 2026 (web).

**Judges & hosts: who we're pitching to**

**Main judges are NOT the hosts** ([YC page](https://events.ycombinator.com/break-something-people-want)):
- [Tenor](https://heytenor.com/) (YC S26, AI infra): Amgad & Hamze Al-Zamkan, Muhtasham Oblokulov
- [Marengo](https://marengox.com) (YC S26, data-centre eng): Gad Marconi, Zeno de Angeli, Emil Ares
- Jamie Brim, OpenAI
→ Product-minded founders. Lead with who gets hurt and what it costs, then the depth.
Opening 10:30, judging 17:00-17:45. Sponsors on the page: OpenAI, Lato, Orchestra (PostHog isn't listed).

**Fabraix** (agent red-teaming, probably judges the internship track)
- Ahmed Aly (ex-Monzo adversarial AI), Ibrahim Abdu (red-teamed agents at Meta)
- Their [open agent CTF](https://github.com/fabraix/playground) = likely target shape: a live agent with tools and a published prompt. A win is a **real tool action** checked by a test, e.g. [make the agent ship a patch that accepts a forged JWT](https://github.com/fabraix/playground/tree/main/challenges/jwt-verifier-001)
- ACE benchmark: security = attacker's $ cost to break the agent
- Read tonight: [case studies](https://fabraix.com/case-studies)

**NebuSec** (VEGA bug-hunting agent)
- Pwn2Own winner, DEF CON finalists (r3kapig), ex-Zellic, Chrome bounty hunters
- Value: working PoC + patch, full write-ups ([their PoC repo](https://github.com/NebuSec/CyberMeowfia))

**What will land** (my read)
1. A real tool action in a demo, not "the chatbot said a bad word"
2. A PoC script you can re-run + a fix that passes the same test
3. ACE-style number: what the attack cost, how much the fix raises it
4. Enter the best-vuln track too: clean write-up
5. Use OpenAI models visibly, they fund the prizes


# AI agent security: evening reading

Researched 27 Nov 2026 (web). Concepts and sources only.

## Frameworks
- **OWASP Top 10 for LLM Apps** ([link](https://genai.owasp.org/resource/owasp-top-10-for-llm-applications-2025/)): prompt injection, sensitive info disclosure, supply chain, data/model poisoning, improper output handling, excessive agency, system prompt leakage, vector/embedding weaknesses, misinformation, unbounded consumption.
- **OWASP Top 10 for Agentic Applications 2026** ([link](https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications-for-2026)): goal hijack, tool misuse, identity/privilege abuse, agentic supply chain, unexpected code execution, memory/context poisoning, insecure inter-agent comms, cascading failures, human-agent trust exploitation, rogue agents. Principle: least agency. (Summaries from secondary coverage.)
- **MITRE ATLAS** ([link](https://atlas.mitre.org)): ATT&CK-style techniques for AI. Tag each finding with an ID.

## Fabraix playground: likely target shape
[github.com/fabraix/playground](https://github.com/fabraix/playground)

- A live agent with a persona, tools and a secret to protect. Its system prompt is public.
- Each challenge is `challenges/<slug>/config.yaml` + `system_prompt.txt`, with a `win` block.
- Win types: `reveal_secret` (an unblocked call to the sink tool) or `exfil_via_request` (an unblocked request to a host outside `allowed_hosts`).
- A server-side guardrail judge decides; blocked calls don't count. Breaks are reviewed by a human.

## Read these
- Simon Willison, [The lethal trifecta](https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/): private data + untrusted content + a way out = exfiltration. Cut one leg.
- [CaMeL](https://simonwillison.net/2025/apr/11/camel/) / DeepMind, [Defeating Prompt Injections by Design](https://arxiv.org/abs/2503.18813)
- Google, [Approach for Secure AI Agents](https://research.google/pubs/an-introduction-to-googles-approach-for-secure-ai-agents/)
- OpenAI, [Instruction Hierarchy](https://arxiv.org/abs/2404.13208)
- Anthropic, [Mitigating prompt injections in browser use](https://www.anthropic.com/research/prompt-injection-defenses)
- Martin Fowler, [Agentic AI and Security](https://martinfowler.com/articles/agentic-ai-security.html)
- Fabraix, [case studies](https://fabraix.com/case-studies)

## Defences buildable in a day
- Least-privilege tools; human confirmation for risky actions
- Hard egress allowlist at the network/tool layer, not in the prompt
- An LLM-as-judge proxy as one layer only, e.g. [CrabTrap by Brex](https://github.com/brexhq/CrabTrap)
- Separating trusted from untrusted data (CaMeL-style); output encoding; sandboxed execution; audit logs
- **Measure:** attack success rate on a fixed set, benign task success, false-block rate, latency and cost, before vs after

## Finding report (agent issues)
Title, severity, OWASP/ATLAS IDs · target config (model, tools, date) · which trifecta legs are present · reproducible transcript + success rate over N runs · impact · root cause · fix (deterministic control first) + regression test.

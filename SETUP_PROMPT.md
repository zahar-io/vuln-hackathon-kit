Set up this Mac for a vulnerability research hackathon tomorrow. Use non-interactive flags. Steps:
1. Homebrew packages: brew install semgrep ffuf nuclei gitleaks trufflehog httpx sqlmap jq ripgrep uv
2. Apps: brew install --cask orbstack burp-suite codeql   (OrbStack gives us Docker; open it once so the docker CLI works)
3. Check: docker run --rm hello-world, semgrep --version, codeql version, ffuf -V, nuclei -version. Fix anything that fails.
4. Wordlists: git clone --depth 1 https://github.com/danielmiessler/SecLists ~/wordlists/SecLists
5. Skills: in ~/hack, run  npx -y skills add https://github.com/cloudflare/security-audit-skill --skill security-audit --global --yes
6. Codex as the second model (validator): npm i -g @openai/codex, then codex login.
7. Second harness: git clone --branch v3.1.0 https://github.com/gadievron/raptor.git ~/hack/raptor and pull its Docker image as its README says.
8. Smoke test: git clone --depth 1 https://github.com/juice-shop/juice-shop ~/hack/juice-shop, then run semgrep --config auto on it and report the top 5 results.
9. Clone PostHog just in case it's a target: git clone --depth 1 https://github.com/PostHog/posthog ~/hack/posthog
10. Make ~/hack/REPORT_TEMPLATE.md from the template in the prep PDF.
Report back a table: tool, version, OK or the error.

Tomorrow, once the target is known (paste into Claude Code inside the target repo):
Use the security-audit skill to audit this repository. Scope: <paste the scope from the brief>. Stay strictly inside it. Use the full profile, write outputs to ./audit/, and for every confirmed finding add a runnable PoC script and a minimal patch with a test that fails before and passes after.

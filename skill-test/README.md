# Skill test

`target/server.js` is a deliberately vulnerable 50-line service (do not deploy). Planted: IDOR on /invoice, path traversal on /download, SSRF on /preview. /safe-download is a safe decoy.

`audit-output/` is the unedited output of one quick-profile run of Cloudflare's security-audit skill in Claude Code.

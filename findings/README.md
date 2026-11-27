# Findings

Everyone has their own folder with the same structure:

```
findings/<name>/
  01-short-title.md        # filled REPORT_TEMPLATE.md
  01-short-title.poc.sh    # PoC that runs against the unmodified target
  01-short-title.patch     # fix, if we have one
```

Rules: no PoC, no finding. Before a finding goes in the pitch, someone else tries to kill it (validation topic in Telegram). Mark the status line at the top of each file: `Status: draft | validated | killed`.

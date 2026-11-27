# [SEVERITY] Short title: <bug class> in <component> lets <attacker> <impact>

Severity: Critical / High / Medium / Low   (CVSS if asked)
Component: path/to/file.ext:line, endpoint or function
Bug class: IDOR / SQLi / SSRF / path traversal / auth bypass / prompt injection / ...

## Summary (2 lines)
Who the attacker is, what they can do, what it costs the owner.

## Attacker and boundary
Attacker: unauthenticated user / logged-in user B / malicious document ...
Boundary crossed: user A's data, server filesystem, internal network ...

## Steps to reproduce
1. Start the target: <command>
2. Run: <curl or script, copy-pasteable>
3. Observe: <exact output that proves it>

## Proof of concept
poc/<finding-id>.sh or a failing test: tests/<finding-id>.test.js

## Impact
Concrete: what data, how many users, what an attacker gains.

## Root cause
The line(s) and why the check is missing or wrong.

## Fix
Minimal patch (diff) + the test that now passes.

## Validation notes
What the disprove pass checked and why it survived.

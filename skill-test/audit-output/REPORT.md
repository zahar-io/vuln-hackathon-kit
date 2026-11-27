# Security audit report: target @ 304e140

## 1. Run scope
- Profile: **quick**. This is a partial pass. It ran one hunter wave and one final coverage critic, and each candidate was checked by one fresh verifier (Phase 3 and Phase 5 combined, as the quick profile requires).
- Scope: the whole target (`server.js`, `files/`). Source ref: `304e140bf3a92ea7bcb06b5271b2f531e471989e`, clean worktree.
- No budget was set. Agents used: 4 reconnaissance, 3 hunters, 1 critic and 6 verifiers (14 in total).
- Execution was limited to source review plus local runs inside a sandbox. Target code ran only in-process through an auditor-written harness (`audit-tools/harness.js`, with `http.createServer` and `fetch` stubbed and no sockets). The harness ran under macOS Seatbelt with network denied (including binding to loopback), fork and exec denied, reads limited to the target, the toolchain and the system, and writes limited to the agent's scratch directory. It also ran with an empty environment (`env -i`), a 5 s CPU rlimit, file-size and fd rlimits, a 64 MB V8 heap, a 128 MiB RSS watchdog and a 10 s wall clock. Memory has no OS rlimit on macOS, so the RSS watchdog and the V8 heap cap enforce it. Evidence files were promoted with `audit-tools/promote.py` using dir_fd, O_NOFOLLOW, a regular-file and nlink=1 check, size bounds and O_EXCL. No deployed endpoint, external service or real credential was touched.
- Prior runs: none. No earlier ledger exists, so nothing was carried over or excluded.
- **Deferred coverage** (the final critic accepted these, but the quick profile allows no second wave): Cryptography and secrets (hard-coded tokens, plaintext listener); Chained vulnerabilities across routes; an Obvious-things sweep (method handling, error statuses, inherited-key responses); and the reopened request-handler availability unit. That unit was reopened because the parallel throw sites at `server.js:31` and `server.js:36` (a repeated `name` param becomes an array) were not exercised. Its first attempt and the confirmed crash finding are kept in the unit's `attempts` archive.

## 2. Security posture
The service gives no meaningful isolation. Authentication can be bypassed with no credentials. Any user can read any invoice and any file the process can read, including the source file that holds every session token. One request can crash the whole process. The `/preview` SSRF and buffering issues are real code paths, but their impact depends on the deployment.

## 3. Confirmed findings
| Severity | Title | Boundary | Observed result |
|---|---|---|---|
| critical | Authentication bypass: SESSIONS prototype-key lookup accepts 'constructor', '__proto__' and similar as tokens | Unauthenticated to authenticated | `Authorization: constructor` (no token) returned 200 with bob's invoice; no header returned 401 |
| high | Authenticated path traversal in /download exposes server.js including session tokens | User to filesystem outside files/ | /download returned HTTP 200 with the source of server.js, which includes the SESSIONS map and its tokens |
| high | GET /invoice returns any user's invoice (missing owner authorization) | User to another user's invoice | HTTP 200 with {"owner":"bob","amount":999,"note":"Bob secret project"} |
| medium | Single authenticated GET /preview request without a valid link crashes the whole server process | User to shared process availability | One `/preview` request with no link killed the process (ERR_INVALID_URL, exit 1) |

### 3.1 Authentication bypass: SESSIONS prototype-key lookup accepts 'constructor', '__proto__' and similar as tokens
- **Fingerprint:** `server.js/auth-sessions-prototype-lookup-bypass`. **Severity:** critical (likelihood high, impact critical). **Confidence:** high.
- **Source:** `server.js:15` → `server.js:16` → `server.js:22`
- **Lower-trust principal:** Unauthenticated network client with no token.
- **Reproduction (local harness):** `Authorization: constructor`; `Authorization: Bearer __proto__`; `Authorization: toString`; `Authorization: Bearer hasOwnProperty`
- **Conditions:** None. The request is unauthenticated and needs no token. Port 3000 must be reachable by the attacker. The listener binds on all interfaces (server.js:47), but whether it is exposed is a deployment fact.
- **Result:** Verifier run (agents/v-auth-bypass/artifacts/v-auth-bypass-1.out): no header gave 401 'login'. 'constructor' and 'Bearer __proto__' each gave HTTP 200 with bob's invoice JSON (owner bob, amount 999). A bare 'tok-alice' without the Bearer prefix also gave 200. The hunter's artifact agents/h1-auth/artifacts/h1-auth-2.out also shows 'toString' and 'Bearer hasOwnProperty' giving 200.
- **Impact and priority:** Complete authentication bypass of every gated route. This exposes all users' invoice data and also opens the /download and /preview routes to unauthenticated callers. A single request with a well-known JS property name bypasses authentication and needs no credentials. Likelihood is not rated critical because the port-3000 exposure depends on deployment.
- **Fix:** Look tokens up only as own keys, using a Map, Object.create(null) or hasOwnProperty. Parse the header with an anchored regex /^Bearer (.+)$/ and return 401 when there is no match. This enforces the invariant at the lookup itself, not by filtering particular names.

### 3.2 Authenticated path traversal in /download exposes server.js including session tokens
- **Fingerprint:** `server.js/download-path-traversal-no-containment`. **Severity:** high (likelihood high, impact high). **Confidence:** high.
- **Source:** `server.js:30` → `server.js:31` → `server.js:32`
- **Lower-trust principal:** Authenticated user with a valid bearer token, such as bob.
- **Reproduction (local harness):** `GET /download?name=..%2Fserver.js with Authorization: Bearer tok-bob`
- **Conditions:** Any valid bearer token is enough, for example the low-privilege user bob. The process user must be able to read the target path. server.js is read by the same process, so it is always readable.
- **Result:** /download returned HTTP 200 with the source of server.js, which includes the SESSIONS map and its tokens. /safe-download returned 'nope' for the same input. The unauthenticated request returned 401.
- **Impact and priority:** Arbitrary file read as the process user. Reading server.js discloses all session tokens, which allows impersonating alice. Needs only one authenticated GET request with a trivial payload, and tokens are easy to obtain for any user.
- **Fix:** Resolve the path and require that it stays inside FILES_DIR, or reduce the name with path.basename as /safe-download does. Also reject non-string name values, because a repeated query parameter makes name an array.

### 3.3 GET /invoice returns any user's invoice (missing owner authorization)
- **Fingerprint:** `server.js/invoice-missing-owner-check-idor`. **Severity:** high (likelihood high, impact high). **Confidence:** high.
- **Source:** `server.js:19` → `server.js:21` → `server.js:25` → `server.js:27`
- **Lower-trust principal:** Authenticated user alice reads bob's invoice.
- **Reproduction (local harness):** `GET /invoice?id=2 with Authorization: Bearer tok-alice`
- **Conditions:** Any valid user token, such as alice's. The target invoice id exists. The ids are small sequential integers (1, 2) and easy to guess.
- **Result:** HTTP 200 with {"owner":"bob","amount":999,"note":"Bob secret project"}. The verifier reproduced this independently. The hunter's run also showed bob reading alice's invoice 1 with HTTP 200.
- **Impact and priority:** Cross-user disclosure of financial invoice data (owner, amount, note). No write access is shown. Any authenticated user can do it with a single request and guessable sequential ids.
- **Fix:** Enforce ownership at the lookup: return the invoice only when its owner equals the authenticated user, and return 404 otherwise so existence is not leaked. The invoice is selected only through own-property lookup, so inherited keys cannot match.

### 3.4 Single authenticated GET /preview request without a valid link crashes the whole server process
- **Fingerprint:** `server.js/handler/unhandled-rejection-preview-fetch`. **Severity:** medium (likelihood high, impact medium). **Confidence:** medium.
- **Source:** `server.js:19` → `server.js:20` → `server.js:21` → `server.js:42`
- **Lower-trust principal:** A user holding any valid token sends one request to /preview with no link parameter.
- **Reproduction (local harness):** `GET /invoice?id=1 with header authorization: Bearer tok-alice`; `GET /preview with header authorization: Bearer tok-alice`
- **Conditions:** Any valid bearer token. The tokens are static and hard-coded (server.js:7). Node 15 or later, where the default unhandled-rejection mode is throw. The local host runs v26.12.1. How long the outage lasts depends on an external supervisor that is not in the repository.
- **Result:** The first request returned 200. The /preview request then killed the process with TypeError ERR_INVALID_URL (input 'undefined'), exit code 1, and the runner reported status=1. The reproduction is in agents/v-handler-crash/artifacts/v-handler-crash-1.out, which the parent promotes from scratch.
- **Impact and priority:** Whole-service denial of service until the process is restarted. There is no persistence or data loss. Whether a supervisor recovers it is unknown. One trivial request triggers it. Any valid token works, and the tokens are hard-coded in source.
- **Fix:** Wrap the handler body in try/catch and return 400 or 502 on failure. Validate that link is a single string and a valid http(s) URL. Add a process-level unhandledRejection handler as a backstop, and run under a supervisor. Also guard the /download and /safe-download streams, which can throw on the same unprotected async path. The primary fix is catching errors per request, not relying on the supervisor.

## 4. NEEDS VALIDATION (leads, no severity)
| Title | Trace | Blocker | Local next step | Owner-observed check |
|---|---|---|---|---|
| /preview fetches arbitrary attacker-chosen URLs and returns the body (SSRF) | server.js:41 → server.js:42 → server.js:43 | Whether the deployed process can reach internal services, loopback admin ports or cloud metadata endpoints is not visible in source. It depends on the host's egress policy and network position. | In an isolated fixture with no external network, run the unmodified server.js with a local dummy HTTP listener on loopback. Call GET /preview?link=http://127.0.0.1:<fixture-port>/ with the dummy token tok-alice and confirm the fixture's body is reflected. Add a fixture 302 redirect to a second dummy local path and confirm it is followed. Use only fixture endpoints and no real internal addresses. | The owner checks, from configuration and policy only, whether the host or container running node server.js is allowed outbound or loopback or RFC1918 access. This covers the egress firewall or security-group rules and whether the cloud metadata endpoint is reachable from that host, including whether IMDSv2 or hop-limit protections apply. Do not send audit traffic to any deployment or probe real internal systems. |
| /preview buffers the entire remote response before truncating to 500 characters | server.js:41 → server.js:42 → server.js:43 | No memory limit, container cgroup limit or supervisor restart behaviour is visible in source, so whether a large or endless body takes down or degrades the shared process cannot be decided from the repository. | Run only inside the approved sandbox with a custom harness whose fetch stub returns a Response with a bounded body of a few kilobytes (well over 500 bytes, for example 8 KB), under the existing 64 MB V8 heap limit. Confirm that r.text() consumes the full body before the 500-character slice, for example by instrumenting the stub stream to log the bytes read. Do not stress or exhaust memory. | The owner checks the production process's memory limit (container or cgroup), the restart policy of the supervisor, and any proxy, egress or outbound fetch timeout or response-size cap in front of or around the process. The owner should also confirm whether port 3000 is reachable by token holders beyond the intended users. No audit traffic should be sent to the deployment. |

## 5. Hardening notes and positive patterns
- INVOICES[u.query.id] also resolves inherited keys such as id=__proto__ or id=constructor, and repeated id params arrive as an array. Use hasOwnProperty and a string check.
- The tokens are hard-coded in server.js and compared non-constant-time through the property lookup. Load them from a secret store.
- url.parse is deprecated and emits a warning; use the WHATWG URL API.
- Session tokens are hard-coded in server.js. Combined with file read, this makes the disclosure worse. Move them to the environment or a secret store.
- Repeated name parameters make u.query.name an array, and path.join then throws a TypeError. That is the availability peer's concern, not duplicated here.
- url.parse is deprecated. Prefer the WHATWG URL API.
- The error handler on createReadStream sends 'nope' with status 200. Return 404 instead.
- server.js:7 hard-codes bearer tokens in source. Combined with GET /download path traversal (peer-owned unit), this exposes them.
- url.parse is deprecated, and repeated link or name parameters become arrays that reach fetch and path.join. This is a type-confusion source for further throws. The /download and /safe-download createReadStream error handlers only call res.end and do not set a status.
- The server listens on all interfaces with no TLS and no request or header timeouts configured. This is a deployment fact that is not visible in source.
- Positive: `/safe-download` (`server.js:36`) reduces the name with `path.basename`. The hunter showed that `..%2F`, backslash, empty and NUL inputs all stay inside `files/`. Its only remaining weakness is the shared crash when `name` arrives as an array, which is part of the deferred unit.
- Parent check: Node v26's real `fetch(undefined)` rejects with `TypeError ERR_INVALID_URL` (`agents/parent-check/artifacts/realfetch.out`). This matches the harness stub used to confirm the crash finding.

## 6. Coverage summary (from coverage-ledger.json)
- Units: 9. Covered 1, candidate 4, blocked 0, deferred 4.
- Final critic: it proposed 3 missing units and reopened 1 unit, so the pass is not clean. Under the quick profile all four were recorded as `deferred` (`quick_profile_final_critic`), so this run makes **no** claim of complete coverage.
- Companion files excluded, with source reasons in `architecture.md` section 8: client-side, AI/LLM, memory-safety, protocols/messaging, data lifecycle, cloud/deployment, supply chain, desktop/IPC.
- Validation: every candidate was independently verified. There were 4 confirmed, 2 needs_validation and 0 rejected. Both `validate-findings.cjs` and `validate-coverage-ledger.cjs` pass.

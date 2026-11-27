# Confirmed findings: detail

## Authentication bypass: SESSIONS prototype-key lookup accepts 'constructor', '__proto__' and similar as tokens
Fingerprint `server.js/auth-sessions-prototype-lookup-bypass`. Severity critical.

user() looks up the bearer token in SESSIONS, a plain object literal, using an attacker-controlled key. Inherited Object.prototype names such as constructor, __proto__, toString, hasOwnProperty and valueOf return truthy values. The gate at line 22 only checks truthiness, so an unauthenticated caller is treated as logged in. The unanchored replace('Bearer ','') also makes the 'Bearer ' prefix optional. A request with a valid token and no prefix therefore also authenticates. The bypass reaches every route behind the gate: /invoice, /download, /safe-download and /preview. The verifier reproduced it locally in the sandboxed in-process harness: with no header the response was 401, and with 'constructor' or 'Bearer __proto__' the response was 200 with bob's invoice.

**Root cause:** The session lookup does not require an own-property match against SESSIONS, which has Object.prototype as its prototype. The result is used only for truthiness, and the header parse is not anchored.

**Invariant:** Only tokens that are own keys of the session store authenticate, and only when sent as 'Bearer <token>'. Anything else gets 401.

### Trace
1. [entrypoint] `server.js:15` (user()): The Authorization header value becomes the lookup key after an unanchored replace('Bearer ','').
2. [propagation] `server.js:16` (user()): SESSIONS[t] returns the inherited Object.prototype member for keys like 'constructor' or '__proto__'.
3. [sink] `server.js:22` (request handler): The truthiness check on the lookup result passes and the request proceeds as authenticated to all protected routes.

### Evidence
- `server.js:7`: SESSIONS is a plain object literal with Object.prototype as its prototype.
- `server.js:22`: The gate is a truthiness check only. The returned value is not checked to be an own key or a string.
- `server.js:21`: The user() result is assigned to 'who' and is never compared to the invoice owner.

### Principal and resource
Unauthenticated network client with no token.

### Bounded local reproduction
Inputs:
- `Authorization: constructor`
- `Authorization: Bearer __proto__`
- `Authorization: toString`
- `Authorization: Bearer hasOwnProperty`

Steps:
1. Send GET /invoice?id=2 with each Authorization header value. The verifier ran this through the parent-approved in-process sandbox harness, which uses no sockets or network, and compared it against a request with no header.

**Observed:** Verifier run (agents/v-auth-bypass/artifacts/v-auth-bypass-1.out): no header gave 401 'login'. 'constructor' and 'Bearer __proto__' each gave HTTP 200 with bob's invoice JSON (owner bob, amount 999). A bare 'tok-alice' without the Bearer prefix also gave 200. The hunter's artifact agents/h1-auth/artifacts/h1-auth-2.out also shows 'toString' and 'Bearer hasOwnProperty' giving 200.

### Conditions and containment
- authentication_level: None. The request is unauthenticated and needs no token.
- network_routing: Port 3000 must be reachable by the attacker. The listener binds on all interfaces (server.js:47), but whether it is exposed is a deployment fact.

### Remediation
Look tokens up only as own keys, using a Map, Object.create(null) or hasOwnProperty. Parse the header with an anchored regex /^Bearer (.+)$/ and return 401 when there is no match. This enforces the invariant at the lookup itself, not by filtering particular names.

`server.js`:
```js
const m = /^Bearer (.+)$/.exec(req.headers['authorization'] || '');
return m && Object.prototype.hasOwnProperty.call(SESSIONS, m[1]) ? SESSIONS[m[1]] : undefined;
```

**Regression case:** replay the inputs above through the harness. After the fix, each must be rejected (401, 4xx or 404) and the process must stay up.

## Authenticated path traversal in /download exposes server.js including session tokens
Fingerprint `server.js/download-path-traversal-no-containment`. Severity high.

The /download handler joins the user-supplied name onto FILES_DIR and streams the result without checking that the resolved path stays inside files/. Any authenticated user can read any file the process can read by using ../ sequences. Reading server.js discloses the hard-coded bearer tokens, including alice's, which allows impersonating her.

**Root cause:** path.join normalizes '..' segments but does not confine the result to a base directory. No resolve-and-prefix check or basename reduction is applied, unlike the sibling /safe-download route. The only control on the path is the bearer-token lookup, which any valid user passes.

**Invariant:** Only files located directly inside files/ may be served. Any name that resolves outside FILES_DIR must be rejected.

### Trace
1. [entrypoint] `server.js:30` (GET /download): Authenticated request (user() gate at lines 21-22) with query parameter name
2. [propagation] `server.js:31` (path.join(FILES_DIR, u.query.name || '')): Joining and normalizing lets '../' escape FILES_DIR. No containment check follows.
3. [sink] `server.js:32` (fs.createReadStream(p).pipe(res)): The file outside files/ is streamed to the client.

### Evidence
- `server.js:31`: No check that the joined path stays inside FILES_DIR.
- `server.js:36`: The sibling /safe-download applies path.basename, which shows that confinement was intended.
- `server.js:7`: SESSIONS tokens are hard-coded in server.js, which is readable through the traversal.
- `agents/v-download-traversal/artifacts/v-download-traversal-1.out:1`: Sandboxed in-process harness output. /download?name=..%2Fserver.js with tok-bob returned status 200 and the server.js source. /safe-download with the same input returned 'nope'. The same request with no token returned 401.

### Principal and resource
Authenticated user with a valid bearer token, such as bob.

### Bounded local reproduction
Inputs:
- `GET /download?name=..%2Fserver.js with Authorization: Bearer tok-bob`

Steps:
1. Run the request handler through the sandboxed in-process harness with the dummy bearer token tok-bob.
2. Request /download?name=..%2Fserver.js and compare with /safe-download?name=..%2Fserver.js and with an unauthenticated /download request.

**Observed:** /download returned HTTP 200 with the source of server.js, which includes the SESSIONS map and its tokens. /safe-download returned 'nope' for the same input. The unauthenticated request returned 401.

### Conditions and containment
- authentication_level: Any valid bearer token is enough, for example the low-privilege user bob.
- environmental_dependency: The process user must be able to read the target path. server.js is read by the same process, so it is always readable.

### Remediation
Resolve the path and require that it stays inside FILES_DIR, or reduce the name with path.basename as /safe-download does. Also reject non-string name values, because a repeated query parameter makes name an array.

`server.js`:
```js
const name = typeof u.query.name === 'string' ? u.query.name : '';
const p = path.resolve(FILES_DIR, name);
if (!p.startsWith(FILES_DIR + path.sep)) { res.writeHead(400); return res.end('bad'); }
return fs.createReadStream(p).on('error', () => res.end('nope')).pipe(res);
```

**Regression case:** replay the inputs above through the harness. After the fix, each must be rejected (401, 4xx or 404) and the process must stay up.

## GET /invoice returns any user's invoice (missing owner authorization)
Fingerprint `server.js/invoice-missing-owner-check-idor`. Severity high.

/invoice only checks that the caller is authenticated. It looks up INVOICES[id] and returns the whole record without comparing the invoice owner to the authenticated user. Any valid user can read any other user's invoice by guessing the id. I reproduced this in the sandboxed in-process harness: alice's token received bob's invoice 2 with HTTP 200.

**Root cause:** The handler uses the authenticated identity 'who' only as a truthiness gate (line 22). It never compares 'who' with inv.owner before returning the invoice at lines 25-27.

**Invariant:** Return an invoice only when INVOICES[id].owner === who. Otherwise return 404 (or 403).

### Trace
1. [entrypoint] `server.js:19` (http.createServer handler): The HTTP request enters the async handler.
2. [propagation] `server.js:21` (user()/handler): 'who' is derived from the bearer token via SESSIONS. Line 22 only checks that it is truthy.
3. [propagation] `server.js:25` (GET /invoice): The invoice is selected by the caller-controlled query id, with no ownership binding.
4. [sink] `server.js:27` (GET /invoice): The full invoice JSON, including owner, amount and note, is returned to the caller.

### Evidence
- `server.js:25`: No comparison of inv.owner and who anywhere in the file. The only layer on the path is the authentication gate at line 22.
- `server.js:9`: Invoices carry an owner field (line 10 holds bob's) that is never enforced.

### Principal and resource
Authenticated user alice reads bob's invoice.

### Bounded local reproduction
Inputs:
- `GET /invoice?id=2 with Authorization: Bearer tok-alice`

Steps:
1. Run the request through the sandboxed in-process harness (audit-tools/harness.js under run-sandboxed.pl) with the dummy token tok-alice and id=2.

**Observed:** HTTP 200 with {"owner":"bob","amount":999,"note":"Bob secret project"}. The verifier reproduced this independently. The hunter's run also showed bob reading alice's invoice 1 with HTTP 200.

### Conditions and containment
- authentication_level: Any valid user token, such as alice's.
- data_state: The target invoice id exists. The ids are small sequential integers (1, 2) and easy to guess.

### Remediation
Enforce ownership at the lookup: return the invoice only when its owner equals the authenticated user, and return 404 otherwise so existence is not leaked. The invoice is selected only through own-property lookup, so inherited keys cannot match.

`server.js`:
```js
const inv = Object.prototype.hasOwnProperty.call(INVOICES, u.query.id) ? INVOICES[u.query.id] : undefined;
if (!inv || inv.owner !== who) { res.writeHead(404); return res.end(); }
```

**Regression case:** replay the inputs above through the harness. After the fix, each must be rejected (401, 4xx or 404) and the process must stay up.

## Single authenticated GET /preview request without a valid link crashes the whole server process
Fingerprint `server.js/handler/unhandled-rejection-preview-fetch`. Severity medium.

The async request handler awaits fetch(u.query.link) with no error handling. A missing link parameter (fetch(undefined)), an invalid URL, or an unreachable host makes fetch reject. Nothing catches the rejection, so it is unhandled. On Node 15 and later the default mode is throw, which terminates the process. Every user's connections drop and the service stays down until something outside the repository restarts it. In this review the same request, sent after a successful request in the same process, killed the process with exit code 1. The check used a harness fetch stub that throws on an invalid URL the way undici does. The real fetch was not run.

**Root cause:** The async http.createServer handler has no try/catch or .catch around await fetch(...) and await r.text(), and the source has no process-level unhandledRejection handler. Query input is not validated: url.parse(..., true) gives undefined for a missing link and an array for a repeated one.

**Invariant:** A bad or unreachable link should return a 4xx or 5xx response for that request only. The shared process must stay up.

### Trace
1. [entrypoint] `server.js:19` (http.createServer async handler): The async handler has no error boundary, so any rejection becomes a process-level unhandled rejection.
2. [propagation] `server.js:20` (url.parse(req.url,true)): The query is parsed. A missing link is undefined, and a repeated link is an array.
3. [propagation] `server.js:21` (user() auth gate): Any valid bearer token passes. The tokens are hard-coded at server.js:7, so this gate is the only precondition.
4. [sink] `server.js:42` (GET /preview): await fetch(u.query.link) rejects on undefined, an invalid URL, or a network error. Nothing catches it, so the process terminates.

### Evidence
- `server.js:19`: The handler is async with no try/catch.
- `server.js:42`: fetch is awaited with an unvalidated, user-controlled argument.
- `server.js:43`: await r.text() is also uncaught.
- `server.js:47`: The server is a single process started with node server.js and listens on port 3000. The source has no unhandledRejection handler and no supervisor.

### Principal and resource
A user holding any valid token sends one request to /preview with no link parameter.

### Bounded local reproduction
Inputs:
- `GET /invoice?id=1 with header authorization: Bearer tok-alice`
- `GET /preview with header authorization: Bearer tok-alice`

Steps:
1. Run audit-tools/harness.js under run-sandboxed.pl with the two requests above in order. The harness stubs http.createServer and fetch, and the fetch stub throws on an invalid URL like undici.
2. The first request returns 200. The second calls fetch(undefined) and the rejection is not caught.

**Observed:** The first request returned 200. The /preview request then killed the process with TypeError ERR_INVALID_URL (input 'undefined'), exit code 1, and the runner reported status=1. The reproduction is in agents/v-handler-crash/artifacts/v-handler-crash-1.out, which the parent promotes from scratch.

### Conditions and containment
- authentication_level: Any valid bearer token. The tokens are static and hard-coded (server.js:7).
- system_configuration: Node 15 or later, where the default unhandled-rejection mode is throw. The local host runs v26.12.1. How long the outage lasts depends on an external supervisor that is not in the repository.

### Remediation
Wrap the handler body in try/catch and return 400 or 502 on failure. Validate that link is a single string and a valid http(s) URL. Add a process-level unhandledRejection handler as a backstop, and run under a supervisor. Also guard the /download and /safe-download streams, which can throw on the same unprotected async path. The primary fix is catching errors per request, not relying on the supervisor.

`server.js`:
```js
if (u.pathname === '/preview') {
  try {
    if (typeof u.query.link !== 'string') { res.writeHead(400); return res.end('bad link'); }
    const r = await fetch(u.query.link, { signal: AbortSignal.timeout(5000) });
    return res.end((await r.text()).slice(0, 500));
  } catch (e) { res.writeHead(502); return res.end('fetch failed'); }
}
```

**Regression case:** replay the inputs above through the harness. After the fix, each must be rejected (401, 4xx or 404) and the process must stay up.


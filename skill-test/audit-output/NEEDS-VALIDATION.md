# Needs validation

These are prioritized leads, not confirmed vulnerabilities, and carry no severity. Do not test them against a live deployment.

## /preview fetches arbitrary attacker-chosen URLs and returns the body (SSRF)
Fingerprint `server.js/preview/ssrf-unrestricted-fetch`.

Any user with a valid bearer token can make the server fetch any URL and read the first 500 characters of the response. The URL comes from the link query parameter. Nothing restricts the scheme, host, resolved IP or redirects. The harness stubs fetch, so no real request was observed. Whether this reaches internal services or cloud metadata depends on the deployment's egress and network position, which the source does not show. The response is also fully buffered before it is cut to 500 characters, and a throw from fetch is unhandled (an unhandled rejection with no error handling at line 19).

**Claimed root cause:** The link query value goes to fetch() with no scheme or host allowlist, no private-IP or DNS-rebinding check, and no redirect control. The route sits behind only the bearer-token gate.

### Trace
1. [entrypoint] `server.js:41` (GET /preview): The route is reachable by any user whose bearer token passes the check at lines 21-22.
2. [propagation] `server.js:42` (fetch(u.query.link)): The raw link query value, parsed by url.parse at line 20, is passed straight to fetch. Fetch follows redirects by default.
3. [sink] `server.js:43` (res.end((await r.text()).slice(0, 500))): The first 500 characters of the fetched response body are returned to the caller, so the response is readable.

### Evidence
- `server.js:42`: No scheme, host or IP validation, redirect control or timeout before fetch of the user-supplied URL.
- `server.js:43`: The upstream response body is reflected to the requester, so this is not blind SSRF. The full body is buffered before the slice.
- `server.js:22`: The only control on the path is the bearer-token check, and any valid token, including tok-alice, is enough.

### Blockers
- Whether the deployed process can reach internal services, loopback admin ports or cloud metadata endpoints is not visible in source. It depends on the host's egress policy and network position.
- The sandbox stubs fetch and denies all network access, so no real internal response can be observed locally.

### Resolution plan
- **Local (bounded fixture):** In an isolated fixture with no external network, run the unmodified server.js with a local dummy HTTP listener on loopback. Call GET /preview?link=http://127.0.0.1:<fixture-port>/ with the dummy token tok-alice and confirm the fixture's body is reflected. Add a fixture 302 redirect to a second dummy local path and confirm it is followed. Use only fixture endpoints and no real internal addresses.
- **Owner-observed:** The owner checks, from configuration and policy only, whether the host or container running node server.js is allowed outbound or loopback or RFC1918 access. This covers the egress firewall or security-group rules and whether the cloud metadata endpoint is reachable from that host, including whether IMDSv2 or hop-limit protections apply. Do not send audit traffic to any deployment or probe real internal systems.

## /preview buffers the entire remote response before truncating to 500 characters
Fingerprint `server.js/preview/unbounded-response-buffering`.

An authenticated GET /preview?link=<url> fetches an attacker-chosen URL and calls r.text() on the response. That reads the full body into memory with no size cap, timeout or abort signal, and only afterwards slices to 500 characters. A URL that serves a very large or never-ending body can grow memory or hold the request open in the single shared Node process. The server also has no concurrency cap and no error handling on this path. A rejected fetch or text() call is an unhandled rejection in the async handler. Reaching /preview needs a valid bearer token (alice or bob), but those tokens are hard-coded in server.js. Whether this causes real shared-service impact depends on deployed memory limits, restart behaviour and outbound timeouts, none of which are in the repository.

**Claimed root cause:** The /preview handler buffers the whole upstream response with r.text() before truncating. It has no response size limit, no AbortSignal or timeout, no streaming truncation (for example reading only the first 500 characters or bytes from the body stream), and no cap on concurrent requests.

### Trace
1. [entrypoint] `server.js:41` (GET /preview): Reachable by any client holding a valid bearer token. The token gate is at server.js lines 21-22.
2. [propagation] `server.js:42` (fetch(u.query.link)): The request URL comes straight from the query string, so the caller chooses the upstream and therefore the body size and speed. The call has no timeout, no abort signal and no size check.
3. [sink] `server.js:43` (await r.text()): The full upstream body is accumulated in memory before .slice(0, 500) is applied. This is the unbounded buffering point.

### Evidence
- `server.js:43`: slice(0,500) runs only after r.text() has resolved, so the 500-character limit does not bound memory or time.
- `server.js:19`: The async request handler has no try/catch or rejection handler, so a failure during fetch or text() on lines 42-43 is an unhandled rejection in the shared process.
- `server.js:47`: A single process listens on port 3000 with no visible concurrency, memory or timeout configuration. The sandbox run (agents/h3-preview-avail/artifacts/h3-preview-avail-1.out) shows the attacker-chosen URL reaching fetch unchanged and the body returned. It cannot show large-body memory behaviour because fetch is stubbed and the network is denied.

### Blockers
- No memory limit, container cgroup limit or supervisor restart behaviour is visible in source, so whether a large or endless body takes down or degrades the shared process cannot be decided from the repository.
- Whether an upstream timeout, reverse proxy or egress policy bounds the outbound fetch or body size is a deployment fact outside the repository. The sandbox stubs fetch and denies network, so it cannot return large bodies over a real connection.

### Resolution plan
- **Local (bounded fixture):** Run only inside the approved sandbox with a custom harness whose fetch stub returns a Response with a bounded body of a few kilobytes (well over 500 bytes, for example 8 KB), under the existing 64 MB V8 heap limit. Confirm that r.text() consumes the full body before the 500-character slice, for example by instrumenting the stub stream to log the bytes read. Do not stress or exhaust memory.
- **Owner-observed:** The owner checks the production process's memory limit (container or cgroup), the restart policy of the supervisor, and any proxy, egress or outbound fetch timeout or response-size cap in front of or around the process. The owner should also confirm whether port 3000 is reachable by token holders beyond the intended users. No audit traffic should be sent to the deployment.


# Fuzzing 101

Researched 27 Nov 2026. Commands checked against official docs unless marked.

**What it is:** automatically feed a target huge numbers of weird inputs and watch for crashes, hangs or broken checks. Black-box fuzzers (ffuf, Schemathesis) only see requests and responses. Coverage-guided fuzzers (libFuzzer, AFL++, Atheris, Go) keep the inputs that reach new code, so they go deep fast. Add sanitizers or assertions to turn silent bugs into crashes.

| Target | Tool | Install | Run |
|---|---|---|---|
| Web paths/params | [ffuf](https://github.com/ffuf/ffuf) | `brew install ffuf` | `ffuf -w words.txt -u https://target/FUZZ -fc 404 -rate 50` |
| OpenAPI/GraphQL | [Schemathesis](https://schemathesis.readthedocs.io/en/stable/quick-start/) | `pip install schemathesis` | `st run https://target/openapi.json` |
| Python | [Atheris](https://github.com/google/atheris) | `pip3 install atheris` | `TestOneInput(data)` + `atheris.Fuzz()` |
| Node/JS | [Jazzer.js](https://github.com/CodeIntelligenceTesting/jazzer.js) | `npm i -D @jazzer.js/core` | `npx jazzer FuzzTarget` |
| C/C++ | [libFuzzer](https://llvm.org/docs/LibFuzzer.html) / [AFL++](https://github.com/AFLplusplus/AFLplusplus) | `brew install llvm` / `brew install afl++` | `clang -fsanitize=fuzzer,address` (Apple clang lacks libFuzzer; brew llvm path unverified) |
| Go | [native](https://go.dev/doc/security/fuzz/) | `brew install go` | `go test -fuzz=FuzzX -fuzztime=60s` |

Skip on the day: RESTler (slow setup), Buttercup (needs 8 cores, 16 GB, Docker, an LLM key).

## AI-assisted
[OSS-Fuzz-gen](https://github.com/google/oss-fuzz-gen): LLM-written harnesses found 30 bugs, incl. CVE-2024-9143 in OpenSSL.

Prompt for Claude Code:
> Read `src/parser.py:parse_config`. Write an Atheris harness `fuzz/fuzz_parse.py` using FuzzedDataProvider; catch only documented exceptions; add 5 seed files in `fuzz/corpus/`; run 2 minutes; for each crash minimise it, explain the root cause, write a pytest that reproduces it.

## 30-minute exercise tonight
1. [Go fuzz tutorial](https://go.dev/doc/tutorial/fuzz) (15 min)
2. `uvx schemathesis run https://example.schemathesis.io/openapi.json` (5 min)
3. Have Claude write an Atheris harness for a small parser (10 min)

Only fuzz targets that are in scope, and cap the rate on shared targets.

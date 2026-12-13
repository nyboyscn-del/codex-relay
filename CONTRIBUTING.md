# Contributing to Codex Relay

Thanks for wanting to help! Codex Relay is deliberately small — one server
file, five tools — so contributions should stay small too.

## Dev setup

Use a dedicated virtualenv named `venv2` (it matches the scripts and the
ignored paths):

```
python3 -m venv venv2
venv2/bin/pip install -r requirements.txt
```

The server code uses the **mcp 2.x** SDK (`MCPServer`). Do not pin to `mcp<2`
in `requirements.txt`.

## Run the tests before you PR

The tests assume a server is **already running** at `http://127.0.0.1:8765/mcp`.

Read-only smoke (fast):

```
venv2/bin/python scripts/smoke_test.py      # -> smoke_results.txt
```

Full 5-tool suite — this one needs a throwaway copy of `sample_project` and a
server started with both allowed roots. See the header of `scripts/full_test.py`
for the exact start commands (it reads the copy path from
`CODEX_RELAY_TEST_COPY_ROOT`):

```
cp -r sample_project /tmp/codex-relay-test-copy
export CODEX_RELAY_ALLOWED_ROOTS="$PWD/sample_project,/tmp/codex-relay-test-copy"
export CODEX_RELAY_TEST_COPY_ROOT="/tmp/codex-relay-test-copy"
venv2/bin/python scripts/full_test.py      # -> full_test_results.txt
```

**Every PR must pass `full_test.py`** with no `[FAIL]` lines. If you change
behavior that is not covered by a test case, add one.

## Annotation conventions

Tool annotations matter — they drive how ChatGPT Dot (and other MCP clients)
decide whether to ask before a tool runs:

- **Read-only tools** (`list_tree`, `read_file`, `search_text`) must set
  `read_only_hint=True, destructive_hint=False`.
- **Write tools** (`batch_edit_files`, `run_command`) must set
  `read_only_hint=False, destructive_hint=True`.

The SDK accepts both `read_only_hint` and `readOnlyHint` spellings; this repo
uses the snake_case keys.

## Code style & safety expectations

- Keep the **deny-by-default** safety model intact: allowed roots only,
  sensitive-file blocking, backups + git checkpoint before writes, a
  single-command lock with a timeout, and the JSONL audit log.
- Preserve the output caps and truncation markers — they protect the client's
  context and your terminal.
- Keep the legacy `GEMINI_HANDS_*` env fallbacks working; the sister project
  (antigravity-relay) shares this server core.
- Keep it small. A one-file server is a feature, not a limitation.

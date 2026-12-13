# Changelog

All notable changes to Codex Relay are documented in this file. The project
follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Dates are
UTC.

## [v0.1.0] - 2026-12-13

Initial release. When the local Codex quota runs out, ChatGPT Dot takes over
the same local project through a custom MCP plugin, doing the work in its own
layer instead of dispatching Work/Codex tasks against the exhausted pool.

### Added

- **MCP server** (`server/codex_relay_mcp.py`, Streamable HTTP on
  `127.0.0.1:8765/mcp`, mcp 2.x SDK) with five tools:
  - `list_tree` (read): directory tree under an allowed root; ignores `.git`,
    `node_modules`, `.venv`, `__pycache__`; caps depth and entry count.
  - `read_file` (read): line-range text read; caps at 400 lines and ~32 KB
    with a truncation marker.
  - `search_text` (read): literal substring search over text files under an
    allowed root; returns `path:line: snippet`; skips binary, sensitive, and
    ignored directories; capped at 500 hits.
  - `batch_edit_files` (write): JSON array of `{path, old_text, new_text}`
    single-occurrence replacements, written atomically; every target file is
    backed up to `<root>/.codex-relay-backups/<UTC timestamp>/` before
    writing, and a `git stash create` checkpoint hash is recorded for git
    roots (never applied).
  - `run_command` (write): one shell command with `cwd` inside an allowed
    root; global single-command lock; timeout clamped to `[1, 300]` seconds
    (kills the whole process group on expiry); output capped at ~16 KB.
- **Configuration** via `CODEX_RELAY_ALLOWED_ROOTS`,
  `CODEX_RELAY_ALLOWED_HOSTS`, and `CODEX_RELAY_TUNNEL_TARGET`
  (see `.env.example`). The sister project's legacy `GEMINI_HANDS_*`
  variables are accepted as fallbacks.
- **Scripts**: `run_server.sh`, `run_server_win.ps1`, `run_tunnel.sh`,
  read-only `smoke_test.py`, and the full 5-tool `full_test.py`, plus a
  bundled `sample_project` (default allowed root, with a dummy `.env` the
  server must block).
- **README** with the ChatGPT Plugins mounting steps, a Dot takeover prompt
  template, and the honest caveats (official route shares the Codex pool;
  Dot's allowance is a temporary expansion; write-tool plan gating varies).

### Security

- Deny-by-default rails: allowed-roots only, sensitive-file blocking
  (`.env*`, `*.pem`, `*.key`, `*secret*`, `*credentials*`), backups + git
  checkpoint before writes, run-command lock / timeout / output cap, and a
  JSONL audit log at `logs/audit.jsonl`.
- No-auth mode: tunnel-URL secrecy is the only barrier. Short-lived tunnels
  only; see the README security warnings.

### Verified

- E2E takeover run on 2026-12-13: with the 5-hour Codex/Work limit at 0%
  remaining, Dot took over a seeded local project through the plugin
  (15 tool calls, tests passing, single-file commit, no Work/Codex task
  created, usage percentages unchanged afterwards). See the README's
  E2E evidence section.

### Provenance

- Server core derived from the sister project
  [antigravity-relay](https://github.com/nyboyscn-del/antigravity-relay)
  (Gemini web taking over an Antigravity project), rebranded for the
  Codex → Dot takeover with tool names and safety semantics unchanged.

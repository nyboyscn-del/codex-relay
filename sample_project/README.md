# Codex Relay sample project

A tiny fake project used to smoke-test the `codex_relay` MCP server.

## Structure

```
sample_project/
├── README.md
├── .env          (dummy secret — must be blocked by the server)
└── src/
    ├── main.py   (contains CODEX_RELAY_SMOKE_MARKER)
    └── util.py
```

## Purpose

The server exposes five tools (`list_tree`, `read_file`, `search_text`,
`batch_edit_files`, `run_command`) and enforces: allow-listed roots,
sensitive-file blocking, output caps, pre-write backups, and an audit log.
This tree is the default allowed root when `CODEX_RELAY_ALLOWED_ROOTS`
(legacy fallback: `GEMINI_HANDS_ALLOWED_ROOTS`) is not set.

# Codex Relay

**Your local Codex project doesn't have to stop when your Codex quota runs
out.** Codex Relay exposes your *local* Codex project through a small
[MCP](https://modelcontextprotocol.io) server, so **ChatGPT Dot can take over
the same project files through a custom MCP plugin** — read, search, edit,
run commands — and keep the work moving while the Codex quota is exhausted.
When the quota refills, reopen the same project in Codex and continue.
Nothing moved, nothing to migrate.

> **中文简介**：Codex Relay 解决的是一个很具体的卡点——你在本地 Codex 里做着
> 项目，它的额度中途先烧完了。Relay 把你本地的 Codex 项目通过一个小 MCP 服务器
> （经 HTTPS 隧道）开放给 ChatGPT Dot，由 Dot 自有层经 MCP 插件接管同一份项目
> 文件继续推进：读、搜、改、跑命令。Codex 额度恢复后，打开同一个项目就能无缝
> 接回去。安全上只放行白名单目录，屏蔽 `.env*`/密钥等敏感文件，写前自动备份，
> 全程审计日志。注意：官方「连接你的电脑」路线下 Dot 是派生 Work/Codex 任务、
> 扣同一个 Codex 额度池，所以接管必须走 MCP 插件让 Dot 自有层动手（见下文
> "Read this first"）。

## Read this first — three honest caveats

1. **The official "connect your computer" route does not save Codex quota.**
   On that route Dot dispatches Work/Codex tasks, and those draw from the
   **same Codex quota pool** that just ran out. A takeover only helps if Dot
   does the work itself, in its own layer — which is why Codex Relay goes
   through a **custom MCP plugin** instead: Dot calls this server's tools
   directly and edits your local files itself.
2. **Dot's own allowance is separate from the Codex pool — but it is a
   temporary expansion, not a promise.** Dot's own usage allowance is metered
   separately from the Codex quota pool, but it has been described as a
   temporary capacity expansion and its terms are not published. This project
   does **not** promise unlimited or free usage; how far Dot can carry a
   project is whatever your account's current allowance allows.
3. **Write-tool availability for custom MCP servers varies by plan, and the
   pages disagree.** Whether a custom MCP plugin's *write* tools
   (`batch_edit_files`, `run_command`) are enabled on your ChatGPT plan is
   described inconsistently across OpenAI's pages. **Check your own account's
   Plugins page** and test with the bundled `sample_project` before relying
   on a real takeover.

## Why Codex Relay?

When the Codex side is exhausted mid-task, the project on your disk is fine —
only the driver is gone. Relay swaps the driver, not the project:

- **Takeover, not migration.** Dot works on the exact same local files your
  Codex session was editing. No export, no copy, no sync drift.
- **Full working surface.** Five tools — list, read, search, batch-edit
  (with pre-edit backups), and run commands — enough to genuinely continue
  a coding task, not just chat about it.
- **Hand-back is a non-event.** Because nothing left your machine, switching
  back to Codex is just… opening the project again.
- **Deliberately small.** One file of server code, a whitelist, sensitive-file
  blocking, and a JSONL audit log. Defaults to "deny".

## When Codex quota runs out, your options

| | Wait it out | Copy-paste into a web chat | Official "connect your computer" | **Codex Relay** |
| :- | :- | :- | :- | :- |
| Project keeps moving | ❌ Stalled until reset | ⚠️ Only what you paste | ⚠️ Only if the Codex pool has quota left | ✅ Dot's own layer does the work |
| Works on the real local files | — | ❌ Manual snippets | ✅ | ✅ Same files Codex was editing |
| Which quota pool pays | — | Chat allowance | **Same Codex pool** | Dot's own allowance (temporary expansion, terms unpublished) |
| Hand back to Codex | — | ⚠️ Re-merge by hand | ✅ | ✅ Just reopen the project |
| Setup | — | None | Built in | One local server + a tunnel URL + a custom MCP plugin |

## How it works

```
  ┌──────────────┐   HTTPS    ┌───────────────┐   HTTP      ┌─────────────────────────────┐
  │  ChatGPT Dot │──────────▶ │  HTTPS tunnel │───────────▶ │  Local MCP server           │
  │  (own layer, │  /mcp      │  (cloudflared, │            │  (127.0.0.1:8765 /mcp)      │
  │  MCP plugin) │            │   ssh, etc.)   │            │  reads/writes allowed roots │
  └──────────────┘            └───────────────┘            └─────────────────────────────┘
        │                                                          │
        │  Dot calls tools over the public URL                     │   access only inside
        └───────────────────────────────────────────────────────────┘   CODEX_RELAY_ALLOWED_ROOTS
```

1. The server listens on `127.0.0.1:8765` at `/mcp` (Streamable HTTP).
2. An HTTPS tunnel (e.g. `cloudflared tunnel --url http://127.0.0.1:8765`)
   publishes it at a public `https://<random>.trycloudflare.com` URL.
3. You add that URL (**with `/mcp` appended**) as a custom MCP server in
   ChatGPT Plugins and install it as a plugin for Dot.
4. Dot discovers the five tools and can then drive your local project itself —
   without spawning a Work/Codex task.

## Quick start

### Requirements

- **Python 3.10+** with `pip`.
- A ChatGPT account where custom MCP plugins are available (see caveat 3
  above — verify on your own Plugins page).
- A way to expose a local port (see [Tunnel](#tunnel)).

### 1. Install

Windows (PowerShell):

```
git clone <your-fork-or-repo-url>
cd codex-relay
py -m venv venv2
venv2\Scripts\pip install -r requirements.txt
```

Generic Python (Linux / macOS / Windows WSL):

```
git clone <your-fork-or-repo-url>
cd codex-relay
python3 -m venv venv2
venv2/bin/pip install -r requirements.txt
```

### 2. Start the tunnel first, note the hostname

```
./scripts/run_tunnel.sh          # prints https://<random>.trycloudflare.com
```

The server needs to know the tunnel hostname for its DNS-rebinding / origin
allow-list, so start the tunnel before the server (or use a named tunnel
whose hostname you already know).

### 3. Start the server, pointed at your real project

Windows (PowerShell):

```
$env:CODEX_RELAY_ALLOWED_ROOTS = "C:\path\to\your-codex-project"
$env:CODEX_RELAY_ALLOWED_HOSTS = "<random>.trycloudflare.com"
.\scripts\run_server_win.ps1
```

Linux / macOS:

```
export CODEX_RELAY_ALLOWED_ROOTS="/path/to/your-codex-project"
export CODEX_RELAY_ALLOWED_HOSTS="<random>.trycloudflare.com"
./scripts/run_server.sh
```

`CODEX_RELAY_ALLOWED_ROOTS` is a comma-separated list of absolute paths —
the only directories Dot can reach. If unset, it defaults to the bundled
`sample_project`, which is what you should test with first. (Legacy
`GEMINI_HANDS_ALLOWED_ROOTS` / `GEMINI_HANDS_ALLOWED_HOSTS` /
`GEMINI_HANDS_TUNNEL_TARGET` are accepted as fallbacks; see
[.env.example](.env.example).)

### 4. Verify locally (smoke test)

With the server running against `sample_project`, in a second terminal:

```
venv2/bin/python scripts/smoke_test.py        # read-only smoke
# or the full 5-tool suite (needs a throwaway copy; see the file header):
venv2/bin/python scripts/full_test.py
```

Results are written to `smoke_results.txt` / `full_test_results.txt`.

### 5. Mount it in ChatGPT Plugins

1. Open **https://chatgpt.com/plugins**.
2. Click **+**, then **Add custom MCP server**.
3. Paste the tunnel URL **with `/mcp` appended**
   (e.g. `https://<random>.trycloudflare.com/mcp`).
4. Authentication: choose **No authentication** for this personal no-auth
   server (there is no OAuth on the server side), or configure OAuth if you
   have put your own auth layer in front of it.
5. Accept the risk confirmation — only because **you** understand and control
   what the server can reach (see [Safety model](#safety-model) and
   [Security warnings](#security-warnings)).
6. Choose **Create as a plugin**, then install the plugin so Dot can use it.

After installation, the five tools (`list_tree`, `read_file`, `search_text`,
`batch_edit_files`, `run_command`) should appear in the plugin's tool list
once discovery completes. If the write tools are missing or disabled, that
is the plan-gating caveat above — check what your account's Plugins page
actually allows before planning a real takeover around it.

### 6. Hand the project to Dot

Use a takeover prompt that keeps Dot in its own layer. Template:

```
Take over my local Codex project through the Codex Relay MCP plugin.

Hard rules:
- Do NOT create or continue any Work/Codex task. My Codex quota is exhausted
  and those tasks draw from the same pool. Do the work yourself, in your own
  layer, using ONLY the Codex Relay plugin tools (list_tree, read_file,
  search_text, batch_edit_files, run_command).
- The project root is: <ABSOLUTE PATH TO YOUR PROJECT>
  Every path you pass to the tools must be absolute and inside that root.
- Start by listing the tree and reading the files relevant to the task below.
  If a tool call is rejected (outside allowed roots / sensitive file), report
  it instead of working around it.

Task: <WHAT CODEX WAS IN THE MIDDLE OF>

When you are done:
- Run the project's tests with run_command and show me the result.
- Review `git status` / `git diff`, then commit the change with a clear
  message. Do not push unless I ask.
- Summarize what you changed, file by file, so I can hand the project back
  to Codex when its quota refills.
```

## Tunnel

`cloudflared` is **not** bundled; `scripts/run_tunnel.sh` only invokes it.
Once the binary is on `PATH`:

```
./scripts/run_tunnel.sh          # https://<random>.trycloudflare.com
```

Append `/mcp` to the printed URL to get the MCP endpoint. The tunnel target
defaults to `http://127.0.0.1:8765` and can be overridden with
`CODEX_RELAY_TUNNEL_TARGET`.

> **Warning:** an HTTPS tunnel is **unauthenticated** in this no-auth mode. The
> tunnel-URL secrecy is the only barrier between the public internet and your
> machine. Use short-lived tunnels, and stop them when you are done. Do **not**
> leave a tunnel running unattended.

## The five tools

| Tool               | Kind       | What it does                                                                    |
|--------------------|------------|--------------------------------------------------------------------------------|
| `list_tree`        | read       | Directory tree under an allowed root; ignores `.git`, `node_modules`, `.venv`, `__pycache__`; caps depth and entry count. |
| `read_file`        | read       | Line-range text read; caps at 400 lines and ~32 KB with a truncation marker.   |
| `search_text`      | read       | Literal substring search over text files under an allowed root; returns `path:line: snippet`; skips binary, sensitive, and ignored dirs; capped. |
| `batch_edit_files` | write      | Apply a JSON array of `{path, old_text, new_text}` single-occurrence replacements; writes each file atomically; per-edit backups + git checkpoint before writes. |
| `run_command`      | write      | Run one shell command with `cwd` inside an allowed root; global single-command lock; timeout clamp `[1, 300]s` (kills the process group); output capped ~16 KB. |

## Safety model

The design defaults to **deny**:

- **Allowed roots only.** `CODEX_RELAY_ALLOWED_ROOTS` is a comma-separated list
  of absolute paths. Any path that resolves outside an allowed root is rejected
  with a clear error. `run_command`'s `cwd` must also lie inside an allowed root.
- **Sensitive-file blocking.** Files matching `.env*`, `*.pem`, `*.key`, or
  containing `secret` / `credentials` are blocked from read, search, and edit.
- **Backups + git checkpoint before writes.** Every edited file is first copied
  to `<allowed_root>/.codex-relay-backups/<UTC timestamp>/`; if the root is a
  git repo, a `git stash create` checkpoint hash is recorded (never applied).
- **run_command rails.** One command at a time (global lock), a hard timeout
  that kills the whole process group, and a ~16 KB output cap.
- **JSONL audit log.** Every tool call appends a JSON line to `logs/audit.jsonl`
  (`timestamp, tool, path, duration_ms, ok/error`), so you can see exactly what
  the server did.

## Security warnings

- **No-auth mode = tunnel-URL secrecy only.** There is no authentication on the
  server. Anyone who obtains the public URL can reach your local server and, via
  the allowed roots, read or edit the files you exposed — including running
  commands. Use a short-lived tunnel, treat the URL as a secret, and tear it
  down when done.
- **Run only on your own machine.** Do not deploy this on a shared host or a
  server exposed to untrusted networks. It is a personal-development tool.
- **Read the code before running.** It is deliberately small (one file:
  `server/codex_relay_mcp.py`). Skim it, understand the safety rails, and
  adjust the allowed roots before you point a tunnel at it.

## E2E evidence

Verified end to end on 2026-12-13 (ChatGPT Plus account, Windows local
project, named tunnel):

- **Real quota exhaustion, not simulated.** Baseline usage read before the
  test: 5-hour Codex/Work limit at **0% remaining**, weekly at 27%.
- **Plugin mounting worked on Plus.** ChatGPT Plugins → Add custom MCP
  server → no-auth endpoint → Create as a plugin. Tool discovery listed all
  five tools — Write: `batch_edit_files`, `run_command`; Read: `list_tree`,
  `read_file`, `search_text`. No Developer mode toggle was needed, and the
  write tools were not plan-gated on this account.
- **Dot took over and finished the task.** Given a seeded project with an
  unimplemented function and a failing test, and explicitly forbidden from
  creating or continuing any Work/Codex task, Dot used only the plugin
  tools: read the spec, edited the code, ran the test suite
  (`ALL_TESTS_PASSED`), checked the diff, and committed a single file.
  Fifteen tool calls over about two minutes; no confirmation prompts
  appeared in the Dot conversation, and the activity panel showed no new
  Work/Codex task.
- **Independently re-checked.** The commit, clean working tree, and test
  result were verified directly on disk; the server audit log gained
  exactly those fifteen calls, with a pre-write backup recorded.
- **Codex pool untouched.** Usage re-read afterwards: 5-hour limit still
  0% remaining, weekly still 27% — identical to baseline.

## Known limitations

- **Write-tool plan gating varies per account.** Verified working on one
  Plus account (see E2E evidence); see caveat 3 above — your Plugins page
  is the source of truth for your account.
- **Dot's allowance is a temporary expansion.** See caveat 2 above; do not
  plan around it as a permanent or unlimited pool.
- **Random tunnel URLs change every run.** A `trycloudflare.com` URL is
  different each time you start a tunnel, so the plugin endpoint has to be
  updated (or the plugin recreated, depending on what the Plugins UI allows).
  A *named* tunnel with a persistent hostname avoids that churn.
- **Shares the default port with its sister project.** Both relays default to
  `127.0.0.1:8765`; run one at a time on the same machine.
- **Personal / no-auth only for now.** There is no multi-user or OAuth story yet
  (see Roadmap).

## Sister project: antigravity-relay

Codex Relay is the sibling of
[antigravity-relay](https://github.com/nyboyscn-del/antigravity-relay), which
solves the mirror-image problem: when **Antigravity's** quota runs out,
**Gemini web** takes over the same local project through the same kind of MCP
server. The server core (five tools, allowed roots, sensitive-file blocking,
pre-write backups, audit log) is shared between the two projects; what differs
is the driver and the quota pool — Gemini web's separate pool there, Dot's own
layer here. That is also why this server still accepts the legacy
`GEMINI_HANDS_*` environment variables as fallbacks.

## Roadmap

- **OAuth 2.1 PKCE + DCR** for real authentication instead of tunnel-URL secrecy.
- **Named-tunnel guide** with a persistent hostname so the plugin URL is stable.

## Changelog

See [CHANGELOG.md](CHANGELOG.md).

## Layout

```
codex-relay/
├── README.md
├── CHANGELOG.md
├── CONTRIBUTING.md
├── LICENSE
├── requirements.txt          # mcp>=2,<3
├── .env.example              # CODEX_RELAY_ALLOWED_ROOTS / _HOSTS / _TUNNEL_TARGET reference
├── server/
│   └── codex_relay_mcp.py    # the whole MCP server (Streamable HTTP, 127.0.0.1:8765/mcp)
├── sample_project/           # default ALLOWED_ROOT + negative-test fixtures
│   ├── README.md
│   ├── .env                  # dummy secret — server must block it
│   └── src/
│       ├── main.py           # contains CODEX_RELAY_SMOKE_MARKER
│       └── util.py
├── scripts/
│   ├── run_server.sh         # start server (ALLOWED_ROOTS / ALLOWED_HOSTS)
│   ├── run_server_win.ps1    # Windows start script
│   ├── run_tunnel.sh         # cloudflared quick tunnel -> /mcp
│   ├── smoke_test.py         # read-only smoke -> smoke_results.txt
│   └── full_test.py          # full 5-tool suite -> full_test_results.txt
├── logs/
│   └── audit.jsonl           # per-call audit trail (appended)
└── venv2/                    # local virtualenv (mcp 2.x SDK)
```

## License

MIT. See [LICENSE](LICENSE).

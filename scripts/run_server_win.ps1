# Codex Relay — start the MCP server on Windows (read + write tools).
# Listens on 127.0.0.1:8765 at endpoint /mcp (Streamable HTTP).
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Sample = Join-Path $Root "sample_project"

# Allowed roots: primary CODEX_RELAY_ALLOWED_ROOTS, legacy
# GEMINI_HANDS_ALLOWED_ROOTS accepted as fallback, else the bundled sample.
# Set it to your real Codex project (comma-separated absolute paths), e.g.:
#   $env:CODEX_RELAY_ALLOWED_ROOTS = "C:\path\to\your-codex-project"
if (-not $env:CODEX_RELAY_ALLOWED_ROOTS -and $env:GEMINI_HANDS_ALLOWED_ROOTS) {
    $env:CODEX_RELAY_ALLOWED_ROOTS = $env:GEMINI_HANDS_ALLOWED_ROOTS
}
if (-not $env:CODEX_RELAY_ALLOWED_ROOTS) {
    $env:CODEX_RELAY_ALLOWED_ROOTS = $Sample
}

# Public tunnel hostname allowed through the server's DNS-rebinding / origin
# checks. Read from the process environment so no tunnel URL is hardcoded.
#   $env:CODEX_RELAY_ALLOWED_HOSTS = "<your-tunnel-domain>.trycloudflare.com"
# (legacy GEMINI_HANDS_ALLOWED_HOSTS accepted as fallback)
if (-not $env:CODEX_RELAY_ALLOWED_HOSTS -and $env:GEMINI_HANDS_ALLOWED_HOSTS) {
    $env:CODEX_RELAY_ALLOWED_HOSTS = $env:GEMINI_HANDS_ALLOWED_HOSTS
}

# Prefer venv2 (mcp 2.x), fall back to venv.
$Py = Join-Path $Root "venv2\Scripts\python.exe"
if (-not (Test-Path $Py)) {
    $Py = Join-Path $Root "venv\Scripts\python.exe"
}
$Server = Join-Path $Root "server\codex_relay_mcp.py"
Write-Host "Starting codex-relay MCP server on http://127.0.0.1:8765/mcp"
Write-Host "ALLOWED_ROOTS=$env:CODEX_RELAY_ALLOWED_ROOTS"
Write-Host "ALLOWED_HOSTS=$env:CODEX_RELAY_ALLOWED_HOSTS"
& $Py $Server

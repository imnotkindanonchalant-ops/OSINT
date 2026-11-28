# Install

Agent-executable. Run these in order, from the cloned directory. Windows PowerShell.

## 1. Clone

git clone https://github.com/USER/argusOSINT.git "$HOME\argusOSINT"
cd "$HOME\argusOSINT"If the directory already exists, skip to step 2.

## 2. Bootstrap
powershell -ExecutionPolicy Bypass -File .\setup.ps1

Builds `.venv`, clones 11 engines into `repos/`, installs dependencies, and pulls subfinder, httpx and exiftool when Go or winget are present. Prints `ready N failed M`. Failures are per-tool and non-fatal.

## 3. Register
powershell -ExecutionPolicy Bypass -File .\install.ps1

Adds the MCP server to every agent found on the machine (Claude Code, OpenCode, Codex CLI) and copies `SKILL.md` into the Claude skills directory. Restart any open session afterwards.

## 4. Verify
python .\mcp\server.py

Type one line and press enter:
{"jsonrpc":"2.0","id":1,"method":"tools/list"}

A JSON array of 11 tool names means the server is live. Ctrl-C to exit.

## 5. Optional

- Instagram: copy `config\sessionid.example.txt` to `config\sessionid.txt`, paste a `sessionid` cookie from a burner account.
- Google Vision for greverse: set `GOOGLE_APPLICATION_CREDENTIALS` to a service-account JSON path.

## Report back

Summarise: tools registered, `ready N` count, which of subfinder/httpx/exiftool are present, and any failed repos by name.
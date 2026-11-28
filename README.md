# argusOSINT

An OSINT skill for coding agents. Install once, then Claude Code, Codex CLI and OpenCode can enumerate identities, resolve phones and IPs, recon domains, read image metadata and capture a target's IP through a lure link.

Windows / PowerShell. Python 3.10+, Git.

## Install as a skill

Paste this to your agent:

> clone https://github.com/dev-abdxllah/argusOSINT to ~/argusOSINT and follow INSTALL.md

Or by hand:

    git clone https://github.com/dev-abdxllah/argusOSINT.git "$HOME\argusOSINT"
    cd "$HOME\argusOSINT"
    powershell -ExecutionPolicy Bypass -File .\setup.ps1
    powershell -ExecutionPolicy Bypass -File .\install.ps1

## Tools

| Tool | Covers |
| --- | --- |
| `osint_suite` | classify and fan out |
| `username_scan` | 3000+ sites |
| `email_scan` | 120 sites + domain harvest |
| `phone_scan` | carrier, line type |
| `ip_scan` | geo, ASN, whois, ports |
| `domain_scan` | subdomains, hosts, tech |
| `image_scan` | EXIF |
| `dorks` | search URLs |
| `ipgrab_start` / `_hits` / `_stop` | live IP and location capture |

## IP capture

`ipgrab_start` returns a public link. Send it to the target as something they would open. Every open records IP, ISP, ASN, city and coordinates. See `docs/IPGRAB.md`.

## Console

`.\argus.cmd` opens a red terminal grid over the same engines plus 13 browser deep-links. Optional; the skill works without it.

## Credentials

- `config/sessionid.txt` - Instagram cookie, toutatis only
- `GOOGLE_APPLICATION_CREDENTIALS` - Vision key, greverse only

## Limits

See `docs/TOOLS.md`. IP location is city-level at best, never a street address. Several upstream engines are flaky by nature; the suite reports failures and continues.

## Licence

MIT
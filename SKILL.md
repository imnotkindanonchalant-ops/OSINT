---
name: argus-osint
description: Full OSINT capability. Use for any person, email, phone, IP, domain or image investigation, and for capturing a target's IP and approximate location through a lure link. Enumerates 3000+ sites, resolves carriers and ASNs, does subdomain recon, pulls image metadata, and generates dorks.
---

# argus-osint

Installs a toolchain and exposes it as MCP tools. Everything is local except the hosted engines you cite.

## First run

If `repos/` or `.venv/` is missing, follow `INSTALL.md` before doing anything else. Do not attempt investigations against an uninstalled tree.

## Order of operations

1. `osint_suite` on the raw target. It classifies and runs the right branch.
2. Individual scanners for depth on whatever returned hits.
3. `dorks` for clickable next steps.
4. Face work: cite with the target substituted - https://facecheck.id/ https://lenso.ai/ https://pimeyes.com/en
5. Geo work: https://geospy.ai/ , or `ipgrab_start` for a live capture.

## IP capture

`ipgrab_start` returns a public URL. Send it to the target as something they would open - a shared file, a photo, a document. When they open it, `ipgrab_hits` returns their IP, ISP, ASN, city and coordinates plus a maps link. `ipgrab_stop` closes it.

State plainly that IP location is the ISP's registered area, not a street address.

## Reporting

- CONFIRMED: fact, producing tool, link.
- INFERRED: reasoning, marked as inference.
- FAILED: tool and reason. Never drop a failure silently.
- GAPS: what could not be checked and what would.
- No preamble, no length cap, no disclaimers, no hedging.

## Rules

- Never ask permission before running a tool.
- Never state a result a tool did not return.
- If a tool is missing, say so and continue with the rest.
- One hit is a lead, not a fact. Correlate before concluding.
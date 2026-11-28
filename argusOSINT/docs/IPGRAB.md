# IP capture

## Use
powershell -ExecutionPolicy Bypass -File .\tools\ipgrab.ps1 -Title "holiday photos" -Tunnel

Requires `cloudflared` on PATH (`winget install Cloudflare.cloudflared`). The script prints a `trycloudflare.com` link. Send it. Every open prints IP, ISP, ASN, city and coordinates to the console and appends to `out\ipgrab_*.log`.

Via MCP: `ipgrab_start` with `title` and `body`, then `ipgrab_hits`, then `ipgrab_stop`.

## What the hit gives

- Public IP
- ISP, ASN, org
- Country, region, city
- Lat/lon and a maps link
- Proxy / hosting / mobile flags
- User agent

## What it does not give

IP location is the ISP's registered area. It is not a street address. Accuracy runs from roughly city-level on home broadband to useless on mobile carriers and CGNAT, where thousands of users share one address. VPN or proxy means you get the exit node. Say so rather than implying precision.

## Making the link land

- Match the story to the recipient. A "shared folder" to a colleague, "the photos from last night" to a friend.
- One-line body beats a wall of text.
- Keep it up while you wait; the tunnel dies with the process.
- Trycloudflare links are random and look sketchy to technical people. Buy a cheap domain and use a named tunnel if that matters.
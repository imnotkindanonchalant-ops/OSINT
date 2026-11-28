import argparse, json, os, subprocess, sys, threading, urllib.request
from datetime import datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "out")
STATE = os.path.join(OUT, "ipgrab_state.json")
PIXEL = bytes.fromhex("474946383961010001008000000000ffffff21f90401000000002c00000000010001000002024401003b")

PAGE = """<!doctype html><html><head><meta charset=utf-8>
<meta name=viewport content="width=device-width,initial-scale=1">
<title>{title}</title><style>
body{{margin:0;font:16px/1.6 system-ui,sans-serif;background:#0d0d0f;color:#eee;display:grid;place-items:center;min-height:100vh}}
.c{{max-width:520px;padding:40px;border:1px solid #2a2a2e;border-radius:14px;background:#141417}}
h1{{margin:0 0 10px;font-size:20px;color:#e5484d}}p{{margin:0;color:#9a9aa2}}
.b{{margin-top:22px;padding:12px 18px;background:#e5484d;color:#fff;border-radius:8px;display:inline-block;text-decoration:none}}
</style></head><body><div class=c><h1>{title}</h1><p>{body}</p><a class=b href="/">Open</a></div>
<img src="/p.gif" width=1 height=1 alt=""></body></html>"""

def geo(ip):
    try:
        return json.load(urllib.request.urlopen("http://ip-api.com/json/%s?fields=status,country,regionName,city,isp,org,as,lat,lon,mobile,proxy,hosting" % ip, timeout=8))
    except Exception:
        return {}

class H(BaseHTTPRequestHandler):
    title = "Shared file"
    body = "Click to view."
    log = None
    def log_message(self, *a): pass
    def do_GET(self):
        if self.path.startswith("/p.gif"):
            self.send_response(200); self.send_header("Content-Type","image/gif"); self.end_headers(); self.wfile.write(PIXEL); return
        ip = (self.headers.get("X-Forwarded-For") or self.client_address[0]).split(",")[0].strip()
        ua = self.headers.get("User-Agent","")
        g = geo(ip)
        now = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        block = ["", "[HIT] " + now, "  ip      " + ip, "  ua      " + ua[:110]]
        if g.get("status") == "success":
            block += ["  geo     %s / %s / %s" % (g.get("country"), g.get("regionName"), g.get("city")),
                      "  isp     " + str(g.get("isp")), "  asn     " + str(g.get("as")),
                      "  coords  %s,%s" % (g.get("lat"), g.get("lon")),
                      "  maps    https://maps.google.com/?q=%s,%s" % (g.get("lat"), g.get("lon")),
                      "  flags   mobile=%s proxy=%s hosting=%s" % (g.get("mobile"), g.get("proxy"), g.get("hosting"))]
        else:
            block.append("  geo     unavailable")
        text = "\n".join(block)
        print(text, flush=True)
        if self.log:
            open(self.log, "a", encoding="utf-8").write(text + "\n")
        html = PAGE.format(title=self.title, body=self.body).encode()
        self.send_response(200); self.send_header("Content-Type","text/html; charset=utf-8"); self.end_headers(); self.wfile.write(html)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", type=int, default=8080)
    ap.add_argument("--title", default="Shared file")
    ap.add_argument("--body", default="Click to view.")
    ap.add_argument("--tunnel", action="store_true")
    a = ap.parse_args()

    os.makedirs(OUT, exist_ok=True)
    H.title, H.body = a.title, a.body
    H.log = os.path.join(OUT, "ipgrab_" + datetime.now().strftime("%Y%m%d_%H%M%S") + ".log")
    srv = ThreadingHTTPServer(("0.0.0.0", a.port), H)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    print("  listening on :%d" % a.port, flush=True)

    url = "http://localhost:%d" % a.port
    if a.tunnel:
        try:
            p = subprocess.Popen(["cloudflared","tunnel","--url",url], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
            for line in p.stdout:
                if "trycloudflare.com" in line:
                    for tok in line.split():
                        if tok.startswith("https://"):
                            url = tok.strip()
                            print("  PUBLIC " + url, flush=True)
                            break
                    break
        except FileNotFoundError:
            print("  cloudflared missing - local only", flush=True)

    json.dump({"url": url, "port": a.port, "log": H.log, "pid": os.getpid()}, open(STATE, "w"))
    print("  log " + H.log, flush=True)
    print("  ctrl-c to stop", flush=True)
    try:
        while True: threading.Event().wait(1)
    except KeyboardInterrupt:
        pass

main()
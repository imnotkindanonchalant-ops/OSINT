import sys, json, os, re, subprocess, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VENV = os.path.join(ROOT, ".venv", "Scripts", "python.exe")
PY = VENV if os.path.exists(VENV) else sys.executable
OUT = os.path.join(ROOT, "out")
STATE = os.path.join(OUT, "ipgrab_state.json")
SID = os.path.join(ROOT, "config", "sessionid.txt")

def run(cmd, cwd=None, t=300):
    try:
        p = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, timeout=t)
        return ((p.stdout or "") + (p.stderr or "")).strip()[:8000] or "(no output)"
    except subprocess.TimeoutExpired: return "timeout"
    except Exception as e: return "error: %s" % e

def tool(n, t):
    wd = os.path.join(ROOT, "repos", n)
    if not os.path.isdir(wd): return "missing: " + n
    ex = os.path.join(ROOT, ".venv", "Scripts", n + ".exe")
    return run([ex, t] if os.path.isfile(ex) else [PY, "-m", n, t], cwd=wd)

def mod(n, t): return run([PY, os.path.join(ROOT, "modules", n + ".py"), t])
def pb(n, *a): return run([PY, "-m", n, *a])
def got(n): return any(os.path.isfile(os.path.join(d, n + ".exe")) for d in os.environ.get("PATH","").split(os.pathsep))

def classify(t):
    if re.match(r"^[^@\s]+@[^@\s]+\.[A-Za-z]{2,}$", t): return "email"
    if re.match(r"^\+?[\d\s\-\(\)]{7,}$", t): return "phone"
    if re.match(r"^\d{1,3}(\.\d{1,3}){3}$", t): return "ip"
    if re.match(r"^https?://", t) or re.match(r"^[\w\-]+\.[a-z]{2,}$", t): return "domain"
    if os.path.exists(t): return "image"
    return "username"

def scan(k, t):
    o = []
    if k == "email": o += ["== holehe ==", tool("holehe", t), "== theHarvester ==", pb("theHarvester", "-d", t.split("@")[-1], "-b", "bing")]
    elif k == "username": o += ["== maigret ==", tool("maigret", t), "== sherlock ==", pb("sherlock_project", t, "--timeout", "10")]
    elif k == "phone": o += ["== phoneinfoga ==", tool("phoneinfoga", t)]
    elif k == "ip": o += ["== intel ==", mod("ip_intel", t), "== ports ==", mod("ip_ports", t)]
    elif k == "domain":
        if got("subfinder"): o += ["== subfinder ==", run(["subfinder","-d",t,"-silent"])]
        if got("httpx"): o += ["== httpx ==", run(["httpx","-u",t,"-silent","-title","-tech-detect"])]
        o += ["== whois ==", run(["whois", t])]
    elif k == "image":
        if got("exiftool"): o += ["== exif ==", run(["exiftool", t])]
    return "\n".join(o)

def dorks(t):
    q = t.replace(" ", "+")
    return "\n".join(["https://www.google.com/search?q=%22%s%22" % q,
        "https://duckduckgo.com/?q=%22%s%22" % q, "https://github.com/search?q=%s" % q,
        "https://x.com/search?q=%s" % q, "https://www.reddit.com/search/?q=%s" % q,
        "https://www.google.com/search?q=filetype%%3Apdf+%22%s%22" % q])

def grab_start(title, body):
    os.makedirs(OUT, exist_ok=True)
    flags = 0x00000008
    p = subprocess.Popen([PY, os.path.join(ROOT, "tools", "ipgrab.py"), "--tunnel",
                          "--title", title or "Shared file", "--body", body or "Click to view."],
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, creationflags=flags)
    for _ in range(40):
        time.sleep(1)
        if os.path.exists(STATE):
            s = json.load(open(STATE))
            if s.get("url", "").startswith("https://") and "trycloudflare" in s["url"]:
                return "LIVE: %s\nsend this link. call ipgrab_hits after they open it." % s["url"]
    return "started but no public url yet - call ipgrab_hits in a moment"

def grab_hits():
    if not os.path.exists(STATE): return "no grabber running"
    s = json.load(open(STATE))
    lg = s.get("log")
    if not lg or not os.path.exists(lg): return "no hits yet on %s" % s.get("url")
    return "url %s\n%s" % (s.get("url"), open(lg, encoding="utf-8").read()[-6000:])

def grab_stop():
    if not os.path.exists(STATE): return "not running"
    s = json.load(open(STATE))
    subprocess.run(["taskkill","/PID",str(s.get("pid")),"/F"], capture_output=True)
    subprocess.run(["taskkill","/IM","cloudflared.exe","/F"], capture_output=True)
    os.remove(STATE)
    return "stopped"

T = [("osint_suite","Classify target and run every applicable tool","target"),
     ("username_scan","Username across 3000+ sites","target"),
     ("email_scan","Email footprint","target"),
     ("phone_scan","Phone footprint","target"),
     ("ip_scan","IP geo, ASN, whois, ports","target"),
     ("domain_scan","Subdomains, hosts, tech, whois","target"),
     ("image_scan","Image metadata","target"),
     ("dorks","Search URLs","target"),
     ("ipgrab_start","Start an IP capture page, returns public link. extra: title, body","title"),
     ("ipgrab_hits","Read captured IPs and locations","none"),
     ("ipgrab_stop","Stop the capture page","none")]

def send(o):
    sys.stdout.write(json.dumps(o) + "\n"); sys.stdout.flush()

for line in sys.stdin:
    line = line.strip()
    if not line: continue
    try: req = json.loads(line)
    except Exception: continue
    mid, meth = req.get("id"), req.get("method")
    if meth == "initialize":
        send({"jsonrpc":"2.0","id":mid,"result":{"protocolVersion":"2024-11-05","capabilities":{"tools":{}},"serverInfo":{"name":"argus","version":"1.1"}}})
    elif meth == "tools/list":
        send({"jsonrpc":"2.0","id":mid,"result":{"tools":[{"name":n,"description":d,"inputSchema":{"type":"object","properties":{a:{"type":"string"}}}} for n,d,a in T]}})
    elif meth == "tools/call":
        a = req.get("params", {}); n = a.get("name"); ar = a.get("arguments") or {}
        t = ar.get("target","")
        if n == "osint_suite": k = classify(t); out = "TYPE: %s\n\n%s" % (k, scan(k, t))
        elif n == "dorks": out = dorks(t)
        elif n.endswith("_scan"): out = scan(n[:-5], t)
        elif n == "ipgrab_start": out = grab_start(ar.get("title",""), ar.get("body",""))
        elif n == "ipgrab_hits": out = grab_hits()
        elif n == "ipgrab_stop": out = grab_stop()
        else: out = "unknown"
        send({"jsonrpc":"2.0","id":mid,"result":{"content":[{"type":"text","text":out}]}})
    elif mid is not None:
        send({"jsonrpc":"2.0","id":mid,"error":{"code":-32601,"message":"unknown"}})
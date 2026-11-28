import sys, socket, json, re, urllib.request
ip = sys.argv[1]
def L(t): print("  " + t)
L("target   " + ip)
try: L("rdns     " + socket.gethostbyaddr(ip)[0])
except Exception: L("rdns     (none)")
try:
    g = json.load(urllib.request.urlopen("http://ip-api.com/json/%s?fields=status,country,regionName,city,isp,org,as,asname,lat,lon,proxy,hosting" % ip, timeout=10))
except Exception as e:
    g = {"status":"fail","error":str(e)}
if g.get("status") == "success":
    L("country  %s / %s / %s" % (g.get("country"), g.get("regionName"), g.get("city")))
    L("isp      " + str(g.get("isp"))); L("org      " + str(g.get("org")))
    L("asn      %s %s" % (g.get("as"), g.get("asname")))
    L("coords   %s,%s" % (g.get("lat"), g.get("lon")))
    L("maps     https://maps.google.com/?q=%s,%s" % (g.get("lat"), g.get("lon")))
    L("flags    proxy=%s hosting=%s" % (g.get("proxy"), g.get("hosting")))
else: L("geo      " + str(g.get("error")))
def q(s_, t_):
    try:
        s = socket.create_connection((s_, 43), timeout=8); s.sendall((t_ + "\r\n").encode())
        b = b""
        while True:
            d = s.recv(4096)
            if not d: break
            b += d
        s.close(); return b.decode(errors="replace")
    except Exception: return ""
print(); L("-- whois --")
rt = q("whois.iana.org", ip)
m = re.search(r"refer:\s*(\S+)", rt)
for l in (q(m.group(1), ip) if m else rt).splitlines():
    if l.strip() and not l.startswith(("%","#")): L(l)
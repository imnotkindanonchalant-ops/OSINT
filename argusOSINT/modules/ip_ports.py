import sys, socket, concurrent.futures
ip = sys.argv[1]
P = [21,22,23,25,53,80,110,135,139,143,443,445,587,993,995,1433,1521,2049,3306,3389,5432,5900,6379,8080,8443,8888,9000,9200,27017]
def sc(p):
    s = socket.socket(); s.settimeout(1.2)
    try:
        if s.connect_ex((ip,p)) == 0:
            try: s.settimeout(1.0); b = s.recv(48)
            except Exception: b = b""
            return (p, b[:40].decode(errors="replace").strip())
    except Exception: pass
    finally: s.close()
    return None
print("  scanning " + ip)
h = []
with concurrent.futures.ThreadPoolExecutor(max_workers=32) as ex:
    for x in ex.map(sc, P):
        if x: h.append(x)
if not h: print("  no common ports open")
for p,b in sorted(h): print("  OPEN %-6d %s" % (p,b))
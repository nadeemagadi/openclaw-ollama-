#!/usr/bin/env python3
import json, re, glob, sys
OUTDIR = sys.argv[1] if len(sys.argv) > 1 else "/root/.openclaw/agents/jobbot/workspace"
jobs = []
for f in sorted(glob.glob(OUTDIR + "/run*.json")):
    try:
        j = json.load(open(f))
    except Exception:
        continue
    s = json.dumps(j)
    for m in re.finditer(r'<a[^>]*href=[\"\\\']([^\"\\\']+)[\"\\\'][^>]*>([^<]{5,200})</a>', s, re.I):
        href, title = m.groups()
        if len(title.split()) > 1 and any(k in title.lower() for k in ("engineer", "developer", "software", "backend", "frontend", "full-stack")):
            jobs.append({"title": title.strip(), "url": href, "source": f})
out = []
seen = set()
for jn in jobs:
    if jn["url"] in seen:
        continue
    seen.add(jn["url"])
    out.append(jn)
open(f"{OUTDIR}/latest_jobs.json", "w").write(json.dumps({"jobs": out}, indent=2))
print(json.dumps({"jobs": out}, indent=2))


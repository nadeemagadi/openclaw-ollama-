#!/usr/bin/env bash
set -euo pipefail
OUTDIR=/root/.openclaw/agents/jobbot/workspace
mkdir -p "$OUTDIR"
API_KEY=${FIRECRAWL_API_KEY:-fc-4215780f79c745d592e6ea8f2feaac03}
URLS=(
  "https://remoteok.com/remote-dev-jobs"
  "https://weworkremotely.com/categories/remote-programming-jobs"
  "https://www.indeed.com/jobs?q=software+engineer&l="
  "https://stackoverflow.com/jobs?q=software+engineer"
)
i=0
for u in "${URLS[@]}"; do
  echo "Scraping: $u" >&2
  curl -sS -X POST "https://api.firecrawl.dev/v2/scrape" \
    -H "Authorization: Bearer $API_KEY" \
    -H "Content-Type: application/json" \
    -d "{\"url\": \"$u\"}" > "$OUTDIR/run${i}.json" || true
  i=$((i+1))
  sleep 1
done
python3 /app/scripts/firecrawl_extract.py "$OUTDIR" > "$OUTDIR/parsed_jobs.json" || true
cp "$OUTDIR/parsed_jobs.json" "$OUTDIR/pending_$(date +%s).json"
echo "Wrote $OUTDIR/parsed_jobs.json and pending snapshot."


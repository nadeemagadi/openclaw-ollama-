#!/usr/bin/env bash
set -euo pipefail
OUTDIR=/root/.openclaw/agents/jobbot/workspace
mkdir -p "$OUTDIR"
PROMPT="Search for software engineer jobs matching my profile, shortlist up to 5, and for each produce a tailored cover letter and CV update. Return JSON with jobs array. Use the 'browse' skill to open job sites and extract title, company, url, and description."
openclaw agent --agent jobbot --message "$PROMPT" --json > "$OUTDIR/latest_run.json" || true
cp "$OUTDIR/latest_run.json" "$OUTDIR/pending_$(date +%s).json"


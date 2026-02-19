#!/usr/bin/env bash
set -euo pipefail
echo "LeadAgent: Starting orchestration run..."
# 1) Run scraper (uses browse)
echo "LeadAgent: invoking scraper agent..."
openclaw agent --agent scraper --message "Scrape job boards for new Software Engineer roles (remote preferred). Return JSON list." --json > /root/.openclaw/agents/lead/workspace/scrape_out.json || true

# 2) Run shortlist agent to filter and score
echo "LeadAgent: invoking shortlist agent..."
openclaw agent --agent shortlist --message "Shortlist and score the scraped jobs in /root/.openclaw/agents/lead/workspace/scrape_out.json, return top 5." --json > /root/.openclaw/agents/lead/workspace/shortlist.json || true

# 3) Run resume agent to prepare tailored resume/cover letters
echo "LeadAgent: invoking resume agent..."
openclaw agent --agent resume --message "Given shortlist file /root/.openclaw/agents/lead/workspace/shortlist.json, produce tailored cover letters and CV edits for each job (dry-run)." --json > /root/.openclaw/agents/lead/workspace/resume_outputs.json || true

# 4) Send to arbiter for manual approval step
echo "LeadAgent: requesting human approval via arbiter..."
openclaw agent --agent arbiter --message "Please review /root/.openclaw/agents/lead/workspace/resume_outputs.json and mark which jobs to apply to (manual step)." --json > /root/.openclaw/agents/lead/workspace/arbiter_review.json || true

echo "LeadAgent: run complete. Outputs in /root/.openclaw/agents/lead/workspace/"


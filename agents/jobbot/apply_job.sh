#!/usr/bin/env bash
set -euo pipefail
FILE=${1:-}
JOB_INDEX=${2:-0}
DRY_RUN=${3:-1}
if [ -z "$FILE" ]; then
  echo "Usage: $0 <pending_json> [job_index] [dry_run=1]"
  exit 1
fi
JOB=$(jq -r ".jobs[$JOB_INDEX] | @json" "$FILE")
if [ "$DRY_RUN" -eq 1 ]; then
  echo "DRY RUN — would apply:"
  echo "$JOB"
  exit 0
fi
openclaw agent --agent jobbot --message "Please apply to this job: $JOB" --deliver || true


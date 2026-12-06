#!/usr/bin/env bash
set -euo pipefail

PROJECT="customer-evolution"
LOCATION="europe-southwest1"

for f in sql/*.sql; do
  echo "Deploying $f"
  bq query --project_id="$PROJECT" --location="$LOCATION" --use_legacy_sql=false < "$f"
done
echo "Done."
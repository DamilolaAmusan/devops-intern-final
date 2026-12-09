#!/bin/bash
set -euo pipefail

URL="http://localhost:8080/healthz"

HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" --max-time 3 "$URL" || true)

if [[ "$HTTP_STATUS" == "200" ]]; then
    echo "Health check passed: Application is healthy (HTTP $HTTP_STATUS)"
    exit 0
else
    echo "Health check failed: Application is unhealthy (HTTP $HTTP_STATUS)"
    exit 1
fi

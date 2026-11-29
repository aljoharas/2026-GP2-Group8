#!/usr/bin/env bash
# Starts the recommender (private) and then the Node API (public).
# If either process exits, the container exits so the host restarts it.
set -euo pipefail

# Firebase Admin reads backend/serviceAccountKey.json. On Render it's uploaded as a
# Secret File, which appears at /etc/secrets/serviceAccountKey.json.
if [ -f /etc/secrets/serviceAccountKey.json ]; then
  cp /etc/secrets/serviceAccountKey.json /app/backend/serviceAccountKey.json
fi

cd /app/backend/recommender
python -m uvicorn main:app --host 127.0.0.1 --port 8000 &

# Wait for the recommender to finish loading before Node starts taking requests
for _ in $(seq 1 90); do
  python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health', timeout=2)" 2>/dev/null && break
  sleep 1
done

cd /app/backend
node index.js &

wait -n
exit 1

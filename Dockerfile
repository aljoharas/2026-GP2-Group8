# One container for the whole backend: the Node API (public, on $PORT) and the
# Python recommender (private, on 127.0.0.1:8000, reachable only from Node).

FROM node:24-bookworm-slim AS node

FROM python:3.11-slim-bookworm

# Node runtime from the official image (same Debian base, so the binary runs as is)
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm

WORKDIR /app

# Python dependencies first, so code changes don't reinstall them
COPY backend/recommender/requirements.txt backend/recommender/requirements.txt
RUN pip install --no-cache-dir -r backend/recommender/requirements.txt

# Node dependencies
COPY backend/package.json backend/package-lock.json backend/
RUN cd backend && npm ci --omit=dev

# Code, and the archetype model the recommender loads (models/archetype_model.json)
COPY backend backend
COPY models models
COPY start.sh start.sh

ENV NODE_ENV=production \
    PYTHONUNBUFFERED=1 \
    RECOMMENDER_URL=http://127.0.0.1:8000

CMD ["bash", "start.sh"]

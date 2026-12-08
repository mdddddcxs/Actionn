FROM node:22-bookworm-slim
ENV NEXT_TELEMETRY_DISABLED=1
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates git python3 && rm -rf /var/lib/apt/lists/*
COPY package.json package-lock.json ./
RUN npm ci --include=dev --no-audit --no-fund
COPY . .
RUN python3 scripts/github-snapshot.py && npm run build && mkdir -p private/media
ENV NODE_ENV=production
EXPOSE 3000
CMD ["node", "scripts/portable/run-local.mjs"]

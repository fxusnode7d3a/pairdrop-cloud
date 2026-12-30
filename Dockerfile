FROM node:22-slim
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /app
RUN git clone --depth 1 https://github.com/schlagmichdoch/pairdrop.git . \
 && npm ci --omit=dev --no-audit --no-fund
ENV NODE_ENV=production
ENV PORT=8080
EXPOSE 8080
# PairDrop reads PORT or defaults to 3000; pass --port=$PORT explicitly if needed
CMD ["sh", "-c", "PORT=${PORT:-8080} node index.js"]

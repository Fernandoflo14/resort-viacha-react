FROM node:24-bookworm-slim AS deps
WORKDIR /app
COPY package*.json ./
RUN apt-get update && apt-get install -y --no-install-recommends python3 make g++ \
    && npm ci --no-audit --no-fund \
    && rm -rf /var/lib/apt/lists/*

FROM deps AS build
COPY frontend ./frontend
RUN npm run build

FROM node:24-bookworm-slim AS frontend
WORKDIR /app
ENV NODE_ENV=production
COPY package.json ./
COPY frontend/server.js ./frontend/
COPY backend/shared/static.js ./backend/shared/
COPY --from=build /app/frontend/dist ./frontend/dist
USER node
EXPOSE 3000
CMD ["node", "frontend/server.js"]


# ── Stage 1: shared base with native-build tools ──────────────────────────────
FROM node:22-alpine AS base
RUN apk add --no-cache python3 make g++
RUN corepack enable

# ── Stage 2: install all dependencies (compiles better-sqlite3) ───────────────
FROM base AS deps
WORKDIR /app
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile

# ── Stage 3: build the app ────────────────────────────────────────────────────
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN pnpm build

# ── Stage 4: production-only dependencies (re-compiles better-sqlite3) ────────
FROM base AS prod-deps
WORKDIR /app
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile --prod

# ── Stage 5: final runtime image ──────────────────────────────────────────────
FROM node:22-alpine AS runner
# libstdc++ is required at runtime by the better-sqlite3 native module
RUN apk add --no-cache libstdc++

WORKDIR /app

COPY --from=prod-deps /app/node_modules ./node_modules
COPY --from=builder   /app/build        ./build
COPY --from=builder   /app/drizzle      ./drizzle
COPY scripts/migrate.mjs                ./scripts/migrate.mjs
COPY package.json docker-entrypoint.sh  ./

RUN chmod +x docker-entrypoint.sh

ENV NODE_ENV=production
ENV PORT=3000
EXPOSE 3000

ENTRYPOINT ["./docker-entrypoint.sh"]
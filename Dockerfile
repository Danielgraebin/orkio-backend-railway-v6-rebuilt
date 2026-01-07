# Orkio Backend - Railway-ready Dockerfile (multi-stage)
FROM node:20-alpine AS build
WORKDIR /app

# Install deps (including dev deps needed to compile TypeScript)
COPY package*.json ./
RUN npm ci

# Copy source and build
COPY . .
RUN npm run build

# ---- Runtime image ----
FROM node:20-alpine AS runtime
WORKDIR /app
ENV NODE_ENV=production

COPY package*.json ./
RUN npm ci --omit=dev

# Copy compiled output
COPY --from=build /app/dist ./dist

# (Optional) copy any runtime assets if needed in the future
# COPY --from=build /app/public ./public

EXPOSE 8080
CMD ["node","dist/index.js"]

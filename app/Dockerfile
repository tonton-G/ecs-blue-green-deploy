FROM node:26-alpine

ENV NODE_ENV=production
WORKDIR /app

# Dependency manifests first, so this layer stays cached until they change
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY server.js ./

# Baked in at build time: docker build --build-arg APP_VERSION=v1
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}

# The official image ships an unprivileged "node" user (uid 1000)
USER node

EXPOSE 3000

# Exec form: node is PID 1 and receives SIGTERM directly
CMD ["node", "server.js"]
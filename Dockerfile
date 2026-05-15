# Build stage
FROM node:21-alpine AS builder

WORKDIR /app

# Install dependencies
COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile

# Copy source
COPY public ./public
COPY src ./src
COPY tsconfig.json .
COPY .env .

# Build app with PUBLIC_URL set to root
RUN PUBLIC_URL=/ yarn build

# Runtime stage
FROM node:21-alpine

WORKDIR /app

# Install serve
RUN npm install -g serve

# Copy built app from builder
COPY --from=builder /app/build ./build

# Expose port
EXPOSE 3000

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:3000 || exit 1

# Serve the app
CMD ["serve", "-s", "build", "-l", "3000"]

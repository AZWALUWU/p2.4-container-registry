# Stage 1: Build/Install
FROM node:18-alpine AS builder
WORKDIR /app
COPY app.js .

# Stage 2: Production Run
FROM node:18-alpine
WORKDIR /app
COPY --from=builder /app/app.js .

EXPOSE 3000
CMD ["node", "app.js"]

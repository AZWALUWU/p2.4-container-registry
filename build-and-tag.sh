#!/bin/bash

# Definisikan variabel
REGISTRY="ghcr.io"
USERNAME="username-github-kamu" # GANTI dengan username GitHub Anda (lowercase)
IMAGE_NAME="container-registry-workflow"
VERSION="1.0.0"
GIT_SHA=$(git rev-parse --short HEAD 2>/dev/null || echo "no-git")

FULL_IMAGE_PATH="$REGISTRY/$USERNAME/$IMAGE_NAME"

echo "🔨 Building and Tagging Image..."

# Build dan beri tag sekaligus
docker build -t $FULL_IMAGE_PATH:latest \
             -t $FULL_IMAGE_PATH:$VERSION \
             -t $FULL_IMAGE_PATH:sha-$GIT_SHA .

echo "✅ Build selesai! Image yang terbentuk:"
docker images | grep $IMAGE_NAME

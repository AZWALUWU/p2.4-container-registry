#!/bin/bash

REGISTRY="ghcr.io"
USERNAME="azwaluwu"
IMAGE_NAME="container-registry-workflow"
TAG="latest" # Anda bisa mengganti ini dengan v1.0.0 atau sha-3a2ae6a nanti

FULL_IMAGE_PATH="$REGISTRY/$USERNAME/$IMAGE_NAME:$TAG"

echo "🔄 Pulling image terbaru dari GHCR..."
docker pull $FULL_IMAGE_PATH

echo "🛑 Menghentikan & menghapus container lama jika ada..."
docker rm -f app-production-container 2>/dev/null || true

echo "🚀 Menjalankan container baru di port 3000..."
docker run -d --name app-production-container -p 3000:3000 $FULL_IMAGE_PATH

echo "✅ Verifikasi container yang berjalan:"
docker ps | grep app-production-container

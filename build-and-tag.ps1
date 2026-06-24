$REGISTRY="ghcr.io"
$USERNAME="username-github-kamu" # GANTI dengan username GitHub Anda (lowercase)
$IMAGE_NAME="container-registry-workflow"
$VERSION="1.0.0"
$GIT_SHA=$(git rev-parse --short HEAD).Substring(0,7)

$FULL_IMAGE_PATH="$REGISTRY/$USERNAME/$IMAGE_NAME"

Write-Host "🔨 Building and Tagging Image..." -ForegroundColor Cyan

docker build -t "$FULL_IMAGE_PATH:latest" `
             -t "$FULL_IMAGE_PATH:$VERSION" `
             -t "$FULL_IMAGE_PATH:sha-$GIT_SHA" .

Write-Host "✅ Build selesai! Silakan cek dengan perintah: docker images" -ForegroundColor Green

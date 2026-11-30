#!/bin/bash
# Softcorp Deployment Script for OCI Ubuntu VM (1 GB RAM Safe)
set -e

echo "====================================="
echo " Starting deployment for softcorp..."
echo "====================================="

# Ensure at least 2GB swap is active on 1GB RAM OCI VM
if [ "$(swapon --show | wc -l)" -le 1 ]; then
  echo "0. Ensuring 2GB swapfile is active..."
  if [ ! -f /swapfile ]; then
    sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile
  fi
  sudo swapon /swapfile || true
fi

echo "1. Pulling latest code from Git..."
git pull origin main

echo "2. Installing dependencies (1GB RAM safe)..."
NODE_OPTIONS="--max-old-space-size=768" npm install --no-audit --no-fund --prefer-offline

echo "3. Generating Prisma Client..."
npx prisma generate

echo "4. Synchronizing DB Schema..."
npx prisma db push

echo "5. Building Next.js production bundle (swap-aware)..."
NODE_OPTIONS="--max-old-space-size=1536" npm run build

echo "6. Restarting application with PM2..."
pm2 reload softcorp || pm2 start ecosystem.config.js

echo "====================================="
echo " Deployment complete! Softcorp is live."
echo "====================================="

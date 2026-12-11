#!/usr/bin/env bash
# Injects the CARTO API key from .env into index.html and writes to dist/
# Usage: ./build.sh

set -e

if [ ! -f .env ]; then
  echo "Error: .env file not found. Copy .env.example to .env and add your CARTO API key."
  exit 1
fi

source .env

if [ -z "$CARTO_KEY" ] || [ "$CARTO_KEY" = "your_carto_api_key_here" ]; then
  echo "Error: CARTO_KEY not set in .env. Get your free key at https://carto.com/basemaps/apikey"
  exit 1
fi

mkdir -p dist
sed "s/__CARTO_KEY__/$CARTO_KEY/g" index.html > dist/index.html

echo "Built dist/index.html with CARTO key injected."
echo "To test locally: open dist/index.html in a browser"
echo "To deploy: push the dist/ folder to GitHub Pages"

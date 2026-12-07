#!/usr/bin/env bash
# Construit les 3 variantes (même code) et les déploie sur Firebase Hosting.
set -euo pipefail
cd "$(dirname "$0")/app"
rm -rf build/site
flutter build web --release        --no-web-resources-cdn --base-href /js/             -o build/site/js
flutter build web --release --wasm --no-web-resources-cdn --base-href /wasm/           -o build/site/wasm
flutter build web --release --wasm --no-web-resources-cdn --base-href /wasm-noheaders/ -o build/site/wasm-noheaders
cp ../site-root/index.html build/site/index.html
cd ..
firebase deploy --only hosting

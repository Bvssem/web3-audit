#!/usr/bin/env bash
set -euo pipefail
mkdir -p reports
echo "[*] Running Slither..."
slither contracts/ --exclude-dependencies --json reports/slither.json > reports/slither_stdout.txt 2>&1 || true
slither contracts/ --exclude-dependencies > reports/slither.txt 2>&1 || true
echo "[+] Reports written to reports/"

#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p bin
printf "@00000000\n800002b7\n0202d293\n" > bin/boot.LSB
printf "@00000000\n02029293\n00028067\n" > bin/boot.MSB
yes "00000000" | head -n 8190 >> bin/boot.LSB
yes "00000000" | head -n 8190 >> bin/boot.MSB
cp bin/boot.LSB bin/boot.MSB .
wc -l boot.LSB boot.MSB

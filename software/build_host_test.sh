#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p software/build software/evidence
gcc -O2 -Isoftware/demos/common software/host_test/test_logic.c software/demos/common/demo_logic.c -o software/build/test_logic 2>&1 | tee software/evidence/host_build.log
./software/build/test_logic 2>&1 | tee software/evidence/host_demo.log

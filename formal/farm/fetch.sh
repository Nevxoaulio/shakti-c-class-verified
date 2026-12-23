#!/bin/bash
# Fetch pinned inputs into $HOME: CAD suite (yosys/sby/yices), riscv-formal, project RTL.
set -euo pipefail
OSS_URL="https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-12-20/oss-cad-suite-linux-x64-20261220.tgz"
RF_SHA=c992aa61fdfe0846c5ed90324c596202a1c69b76
PROJ_SHA=${PROJ_SHA:-8d639eacd06fec6c33abc7e7f3de89ac50743095185dabbba20a8481fc92d534}     # shakti-c-class-verified, branch formal-verify (v1.4.0 RTL)
cd "$HOME"
if [ ! -d oss-cad-suite ]; then curl -sSL --retry 8 --retry-all-errors --retry-delay 5 -o oss.tgz "$OSS_URL" && tar xzf oss.tgz && rm oss.tgz; fi
if [ ! -d rf ]; then mkdir rf && curl -sSL --retry 8 --retry-all-errors --retry-delay 5 "https://codeload.github.com/YosysHQ/riscv-formal/tar.gz/$RF_SHA" | tar xz -C rf --strip-components=1; fi
if [ ! -d proj ]; then mkdir proj && curl -sSL --retry 8 --retry-all-errors --retry-delay 5 "https://codeload.github.com/Nevxoaulio/shakti-c-class-verified/tar.gz/$PROJ_SHA" | tar xz -C proj --strip-components=1; fi
source "$HOME/oss-cad-suite/environment"
yosys -V; sby --version; yices-smt2 --version | head -1
ls proj/build/hw/verilog | wc -l

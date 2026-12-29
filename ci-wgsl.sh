#!/usr/bin/env bash
# TEMPORARY, CI test only: compile test/sapp/*.glsl to WGSL and compare the result with
# the known good output from Linux. Usage: ci-wgsl.sh <sokol-shdc> <expected hash>
set -eu
export LC_ALL=C
rm -rf ci-out && mkdir ci-out
n=0
for f in test/sapp/*.glsl; do
    "$1" -i "$f" -o "ci-out/$(basename "$f" .glsl)" -l wgsl -f bare --no-log-cmdline || { echo "FAILED: $f"; exit 1; }
    n=$((n+1))
done
hash=$(cat ci-out/*.wgsl | tr -d '\r' | git hash-object --stdin)
echo "$n shaders, $(ls ci-out/*.wgsl | wc -l | tr -d ' ') WGSL files, hash $hash"
[ "$hash" = "$2" ] && echo "WGSL is identical to Linux" || { echo "WGSL DIFFERS from Linux ($2)"; exit 1; }

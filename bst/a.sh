#!/usr/bin/env bash
set -euo pipefail

for f in in/*; do
  [ -f "$f" ] || continue
  rdmd treap.d < "$f" > /dev/null
done

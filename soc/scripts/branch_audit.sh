#!/usr/bin/env bash
# Read-only audit of remote branch topology. No git state changes.
set -uo pipefail
cd "${REPO:-$HOME/c-class-gh}"
echo "=== fetch (read-only) ==="
git fetch --all --prune 2>&1 | tail -5
echo
echo "=== all branches (sorted by date desc) ==="
git branch -a -v --format='%(committerdate:short)  %(objectname:short)  %(refname:short)  | %(subject)' \
  | sort -r | head -40
echo
echo "=== tags -> commits ==="
git for-each-ref refs/tags --sort=-creatordate \
  --format='%(creatordate:short)  %(objectname:short)  %(refname:short)' | head -25
echo
echo "=== merge-base of edge-ai-soc with each branch ==="
for b in main v2.3.0-pmp-priv112 compliance-bench bench-dev formal-verify linux-boot; do
  if git rev-parse --verify "origin/$b" >/dev/null 2>&1; then
    mb=$(git merge-base HEAD "origin/$b" 2>/dev/null || echo "no merge-base")
    ahead=$(git rev-list --count "origin/$b..HEAD" 2>/dev/null || echo "?")
    behind=$(git rev-list --count "HEAD..origin/$b" 2>/dev/null || echo "?")
    printf "  %-24s  mb=%-10s  ahead=%-4s  behind=%s\n" "$b" "${mb:0:10}" "$ahead" "$behind"
  else
    printf "  %-24s  (not on origin)\n" "$b"
  fi
done
echo
echo "=== local working-tree state ==="
git status --porcelain

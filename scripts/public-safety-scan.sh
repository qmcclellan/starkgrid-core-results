#!/usr/bin/env bash
# Fails if any tracked text file contains private network addresses, internal
# filesystem paths, email addresses or key-like strings.
set -euo pipefail
cd "$(dirname "$0")/.."
patterns=(
  '(^|[^0-9.])10\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}'
  '(^|[^0-9.])192\.168\.[0-9]{1,3}\.[0-9]{1,3}'
  '(^|[^0-9.])172\.(1[6-9]|2[0-9]|3[01])\.[0-9]{1,3}\.[0-9]{1,3}'
  '\.ts\.net'
  '/srv/|/var/lib/|/mnt/|/home/|C:\\'
  '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
  'BEGIN [A-Z ]*PRIVATE KEY'
  '(ghp|gho|github_pat)_[A-Za-z0-9_]{20,}'
  'AKIA[0-9A-Z]{16}'
)
status=0
files=$(git ls-files | grep -v '^scripts/public-safety-scan.sh$')
for p in "${patterns[@]}"; do
  if hits=$(grep -nE -- "$p" $files 2>/dev/null); then
    echo "Pattern matched: $p"
    echo "$hits"
    status=1
  fi
done
if [ "$status" -eq 0 ]; then echo "public-safety scan: clean"; fi
exit "$status"

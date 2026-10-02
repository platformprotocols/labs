#!/bin/bash
# Safety check before anything is committed to this PUBLIC repo. Installed as a git pre-commit hook
# by scripts/install-hooks.sh; also run by CI. Blocks: Terraform state, private keys, common token
# shapes, and anything that looks like an employer reference you've listed in .private-terms.
set -u
cd "$(git rev-parse --show-toplevel)"
FILES=$(git diff --cached --name-only --diff-filter=ACM 2>/dev/null); [ -z "$FILES" ] && FILES=$(git ls-files)
fail=0
for f in $FILES; do
  case "$f" in *.tfstate|*.tfstate.*|*.pem|*.key|.env|*/.terraform/*) echo "BLOCKED file type: $f"; fail=1;; esac
done
PAT='(AKIA[0-9A-Z]{16}|ASIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{40,}|sk-ant-[A-Za-z0-9_-]{20,}|xox[baprs]-[A-Za-z0-9-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|aws_secret_access_key\s*=)'
echo "$FILES" | xargs grep -nEI "$PAT" 2>/dev/null && { echo "BLOCKED: something that looks like a secret (above)"; fail=1; }
# Personal paths: a public repo must never show where things live on your machine.
HOMEPAT='(/Users/[A-Za-z0-9._-]+/|/home/[A-Za-z0-9._-]+/|~/Desktop|~/Documents|C:\\Users\\)'
echo "$FILES" | grep -v '^scripts/check.sh$' | xargs grep -nEI "$HOMEPAT" 2>/dev/null && { echo "BLOCKED: a personal file path (above) — use repo-relative paths"; fail=1; }
if [ -f .private-terms ]; then   # one term per line, e.g. your employer's name and internal system names; never committed
  grep -v '^\s*$' .private-terms | while read -r t; do
    echo "$FILES" | xargs grep -nIi -- "$t" 2>/dev/null && { echo "BLOCKED: private term '$t' (above)"; touch .check-failed; }
  done
  [ -f .check-failed ] && { rm -f .check-failed; fail=1; }
fi
[ $fail -eq 0 ] && echo "check: OK ($(echo "$FILES" | wc -l | tr -d ' ') files)"
exit $fail

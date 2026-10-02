#!/bin/bash
# Start a new lab:  scripts/new-lab.sh "Kubernetes 1.38 sidecars"
# Creates labs/NN-<slug>/ with a README from the template and a run.sh skeleton, and adds a
# changelog line. Starting a lab should take two minutes, not twenty.
set -euo pipefail
cd "$(dirname "$0")/.."
TITLE="${1:?usage: scripts/new-lab.sh \"Lab title\"}"
N=$(printf '%02d' $(( $(ls -d labs/[0-9][0-9]-* 2>/dev/null | wc -l) + 1 )))
SLUG=$(echo "$TITLE" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9.]+/-/g; s/^-|-$//g')
D="labs/$N-$SLUG"
mkdir -p "$D/results"
sed -e "s/__NN__/$N/" -e "s/__TITLE__/$TITLE/" -e "s/__DATE__/$(date +%F)/" \
    -e "s/__MACHINE__/$(sysctl -n machdep.cpu.brand_string 2>/dev/null || uname -m)/" \
    templates/LAB-README.md > "$D/README.md"
cat > "$D/run.sh" <<'RUN'
#!/bin/bash
# Run every experiment, capture the real output in results/<date-time>/.
set -u
cd "$(dirname "$0")"
RUN="results/$(date +%Y%m%d-%H%M%S)"; mkdir -p "$RUN"
echo "machine: $(sysctl -n machdep.cpu.brand_string 2>/dev/null || uname -m) · $(date)" | tee "$RUN/versions.txt"
# experiment 1:
# ( set -x; your-command ) 2>&1 | tee "$RUN/01-name.txt"
echo "Done. Results in $RUN"
RUN
chmod +x "$D/run.sh"
TMP=$(mktemp); { sed -n '1,4p' CHANGELOG.md; echo "## $(date +%F) · Lab $N — $TITLE"; echo "- (in progress)"; echo; sed -n '5,$p' CHANGELOG.md; } > "$TMP" && mv "$TMP" CHANGELOG.md
echo "Created $D — edit its README.md and run.sh, then add a row to the README's Labs table."

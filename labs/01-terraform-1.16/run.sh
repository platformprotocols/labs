#!/bin/bash
# First look: Terraform 1.16, tested on your laptop. No cloud account, no credentials:
# only the `random`, `local` and built-in `terraform_data` providers.
#
#   ./get-terraform.sh     # once: downloads 1.16.4 into ./bin (your installed terraform is untouched)
#   ./run.sh               # ~3 minutes; everything is captured in results/<date-time>/
#
# Each experiment runs on your installed Terraform (the "before") and on 1.16.4 (the "after"),
# in a scratch copy under results/<run>/work/, so the experiment folders stay clean.

set -u
cd "$(dirname "$0")"
HERE=$PWD
OLD=$(command -v terraform || true)
NEW="$HERE/bin/terraform-1.16.4"
[ -x "$NEW" ] || { echo "Run ./get-terraform.sh first."; exit 1; }
RUN="results/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$RUN/work" .plugin-cache
export TF_PLUGIN_CACHE_DIR="$HERE/.plugin-cache" TF_IN_AUTOMATION=1 CHECKPOINT_DISABLE=1

log() { echo "$*" | tee -a "$OUT"; }
run() {  # run <label> <binary> <args...> — prints the command, the output and the exit code
  local label=$1 bin=$2; shift 2
  { echo; echo "\$ terraform $* # $label ($("$bin" version | head -1))"; } | tee -a "$OUT"
  "$bin" "$@" -no-color 2>&1 | tee -a "$OUT"
  local rc=${PIPESTATUS[0]}
  echo "[exit $rc]" | tee -a "$OUT"
  return 0
}
fresh() {  # fresh <experiment-dir> <suffix> → prints the work dir
  local d="$RUN/work/$1-$2"; rm -rf "$d"; mkdir -p "$d"; cp -R "$1"/. "$d"/; echo "$d"
}
section() { OUT="$HERE/$RUN/$1.txt"; : > "$OUT"; printf '\n\033[1;34m━━━ %s ━━━\033[0m\n' "$2"; log "# $2"; }

echo "First look: Terraform 1.16 · capturing to $RUN"
{ echo "machine: $(sysctl -n machdep.cpu.brand_string 2>/dev/null || uname -m)"; echo "before: $("$OLD" version | head -1)";
  echo "after:  $("$NEW" version | head -1)"; echo "date:   $(date)"; } | tee "$RUN/versions.txt"

# ------------------------------------------------------------------ 1 · import inside a module
section 01-module-import "1 · import blocks inside a child module"
for V in old new; do
  BIN=$OLD; [ $V = new ] && BIN=$NEW
  D=$(fresh 01-module-import $V); cd "$D"
  run "$V" "$BIN" init -input=false >/dev/null
  run "$V" "$BIN" plan -input=false
  if [ $V = new ]; then
    run "$V" "$BIN" apply -input=false -auto-approve
    run "$V" "$BIN" output port
    run "$V" "$BIN" state show -json module.app.random_integer.port
  fi
  cd "$HERE"
done

# ------------------------------------------------------------------ 2 · destroy = false
section 02-destroy-false "2 · lifecycle { destroy = false }"
D=$(fresh 02-destroy-false old); cd "$D"
run old "$OLD" init -input=false >/dev/null
run old "$OLD" validate
cd "$HERE"
D=$(fresh 02-destroy-false new); cd "$D"
run new "$NEW" init -input=false >/dev/null
run new "$NEW" apply -input=false -auto-approve
log ""; log "\$ ls out/   # after apply";   ls out/ 2>&1 | tee -a "$OUT"
run new "$NEW" destroy -input=false -auto-approve
log ""; log "\$ ls out/   # after destroy"; ls out/ 2>&1 | tee -a "$OUT"
run new "$NEW" state list
log "(an empty state list means Terraform no longer tracks either file)"
cd "$HERE"

# ------------------------------------------------------------------ 3 · on_failure modes
section 03-action-on-failure "3 · action trigger on_failure: halt / taint / continue"
D=$(fresh 03-action-on-failure old); cd "$D"
sed 's/__MODE__/continue/g' main.tf.tmpl > main.tf
run old "$OLD" init -input=false >/dev/null
run old "$OLD" validate
cd "$HERE"
for MODE in halt taint continue; do
  D=$(fresh 03-action-on-failure $MODE); cd "$D"
  sed "s/__MODE__/$MODE/g" main.tf.tmpl > main.tf
  log ""; log "########## on_failure = $MODE"
  run new "$NEW" init -input=false >/dev/null
  run new "$NEW" apply -input=false -auto-approve
  run new "$NEW" state list
  run new "$NEW" plan -input=false
  cd "$HERE"
done
# The question that matters: what happens when someone simply runs apply again?
log ""; log "########## SECOND APPLY — does the failed check run again?"
for MODE in halt taint; do
  cd "$RUN/work/03-action-on-failure-$MODE"
  log ""; log "########## second apply after on_failure = $MODE"
  run new "$NEW" apply -input=false -auto-approve
  run new "$NEW" state list
  cd "$HERE"
done

# ------------------------------------------------------------------ 4 · Mermaid graph
section 04-graph-mermaid "4 · terraform graph -format=mermaid"
D="$RUN/work/03-action-on-failure-continue"; cd "$D"
run old "$OLD" graph -format=mermaid
"$NEW" graph -format=mermaid > "$HERE/$RUN/graph.mmd" 2>&1
log ""; log "\$ terraform graph -format=mermaid # new"; cat "$HERE/$RUN/graph.mmd" | tee -a "$OUT"
cd "$HERE"
cat > "$RUN/graph.html" <<HTML
<!doctype html><meta charset="utf-8"><title>terraform graph -format=mermaid</title>
<body style="font-family:system-ui;margin:24px;background:#F7F8FA">
<h3>terraform graph -format=mermaid (Terraform 1.16.4)</h3>
<pre class="mermaid">$(cat "$RUN/graph.mmd")</pre>
<script type="module">import m from "https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.esm.min.mjs"; m.initialize({startOnLoad:true});</script>
HTML

printf '\n\033[1;32mDone.\033[0m Results in %s — open graph.html to see the Mermaid graph.\n' "$RUN"
ls -1 "$RUN" | grep -v work

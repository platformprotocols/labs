# First look: Terraform 1.16, tested on a laptop

*Platform Protocols Labs · Lab 01 · 2 Oct 2026 · Terraform 1.16.4 (released 23 Sep 2026; 1.16.0 on 26 Aug)*

Three features from the 1.16 release, each tested against the version most people still run (1.14.5).
**No cloud account and no credentials:** only the `random` and `local` providers and the built-in
`terraform_data`. About 3 minutes.

**Learning it step by step instead?** Follow [learn/LEARN.md](learn/LEARN.md): four lessons, predict → run → explain.

```bash
./get-terraform.sh   # once: 1.16.4 into ./bin, checked against HashiCorp's SHA256SUMS
./run.sh             # all experiments, before and after; output captured in results/<date-time>/
```

Your installed `terraform` is used as the "before" and is not changed.

## What each experiment shows

| # | Feature (release note) | Before (1.14.5) | After (1.16.4) |
|---|---|---|---|
| 1 | `import` blocks inside child modules ([#38352](https://github.com/hashicorp/terraform/issues/38352)); requested in [#33474](https://github.com/hashicorp/terraform/issues/33474), July 2023 | `Error: Invalid import configuration … Import blocks are only allowed` in the root module | `Plan: 1 to import` → `Apply complete! Resources: 1 imported` → `port = 15390`, the imported value, not a random one |
| 2 | `lifecycle { destroy = false }` ([#38784](https://github.com/hashicorp/terraform/issues/38784)); requested in [#15485](https://github.com/hashicorp/terraform/issues/15485), **July 2017** | `Error: Unsupported argument` | `terraform destroy` deletes `normal.txt`, **keeps `keep.txt` on disk**, and warns: *"Terraform will discard its tracking information … but it will not delete them"* |
| 3 | action trigger `on_failure = halt \| taint \| continue` ([#38722](https://github.com/hashicorp/terraform/issues/38722)) | `An argument named "on_failure" is not expected here` | see below |
| 4 | `terraform graph -format=mermaid` ([#38719](https://github.com/hashicorp/terraform/issues/38719)) | flag not recognised | a Mermaid graph you can paste into a README (`graph.html`) |

### Experiment 3, the one worth a post

A resource has a post-create check (a `local_command` action) that always fails, and a second
resource depends on it.

| `on_failure` | First apply | State after | **Second `apply`** |
|---|---|---|---|
| `halt` (default) | fails; dependent resource not created | the checked resource **is in state** | **succeeds**: creates the dependent resource; **the check does not run again** |
| `taint` | fails; dependent resource not created | the checked resource is marked **tainted** | replaces the resource, **runs the check again**, fails again; dependent still blocked |
| `continue` | succeeds with a warning; everything created | everything | — |

**Before 1.16:** on 1.14.5 the same failing check guarded nothing. The dependent resource was created
before the action ran ([#38668](https://github.com/hashicorp/terraform/issues/38668) fixed the ordering).

**What to do with it:** if a post-create check is meant to be a gate rather than a log line, set
`on_failure = taint`. With the default, a failed check only stops one apply.

**The `destroy = false` trap:** the protection lives in the resource block. Delete the block and the
next plan destroys the resource. To let go of something you're removing from the code, use a `removed`
block with `lifecycle { destroy = false }`. Both behaviours were tested; see `learn/` lesson 2.

### Experiment 4: the graph, pasted straight into this README

This is the exact output of `terraform graph -format=mermaid` from the run in
`results/author-run-20261002-1734/graph.mmd`, pasted inside a code block marked `mermaid`. GitHub draws it:

```mermaid
flowchart LR
  terraform_data.downstream["terraform_data.downstream"]
  terraform_data.service["terraform_data.service"]
  terraform_data.downstream --> terraform_data.service
```

The arrow means "depends on": `downstream` needs `service`. Where it renders: GitHub, GitLab and
other Mermaid-aware viewers draw it. Plain Markdown viewers show the text instead.

## What this does and doesn't show

- Measured on an Apple M1 with Terraform 1.16.4 and 1.14.5, local providers only.
- Experiment 3 uses an `after_create` trigger on `terraform_data`. Other events, other actions and
  provider-specific behaviour weren't tested.
- 1.16 also adds `terraform_data` `store` blocks for ephemeral values, `state show -json`,
  `workspace list -json` and `before_destroy`/`after_destroy` action events. Most of those aren't
  tested here; `state show -json` appears at the end of experiment 1.
- Two recorded runs are included: `results/verification-run-by-claude-20261002/` (the run used to
  check the kit works) and `results/author-run-20261002-1734/` (my own run, same machine type, same
  results). Your run creates a new, dated folder.
- `explainer.html` is a one-page walkthrough with the code and the before/after output. Open it in a browser.

**Sources:** [Terraform v1.16.0 release notes](https://github.com/hashicorp/terraform/releases/tag/v1.16.0) ·
[v1.16.4](https://github.com/hashicorp/terraform/releases/tag/v1.16.4) ·
[HashiCorp blog: Terraform 1.16](https://www.hashicorp.com/en/blog/terraform-116-completes-actions-lifecycles-and-brings-imports-into-child-modules) ·
[`local_command` action docs](https://github.com/hashicorp/terraform-provider-local/blob/main/docs/actions/command.md) ·
the PRs and issues linked above.

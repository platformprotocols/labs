# Learn Terraform 1.16 by doing it: before and after

*Four short lessons. In each one you **predict** first, then **run**, then read **what it means**.
About 45 minutes in total. Only local sample resources: no cloud account, nothing at work touched.*

## Setup (once)

```bash
git clone https://github.com/platformprotocols/labs.git   # skip if you already have it
cd labs/labs/01-terraform-1.16
./get-terraform.sh                                        # once: Terraform 1.16.4 into ./bin
cd learn
ls
```

| Command | What it is |
|---|---|
| `../tf14` | **Before**: your installed Terraform (these lessons were run with 1.14.5; on 1.16 or newer the "before" steps won't fail) |
| `../tf16` | **After**: Terraform 1.16.4, downloaded into `../bin` by `../get-terraform.sh` |
| `./reset <lesson>` | Start a lesson again from scratch, e.g. `./reset 3-actions` |

You'll run commands from **inside each lesson folder**, so the wrappers are `../tf14` and `../tf16`.
After each step, paste the output into the chat if you want it explained.

---

## Lesson 0 · Terraform keeps a list (5 min)

**The sample resource:** one text file, `out/hello.txt`, managed by Terraform (`0-state/main.tf`).

```bash
cd 0-state
../tf16 init
../tf16 apply -auto-approve
```
**You'll see:** `Plan: 1 to add` → `Apply complete! Resources: 1 added`.

```bash
../tf16 state list       # what's on Terraform's list
cat out/hello.txt        # the real thing it created
```
**You'll see:** `local_file.hello`, then `hello, version 1`.

Now change what you want. Open `0-state/main.tf`, change `version 1` to `version 2`, and save.

**Predict:** will Terraform edit the file in place, or replace it?
```bash
../tf16 plan
```
**You'll see:** `local_file.hello must be replaced` → `Plan: 1 to add, 0 to change, 1 to destroy`.

```bash
../tf16 destroy -auto-approve
ls out/
cd ..
```
**What it means:** Terraform compares **your files** (what you want), **its list** (state, what it
manages) and **the real world**. `plan` shows the difference, `apply` closes it, and `destroy`
deletes everything on the list. Every lesson below changes how things get **on** or **off** that list.

---

## Lesson 1 · Import inside a module (10 min)

**The idea:** an *import* puts something that already exists onto the list without creating a new
one. The sample: a port number, `15390`, that someone handed out long ago.

### 1a · Import at the root: works on both versions
```bash
cd 1a-import-root
cat main.tf
../tf14 init && ../tf14 plan
```
**You'll see:** `random_integer.port will be imported` → `Plan: 1 to import`.

**Predict:** the import works on 1.14 at the root. What happens if we move it inside a module?
```bash
cd ..
```

### 1b · Import inside the module: the before and after
```bash
cd 1b-import-module
cat modules/app/main.tf      # the import block now lives in the module
../tf14 init
```
**You'll see (before):** `Error: Invalid import configuration … Import blocks are only allowed in the root module.`

```bash
../tf16 init
../tf16 apply -auto-approve
```
**You'll see (after):** `Plan: 1 to import` → `Apply complete! Resources: 1 imported` → `port = 15390`.

**What it means:** `15390` is the proof. A new random number would almost never be 15390, so
Terraform **adopted** the existing value. In 1.16 the import travels with the module that owns the
resource. **Watch out:** two import blocks for the same resource don't raise an error; the last one wins.
```bash
cd ..
```

---

## Lesson 2 · `destroy = false`: forget, don't delete (15 min)

**The sample:** two files. `keep.txt` has `lifecycle { destroy = false }`; `normal.txt` doesn't.

### 2a · Before
```bash
cd 2-destroy-false
cat main.tf
../tf14 init
```
**You'll see (before):** `Error: Unsupported argument … An argument named "destroy" is not expected here.`

### 2b · After: run `destroy`
```bash
../tf16 init
../tf16 apply -auto-approve
ls out/
```
**You'll see:** `keep.txt  normal.txt`

**Predict:** after `terraform destroy`, which files are left?
```bash
../tf16 destroy -auto-approve
ls out/
../tf16 state list
```
**You'll see:**
- `# local_file.keep will no longer be managed by Terraform, but will not be destroyed`
- `Warning: Some objects will no longer be managed by Terraform`
- `ls out/` shows only **`keep.txt`**, and `state list` is empty.

### 2c · The trap: delete the block instead
```bash
cd .. && ./reset 2-destroy-false && cd 2-destroy-false
../tf16 init && ../tf16 apply -auto-approve
```
Now open `main.tf` and **delete the whole `resource "local_file" "keep" { … }` block**, lifecycle
and all. Save.

**Predict:** `keep.txt` had `destroy = false`. Is it still protected?
```bash
../tf16 plan
```
**You'll see:** `local_file.keep will be destroyed (because local_file.keep is not in configuration)`.

**Why:** the protection lives **in the block you just deleted**, not in Terraform's list. Delete the
block and the protection goes with it. Don't apply this plan.

### 2d · The fix: a `removed` block
Add this to the end of `main.tf`:
```hcl
removed {
  from = local_file.keep
  lifecycle {
    destroy = false
  }
}
```
```bash
../tf16 plan
../tf16 apply -auto-approve
ls out/
../tf16 state list
```
**You'll see:** `local_file.keep will no longer be managed by Terraform, but will not be destroyed`;
`keep.txt` is still on disk; `state list` shows only `local_file.normal`.

**What it means:**

| You want to… | Use |
|---|---|
| stop anyone deleting it | `prevent_destroy = true` (the plan errors) |
| let go of it when you run `destroy`, keeping the block | `destroy = false` (new in 1.16) |
| let go of it while **removing the block** from your code | a `removed` block with `destroy = false` |

Either way it's now **unmanaged**: decide who owns it next.
```bash
cd ..
```

---

## Lesson 3 · Actions, and what happens when a check fails (15 min)

**The sample:** a `service`, a post-create **health check** (an *action*), and a `downstream`
resource that should only be built on a healthy service. The check reads a file called `status` in
the folder: `pass` → passes; anything else → fails. So **you** control whether it passes.

```bash
cd 3-actions
cat main.tf
```

### 3a · A passing check
```bash
echo pass > status
../tf16 init
../tf16 apply -auto-approve
```
**You'll see:** `health check passed` → `Apply complete! Resources: 2 added … Actions: 1 invoked.`

### 3b · Before (1.14): a failing check
```bash
cd .. && ./reset 3-actions && cd 3-actions
echo fail > status
../tf14 init
../tf14 apply -auto-approve
../tf14 state list
```
**Predict:** does the failed check stop `downstream` from being built?

**You'll see:** `terraform_data.downstream: Creating...` appears **before** `Action failed`. Both are in state.
**On 1.14 the check couldn't guard anything:** it ran after everything was already built.

### 3c · After (1.16), default `halt`
```bash
cd .. && ./reset 3-actions && cd 3-actions
echo fail > status
../tf16 init
../tf16 apply -auto-approve
../tf16 state list
```
**You'll see:** `Action failed` → `Error`, and `state list` shows only **`terraform_data.service`**.
`downstream` was not built. Better than 1.14.

**Predict:** you run `apply` again without fixing anything. What happens?
```bash
../tf16 apply -auto-approve
../tf16 state list
```
**You'll see:** `terraform_data.downstream: Creating...` → `Apply complete!`, and **no health check line at all**.

**Why:** the check is tied to `after_create`. The service already exists, so nothing is created, and
nothing is checked. `halt` stopped **one** apply.

### 3d · After (1.16), `on_failure = taint`
```bash
cd .. && ./reset 3-actions && cd 3-actions
```
In `main.tf`, on the `# on_failure = taint` line, delete the `# ` at the start so it reads
`on_failure = taint`. Save.
```bash
echo fail > status
../tf16 init
../tf16 apply -auto-approve      # fails, and marks the service as tainted
../tf16 apply -auto-approve      # predict first: does the check run this time?
```
**You'll see:** `terraform_data.service is tainted, so must be replaced` → `Destroying…` →
`Creating…` → `Action failed` again. `downstream` is **still not built**.

Now fix the service and apply once more:
```bash
echo pass > status
../tf16 apply -auto-approve
../tf16 state list
```
**You'll see:** `health check passed` → `downstream: Creating...` → `Apply complete! Resources: 2 added, 0 changed, 1 destroyed`.

**What it means:**

| Version / mode | A failed check… |
|---|---|
| 1.14 | guards nothing: `downstream` is built before the check runs |
| 1.16 `halt` (default) | stops this apply; **the next apply builds `downstream` without checking** |
| 1.16 `taint` | keeps blocking until the check **passes** |
| 1.16 `continue` | records a warning and builds everything |

If the check is meant to be a **gate**, use `taint`.

### 3e · Bonus: the dependency graph as Mermaid
```bash
../tf16 graph -format=mermaid
../tf14 graph -format=mermaid     # before: "flag provided but not defined: -format"
cd ..
```
Paste the 1.16 output into a GitHub README inside a ```` ```mermaid ```` block and it draws the diagram.

---

## Clean up
```bash
./reset all
```

Every step in this guide was run on an Apple M1 with Terraform 1.14.5 and 1.16.4 on 2 Oct 2026, and
the "You'll see" lines are copied from those runs.

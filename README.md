# Platform Protocols Labs

**Hands-on labs on cloud, platform and AI. Every lab runs on a laptop.**

The labs behind [Platform Protocols Journal](https://www.linkedin.com/build-relation/newsletter-follow?entityUrn=7433837183507058688),
built in public. Each lab tests one thing (a new release, a claim, a mechanism), on my own
machine, and shows the real output: before and after, with what it means.

## The rules every lab follows

1. **Runs locally.** No cloud account, no credentials, nothing that costs money. If a lab ever
   needs more, its README says so up front.
2. **Honest labels.** Every result says what machine and versions produced it, and what was
   **not** tested. *"The shape holds, the numbers don't"* when it's a laptop, not production.
3. **Real output.** Results folders hold the actual terminal output. Excerpts elsewhere say what
   was trimmed.
4. **Practical.** Each lab ends with one thing you can do differently at work this week.
5. **Personal work only.** Built on my own time and machine. Nothing here comes from any employer.

## Labs

| # | Lab | Tests | Time |
|---|---|---|---|
| 01 | [Terraform 1.16, before and after](labs/01-terraform-1.16/) | imports in modules · `destroy = false` · action `on_failure` · Mermaid graph | 3 min run · 45 min guided |

New labs are added weekly: see the [changelog](CHANGELOG.md).

## Run a lab

```bash
git clone https://github.com/sarar03/platform-protocols-labs.git
cd platform-protocols-labs/labs/01-terraform-1.16
cat README.md
```

## Found a mistake?

Open an issue. Corrections are made in public and logged in the lab's README.

---

MIT licensed · © 2026 Saravanakumar Raju · [Subscribe to Platform Protocols Journal](https://www.linkedin.com/build-relation/newsletter-follow?entityUrn=7433837183507058688)

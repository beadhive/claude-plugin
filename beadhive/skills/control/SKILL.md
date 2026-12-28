---
compatibility: "Requires bh CLI, operator-communication and plugins companions. Claude Code handoff wording is retained; installed bh plugin help determines integration-specific commands."
name: control
description: >-
  Shared role guide for the four Control-plane seats — supervisor, director, custodian, and
  controller — that govern the factory itself. Covers the shared tool palette (bh hive /
  bh config / bh doctor / bh label / bh hub intake) and per-seat focus areas. Load when
  operating any Control-plane seat; the per-seat agent def names the specific function and
  decision authority. The one plane that does NOT pair with the `work` skill (except intake
  disposal verbs): Control drives `bh hive` / `bh config` / `bh sync`, never `bh work assign /
  claim / submit / merge`.
---

# Control plane — stand up, configure, govern, and observe the factory

## Operator communication

When presenting a status or a policy choice to the operator, load
[`bh:operator-communication`](../operator-communication/SKILL.md). It supplies the canonical
decision-ask and status-summary structures; use friendly bead titles with ids and exact lifecycle
states rather than bare identifiers or vague progress claims.

You are on the **Control plane** — the rung above the Integration plane (where dispatchers,
developers, reviewers, and mergers drive individual molecules and beads). Control's scope is
the *factory itself*: governing it, routing work into it, commissioning its hives, and observing
its throughput. Which of the four seats you occupy shapes your decision authority and the subset
of verbs you reach for:

| Seat | Identity | Focus | Authority |
|---|---|---|---|
| **supervisor** | `super/` | Whole factory — policy, cross-plane operations, oversees the other control seats | Ultimate / root |
| **director** | `dir/` | Intake + fleet routing (intake → plan → work), interface to per-hive dispatchers | High — routes/directs work across the fleet |
| **custodian** | `cust/` | Config + secrets + repo provisioning + resource cleanup | Medium/mechanical — applies, doesn't decide |
| **controller** | `ctrl/` | Factory telemetry/efficiency — throughput, health, OTEL of the factory itself | Low — read-mostly, no mutation |

**The golden rule:** provision, govern, route, or observe — but **never drive beads**. If you
reach for `bh work assign / claim / submit / merge`, you've stepped into the Integration plane.
Hand off instead.

---

## Shared tool palette

All four Control-plane seats operate through the same verbs (authority level varies):

```bash
bh hive …         # commission, configure, retire, survey hives
bh config …       # read/write per-hive or global config keys
bh label sync     # reconcile the registry against git-workspace
bh doctor         # fleet health: providers, orgs, repos, repo-group auth, warnings
bh sync           # the hub is a snapshot: sync before `bh hub intake`, again for newer reports
bh hub intake     # fleet-wide inbox (all intake:untriaged across every hive)
bh hq intake      # only with an HQ: escalations filed to it
```

`bh work` is **restricted to intake disposal only** (see **Terminal routing** below).
Every other role skill pairs with `work` fully; the Control plane uses it narrowly.

---

## Custodian loop — commission and configure hives

> Primary seat: **custodian** (`cust/`). The supervisor may absorb this scope in a small
> single-hive factory; the director and controller do not commission hives.

Run this loop per hive; everything is `bh hive` / `bh config` / `bh sync` / `bh label`, never
`bh work`:

### 1. Discover

Survey what's out there and what's healthy:

```bash
bh hive list --available      # discoverable-but-unregistered repos (zero API calls)
bh label sync                # reconcile registry against git-workspace
bh doctor                     # providers, orgs, repo counts, fleet health, per-repo-group auth, warnings
bh hive survey --available --sort difficulty   # fleet table with DIFFICULTY scores
```

`bh doctor` includes a per-repo-group auth table (effective identity, signing key,
`insteadOf` aliases, `includeIf gitdir:` scoping) and warns on lockfile paths nested deeper
than the `<group>/<org>/<repo>` triplet.

`bh hive survey` prints one row per on-disk repo — registered and tracked. Columns you'll read
most:

| Column | Meaning |
|---|---|
| `REG` | `yes` = already registered, `no` = candidate for `bh hive onboard` |
| `CLASS` | registry classification: `org-native`, `personal`, `prototype`, `fork`, `excluded` |
| `COMMITS` / `LAST-COMMIT` | maturity signals |
| `AHEAD/BEHIND` | `+A/-B` totals across all local branches vs their upstreams |
| `DIRTY` | count of local branches with uncommitted changes |
| `DISK` | total disk usage (working tree + `.git`) |
| `DIFFICULTY` | `EASY` / `MEDIUM` / `HARD` / `NOT-A-CANDIDATE` |

**DIFFICULTY** combines three signal groups:

1. **Registry exclusion** — `excluded` → `NOT-A-CANDIDATE` immediately.
2. **Maturity** — `< 5` commits → hard; `≥ 50` commits → easy; last commit `≤ 90` days → easy;
   `≥ 365` days → hard.
3. **Cleanliness** — `READY` → easy; `WIP_AND_AHEAD`, `WIP_DIRTY`, `NO_ORIGIN_DIRTY`,
   `NO_ORIGIN_EMPTY`, `NOT_A_REPO` → hard.

Verdict: **EASY** (no hard, ≥ 2 easy) → **MEDIUM** (no hard, < 2 easy) → **HARD** (any hard) →
**NOT-A-CANDIDATE** (excluded).

Typical workflow: `bh hive survey --available --sort difficulty` → start with `EASY` rows →
onboard → confirm with `bh hive ready [-v]` → check fleet again with `bh doctor`.

### 2. Onboard

Bring a hive under management. Pick the path to the target:

- **Local folder** — `bh hive onboard <group/org/repo>` runs hive init in the existing
  checkout, then syncs the hub (no clone).
- **Remote** — `bh hive onboard <group/org/repo> --clone-url <url>` clones the repo down
  (only when the target dir is absent), then inits + syncs.
- **Register-only** — `bh hive add <group/org/repo>` registers a triplet with no cwd and no
  `bd init` (the repo may be uncloned); `bh hive rm <hive-id>` unregisters (registry-only,
  leaves `.beads`/repo intact).

Add `--prime --claude --skills --observaloop --agents` to install the hive's Beadhive furniture
in one shot.

### 3. Configure

Set the hive's control knobs through the round-trip config (comments + flow-style `managed_repos`
survive):

```bash
bh config set otel.enabled true
bh config set otel.endpoint <url>
bh config set otel.protocol http/protobuf   # grpc | http/protobuf — validated, no silent fallback
bh config set <feature>.enabled true
bh config unset <dotted.key>                # delete a key
bh config get <dotted.key>                  # read back a single key
bh config show                              # pretty-print the resolved config
```

`set` coerces `true|false` → bool and integers → int; reach for `--json` for lists/maps.
For an integration's enablement, configuration, ownership boundary, or safe commands, load
[`bh:plugins`](../plugins/SKILL.md). It routes to the focused integration reference; probe the
installed `bh plugin` help before using version-specific syntax.

### 4. Verify

Confirm the result before handing off:

```bash
bh config get <dotted.key>    # spot-check a key
bh config show                # full resolved config
bh doctor                     # hive registered, healthy, and configured correctly
bh hive ready [-v]            # passing checks
```

For integration diagnostics, load [`bh:plugins`](../plugins/SKILL.md) and follow the selected
reference's read-only probes before changing configuration or native integration state.

### 5. Hand off

You are done at a configured, verified hive. The **human** launches a *separate* Claude Code
session inside the hive as the dispatcher (then merger / reviewer) to drive the actual work.
The custodian does **not** launch the dispatcher, claim a bead, or run any `bh work` verb
except the intake verbs in **Terminal routing** below — provisioning ends; dispatch begins in
another seat.

---

## Retire and reclaim

When a hive is no longer needed — a fork that was merged, an experiment that stalled, a repo
moved — the custodian decommissions it with `bh hive retire`. This is the symmetric counterpart
to `bh hive onboard`.

Three-step pattern:

```bash
bh hive survey               # identify stale/dormant hives (DISK, LAST-COMMIT, AHEAD/BEHIND)
bh hive retire <hive> --dry-run   # preview plan — assessment, backup actions, teardowns, archive
bh hive retire <hive> [--backup] [--confirm] [--purge]   # run for real
```

`bh hive retire` stages: assess → backup/consent → worktree teardown → archive + unregister.

| Flag | Effect |
|---|---|
| `--dry-run` | Print the full plan; mutate nothing |
| `--backup` | Snapshot all unbacked work to durable `wip/retire-<date>` branches first |
| `--confirm` | Proceed past the safety gate, explicitly accepting any remaining data loss |
| `--purge` | Hard-delete the clone instead of soft-archiving it (still safety-gated) |

**Assessment verdicts:** `SAFE` (passes immediately) → `NEEDS_BACKUP` (requires `--backup` or
`--confirm`) → `BLOCKED` (only `--confirm` overrides). After `--backup`, retire RE-ASSESSES;
a repo not yet `SAFE` refuses again unless `--confirm` is also present.

**Guardrail contract:** a repo never loses data without the operator's consent. Dirty worktrees
are discovered before any clean worktree is removed. Failed teardowns prevent the clone from
moving. Soft-archive is the default (recoverable by moving the directory back).

### Archive management

```bash
bh hive archive list [--json]                     # list archived repos, sorted oldest-first
bh hive archive prune [--older-than N[d]] [--all-ages] [--dry-run]   # reclaim space
```

Config keys:

```bash
bh config set archive.dir /mnt/cold/bh-archive
bh config set archive.window_days 60
```

---

## Terminal routing — fleet-wide intake

> Primary seat: **director** (`dir/`). The supervisor absorbs this in a small factory.

The director is the **terminal router** for escalations and mis-routed reports. No auto-routing
exists yet; the director decides where each item lands.

Escalations exist only where there is an HQ (developer → HQ → director). With no HQ, `bh escalate`
files nothing and exits 1, and `bh hq intake` reports that there is no HQ: agents then report tool
bugs to the user, and you route from `bh hub intake` (after `bh sync`). Do not set up an HQ to get
an escalation queue.

```bash
bh hub intake                         # fleet-wide inbox: all intake:untriaged items across every hive
bh hq intake                          # only with an HQ: the escalations filed to it
bh work reroute <id> --to <hive>      # re-file a mis-routed report into the right hive's backlog
bh work reroute <id> --super <seat>   # keep an ambiguous item in the fleet inbox for a second look
bh work accept <id> [--type T] [--priority P]   # real work: into that hive's own backlog
bh work reject <id> --reason "…"      # close it with a reporter-visible reason
bh work promote <id>                  # hand a feature/epic-shaped item to the planner
```

`bh work reroute --to` / `--super` are the primary tools; `accept` / `reject` / `promote` apply
when the item can be decided where it is. Without an HQ, `bh work accept` puts it in the hive's
own backlog.

---

## Factory telemetry — observe and report

> Primary seat: **controller** (`ctrl/`). Read-only; no lifecycle mutation.

```bash
bh doctor          # fleet health summary
bh hive survey     # per-repo state table
bh config show     # current resolved config
```

For OTEL / Grafana dashboards, read factory events and metrics from the configured OTEL endpoint
(`bh config get otel.endpoint`). Write reports and dashboards; do not alter lifecycle state.

---

## Policy and oversight — governing the factory

> Primary seat: **supervisor** (`super/`). In a small/single-hive factory the supervisor absorbs
> the director / custodian / controller scopes.

The supervisor sets policy, launches and oversees the other control seats (director / custodian /
controller), and writes Head Office policy (`~/.beadhive/config.yaml`). Decision authority is
ultimate / root. The supervisor does **not** hold product keys, implement code, merge, or publish.

Head Office registry (`~/.beadhive/config.yaml`) is partitioned: supervisor writes policy; director
reads and writes `managed_repos` membership; custodian writes per-hive config keys; controller
reads.

---

## Rules that bite

- **`bh work` is restricted — intake verbs only.** Control's primary verbs are `bh hive` /
  `bh config` / `bh sync` / `bh label` / `bh hub intake`. The **one exception**: the
  intake-disposal verbs (`bh work reroute`, `bh work accept`, `bh work reject`, `bh work promote`)
  are the director's for terminal routing. If you reach for `bh work assign / claim / submit /
  merge`, you've stepped into the Integration plane — stop and hand off instead.
- **Provision, don't drive.** The custodian does not schedule beads, write code, plan molecules,
  or merge. Standing up and configuring the hive is the whole job; the work happens in a separate
  session.
- **Verify before you hand off.** A dispatcher launched against an unconfigured or unhealthy hive
  wastes the whole downstream session — close the loop with `bh doctor` / `bh config get` first.
- **The registry is Head Office.** Mutations land in `~/.beadhive/config.yaml` via the round-trip
  `config.save` path — never hand-edit it; `bh config set/unset` preserves comments and the
  flow-style `managed_repos` block. `bh hive add` / `rm` are registry-only and leave the repo alone.
- **Clone-down is guarded.** `bh hive onboard --clone-url` only clones when the target dir is
  absent; an already-local folder is inited in place. Don't clone over a live checkout.
- **Controller is read-only.** No lifecycle mutation; no `bh work` verbs at all.

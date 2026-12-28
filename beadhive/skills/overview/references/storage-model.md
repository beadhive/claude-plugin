# Storage & data model — hives, Dolt refs, backends, Head Office / hub / HQ

How the factory stores issue state, distributes it to agents, and aggregates it across repos.

## Hive — one beads DB per repo

A **hive** is a single repo's beads database: Dolt, served by the local SQL server `bd` starts,
with its local state under the repo's gitignored `.beads/`. Each repo is its own hive; all authoritative writes happen in the hive. Work is homed
*with* the code — ownership and sync follow the repo, and repos move between hosts and orgs
independently.

Issues are named by the hive's **prefix** — a permanent, short handle (`ag-infra-1`,
`workspace-7`) derived from the **stable** part of identity (`org` + `repo`) and deliberately
excluding `provider`, the dimension most likely to change (github → gitea). A host switch is a
label edit, not a prefix migration.

**Identity lives in labels, not the prefix.** Every issue carries a `provider:` / `org:` /
`repo:` **triplet** — the hive's registered identity, applied automatically when `bh` creates a bead.
Because `bd list` has no prefix filter, labels are how you slice the aggregated cross-hive view.
Orthogonal dimensions (`component:`, `phase:`, `tag:`, …) filter further. The guiding rule: the
prefix is stable; labels carry current truth, so a provider or org change is a label edit rather
than data surgery.

## Issue state on `refs/dolt/data`

Beads stores issue history under **`refs/dolt/data`** on the *same git remote as the code* — a
separate ref namespace that never touches `refs/heads/*` (branches and PRs). Consequences:

- **No database to provision and no server for you to run.** Onboarding does the first publish
  itself when push access is confirmed; `bh hive sync remotes --push --all` publishes later
  changes, and a fresh clone runs `bh` bootstrap to pull them.
- **Backup rides the mirror.** Wherever the repo is mirrored carries the beads history too, as
  long as the mirror carries `refs/dolt/data`.
- The local Dolt SQL server is `bd`'s own and starts by itself. No central or shared server is
  required.

## The `.beads` stance — what is tracked, what is never committed

The `.beads` directory is split deliberately so bead state distributes cleanly without leaking
into code branches:

- **Binary-managed, never committed** — the Dolt DB, its locks, and its backups. These
  are managed by the backend and stay out of git entirely.
- **Tracked** — `issues.jsonl` plus the hive config, so the hub can hydrate a hive's issues from
  a plain checkout.
- **Stealth-excluded** — forks and external hives _(roadmap)_ exclude even the tracked `.beads`
  artifacts, so factory metadata never enters an upstream PR.

**Why this avoids worktree / code-branch merge conflicts.** Bead state rides `refs/dolt/data`, a
namespace disjoint from `refs/heads/*`. A claim, a submit, or a close writes bead state on the
Dolt ref while a worktree's code change writes on `refs/heads/*` — two disjoint namespaces, so
they never collide. Concurrent bead writes are resolved by **Dolt ref-merge**, not by git
text-merge, which is exactly why claiming or closing a bead never conflicts with a code merge in
a worktree.

## Pluggable jsonl backends _(roadmap)_

`bd` is the only storage engine `bh` ships today; the `beads.engine` config key names it and
defaults to `bd`. Other trackers (`br`, `bw`, `nodb`) behind a common **jsonl interchange**
(`.beads/issues.jsonl`) are a design, not a choice you can make yet: see the beadhive repo's
`docs/design/bead-backend-abstraction.md` and `docs/BEAD-BACKENDS.md`.

## Head Office vs hub vs Factory HQ — three distinct things

These three names are often confused. They are separate mechanisms, and one machine needs only
the first two:

- **Head Office** — the workspace **registry** at `~/.beadhive/config.yaml` (its `managed_repos` list).
  It records one entry per registered hive — `{provider, org, repo, prefix, kind}` — and is the
  single source of truth for which hives exist. It is a local file, not an HQ.
- **hub** — a disposable read cache at `~/.beadhive/hub`, built by `bh sync` from every registered
  hive via beads' multi-repo hydration (`bh hub bd ready`, `bh hub intake`). Authoritative data
  always stays in each hive. It needs no HQ.
- **Factory HQ** — **optional, advanced.** A separate store at `~/.beadhive/hq/` for a shared HQ's
  own beads and fleet configuration (`bh hq …`). The hub's aggregate never goes into it. A shared HQ
  can also put **hq-service** in front of its configuration. Set one up or join one only when the
  user asks: [Join an existing HQ](https://github.com/beadhive/beadhive/blob/main/docs/JOIN-HQ.md),
  [Factory HQ](https://github.com/beadhive/beadhive/blob/main/docs/HQ.md).

### `bh sync` mechanics

`bh sync` builds and refreshes the aggregate from `managed_repos`. For each hive:

- **cloned** (its `.beads/` exists locally) → added by **local path**.
- **uncloned** → fetched into a **minimal-clone cache** (`--filter=blob:none --no-checkout`,
  blobless, no working tree) that pulls only `refs/dolt/data` — just the beads data, ~tens of MB
  per hive — then added by that cache path.

So a hive's issues are browsable with its code never checked out, and a hive switches from the
cache to its live checkout automatically once cloned and re-synced.

## Hive kinds

A hive is classified at onboard time, which drives prefix derivation and whether beads is on:

| Kind | Detected when | Prefix | beads |
|---|---|---|---|
| **org-native** | path org has a required policy | `<code>-<repo>` (enforced) | on |
| **personal** | personal account, kept long-term | `<code>-<repo>` (suggested) | on |
| **prototype** | personal account, org undecided (default) | bare `<repo>` | on |
| **fork** | the repo is a fork | upstream identity | off unless opted in |
| **external** | set explicitly (`--kind external`) | upstream identity (shares the fork family) | as fork — never furnished upstream |

**External hives** (`kind=external`) are our virtualized view of a repo outside the factory
boundary, forked-and-PR'd rather than pushed directly. They feed the Contribution plane — see
[beadflow-and-planes.md](beadflow-and-planes.md).

`fork` and `external` are **not interchangeable** — pick at `bh hive init --kind` time:

- **Both**: the pull-only rail — `bh` refuses any push to the `upstream` remote.
- **`external` only**: pushes are forced to `origin` (the fork) regardless of other push config,
  bead worktrees base off a freshly fetched `upstream/<integration_branch>` (the branch a PR will
  target), `bh work submit` double-checks the push remote, and onboarding records the
  `contribution: pull` marker.

If you intend to contribute upstream, register the hive as `external`; re-classify an existing one
with `bh hive init --kind external` (the registered prefix is preserved).

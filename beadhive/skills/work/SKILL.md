---
name: work
description: >-
  Reference for the `bh work` verbs that drive a bead through its lifecycle (brief,
  assign, claim, schedule, show, refine, check, submit, review, approve, bounce, merge, resume,
  abandon) —
  verb mechanics, flags, and behavior.
  Load this when following a role skill (developer / dispatcher / merger) or taking any
  `bh work` step, instead of improvising the lifecycle with raw `bd` / `git`.
---

# bh work — verb reference

`bh work` drives a bead **assigned → merged**, composing `bd` + bh worktrees + identity.
It applies this repo's config defaults (validation command, review gate, identity +
signing) so you don't pass them by hand. Raw `git` is for the change **inside** the
worktree only — never the lifecycle around it.

| Verb | Does |
|---|---|
| `bh work brief <id>` | Print requirements/goals + the validation command. Read-only. |
| `bh work ready [--json] [--gated]` | List ready (unblocked, dependency-ordered) work — first-class `bd ready`, output byte/JSON-shape stable. Extra bd flags forward through. Read-only. |
| `bh work issue <id> [--json]` | Show one issue's fields (labels, `model:`/`harness:`) — first-class `bd show <id>`. Read-only. |
| `bh work list [--status <state>] [--json]` | List / filter issues — first-class `bd list`. Read-only. |
| `bh work start <epic> --as disp/<name>` | Dispatcher, epic-only: guard epic + `kickoff=approved` + dispatcher seat, provision the seat worktree on the container branch `wt/bead/epic/<epic>` (forked off `integration_base`; integration-plane kickoff), mark the epic in_progress. Alias of `claim` for an epic. |
| `bh work assign <id> --to <name>` | Orchestrator-only: stamp assignee + provision the worktree with that identity. Leaves status `open`. Seat-typed: epic → `disp/<name>`, else `dev/<name>`. |
| `bh work claim <id> [--as <name>]` | Worker ack: re-attach/provision the worktree with identity + signing, refuse if it's another actor's or the wrong seat, then `bd update --claim` (→ in_progress). |
| `bh work schedule <epic>` | Cost-model dispatch plan for a molecule: which open children to run as ONE grouped agent (a planner `batch:<group>` or an auto-detected linear chain) vs as singletons. Read-only — surfaces the decision; act on it with `claim --group` / `assign`. |
| `bh work finish <epic>` | Merge-owner, epic-only: land the assembled container `wt/bead/epic/<epic>` **up one level** (onto `integration_base` — `main` for a top-level epic, the workstream container for a nested one) as one `--no-ff` bubble, close the epic, tear down the seat + delete the branch. Alias of `bh work merge <epic> --molecule`. |
| `bh work show <id> [--view log\|sig\|diff\|stat]… [--json]` | Read-only: render the bead branch's local history (`base..wt/bead/<type>/<id>`) to judge noise before submit. `--json` is the machine input for a refine plan. |
| `bh work refine <id> (--plan F \| --autosquash \| --since REF) [--dry-run]` | Squash local checkpoint noise into conventional digests behind a backup branch + a byte-identical gate, retaining per-digest author dates. Worker-side, pre-submit. |
| `bh work check <id>` | Run the hive's validation against the worktree; propagate its exit code. |
| `bh work submit <id>` | Verify clean conventional-digest history, validate from a clean checkout, (push if review is out-of-process,) set `review:pending` + open a `bd gate`. Handoff, not "done". |
| `bh work submit --group <id1>,<id2>[,...]` | Batch handoff from the shared `wt/batch/<group>` worktree: verify the relaxed group history budget, validate once, set every member `review:pending`, and open exactly one review gate naming the whole group. Approving or bouncing any member resolves that shared gate. |
| `bh work review <id>` | Assemble a PR-style review packet for a submitted branch: intent (brief + acceptance + review state), the change (commits/diff/stat vs the integration target), optionally validation + feature-demo output from a pristine checkout. Molecule-aware (an epic reviews the whole `wt/bead/epic/<id>` container). Read-only. |
| `bh work approve <id> [--as <name>]` | Reviewer/dispatcher: resolve a submitted bead's HUMAN review gate through the convention layer (attributes the actor, wraps `bd gate resolve` — **no `BH_BD_PASS_ENABLED`**). Refuses a non-review or out-of-process `gh:*` gate. |
| `bh work bounce <id> -m "<reason>" [--as <name>]` | Reviewer/dispatcher: resolve every open review gate for the bead, record `review=changes-requested` with actionable feedback, and point the developer to `resume`. With a shared batch gate, target any member to bounce the whole group. |
| `bh work merge <id> [--molecule]` / `bh work merge --group <ids>` | Merger-only: serialize integration of an *approved* bead or group onto the integration branch. Holds the hive merge slot, re-verifies clean conventional history, merges `--no-ff`, closes the bead(s), releases the slot. Refuses an unresolved review gate; on conflict aborts and releases — never drops work. `--molecule` lands a whole assembled `wt/bead/epic/<epic>` (same as `finish`); `--group` validates and lands one shared batch branch. |
| `bh work resume <id>` | After changes-requested: re-attach a fresh worktree on the bead branch, print feedback, re-assert the claim. |
| `bh work abandon <id> [--rm]` | Release the claim and record the abandon; `--rm` also removes the worktree. |

## Intake and escalation verbs

These verbs are used by the dispatcher (hive-level triage) and the director (fleet-wide
routing). The developer uses `bh escalate` (a top-level `bh` verb, not a `bh work` subcommand).

| Verb | Does |
|---|---|
| `bh escalate '<msg>'` | **Needs an HQ; a machine usually has none.** With one: fire-and-forget, files an `intake:untriaged` item with `origin:escalation`. Without one it files nothing and exits 1 (in a terminal it offers to initialize one: answer no). Do not set up an HQ for it; report the bug to whoever dispatched you. |
| `bh work intake [--source <channel>]` | List this hive's untriaged intake queue (source-agnostic). `--source report\|github\|import` narrows by channel. Dispatcher read-only surface. |
| `bh work accept <id> [--type T] [--priority P]` | Accept an intake report: set type/priority (both optional) and clear `intake` → backlog. |
| `bh work reject <id> --reason "…"` | Close a report with a reporter-visible reason. |
| `bh work reroute <id> --to <hive>` | Re-file a mis-routed report into the right hive. `--super <seat>` bounces an ambiguous item to the director (stays in the fleet-wide inbox). |
| `bh work promote <id>` | Hand a feature/epic-shaped report to the planner (`intake:promoted`). |
| `bh hub intake` | Director's fleet-wide inbox: all `intake:untriaged` items across every hive (after `bh sync`; no HQ needed). |
| `bh hq intake` | Only with an HQ: the escalations filed to it. |

## Key behaviors

- The durable artifact is the **`wt/bead/<type>/<id>` branch** (`<type>` ∈ `epic` | `issue`), not
  the worktree directory — the directory may be reclaimed after `submit` and re-provisioned on
  `resume`.
- **Identity** resolves `--as` > config `work.identity.name` > `$BH_DEV` > git. `agent`
  mode stamps a distinct author + SSH signing (worktree-scoped, so concurrent agents don't
  clobber each other); `supervised` mode inherits your existing git config.
- `submit` pushes the branch only when the review gate is `gh:run` / `gh:pr`.
- `submit --group` opens one gate for the whole batch; `approve` or `bounce` on any member resolves
  that shared gate before `merge --group` can proceed.
- `submit` rejects noisy history (more than `max_commits` over base, or non-conventional
  subjects) — `show` + `refine` are how you get under the bar. `refine` is a pure rewrite
  (byte-identical net tree, enforced); on conflict or gate failure it restores from the
  backup branch, so work is never lost. **Refine-as-you-go**: `git commit --fixup=<target>`
  while working, then `bh work refine <id> --autosquash` (contiguous → conflict-free).
- Tiered retention: `refine` squashes **local checkpoints only**, worker-side. The Merger
  still merges `--no-ff` and never squashes at the integration boundary.
- `claim` / `assign` / `resume` are idempotent and refuse a bead assigned to another actor.
- Defaults come from the `work` config section (per-hive overridable).

## More `bh`

- `bh work <verb> --help` for flags; `bh --help` for the full CLI.
- Per-hive defaults live in the `work` config section — `bh config path` shows where.
- Role duties: the `developer`, `dispatcher`, and `merger` skills.

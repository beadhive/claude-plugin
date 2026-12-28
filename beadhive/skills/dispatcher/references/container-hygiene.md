# Container hygiene — keeping active containers current and the host healthy

Detail behind the short rules in `SKILL.md`. All wording is generic: use your hive's own check
command, integration branch, and lifecycle verbs. Two features below (host quiet mode, refresh
probe) may not exist in your hive yet; each has a fallback.

## 1. Refresh every active container after a landing

Any landing on the integration branch (a bead merge, a molecule finish, a release bump) makes
every other active `wt/bead/epic/*` container stale. Right after it:

1. List the active containers you own or can see.
2. Refresh each one **with lifecycle verbs only**: `bh work assign` / `bh work claim` on the
   container re-forks or refreshes it from its integration base. Never hand-merge the
   integration branch into a container (see the rule in `SKILL.md`).
3. If the hive has a **refresh probe** (a read-only check of whether a container is behind or
   would conflict), run it across all containers instead of refreshing blindly, and refresh only
   those it flags. This feature may not exist yet. Fallback: refresh every active container
   with the lifecycle verb; it is idempotent.

Do not let containers drift for hours "until finish". Drift turns a clean finish into a
conflict-resolution session.

## 2. Merge-result probe before finish

Before `bh work finish`, verify the result of the merge, not just the container tip: run the
repo's own check command on a **throwaway merge result** of integration branch + container (a
scratch worktree or a remote probe ref; delete it afterwards). If the hive has a built-in
merge-result probe, use it. Otherwise do the throwaway merge by hand in a scratch location,
never in the container or the integration branch. A red probe means refresh and fix first.

## 3. Reconcile: generated-only vs code conflicts

When a refresh or probe reports conflicts, classify them before acting:

- **Generated-only** (every conflicting path is a generated or derived artifact: lockfiles,
  inventories, hashes, rendered docs): regenerate with the repo's own generator on the
  refreshed container and commit the result. Do not hand-edit generated files.
- **Any code or authored-content conflict**: stop. Route to the owning developer (bounce or
  resume), or escalate. Do not resolve code conflicts as the dispatcher, and do not mix
  them with the generated reconcile.

## 4. Budget concurrency by host resources

Size concurrent developers and reviewers by **host memory and disk headroom**, not a head
count. Check free memory and disk before launching another worker, and stop adding workers
when headroom is low. Parallel developers within a molecule stay allowed; this only sets how
many. Fallback when you cannot measure: a small fixed cap (for example 3 concurrent workers)
until measured.

## 5. Host operations: quiet mode, not messages

For a host-level operation (upgrade, restart, maintenance, a heavy gate), use the hive's
**host quiet mode** if it has one: it enforces the pause on the lifecycle verbs themselves.
Quiet mode may not exist yet. Fallback: stop launching new workers, let in-flight ones reach a
submit or a clean commit, and run the operation after they idle. Do not rely on asking running
agents to pause by message; messages are not enforced and arrive late or not at all.

## 6. Finishes and release scope (operator decision pending)

Whether to hold a molecule's finish so it lands inside a particular release is **an open
operator decision**. Both options, neither chosen here:

- **A. Hold finishes for release scope.** Finishes wait until the release set is complete, so
  the release matches a scope exactly. Cost: containers sit and drift, and every held container
  needs repeated refresh and probe.
- **B. Do not hold; cut the release at a commit.** Only available when the hive can cut
  releases at a given commit. Finishes land as they become ready, and the release names the
  commit it includes. Cost: the release is defined by a commit, not by "everything finished".

Until the operator picks one, follow the operator's instruction for the current release and do
not invent a policy. If the hive cannot cut at a commit, only option A applies.

## 7. Local full-key fallback after a real remote red

If a remote gate (CI or broker) goes **really red**, not a transient infrastructure blip, kill
any locally running full-key fallback run for the same key. Letting it finish only burns host
resources to rediscover the failure. Then report: which key, what the remote failure was, and
that the fallback was stopped. Stop only processes you started, by their own id.

## v0.10.0 (2026-12-28)

Versions 0.6.0 to 0.9.0 are not listed in this file.

### Which bh you need

- **bh 0.36.0 or later** (0.9.0 declared 0.3.0, and its `backfill` skill already needed 0.36.0).
  The session start now reports an older or missing `bh`, and the plugin's hook refuses `bh` and
  `bd` commands, and the plugin's `bh` MCP tools, until you upgrade. It checks again before
  refusing, so an upgrade or install takes effect in the same session, and it never refuses
  `bh --version`, `bh doctor` or `bh host runtime`.
- **Install the current release.** The setup and HQ guidance here describes bh 0.54.19 or later.
- Some things need a newer bh than the minimum: `bh host runtime` (upgrading a long-running host)
  needs 0.45.0; in `backfill` create mode, open beads for draft or proposed documents need 0.37.0
  and the default priority of created beads needs 0.37.1.

### Getting started

- You do not need an HQ. `overview` says so up front, shows one machine first and keeps HQ and
  hq-service in an advanced section. The role skills no longer expect one: without an HQ,
  `bh escalate` files nothing, so agents report tool bugs to you, and the inbox across your hives
  is `bh hub intake` (run `bh sync` first, and again to see newer reports).
- `setup` now stops on Intel (x86_64) macOS. **Intel (x86_64) macOS is not supported**:
  `cryptography` 49+ publishes no Intel-macOS wheels, so the Python payload would build from
  source and fail, and nixpkgs dropped `darwin-x86_64`, so there is no managed path either.
- `setup` now installs the native `bh` (installer script, Homebrew or cargo binstall), with the
  Nix flake as the second route, and tells you how to move off a `uv tool`, pipx or pip copy.
  `bd` and `dolt` can come from Homebrew, your own `PATH` or the flake.
- `setup-git-workspace` tells you to set `GIT_WORKSPACE` yourself if it is unset.

### Working with agents

- `dispatcher` adds rules for keeping epic branches current after each landing, checking the
  merge result before finishing, and limiting concurrent agents to what the machine can carry.
- `developer` loads the project's rules and decision records before coding, runs its policy
  checks before submitting, stops and fixes a real test failure, and never uses `git stash`.
- `reviewer` checks the change against those rules and records, runs the policy checks,
  recomputes numeric claims, and reviews under a seat name different from the author's.
- `planner` and `plan` set acceptance duties by type of change, plan the rollout order, cite the
  governing decision record, require an independent review of decisions and sequence parallel
  work that touches the same files.
- `backfill` describes which beads it creates open or closed, how to re-run after hand edits, and
  no longer suggests filing already-delivered work by hand.

### The bd passthrough and command corrections

- `bh bd` is off by default, and nothing here now tells an agent to use it as if it were on. The
  hook that steers away from raw `bd` names `bh work`, `bh plan file` and `bh report` instead.
- Commands that `bh` does not have are fixed: `bh label` (not `labels`),
  `bh hive archive prune --all-ages` (not `--all`), and there is no `bh beads switch`: `bd` is
  the only storage engine today.

## v0.5.0 (2026-09-25)

### Feat

- **operator-communication**: add canonical operator contract
- **skills**: add modularize workflow
- **skills**: add evidence-led refactor workflow
- **plugins**: add integration router
- **planning**: migrate entry points to skills
- **retro**: render wallclock families in both report outputs
- **retro**: rank failures by cluster instead of showing the first five
- **retro**: surface humanGate wait as its own wallclock family
- **retro**: add wallclock.py phase — session timeline + waste families

### Fix

- **overview**: document shipped contribution-plane commands and gate
- **herdr**: document normal session resolution
- **operator-communication**: grant decision tool to operator seats
- **skills**: teach batch submission and bounce lifecycle
- **retro**: count merged beads as implemented
- **backfill**: support empty bead corpora
- **onboarding**: namespace setup skills and remove stale coordinates
- **plugin**: move bh compatibility out of manifest
- **retro**: keep the complete error text for a failed tool call

## v0.4.1 (2026-07-23)

### Fix

- **overview**: rename beadhive-concepts skill to overview (de-stutter bh: id)
- **triage**: rename bv-triage skill to triage, clarify bv-first / raw-bd fallback
- **retro**: rename beadhive-retro skill to retro (de-stutter bh: id)

## v0.4.0 (2026-07-23)

### Feat

- **beadhive-retro**: classify tool calls into beadhive/raw-beads/raw-git/other
- **retro**: ship scripted charted-artifact renderer, fix SKILL.md form-map gaps
- **retro**: brand + chart the report artifact by default
- **retro-skill**: add opt-in stdlib HTML report artifact (bh-cp-6sg)
- **retro-skill**: default pipeline output to ~/.beadhive/retros/<run-id>/ run folders (bh-cp-8hd)
- **beadhive-retro**: add models, cost, meta families to analyze.py (bh-cp-ory.3)
- **beadhive-retro**: capture Claude Code version into ccVersions in extract.py (bh-cp-ory.2)
- **beadhive-retro**: add pricing.json + metrics.md docs for model/cost/recommendations (bh-cp-ory.1)
- **beadhive-retro**: wire identify/extract/analyze into a runnable skill (bh-cp-jlk.5)
- **beadhive-retro**: add analyze.py metric aggregation (bh-cp-jlk.4)
- **beadhive-retro**: add extract.py transcript normalization (bh-cp-jlk.3)
- **beadhive-retro**: add identify.py session identification + window resolution (bh-cp-jlk.2)
- **beadhive-retro**: define metric formulas and classification heuristics (bh-cp-jlk.1)
- **plugin**: steer bead triage toward bv when installed

### Fix

- **retro**: filter <synthetic> sentinel from model-usage displays
- **beadhive-retro**: gate unpriced-cost copy on token volume, not model-list length
- **beadhive-retro**: full-width charts, rich recommendations, tool-class coloring
- **retro**: render_artifact.py chart/section fixes from artifact review
- **retro**: price fable in pricing.json, keep synthetic explicitly unpriced
- **retro**: capture distinct bh/plugin/bd version fields in meta
- **retro-skill**: remove unused vars/imports in identify.py (bh-cp-rxc)
- **retro-skill**: resolve pyright type/lint issues in analyze.py
- **beadhive-retro**: stop truncating bead ids in bd/bh commands, link create-time ids from tool_result (bh-cp-jlk.6)

## v0.3.0 (2026-07-17)

### Feat

- **plugin**: align hooks and skills with hive verbs
- **plugin**: gate unsupported bh runtime

### Fix

- **plugin**: use released hive command names

## v0.2.0 (2026-07-15)

### Feat

- **plugin**: planning-seat output style pins the seat contract per session (bh-cp-njh.5)
- **commands**: /bh:groom backlog-wide reconciliation (bh-cp-njh.4)
- **commands**: /bh:replan single-molecule re-entry (bh-cp-njh.3)
- **commands**: /bh:plan planning-seat entry point (bh-cp-njh.2)

## v0.1.3 (2026-07-15)

### Fix

- auto-approve read-only bd/bh calls via PreToolUse hook (bh-cp-1rx)

## v0.1.2 (2026-07-15)

### Fix

- PreToolUse hook steering direct bd calls toward bh bd passthrough

## v0.1.1 (2026-07-11)

### Fix

- **setup**: correct install coordinates and canonical paths
- **concepts**: rename agf-and-planes -> beadflow-and-planes, strip Gas Town, drop out-of-tree links
- **skills**: retire legacy names across role skills and verb reference

### Refactor

- **dispatcher**: split SKILL.md into lean body + references/

## v0.1.0 (2026-07-11)

### Feat

- **marketplace**: add self-vending root marketplace.json for ./bh
- **plugin**: rename agf -> bh (plugin.json, keywords, dir structure)
- **skills**: rename skill dirs + agf:coordinator → agf:dispatcher
- **agents**: add warden agent def + reconcile contributor boundary
- **plugin**: declare the ws MCP server in the plugin manifest
- **skills**: add setup-git-workspace sub-skill — first-timer git-workspace walkthrough
- **skills**: add setup skill — Phase 0-4 onboarding driver, fresh Mac to configured workspace
- **hq**: promote ws hq as operator surface; deprecate ws hub alias
- **triage**: source-agnostic intake triage surface + dispositions
- **backfill**: reconcile.sh --docs <dir> for arbitrary prose doc trees
- **backfill**: backfill Guide + reconcile tool (validated on the observaloop pilot)
- **plugin**: build agf plugin package + marketplace manifest (9 agents, 8 skills, agf:-scoped skill refs)

### Fix

- **mcp**: switch the plugin from gated 'ws mcp serve' to ungated 'ws-mcp'
- **setup**: correct Phase 0 marketplace command and drop workspace.root bullet
- **backfill**: reconcile reads block-style depends_on; document parent-child edges

### Refactor

- **mcp**: rename resource URI scheme ws:// -> beadhive://
- **seats**: remove epic-coordinator agent defs (folded into dispatcher)
- **agents**: reviewer/merger/planner/analyst reference dispatcher
- **agents**: developer def to dev/ prefix, ephemeral bead scope
- **agents**: split superintendent.md into four control-plane seats
- **agents**: rename coordinator.md to dispatcher.md, encode scope x mode

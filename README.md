# beadhive/claude-plugin

Claude Code marketplace for the **`bh` plugin** — the agents and skills Claude Code uses to
perform roles in a [Beadhive](https://github.com/beadhive/beadhive) factory: planning ideas into
bead molecules, dispatching them to developer agents, reviewing, and merging onto an always-green
integration line.

## Install

```sh
claude plugin marketplace add beadhive/claude-plugin
claude plugin install bh@beadhive
```

Restart Claude Code after installing. Then `/bh:setup` walks a machine from zero to a
configured Beadhive workspace.

**You do not need an HQ.** One machine works on its own: install `bh`, run `bh config init`,
onboard a repo, then run `bh work ready`. Joining or running an HQ is an advanced, explicit
choice.

Supported platforms are Linux (x86_64, arm64) and macOS on Apple Silicon. Intel (x86_64) macOS
is not supported.

### Prerequisite: the `bh` CLI

The plugin needs `bh` 0.36.0 or later (the range is declared in
[`bh-compatibility.sh`](beadhive/scripts/bh-compatibility.sh)). Install the current release:
the setup and HQ guidance in this plugin describes `bh` 0.54.19 or later. The
[Beadhive install guide](https://github.com/beadhive/beadhive/blob/main/INSTALL.md) and the
bundled `setup` skill (Phase 2) cover the install routes.

The MCP server runs the `bh-mcp` binary from the
[beadhive CLI](https://github.com/beadhive/beadhive), so it does not start without one on your
`PATH`. With a missing or older `bh`, SessionStart prints an upgrade advisory.

## What's inside

One plugin, `bh` (in [`beadhive/`](beadhive/)):

- **14 agents** — one per factory seat: `supervisor`, `director`, `custodian`, `controller`
  (control plane); `planner`, `analyst` (planning); `dispatcher`, `developer`, `reviewer`,
  `merger` (integration); `warden` (assurance); plus `triager` (triage of external reports),
  `ideator` and `spike-runner`. Each seat states its authority and limits; launch one as the
  main loop with `claude --agent bh:<seat>`.
- **Skills** — role guides (`planner`, `dispatcher`, `developer`, `reviewer`, `merger`,
  `control`), the `work` verb reference for the bead lifecycle, an `overview`
  glossary/router, `setup` + `setup-git-workspace` onboarding walkthroughs, `backfill`
  for reconciling bead provenance on an existing repo, `plugins` — the `bh plugin`
  integration router for Herdr, Orca, Observaloop, agent-hitch, and git-workspace — and
  `triage` — a robot-mode command reference for `bv` (Beads Viewer), self-gated to only
  apply when `bv` is on `PATH`.
- **Refactoring skills** — `refactor` turns a behavior-preserving restructuring statement into
  either a planning proposal or an evidence-led claimed-bead execution; `modularize` is its
  stricter extension for extracting an independently testable port/adapter module from a flat or
  tightly coupled repository.
- **Discovery and spike skills** — `vision-scan`, `brainstorm` and `propose` turn a project's
  direction documents into filed ideas and molecules; `batch-run` runs ready spikes unattended
  up to review, and `spike-report` summarizes them.
- **Intake skills** — `intake-triage` and `reproduce` handle reports imported from an issue
  tracker. Their verbs need a newer `bh` than the minimum and are off unless the host turns on
  `intake.external`.
- **Analysis** — `retro` reports where recent agent sessions spent time and tokens.
- **Planning skills** — namespaced planning-seat entry points: `/bh:plan <idea>` (idea → gated molecule),
  `/bh:replan <epic>` (re-enter planning on a spike verdict or mid-execution discovery), and
  `/bh:groom` (backlog-wide reconciliation). Each states the seat contract — deliverables are
  beads + decision records, never code — and loads the `planner` skill inline.
- **Output styles** — `planning-seat`, which pins that contract for a whole session, and two
  operator-brief styles, concise (recommended) and verbose (`/config` → Output style).
- **MCP server** — `bh-mcp` (stdio), exposing planning and hive-management tools.
- **Hooks** — before a Bash call, a hint on a direct `bd` command names the `bh` verbs that do
  the same job (`bh work ready|issue|list`, `bh plan file`, `bh report`, `bh work`); it never
  blocks the call, and the `bh bd` passthrough it mentions is off unless you turn it on. When
  `bv` is installed, triage-shaped reads also point at its `--robot-*` output. A second hook
  auto-approves read-only `bd`/`bh` calls. At session start, `bh hive context --hook-json`
  adds AGF steering for a registered hive that carries no plugin files on disk.

Start with the `overview` skill for the mental model (hives, molecules, seats, planes).

## Compatibility note

The agent definitions use a `skills:` frontmatter key to preload their role skills. On Claude
Code versions without `skills:` preload support the key is ignored; the agents still work —
they load their skills via the `Skill` tool on demand.

The runtime preflight is intentionally blocking: when `bh` is missing or older than the
minimum, the hooks deny `bh`/`bd` Bash calls and the plugin's `bh` MCP tools until you
upgrade. They check again before refusing, so an install or upgrade takes effect in the same
session, and they never refuse `bh --version`, `bh doctor` or `bh host runtime`. If the
SessionStart check did not run, the guard stays open and the normal permission flow applies.

The `SessionStart` hive-context injection reaches Claude Code only — it feeds steering into the
live session. Other harnesses (e.g. Codex) read steering from an on-disk `AGENTS.md`, so a
zero-footprint hive still needs `bh hive onboard --furnish`/`--agents` to write that file for
them; the registry-only path does not cover them.

See [CHANGELOG.md](CHANGELOG.md) for what changed.

## License

[MIT](LICENSE)

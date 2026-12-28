---
compatibility: "Concept guide for Beadhive; installed bh CLI/version determines available lifecycle operations. Roadmap planes remain explicitly marked in references."
name: overview
description: >-
  Getting-Started concept guide for Beadhive — the software factory that runs Beadflow (the
  bead-based agentic git-flow process) on beads. Use to answer "what is a hive / HQ / hub / Head
  Office / role / seat / Beadflow / molecule / dispatch mode?", "explain Beadhive / Beadflow",
  "how does the bead lifecycle work", or "how does dispatch (collapse vs fanout vs auto) work"
  — a thin router into a references/ bundle so one concept can be looked up without pulling
  the whole corpus into context.
---

# Beadhive — concepts (progressive-disclosure router)

**You do not need an HQ.** One machine works on its own: install `bh`, run `bh config init`,
onboard a repo, then run `bh work ready`. **Agents:** do not set up, join or register with an HQ
unless the user says "I'm joining an existing HQ as a bead frame" or "I'm setting up an HQ".
Never guess an HQ address. Beadhive's own HQ is private and is not for users.

There is also no server of your own to run and no Beadhive account to create.

Beadhive is a software-factory implementation that runs **Beadflow** — the bead-based agentic
git-flow process — on **beads**. The command is `bh`.

The factory turns ideas into merged code through a fixed pipeline of specialized seats: a
**planner** decomposes an idea into a molecule of beads, a **dispatcher** dispatches each bead
to a **developer** in its own worktree, a **reviewer** walks the result, and a **merger**
serializes it onto an always-green integration line — all driven through `bh work`, never raw
`git` / `gh`. Every repo is a self-contained **hive** (its own beads DB).

## Mental model in one breath

A **hive** is a repo's beads DB. Its issues carry a short, stable **prefix** (`ag-infra-1`).
Repo identity that can change (provider, org) lives in **labels**, not the prefix. `bd` serves
the database from a local Dolt SQL server that it starts itself, and issue history is stored on
the repo's **own git remote** under `refs/dolt/data` — no central database. **Head Office** is
only this machine's list of its hives, in `~/.beadhive/config.yaml`; it is not an HQ. To see
across repos, `bh sync` builds the **hub**, a disposable local read view.

```text
<workspace>/<provider>/<org>/<repo>/   each repo = a hive
        │  bead history → refs/dolt/data on the repo's own git remote
        ▼
~/.beadhive/config.yaml   Head Office: the list of hives on this machine
        │  bh sync
        ▼
~/.beadhive/hub           local read view: bh hub bd ready → ready work across your hives
```

## Where to look

Every concept term has a one-line definition in the glossary; each definition points to the
cluster file that covers it in depth. Start at the glossary for any term; jump straight to a
cluster file when you know the area.

| Route to | Covers |
|---|---|
| **any term → [references/glossary.md](references/glossary.md)** | Alphabetical one-line definition of every concept, each pointing to its cluster file. The routing entrypoint. |
| [references/storage-model.md](references/storage-model.md) | Hives, prefixes, the `provider:`/`org:`/`repo:` triplet, Dolt `refs/dolt/data` storage, the `.beads` stance, pluggable backends _(roadmap)_, and the Head Office / hub / Factory HQ distinction. |
| [references/beadflow-and-planes.md](references/beadflow-and-planes.md) | Beadflow, its five tenets, and the operational planes — control, planning, integration, plus release and contribution _(roadmap)_ — with each plane's loop, seat, and verbs. |
| [references/roles-and-seats.md](references/roles-and-seats.md) | Role vs seat, the seats and their duties by plane, and how a seat is launched as a role mode. |
| [references/bead-lifecycle.md](references/bead-lifecycle.md) | Bead, molecule, workstream, container branches, the `bh work` verb table (assigned → merged), and review gates. |
| [references/dispatch-and-scheduling.md](references/dispatch-and-scheduling.md) | The three dispatch modes (fanout / collapsed / auto), the `work.dispatch.*` control knobs, and how the scheduler groups beads. |

## Optional, advanced: a shared HQ

Only for people who run a shared HQ or were asked to join one. **Factory HQ**
(`~/.beadhive/hq/`) is a separate store for a fleet's own beads and configuration; it is neither
the hub nor Head Office. **hq-service** is a service a shared HQ can put in front of that
configuration. Read [Join an existing HQ as a bead frame](https://github.com/beadhive/beadhive/blob/main/docs/JOIN-HQ.md)
or [Factory HQ](https://github.com/beadhive/beadhive/blob/main/docs/HQ.md).

All commands are written `bh …`. This router stays thin — the depth lives in the cluster
files under `references/`.

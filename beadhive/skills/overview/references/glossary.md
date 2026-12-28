# Glossary — the routing entrypoint

One-line definition of every Beadhive / Beadflow concept term, alphabetical, each pointing to the
cluster file that covers it in depth. Start here for any term; follow the pointer for detail.
Terms tagged _(roadmap)_ are settled design on the near-term roadmap.

- **analyst** — the seat (`analyst/`) that does read-only codebase + web research for the planner;
  never implements. → [roles-and-seats.md](roles-and-seats.md)
- **assurance plane** _(proposed)_ — the cross-cutting gate layer where the warden attaches
  security + policy gates at pre-merge / pre-cut / pre-publish. → [beadflow-and-planes.md](beadflow-and-planes.md)
- **auto** — dispatch mode that collapses an epic only within `auto_budget` and single tier/gate,
  else fans out. → [dispatch-and-scheduling.md](dispatch-and-scheduling.md)
- **backend** — the storage engine for beads; `bd` is the only one `bh` ships. Others behind a
  common jsonl interchange are a _(roadmap)_ design. → [storage-model.md](storage-model.md)
- **batch group** — several beads run in one shared worktree and merged once, subject to the
  scheduler's four guards. → [dispatch-and-scheduling.md](dispatch-and-scheduling.md)
- **bead** — the atomic unit of work; a single issue driven through its lifecycle by `bh work`.
  → [bead-lifecycle.md](bead-lifecycle.md)
- **Beadflow** — the abstract, tracker-independent bead-based process this plugin drives;
  Beadhive is the factory that instantiates it on beads. → [beadflow-and-planes.md](beadflow-and-planes.md)
- **`bh plugin`** — the CLI namespace for installed Beadhive integrations; use the
  [`bh:plugins` router](../../plugins/SKILL.md) to choose focused configuration and operational
  guidance, then probe the installed help for current syntax.
- **collapse (collapsed)** — dispatch mode: one collapsed dispatcher works every ready bead
  sequentially in one shared worktree, merged once. → [dispatch-and-scheduling.md](dispatch-and-scheduling.md)
- **container branch** — the `wt/bead/<type>/<id>` branch of an epic (`wt/bead/epic/<id>`) that
  its children fork from and land on. → [bead-lifecycle.md](bead-lifecycle.md)
- **contribution plane** _(partial)_ — the sibling-to-integration plane that fork-and-PRs work
  upstream over external hives; dossier (`bh hive contrib-profile`) and human-gated issue publish
  (`bh contrib`) ship today, the code-PR path is roadmap. → [beadflow-and-planes.md](beadflow-and-planes.md)
- **contributor** _(roadmap seat)_ — the persistent, hive-scoped seat (`contrib/`) that owns a
  target-repo dossier and drives gated upstream publication; no role skill yet, but `bh contrib`
  commands require its identity. → [roles-and-seats.md](roles-and-seats.md)
- **control plane** — the governing plane where the four control seats (supervisor · director ·
  custodian · controller) run the factory itself. → [beadflow-and-planes.md](beadflow-and-planes.md)
- **controller** — the control seat (`ctrl/`) that reads factory telemetry/efficiency; read-mostly,
  no lifecycle mutation. → [roles-and-seats.md](roles-and-seats.md)
- **custodian** — the control seat (`cust/`) that owns config + secrets + repo provisioning +
  cleanup; the only control seat touching key material. → [roles-and-seats.md](roles-and-seats.md)
- **delivery plane** _(roadmap)_ — the sequential release → deploy → running plane where the
  operator reconciles desired-state. → [beadflow-and-planes.md](beadflow-and-planes.md)
- **developer** — the seat (`dev/`) that takes one assigned bead to a reviewable
  state in its ephemeral worktree, then submits. → [roles-and-seats.md](roles-and-seats.md)
- **director** — the control seat (`dir/`) that owns intake + fleet work routing and the interface
  to the per-hive dispatchers. → [roles-and-seats.md](roles-and-seats.md)
- **dispatcher** — the Integration seat (`disp/`; was `coordinator`) that delivers
  an epic; one seat parameterized by scope × mode (fanout/collapsed). → [roles-and-seats.md](roles-and-seats.md)
- **external hive** — a virtualized `kind=external` view of a repo outside the factory boundary,
  contributed to by fork-and-PR; unlike plain `kind=fork`, it forces pushes to `origin` and bases
  worktrees off `upstream`. → [storage-model.md](storage-model.md)
- **Factory HQ** — optional, advanced: the store of a shared HQ (its own beads and fleet
  configuration, `~/.beadhive/hq`, `bh hq`). One machine needs none; it is not the hub. →
  [storage-model.md](storage-model.md)
- **fanout** — the default dispatch mode: each ready bead gets its own developer sub-agent and
  worktree, run in parallel. → [dispatch-and-scheduling.md](dispatch-and-scheduling.md)
- **Gas Town** — the retired, non-normative nickname layer that mapped aliases onto canonical
  seats; historical only. → [roles-and-seats.md](roles-and-seats.md)
- **Head Office** — the workspace registry at `~/.beadhive/config.yaml → managed_repos`, one entry per
  hive; partitioned across the control seats. A local file, not an HQ. →
  [storage-model.md](storage-model.md)
- **hive** — one repo's beads DB, Dolt, with its local state under the gitignored `.beads/`. →
  [storage-model.md](storage-model.md)
- **hq-service** — optional, advanced: a service a shared HQ can put in front of its
  configuration. One machine needs none. → [storage-model.md](storage-model.md)
- **hub** — the disposable local read view across your hives (`~/.beadhive/hub`), built by
  `bh sync`; needs no HQ. → [storage-model.md](storage-model.md)
- **integration plane** — the execution plane where dispatcher → developer → merger land a
  molecule on an always-green line. → [beadflow-and-planes.md](beadflow-and-planes.md)
- **merger** — the seat (`merge/`) that serializes approved beads onto the
  integration branch, `--no-ff`, preserving history. → [roles-and-seats.md](roles-and-seats.md)
- **molecule** — an epic plus its child issues plus their dependency DAG (see swarm). →
  [bead-lifecycle.md](bead-lifecycle.md)
- **operator** _(roadmap)_ — the Delivery seat (`ops/`) that reconciles a release + IaC/gitops
  desired-state into a deployed system. → [roles-and-seats.md](roles-and-seats.md)
- **planner** — the seat (`plan/`) that turns a raw idea into a gated
  molecule. → [roles-and-seats.md](roles-and-seats.md)
- **planning plane** — the upstream plane where the planner decomposes an idea into a gated
  molecule. → [beadflow-and-planes.md](beadflow-and-planes.md)
- **prefix** — a hive's short, stable issue handle, derived from `org` + `repo` and excluding the
  provider. → [storage-model.md](storage-model.md)
- **releaser** _(roadmap)_ — the Release seat (`release/`) that cuts a release (version,
  changelog, tag). → [roles-and-seats.md](roles-and-seats.md)
- **release plane** _(roadmap)_ — the deliberate, gated plane that cuts a release (version
  determination + `cz` gate), distinct from integration. → [beadflow-and-planes.md](beadflow-and-planes.md)
- **reviewer** — the seat (`rev/`) that walks an approved branch and resolves or bounces its review
  gate. → [roles-and-seats.md](roles-and-seats.md)
- **role** — the abstract archetype of a job (duties, skill, tools, model), instanced as a seat.
  → [roles-and-seats.md](roles-and-seats.md)
- **scheduler** — `bh work schedule`, which forms groups (child epics, planner batches, private
  chains, singletons) under four guards. → [dispatch-and-scheduling.md](dispatch-and-scheduling.md)
- **seat** — a role instance bound to an identity + permission archetype (`disp/<name>`,
  `dev/<name>`), a worktree, and a hive. → [roles-and-seats.md](roles-and-seats.md)
- **session** — a running loop (agent or human) that MAY hold multiple seats over its life, but
  wields exactly one seat's permissions per action. → [roles-and-seats.md](roles-and-seats.md)
- **supervisor** — the control seat (`super/`) that governs the whole
  factory + policy and launches the other control seats. → [roles-and-seats.md](roles-and-seats.md)
- **swarm** — the beads-primitive term for a molecule (epic + children + dep DAG). →
  [bead-lifecycle.md](bead-lifecycle.md)
- **triplet** — the `provider:` / `org:` / `repo:` labels that carry a hive's identity on every
  issue. → [storage-model.md](storage-model.md)
- **verifier** _(lens)_ — the Assurance lens (`verify/`) for acceptance/e2e (developer-check +
  reviewer-demo + CI); a seat only when e2e needs its own identity. → [roles-and-seats.md](roles-and-seats.md)
- **warden** — the Assurance seat (`warden/`) that gates security + policy only (secret-scan, SBOM,
  policy-as-code); read + block, no writes. → [roles-and-seats.md](roles-and-seats.md)
- **workstream** — an epic-of-epics: an `issue_type=epic` bead whose children are themselves
  epics. → [bead-lifecycle.md](bead-lifecycle.md)

# Acceptance duties by change type

Detail for the planner's "Acceptance carries the duties" rule. Classify each bead's change
types, then copy each type's duties into that bead's `acceptance`. The hive's **rules registry**
(and its policy ADRs) is the source of truth for the exact duties; the lists below are the
fallback while a hive has no registry. When the registry and this file disagree, the registry wins.

## Change types and fallback duties

| Change type | Duties to pull into acceptance |
|---|---|
| New config key | Default stated and opt-in/off unless correctness forces otherwise; documented where config is documented; behavior with the key absent covered; a stale in-flight tree that lacks the key still loads. |
| New test | Deterministic: injected clocks, no sleeps or retries; hermetic (planted dummy values only, no real secrets or host state); runs inside the hive's gate and within its time budget. |
| Validator, gate, or trust file | Fails closed; bootstrap case (the file or check not yet present on the target) handled explicitly; negative test proves it rejects; change reviewed by someone other than the author of the thing it checks. |
| Deleted or moved file | Every referrer found and updated (docs, configs, skills, generated artifacts, tests); a grep for the old path is part of acceptance; a redirect or deprecation path if external consumers exist. |
| Wire or contract change | Compatibility with the previous version stated (older reader on newer writer and the reverse); version or schema bump; contract tests updated; see rollout ordering below. |

A bead may have several types; take the union. State the classification in the bead's
`design` so the reviewer can check it.

## Rollout ordering

Add a **rollout-ordering** section to the bead (or its epic) whenever the *installed* version
reads or verifies what the change touches: config it loads, files it validates, a protocol it
speaks, a generated artifact it checks. The section says which side lands first and why the
other order breaks:

- Producer before consumer, or consumer tolerant first, then producer.
- What a stale installed version does when it meets the new shape (ignore, warn, refuse).
- Whether the change must ship in a release before dependents are enabled, and what flag or
  version gates the switch.
- Rollback: is the new shape still readable after reverting?

If the answer is "nothing installed reads it", say so in one line instead.

## Governing ADRs per bead

For each bead, look up its paths in the hive's **path-to-ADR map** and cite the governing
ADRs in the bead's `design` (id and the clause that binds). If the hive has no map, grep the
policy ADRs and the rules registry for the touched areas and cite what you find; if none
apply, say "no governing ADR found". Acceptance must not contradict a cited ADR; if it must,
the bead is a decision bead (below), not an implementation bead.

## Decision beads need unanchored review

A decision bead's acceptance requires an **independent ADR review that is unanchored**: the
reviewer gets the ADR text and the question, not the author's reasoning, preferred option, or
spike conclusions, and is asked to find the strongest objection and any conflicting ADR. The
decision bead does not close until that review is attached and its findings are answered or
accepted in the ADR.

## Evidence levels

Every spike verdict and ADR claim carries a level, so a later reader knows what to trust:

- **measured** — reproduced by a run or a number captured in this work (cite the artifact).
- **documented** — stated by a primary source (spec, vendor docs, existing ADR); cite it.
- **inferred** — reasoned from the above, not itself checked.
- **assumed** — believed, unverified. A GO that rests on an assumed claim is a conditional GO
  and names the follow-up that would check it.

## Parallel molecules: hotspot overlap

Before filing a molecule while others are open, compare the files and areas it touches with
those of the open molecules (specs, design fields, the hive's path-to-ADR map as a coarse
proxy). Where they overlap on a hotspot (shared registry, config schema, generated artifact,
central module), either **sequence** them with a dep or kickoff order, or **batch** the
colliding beads into one unit. Record the overlap and the choice in the epic's `design`.

#!/usr/bin/env bash
# Non-blocking steering hint: nudge direct `bd` calls toward the `bh` verbs that
# run on a default install (the raw passthrough is off by default). For triage/groom/plan/schedule shaped calls, also
# points at bv's --robot-* output when bv is installed (later: a bh verb
# that wraps bv, preferred over raw bv once one exists). Never blocks and
# never changes the permission decision.
command -v jq >/dev/null 2>&1 || exit 0
cmd=$(jq -r '.tool_input.command // empty' 2>/dev/null)
# ponytail: matches `bd` at command start or after ;|&& — misses `FOO=1 bd`, fine
grep -qE '(^|[;&|][;&|]?[[:space:]]*)bd[[:space:]]' <<<"$cmd" || exit 0

msg='beadhive plugin: in a bh-managed hive, use bh verbs instead of direct `bd`, which skips hive conventions such as the provider/org/repo labels. Read with `bh work ready|issue|list`, file a molecule with `bh plan file`, file a single bug, feature or chore with `bh report <hive> <title>`, and drive beads with `bh work`. The `bh bd` passthrough is off by default and only the operator turns it on (`bh config set passthrough.bd_enabled true`, or BH_BD_PASS_ENABLED=1). This call was not blocked, and a raw `bd` read still works.'

if grep -qE '(^|[;&|][;&|]?[[:space:]]*)bd[[:space:]]+(ready|list|blocked|stale|orphans)([[:space:]]|$)' <<<"$cmd" \
  && command -v bv >/dev/null 2>&1; then
  # ponytail: stub for a future `bh config get integrations.bv.enabled` — bh
  # has no such key yet, so an absent/errored read is treated as enabled;
  # only an explicit "false" opts out. Once a bh verb wraps bv, prefer
  # steering there over raw bv, same as bh over raw bd above.
  enabled=$(bh config get integrations.bv.enabled 2>/dev/null)
  if [[ "$enabled" != false ]]; then
    msg+=' For triage/grooming/planning/scheduling, bv is installed — prefer its --robot-triage/--robot-next/--robot-plan/--robot-insights output over bd queries (the triage skill).'
  fi
fi

jq -n --arg msg "$msg" '{hookSpecificOutput:{hookEventName:"PreToolUse",additionalContext:$msg}}'
exit 0

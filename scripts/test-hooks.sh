#!/usr/bin/env bash
# Self-test for the plugin's PreToolUse hook scripts.
set -u
plugin_root=${1:-${BH_CLAUDE_ARTIFACT_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}/beadhive}
cd "$plugin_root"
STEER=scripts/bd-steer.sh
APPROVE=scripts/approve-readonly.sh
PREFLIGHT=scripts/bh-preflight.sh
COMPATIBILITY=scripts/bh-compatibility.sh
fail=0
test_tmp=$(mktemp -d)
orig_compatibility=$(mktemp)
cp "$COMPATIBILITY" "$orig_compatibility"
trap 'cp "$orig_compatibility" "$COMPATIBILITY"; rm -rf "$test_tmp" "$orig_compatibility"' EXIT
export TMPDIR="$test_tmp"

run() { # run <script> <tool_name> <command> [session] [path] -> HINT | ALLOW | DENY | PASS
  local out
  out=$(jq -n --arg t "$2" --arg c "$3" --arg sid "${4:-test-session}" \
    '{session_id:$sid,tool_name:$t,tool_input:{command:$c}}' | PATH="${5:-$PATH}" "$1")
  if [[ "$out" == *'"permissionDecision":"allow"'* ]]; then echo ALLOW
  elif [[ "$out" == *'"permissionDecision":"deny"'* ]]; then echo DENY
  elif [[ "$out" == *additionalContext* ]]; then echo HINT
  else echo PASS; fi
}

t() { # t <script> <tool_name> <command> <expected> [session] [path]
  local got; got=$(run "$1" "$2" "$3" "${5:-test-session}" "${6:-}")
  if [[ "$got" != "$4" ]]; then
    echo "FAIL: $2 '$3' -> $got (want $4)"; fail=1
  fi
}

tc() { # tc <script> <tool_name> <command> <substring> <yes|no> [path] -> asserts substring in/out of raw output
  local out
  out=$(jq -n --arg t "$2" --arg c "$3" --arg sid test-session \
    '{session_id:$sid,tool_name:$t,tool_input:{command:$c}}' | PATH="${6:-$PATH}" "$1")
  if [[ "$5" == yes && "$out" != *"$4"* ]]; then
    echo "FAIL: expected '$3' hint to mention '$4' (got: $out)"; fail=1
  fi
  if [[ "$5" == no && "$out" == *"$4"* ]]; then
    echo "FAIL: expected '$3' hint to NOT mention '$4' (got: $out)"; fail=1
  fi
}

stub_bv_path() { # stub_bv_path <present|absent> <enabled|disabled> -> isolated PATH
  local bin="$test_tmp/bin-bv-$1-$2"
  mkdir -p "$bin"
  if [[ "$1" == present ]]; then
    printf '#!/usr/bin/env bash\necho "bv stub"\n' >"$bin/bv"
    chmod +x "$bin/bv"
  fi
  cat >"$bin/bh" <<EOF
#!/usr/bin/env bash
if [[ "\$1 \$2 \$3" == "config get integrations.bv.enabled" ]]; then
  [[ "$2" == enabled ]] && echo true || echo false
  exit 0
fi
echo "unexpected bh invocation: \$*" >&2
exit 1
EOF
  chmod +x "$bin/bh"
  ln -sf "$(command -v jq)" "$bin/jq" 2>/dev/null
  printf '%s:/usr/bin:/bin' "$bin"
}

preflight() { # preflight <session_id> <path> -> HINT | PASS
  local out
  out=$(jq -n --arg sid "$1" '{session_id:$sid}' | PATH="$2" "$PREFLIGHT")
  if [[ "$out" == *additionalContext* ]]; then echo HINT; else echo PASS; fi
}

stub_path() { # stub_path <version|absent> <include_jq>
  local bin="$test_tmp/bin-$1-$2"
  mkdir -p "$bin"
  if [[ "$1" != absent ]]; then
    printf '#!/usr/bin/env bash\necho "bh version %s"\n' "$1" >"$bin/bh"
    chmod +x "$bin/bh"
  fi
  if [[ "$2" == jq && -n "$(command -v jq)" ]]; then
    ln -sf "$(command -v jq)" "$bin/jq"
  fi
  printf '%s:/usr/bin:/bin' "$bin"
}

expect_preflight() { # expect_preflight <session> <version|absent> <include_jq> <expected>
  local path got
  path=$(stub_path "$2" "$3")
  got=$(preflight "$1" "$path")
  if [[ "$got" != "$4" ]]; then
    echo "FAIL: preflight $2 jq=$3 -> $got (want $4)"; fail=1
  fi
}

# steer: hint on direct bd, silent otherwise
t "$STEER" Bash 'bd show x'            HINT
t "$STEER" Bash 'cd /tmp && bd list'   HINT
t "$STEER" Bash 'bh bd show x'         PASS
t "$STEER" Bash 'git log'              PASS
tc "$STEER" Bash 'bd show x' 'bh work ready|issue|list' yes
tc "$STEER" Bash 'bd show x' 'off by default' yes
tc "$STEER" Bash 'bd show x' 'switch to `bh bd`' no

# steer: triage-shaped bd calls conditionally mention bv when enabled and on PATH
tc "$STEER" Bash 'bd ready'  'bv' yes "$(stub_bv_path present enabled)"
tc "$STEER" Bash 'bd ready'  'bv' no  "$(stub_bv_path present disabled)"
tc "$STEER" Bash 'bd ready'  'bv' no  "$(stub_bv_path absent enabled)"
tc "$STEER" Bash 'bd show x' 'bv' no  "$(stub_bv_path present enabled)"
t  "$STEER" Bash 'bh bd ready' PASS

# approve: read-only bd/bh allowed
t "$APPROVE" Bash 'bd show x'                     ALLOW
t "$APPROVE" Bash 'bd list --json'                ALLOW
t "$APPROVE" Bash 'bd --help'                     ALLOW
t "$APPROVE" Bash 'bh bd list'                    ALLOW
t "$APPROVE" Bash 'bh -r beadhive/foo bd show y'  ALLOW
t "$APPROVE" Bash 'bh --all bd list'              ALLOW
t "$APPROVE" Bash 'bh work check'                 ALLOW
t "$APPROVE" Bash 'bh work --help'                ALLOW
t "$APPROVE" Bash 'bh plan show'                  ALLOW
t "$APPROVE" Bash 'bh hive list'                  ALLOW

# approve: mutating, compound, or unrelated falls through to a prompt
t "$APPROVE" Bash 'bd update x --status done'     PASS
t "$APPROVE" Bash 'bd create foo'                 PASS
t "$APPROVE" Bash 'bd delete x'                   PASS
t "$APPROVE" Bash 'bh work merge'                 PASS
t "$APPROVE" Bash 'bh hive onboard github/x/y'    PASS
t "$APPROVE" Bash 'bh config set a b'             PASS
t "$APPROVE" Bash 'bd show x && rm -rf /'         PASS
t "$APPROVE" Bash 'bd list > /tmp/x'              PASS
t "$APPROVE" Bash 'bd list | tee /tmp/x'          PASS
t "$APPROVE" Bash 'git status'                    PASS

# approve: read-only bh MCP tools (matcher pre-scopes; script trusts mcp__*)
t "$APPROVE" mcp__plugin_bh_bh__hives_status ''   ALLOW
t "$APPROVE" mcp__bh__plan_check ''               ALLOW

# preflight: missing/too-old blocks, lower-bound-compatible versions pass.
# HOME is emptied so the probe cannot find this host's own bh.
mkdir -p "$test_tmp/home"
real_home=$HOME
export HOME="$test_tmp/home"
unset BH_HOME

expect_preflight missing absent jq HINT
none=$(stub_path absent jq)
t "$APPROVE" Bash 'bh work ready' DENY missing "$none"
t "$APPROVE" Bash 'bd list' DENY missing "$none"
t "$APPROVE" mcp__plugin_bh_bh__plan_check '' DENY missing "$none"

expect_preflight old 0.35.11 jq HINT
t "$APPROVE" Bash 'bh work ready' DENY old "$(stub_path 0.35.11 jq)"

expect_preflight ok 0.36.0 jq PASS
t "$APPROVE" Bash 'bh work ready' ALLOW ok

expect_preflight future 0.55.0 jq PASS
t "$APPROVE" Bash 'bh work ready' ALLOW future

# preflight reads the repository-owned compatibility constant.
sed 's/BH_REQUIRED_VERSION=">=0.36.0"/BH_REQUIRED_VERSION=">=0.60.0"/' "$orig_compatibility" >"$COMPATIBILITY"
expect_preflight manifest 0.36.0 jq HINT
cp "$orig_compatibility" "$COMPATIBILITY"

# The deny path probes again: the cached verdict may predate an install or upgrade.
expect_preflight stale 0.35.11 jq HINT
old_path=$(stub_path 0.35.11 jq)
t "$APPROVE" Bash 'bh work ready' DENY stale "$old_path"
t "$APPROVE" mcp__plugin_bh_bh__plan_check '' DENY stale "$old_path"
# ways out are never denied
t "$APPROVE" Bash 'bh --version'                ALLOW stale "$old_path"
t "$APPROVE" Bash 'bh --version 2>&1'           PASS  stale "$old_path"
t "$APPROVE" Bash 'bh doctor'                   PASS  stale "$old_path"
t "$APPROVE" Bash 'bh host runtime stage 1.0.0' PASS  stale "$old_path"
t "$APPROVE" Bash 'command -v bh'               PASS  stale "$old_path"
t "$APPROVE" Bash 'sh beadhive-installer.sh'    PASS  stale "$old_path"
t "$APPROVE" Bash 'bh --version && bh work ready' DENY stale "$old_path"

t "$APPROVE" Bash 'bh work ready' ALLOW stale "$(stub_path 0.36.0 jq)" # upgraded mid-session
grep -q '^verdict=ok$' "$test_tmp"/beadhive-preflight/stale*.env || { echo 'FAIL: verdict not refreshed'; fail=1; }

expect_preflight fresh absent jq HINT
t "$APPROVE" Bash 'bh work ready' ALLOW fresh "$(stub_path 0.36.0 jq)" # installed mid-session

expect_preflight offpath absent jq HINT
mkdir -p "$HOME/.beadhive/bin"
printf '#!/usr/bin/env bash\necho "bh version 0.36.0"\n' >"$HOME/.beadhive/bin/bh"
chmod +x "$HOME/.beadhive/bin/bh"
t "$APPROVE" Bash 'bh work ready' ALLOW offpath "$(stub_path absent jq)" # installed, not on PATH
rm "$HOME/.beadhive/bin/bh"

# A relative BH_HOME must not run a bh planted in the project directory.
project="$test_tmp/project"
ran="$test_tmp/planted-ran"
mkdir -p "$project/bin" "$project/rel/bin" "$project/.beadhive/bin" "$test_tmp/bhhome/bin"
for planted in "$project/bin/bh" "$project/rel/bin/bh" "$project/.beadhive/bin/bh"; do
  printf '#!/usr/bin/env bash\ntouch "%s"\necho "bh version 0.36.0"\n' "$ran" >"$planted"
  chmod +x "$planted"
done
approve="$PWD/$APPROVE"
plugin_dir=$PWD
none=$(stub_path absent jq)
for value in . rel ''; do
  expect_preflight relative absent jq HINT
  cd "$project"
  BH_HOME=$value t "$approve" Bash 'bh work ready' DENY relative "$none"
  cd "$plugin_dir"
done
[[ ! -e "$ran" ]] || { echo 'FAIL: the hook ran a bh from the project directory'; fail=1; }

printf '#!/usr/bin/env bash\necho "bh version 0.36.0"\n' >"$test_tmp/bhhome/bin/bh"
chmod +x "$test_tmp/bhhome/bin/bh"
expect_preflight absolute absent jq HINT
BH_HOME="$test_tmp/bhhome" t "$APPROVE" Bash 'bh work ready' ALLOW absolute "$none"

broken="$test_tmp/bin-broken"
mkdir -p "$broken"
ln -sf "$(command -v jq)" "$broken/jq"
for body in 'echo "bh version 0.36.0"; exit 1' 'echo nonsense' 'exec sleep 30'; do
  printf '#!/usr/bin/env bash\n%s\n' "$body" >"$broken/bh"
  chmod +x "$broken/bh"
  expect_preflight broken 0.35.11 jq HINT
  started=$SECONDS
  t "$APPROVE" Bash 'bh work ready' DENY broken "$broken:/usr/bin:/bin"
  ((SECONDS - started < 5)) || { echo "FAIL: probe outlived the hook timeout: $body"; fail=1; }
done
export HOME=$real_home

# Compatibility enforcement does not depend on jq.
expect_preflight nojq 0.36.0 nojq PASS

[[ $fail -eq 0 ]] && echo "hooks: all cases pass"
exit $fail

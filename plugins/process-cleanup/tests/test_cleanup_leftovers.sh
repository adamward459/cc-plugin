#!/bin/bash
# Tests for skills/cleanup-processes/scripts/cleanup-leftovers
# Run with: bash tests/test_cleanup_leftovers.sh
#
# Every run uses a throwaway HOME, so real Claude sessions are never read. Kill runs set the
# orphan age limits out of reach, so real orphans on this Mac are never touched: only the fake
# session files written here can match.

set -u
SCRIPT="$(cd "$(dirname "$0")/.." && pwd)/skills/cleanup-processes/scripts/cleanup-leftovers"

pass_count=0
fail_count=0

assert_eq() {
  local desc="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    pass_count=$((pass_count + 1))
    echo "ok - $desc"
  else
    fail_count=$((fail_count + 1))
    echo "not ok - $desc (expected: '$expected', got: '$actual')"
  fi
}

root="$(mktemp -d)"
cleanup() {
  pkill -KILL -f "$root/claude" 2>/dev/null
  rm -rf "$root"
}
trap cleanup EXIT

# A copied binary must be re-signed, or macOS kills it at launch.
cp /bin/sleep "$root/claude"
codesign -s - -f "$root/claude" 2>/dev/null
mkdir -p "$root/home/.claude/sessions"

alive() { ps -p "$1" >/dev/null 2>&1 && echo yes || echo no; }

write_session() {
  local pid="$1" status="$2" idle_min="$3" proc_start="${4:-$(TZ=UTC ps -o lstart= -p "$1" | sed 's/[[:space:]]*$//')}"
  local since=$(( ($(date +%s) - idle_min * 60) * 1000 ))
  printf '{"pid":%s,"sessionId":"sid-%s","cwd":"/tmp","kind":"interactive","name":"fake-%s","status":"%s","statusUpdatedAt":%s,"procStart":"%s"}' \
    "$pid" "$pid" "$pid" "$status" "$since" "$proc_start" > "$root/home/.claude/sessions/$pid.json"
}

run() {
  HOME="$root/home" NOTIFY=0 MIN_AGE_MIN=999999 CLAUDE_MIN_AGE_MIN=999999 env "$@"
}

# 1. Idle Claude sessions: closed past the limit, kept otherwise.
"$root/claude" 1001 & idle_long=$!
"$root/claude" 1002 & idle_short=$!
"$root/claude" 1003 & busy=$!
"$root/claude" 1004 & reused_pid=$!
disown -a
sleep 1
write_session "$idle_long" idle 3000
write_session "$idle_short" idle 1440
write_session "$busy" busy 3000
write_session "$reused_pid" idle 3000 "Mon Jan  1 00:00:00 2024"

out="$(run CLAUDE_IDLE_MIN=0 "$SCRIPT" --kill)"
assert_eq "idle rule off when CLAUDE_IDLE_MIN=0" "yes" "$(alive "$idle_long")"

out="$(run "$SCRIPT")"
assert_eq "dry run lists the long-idle session" "1" "$(echo "$out" | grep -c "idle claude pid=$idle_long ")"
assert_eq "dry run kills nothing" "yes" "$(alive "$idle_long")"

out="$(run "$SCRIPT" --kill)"
assert_eq "closes a session idle past the limit" "no" "$(alive "$idle_long")"
assert_eq "prints the resume command" "1" "$(echo "$out" | grep -c "resume=\"claude --resume sid-$idle_long\"")"
assert_eq "keeps a session idle under the limit" "yes" "$(alive "$idle_short")"
assert_eq "keeps a busy session" "yes" "$(alive "$busy")"
assert_eq "keeps a process whose start time does not match the session file" "yes" "$(alive "$reused_pid")"

# 2. Orphaned Claude processes (parent exited, launchd owns them). Dry runs only.
( "$root/claude" 1101 >/dev/null 2>&1 & )
sleep 1
orphan="$(pgrep -f "$root/claude 1101")"
assert_eq "test orphan is owned by launchd" "1" "$(ps -o ppid= -p "$orphan" | tr -d ' ')"

out="$(HOME="$root/home" CLAUDE_IDLE_MIN=0 CLAUDE_MIN_AGE_MIN=0 "$SCRIPT")"
assert_eq "lists an orphaned claude process" "1" "$(echo "$out" | grep -c "orphan pid=$orphan ")"
assert_eq "skips a claude process whose parent is alive" "0" "$(echo "$out" | grep -c "orphan pid=$busy ")"

out="$(HOME="$root/home" CLAUDE_IDLE_MIN=0 "$SCRIPT")"
assert_eq "skips an orphan younger than CLAUDE_MIN_AGE_MIN" "0" "$(echo "$out" | grep -c "orphan pid=$orphan ")"

echo
echo "$pass_count passed, $fail_count failed"
[ "$fail_count" -eq 0 ]

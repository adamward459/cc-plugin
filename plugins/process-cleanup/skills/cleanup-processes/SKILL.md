---
name: cleanup-processes
description: Find and kill leftover processes on this Mac, such as orphaned or long-idle Claude Code sessions and their shells, MCP servers, headless browsers, dev servers, test runners and simulator log streams. Use when the user asks to clean up processes, kill leftovers or orphans, free memory, or asks what is still running from old sessions.
---

# Cleanup processes

`scripts/cleanup-leftovers` finds orphans: processes whose parent exited, so launchd (PID 1) now
owns them. It kills each orphan together with its child processes. It also closes interactive
Claude sessions that have been idle too long.

| Kind | Rule |
| --- | --- |
| Claude: `claude` binary, anything under `~/.claude/` (Bash tool shells, plugins) | orphan, at least `CLAUDE_MIN_AGE_MIN` old (10). No CPU limit: a stuck orphan session often spins. |
| Dev leftovers: MCP servers, chrome-devtools, Playwright, `npx`/`npm exec`, http-server, jest, vitest, tsserver, eslint, Metro, `next dev`, esbuild, `simctl … log stream`, frida-helper | orphan, at least `MIN_AGE_MIN` old (60), CPU below `MAX_CPU` (2%) |
| Idle Claude session: `~/.claude/sessions/<pid>.json` has `status: idle` | idle at least `CLAUDE_IDLE_MIN` (2880, 2 days). The log line has the `claude --resume <id>` command to reopen it. Never the session that runs the script. |
| Kept: argent tool-server, watchman, adb server, ssh-agent and gpg-agent, cursor-agent, herdr, anything in a `.app` bundle, system services | never killed |

A live Claude session is never an orphan: its parent is the terminal shell. Only the idle rule
closes one. A session that is waiting on a background job or a monitor also shows `idle`.

## Steps

1. Dry run: `${CLAUDE_SKILL_DIR}/scripts/cleanup-leftovers`
2. Look for orphans that the script missed:
   `ps -U "$USER" -o pid=,ppid=,etime=,rss=,%cpu=,command= | grep -E '^ *[0-9]+ +1 '`
   Skip `.app` bundles and system paths. Report anything that looks like dev leftovers, but do
   not kill it. Name the pattern that would cover it, so the user can add it to `KILL_PATTERNS`.
3. Show the user one table: PID, what it is, age or idle time, memory. Put the script's kill list first and the
   report-only rows second.
4. Kill only when the user confirms, or when the request already said to kill
   ("kill the leftovers", "clean them up"): run the script with `--kill`. For idle sessions, give
   the user each `claude --resume` command from the output. It sends SIGTERM, and
   after 5 seconds SIGKILL to anything still running, then posts a macOS notification.
5. Run the dry run again and report what is left.

## Config

Set the limits as environment variables for one run, or put them in
`~/.config/cleanup-leftovers.conf`: `MIN_AGE_MIN`, `MAX_CPU`, `CLAUDE_MIN_AGE_MIN`,
`CLAUDE_IDLE_MIN` (0 turns the idle rule off).
To keep a process type, add it to `KEEP_PATTERNS` in the script. To clean up a new type, add it
to `KILL_PATTERNS`. Every run is logged to `~/Library/Logs/cleanup-leftovers.log`.

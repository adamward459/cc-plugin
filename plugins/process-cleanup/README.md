# process-cleanup

Finds and kills leftover processes on macOS:

- orphaned Claude Code processes and their shells, MCP servers, headless browsers, dev servers, test runners and simulator log streams (processes whose parent exited)
- interactive Claude sessions that have been idle for more than an hour. Each closed session is logged with the `claude --resume <id>` command that reopens it.

## Install

```bash
claude plugin marketplace add adamward459/cc-plugin
claude plugin install process-cleanup@adamward459-cc-plugin
```

Then run `/process-cleanup:cleanup-processes` in Claude Code. Limits and the keep and kill lists are in [SKILL.md](skills/cleanup-processes/SKILL.md) and at the top of the script.

## Tests

```bash
bash tests/test_cleanup_leftovers.sh
```

Uses fake `claude` processes and a throwaway `HOME`. It never reads your real Claude sessions or kills real processes.

# cc-plugin

Personal Claude Code plugins.

| Plugin | What it does |
| --- | --- |
| `tsrs-lsp` | TypeScript/JavaScript code intelligence using [tsrs](https://github.com/oxc-project/tsrs), the Rust port of TypeScript 7. See [plugins/tsrs-lsp](plugins/tsrs-lsp/README.md). |
| `process-cleanup` | Finds and kills leftover processes on macOS: orphaned or long-idle Claude Code sessions, MCP servers, headless browsers, dev servers, test runners. Run `/process-cleanup:cleanup-processes`. |

## Install

```bash
claude plugin marketplace add adamward459/cc-plugin
claude plugin install tsrs-lsp@adamward459-cc-plugin
claude plugin install process-cleanup@adamward459-cc-plugin
```

## Tests

```bash
bash tests/test_cleanup_leftovers.sh
```

Uses fake `claude` processes and a throwaway `HOME`. It never reads your real Claude sessions or kills real processes.

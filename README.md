# cc-plugin

Personal Claude Code plugins.

| Plugin | What it does |
| --- | --- |
| `tsrs-lsp` | TypeScript/JavaScript code intelligence using [tsrs](https://github.com/oxc-project/tsrs), the Rust port of TypeScript 7. See [plugins/tsrs-lsp](plugins/tsrs-lsp/README.md). |
| `process-cleanup` | Finds and kills leftover processes on macOS: orphaned or long-idle Claude Code sessions, MCP servers, headless browsers, dev servers, test runners. See [plugins/process-cleanup](plugins/process-cleanup/README.md). |

## Install

```bash
claude plugin marketplace add adamward459/cc-plugin
claude plugin install tsrs-lsp@adamward459-cc-plugin
claude plugin install process-cleanup@adamward459-cc-plugin
```

## Validate and test

```bash
pnpm validate
pnpm test
```

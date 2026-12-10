# tsrs-lsp

Gives Claude Code TypeScript and JavaScript code intelligence (go to definition, find references, diagnostics) through [tsrs](https://github.com/oxc-project/tsrs), the Rust port of TypeScript 7. Use it instead of the official `typescript-lsp` plugin.

## Install tsrs

Pick one:

```bash
pnpm add -D tsrs                          # per project
npm install --prefix ~/.tsrs tsrs         # once for your user
```

If neither is found, the plugin falls back to `npx -y tsrs`.

## Install the plugin

```bash
claude plugin marketplace add adamward459/cc-plugin
claude plugin install tsrs-lsp@adamward459-cc-plugin
claude plugin disable typescript-lsp@claude-plugins-official
```

## How it finds tsrs

`scripts/tsrs-lsp` runs `tsrs --lsp --stdio` from the first place it finds:

1. `./node_modules/.bin/tsrs` in the project
2. `tsrs` on `PATH`
3. `~/.tsrs/node_modules/.bin/tsrs`
4. `npx -y tsrs`

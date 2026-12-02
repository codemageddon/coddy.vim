# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Neovim configuration using the built-in `vim.pack` package manager (not lazy.nvim or packer). Uses `NVIM_APPNAME=nvim12`, so data lives in `~/.local/share/nvim12/`.

## Architecture

Config is split across `init.lua` and `plugin/` directory. Neovim auto-sources all files in `plugin/` alphabetically during startup.

- **`init.lua`** — leader key, options, global keymaps, autocommands. No plugin code.
- **`lsp/`** — one file per LSP server (e.g. `gopls.lua`, `lua_ls.lua`). Neovim reads these automatically for `vim.lsp.enable()`.
- **`plugin/`** — one file per plugin, each self-contained: `vim.pack.add()` + `setup()` + keymaps together.
  - `00-catppuccin.lua` — prefixed to load colorscheme first (alphabetical order matters).
  - `00-rustaceanvim.lua` — Rust LSP + neotest adapter + the codelldb DAP adapter. Prefixed `00-` so it loads before `neotest.lua`, which does `require("rustaceanvim.neotest")`.
  - `blame.lua` — git blame toggle.
  - `codereview.lua` — code review integration (depends on plenary).
  - `coverage.lua` — `nvim-coverage`, coverage signs and summary. Also owns the Rust coverage command (`<leader>tR`, `cargo llvm-cov`), since Rust cannot use the Go pattern.
  - `dap.lua` — `nvim-dap` + `nvim-dap-ui` + `nvim-dap-virtual-text`, plus the Go (`nvim-dap-go`) and Python (`nvim-dap-python`) adapters. Keymaps under `<leader>d`.
  - `lsp.lua` — all `vim.lsp.enable()` calls. LSP tools are installed via mise, not mason.
  - `neotest.lua` — test runner with Python, Go and Rust adapters.
  - `snacks.lua` — picker, explorer, lazygit, indent, dashboard. Also declares `nvim-web-devicons` (used for file icons) and has an `LspAttach` autocmd for LSP navigation keymaps via Snacks picker.
  - `window-picker.lua` — `s1n7ax/nvim-window-picker`, `<leader>wg` to jump to a picked window.

## Key conventions

- `vim.pack.add()` accepts either an array of spec objects `vim.pack.add({ { src = "..." } })` or plain URL strings `vim.pack.add({ "https://..." })`. Use spec objects when extra fields are needed (e.g. `version`).
- Lock file: `nvim-pack-lock.json`.
- `vim.g.start_time` is set in `init.lua` and read by `plugin/snacks.lua` for the dashboard startup timer.
- The file tree is the Snacks explorer (`<leader>e`), configured under `picker.sources.explorer` in `plugin/snacks.lua`. It replaces netrw. `<S-CR>` or `w` opens the item in a window picked via letter hints; `Y` opens a copy-path menu. Rename/move go through `Snacks.rename.rename_file`, so LSP `workspace/willRenameFiles` fires and imports update; create/delete are not LSP-notified.
- Setting `preset.keys` on the dashboard replaces the default key list rather than merging, so the whole list is spelled out in `plugin/snacks.lua`.
- Formatting is handled by conform.nvim (not LSP formatting). StyLua for Lua, ruff for Python, goimports+gci+gofumpt+golines for Go, rustfmt for Rust, jq for JSON, prettier for CSS/YAML.
- **Rust LSP is the one exception to the `lsp/<server>.lua` + `vim.lsp.enable()` pattern.** rustaceanvim starts and owns its own rust-analyzer client, so `rust-analyzer` must stay out of the `servers` list in `plugin/lsp.lua` and there is no `lsp/rust-analyzer.lua`. Adding either back attaches two clients to every Rust buffer. Server settings go in `vim.g.rustaceanvim.server.default_settings`.
- **`:LspRestart` must only stop clients whose name is in the `servers` list.** It re-attaches by firing `FileType` for the `nvim.lsp.enable` augroup, which rustaceanvim does not use — so stopping rust-analyzer there kills it for the rest of the session. The buffer-local LSP keymaps from the `LspAttach` autocmd in `plugin/snacks.lua` survive the detach, so `gd`/`gr` still fire and report "no results found" instead of erroring, which makes this look like a broken keymap rather than a missing client. Restart Rust with `:RustAnalyzer restart` (buffer-local command from rustaceanvim's `ftplugin/rust.lua`; subcommands are `start`, `stop`, `restart`, `reloadSettings`, `target`, `config` — there is no `status`).
- When rust-analyzer answers `gd`/`gr` with no results but syntax highlighting and `<leader>cs` still work, the crate graph failed to load — those two are syntactic, everything else needs `cargo metadata` to have succeeded. Check the tail of `~/.local/state/nvim12/lsp.log` for `cargo metadata` failures; a manifest error anywhere in the workspace degrades rust-analyzer to `--no-deps` for the whole session, which also disables `cfg(test)` and makes `#[cfg(test)]` modules look like dead code. After fixing the manifest, reload the workspace or restart the client — rust-analyzer will not recover on its own.
- **`cargo.features = "all"` is set globally** in `plugin/00-rustaceanvim.lua`. Without it, anything behind a non-default feature is reported as `inactive_code` — a HINT carrying the LSP `Unnecessary` tag, which Neovim renders grayed out via `DiagnosticUnnecessary`, with no completion or goto inside it. Enabling all features makes that code *active* rather than merely un-grayed. The tradeoff is crates with mutually exclusive features, which cannot build with `--all-features`; clippy is the gate for those, not the editor.
- Do not reach for `diagnostics.disabled` to silence the graying. It only hides the marker — the code stays inactive, so IDE services and real errors inside it stay missing. It is also easy to get wrong: the code rust-analyzer publishes is `inactive_code` with an **underscore**, and the widely-copied hyphenated `"inactive-code"` is silently a no-op.
- A file whose *first line* is an inner `#![cfg(...)]` that evaluates false is a different symptom: the module leaves the crate graph entirely and reports `unlinked-file` (no `Unnecessary` tag, so no graying). `cargo.features` fixes both cases.
- `check.features` is left unset; per the rust-analyzer config schema it defaults to `cargo.features`, so clippy runs inherit `--all-features` too.
- Settings changes need `:RustAnalyzer restart` — `:LspRestart` deliberately skips this client (see above).
- Testing is neotest (`<leader>t`), with `neotest-python` (auto-detects pytest and the local venv), `neotest-golang`, and rustaceanvim's bundled adapter. The Rust adapter uses `cargo test` and switches to `cargo nextest run` only when `cargo-nextest` is on PATH.
- Test discovery needs treesitter parsers for `python`, `go` and `rust` — they are in the `install()` list in `plugin/treesitter.lua`.
- Coverage is nvim-coverage, which only *parses* a report; it never runs tests. Go works end to end because `plugin/neotest.lua` passes `-coverprofile=coverage.out`. Python needs a `.coverage` file and the `coverage` CLI in the active venv.
- **Rust coverage does not go through nvim-coverage's `lang.rust` at all.** That default shells out to `grcov` against `.profraw` files, and nothing in this config ever produces them: the Rust neotest adapter is rustaceanvim's, which builds its command from rust-analyzer runnables and accepts no user args or env (`runnables.get_command` returns exe/args/cwd/env and the run spec is built verbatim from those). rust-analyzer has no `runnables.extraEnv` either — only `cargo.extraEnv` and `check.extraEnv`, which govern rust-analyzer's own cargo calls — so `RUSTFLAGS=-C instrument-coverage` **cannot** be injected into a `<leader>t` run. Do not try; there is no hook.
- Instead `plugin/coverage.lua` defines `<leader>tR` (buffer-local to Rust, same pattern as `<leader>dR`), which runs `cargo llvm-cov --lcov --output-path target/llvm-cov/lcov.info` and loads it via `require("coverage").load_lcov`. cargo-llvm-cov runs the instrumented tests itself and builds into its own `target/llvm-cov-target`, so it never invalidates the normal build fingerprint. The generic lcov path caches the report under the language `common`, so `:CoverageSummary` and `<leader>tc` keep working.
- `<leader>tL` is a dispatcher: Rust buffers reload `target/llvm-cov/lcov.info`, everything else runs `:CoverageLoad`. `cargo llvm-cov`'s `--output-path` does *not* create parent directories, so the keymap mkdirs first.
- `rust_args` in `plugin/coverage.lua` deliberately omits `--all-features`, unlike the rust-analyzer setting: a coverage run has to actually build and link, and crates with mutually exclusive features cannot build that way.
- nvim-coverage treats any stderr output from its coverage command as fatal and loads nothing. If a Go/Python report silently fails to appear, append `2>/dev/null` to that language's `coverage_command`. The Rust path keys off the exit code instead, because `cargo llvm-cov` writes an `info: ... setting cfg(coverage)` line plus the whole cargo test log to stderr even on success.
- Debugging is nvim-dap (`<leader>d`). **Rust is the second exception to the one-file-per-plugin rule**: rustaceanvim owns its own DAP setup, so the codelldb adapter goes in `vim.g.rustaceanvim.dap.adapter` in `plugin/00-rustaceanvim.lua`, not in `plugin/dap.lua`. Rust sessions start from `<leader>dR` (`:RustLsp debuggables`), which is buffer-local to Rust buffers.
- Debug adapters come from the system, not mason, and are resolved at runtime so a missing one only breaks its own language. codelldb is Homebrew's; `plugin/00-rustaceanvim.lua` derives both the binary and the matching `liblldb.{dylib,so}` from `vim.fn.resolve(vim.fn.exepath("codelldb"))` — the `bin/` symlink leads to the versioned prefix that also holds `libexec/lldb/`. Never hardcode either path. Go needs `dlv` on PATH; Python needs `debugpy` installed **once globally** (`mise use -g pipx:debugpy`), not per project venv.
- **The argument to `require("dap-python").setup()` selects the interpreter for the *adapter* process, not the debuggee.** That is why `"debugpy-adapter"` (the console script the pipx install puts on PATH) is correct there — `nvim-dap-python` special-cases that basename and execs the shim directly instead of `<python> -m debugpy.adapter`. Passing a project venv python there is a category error: it works, but it constrains nothing about how your code runs.
- The debuggee interpreter is `config.pythonPath`, filled in by `enrich_config` **at session start** — `$VIRTUAL_ENV` → `$CONDA_PREFIX` → the `resolve_python` hook → walking up for `venv`/`.venv`/`env`/`.env`. Only debugpy is injected into it via a single `sys.path` entry, so the adapter's site-packages never reaches the debuggee and a global debugpy on one Python version debugs a project on another. If none of those match (Poetry/PDM venvs out of tree), `pythonPath` is nil and debugpy silently falls back to the adapter's own interpreter — imports then fail in a way that looks like a broken venv rather than a missing setting. Fix with `require("dap-python").resolve_python`.
- `<leader>td` debugs the nearest test by passing `strategy = "dap"` to neotest. Go additionally needs `dap_go_enabled = true` on the `neotest-golang` adapter (set in `plugin/neotest.lua`); Python and Rust route through their adapters without extra configuration.

## Documentation

When changing the configuration (adding/removing plugins, modifying keymaps, changing LSP servers, updating conventions), update both this CLAUDE.md file and README.md to reflect those changes. Keep the Architecture and Key conventions sections in CLAUDE.md, and the relevant sections in README.md, accurate and in sync with the actual config.

## Formatting

Lua files are formatted with StyLua. Settings live in `stylua.toml` (spaces, indent width 2, column width 100), so just run `stylua .` from the repo root — do not pass overriding flags.

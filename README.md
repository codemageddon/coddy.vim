# coddy.vim

Personal Neovim configuration using the built-in `vim.pack` package manager.

## Requirements

- Neovim 0.12+ (uses `vim.pack`)
- [mise](https://mise.jdx.dev/) for tool management (LSP servers, formatters)
- [Nerd Font](https://www.nerdfonts.com/) for icons
- [lazygit](https://github.com/jesseduffield/lazygit) (optional, for git UI)
- [fzf](https://github.com/junegunn/fzf) (for fuzzy finding)
- `trash` or `gio` (optional, so explorer deletes go to the system trash instead of being permanent)
- `cargo-llvm-cov` (optional, for Rust coverage: `cargo install cargo-llvm-cov`) plus the `llvm-tools` component (`rustup component add llvm-tools-preview`)
- Debug adapters (optional, per language — see [Debugging](#debugging)): `codelldb` for Rust, `dlv` for Go, `debugpy` for Python (installed once globally, not per project)

## Usage

```sh
NVIM_APPNAME=nvim12 nvim
```

## Structure

```
init.lua              Global options, leader key, keymaps, autocommands
stylua.toml           StyLua formatter config
lsp/                  LSP server configurations (one file per server)
plugin/
  00-catppuccin.lua   Colorscheme (loaded first)
  00-rustaceanvim.lua Rust LSP + neotest adapter + codelldb DAP adapter
  blame.lua           Git blame
  blink.lua           Completion (LSP-only sources)
  codereview.lua      Code review
  conform.lua         Formatting (stylua, ruff, gofumpt, rustfmt, etc.)
  coverage.lua        Coverage signs and summary
  dap.lua             Debugger (nvim-dap + UI, Go and Python adapters)
  fzf-lua.lua         Fuzzy finder
  lsp.lua             LSP server configs
  lualine.lua         Statusline
  neotest.lua         Test runner (Python, Go, Rust)
  snacks.lua          Picker, file explorer, lazygit, indent, dashboard
  treesitter.lua      Syntax highlighting
  trouble.lua         Diagnostics list
  which-key.lua       Keybinding hints
  window-picker.lua   Window picker
```

Each plugin file is self-contained: package registration, setup, and keymaps live together. Neovim auto-sources `plugin/` files alphabetically on startup.

## Plugins

| Plugin | Purpose |
|--------|---------|
| [catppuccin](https://github.com/catppuccin/nvim) | Colorscheme (mocha) |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | LSP configurations |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Syntax highlighting |
| [blink.cmp](https://github.com/saghen/blink.cmp) | Completion |
| [blame.nvim](https://github.com/FabijanZulj/blame.nvim) | Git blame |
| [codereview.nvim](https://github.com/afewyards/codereview.nvim) | Code review |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | Formatting |
| [fzf-lua](https://github.com/ibhagwan/fzf-lua) | Fuzzy finder |
| [snacks.nvim](https://github.com/folke/snacks.nvim) | Picker, file explorer, lazygit, indent guides, dashboard |
| [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) | File icons |
| [trouble.nvim](https://github.com/folke/trouble.nvim) | Diagnostics |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | Keybinding hints |
| [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) | Statusline |
| [nvim-window-picker](https://github.com/s1n7ax/nvim-window-picker) | Window picker |
| [neotest](https://github.com/nvim-neotest/neotest) | Test runner |
| [neotest-python](https://github.com/nvim-neotest/neotest-python) | Python test adapter |
| [neotest-golang](https://github.com/fredrikaverpil/neotest-golang) | Go test adapter |
| [rustaceanvim](https://github.com/mrcjkb/rustaceanvim) | Rust LSP + test adapter |
| [nvim-coverage](https://github.com/andythigpen/nvim-coverage) | Coverage signs and summary |
| [nvim-dap](https://github.com/mfussenegger/nvim-dap) | Debug Adapter Protocol client |
| [nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui) | Debugger panels (scopes, stacks, breakpoints, watches) |
| [nvim-dap-virtual-text](https://github.com/theHamsta/nvim-dap-virtual-text) | Inline variable values while debugging |
| [nvim-dap-go](https://github.com/leoluz/nvim-dap-go) | Go debug adapter (Delve) |
| [nvim-dap-python](https://github.com/mfussenegger/nvim-dap-python) | Python debug adapter (debugpy) |

## LSP Servers

Installed via mise (not mason), except where noted:

- **lua_ls** — Lua
- **ty** + **ruff** — Python
- **gopls** — Go
- **rust-analyzer** — Rust (started by [rustaceanvim](https://github.com/mrcjkb/rustaceanvim), *not* `vim.lsp.enable`, so it has no `lsp/` file)
- **kotlin-lsp** — Kotlin (installed via homebrew cask: `brew install --cask kotlin-lsp`)
- **jsonls** — JSON
- **cssls** — CSS
- **clangd** — C/C++
- **gitlab-ci-ls** — GitLab CI
- **jazz-lsp** — Jazz
- **tsp-server** — TypeSpec

`:LspRestart` restarts the servers in the list above. It deliberately leaves rust-analyzer alone,
since rustaceanvim owns that client — restart Rust with `:RustAnalyzer restart` instead.

### Feature-gated Rust code

rust-analyzer runs with `cargo.features = "all"` (set in `plugin/00-rustaceanvim.lua`). Without it,
anything behind a non-default feature — `#[cfg(feature = "integration-tests")]` and friends — is
reported as `inactive_code`, a hint tagged `Unnecessary` that Neovim renders grayed out, with no
completion or goto-definition inside it. Enabling all features makes that code genuinely active
rather than just un-grayed.

Two things worth knowing if you ever revisit this:

- Suppressing the hint instead (`diagnostics.disabled`) hides the gray but leaves the code inactive,
  so you still get no IDE services there. The published code is `inactive_code` with an
  **underscore** — the commonly cited `"inactive-code"` is silently a no-op.
- A file starting with an inner `#![cfg(...)]` that is false reports `unlinked-file` rather than
  graying, because the module drops out of the crate graph altogether.

The cost is crates whose features are mutually exclusive and cannot build under `--all-features`;
clippy is the gate for those. `check.features` is left unset, which per the rust-analyzer schema
means it inherits `cargo.features`, so clippy runs pick up `--all-features` as well.

Changing these settings requires `:RustAnalyzer restart`.

If `gd` / `gr` suddenly report "no results found" in a Rust buffer while syntax highlighting still
works, rust-analyzer has no crate graph for the file. Either no client is attached
(`:lua =vim.lsp.get_clients({ bufnr = 0 })` returns an empty list → `:RustAnalyzer start`), or
`cargo metadata` failed — check `~/.local/state/nvim12/lsp.log`, fix the offending manifest, then
restart the client. A `cargo metadata` failure also switches off `cfg(test)`, which makes
`#[cfg(test)]` modules appear dead.

## Key Bindings

Leader key: `Space`

| Key | Action |
|-----|--------|
| `<leader>e` | Toggle file explorer |
| `<leader><leader>` | Find files |
| `<leader>/` | Live grep |
| `<leader>cf` | Format buffer |
| `<leader>cr` | Rename symbol |
| `<leader>ul` | Toggle list chars |
| `<C-/>` | Toggle terminal |
| `<leader>gg` | Lazygit (git root) |
| `<leader>gG` | Lazygit (cwd) |
| `<leader>gb` | Git blame |
| `<leader>wg` | Pick window |
| `<leader>fb` | Buffers |
| `<leader>fB` | Buffers (all) |
| `<leader>cmr` | Code review |
| `<leader>xx` | Diagnostics |
| `<leader>xX` | Buffer diagnostics |
| `<leader>xs` | Symbols |
| `<leader>xq` | Quickfix list |
| `gd` | Go to definition |
| `gr` | References |
| `gi` | Implementations |
| `gt` | Type definition |
| `<leader>cs` | Document symbols |

## Testing and coverage

[neotest](https://github.com/nvim-neotest/neotest) runs tests; [nvim-coverage](https://github.com/andythigpen/nvim-coverage) displays coverage in the sign column. Both live under `<leader>t`.

| Key | Action |
|-----|--------|
| `<leader>tt` | Run nearest test |
| `<leader>tf` | Run tests in file |
| `<leader>ta` | Run all tests |
| `<leader>tl` | Run last test |
| `<leader>ts` | Toggle test summary sidebar |
| `<leader>to` | Show test output |
| `<leader>tO` | Toggle output panel |
| `<leader>tS` | Stop test run |
| `<leader>tw` | Toggle watch mode for the file |
| `<leader>td` | Debug nearest test (via nvim-dap) |
| `<leader>tc` | Toggle coverage signs |
| `<leader>tC` | Coverage summary |
| `<leader>tL` | Load coverage report (Rust: load the existing lcov) |
| `<leader>tR` | Rust coverage — run `cargo llvm-cov` and load it (Rust buffers only) |

Adapters: `neotest-python` (infers the interpreter from a local venv / Pipenv / Poetry config, uses pytest when available), `neotest-golang`, and rustaceanvim's bundled adapter (discovers tests via rust-analyzer runnables, runs `cargo test` — or `cargo nextest run` if `cargo-nextest` happens to be installed).

Test discovery needs the `python`, `go` and `rust` treesitter parsers, which `plugin/treesitter.lua` installs.

### Generating coverage reports

For Go and Python, nvim-coverage only *parses* a report — it never runs your tests. Produce one first, then `<leader>tL`:

```sh
# Go — neotest already passes -coverprofile, so any <leader>t run is enough.
go test -coverprofile=coverage.out ./...

# Python — needs the `coverage` CLI in the active venv.
coverage run -m pytest
```

**Rust is different: `<leader>tR` does the whole job.** It shells out to `cargo llvm-cov`, which
compiles the crate instrumented, runs the tests, merges the raw profiles and writes
`target/llvm-cov/lcov.info` — then loads that through nvim-coverage's generic lcov reader. Once a
report exists, `<leader>tL` reloads it without re-running the suite.

Rust cannot follow the Go pattern of having neotest drop a profile on every test run. The Rust
adapter is rustaceanvim's, which builds its command from rust-analyzer runnables and takes no user
args or env, and rust-analyzer has no `runnables.extraEnv` setting — only `cargo.extraEnv` and
`check.extraEnv`, which govern rust-analyzer's *own* cargo calls. So `RUSTFLAGS=-C
instrument-coverage` cannot be injected into a `<leader>t` run at all, which is why the report needs
its own command. `cargo llvm-cov` builds into its own `target/llvm-cov-target`, so it never
invalidates the normal build fingerprint.

By default the run uses the crate's default features. Add `--all-features` to `rust_args` in
`plugin/coverage.lua` to match the rust-analyzer setting from
[Feature-gated Rust code](#feature-gated-rust-code) — it is left off because, unlike the editor, a
coverage run has to actually build and link, and crates with mutually exclusive features cannot.

If a Go or Python report silently fails to load, it is usually because the coverage command wrote to stderr — nvim-coverage treats *any* stderr output as fatal. Appending `2>/dev/null` to that language's `coverage_command` in `plugin/coverage.lua` works around it. (The Rust path sidesteps this by keying off the exit code instead: `cargo llvm-cov` always writes to stderr, even on a clean run.)

## Debugging

[nvim-dap](https://github.com/mfussenegger/nvim-dap) drives the debug session, with
[nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui) panels and inline variable values from
[nvim-dap-virtual-text](https://github.com/theHamsta/nvim-dap-virtual-text). The panels open
automatically when a session starts and close when it ends. Everything lives under `<leader>d`.

| Key | Action |
|-----|--------|
| `<leader>db` | Toggle breakpoint |
| `<leader>dB` | Conditional breakpoint (prompts for the condition) |
| `<leader>dc` | Continue / start a session |
| `<leader>dC` | Run to cursor |
| `<leader>di` | Step into |
| `<leader>do` | Step over |
| `<leader>dO` | Step out |
| `<leader>dt` | Terminate session |
| `<leader>dl` | Run last configuration |
| `<leader>dr` | Toggle REPL |
| `<leader>du` | Toggle debug UI |
| `<leader>de` | Eval expression (normal and visual) |
| `<leader>dR` | Rust debuggables (`:RustLsp debuggables`, Rust buffers only) |

`<leader>td` debugs the test under the cursor through neotest, which hands the run to nvim-dap
using the same adapters.

### Debug adapters

Like the LSP servers, adapters come from the system rather than mason, and are resolved at runtime
rather than hardcoded — so a missing one only breaks that language.

```sh
# Rust — codelldb. plugin/00-rustaceanvim.lua derives both the binary and the
# matching liblldb from wherever `codelldb` resolves to on PATH.
brew install codelldb

# Go — Delve. nvim-dap-go shells out to `dlv dap`.
mise use -g go:github.com/go-delve/delve/cmd/dlv

# Python — debugpy, installed once globally. It does NOT go in the project
# venv: the shim only runs the adapter process.
mise use -g pipx:debugpy
```

Rust is the exception to the "one file per plugin" layout: because rustaceanvim owns its own DAP
setup, the codelldb adapter is configured in `plugin/00-rustaceanvim.lua` under
`vim.g.rustaceanvim.dap.adapter`, not in `plugin/dap.lua`. Start a Rust session with `<leader>dR`,
which lists cargo targets and tests as launch configurations.

For Python there are two interpreters, and it is worth keeping them apart. The `debugpy-adapter`
shim runs the **adapter** process, and one global install serves every project. The interpreter that
runs **your code** is chosen separately, per session, by nvim-dap-python: `$VIRTUAL_ENV`, then
`$CONDA_PREFIX`, then the first `venv`, `.venv`, `env` or `.env` directory found walking up from the
file. Only debugpy itself is injected into that interpreter, so your imports still resolve from the
project venv and the global site-packages never lands on the debuggee's `sys.path` — a global
debugpy on one Python version debugs a project on another just fine.

The exception is a project whose venv lives outside the tree (Poetry, PDM): nothing matches, and
debugpy quietly falls back to the adapter's own interpreter, so project imports fail. Either
activate the venv before launching Neovim, or set a resolver in `plugin/dap.lua`:

```lua
require("dap-python").resolve_python = function()
  return vim.fn.trim(vim.fn.system("poetry env info -e"))
end
```

## File explorer

The Snacks explorer (`<leader>e`) replaces netrw. Inside the tree:

| Key | Action |
|-----|--------|
| `l` / `h` | Open / close node |
| `<S-CR>` or `w` | Open in a window picked via letter hints |
| `<C-s>` / `<C-v>` / `<C-t>` | Open in split / vsplit / tab |
| `a` / `d` / `r` | Add / delete (to trash) / rename |
| `c` / `m` | Copy / move |
| `y` / `p` | Yank / paste |
| `Y` | Copy path (menu: absolute, relative, filename, …) |
| `H` / `I` | Toggle hidden / gitignored files |
| `o` | Open with system application |
| `<leader>/` | Grep in the current directory |
| `]g` / `[g` | Next / previous git change |
| `]d` / `[d` | Next / previous diagnostic |

Rename and move notify LSP servers (`workspace/willRenameFiles`), so imports are updated automatically.

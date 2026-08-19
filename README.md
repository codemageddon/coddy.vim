# coddy.vim

Personal Neovim configuration using the built-in `vim.pack` package manager.

## Requirements

- Neovim 0.12+ (uses `vim.pack`)
- [mise](https://mise.jdx.dev/) for tool management (LSP servers, formatters)
- [Nerd Font](https://www.nerdfonts.com/) for icons
- [lazygit](https://github.com/jesseduffield/lazygit) (optional, for git UI)
- [fzf](https://github.com/junegunn/fzf) (for fuzzy finding)
- `trash` or `gio` (optional, so explorer deletes go to the system trash instead of being permanent)
- `grcov` (optional, for Rust coverage: `mise use -g cargo:grcov`)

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
  00-rustaceanvim.lua Rust LSP + neotest adapter (loads before neotest.lua)
  blame.lua           Git blame
  blink.lua           Completion (LSP-only sources)
  codereview.lua      Code review
  conform.lua         Formatting (stylua, ruff, gofumpt, rustfmt, etc.)
  coverage.lua        Coverage signs and summary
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
| `<leader>tc` | Toggle coverage signs |
| `<leader>tC` | Coverage summary |
| `<leader>tL` | Load coverage report |

Adapters: `neotest-python` (infers the interpreter from a local venv / Pipenv / Poetry config, uses pytest when available), `neotest-golang`, and rustaceanvim's bundled adapter (discovers tests via rust-analyzer runnables, runs `cargo test` — or `cargo nextest run` if `cargo-nextest` happens to be installed).

Test discovery needs the `python`, `go` and `rust` treesitter parsers, which `plugin/treesitter.lua` installs.

### Generating coverage reports

nvim-coverage only *parses* a report — it never runs your tests. Produce one first, then `<leader>tL`:

```sh
# Go — neotest already passes -coverprofile, so any <leader>t run is enough.
go test -coverprofile=coverage.out ./...

# Python — needs the `coverage` CLI in the active venv.
coverage run -m pytest

# Rust — needs grcov (mise use -g cargo:grcov) and an instrumented run.
RUSTFLAGS="-C instrument-coverage" LLVM_PROFILE_FILE="target/coverage/%p-%m.profraw" cargo test
```

If a report silently fails to load, it is usually because the coverage command wrote to stderr — nvim-coverage treats *any* stderr output as fatal. Appending `2>/dev/null` to that language's `coverage_command` in `plugin/coverage.lua` works around it.

### File explorer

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

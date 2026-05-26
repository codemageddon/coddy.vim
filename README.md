# coddy.vim

Personal Neovim configuration using the built-in `vim.pack` package manager.

## Requirements

- Neovim 0.12+ (uses `vim.pack`)
- [mise](https://mise.jdx.dev/) for tool management (LSP servers, formatters)
- [Nerd Font](https://www.nerdfonts.com/) for icons
- [lazygit](https://github.com/jesseduffield/lazygit) (optional, for git UI)
- [fzf](https://github.com/junegunn/fzf) (for fuzzy finding)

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
  blame.lua           Git blame
  blink.lua           Completion (LSP-only sources)
  codereview.lua      Code review
  conform.lua         Formatting (stylua, ruff, gofumpt, rustfmt, etc.)
  fzf-lua.lua         Fuzzy finder
  lsp.lua             LSP server configs
  lsp-file-operations.lua  LSP file rename/move/delete hooks for neo-tree
  lualine.lua         Statusline
  neo-tree.lua        File explorer
  snacks.lua          Picker, lazygit, indent, dashboard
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
| [snacks.nvim](https://github.com/folke/snacks.nvim) | Picker, lazygit, indent guides, dashboard |
| [neo-tree.nvim](https://github.com/nvim-neo-tree/neo-tree.nvim) | File explorer |
| [nvim-lsp-file-operations](https://github.com/antosha417/nvim-lsp-file-operations) | LSP-aware rename/move/delete in neo-tree |
| [trouble.nvim](https://github.com/folke/trouble.nvim) | Diagnostics |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | Keybinding hints |
| [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) | Statusline |
| [nvim-window-picker](https://github.com/s1n7ax/nvim-window-picker) | Window picker |

## LSP Servers

Installed via mise (not mason), except where noted:

- **lua_ls** — Lua
- **ty** + **ruff** — Python
- **gopls** — Go
- **rust-analyzer** — Rust
- **kotlin-lsp** — Kotlin (installed via homebrew cask: `brew install --cask kotlin-lsp`)
- **jsonls** — JSON
- **cssls** — CSS
- **clangd** — C/C++
- **gitlab-ci-ls** — GitLab CI
- **jazz-lsp** — Jazz
- **tsp-server** — TypeSpec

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
| `<leader>wp` | Pick window |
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

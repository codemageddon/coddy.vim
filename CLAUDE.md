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
  - `blame.lua` — git blame toggle.
  - `codereview.lua` — code review integration (depends on plenary).
  - `lsp.lua` — all `vim.lsp.enable()` calls. LSP tools are installed via mise, not mason.
  - `snacks.lua` — picker, explorer, lazygit, indent, dashboard. Also declares `nvim-web-devicons` (used for file icons) and has an `LspAttach` autocmd for LSP navigation keymaps via Snacks picker.
  - `window-picker.lua` — `s1n7ax/nvim-window-picker`, `<leader>wg` to jump to a picked window.

## Key conventions

- `vim.pack.add()` accepts either an array of spec objects `vim.pack.add({ { src = "..." } })` or plain URL strings `vim.pack.add({ "https://..." })`. Use spec objects when extra fields are needed (e.g. `version`).
- Lock file: `nvim-pack-lock.json`.
- `vim.g.start_time` is set in `init.lua` and read by `plugin/snacks.lua` for the dashboard startup timer.
- The file tree is the Snacks explorer (`<leader>e`), configured under `picker.sources.explorer` in `plugin/snacks.lua`. It replaces netrw. `<S-CR>` or `w` opens the item in a window picked via letter hints; `Y` opens a copy-path menu. Rename/move go through `Snacks.rename.rename_file`, so LSP `workspace/willRenameFiles` fires and imports update; create/delete are not LSP-notified.
- Setting `preset.keys` on the dashboard replaces the default key list rather than merging, so the whole list is spelled out in `plugin/snacks.lua`.
- Formatting is handled by conform.nvim (not LSP formatting). StyLua for Lua, ruff for Python, goimports+gci+gofumpt+golines for Go, rustfmt for Rust, jq for JSON, prettier for CSS/YAML.

## Documentation

When changing the configuration (adding/removing plugins, modifying keymaps, changing LSP servers, updating conventions), update both this CLAUDE.md file and README.md to reflect those changes. Keep the Architecture and Key conventions sections in CLAUDE.md, and the relevant sections in README.md, accurate and in sync with the actual config.

## Formatting

Lua files are formatted with StyLua: `stylua --indent-type Spaces --indent-width 2 --column-width 120`.

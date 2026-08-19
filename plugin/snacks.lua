vim.pack.add({
  { src = "https://github.com/folke/snacks.nvim" },
  "https://github.com/nvim-tree/nvim-web-devicons",
})

-- Copy a path derived from the explorer item under the cursor.
local function copy_path(_, item)
  if not item or not item.file then
    vim.notify("No node selected.", vim.log.levels.WARN)
    return
  end

  if vim.fn.has("clipboard") == 0 then
    vim.notify("System clipboard is not available.", vim.log.levels.ERROR)
    return
  end

  local modify = vim.fn.fnamemodify
  local filepath = item.file
  local filename = modify(filepath, ":t")

  local choices = {
    { label = "Absolute path", value = modify(filepath, ":p") },
    { label = "Path relative to CWD", value = modify(filepath, ":.") },
    { label = "Path relative to HOME", value = modify(filepath, ":~") },
    { label = "Filename", value = filename },
    { label = "Filename without extension", value = modify(filename, ":r") },
    { label = "Extension of the filename", value = modify(filename, ":e") },
  }

  require("snacks").picker.select(choices, {
    prompt = "Choose to copy to clipboard:",
    format_item = function(choice)
      return string.format("%-30s %s", choice.label, choice.value)
    end,
  }, function(choice)
    if not choice then
      vim.notify("Copy cancelled.", vim.log.levels.INFO)
      return
    end

    vim.fn.setreg("+", choice.value)
    vim.notify("Copied to clipboard: " .. choice.value)
  end)
end

require("snacks").setup({
  explorer = { replace_netrw = true },
  picker = {
    enabled = true,
    sources = {
      explorer = {
        hidden = true, -- show dotfiles
        ignored = false, -- hide gitignored files
        actions = { copy_path = copy_path },
        win = {
          list = {
            keys = {
              ["Y"] = "copy_path",
              -- alias for <S-CR>, which not every terminal can send
              ["w"] = { { "pick_win", "jump" } },
            },
          },
        },
      },
    },
  },
  lazygit = { enabled = true },
  indent = {
    enabled = true,
    indent = { enabled = false },
    scope = { enabled = true },
  },
  terminal = {},
  styles = {
    claude = {
      position = "right",
      border = true,
      width = 80,
    },
    codex = {
      position = "right",
      border = true,
      width = 80,
    },
    ralphex = {
      position = "bottom",
      border = true,
    },
  },
  dashboard = {
    enabled = true,
    preset = {
      keys = {
        {
          icon = " ",
          key = "f",
          desc = "Find File",
          action = ":lua Snacks.dashboard.pick('files')",
        },
        { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
        {
          icon = " ",
          key = "g",
          desc = "Find Text",
          action = ":lua Snacks.dashboard.pick('live_grep')",
        },
        {
          icon = " ",
          key = "r",
          desc = "Recent Files",
          action = ":lua Snacks.dashboard.pick('oldfiles')",
        },
        { icon = "󰉋 ", key = "e", desc = "Explorer", action = ":lua Snacks.explorer()" },
        {
          icon = " ",
          key = "c",
          desc = "Config",
          action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})",
        },
        { icon = " ", key = "s", desc = "Restore Session", section = "session" },
        { icon = " ", key = "q", desc = "Quit", action = ":qa" },
      },
      header = [[
 ██████╗ ██████╗ ██████╗ ██████╗ ██╗   ██╗   ██╗   ██╗██╗███╗   ███╗
██╔════╝██╔═══██╗██╔══██╗██╔══██╗╚██╗ ██╔╝   ██║   ██║██║████╗ ████║
██║     ██║   ██║██║  ██║██║  ██║ ╚████╔╝    ██║   ██║██║██╔████╔██║
██║     ██║   ██║██║  ██║██║  ██║  ╚██╔╝     ╚██╗ ██╔╝██║██║╚██╔╝██║
╚██████╗╚██████╔╝██████╔╝██████╔╝   ██║   ██╗ ╚████╔╝ ██║██║ ╚═╝ ██║
 ╚═════╝ ╚═════╝ ╚═════╝ ╚═════╝   ╚═╝   ╚═╝  ╚═══╝  ╚═╝╚═╝     ╚═╝]],
    },
    sections = {
      { section = "header", padding = 1 },
      { section = "keys", gap = 1, padding = 1 },
      { icon = " ", title = "Projects", section = "projects", indent = 2, padding = 1, limit = 20 },
      function()
        local ms = (vim.uv.hrtime() - vim.g.start_time) / 1e6
        local v = vim.version()
        return {
          align = "center",
          text = {
            { "⚡ Neovim loaded in ", hl = "footer" },
            { string.format("%.1fms", ms), hl = "special" },
            { "  " .. tostring(v), hl = "footer" },
          },
        }
      end,
    },
  },
})

vim.keymap.set("n", "<leader>e", function()
  Snacks.explorer()
end, { desc = "Explorer" })

if vim.fn.executable("lazygit") == 1 then
  vim.keymap.set("n", "<leader>gg", function()
    Snacks.lazygit({ cwd = Snacks.git.get_root() })
  end, { desc = "Lazygit (Root Dir)" })
  vim.keymap.set("n", "<leader>gG", function()
    Snacks.lazygit()
  end, { desc = "Lazygit (cwd)" })
end
vim.keymap.set("n", "<leader>fb", function()
  Snacks.picker.buffers()
end, { desc = "Buffers" })
vim.keymap.set("n", "<leader>fB", function()
  Snacks.picker.buffers({ hidden = true, nofile = true })
end, { desc = "Buffers (all)" })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local Snacks = require("snacks")
    local map = function(keys, fn, desc)
      vim.keymap.set("n", keys, fn, { buffer = ev.buf, desc = desc })
    end
    map("gd", function()
      Snacks.picker.lsp_definitions()
    end, "LSP: Goto Definition")
    map("gr", function()
      Snacks.picker.lsp_references()
    end, "LSP: References")
    map("gi", function()
      Snacks.picker.lsp_implementations()
    end, "LSP: Implementations")
    map("gt", function()
      Snacks.picker.lsp_type_definitions()
    end, "LSP: Type Definition")
    map("<leader>cs", function()
      Snacks.picker.lsp_symbols()
    end, "LSP: Document Symbols")
  end,
})

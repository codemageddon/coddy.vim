vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "nvim-treesitter" and kind == "update" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
  end,
})
vim.pack.add({ { src = "https://github.com/nvim-treesitter/nvim-treesitter" } })

-- python/go/rust are required by the neotest adapters, which locate tests with
-- treesitter queries (see plugin/neotest.lua).
require("nvim-treesitter").install({ "kotlin", "python", "go", "rust" })

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "kotlin" },
  callback = function()
    pcall(vim.treesitter.start)
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

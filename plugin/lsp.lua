vim.pack.add({ { src = "https://github.com/neovim/nvim-lspconfig" } })

local servers = {
  "lua_ls",
  "gitlab-ci-ls",
  "jazz-lsp",
  "tsp-server",
  -- "basedpyright",
  "ty",
  "gopls",
  "rust-analyzer",
  "kotlin-lsp",
  "ruff",
  "jsonls",
  "cssls",
  "clangd",
}

vim.lsp.enable(servers)

vim.api.nvim_create_user_command("LspRestart", function()
  vim.lsp.enable(servers, false)
  for _, client in ipairs(vim.lsp.get_clients()) do
    local ok, err = pcall(function()
      client:stop(true)
    end)
    if not ok then
      vim.notify(("LspRestart: failed to stop %s: %s"):format(client.name, err), vim.log.levels.WARN)
    end
  end
  vim.defer_fn(function()
    vim.lsp.enable(servers)
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(buf) then
        local ft = vim.bo[buf].filetype
        if ft and ft ~= "" then
          vim.api.nvim_exec_autocmds("FileType", { buffer = buf, group = "nvim.lsp.enable" })
        end
      end
    end
  end, 200)
end, { desc = "Restart all configured LSP servers" })

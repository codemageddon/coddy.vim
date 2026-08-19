vim.pack.add({ { src = "https://github.com/neovim/nvim-lspconfig" } })

local servers = {
  "lua_ls",
  "gitlab-ci-ls",
  "jazz-lsp",
  "tsp-server",
  -- "basedpyright",
  "ty",
  "gopls",
  -- rust-analyzer is managed by rustaceanvim (plugin/rustaceanvim.lua)
  "kotlin-lsp",
  "ruff",
  "jsonls",
  "cssls",
  "clangd",
}

vim.lsp.enable(servers)

-- Only ever stops the servers listed above. rustaceanvim owns rust-analyzer and re-attaches
-- through its own FileType autocmd, which the `nvim.lsp.enable` group below never fires -- so
-- stopping it here would leave every Rust buffer clientless for the rest of the session, with the
-- buffer-local LSP keymaps still mapped and silently returning no results. Use
-- `:RustAnalyzer restart` for Rust.
vim.api.nvim_create_user_command("LspRestart", function()
  local managed = {}
  for _, name in ipairs(servers) do
    managed[name] = true
  end

  vim.lsp.enable(servers, false)
  for _, client in ipairs(vim.lsp.get_clients()) do
    if managed[client.name] then
      local ok, err = pcall(function()
        client:stop(true)
      end)
      if not ok then
        vim.notify(
          ("LspRestart: failed to stop %s: %s"):format(client.name, err),
          vim.log.levels.WARN
        )
      end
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

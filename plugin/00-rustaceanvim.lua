-- rustaceanvim manages its own rust-analyzer client, so `rust-analyzer` must NOT
-- be listed in plugin/lsp.lua -- two clients would attach to every Rust buffer.
--
-- Prefixed `00-` so it loads before plugin/neotest.lua, which pulls in the
-- bundled adapter via require("rustaceanvim.neotest").
vim.pack.add({ { src = "https://github.com/mrcjkb/rustaceanvim" } })

-- rustaceanvim only auto-detects a mason-installed codelldb; ours comes from
-- Homebrew, so point it at the binary and the matching liblldb by hand. Both
-- paths are derived from wherever `codelldb` resolves to on PATH -- the symlink
-- in bin/ leads to the versioned prefix that also holds libexec/lldb.
local function codelldb_adapter()
  local codelldb = vim.fn.exepath("codelldb")
  if codelldb == "" then
    return nil
  end
  local prefix = vim.fn.fnamemodify(vim.fn.resolve(codelldb), ":h:h")
  local ext = vim.fn.has("mac") == 1 and "dylib" or "so"
  local liblldb = prefix .. "/libexec/lldb/lib/liblldb." .. ext
  if not vim.uv.fs_stat(liblldb) then
    return nil
  end
  return require("rustaceanvim.config").get_codelldb_adapter(codelldb, liblldb)
end

vim.g.rustaceanvim = {
  server = {
    default_settings = {
      ["rust-analyzer"] = {
        diagnostics = {
          enable = true,
        },
        -- Without this, anything behind a non-default feature is `inactive_code`
        -- -- a HINT tagged `Unnecessary`, which Neovim renders grayed out via
        -- DiagnosticUnnecessary, with no completion or goto inside it. Enabling
        -- every feature makes that code active instead of merely un-grayed.
        --
        -- `check.features` inherits this, so clippy also runs --all-features.
        -- The tradeoff is crates with mutually exclusive features, which fail to
        -- build with --all-features; clippy is the real gate for those.
        cargo = {
          features = "all",
        },
      },
    },
  },
  -- nil falls back to rustaceanvim's own probing (lldb-dap), which is the right
  -- behaviour on a machine without codelldb installed.
  dap = {
    adapter = codelldb_adapter(),
  },
}

-- `:RustLsp debuggables` lists cargo targets and tests as launch configurations
-- and hands the chosen one to nvim-dap.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "rust",
  group = vim.api.nvim_create_augroup("RustaceanDap", { clear = true }),
  callback = function(args)
    vim.keymap.set("n", "<leader>dR", function()
      vim.cmd.RustLsp("debuggables")
    end, { buffer = args.buf, desc = "Rust debuggables" })
  end,
})

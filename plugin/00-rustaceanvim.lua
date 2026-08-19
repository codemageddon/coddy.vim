-- rustaceanvim manages its own rust-analyzer client, so `rust-analyzer` must NOT
-- be listed in plugin/lsp.lua -- two clients would attach to every Rust buffer.
--
-- Prefixed `00-` so it loads before plugin/neotest.lua, which pulls in the
-- bundled adapter via require("rustaceanvim.neotest").
vim.pack.add({ { src = "https://github.com/mrcjkb/rustaceanvim" } })

vim.g.rustaceanvim = {
  server = {
    default_settings = {
      ["rust-analyzer"] = {
        diagnostics = {
          enable = true,
        },
      },
    },
  },
}

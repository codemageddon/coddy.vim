vim.pack.add({
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/nvim-neotest/nvim-nio",
  "https://github.com/nvim-neotest/neotest",
  "https://github.com/nvim-neotest/neotest-python",
  "https://github.com/fredrikaverpil/neotest-golang",
})

require("neotest").setup({
  adapters = {
    -- Infers the interpreter from a local venv / Pipenv / Poetry config and
    -- uses pytest when it is available.
    require("neotest-python")({}),
    -- `-coverprofile` makes every run drop the profile where nvim-coverage
    -- looks for it (see lang.go.coverage_file in plugin/coverage.lua).
    require("neotest-golang")({
      go_test_args = { "-v", "-race", "-count=1", "-coverprofile=coverage.out" },
      -- Route the "dap" strategy through nvim-dap-go (see plugin/dap.lua).
      dap_go_enabled = true,
    }),
    -- Discovers tests via rust-analyzer runnables, runs them with `cargo test`
    -- (or cargo-nextest, if it is installed).
    require("rustaceanvim.neotest"),
  },
})

local function neotest()
  return require("neotest")
end

vim.keymap.set("n", "<leader>tt", function()
  neotest().run.run()
end, { desc = "Run nearest test" })
vim.keymap.set("n", "<leader>tf", function()
  neotest().run.run(vim.fn.expand("%"))
end, { desc = "Run tests in file" })
vim.keymap.set("n", "<leader>ta", function()
  neotest().run.run(vim.uv.cwd())
end, { desc = "Run all tests" })
vim.keymap.set("n", "<leader>tl", function()
  neotest().run.run_last()
end, { desc = "Run last test" })
vim.keymap.set("n", "<leader>ts", function()
  neotest().summary.toggle()
end, { desc = "Toggle test summary" })
vim.keymap.set("n", "<leader>to", function()
  neotest().output.open({ enter = true, auto_close = true })
end, { desc = "Show test output" })
vim.keymap.set("n", "<leader>tO", function()
  neotest().output_panel.toggle()
end, { desc = "Toggle output panel" })
vim.keymap.set("n", "<leader>tS", function()
  neotest().run.stop()
end, { desc = "Stop test run" })
vim.keymap.set("n", "<leader>tw", function()
  neotest().watch.toggle(vim.fn.expand("%"))
end, { desc = "Toggle test watch" })
vim.keymap.set("n", "<leader>td", function()
  neotest().run.run({ strategy = "dap" })
end, { desc = "Debug nearest test" })

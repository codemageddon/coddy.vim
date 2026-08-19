vim.pack.add({
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/andythigpen/nvim-coverage",
})

-- nvim-coverage never runs the tests itself -- it only parses a report that
-- already exists on disk. See README.md for how to produce one per language.
require("coverage").setup({
  commands = true,
  auto_reload = true,
  lang = {
    -- `go test -coverprofile=coverage.out`, which plugin/neotest.lua passes
    -- on every run via go_test_args.
    go = {
      coverage_file = "coverage.out",
    },
  },
})

vim.keymap.set("n", "<leader>tc", "<cmd>CoverageToggle<cr>", { desc = "Toggle coverage signs" })
vim.keymap.set("n", "<leader>tC", "<cmd>CoverageSummary<cr>", { desc = "Coverage summary" })
vim.keymap.set("n", "<leader>tL", "<cmd>CoverageLoad<cr>", { desc = "Load coverage report" })

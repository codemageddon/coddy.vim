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

-- Rust ----------------------------------------------------------------------
--
-- Rust cannot follow the Go pattern of having neotest drop a profile on every
-- test run. The Rust adapter is rustaceanvim's, which builds its command from
-- rust-analyzer runnables and accepts no user args or env: `runnables.get_command`
-- returns exe/args/cwd/env and the run spec is built verbatim from those. The
-- rust-analyzer config schema has no `runnables.extraEnv` either -- only
-- `cargo.extraEnv` and `check.extraEnv`, which govern rust-analyzer's own cargo
-- calls -- so `RUSTFLAGS=-C instrument-coverage` cannot be injected into a
-- `<leader>t` run at all, and a bare `cargo test` writes no .profraw.
--
-- cargo-llvm-cov sidesteps that by running the instrumented tests itself, in one
-- command, and emitting lcov -- which nvim-coverage parses via its generic
-- `load_lcov` path (file watch and `:CoverageSummary` included). It builds into
-- its own `target/llvm-cov-target`, so it never invalidates the normal build
-- fingerprint. This also replaces the stock `lang.rust` config, which shells out
-- to grcov against .profraw files that nothing here produces.

-- Add "--all-features" to match the rust-analyzer setting in
-- plugin/00-rustaceanvim.lua. Left off by default: unlike the editor, a coverage
-- run has to actually build and link, and crates with mutually exclusive
-- features cannot build with --all-features.
local rust_args = { "--lcov" }

-- Cargo.lock sits at the workspace root while every member crate also has a
-- Cargo.toml, and vim.fs.root honours marker order -- so this lands on the
-- workspace root rather than the nearest crate.
local function rust_root()
  return vim.fs.root(0, { "Cargo.lock", "Cargo.toml" })
end

--- @param generate boolean run cargo llvm-cov first, or just load what is on disk
local function rust_coverage(generate)
  local root = rust_root()
  if not root then
    vim.notify("Not inside a Cargo project.", vim.log.levels.WARN)
    return
  end
  local lcov = vim.fs.joinpath(root, "target", "llvm-cov", "lcov.info")

  if not generate then
    if not vim.uv.fs_stat(lcov) then
      vim.notify("No Rust coverage report yet -- run <leader>tR first.", vim.log.levels.INFO)
      return
    end
    require("coverage").load_lcov(lcov, true)
    return
  end

  if vim.fn.executable("cargo-llvm-cov") == 0 then
    vim.notify("cargo-llvm-cov not found (cargo install cargo-llvm-cov).", vim.log.levels.ERROR)
    return
  end

  -- `--output-path` does not create parent directories; it exits 1 if the
  -- directory is missing, after having run the whole test suite.
  vim.fn.mkdir(vim.fs.dirname(lcov), "p")

  local cmd = { "cargo", "llvm-cov" }
  vim.list_extend(cmd, rust_args)
  vim.list_extend(cmd, { "--output-path", lcov })

  vim.notify("Running cargo llvm-cov...", vim.log.levels.INFO)
  vim.system(cmd, { cwd = root, text = true }, function(result)
    vim.schedule(function()
      -- Judge success by exit code, never by stderr: cargo-llvm-cov writes an
      -- "info: ... setting cfg(coverage)" line plus the entire cargo test log to
      -- stderr even on a clean run. Treating stderr as fatal is exactly the trap
      -- that makes nvim-coverage's own rust.lua unusable here.
      if result.code ~= 0 then
        vim.notify("cargo llvm-cov failed:\n" .. (result.stderr or ""), vim.log.levels.ERROR)
        return
      end
      require("coverage").load_lcov(lcov, true)
      vim.notify("Coverage loaded from " .. vim.fn.fnamemodify(lcov, ":~:."))
    end)
  end)
end

vim.keymap.set("n", "<leader>tc", "<cmd>CoverageToggle<cr>", { desc = "Toggle coverage signs" })
vim.keymap.set("n", "<leader>tC", "<cmd>CoverageSummary<cr>", { desc = "Coverage summary" })

-- Rust reports are lcov and load through `load_lcov`; every other language goes
-- through :CoverageLoad, which dispatches on filetype to lang.<ft>.load.
vim.keymap.set("n", "<leader>tL", function()
  if vim.bo.filetype == "rust" then
    rust_coverage(false)
  else
    vim.cmd.CoverageLoad()
  end
end, { desc = "Load coverage report" })

-- Rust-only, so buffer-local -- same pattern as <leader>dR in
-- plugin/00-rustaceanvim.lua.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "rust",
  group = vim.api.nvim_create_augroup("RustCoverage", { clear = true }),
  callback = function(args)
    vim.keymap.set("n", "<leader>tR", function()
      rust_coverage(true)
    end, { buffer = args.buf, desc = "Rust coverage (cargo llvm-cov)" })
  end,
})

vim.pack.add({
  "https://github.com/mfussenegger/nvim-dap",
  -- Also declared in plugin/neotest.lua; vim.pack.add dedupes by name, so
  -- listing it here keeps this file usable on its own.
  "https://github.com/nvim-neotest/nvim-nio",
  "https://github.com/rcarriga/nvim-dap-ui",
  "https://github.com/theHamsta/nvim-dap-virtual-text",
  "https://github.com/leoluz/nvim-dap-go",
  "https://github.com/mfussenegger/nvim-dap-python",
})

local dap = require("dap")
local dapui = require("dapui")

dapui.setup()
require("nvim-dap-virtual-text").setup({})

-- Open the panels when a session starts, tear them down when it ends.
dap.listeners.before.attach.dapui = function()
  dapui.open()
end
dap.listeners.before.launch.dapui = function()
  dapui.open()
end
dap.listeners.before.event_terminated.dapui = function()
  dapui.close()
end
dap.listeners.before.event_exited.dapui = function()
  dapui.close()
end

-- Go: dap-go shells out to `dlv dap`, so Delve just has to be on PATH.
-- Install with `mise use -g go:github.com/go-delve/delve/cmd/dlv`.
require("dap-go").setup()

-- Python: the argument to setup() is the interpreter that runs the *adapter*,
-- not the one that runs your code, so a single global debugpy is enough --
-- `mise use -g pipx:debugpy` puts the `debugpy-adapter` shim on PATH, and
-- dap-python execs it directly instead of going through `python -m`.
--
-- The debuggee interpreter is a separate setting that dap-python fills in per
-- session ($VIRTUAL_ENV, then $CONDA_PREFIX, then a venv/.venv/env/.env
-- directory found by walking up from the file). Only debugpy itself is
-- injected into that interpreter, so project imports still resolve from the
-- venv and the global site-packages is never on the debuggee's sys.path.
--
-- Projects that keep their venv out of tree (Poetry, PDM) are the exception:
-- nothing matches, and debugpy silently falls back to the adapter's own
-- interpreter. Set require("dap-python").resolve_python to a function there.
require("dap-python").setup("debugpy-adapter")
require("dap-python").test_runner = "pytest"

vim.keymap.set("n", "<leader>db", function()
  dap.toggle_breakpoint()
end, { desc = "Toggle breakpoint" })
vim.keymap.set("n", "<leader>dB", function()
  dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
end, { desc = "Conditional breakpoint" })
vim.keymap.set("n", "<leader>dc", function()
  dap.continue()
end, { desc = "Continue / start" })
vim.keymap.set("n", "<leader>dC", function()
  dap.run_to_cursor()
end, { desc = "Run to cursor" })
vim.keymap.set("n", "<leader>di", function()
  dap.step_into()
end, { desc = "Step into" })
vim.keymap.set("n", "<leader>do", function()
  dap.step_over()
end, { desc = "Step over" })
vim.keymap.set("n", "<leader>dO", function()
  dap.step_out()
end, { desc = "Step out" })
vim.keymap.set("n", "<leader>dt", function()
  dap.terminate()
end, { desc = "Terminate session" })
vim.keymap.set("n", "<leader>dl", function()
  dap.run_last()
end, { desc = "Run last configuration" })
vim.keymap.set("n", "<leader>dr", function()
  dap.repl.toggle()
end, { desc = "Toggle REPL" })
vim.keymap.set("n", "<leader>du", function()
  dapui.toggle()
end, { desc = "Toggle debug UI" })
vim.keymap.set({ "n", "x" }, "<leader>de", function()
  dapui.eval(nil, { enter = true })
end, { desc = "Eval expression" })

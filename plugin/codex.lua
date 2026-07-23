local Codex = {}

Codex.defaults = {
  cmd = "codex",
  args = {},
  win = {
    style = "codex",
  },
}

Codex.options = vim.deepcopy(Codex.defaults)

function Codex.setup(opts)
  Codex.options = vim.tbl_deep_extend("force", Codex.defaults, opts or {})

  -- Optional command
  vim.api.nvim_create_user_command("Codex", function(cmd)
    Codex.open({ args = cmd.fargs })
  end, {
    nargs = "*",
    complete = function()
      return {}
    end,
  })
end

function Codex.open(opts)
  opts = vim.tbl_deep_extend("force", Codex.options, opts or {})

  if vim.fn.executable(opts.cmd) == 0 then
    vim.notify("codex not found on PATH", vim.log.levels.ERROR)
    return
  end

  local args = opts.args or {}
  local command = vim.list_extend({ opts.cmd }, args)

  require("snacks").terminal(command, {
    win = opts.win,
    cwd = opts.cwd or vim.fn.getcwd(),
    env = opts.env,
  })
end

Codex.setup()


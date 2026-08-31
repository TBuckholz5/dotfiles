return {
  {
    "christoomey/vim-tmux-navigator",
    enabled = function()
      return vim.env.TMUX ~= nil and vim.env.TMUX ~= "" and (vim.env.REX_BLOCK == nil or vim.env.REX_BLOCK == "")
    end,
    cmd = {
      "TmuxNavigateLeft",
      "TmuxNavigateDown",
      "TmuxNavigateUp",
      "TmuxNavigateRight",
      "TmuxNavigatePrevious",
      "TmuxNavigatorProcessList",
    },
    keys = {
      { "<A-h>", "<cmd>TmuxNavigateLeft<cr>" },
      { "<A-j>", "<cmd>TmuxNavigateDown<cr>" },
      { "<A-k>", "<cmd>TmuxNavigateUp<cr>" },
      { "<A-l>", "<cmd>TmuxNavigateRight<cr>" },
    },
  },
  {
    "baggiponte/rex-navigator.nvim",
    lazy = false,
    init = function()
      if not vim.env.REX_BLOCK or vim.env.REX_BLOCK == "" or (vim.env.REX_SESSION and vim.env.REX_SESSION ~= "") then
        return
      end
      -- The navigator still requires REX_SESSION; newer Rex only exports REX_BLOCK.
      local result = vim.system({
        "rex", "--autostart=false", "--timeout", "2s", "do", "-b", vim.env.REX_BLOCK,
        "-e", "return rex.session_id", "--json",
      }, { text = true }):wait(3000)
      if result.code == 0 then
        vim.env.REX_SESSION = vim.json.decode(result.stdout)
      else
        vim.notify("rex-navigator: " .. result.stderr, vim.log.levels.WARN)
      end
    end,
    opts = {
      wrap = false,
    },
  },
}

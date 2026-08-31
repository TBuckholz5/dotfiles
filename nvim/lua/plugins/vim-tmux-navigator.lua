return {
  {
    "christoomey/vim-tmux-navigator",
    enabled = function()
      return vim.env.TMUX ~= nil and vim.env.TMUX ~= "" and (vim.env.REX_SESSION == nil or vim.env.REX_SESSION == "")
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
    opts = {
      wrap = false,
    },
  },
}

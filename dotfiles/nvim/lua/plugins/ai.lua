return {
  {
    "zbirenbaum/copilot.lua",
    enabled = vim.fn.has("nvim-0.11") == 1,
    cmd = "Copilot",
    event = "InsertEnter",
    opts = {
      suggestion = { enabled = true, auto_trigger = true, keymap = { accept = "<C-l>", next = "<M-]>", prev = "<M-[>", dismiss = "<C-]>" } },
      panel = { enabled = true },
      filetypes = {
        ["*"] = true,
        markdown = true,
        gitcommit = true,
        yaml = true,
      },
    },
  },
  {
    "zbirenbaum/copilot-cmp",
    enabled = vim.fn.has("nvim-0.11") == 1,
    dependencies = { "zbirenbaum/copilot.lua" },
    config = function()
      require("copilot_cmp").setup()
    end,
  },
  {
    "jackMort/ChatGPT.nvim",
    cmd = { "ChatGPT", "ChatGPTActAs", "ChatGPTEditWithInstructions" },
    dependencies = {
      "MunifTanjim/nui.nvim",
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope.nvim",
    },
    opts = {
      popup_input = { submit = "<C-Enter>" },
    },
  },
}

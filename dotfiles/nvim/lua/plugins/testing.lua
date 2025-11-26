return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "antoinemadec/FixCursorHold.nvim",
      "jfpedroza/neotest-elixir",
      "olimorris/neotest-rspec",
      "haydenmeade/neotest-jest",
      "nvim-neotest/neotest-go",
      "nvim-neotest/neotest-python",
    },
    cmd = { "Neotest", "NeotestRun", "NeotestOutput", "NeotestSummary" },
    keys = {
      { "<leader>tn", function() require("neotest").run.run() end, desc = "Neotest: nearest" },
      { "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Neotest: file" },
      { "<leader>ta", function() require("neotest").run.attach() end, desc = "Neotest: attach" },
      { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Neotest: summary" },
      { "<leader>to", function() require("neotest").output.open({ enter = true }) end, desc = "Neotest: output" },
      { "<leader>tw", function() require("neotest").watch.toggle(vim.fn.expand("%")) end, desc = "Neotest: watch file" },
      { "<leader>tS", function() require("neotest").run.stop() end, desc = "Neotest: stop" },
    },
    opts = function()
      return {
        adapters = {
          require("neotest-elixir")({
            mix_task = "test",
            mix_args = { "--color" },
            extra_formatters = {},
          }),
          require("neotest-rspec")({
            rspec_cmd = function()
              return { "bundle", "exec", "rspec" }
            end,
          }),
          require("neotest-jest")({
            jestCommand = "npm test --",
            env = { CI = true },
            jestConfigFile = "jest.config.js",
            cwd = function(path)
              return require("neotest.lib").files.find_nearest(path, "package.json")
            end,
          }),
          require("neotest-go")({
            experimental = {
              test_table = true,
            },
          }),
          require("neotest-python")({
            runner = "pytest",
            dap = { justMyCode = false },
          }),
        },
        diagnostic = {
          enabled = true,
        },
        quickfix = {
          enabled = false,
        },
        output = {
          open_on_run = true,
        },
        summary = {
          follow = true,
        },
      }
    end,
  },
}

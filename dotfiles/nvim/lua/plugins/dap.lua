return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "theHamsta/nvim-dap-virtual-text",
      "jay-babu/mason-nvim-dap.nvim",
      "nvim-telescope/telescope-dap.nvim",
      "mxsdev/nvim-dap-vscode-js",
      "suketa/nvim-dap-ruby",
      "leoluz/nvim-dap-go",
      "mfussenegger/nvim-dap-python",
      "jbyuki/one-small-step-for-vimkind",
    },
    keys = {
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "DAP toggle breakpoint" },
      { "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, desc = "DAP conditional breakpoint" },
      { "<leader>dc", function() require("dap").continue() end, desc = "DAP continue" },
      { "<leader>di", function() require("dap").step_into() end, desc = "DAP step into" },
      { "<leader>do", function() require("dap").step_over() end, desc = "DAP step over" },
      { "<leader>dO", function() require("dap").step_out() end, desc = "DAP step out" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "DAP REPL" },
      { "<leader>dl", function() require("dap").run_last() end, desc = "DAP run last" },
      { "<leader>du", function() require("dapui").toggle({ reset = true }) end, desc = "DAP toggle UI" },
      { "<leader>ds", function() require("dap").terminate() end, desc = "DAP stop session" },
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      dapui.setup({
        icons = { expanded = "▾", collapsed = "▸" },
        layouts = {
          {
            elements = {
              "scopes",
              "stacks",
              "watches",
            },
            size = 0.33,
            position = "right",
          },
          {
            elements = {
              "breakpoints",
              "repl",
            },
            size = 0.27,
            position = "bottom",
          },
        },
      })

      require("nvim-dap-virtual-text").setup({
        commented = true,
      })

      require("mason-nvim-dap").setup({
        ensure_installed = {
          "js-debug-adapter",
          "chrome-debug-adapter",
          "firefox-debug-adapter",
          "node2",
          "codelldb",
          "delve",
          "debugpy",
          "php-debug-adapter",
          "coreclr",
        },
        automatic_setup = true,
      })
      require("mason-nvim-dap").setup_handlers()

      require("telescope").load_extension("dap")

      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open({})
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close({})
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close({})
      end

      -- JavaScript / TypeScript (using js-debug)
      local js_debug_path = vim.fn.stdpath("data") .. "/mason/packages/js-debug-adapter"
      require("dap-vscode-js").setup({
        node_path = "node",
        debugger_path = js_debug_path,
        adapters = { "pwa-node", "pwa-chrome", "pwa-msedge", "node-terminal", "pwa-extensionHost" },
      })

      for _, language in ipairs({ "typescript", "typescriptreact", "javascript", "javascriptreact" }) do
        dap.configurations[language] = {
          {
            type = "pwa-node",
            request = "launch",
            name = "Launch file",
            program = "${file}",
            cwd = "${workspaceFolder}",
            runtimeExecutable = "node",
            sourceMaps = true,
            protocol = "inspector",
            console = "integratedTerminal",
          },
          {
            type = "pwa-node",
            request = "launch",
            name = "Debug Jest tests",
            runtimeExecutable = "node",
            runtimeArgs = { "./node_modules/jest/bin/jest.js", "--runInBand" },
            cwd = "${workspaceFolder}",
            console = "integratedTerminal",
            internalConsoleOptions = "neverOpen",
          },
          {
            type = "pwa-node",
            request = "attach",
            name = "Attach to process",
            processId = require("dap.utils").pick_process,
            cwd = "${workspaceFolder}",
          },
        }
      end

      -- Ruby via nvim-dap-ruby
      require("dap-ruby").setup()

      -- Go
      require("dap-go").setup()

      -- Python
      require("dap-python").setup("python3")

      -- Lua (Neovim)
      dap.adapters.nlua = function(callback, config)
        callback({
          type = "server",
          host = config.host or "127.0.0.1",
          port = config.port or 8086,
        })
      end
      dap.configurations.lua = {
        {
          type = "nlua",
          request = "attach",
          name = "Neovim attach",
          host = function()
            return "127.0.0.1"
          end,
          port = function()
            return tonumber(vim.fn.input("Port: ", "8086"))
          end,
        },
      }
    end,
  },
}

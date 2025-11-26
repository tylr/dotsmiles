local function lsp_on_attach(client, bufnr)
  local map = function(keys, func, desc)
    vim.keymap.set("n", keys, func, { buffer = bufnr, desc = "LSP: " .. desc })
  end

  local telescope_builtin = require("telescope.builtin")
  map("gd", telescope_builtin.lsp_definitions, "Goto definition")
  map("gr", telescope_builtin.lsp_references, "References")
  map("gI", telescope_builtin.lsp_implementations, "Goto implementation")
  map("gt", telescope_builtin.lsp_type_definitions, "Goto type definition")
  map("<leader>ds", telescope_builtin.lsp_document_symbols, "Document symbols")
  map("<leader>dS", telescope_builtin.lsp_workspace_symbols, "Workspace symbols")
  map("<leader>ca", vim.lsp.buf.code_action, "Code action")
  map("<leader>cr", vim.lsp.buf.rename, "Rename")
  map("K", vim.lsp.buf.hover, "Hover")
  map("<leader>cf", function()
    require("conform").format({ async = true, lsp_fallback = true })
  end, "Format buffer")
  map("<leader>cl", vim.lsp.codelens.run, "CodeLens")

  if client.server_capabilities.inlayHintProvider and vim.lsp.inlay_hint then
    vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
  end

  if client.server_capabilities.codeLensProvider then
    vim.lsp.codelens.refresh()
  end

  if client.server_capabilities.documentSymbolProvider then
    local navic_ok, navic = pcall(require, "nvim-navic")
    if navic_ok then
      navic.attach(client, bufnr)
    end
  end
end

local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities = vim.tbl_deep_extend("force", capabilities, require("cmp_nvim_lsp").default_capabilities())

return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      { "folke/neodev.nvim", opts = { experimental = { pathStrict = true } } },
      { "folke/neoconf.nvim", cmd = "Neoconf", config = true },
      { "j-hui/fidget.nvim", opts = {} },
      { "SmiteshP/nvim-navic", opts = { highlight = true, separator = "  " } },
      {
        "williamboman/mason.nvim",
        build = ":MasonUpdate",
        opts = {
          ui = {
            border = "rounded",
            height = 0.8,
          },
        },
      },
      "williamboman/mason-lspconfig.nvim",
      "WhoIsSethDaniel/mason-tool-installer.nvim",
      "hrsh7th/cmp-nvim-lsp",
      "b0o/schemastore.nvim",
      {
        "pmizio/typescript-tools.nvim",
        dependencies = { "nvim-lua/plenary.nvim", "neovim/nvim-lspconfig" },
      },
      { "folke/trouble.nvim" },
    },
    config = function()
      vim.diagnostic.config({
        float = { border = "rounded" },
        severity_sort = true,
        virtual_text = {
          source = "if_many",
          spacing = 2,
          prefix = "●",
        },
      })

      local mason = require("mason")
      mason.setup()

      local servers = {
        lua_ls = {
          settings = {
            Lua = {
              workspace = { checkThirdParty = false },
              diagnostics = { globals = { "vim" } },
              format = { enable = false },
            },
          },
        },
        tailwindcss = {
          filetypes = {
            "css",
            "scss",
            "sass",
            "html",
            "javascript",
            "javascriptreact",
            "typescript",
            "typescriptreact",
          },
        },
        html = {},
        cssls = {},
        emmet_ls = {
          filetypes = { "css", "html", "javascriptreact", "typescriptreact" },
        },
        jsonls = {
          settings = {
            json = {
              schemas = require("schemastore").json.schemas(),
              validate = { enable = true },
            },
          },
        },
        yamlls = {
          settings = {
            yaml = {
              keyOrdering = false,
              format = { enable = true },
              schemaStore = {
                enable = true,
              },
            },
          },
        },
        bashls = {},
        graphql = {},
        marksman = {},
        dockerls = {},
        docker_compose_language_service = {},
        pyright = {},
        eslint = {
          settings = {
            workingDirectory = { mode = "auto" },
            codeAction = { disableRuleComment = { enable = true }, showDocumentation = { enable = true } },
          },
        },
      }

      local ensure = {
        "lua_ls",
        "tailwindcss",
        "html",
        "cssls",
        "emmet_ls",
        "jsonls",
        "yamlls",
        "bashls",
        "graphql",
        "marksman",
        "dockerls",
        "docker_compose_language_service",
        "pyright",
        "eslint",
        "ts_ls",
      }

      local ensure_tools = {
        "stylua",
        "prettierd",
        "eslint_d",
        "biome",
        "shfmt",
        "shellcheck",
        "black",
        "isort",
        "ruff",
        "taplo",
        "hadolint",
        "markdownlint",
      }
      local ensure_all = vim.deepcopy(ensure)
      vim.list_extend(ensure_all, ensure_tools)

      require("mason-tool-installer").setup({
        ensure_installed = ensure_all,
        auto_update = true,
        run_on_start = true,
        start_delay = 3000,
      })

      local mason_lspconfig = require("mason-lspconfig")
      mason_lspconfig.setup({
        ensure_installed = ensure,
      })

      if mason_lspconfig.setup_handlers then
        mason_lspconfig.setup_handlers({
          function(server)
            local opts = servers[server] or {}
            opts.capabilities = capabilities
            opts.on_attach = lsp_on_attach
            require("lspconfig")[server].setup(opts)
          end,
          ["ts_ls"] = function() end,
        })
      else
        -- Fallback for older mason-lspconfig
        for server, opts in pairs(servers) do
          opts.capabilities = capabilities
          opts.on_attach = lsp_on_attach
          require("lspconfig")[server].setup(opts)
        end
      end

      require("typescript-tools").setup({
        on_attach = lsp_on_attach,
        filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "typescript.tsx" },
        settings = {
          complete_function_calls = true,
          include_completions_with_insert_text = true,
        },
      })
    end,
  },
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "Format", "ConformInfo" },
    opts = {
      notify_on_error = true,
      format_on_save = function(bufnr)
        local disabled = { "sql" }
        if vim.tbl_contains(disabled, vim.bo[bufnr].filetype) then
          return
        end
        return { timeout_ms = 5000, lsp_fallback = true }
      end,
      formatters_by_ft = {
        lua = { "stylua" },
        javascript = { "prettierd", "eslint_d" },
        javascriptreact = { "prettierd", "eslint_d" },
        typescript = { "prettierd", "eslint_d" },
        typescriptreact = { "prettierd", "eslint_d" },
        vue = { "prettierd" },
        svelte = { "prettierd" },
        astro = { "prettierd" },
        css = { "prettierd" },
        scss = { "prettierd" },
        html = { "prettierd" },
        json = { "prettierd" },
        jsonc = { "prettierd" },
        yaml = { "prettierd" },
        markdown = { "prettierd" },
        ["markdown.mdx"] = { "prettierd" },
        graphql = { "prettierd" },
        python = { "ruff_format", "black", "isort" },
        toml = { "taplo" },
        sh = { "shfmt" },
        bash = { "shfmt" },
      },
    },
    keys = {
      { "<leader>cf", function() require("conform").format({ async = true }) end, desc = "Format buffer" },
    },
  },
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufWritePost", "InsertLeave" },
    config = function()
      local lint = require("lint")
      lint.linters_by_ft = {
        javascript = { "eslint_d" },
        javascriptreact = { "eslint_d" },
        typescript = { "eslint_d" },
        typescriptreact = { "eslint_d" },
        vue = { "eslint_d" },
        svelte = { "eslint_d" },
        astro = { "eslint_d" },
        python = { "ruff" },
        sh = { "shellcheck" },
        markdown = { "markdownlint" },
        dockerfile = { "hadolint" },
        yaml = { "yamllint" },
      }

      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
        group = vim.api.nvim_create_augroup("nvim-lint", { clear = true }),
        callback = function()
          lint.try_lint()
        end,
      })
    end,
  },
  {
    "dmmulroy/ts-error-translator.nvim",
    event = "LspAttach",
    opts = {},
  },
  {
    "folke/trouble.nvim",
    optional = true,
    opts = {
      auto_open = false,
    },
  },
}

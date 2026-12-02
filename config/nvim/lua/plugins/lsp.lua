return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "b0o/SchemaStore.nvim",
    },
    config = function()
      -- Neovim標準のLSPキーマップを解除し、<leader>l 配下へ統一
      local default_lsp_keymaps = {
        { { "n", "x" }, "gra" },
        { "n", "gri" },
        { "n", "grn" },
        { "n", "grr" },
        { "n", "grt" },
        { "n", "grx" },
        { "n", "gO" },
        { "i", "<C-s>" },
      }
      for _, keymap in ipairs(default_lsp_keymaps) do
        pcall(vim.keymap.del, keymap[1], keymap[2])
      end

      -- capabilities (cmp-nvim-lsp 統合)
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      local ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
      if ok then
        capabilities = vim.tbl_deep_extend("force", capabilities, cmp_nvim_lsp.default_capabilities())
      end

      -- サーバー固有設定を vim.lsp.config() で登録
      vim.lsp.config("lua_ls", {
        capabilities = capabilities,
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            workspace = {
              checkThirdParty = false,
              library = { vim.env.VIMRUNTIME },
            },
            diagnostics = {
              globals = { "vim" },
            },
          },
        },
      })

      vim.lsp.config("gopls", {
        capabilities = capabilities,
        settings = {
          gopls = {
            analyses = {
              unusedparams = true,
            },
            staticcheck = true,
          },
        },
      })

      vim.lsp.config("ts_ls", {
        capabilities = capabilities,
        init_options = {
          hostInfo = "neovim",
        },
      })

      vim.lsp.config("pyright", {
        capabilities = capabilities,
      })

      -- nix-darwin / home-manager のオプション補完は、この設定の実体があるリポジトリの flake から読む
      local flake = vim.fs.normalize(vim.fs.joinpath(vim.uv.fs_realpath(vim.fn.stdpath("config")), "..", "nix"))
      local get_flake = ('(builtins.getFlake "%s")'):format(flake)
      local nixd_options
      if vim.fn.has("mac") == 1 then
        local darwin = get_flake .. ".darwinConfigurations.macbook.options"
        nixd_options = {
          ["nix-darwin"] = { expr = darwin },
          ["home-manager"] = { expr = darwin .. ".home-manager.users.type.getSubOptions []" },
        }
      else
        nixd_options = {
          ["home-manager"] = { expr = get_flake .. ".homeConfigurations.wsl.options" },
        }
      end

      vim.lsp.config("nixd", {
        capabilities = capabilities,
        settings = {
          nixd = {
            nixpkgs = { expr = "import " .. get_flake .. ".inputs.nixpkgs { }" },
            options = nixd_options,
          },
        },
      })

      -- 文書・設定ファイル向け。整形は conform に任せ、保存時に LSP が整形しないようにする
      local without_formatting = function(client)
        client.server_capabilities.documentFormattingProvider = false
        client.server_capabilities.documentRangeFormattingProvider = false
      end

      vim.lsp.config("marksman", {
        capabilities = capabilities,
        on_init = without_formatting,
      })

      vim.lsp.config("jsonls", {
        capabilities = capabilities,
        on_init = without_formatting,
        settings = {
          json = {
            schemas = require("schemastore").json.schemas(),
            validate = { enable = true },
          },
        },
      })

      vim.lsp.config("yamlls", {
        capabilities = capabilities,
        on_init = without_formatting,
        settings = {
          yaml = {
            -- スキーマは SchemaStore.nvim から渡す（yamlls 自身の取得は止める）
            schemaStore = { enable = false, url = "" },
            schemas = require("schemastore").yaml.schemas(),
            format = { enable = false },
          },
        },
      })

      vim.lsp.config("taplo", {
        capabilities = capabilities,
        on_init = without_formatting,
      })

      -- サーバー本体は Nix で入れる（ADR-20260925-0005）。taplo は MacBook のみ
      vim.lsp.enable({ "gopls", "lua_ls", "nixd", "pyright", "ts_ls", "marksman", "jsonls", "yamlls", "taplo" })

      -- diagnostics 表示設定
      vim.diagnostic.config({
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        virtual_text = {
          prefix = "●",
          spacing = 2,
        },
        float = {
          border = "rounded",
          source = "if_many",
        },
      })

      -- LSP keymaps (LspAttach で設定)
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("user-lsp-keymaps", { clear = true }),
        callback = function(args)
          local bufnr = args.buf
          pcall(vim.keymap.del, "n", "K", { buf = bufnr })

          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
          end

          local fzf_lsp = function(picker, fallback)
            return function()
              local ok, fzf_lua = pcall(require, "fzf-lua")
              if ok then
                fzf_lua[picker]({ jump1 = false })
              else
                fallback()
              end
            end
          end

          map("n", "<leader>ld", fzf_lsp("lsp_definitions", vim.lsp.buf.definition), "定義を表示")
          map("n", "<leader>lD", fzf_lsp("lsp_declarations", vim.lsp.buf.declaration), "宣言を表示")
          map("n", "<leader>lr", fzf_lsp("lsp_references", vim.lsp.buf.references), "参照箇所を表示")
          map("n", "<leader>li", fzf_lsp("lsp_implementations", vim.lsp.buf.implementation), "実装を表示")
          map("n", "<leader>lt", fzf_lsp("lsp_typedefs", vim.lsp.buf.type_definition), "型定義を表示")
          map("n", "<leader>lh", function()
            vim.lsp.buf.hover({ border = "rounded" })
          end, "型情報を表示")
          map("n", "<leader>lf", function()
            local ok, fzf_lua = pcall(require, "fzf-lua")
            if ok then
              fzf_lua.lsp_finder()
            else
              vim.notify("fzf-luaを読み込めません", vim.log.levels.WARN)
            end
          end, "LSP一覧を表示")
          map("n", "<leader>ln", vim.lsp.buf.rename, "名前を変更")
          map({ "n", "v" }, "<leader>la", vim.lsp.buf.code_action, "修正候補を表示")
          map("n", "<leader>lc", vim.lsp.codelens.run, "コードレンズを実行")
          map("n", "<leader>lp", vim.lsp.buf.signature_help, "引数情報を表示")
          map("n", "<leader>le", vim.diagnostic.open_float, "行の診断を表示")
          map("n", "<leader>lk", function()
            vim.diagnostic.jump({ count = -1, float = true })
          end, "前の診断へ")
          map("n", "<leader>lj", function()
            vim.diagnostic.jump({ count = 1, float = true })
          end, "次の診断へ")
        end,
      })
    end,
  },
}

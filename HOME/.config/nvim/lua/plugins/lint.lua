-- 非同期リンタープラグイン
return {
  "mfussenegger/nvim-lint",
  ft = {
    "bash",
    "python",
    "json",
    "fish",
    "markdown",
    "lua",
    "yaml",
    "yaml_github",
    "env",
    "dockerfile",
    "php",
    "perl",
    "ruby",
    "toml",
    "zsh",
  },
  config = function()
    local nvim_lint = require("lint")
    -- github actions の設定
    nvim_lint.linters.ghalint = {
      cmd = "ghalint",
      stdin = true,
      append_fname = true,
      args = { "run" },
      stream = "both",
      ignore_exitcode = true,
      env = nil,
      parser = function(output, _)
        local items = {}
        if output == "" then
          return items
        end
        local decoded = vim.json.decode(output) or {}
        -- local bufpath = vim.fn.expand("%:p")
        for _, _ in ipairs(decoded) do
          table.insert(items, {
            source = "ghalint",
            lnum,
          })
        end
      end,
    }

    -- markdownlint の設定ファイルの指定（既定の --stdin を残したまま追加する）
    vim.list_extend(nvim_lint.linters.markdownlint.args, {
      "--config",
      vim.fn.expand("~/.config/markdownlint/.markdownlint.jsonc"),
    })
    -- markdownlint-cli2 の設定ファイルの指定
    -- nvim_lint.linters["markdownlint-cli2"].args = {
    --   "--config",
    --   "~/.config/markdownlint/.markdownlint-cli2.jsonc",
    -- }

    nvim_lint.linters_by_ft = {
      bash = { "bash" },
      -- python = { "mypy" },
      fish = { "fish" },
      markdown = { "markdownlint" },
      lua = { "luacheck" },
      json = { "jsonlint" },
      yaml = { "yamllint" },
      yaml_github = { "jactionlint", "zizmor" }, --, "ghalint" },
      dockerfile = { "hadolint" },
      perl = { "perlcritic", "perlinports" },
      php = { "php", "phpstan" },
      ruby = { "ruby", "rubocop" },
      toml = { "tombi" },
      env = { "dotenv_linter" },
      zsh = { "zsh" },
    }

    vim.api.nvim_create_autocmd("BufWritePost", {
      callback = function(args)
        -- mise 設定ファイルの診断は mise lsp に任せる（toml の linter は tombi だけなので丸ごと飛ばす）
        if require("utils").is_mise_config(args.match) then
          return
        end
        require("lint").try_lint(
          -- コマンドが見つからない場合はエラーを無視する
          nil,
          { ignore_errors = true }
        )
      end,
    })
  end,
}

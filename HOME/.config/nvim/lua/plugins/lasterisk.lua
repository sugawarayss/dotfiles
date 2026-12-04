-- * コマンドを便利にするプラグイン
-- 起動時に require すると hlslens の遅延読み込みが効かなくなるため、キー押下時に読む
local function start_hlslens()
  local ok, hlslens = pcall(require, "hlslens")
  -- vscodeの場合、hlslensを無効にしているので、有効時のみstartを呼び出す
  if ok then
    hlslens.start()
  end
end
return {
  {
    "rapan931/lasterisk.nvim",
    event = { "BufReadPre" },
    init = function()
      local wk = require("which-key")
      wk.add({
        {
          "*",
          function()
            require("lasterisk").search({ silent = true })
            start_hlslens()
          end,
          mode = "n",
          desc = "[Lasterisk] カーソル位置の単語を検索してハイライト",
        },
        {
          "g*",
          function()
            require("lasterisk").search({ is_whole = false, silent = true })
            start_hlslens()
          end,
          mode = { "n", "x" },
          desc = "[Lasterisk] 単語区切りせずにカーソル位置の単語を検索してハイライト",
        },
      })
    end,
  },
}

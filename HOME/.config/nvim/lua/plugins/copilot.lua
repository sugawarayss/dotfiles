-- Github copilot
-- 補完候補は blink-cmp-copilot 経由で blink.cmp に出すため、copilot.lua 自身の panel / suggestion は無効にする
return {
  "zbirenbaum/copilot.lua",
  event = { "InsertEnter" },
  opts = {
    panel = { enabled = false },
    suggestion = { enabled = false },
    filetypes = {
      yaml = false,
      markdown = false,
    },
  },
}

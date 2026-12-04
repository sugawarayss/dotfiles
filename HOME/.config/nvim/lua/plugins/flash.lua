--  treesitterを使ってジャンプできるようにするプラグイン

-- 文字を入力せず、画面内の単語の先頭/末尾すべてにラベルを出してジャンプする（hop.nvim の hint_words 相当）
-- flash のラベルは1文字なので、候補がラベル数を超えるときは README の「2-char jump」を元に、
-- 遠い候補だけ2文字ラベル（1文字目で絞り込み → 2文字目で決定）にする
local function format_word_label(opts)
  if not opts.match.label2 then
    return { { opts.match.label1, "FlashLabel" } }
  end
  return { { opts.match.label1, "FlashMatch" }, { opts.match.label2, "FlashLabel" } }
end

-- hop.nvim（perm.lua の TrieBacktrackFilling）と同じ並びのラベル列を、近い候補から順に count 個返す。
-- 1文字ラベルと2文字ラベルの1文字目が重なると打ち分けられないため、末尾のラベルから必要な数だけ
-- 2文字ラベルの1文字目に回す。最初の1文字目だけ2文字目が途中までで、残りは全ラベル分埋まる。
-- shortcut: hop は 3文字以上にも伸びるが、ここは2文字まで（候補 #labels^2 個まで）。画面内の単語数なら足りる
local function hop_label_sequences(labels, count)
  local n = #labels
  count = math.min(count, n * n)
  local prefix_count = math.max(0, math.ceil((count - n) / (n - 1)))
  local single_count = math.min(count, n - prefix_count)
  local sequences = {}
  for i = 1, single_count do
    sequences[#sequences + 1] = { labels[i] }
  end
  local first_prefix_children = count - single_count - math.max(0, prefix_count - 1) * n
  for p = 1, prefix_count do
    for c = 1, (p == 1 and first_prefix_children or n) do
      sequences[#sequences + 1] = { labels[single_count + p], labels[c] }
    end
  end
  return sequences
end

local function jump_to_word(forward, word_end)
  local flash = require("flash")
  local cursor = vim.api.nvim_win_get_cursor(0)
  flash.jump({
    -- hop の設定と同じ並び。末尾ほど2文字ラベルの1文字目に回るので、押しやすい f / j を最後に置く
    labels = "asdghklqwertyuiopzxcvbnmfj",
    pattern = word_end and [[\w\>]] or [[\<\w]],
    search = { mode = "search", max_length = 0, forward = forward, wrap = false, multi_window = false },
    label = { after = { 0, 0 }, uppercase = false, format = format_word_label },
    -- hop と同じく、カーソル位置そのものは候補から外す（外さないと最寄りのラベルがその場に付く）
    matcher = function(win, state, opts)
      return vim.tbl_filter(function(match)
        return not (match.pos[1] == cursor[1] and match.pos[2] == cursor[2])
      end, require("flash.search").new(win, state):get(opts))
    end,
    labeler = function(matches, state)
      -- 既定のラベラーと同じく、カーソルに近い候補から短い/先頭のラベルを割り当てる
      local function distance(match)
        return math.abs((match.pos[1] - cursor[1]) * vim.go.columns + (match.pos[2] - cursor[2]))
      end
      table.sort(matches, function(a, b)
        return distance(a) < distance(b)
      end)
      for index, sequence in ipairs(hop_label_sequences(state:labels(), #matches)) do
        matches[index].label1, matches[index].label2 = sequence[1], sequence[2]
        matches[index].label = sequence[1]
      end
    end,
    action = function(match, state)
      if not match.label2 then
        require("flash.jump").jump(match, state)
        require("flash.jump").on_jump(state)
        return
      end
      state:hide()
      flash.jump({
        search = { max_length = 0 },
        highlight = { matches = false },
        label = { after = { 0, 0 }, format = format_word_label },
        matcher = function(win)
          return vim.tbl_filter(function(candidate)
            return candidate.label == match.label and candidate.win == win
          end, state.results)
        end,
        labeler = function(candidates)
          for _, candidate in ipairs(candidates) do
            candidate.label = candidate.label2
          end
        end,
      })
    end,
  })
end

return {
  "folke/flash.nvim",
  event = "VeryLazy",
  opts = {
    labels = "asdfghjklqwertyuiopzxcvbnm",
    search = {
      -- search/jump in all windows
      multi_window = true,
      -- search direction
      forward = true,
      -- when `false`, find only matches in the given direction
      wrap = true,
      -- Each mode will take ignorecase and smartcase into account.
      -- * exact: exact match
      -- * search: regular search
      -- * fuzzy: fuzzy search
      -- * fun(str): custom function that returns a pattern
      --   For example, to only match at the beginning of a word:
      --   mode = function(str)
      --     return "\\<" .. str
      --   end,
      mode = "exact",
      -- behave like `incsearch`
      incremental = false,
      -- Excluded filetypes and custom window filters
      exclude = {
        "notify",
        "cmp_menu",
        "noice",
        "flash_prompt",
        "snacks_picker_list",
        "snacks_terminal",
        function(win)
          -- exclude non-focusable windows
          return not vim.api.nvim_win_get_config(win).focusable
        end,
      },
      -- Optional trigger character that needs to be typed before
      -- a jump label can be used. It's NOT recommended to set this,
      -- unless you know what you're doing
      trigger = "",
      -- max pattern length. If the pattern length is equal to this
      -- labels will no longer be skipped. When it exceeds this length
      -- it will either end in a jump or terminate the search
      max_length = false,
    },
    jump = {
      -- save location in the jumplist
      jumplist = true,
      -- jump position
      pos = "start", ---@type "start" | "end" | "range"
      -- add pattern to search history
      history = false,
      -- add pattern to search register
      register = false,
      -- clear highlight after jump
      nohlsearch = false,
      -- automatically jump when there is only one match
      autojump = false,
      -- You can force inclusive/exclusive jumps by setting the
      -- `inclusive` option. By default it will be automatically
      -- set based on the mode.
      inclusive = nil, ---@type boolean?
      -- jump position offset. Not used for range jumps.
      -- 0: default
      -- 1: when pos == "end" and pos < current position
      offset = nil, ---@type number
    },
    label = {
      -- allow uppercase labels
      uppercase = true,
      -- add any labels with the correct case here, that you want to exclude
      exclude = "",
      -- add a label for the first match in the current window.
      -- you can always jump to the first match with `<CR>`
      current = true,
      -- show the label after the match
      after = true, ---@type boolean|number[]
      -- show the label before the match
      before = false, ---@type boolean|number[]
      -- position of the label extmark
      style = "overlay", ---@type "eol" | "overlay" | "right_align" | "inline"
      -- flash tries to reuse labels that were already assigned to a position,
      -- when typing more characters. By default only lower-case labels are reused.
      reuse = "lowercase", ---@type "lowercase" | "all" | "none"
      -- for the current window, label targets closer to the cursor first
      distance = true,
      -- minimum pattern length to show labels
      -- Ignored for custom labelers.
      min_pattern_length = 0,
      -- Enable this to use rainbow colors to highlight labels
      -- Can be useful for visualizing Treesitter ranges.
      rainbow = {
        enabled = false,
        -- number between 1 and 9
        shade = 5,
      },
      -- With `format`, you can change how the label is rendered.
      -- Should return a list of `[text, highlight]` tuples.
      format = function(opts)
        return { { opts.match.label, opts.hl_group } }
      end,
    },
    highlight = {
      -- show a backdrop with hl FlashBackdrop
      backdrop = true,
      -- Highlight the search matches
      matches = true,
      -- extmark priority
      priority = 5000,
      groups = {
        match = "FlashMatch",
        current = "FlashCurrent",
        backdrop = "FlashBackdrop",
        label = "FlashLabel",
      },
    },
    -- action to perform when picking a label.
    -- defaults to the jumping logic depending on the mode.
    -- @type fun(match:Flash.Match, state:Flash.State)|nil
    action = nil,
    -- initial pattern to use when opening flash
    pattern = "",
    -- When `true`, flash will try to continue the last search
    continue = false,
    -- Set config to a function to dynamically change the config
    config = nil, -- @type fun(opts:Flash.Config)|nil
    -- You can override the default options for a specific mode.
    -- Use it with `require("flash").jump({mode = "forward"})`
    -- @type table<string, Flash.Config>
    modes = {
      -- options used when flash is activated through
      -- a regular search with `/` or `?`
      search = {
        -- when `true`, flash will be activated during regular search by default.
        -- You can always toggle when searching with `require("flash").toggle()`
        enabled = false,
        highlight = { backdrop = false },
        jump = { history = true, register = true, nohlsearch = true },
        search = {
          -- `forward` will be automatically set to the search direction
          -- `mode` is always set to `search`
          -- `incremental` is set to `true` when `incsearch` is enabled
        },
      },
      -- options used when flash is activated through
      -- `f`, `F`, `t`, `T`, `;` and `,` motions
      char = {
        enabled = true,
        -- dynamic configuration for ftFT motions
        config = function(opts)
          -- autohide flash when in operator-pending mode
          opts.autohide = opts.autohide or (vim.fn.mode(true):find("no") and vim.v.operator == "y")

          -- disable jump labels when not enabled, when using a count,
          -- or when recording/executing registers
          opts.jump_labels = opts.jump_labels and vim.v.count == 0 and vim.fn.reg_executing() == "" and vim.fn.reg_recording() == ""

          -- Show jump labels only in operator-pending mode
          -- opts.jump_labels = vim.v.count == 0 and vim.fn.mode(true):find("o")
        end,
        -- hide after jump when not using jump labels
        autohide = false,
        -- show jump labels
        jump_labels = true,
        -- set to `false` to use the current line only
        multi_line = true,
        -- When using jump labels, don't use these keys
        -- This allows using those keys directly after the motion
        label = { exclude = "hjkliardc" },
        -- by default all keymaps are enabled, but you can disable some of them,
        -- by removing them from the list.
        -- If you rather use another key, you can map them
        -- to something else, e.g., { [";"] = "L", [","] = H }
        keys = { "f", "F", "t", "T" },
        -- @alias Flash.CharActions table<string, "next" | "prev" | "right" | "left">
        -- The direction for `prev` and `next` is determined by the motion.
        -- `left` and `right` are always left and right.
        char_actions = function(motion)
          return {
            [";"] = "next", -- set to `right` to always go right
            [","] = "prev", -- set to `left` to always go left
            -- clever-f style
            [motion:lower()] = "next",
            [motion:upper()] = "prev",
            -- jump2d style: same case goes next, opposite case goes prev
            -- [motion] = "next",
            -- [motion:match("%l") and motion:upper() or motion:lower()] = "prev",
          }
        end,
        search = { wrap = false },
        highlight = { backdrop = true },
        jump = {
          register = false,
          -- when using jump labels, set to 'true' to automatically jump
          -- or execute a motion when there is only one match
          autojump = false,
        },
      },
      -- options used for treesitter selections
      -- `require("flash").treesitter()`
      treesitter = {
        labels = "abcdefghijklmnopqrstuvwxyz",
        jump = { pos = "range", autojump = true },
        search = { incremental = false },
        label = { before = true, after = true, style = "inline" },
        highlight = {
          backdrop = false,
          matches = false,
        },
      },
      treesitter_search = {
        jump = { pos = "range" },
        search = { multi_window = true, wrap = true, incremental = false },
        remote_op = { restore = true },
        label = { before = true, after = true, style = "inline" },
      },
      -- options used for remote flash
      remote = {
        remote_op = { restore = true, motion = true },
      },
    },
    -- options for the floating window that shows the prompt,
    -- for regular jumps
    -- `require("flash").prompt()` is always available to get the prompt text
    prompt = {
      enabled = true,
      prefix = { { "⚡", "FlashPromptIcon" } },
      win_config = {
        relative = "editor",
        width = 1, -- when <=1 it's a percentage of the editor width
        height = 1,
        row = -1, -- when negative it's an offset from the bottom
        col = 0, -- when negative it's an offset from the right
        zindex = 1000,
      },
    },
    -- options for remote operator pending mode
    remote_op = {
      -- restore window views and cursor position
      -- after doing a remote operation
      restore = false,
      -- For `jump.pos = "range"`, this setting is ignored.
      -- `true`: always enter a new motion when doing a remote operation
      -- `false`: use the window's cursor position and jump target
      -- `nil`: act as `true` for remote windows, `false` for the current window
      motion = false,
    },
  },
  keys = {
    {
      "<M-m>",
      mode = {
        "n", -- normal mode
        "x", -- visual mode only
        "o", -- operator pending mode (d/c/y などの範囲指定の待機中)
      },
      function()
        if vim.bo.buftype == "terminal" then
          return
        end
        require("flash").jump()
      end,
      desc = "Flash - 入力にマッチするラベルにジャンプ",
    },
    {
      "<Leader>w",
      function()
        jump_to_word(true, false)
      end,
      desc = "Flash - 単語単位で先頭にジャンプ",
    },
    {
      "<Leader>b",
      function()
        jump_to_word(false, false)
      end,
      desc = "Flash - カーソル以前の単語単位で先頭にジャンプ",
    },
    {
      "<Leader>e",
      function()
        jump_to_word(true, true)
      end,
      desc = "Flash - 単語単位で末尾にジャンプ",
    },
    {
      "<Leader>ge",
      function()
        jump_to_word(false, true)
      end,
      desc = "Flash - カーソル以前の単語単位で末尾にジャンプ",
    },
    {
      "S",
      mode = { "n", "x", "o" },
      function()
        require("flash").treesitter({
          actions = {
            ["<c-space>"] = "next",
            ["<BS>"] = "prev",
          },
        })
      end,
      desc = "Flash - カーソル位置のtreesitterノードを選択",
    },
    {
      "<M-s>",
      mode = { "o", "x" },
      function()
        require("flash").treesitter_search()
      end,
      desc = "Flash - Treesitter Search",
    },
  },
}

-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local is_win = vim.fn.has("win32") == 1

local Util = require("lazyvim.util")

local function map(mode, lhs, rhs, opts)
  local keys = require("lazy.core.handler").handlers.keys
  ---@cast keys LazyKeysHandler
  -- do not create the keymap if a lazy keys handler exists
  if not keys.active[keys.parse({ lhs, mode = mode }).id] then
    opts = opts or {}
    opts.silent = opts.silent ~= false
    vim.keymap.set(mode, lhs, rhs, opts)
  end
end

map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv", { desc = "Next Search Result" })
map("n", "N", "Nzzzv", { desc = "Prev Search Result" })

local odin_path

if is_win then
  odin_path = "C:\\Users\\Max\\Odin\\"
else
  odin_path = "/home/max/dev/Odin/"
end

map("n", "<leader>so", function()
  Snacks.picker.grep({ dirs = { odin_path .. "base", odin_path .. "core", odin_path .. "vendor" }, glob = "*.odin" })
end, { desc = "Search (grep) odin base/core/vendor code" })

map("n", "<leader>fo", function()
  Snacks.picker.files({ cwd = odin_path, dirs = { "base", "core", "vendor" }, ft = "odin", args = { "-a" } })
end, { desc = "Find odin base/core/vendor files" })

vim.keymap.del("n", "<S-H>")
vim.keymap.del("n", "<S-L>")

vim.keymap.del("n", "<M-j>")
vim.keymap.del("n", "<M-k>")

vim.keymap.del("n", "<C-h>")
vim.keymap.del("n", "<C-j>")
vim.keymap.del("n", "<C-k>")
vim.keymap.del("n", "<C-l>")

vim.keymap.set(
  "n",
  "<C-l>",
  "<Cmd>nohlsearch<Bar>diffupdate"
    .. '<Bar>call nvim_buf_clear_namespace(0, nvim_create_namespace("nvim.multicursor"), 0, -1)'
    .. "<Bar>normal! <C-L><CR>",
  { desc = "Redraw / Clear Search / Clear Multicursors" }
)

-- vim.o.shell = "cmd.exe /K %CMDER_ROOT%\\vendor\\bin\\vscode_init.cmd"

GlobalTerminal = nil --- @type snacks.win

--- @param cmd string
function GTermExecute(cmd)
  if GlobalTerminal ~= nil and vim.fn.bufexists(GlobalTerminal.buf) == 1 then
    vim.fn.chansend(vim.bo[GlobalTerminal.buf].channel, cmd .. "\r\n")
  else
    --- @diagnostic disable-next-line
    GlobalTerminal = nil
  end
end

map("n", "<M-i>", function()
  GlobalTerminal = Snacks.terminal("nu", { win = { border = "rounded", backdrop = false } })
  -- GlobalTerminal = Snacks.terminal({
  --   "nu",
  --   -- "cmd.exe",
  --   -- "/K",
  --   -- "%CMDER_ROOT%\\vendor\\bin\\vscode_init.cmd",
  -- }, {
  --   cwd = Util.root(),
  -- })
end, { desc = "Terminal (root dir)" })
map("t", "<M-i>", "<cmd>close<cr>", { desc = "Close terminal" })

vim.keymap.del("n", "<leader>cf")
map("n", "<M-f>", function()
  Util.format({ force = true })
end, {
  desc = "Format buffer",
})

local function get_nvim_colorschemes()
  local builtin_colorschemes = {
    "blue",
    "darkblue",
    "default",
    "delek",
    "desert",
    "elflord",
    "evening",
    "habamax",
    "industry",
    "koehler",
    "lunaperche",
    "morning",
    "murphy",
    "pablo",
    "peachpuff",
    "quiet",
    "retrobox",
    "ron",
    "shine",
    "slate",
    "sorbet",
    "torte",
    "unokai",
    "vim",
    "wildcharm",
    "zaibatsu",
    "zellner",
  }

  local items = {} ---@type snacks.picker.finder.Item[]
  local rtp = vim.o.runtimepath

  if package.loaded.lazy then
    rtp = rtp .. "," .. table.concat(require("lazy.core.util").get_unloaded_rtp(""), ",")
  end

  local files = vim.fn.globpath(rtp, "colors/*", false, true) ---@type string[]

  items[1] = {
    text = vim.g.colors_name,
    file = "none",
  }

  for _, file in ipairs(files) do
    local name = vim.fn.fnamemodify(file, ":t:r")
    local ext = vim.fn.fnamemodify(file, ":e")

    if vim.tbl_contains(builtin_colorschemes, name) then
      goto continue
    end

    if (ext == "vim" or ext == "lua") and name ~= vim.g.colors_name then
      items[#items + 1] = {
        text = name,
        file = file,
      }
    end

    ::continue::
  end
  return items
end

vim.keymap.del("n", "<leader>ft")
map("n", "<leader>ft", function()
  Snacks.picker.colorschemes({
    finder = get_nvim_colorschemes,
    format = "text",
    preview = "none",
    matcher = {
      sort_empty = true,
    },
    sort = function(a, b)
      if a.file == "none" then
        return true
      end

      if b.file == "none" then
        return false
      end

      return a.text < b.text
    end,
    layout = {
      preset = "right",
      layout = {
        height = 0.5,
        width = 0.2,
        min_width = 0,
        anchor = "NE",
        row = 0.5 - 0.25,
        resize = true,
        col = function()
          return vim.o.columns
        end,
        position = "float",
      },
      hidden = { "preview" },
    },
    on_show = function(picker)
      picker.preview.state.colorscheme = vim.g.colors_name
    end,
    on_change = function(picker, item)
      if item then
        vim.schedule(function()
          vim.cmd("hi clear")
          vim.cmd("colorscheme " .. item.text)
        end)
      end
    end,
    confirm = function(picker, item)
      picker.preview.state.did_pick = true
      picker:close()

      if item then
        local data_dir = vim.fn.stdpath("data") .. "/site/lua"
        local file_path = data_dir .. "/color.lua"

        if vim.fn.isdirectory(data_dir) == 0 then
          vim.fn.mkdir(data_dir, "p")
        end

        local file, err, code = io.open(file_path, "w")
        if not file then
          vim.notify("Error: " .. err .. " with code (" .. code .. ")", vim.log.levels.ERROR)
        else
          file:write("return '" .. item.text .. "'")
          file:close()

          vim.notify("Saved colorscheme: " .. item.text, vim.log.levels.INFO)
        end
      end
    end,
    on_close = function(picker)
      if not picker.preview.state.did_pick then
        vim.cmd("hi clear")
        vim.cmd("colorscheme " .. picker.preview.state.colorscheme)
      end
    end,
  })
end, {
  desc = "Find colorschemes (themes)",
})

vim.api.nvim_create_user_command("ClearSavedColorscheme", function()
  local file_path = vim.fn.stdpath("data") .. "/site/lua/color.lua"
  if vim.fn.filereadable(file_path) == 1 then
    if vim.fn.delete(file_path) == 0 then
      vim.notify("Cleared saved colorscheme", vim.log.levels.INFO)
    else
      vim.notify("Failed to clear saved colorscheme: delete operation failed", vim.log.levels.ERROR)
    end
  else
    vim.notify("No saved colorscheme exists", vim.log.levels.INFO)
  end
end, { desc = "Clears the saved colorscheme file" })

-- Headless smoke test: `nvim --headless -u NONE -l tests/smoke.lua`
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
vim.opt.rtp:prepend(root)

local hc = require("hey-computer")
local rewrite = require("hey-computer.rewrite")
local context = require("hey-computer.context")
local telescope = require("hey-computer.telescope")

-- 1. Fence stripping preserves inner code blocks and drops a single outer fence
assert(rewrite.strip_code_fences("```lua\nlocal x = 1\n```\n") == "local x = 1", "basic fence strip failed")
assert(
  rewrite.strip_code_fences("````md\n```lua\nprint(1)\n```\n````\n") == "```lua\nprint(1)\n```",
  "nested fence strip failed"
)
assert(rewrite.strip_code_fences("plain text\n") == "plain text", "plain text strip failed")

-- 2. Context location tag and diagnostic formatting
local tag = context.location_tag({
  filepath = "foo.lua",
  filetype = "lua",
  is_visual = true,
  start_row = 9,
  end_row = 14,
})
assert(tag == "[Neovim: foo.lua:L10-L15 (lua)]", "unexpected tag: " .. tag)

local diags = context.format_diagnostics({
  { lnum = 3, col = 4, severity = vim.diagnostic.severity.ERROR, source = "lua_ls", message = "undefined global" },
})
assert(#diags == 1 and diags[1]:find("L4:5 %[ERROR%] %(lua_ls%)"), "unexpected diag: " .. tostring(diags[1]))

-- 3. Telescope entry & preview formatting
local hit = {
  id = 42,
  created_local = "2026-12-13 12:00",
  profile = "fast",
  lane = "thread",
  request = "How does foo work?",
  answer = "It computes bar.",
}
local entry = telescope.make_entry(hit)
assert(entry.display:find("#42"), "entry display missing turn id")
local preview = telescope.format_preview_lines(hit)
assert(preview[1]:find("Turn #42"), "preview header missing turn id")

-- 4. Setup with an existing executable registers commands cleanly
hc.setup({ cmd = "sh", keymaps = { recall = false } })
assert(vim.fn.exists(":HeyComputerAsk") == 2, "HeyComputerAsk command not registered")
assert(vim.fn.exists(":HeyComputerRecall") == 2, "HeyComputerRecall command not registered")

print("nvim-hey-computer smoke tests passed")

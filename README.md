# nvim-hey-computer

Neovim integration for [hey-computer](https://github.com/m4r1vs/hey-computer): send cursor, visual selection, Treesitter context, LSP diagnostics, or git hunks to your warm `hey-computer` daemon, apply fast in-place rewrites with single-undo atomicity, and search past turns via Telescope FTS5 recall.

## Requirements

- Neovim `>= 0.10` (`vim.system`, `vim.fn.getregion`, `vim.fn.getregionpos`, `vim.uv`)
- [`hey-computer`](https://github.com/m4r1vs/hey-computer) CLI on `PATH`
- Optional:
  - [`telescope.nvim`](https://github.com/nvim-telescope/telescope.nvim) for `<leader>sa` / `:HeyComputerRecall`
  - [`fidget.nvim`](https://github.com/j-hui/fidget.nvim) for inline progress spinners and grouped notifications (falls back to `vim.notify`)
  - [`gitsigns.nvim`](https://github.com/lewis6991/gitsigns.nvim) for hunk-aware `<leader>ag` reviews (falls back to `git diff`)

## Installation (`lazy.nvim`)

```lua
return {
  "m4r1vs/nvim-hey-computer",
  main = "hey-computer",
  event = "VeryLazy",
  cond = function()
    return vim.fn.executable("hey-computer") == 1
  end,
  opts = {},
}
```

## Configuration

All options are optional; calling `require("hey-computer").setup()` uses the defaults below:

```lua
require("hey-computer").setup({
  -- Path or executable name for the hey-computer CLI
  cmd = "hey-computer",
  -- Profile passed to `-p` for in-place rewrites (`<leader>ar`)
  rewrite_profile = "fast",
  -- Best-effort SIGUSR1 wake for `waybar-hey-computer watch` after dispatch
  signal_waybar = true,
  -- Set to `false` to skip user commands
  commands = true,
  -- Set to `false` to disable all default keymaps, or override individual keys
  -- (set an individual entry to `false` to disable just that mapping)
  keymaps = {
    ask = "<leader>aa",
    explain = "<leader>ah",
    diagnose = "<leader>ad",
    rewrite = "<leader>ar",
    followup = "<leader>af",
    ask_background = "<leader>ab",
    review_git = "<leader>ag",
    open_last = "<leader>ao",
    recall = "<leader>sa",
  },
})
```

## Default Keymaps

| Keymap | Mode | Action |
| :--- | :--- | :--- |
| `<leader>aa` | `n`, `x` | Ask Computer with prompt, selection/Treesitter context, and LSP diagnostics |
| `<leader>ah` | `n`, `x` | Explain selection or symbol/context at cursor |
| `<leader>ad` | `n`, `x` | Diagnose & fix active (or buffer) LSP diagnostics |
| `<leader>ar` | `n`, `x` | Rewrite / transform selection or current line in-place (atomic single-undo; supports `v`, `V`, `<C-v>`) |
| `<leader>af` | `n`, `x` | Follow up on the active or latest thread (`--reply-to`) |
| `<leader>ab` | `n`, `x` | Start a detached background thread (`--print-id --new`) |
| `<leader>ag` | `n`, `x` | Review current `gitsigns` hunk, visual selection, or buffer `git diff` |
| `<leader>ao` | `n` | Open last tracked turn (or last answer) in `hey-computer-viewer` |
| `<leader>sa` | `n` | Search past turns in Telescope (`<CR>` insert, `<C-y>` yank, `<C-o>` view, `<C-f>` follow-up, `<C-s>` live FTS5 query, `<C-a>` toggle all lanes) |

## Commands

- `:HeyComputerAsk` — prompt and send current buffer context
- `:HeyComputerRecall [query]` — open Telescope recall picker (optionally pre-queried via SQLite FTS5)
- `:HeyComputerLast` — open the last answer in `hey-computer-viewer`
- `:HeyComputerCancel` — cancel an in-flight in-place rewrite

## Testing

```sh
nvim --headless -u NONE -l tests/smoke.lua
```

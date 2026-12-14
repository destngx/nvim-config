--- Set window-local options.
---@param win number
---@param wo vim.wo|{}|{winhighlight: string|table<string, string>}
local function set_window_local_options(win, wo)
  for k, v in pairs(wo or {}) do
    if k == "winhighlight" and type(v) == "table" then
      local parts = {} ---@type string[]
      for kk, vv in pairs(v) do
        if vv ~= "" then
          parts[#parts + 1] = ("%s:%s"):format(kk, vv)
        end
      end
      v = table.concat(parts, ",")
    end
    vim.api.nvim_set_option_value(k, v, { scope = "local", win = win })
  end
end
return
{
  "folke/snacks.nvim",
  priority = 1000,
  dependencies = { "amansingh-afk/milli.nvim" },
  lazy = false,
  opts = function()
    local splash
    if DestNgxVim.snacks.header.custom then
      splash = require("milli").load({
        module = DestNgxVim.snacks.header.splash,
      })
    else
      splash = require("milli").load({
        splash = DestNgxVim.snacks.header.splash,
      })
    end
    return {
      bigfile = {
        notify = true,             -- show notification when big file detected
        size = 0.08 * 1024 * 1024, -- 0.05MB, at this point, most LSP server performance will be affected
        line_length = 8000,        -- average line length (useful for minified files)
        -- Enable or disable features when big file detected
        ---@param ctx {buf: number, ft:string}
        setup = function(ctx)
          vim.b[ctx.buf].completion = false
          vim.b[ctx.buf].minianimate_disable = true
          vim.b[ctx.buf].minihipatterns_disable = true
          vim.b[ctx.buf].treesitter_context_disable = true

          -- Disable plugins that slow down big files
          vim.schedule(function()
            if vim.fn.exists(":NoMatchParen") ~= 0 then
              vim.cmd([[NoMatchParen]])
            end
            if vim.fn.exists(":SmearCursorToggle") ~= 0 then
              vim.cmd("SmearCursorToggle")
            end
            if vim.fn.exists(":ReactiveStop") ~= 0 then
              vim.cmd("ReactiveStop")
            end
          end)

          -- Set buffer-local options
          vim.bo[ctx.buf].swapfile = false
          vim.bo[ctx.buf].undofile = false

          -- Set window-local options safely
          vim.schedule(function()
            if vim.api.nvim_buf_is_valid(ctx.buf) then
              vim.bo[ctx.buf].syntax = ""
              vim.b[ctx.buf].ts_highlight = false
            end
            local win = vim.fn.bufwinid(ctx.buf)
            if win ~= -1 then
              pcall(set_window_local_options, win, {
                foldmethod = "manual",
                statuscolumn = "",
                conceallevel = 0,
                cursorline = false,
                cursorlineopt = "both",
                number = false,
                relativenumber = false,
                signcolumn = "no",
                spell = false,
                winbar = "",
              })
            end
          end)
        end,
      },
      dashboard = {
        preset = {
          header = table.concat(splash.frames[1], "\n")
          --         header = [[
          -- ████████▄     ▄████████    ▄████████     ███     ███▄▄▄▄      ▄██████▄  ▀████    ▐████▀
          -- ███   ▀███   ███    ███   ███    ███ ▀█████████▄ ███▀▀▀██▄   ███    ███   ███▌   ████▀
          -- ███    ███   ███    █▀    ███    █▀     ▀███▀▀██ ███   ███   ███    █▀     ███  ▐███
          -- ███    ███  ▄███▄▄▄       ███            ███   ▀ ███   ███  ▄███           ▀███▄███▀
          -- ███    ███ ▀▀███▀▀▀     ▀███████████     ███     ███   ███ ▀▀███ ████▄     ████▀██▄
          -- ███    ███   ███    █▄           ███     ███     ███   ███   ███    ███   ▐███  ▀███
          -- ███   ▄███   ███    ███    ▄█    ███     ███     ███   ███   ███    ███  ▄███     ███▄
          -- ████████▀    ██████████  ▄████████▀     ▄████▀    ▀█   █▀    ████████▀  ████       ███▄
          --         ]]
        },
        sections = {
          { section = "header" },
          -- { section = "footer" },
          { icon = DestNgxVim.icons.history, title = "Recent Files", section = "recent_files", limit = 2, indent = 2, padding = 1 },
          -- { section = "startup" },
          -- { pane = 1,                        section = "keys",       gap = 1,                  padding = 1 },
        },
      },
      explorer = { enabled = false },
      indent = { enabled = false },
      input = { relative = "cursor", },
      image = {
        enabled = DestNgxVim.snacks.image,
        doc = {
          inline = false,
          float = false,
        },
      },
      picker = { enabled = true },
      notifier = { enabled = DestNgxVim.plugins.notification.engine == "snacks" },
      quickfile = { enabled = true },
      lazygit = {},
      scope = { enabled = false },

      scroll = { enabled = false }, -- animated jumps feel laggy
      statuscolumn = { enabled = false },
      words = { enabled = false }, -- highlight words under cursor, already have a manual function
      styles = {
        dashboard = {
          -- milli rewrites the header ~30 times a second. Nvim only closes an
          -- undo step for the focused buffer, so while another window has focus
          -- every frame piles into one undo step that 'undolevels' never trims.
          bo = { undolevels = -1 },
        },
      },
    }
  end,
  config = function(_, opts)
    require("snacks").setup(opts)
    if DestNgxVim.snacks.header.custom then
      require("milli").snacks({ module = DestNgxVim.snacks.header.splash, loop = true })
    else
      require("milli").snacks({ splash = DestNgxVim.snacks.header.splash, loop = true })
    end
  end,
}

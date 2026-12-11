-- ╭──────────────────────────────────────────────────────────╮
-- │ Files Nvim should not load (PDF): hand them to the       │
-- │ system viewer and never read them into a buffer, so a    │
-- │ save or autosave cannot overwrite the file on disk.      │
-- ╰──────────────────────────────────────────────────────────╯
local M = {}

local api = vim.api
local TITLE = "Open externally"
local PATTERNS = { "*.pdf", "*.PDF" }

--- Point each window showing `buf` back at its alternate buffer, give the
--- rest the home view, then delete `buf`.
---@param buf integer
local function leave(buf)
  if not api.nvim_buf_is_valid(buf) then
    return
  end
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    local alt = api.nvim_win_call(win, function()
      return vim.fn.bufnr("#")
    end)
    if alt > 0 and alt ~= buf and api.nvim_buf_is_valid(alt) and vim.bo[alt].buflisted then
      api.nvim_win_set_buf(win, alt)
    end
  end
  require("internal.home").replace(buf, { force = true })
end

---@param path string
local function open_external(path)
  local _, err = vim.ui.open(path)
  if err then
    vim.notify(
      ("Could not open %s: %s"):format(vim.fn.fnamemodify(path, ":~:."), err),
      vim.log.levels.ERROR,
      { title = TITLE }
    )
  end
end

function M.setup()
  local group = api.nvim_create_augroup("internal_external_open", { clear = true })

  -- BufReadCmd replaces Nvim's own read, so the bytes never reach the buffer.
  api.nvim_create_autocmd("BufReadCmd", {
    group = group,
    pattern = PATTERNS,
    desc = "Open with the system viewer instead of loading the file",
    callback = function(ev)
      local buf = ev.buf
      vim.bo[buf].buftype = "nofile"
      vim.bo[buf].swapfile = false
      vim.bo[buf].modifiable = false

      open_external(vim.fn.fnamemodify(ev.match, ":p"))

      local function finish()
        vim.schedule(function()
          leave(buf)
        end)
      end
      -- On `nvim file.pdf` the home view is not ready until startup ends.
      if vim.v.vim_did_enter == 1 then
        finish()
      else
        api.nvim_create_autocmd("VimEnter", { group = group, once = true, callback = finish })
      end
    end,
  })
end

return M

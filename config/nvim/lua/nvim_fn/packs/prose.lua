-- Prose pack: longform Markdown & Typst writing.
-- Markdown skips format-on-save (manual <leader>lf only) so prettier never reflows prose.
local M = {}

M.lsp = {
  marksman = {
    bin = "marksman",
    fallback = {
      cmd = { "marksman", "server" },
      filetypes = { "markdown" },
      root_markers = { ".marksman.toml", ".git" },
    },
  },
  tinymist = {
    bin = "tinymist",
    fallback = {
      cmd = { "tinymist" },
      filetypes = { "typst" },
      root_markers = { "typst.toml", ".git" },
    },
    config = {
      settings = {
        formatterMode = "typstyle",
      },
    },
  },
  texlab = {
    bin = "texlab",
  },
}

M.formatters = {
  markdown = { "prettierd", "prettier", stop_after_first = true },
  typst = { "typstyle" },
}

M.format_on_save_skip = {
  markdown = true,
}

function M.setup(_cfg)
  -- Closing a render-markdown preview split must not leave the source buffer rendered.
  local group = vim.api.nvim_create_augroup("nvim_fn_markdown_preview", { clear = true })
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    callback = function(args)
      if vim.bo[args.buf].buftype == "nofile" and vim.bo[args.buf].filetype == "markdown" then
        vim.schedule(function()
          if vim.bo.buftype == "" and vim.bo.filetype == "markdown" then
            local ok, rm = pcall(require, "render-markdown")
            if ok then
              rm.buf_disable()
            end
          end
        end)
      end
    end,
  })
end

return M

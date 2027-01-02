if vim.fn.executable("ccache") == 1 then
  vim.fn.setenv("CMAKE_C_COMPILER_LAUNCHER", "ccache")
  vim.fn.setenv("CMAKE_CXX_COMPILER_LAUNCHER", "ccache")
end

vim.keymap.set("n", "<leader>ch", function()
  require("nvim_fn.packs.cpp").switch_source_header()
end, { buffer = true, silent = true, desc = "C++: switch source/header" })

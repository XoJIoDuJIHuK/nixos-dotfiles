return {
  "kndndrj/nvim-dbee",
  dependencies = {
    "MunifTanjim/nui.nvim",
  },
  build = function()
    require("dbee").install()
  end,
  config = function()
    require("dbee").setup({
      -- optional custom sources/keymaps
    })
  end,
  keys = {
    { "<leader>I", function() require("dbee").toggle() end, desc = "Toggle DBee" },
  },
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "TSUpdate",
        callback = function()
          local info = require("nvim-treesitter.parsers").odin.install_info
          info.url = "https://github.com/BradLewis/tree-sitter-odin"
          info.revision = "91ecbcc509a171b5f77cf41630a60918bb0ca1e5"
        end,
      })
    end,
    opts = function(_, opts)
      opts.ignore_install = { "help" }

      if type(opts.ensure_installed) == "table" then
        vim.list_extend(opts.ensure_installed, {
          -- defaults
          "vim",
          "lua",

          -- webdev
          "html",
          "css",
          "javascript",
          "typescript",

          -- systems
          "odin",
          "rust",
          "c",
          "cpp",
          "go",

          -- gamedev
          "godot_resource",
          "gdscript",

          -- config
          "json",
          "yaml",
          "toml",

          -- shell
          "nu",
        })
      end
    end,
  },
}

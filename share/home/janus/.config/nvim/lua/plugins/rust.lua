return {
  -- LazyVim 的 mason 自动接管：mason 装了什么 LSP 就自动 enable 什么
  -- （automatic_enable）。rust_analyzer 必须进排除名单，
  -- 否则和下面 rustaceanvim 双开，gd 蹦两条重复跳转选项
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        rust_analyzer = { enabled = false },
      },
    },
  },
  {
    "mrcjkb/rustaceanvim",
    version = "^5",
    dependencies = {
      "neovim/nvim-lspconfig",
      "nvim-treesitter/nvim-treesitter",
    },
  config = function()
    -- rust-analyzer 由 rustaceanvim 自己启动（带 inlay hints 等）
    -- 千万不要在这里再 vim.lsp.enable("rust_analyzer")：
    -- 那会双开两个 client，gd 蹦两条重复跳转选项

    -- 自动格式化
    local format_sync_grp = vim.api.nvim_create_augroup("RustFormat", {})
    vim.api.nvim_create_autocmd("BufWritePre", {
      pattern = "*.rs",
      callback = function()
        vim.lsp.buf.format({ async = false })
      end,
      group = format_sync_grp,
    })

    -- Rustaceanvim 配置
    -- rustfmt 不钉 edition：它会自动读项目 Cargo.toml（vnt 是 2024）
    vim.g.rustaceanvim = {}
  end,
    event = { "BufReadPre", "BufNewFile" },
    ft = { "rust", "rs" },
  },
}

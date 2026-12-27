return {
  "mason-org/mason-lspconfig.nvim", -- 主插件，负责桥接 mason 和 lspconfig
  dependencies = {
    "neovim/nvim-lspconfig", -- LSP 配置核心
    "mason-org/mason.nvim", -- LSP/Debuggers/Linters 管理器 (需要单独配置和安装)
    "p00f/clangd_extensions.nvim", -- 可选扩展
  },
  config = function()
    require("mason-lspconfig").setup({
      ensure_installed = { "clangd" }, -- 确保 clangd 已通过 mason 安装
      handlers = {
        clangd = function()
          local clangd_bin = vim.fn.stdpath("data") .. "/mason/bin/clangd"
          if vim.fn.executable(clangd_bin) == 0 then
            clangd_bin = vim.fn.exepath("clangd")
          end
          require("lspconfig").clangd.setup({
            cmd = {
              clangd_bin,
              "--query-driver=/usr/bin/*", -- 盘问真实编译器(含 arm-none-eabi-gcc)拿头文件路径
              "--background-index",
            },
            filetypes = { "c", "cpp", "objc", "objcpp" },
          })
        end,
        -- 你可以为其他 LSP 服务器添加处理程序
      },
    })

    -- LSP 跳转键位（Neovim 0.11 默认只有 K/grr/gra/grn；gd 是 Vim 古董动作，认不到 LSP）
    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("LspKeys", {}),
      callback = function(args)
        local b = { buffer = args.buf, silent = true }
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, b) -- 定义
        vim.keymap.set("n", "gD", vim.lsp.buf.declaration, b) -- 声明
        vim.keymap.set("n", "gr", vim.lsp.buf.references, b) -- 引用
        vim.keymap.set("n", "gi", vim.lsp.buf.implementation, b) -- 实现
      end,
    })

    -- 格式化配置 (与之前相同)
    local format_sync_grp = vim.api.nvim_create_augroup("CppFormat", {})
    vim.api.nvim_create_autocmd("BufWritePre", {
      pattern = { "*.c", "*.cpp", "*.cc", "*.cxx", "*.h", "*.hpp", "*.hxx" },
      callback = function()
        -- 必须同步：BufWritePre 里 async 会把格式化落在保存之后，错位改 buffer 导致全红
        vim.lsp.buf.format({ async = false, timeout_ms = 3000 })
      end,
      group = format_sync_grp,
    })
  end,
  event = { "BufReadPre", "BufNewFile" },
  ft = { "c", "cpp", "objc", "objcpp" },
  -- mason-lspconfig 通常不需要 build
  -- build = nil,
}

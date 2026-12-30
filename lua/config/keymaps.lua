local map = vim.keymap.set
local opts = { noremap = true, silent = true }
map("n", "<leader>cs", "<cmd>AerialToggle!<CR>")

map("n", "<S-l>", vim.cmd.bnext, opts)
map("n", "<tab>", vim.cmd.bnext, opts)
-- map("n", "<tab>", function()
--     require("nvchad.tabufline").next()
-- end, { desc = "buffer goto next" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("n", "<leader>qq", ":q<CR>", { desc = "Quit" })
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w!<cr><esc>", { desc = "Save File" })
-- Diagnostic keymaps
map("n", "<leader>xq", vim.diagnostic.setloclist, { desc = "Open diagnostic Quickfix list" })
map("n", "{q", vim.cmd.cprev, { desc = "Previous Quickfix" })
map("n", "}q", vim.cmd.cnext, { desc = "Next Quickfix" })
-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.

map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
-- map("n", "<leader>fb", vim.lsp.buf.format, { desc = "Format Buffer" })
-- map("n", "K", vim.lsp.buf.hover({ border = "single", max_height = 25, max_width = 120 }), { desc = "Hover" })
map("n", "K", function()
    vim.lsp.buf.hover({
        -- border = "none",
        max_height = 40,
        max_width = 90,
        wrap = true,
        wrap_at = 90,
        close_events = { "CursorMoved", "BufLeave", "WinLeave", "LSPDetach" },
    })
end)
map("n", "<C-k>", vim.lsp.buf.signature_help)
map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code Action" })
if vim.lsp.inlay_hint then
    Snacks.toggle.inlay_hints():map("<leader>uh")
end

map("v", "J", ":m '>+1<CR>gv=gv", opts)
map("v", "K", ":m '<-2<CR>gv=gv", opts)

-- map("n", "<leader>cx", ":Copilot disable<CR>", opts)
-- map("n", "<leader>cz", ":Copilot enable<CR>", opts)
map("n", "<leader>tt", function()
    require("nvchad.themes").open()
end, { desc = "NvChad Themes" })

map("n", "<leader>t-", function()
    require("nvchad.term").new({
        pos = "sp",
        id = "Term",
        cmd = function()
            local path = "cd " .. vim.fn.expand("%:p:h")
            return path
        end,
    })
end, { desc = "Terminal new horizontal" })

map("n", "<leader>cc", function()
    require("nvchad.term").runner({
        pos = "sp",
        id = "Runner",
        clear_cmd = false,
        cmd = function()
            local esc = vim.fn.shellescape
            local file = vim.fn.expand("%:p") -- ruta completa del archivo
            local dir = vim.fn.expand("%:p:h") -- su carpeta
            local fileNoExt = vim.fn.expand("%:t:r") -- su nombre sin extensión

            -- buscar la línea "package ...;"
            local root, class = dir, fileNoExt
            for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
                local pkg = line:match("^%s*package%s+([%w_%.]+)%s*;")
                if pkg then
                    -- subir una carpeta por cada parte del paquete
                    for _ in pkg:gmatch("[^%.]+") do
                        root = vim.fn.fnamemodify(root, ":h")
                    end
                    class = pkg .. "." .. fileNoExt
                    break
                end
            end

            local ft_cmds = {
                python = "cd " .. esc(dir) .. " && python3 " .. esc(file),
                cpp = "cd " .. esc(dir) .. " && g++ -o out " .. esc(file) .. " && ./out",
                java = "cd " .. esc(root) .. " && javac -d out -sourcepath . " .. esc(file) .. " && java -cp out " .. class,
                -- lua = "cd $dir && lua $fileName",
                -- typescript = "deno run",
                -- rust = "cd $dir && rustc $fileName && $dir/$fileNameWithoutExt",
                -- javascript = "node $dir/$fileName",
                -- scss = "sass &dir/$fileName $dir/$fileNameWithoutExt.css",
            }

            return ft_cmds[vim.bo.ft]
        end,
    })
end, { desc = "CodeRunner Terminal" })

map("n", "<leader>tc", "<cmd>NvCheatsheet<cr>", { desc = "Cheatsheet" })

-- lazy
map("n", "<leader>L", "<cmd>Lazy<cr>", { desc = "Lazy" })
map("n", "<leader>l", "<cmd>:checkhealth vim.lsp<cr>", { desc = "Lsp Info" })
map("n", "<leader>cm", "<cmd>Mason<cr>", { desc = "Mason" })

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows

--  See `:help wincmd` for a list of all window commands
map("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
map("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
map("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
map("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })

--windows
map("n", "<leader>db", "<cmd>lua Snacks.bufdelete() <CR>", { desc = "Delete Buffer", remap = true })
map("n", "<leader>dw", "<C-W>c", { desc = "Delete Window", remap = true })
-- map("n", "<leader>w", "<c-w>", { desc = "Windows", remap = true })
map("n", "<leader>-", "<C-W>s", { desc = "Split Window Below", remap = true })
map("n", "<leader>|", "<C-W>v", { desc = "Split Window Right", remap = true })

-- Code Runner
local function run_cmd()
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
        -- lua = "cd " .. esc(dir) .. " && lua " .. esc(file),
        -- typescript = "cd " .. esc(dir) .. " && deno run " .. esc(file),
        -- rust = "cd " .. esc(dir) .. " && rustc " .. esc(file) .. " && " .. esc(dir .. "/" .. fileNoExt),
        -- javascript = "cd " .. esc(dir) .. " && node " .. esc(file),
        -- scss = "cd " .. esc(dir) .. " && sass " .. esc(file) .. " " .. esc(dir .. "/" .. fileNoExt .. ".css"),
    }
    return ft_cmds[vim.bo.ft]
end

local function runner(pos)
    return function()
        require("nvchad.term").runner({
            pos = pos,
            id = "Runner_" .. pos,
            clear_cmd = false,
            cmd = run_cmd,
        })
    end
end

local map = vim.keymap.set

map("n", "<leader>cc", runner("sp"), { desc = "CodeRunner horizontal" })
map("n", "<leader>cv", runner("vsp"), { desc = "CodeRunner vertical" })

--deshabilita los colores de sintaxis de los lenguajes y usa treesitter por defecto
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client then
            client.server_capabilities.semanticTokensProvider = nil
        end
    end,
})

-- Mueve las ventanas de ayuda a un split vertical a la derecha
vim.api.nvim_create_autocmd("FileType", {
    pattern = "help",
    command = "wincmd L",
})

-- local group = vim.api.nvim_create_augroup("CompetitestUI", { clear = true })
--
-- local function is_competitest_buffer(buf)
--     return pcall(vim.api.nvim_buf_get_var, buf, "competitest_title")
-- end
--
-- vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
--     group = group,
--     callback = function()
--         local buf = vim.api.nvim_get_current_buf()
--
--         if is_competitest_buffer(buf) then
--             -- 🔥 activar statusline por split
--             vim.o.laststatus = 2
--
--             local ok, title = pcall(vim.api.nvim_buf_get_var, buf, "competitest_title")
--
--             if ok then
--                 local map = {
--                     tc = "Testcases",
--                     si = "Input",
--                     so = "Output",
--                     eo = "Expected Output",
--                     se = "Error",
--                 }
--
--                 local label = map[title] or title
--
--                 -- 🔥 statusline minimalista
--                 vim.opt_local.statusline = "%=%#Title# " .. label .. " %="
--             end
--         else
--             -- 🔎 verificar si aún hay ventanas de competitest
--             for _, win in ipairs(vim.api.nvim_list_wins()) do
--                 local b = vim.api.nvim_win_get_buf(win)
--                 if is_competitest_buffer(b) then
--                     return -- aún hay → no cambiar
--                 end
--             end
--
--             -- 🔥 volver a global
--             vim.o.laststatus = 3
--         end
--     end,
-- })
--  See `:help lua-guide-autocommands`
vim.fn.sign_define("DebugPrintMark", {
    text = "◆", -- icono que quieras
    texthl = "Comment", -- color
    numhl = "",
    linehl = "",
})

--return to last edit position when opening fikes
vim.api.nvim_create_autocmd("BufReadPost", {
    desc = "Return to last edit position when opening files",
    group = vim.api.nvim_create_augroup("kickstart-return-to-last-edit", { clear = true }),
    callback = function()
        local last_pos = vim.api.nvim_buf_get_mark(0, '"')
        if last_pos[1] > 0 then
            vim.api.nvim_win_set_cursor(0, last_pos)
        end
    end,
})
-- Función para saltar al n-ésimo buffer en la lista
-- local function goto_nth_buffer(n)
--     -- Obtener buffers válidos (cargados y listados)
--     local valid_buffers = {}
--     for _, buf in ipairs(vim.api.nvim_list_bufs()) do
--         if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buflisted and vim.fn.buflisted(buf) == 1 then
--             table.insert(valid_buffers, buf)
--         end
--     end
--
--     -- Ordenar por ID de buffer
--     table.sort(valid_buffers)
--
--     -- Saltar al buffer en posición n
--     if valid_buffers[n] then
--         vim.api.nvim_set_current_buf(valid_buffers[n])
--     else
--         print("Buffer #" .. n .. " no disponible")
--     end
-- end
--
-- -- Crear autocomandos para los atajos
-- for i = 1, 9 do
--     vim.keymap.set("n", "<A-" .. i .. ">", function()
--         goto_nth_buffer(i)
--     end, { desc = "Ir al buffer " .. i })
-- end

-- Atajo para el décimo buffer (Alt+0)
-- vim.keymap.set('n', '<A-0>', function()
--     goto_nth_buffer(10)
-- end, {desc = "Ir al buffer 10"})
-- Buffers in numeral 1-9
-- for i = 1, 9, 1 do
--     vim.keymap.set("n", string.format("<A-%s>", i), function()
--         vim.api.nvim_set_current_buf(vim.t.bufs[i])
--     end)
-- end
-- Highlight when yanking (copying) text
-- highlight when yank text
--
-- require("nvconfig").base46.theme = "everforest"

vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
    callback = function()
        -- vim.highlight.on_yank()
        vim.hl.on_yank()
    end,
})

--LspProgress
--
---@type table<number, {token:lsp.ProgressToken, msg:string, done:boolean}[]>
local progress = vim.defaulttable()
vim.api.nvim_create_autocmd("LspProgress", {
    ---@param ev {data: {client_id: integer, params: lsp.ProgressParams}}
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        local value = ev.data.params.value --[[@as {percentage?: number, title?: string, message?: string, kind: "begin" | "report" | "end"}]]
        if not client or type(value) ~= "table" then
            return
        end
        local p = progress[client.id]

        for i = 1, #p + 1 do
            if i == #p + 1 or p[i].token == ev.data.params.token then
                p[i] = {
                    token = ev.data.params.token,
                    msg = ("[%3d%%] %s%s"):format(
                        value.kind == "end" and 100 or value.percentage or 100,
                        value.title or "",
                        value.message and (" **%s**"):format(value.message) or ""
                    ),
                    done = value.kind == "end",
                }
                break
            end
        end

        local msg = {} ---@type string[]
        progress[client.id] = vim.tbl_filter(function(v)
            return table.insert(msg, v.msg) or not v.done
        end, p)

        local spinner = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }
        vim.notify(table.concat(msg, "\n"), "info", {
            id = "lsp_progress",
            title = client.name,
            opts = function(notif)
                notif.icon = #progress[client.id] == 0 and " " or spinner[math.floor(vim.uv.hrtime() / (1e6 * 80)) % #spinner + 1]
            end,
        })
    end,
})

-- close some filetypes with <q>

local function augroup(name)
    return vim.api.nvim_create_augroup("lazyvim_" .. name, { clear = true })
end

vim.api.nvim_create_autocmd("FileType", {
    group = augroup("close_with_q"),
    pattern = {
        "PlenaryTestPopup",
        "grug-far",
        "help",
        "lspinfo",
        "notify",
        "qf",
        "spectre_panel",
        "startuptime",
        "tsplayground",
        "neotest-output",
        "checkhealth",
        "neotest-summary",
        "neotest-output-panel",
        "dbout",
        "gitsigns.blame",
    },
    callback = function(event)
        vim.bo[event.buf].buflisted = false
        vim.keymap.set("n", "q", "<cmd>close<cr>", {
            buffer = event.buf,
            silent = true,
            desc = "Quit buffer",
        })
    end,
})

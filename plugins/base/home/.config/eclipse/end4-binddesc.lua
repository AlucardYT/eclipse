-- Descrições dos atalhos para o cheatsheet do end-4 (Super + /).
-- O cheatsheet lê `hyprctl binds -j` e só mostra binds com descrição "Categoria: texto".
-- Como ~/.config/hypr é gerenciado pelo Caelestia, em vez de editar keybinds.lua
-- este módulo envolve hl.bind (carregado via hypr-vars.lua, antes dos keybinds)
-- e anexa a descrição de acordo com a tecla.

local by_var = {
    -- Apps
    kbTerminal                 = "Apps: Terminal",
    kbBrowser                  = "Apps: Navegador",
    kbEditor                   = "Apps: Editor de código",
    kbFileExplorer             = "Apps: Gerenciador de arquivos",
    kbAudioSettings            = "Apps: Configurações de áudio",

    -- Shell
    kbLauncher                 = "Shell: Abrir launcher",
    kbSession                  = "Shell: Menu de sessão",
    kbShowSidebar              = "Shell: Barra lateral",
    kbShowAssistant            = "Shell: Assistente (IA, tradutor, mídia, telefone)",
    kbClearNotifs              = "Shell: Limpar notificações",
    kbShowPanels               = "Shell: Mostrar painéis",
    kbLock                     = "Shell: Bloquear tela",
    kbSleep                    = "Shell: Suspender",
    kbClipboard                = "Shell: Histórico da área de transferência",
    kbClipboardDel             = "Shell: Apagar item do histórico",
    kbEmoji                    = "Shell: Seletor de emoji",

    -- Janelas
    kbCloseWindow              = "Janelas: Fechar",
    kbWindowFullscreen         = "Janelas: Tela cheia",
    kbWindowBorderedFullscreen = "Janelas: Maximizar",
    kbToggleWindowFloating     = "Janelas: Alternar flutuante",
    kbPinWindow                = "Janelas: Fixar em todos os workspaces",
    kbWindowPip                = "Janelas: Picture-in-picture",
    kbCenterWindow             = "Janelas: Centralizar",
    kbNormalizeWindow          = "Janelas: Tamanho padrão e centralizar",
    kbMoveWindow               = "Janelas: Mover (segurar)",
    kbResizeWindow             = "Janelas: Redimensionar (segurar)",
    kbWindowIncreaseWidth      = "Janelas: Aumentar largura",
    kbWindowDecreaseWidth      = "Janelas: Diminuir largura",
    kbWindowIncreaseHeight     = "Janelas: Aumentar altura",
    kbWindowDecreaseHeight     = "Janelas: Diminuir altura",
    kbWindowCycleNext          = "Janelas: Próxima janela",
    kbToggleGroup              = "Janelas: Agrupar/desagrupar",
    kbUngroup                  = "Janelas: Tirar do grupo",
    kbWindowGroupCycleNext     = "Janelas: Próxima no grupo",

    -- Workspaces
    kbNextWs                   = "Workspaces: Próximo",
    kbPrevWs                   = "Workspaces: Anterior",
    kbMoveWinToWsNext          = "Workspaces: Mover janela para o próximo",
    kbMoveWinToWsPrev          = "Workspaces: Mover janela para o anterior",
    kbSpecialWs                = "Workspaces: Workspace especial",
    kbMoveWinToWsSpecial       = "Workspaces: Mover janela para o especial",
    kbMusicWs                  = "Workspaces: Música",
    kbCommunicationWs          = "Workspaces: Comunicação",
    kbTodoWs                   = "Workspaces: Tarefas",
    kbSystemMonitorWs          = "Workspaces: Monitor do sistema",

    -- Utilitários
    kbScreenshot               = "Utilitários: Captura de tela",
    kbScreenshotFreeze         = "Utilitários: Captura de região (congelada)",
    kbScreenshotRegion         = "Utilitários: Captura de região",
    kbRecord                   = "Utilitários: Gravar tela",
    kbRecordSound              = "Utilitários: Gravar tela com som",
    kbRecordRegion             = "Utilitários: Gravar região",
    kbColorPicker              = "Utilitários: Conta-gotas",

    -- Mídia
    kbMediaToggle              = "Mídia: Play/pause",
    kbMediaNext                = "Mídia: Próxima faixa",
    kbMediaPrev                = "Mídia: Faixa anterior",
    kbVolumeMute               = "Mídia: Mudo",
}

local function normalise(key)
    return (key:gsub("%s+", ""):lower())
end

local map

local function build_map()
    local vars = require("variables")
    map = {}

    local function add(keys, desc)
        if type(keys) == "table" then
            for _, k in pairs(keys) do add(k, desc) end
        elseif type(keys) == "string" and keys:match("%S") then
            -- O primeiro atalho de cada lista é o que aparece no cheatsheet
            map[normalise(keys)] = map[normalise(keys)] or desc
        end
    end

    for var, desc in pairs(by_var) do
        local keys = vars[var]
        -- Só a primeira tecla de cada lista, para não poluir o cheatsheet
        if type(keys) == "table" then keys = keys[1] end
        add(keys, desc)
    end

    -- Workspaces numéricos (o cheatsheet agrupa 1..0 como <Number>)
    for i = 1, 10 do
        local k = i % 10
        add(vars.kbGoToWs .. " + " .. k, "Workspaces: Ir para workspace " .. i)
        add(vars.kbMoveWinToWs .. " + " .. k, "Workspaces: Mover janela para workspace " .. i)
    end

    -- Direções (agrupadas como <Direction>)
    for _, dir in ipairs({ "left", "right", "up", "down" }) do
        add("SUPER + " .. dir, "Janelas: Focar " .. dir)
        add("SUPER + SHIFT + " .. dir, "Janelas: Mover " .. dir)
    end
end

local bind = hl.bind
hl.bind = function(key, action, opts)
    if not map then build_map() end

    local desc = type(key) == "string" and map[normalise(key)]
    if desc and not (type(opts) == "table" and (opts.description or opts.desc)) then
        local copy = {}
        if type(opts) == "table" then
            for k, v in pairs(opts) do copy[k] = v end
        end
        copy.description = desc
        opts = copy
    end

    return bind(key, action, opts)
end

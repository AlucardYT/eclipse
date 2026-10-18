require("end4-binddesc")

return {
    -- Apps
    fileExplorer               = "dolphin",

    -- Touchpad
    touchpadDisableTyping      = false,

    -- Blur
    blurEnabled                = true,
    blurSpecialWs              = true,
    blurPopups                 = true,
    blurInputMethods           = true,
    blurSize                   = 9,
    blurPasses                 = 2,
    blurXray                   = false,

    -- Shadow
    shadowEnabled              = true,
    shadowRange                = 21,
    shadowRenderPower          = 4,

    -- Gaps
    workspaceGaps              = 20,

    -- Window styling
    windowOpacity              = 0.92,
    windowBorderSize           = 2,

    -- Misc
    cursorTheme                = "W11-Dynamic",
    cursorSize                 = 33,
    sleepGestureCmd            = "systemctl suspend", -- sem hibernação (zram): suspend-then-hibernate falhava,

    -- Custom
    kbScreenshot               = "", -- Print abre a barra de captura (hypr-user.lua),
    kbRecord                   = "", -- Ctrl+Alt+R grava com som (hypr-user.lua),
    kbEmoji                    = "", -- Super+. abre o seletor de emoji do shell (hypr-user.lua),
}

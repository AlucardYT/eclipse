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
    blurSize                   = 10,
    blurPasses                 = 2,
    blurXray                   = false,

    -- Shadow
    shadowEnabled              = true,
    shadowRange                = 30,
    shadowRenderPower          = 3,

    -- Gaps
    workspaceGaps              = 20,

    -- Window styling
    windowOpacity              = 0.88,
    windowRounding             = 15,
    windowBorderSize           = 2,

    -- Misc
    cursorTheme                = "W11-Dynamic",
    cursorSize                 = 30,
    sleepGestureCmd            = "systemctl suspend", -- sem hibernação (zram): suspend-then-hibernate falhava,

    -- Custom
    kbScreenshot               = "", -- Print abre a barra de captura (hypr-user.lua),
    kbRecord                   = "", -- Ctrl+Alt+R grava com som (hypr-user.lua),
    kbEmoji                    = "", -- Super+. abre o seletor de emoji do shell (hypr-user.lua),
}

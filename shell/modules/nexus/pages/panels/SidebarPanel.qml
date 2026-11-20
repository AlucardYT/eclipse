pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.components.controls
import qs.modules.nexus.common
import qs.services
import qs.utils
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Barra lateral")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.large

        SectionHeader {
            first: true
            text: Tr.tr("Geral")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Ativado")
            configNode: root.targetConfig.sidebar
            propertyName: "enabled"
            checked: root.targetConfig.sidebar.enabled
            onToggled: {
                root.targetConfig.sidebar.enabled = checked;
                root.targetConfig.save();
            }
        }

        StepperRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            last: true
            label: Tr.tr("Distância para arrastar")
            subtext: Tr.tr("Pixels arrastados até a barra lateral abrir")
            configNode: root.targetConfig.sidebar
            propertyName: "dragThreshold"
            value: root.targetConfig.sidebar.dragThreshold
            from: 0
            to: 200
            stepSize: 5
            onMoved: v => {
                root.targetConfig.sidebar.dragThreshold = v;
                root.targetConfig.save();
            }
        }

        // Visual estilo ii (extras.json)
        SectionHeader {
            text: Tr.tr("Painel")
        }

        SelectRow {
            Layout.fillWidth: true
            first: true
            label: Tr.tr("Banner do topo")
            subtext: ShellExtras.sidebarBanner === "custom" && ShellExtras.sidebarBannerPath
                ? Paths.shortenHome(ShellExtras.sidebarBannerPath)
                : Tr.tr("Segue o wallpaper atual (troque pelo botão no canto do banner)")
            readonly property list<MenuItem> items: [
                MenuItem { text: Tr.tr("Wallpaper") },
                MenuItem { text: Tr.tr("Personalizado") }
            ]
            menuItems: items
            active: ShellExtras.sidebarBanner === "custom" ? items[1] : items[0]
            onSelected: item => ShellExtras.sidebarBanner = items.indexOf(item) === 1 ? "custom" : "wallpaper"
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            text: Tr.tr("Controles rápidos")
            subtext: Tr.tr("Brilho, volume, rede, áudio, manter acordado e atalhos no topo do painel")
            checked: ShellExtras.sidebarQuick
            onToggled: ShellExtras.sidebarQuick = checked
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            last: true
            text: Tr.tr("Calendário")
            subtext: Tr.tr("Calendário recolhível embaixo das notificações")
            checked: ShellExtras.sidebarCalendar
            onToggled: ShellExtras.sidebarCalendar = checked
        }

        // News
        SectionHeader {
            text: Tr.tr("Notícias")
        }

        ToggleRow {
            Layout.fillWidth: true
            first: true
            last: true
            text: Tr.tr("Mostrar aba de notícias")
            subtext: Tr.tr("Mostrar a aba de notícias do Arch Linux na barra lateral")
            configNode: root.targetConfig.sidebar
            propertyName: "showNews"
            checked: root.targetConfig.sidebar.showNews !== false
            onToggled: {
                root.targetConfig.sidebar.showNews = checked;
                root.targetConfig.save();
            }
        }

        // AI Assistant
        SectionHeader {
            text: Tr.tr("Assistente de IA")
        }

        ToggleRow {
            Layout.fillWidth: true
            first: true
            text: Tr.tr("Ativar assistente")
            subtext: Tr.tr("Mostrar o assistente de IA na barra lateral")
            configNode: root.targetConfig.ai
            propertyName: "enableOllama"
            checked: root.targetConfig.ai.enableOllama
            onToggled: {
                root.targetConfig.ai.enableOllama = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            text: Tr.tr("Permitir uso de ferramentas")
            subtext: Tr.tr("Permitir que o assistente pesquise na web, tire capturas de tela etc.")
            configNode: root.targetConfig.ai
            propertyName: "enableCelestialMode"
            checked: root.targetConfig.ai.enableCelestialMode
            onToggled: {
                root.targetConfig.ai.enableCelestialMode = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Ativar OpenRouter")
            subtext: Tr.tr("Usar modelos na nuvem pela API do OpenRouter")
            configNode: root.targetConfig.ai
            propertyName: "enableOpenRouter"
            checked: root.targetConfig.ai.enableOpenRouter
            onToggled: {
                root.targetConfig.ai.enableOpenRouter = checked;
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            label: Tr.tr("Chave de API do OpenRouter")
            subtext: Tr.tr("Chave usada nas requisições ao OpenRouter")
            value: root.targetConfig.ai.openRouterApiKey
            placeholderText: "sk-or-..."
            onEditingFinished: value => {
                root.targetConfig.ai.openRouterApiKey = value;
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            label: Tr.tr("Modelo do OpenRouter")
            subtext: Tr.tr("ID do modelo usado quando o provedor OpenRouter está ativo")
            value: root.targetConfig.ai.openRouterModel
            placeholderText: "openrouter/auto"
            onEditingFinished: value => {
                root.targetConfig.ai.openRouterModel = value || "openrouter/auto";
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Ativar OpenClaw")
            subtext: Tr.tr("Usar um gateway OpenClaw local como backend do assistente")
            configNode: root.targetConfig.ai
            propertyName: "enableOpenClaw"
            checked: root.targetConfig.ai.enableOpenClaw
            onToggled: {
                root.targetConfig.ai.enableOpenClaw = checked;
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            label: Tr.tr("URL do gateway OpenClaw")
            subtext: Tr.tr("URL base do gateway OpenClaw")
            value: root.targetConfig.ai.openClawUrl
            placeholderText: "http://127.0.0.1:18789"
            onEditingFinished: value => {
                root.targetConfig.ai.openClawUrl = value || "http://127.0.0.1:18789";
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            label: Tr.tr("Token do OpenClaw")
            subtext: Tr.tr("Token do gateway usado na autenticação")
            value: root.targetConfig.ai.openClawToken
            placeholderText: Tr.tr("Token do gateway")
            onEditingFinished: value => {
                root.targetConfig.ai.openClawToken = value;
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            last: true
            label: Tr.tr("Modelo do OpenClaw")
            subtext: Tr.tr("ID do modelo usado quando o provedor OpenClaw está ativo")
            value: root.targetConfig.ai.openClawModel
            placeholderText: "openclaw/default"
            onEditingFinished: value => {
                root.targetConfig.ai.openClawModel = value || "openclaw/default";
                root.targetConfig.save();
            }
        }

        // Claude (Anthropic) — configurações em ~/.config/eclipse/claude.json
        SectionHeader {
            text: Tr.tr("Claude (Anthropic)")
        }

        ToggleRow {
            Layout.fillWidth: true
            first: true
            text: Tr.tr("Ativar Claude")
            subtext: Tr.tr("Converse com o Claude no painel do assistente (Super+A)")
            checked: ClaudeConfig.enabled
            onToggled: ClaudeConfig.set("enabled", checked)
        }

        SelectRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Conexão")
            subtext: ClaudeConfig.useSubscription
                ? Tr.tr("Usa o Claude Code logado na sua assinatura Pro/Max (sem chave, sem custo extra)")
                : Tr.tr("Usa a API da Anthropic com chave (pago por token)")
            readonly property list<MenuItem> items: [
                MenuItem { text: Tr.tr("Assinatura (Claude Code)") },
                MenuItem { text: Tr.tr("Chave de API") }
            ]
            menuItems: items
            active: ClaudeConfig.useSubscription ? items[0] : items[1]
            onSelected: item => ClaudeConfig.set("authMode", items.indexOf(item) === 1 ? "api" : "subscription")
        }

        TextFieldRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            visible: !ClaudeConfig.useSubscription
            label: Tr.tr("Chave de API da Anthropic")
            subtext: ClaudeConfig.apiKey ? Tr.tr("Salvo em ~/.config/eclipse/claude.json")
                : Quickshell.env("ANTHROPIC_API_KEY") ? Tr.tr("Usando a ANTHROPIC_API_KEY do ambiente")
                : Tr.tr("Crie uma em console.anthropic.com")
            value: ClaudeConfig.apiKey
            placeholderText: "sk-ant-..."
            Component.onCompleted: field.echoMode = TextInput.Password
            onEditingFinished: value => ClaudeConfig.set("apiKey", value.trim())
        }

        TextFieldRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Modelo do Claude")
            subtext: Tr.tr("ID do modelo, ex.: claude-opus-5-5, claude-sonnet-5-5, claude-haiku-5-5")
            value: ClaudeConfig.model
            placeholderText: "claude-opus-5-5"
            onEditingFinished: value => ClaudeConfig.set("model", value.trim() || "claude-opus-5-5")
        }

        SelectRow {
            id: claudeEffort

            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            last: true
            label: Tr.tr("Esforço")
            subtext: Tr.tr("Quanto o Claude pensa antes de responder (mais = mais lento e gasta mais)")
            readonly property list<MenuItem> items: [
                MenuItem { text: Tr.tr("Baixo") },
                MenuItem { text: Tr.tr("Médio") },
                MenuItem { text: Tr.tr("Alto") },
                MenuItem { text: Tr.tr("Muito alto") },
                MenuItem { text: Tr.tr("Máx.") }
            ]
            menuItems: items
            active: items[ClaudeConfig.efforts.indexOf(ClaudeConfig.effort)] ?? items[1]
            onSelected: item => {
                const idx = items.indexOf(item);
                if (idx !== -1)
                    ClaudeConfig.set("effort", ClaudeConfig.efforts[idx]);
            }
        }
    }
}

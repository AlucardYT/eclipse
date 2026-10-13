pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.modules.nexus.common
import qs.services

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
            text: qsTr("Ativado")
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
            label: qsTr("Distância para arrastar")
            subtext: qsTr("Pixels arrastados até a barra lateral abrir")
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

        // News
        SectionHeader {
            text: qsTr("Notícias")
        }

        ToggleRow {
            Layout.fillWidth: true
            first: true
            last: true
            text: qsTr("Mostrar aba de notícias")
            subtext: qsTr("Mostrar a aba de notícias do Arch Linux na barra lateral")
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
            text: qsTr("Assistente de IA")
        }

        ToggleRow {
            Layout.fillWidth: true
            first: true
            text: qsTr("Ativar assistente")
            subtext: qsTr("Mostrar o assistente de IA na barra lateral")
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
            text: qsTr("Permitir uso de ferramentas")
            subtext: qsTr("Permitir que o assistente pesquise na web, tire capturas de tela etc.")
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
            text: qsTr("Ativar OpenRouter")
            subtext: qsTr("Usar modelos na nuvem pela API do OpenRouter")
            configNode: root.targetConfig.ai
            propertyName: "enableOpenRouter"
            checked: root.targetConfig.ai.enableOpenRouter
            onToggled: {
                root.targetConfig.ai.enableOpenRouter = checked;
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            label: qsTr("Chave de API do OpenRouter")
            subtext: qsTr("Chave usada nas requisições ao OpenRouter")
            value: root.targetConfig.ai.openRouterApiKey
            placeholderText: "sk-or-..."
            onEditingFinished: value => {
                root.targetConfig.ai.openRouterApiKey = value;
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            label: qsTr("Modelo do OpenRouter")
            subtext: qsTr("ID do modelo usado quando o provedor OpenRouter está ativo")
            value: root.targetConfig.ai.openRouterModel
            placeholderText: "openrouter/auto"
            onEditingFinished: value => {
                root.targetConfig.ai.openRouterModel = value || "openrouter/auto";
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: qsTr("Ativar OpenClaw")
            subtext: qsTr("Usar um gateway OpenClaw local como backend do assistente")
            configNode: root.targetConfig.ai
            propertyName: "enableOpenClaw"
            checked: root.targetConfig.ai.enableOpenClaw
            onToggled: {
                root.targetConfig.ai.enableOpenClaw = checked;
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            label: qsTr("URL do gateway OpenClaw")
            subtext: qsTr("URL base do gateway OpenClaw")
            value: root.targetConfig.ai.openClawUrl
            placeholderText: "http://127.0.0.1:18789"
            onEditingFinished: value => {
                root.targetConfig.ai.openClawUrl = value || "http://127.0.0.1:18789";
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            label: qsTr("Token do OpenClaw")
            subtext: qsTr("Token do gateway usado na autenticação")
            value: root.targetConfig.ai.openClawToken
            placeholderText: qsTr("Token do gateway")
            onEditingFinished: value => {
                root.targetConfig.ai.openClawToken = value;
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            last: true
            label: qsTr("Modelo do OpenClaw")
            subtext: qsTr("ID do modelo usado quando o provedor OpenClaw está ativo")
            value: root.targetConfig.ai.openClawModel
            placeholderText: "openclaw/default"
            onEditingFinished: value => {
                root.targetConfig.ai.openClawModel = value || "openclaw/default";
                root.targetConfig.save();
            }
        }

        // Claude (Anthropic) — configurações em ~/.config/caelestia/claude.json
        SectionHeader {
            text: qsTr("Claude (Anthropic)")
        }

        ToggleRow {
            Layout.fillWidth: true
            first: true
            text: qsTr("Ativar Claude")
            subtext: qsTr("Converse com o Claude na barra lateral")
            checked: ClaudeConfig.enabled
            onToggled: ClaudeConfig.set("enabled", checked)
        }

        SelectRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: qsTr("Conexão")
            subtext: ClaudeConfig.useSubscription
                ? qsTr("Usa o Claude Code logado na sua assinatura Pro/Max (sem chave, sem custo extra)")
                : qsTr("Usa a API da Anthropic com chave (pago por token)")
            readonly property list<MenuItem> items: [
                MenuItem { text: qsTr("Assinatura (Claude Code)") },
                MenuItem { text: qsTr("Chave de API") }
            ]
            menuItems: items
            active: ClaudeConfig.useSubscription ? items[0] : items[1]
            onSelected: item => ClaudeConfig.set("authMode", items.indexOf(item) === 1 ? "api" : "subscription")
        }

        TextFieldRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            visible: !ClaudeConfig.useSubscription
            label: qsTr("Chave de API da Anthropic")
            subtext: ClaudeConfig.apiKey ? qsTr("Salvo em ~/.config/caelestia/claude.json")
                : Quickshell.env("ANTHROPIC_API_KEY") ? qsTr("Usando a ANTHROPIC_API_KEY do ambiente")
                : qsTr("Crie uma em console.anthropic.com")
            value: ClaudeConfig.apiKey
            placeholderText: "sk-ant-..."
            Component.onCompleted: field.echoMode = TextInput.Password
            onEditingFinished: value => ClaudeConfig.set("apiKey", value.trim())
        }

        TextFieldRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: qsTr("Modelo do Claude")
            subtext: qsTr("ID do modelo, ex.: claude-opus-5-5, claude-sonnet-5-5, claude-haiku-5-5")
            value: ClaudeConfig.model
            placeholderText: "claude-opus-5-5"
            onEditingFinished: value => ClaudeConfig.set("model", value.trim() || "claude-opus-5-5")
        }

        SelectRow {
            id: claudeEffort

            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            last: true
            label: qsTr("Esforço")
            subtext: qsTr("Quanto o Claude pensa antes de responder (mais = mais lento e gasta mais)")
            readonly property list<MenuItem> items: [
                MenuItem { text: qsTr("Baixo") },
                MenuItem { text: qsTr("Médio") },
                MenuItem { text: qsTr("Alto") },
                MenuItem { text: qsTr("Muito alto") },
                MenuItem { text: qsTr("Máx.") }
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

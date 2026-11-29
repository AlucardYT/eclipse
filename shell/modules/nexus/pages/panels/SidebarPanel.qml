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

    title: Tr.tr("Sidebar")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("General")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Enabled")
            configNode: root.targetConfig.sidebar
            propertyName: "enabled"
            checked: root.targetConfig.sidebar.enabled
            onToggled: {
                root.targetConfig.sidebar.enabled = checked;
                root.targetConfig.save();
            }
        }

        StepperRow {
            Layout.fillWidth: true
            last: true
            label: Tr.tr("Drag threshold")
            subtext: Tr.tr("Pixels dragged before the sidebar opens")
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
            text: Tr.tr("Dashboard")
        }

        SelectRow {
            Layout.fillWidth: true
            first: true
            label: Tr.tr("Top banner")
            subtext: ShellExtras.sidebarBanner === "custom" && ShellExtras.sidebarBannerPath
                ? Paths.shortenHome(ShellExtras.sidebarBannerPath)
                : Tr.tr("Follows the current wallpaper (change it with the button on the banner corner)")
            readonly property list<MenuItem> items: [
                MenuItem { text: Tr.tr("Wallpaper") },
                MenuItem { text: Tr.tr("Custom") }
            ]
            menuItems: items
            active: ShellExtras.sidebarBanner === "custom" ? items[1] : items[0]
            onSelected: item => ShellExtras.sidebarBanner = items.indexOf(item) === 1 ? "custom" : "wallpaper"
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Quick controls")
            subtext: Tr.tr("Brightness, volume, network, audio, keep awake and toggles at the top of the panel")
            checked: ShellExtras.sidebarQuick
            onToggled: ShellExtras.sidebarQuick = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            last: true
            text: Tr.tr("Calendar")
            subtext: Tr.tr("Calendar in the bottom-right drawer")
            checked: ShellExtras.sidebarCalendar
            onToggled: ShellExtras.sidebarCalendar = checked
        }

        // News
        SectionHeader {
            text: Tr.tr("News")
        }

        ToggleRow {
            Layout.fillWidth: true
            first: true
            last: true
            text: Tr.tr("Show News Tab")
            subtext: Tr.tr("Show the Arch Linux news tab in the sidebar")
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
            text: Tr.tr("AI Assistant")
        }

        ToggleRow {
            Layout.fillWidth: true
            first: true
            text: Tr.tr("Enable Assistant")
            subtext: Tr.tr("Show the AI Assistant in the sidebar")
            configNode: root.targetConfig.ai
            propertyName: "enableOllama"
            checked: root.targetConfig.ai.enableOllama
            onToggled: {
                root.targetConfig.ai.enableOllama = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Enable Tool Usage")
            subtext: Tr.tr("Let the assistant search the web, take screenshots and more")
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
            text: Tr.tr("Enable OpenRouter")
            subtext: Tr.tr("Use cloud models through the OpenRouter API")
            configNode: root.targetConfig.ai
            propertyName: "enableOpenRouter"
            checked: root.targetConfig.ai.enableOpenRouter
            onToggled: {
                root.targetConfig.ai.enableOpenRouter = checked;
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            label: Tr.tr("OpenRouter API key")
            subtext: Tr.tr("Bearer key used for OpenRouter requests")
            value: root.targetConfig.ai.openRouterApiKey
            placeholderText: "sk-or-..."
            onEditingFinished: value => {
                root.targetConfig.ai.openRouterApiKey = value;
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            label: Tr.tr("OpenRouter model")
            subtext: Tr.tr("Model id used when the OpenRouter provider is active")
            value: root.targetConfig.ai.openRouterModel
            placeholderText: "openrouter/auto"
            onEditingFinished: value => {
                root.targetConfig.ai.openRouterModel = value || "openrouter/auto";
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Enable OpenClaw")
            subtext: Tr.tr("Use a local OpenClaw gateway as the assistant backend")
            configNode: root.targetConfig.ai
            propertyName: "enableOpenClaw"
            checked: root.targetConfig.ai.enableOpenClaw
            onToggled: {
                root.targetConfig.ai.enableOpenClaw = checked;
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            label: Tr.tr("OpenClaw gateway URL")
            subtext: Tr.tr("Base URL of the OpenClaw gateway")
            value: root.targetConfig.ai.openClawUrl
            placeholderText: "http://127.0.0.1:18789"
            onEditingFinished: value => {
                root.targetConfig.ai.openClawUrl = value || "http://127.0.0.1:18789";
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            label: Tr.tr("OpenClaw token")
            subtext: Tr.tr("Gateway bearer token used for authentication")
            value: root.targetConfig.ai.openClawToken
            placeholderText: Tr.tr("Gateway token")
            onEditingFinished: value => {
                root.targetConfig.ai.openClawToken = value;
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            last: true
            label: Tr.tr("OpenClaw model")
            subtext: Tr.tr("Model id used when the OpenClaw provider is active")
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
            text: Tr.tr("Enable Claude")
            subtext: Tr.tr("Chat with Claude in the assistant panel (Super+A)")
            checked: ClaudeConfig.enabled
            onToggled: ClaudeConfig.set("enabled", checked)
        }

        SelectRow {
            Layout.fillWidth: true
            label: Tr.tr("Connection")
            subtext: ClaudeConfig.useSubscription
                ? Tr.tr("Uses Claude Code with your Pro/Max subscription. No key, no extra cost")
                : Tr.tr("Uses the Anthropic API with a key (pay per token)")
            readonly property list<MenuItem> items: [
                MenuItem { text: Tr.tr("Subscription (Claude Code)") },
                MenuItem { text: Tr.tr("API key") }
            ]
            menuItems: items
            active: ClaudeConfig.useSubscription ? items[0] : items[1]
            onSelected: item => ClaudeConfig.set("authMode", items.indexOf(item) === 1 ? "api" : "subscription")
        }

        TextFieldRow {
            Layout.fillWidth: true
            visible: !ClaudeConfig.useSubscription
            label: Tr.tr("Anthropic API key")
            subtext: ClaudeConfig.apiKey ? Tr.tr("Saved to ~/.config/eclipse/claude.json")
                : Quickshell.env("ANTHROPIC_API_KEY") ? Tr.tr("Using ANTHROPIC_API_KEY from the environment")
                : Tr.tr("Create one at console.anthropic.com")
            value: ClaudeConfig.apiKey
            placeholderText: "sk-ant-..."
            Component.onCompleted: field.echoMode = TextInput.Password
            onEditingFinished: value => ClaudeConfig.set("apiKey", value.trim())
        }

        TextFieldRow {
            Layout.fillWidth: true
            label: Tr.tr("Claude model")
            subtext: Tr.tr("Model ID, e.g. claude-opus-5-5, claude-sonnet-5-5, claude-haiku-5-5")
            value: ClaudeConfig.model
            placeholderText: "claude-opus-5-5"
            onEditingFinished: value => ClaudeConfig.set("model", value.trim() || "claude-opus-5-5")
        }

        SelectRow {
            id: claudeEffort

            Layout.fillWidth: true
            last: true
            label: Tr.tr("Effort")
            subtext: Tr.tr("How much Claude thinks before answering (more = slower and costs more)")
            readonly property list<MenuItem> items: [
                MenuItem { text: Tr.tr("Low") },
                MenuItem { text: Tr.tr("Medium") },
                MenuItem { text: Tr.tr("High") },
                MenuItem { text: Tr.tr("Very high") },
                MenuItem { text: Tr.tr("Max") }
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

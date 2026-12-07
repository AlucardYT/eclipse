pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components.rows
import qs.components.controls
import qs.modules.settings.common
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
            text: Tr.tr("Dashboard")
        }

        SelectRow {
            readonly property list<MenuItem> items: [
                MenuItem { text: Tr.tr("Wallpaper") },
                MenuItem { text: Tr.tr("Custom") }
            ]

            Layout.fillWidth: true
            first: true
            label: Tr.tr("Top banner")
            subtext: ShellExtras.sidebarBanner === "custom" && ShellExtras.sidebarBannerPath
                ? Paths.shortenHome(ShellExtras.sidebarBannerPath)
                : Tr.tr("Follows the current wallpaper (change it with the button on the banner corner)")
            menuItems: items
            active: ShellExtras.sidebarBanner === "custom" ? items[1] : items[0]

            onSelected: item => ShellExtras.sidebarBanner = items.indexOf(item) === 1 ? "custom" : "wallpaper"
        }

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

        SectionHeader {
            text: Tr.tr("AI Assistant")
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
            readonly property list<MenuItem> items: [
                MenuItem { text: Tr.tr("Subscription (Claude Code)") },
                MenuItem { text: Tr.tr("API key") }
            ]

            Layout.fillWidth: true
            label: Tr.tr("Connection")
            subtext: ClaudeConfig.useSubscription
                ? Tr.tr("Uses Claude Code with your Pro/Max subscription. No key, no extra cost")
                : Tr.tr("Uses the Anthropic API with a key (pay per token)")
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
            readonly property list<MenuItem> items: [
                MenuItem { text: Tr.tr("Low") },
                MenuItem { text: Tr.tr("Medium") },
                MenuItem { text: Tr.tr("High") },
                MenuItem { text: Tr.tr("Very high") },
                MenuItem { text: Tr.tr("Max") }
            ]

            Layout.fillWidth: true
            last: true
            label: Tr.tr("Effort")
            subtext: Tr.tr("How much Claude thinks before answering (more = slower and costs more)")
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

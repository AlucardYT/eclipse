import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Eclipse
import Eclipse.Config
import qs.components.rows
import qs.components
import qs.components.controls
import qs.components.containers
import qs.services
import qs.utils
import qs.modules.settings.common
import qs.i18n

PageBase {
    id: root

    readonly property HyprVarsFile hyprVars: HyprVarsFile {}

    title: Tr.tr("Variables")
    isSubPage: true

    component StringRow : ConnectedRect {
        id: sroot
        property string label
        property string subtext
        property string varKey

        Layout.fillWidth: true
        implicitHeight: contentRow.implicitHeight + Tokens.padding.medium * 2

        RowLayout {
            id: contentRow
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.medium
            spacing: Tokens.spacing.medium

            Column {
                Layout.fillWidth: true
                spacing: 0

                RowLayout {
                    width: parent.width
                    spacing: Tokens.spacing.small

                    StyledText {
                        text: sroot.label
                        font: Tokens.font.body.small
                        elide: Text.ElideRight
                    }

                    IconButton {
                        icon: "delete"
                        type: IconButton.Text
                        font: Tokens.font.icon.small
                        visible: root.hyprVars.vars[sroot.varKey] !== undefined
                        onClicked: root.hyprVars.remove(sroot.varKey)
                    }

                    Item {
                        Layout.fillWidth: true
                    }
                }

                StyledText {
                    text: sroot.subtext
                    visible: text !== ""
                    font: Tokens.font.label.small
                    color: Colours.palette.m3outline
                    elide: Text.ElideRight
                }
            }

            StyledTextField {
                Layout.preferredWidth: 350
                Layout.alignment: Qt.AlignVCenter
                text: root.hyprVars.vars[sroot.varKey] !== undefined ? String(root.hyprVars.vars[sroot.varKey]) : ""
                placeholderText: root.hyprVars.defaults[sroot.varKey] !== undefined ? String(root.hyprVars.defaults[sroot.varKey]) : ""
                onEditingFinished: {
                    const cur = root.hyprVars.vars[sroot.varKey] !== undefined ? String(root.hyprVars.vars[sroot.varKey]) : "";
                    if (text === cur) return;
                    if (text === "") root.hyprVars.remove(sroot.varKey);
                    else root.hyprVars.save(sroot.varKey, text);
                }
            }
        }
    }

    component BoundedSliderRow : SliderRow {
        property string varKey
        property real from: 0
        property real to: 1
        property real step: 0.1

        showDelete: root.hyprVars.vars[varKey] !== undefined
        value: {
            let v = root.hyprVars.vars[varKey] !== undefined ? root.hyprVars.vars[varKey] : root.hyprVars.defaults[varKey];
            if (v === undefined) return 0;
            return (v - from) / (to - from);
        }
        valueLabel: {
            let v = root.hyprVars.vars[varKey] !== undefined ? root.hyprVars.vars[varKey] : root.hyprVars.defaults[varKey];
            return v !== undefined ? Number(v).toFixed(step < 1 ? 2 : 0) : "";
        }

        onDeleted: root.hyprVars.remove(varKey)

        onMoved: v => {
            let mapped = from + v * (to - from);
            mapped = Math.round(mapped / step) * step;
            if (step >= 1) mapped = Math.round(mapped);
            mapped = Number(mapped.toFixed(step < 1 ? 2 : 0));
            root.hyprVars.save(varKey, mapped);
        }
    }

    component FloatRow : ConnectedRect {
        id: nroot
        property string label
        property string subtext
        property string varKey

        Layout.fillWidth: true
        implicitHeight: ncontentRow.implicitHeight + Tokens.padding.medium * 2

        RowLayout {
            id: ncontentRow
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.medium
            spacing: Tokens.spacing.medium

            Column {
                Layout.fillWidth: true
                spacing: 0

                RowLayout {
                    width: parent.width
                    spacing: Tokens.spacing.small

                    StyledText {
                        text: nroot.label
                        font: Tokens.font.body.small
                        elide: Text.ElideRight
                    }

                    IconButton {
                        icon: "delete"
                        type: IconButton.Text
                        font: Tokens.font.icon.small
                        visible: root.hyprVars.vars[nroot.varKey] !== undefined
                        onClicked: root.hyprVars.remove(nroot.varKey)
                    }

                    Item {
                        Layout.fillWidth: true
                    }
                }

                StyledText {
                    text: nroot.subtext
                    visible: text !== ""
                    font: Tokens.font.label.small
                    color: Colours.palette.m3outline
                    elide: Text.ElideRight
                }
            }

            StyledTextField {
                Layout.preferredWidth: 350
                Layout.alignment: Qt.AlignVCenter
                text: root.hyprVars.vars[nroot.varKey] !== undefined ? String(root.hyprVars.vars[nroot.varKey]) : ""
                placeholderText: root.hyprVars.defaults[nroot.varKey] !== undefined ? String(root.hyprVars.defaults[nroot.varKey]) : ""
                onEditingFinished: {
                    const cur = root.hyprVars.vars[nroot.varKey] !== undefined ? String(root.hyprVars.vars[nroot.varKey]) : "";
                    if (text === cur) return;
                    if (text === "") root.hyprVars.remove(nroot.varKey);
                    else if (!isNaN(parseFloat(text))) root.hyprVars.save(nroot.varKey, parseFloat(text));
                }
            }
        }
    }

    component IntRow : StepperRow {
        property string varKey

        showDelete: root.hyprVars.vars[varKey] !== undefined
        value: root.hyprVars.vars[varKey] !== undefined ? Number(root.hyprVars.vars[varKey]) : (root.hyprVars.defaults[varKey] !== undefined ? Number(root.hyprVars.defaults[varKey]) : 0)

        onDeleted: root.hyprVars.remove(varKey)
        onMoved: v => root.hyprVars.save(varKey, Math.round(v))
    }

    component AppRow: PopupRow {
        id: aroot

        property string varKey
        readonly property int popupHeight: root.flickable.height - y + root.flickable.contentY - Tokens.padding.large - Tokens.padding.extraExtraLarge

        showDelete: root.hyprVars.vars[varKey] !== undefined
        keepPopupAsChild: {
            if (!aroot.popup.open && aroot.popup.animDriver === 0)
                return true;

            if (root.nState.animatingContainer || root.opacity < 1)
                return true;

            let p = root.parent;
            while (p && p.objectName !== "PageContainer")
                p = p.parent;
            return p ? (p.opacity < 1) : false;
        }
        popup.topMovement: Math.max(Tokens.sizes.nexus.minPopupHeight - popupHeight, Tokens.padding.large)

        status: root.hyprVars.vars[aroot.varKey] !== undefined ? String(root.hyprVars.vars[aroot.varKey]) : (root.hyprVars.defaults[aroot.varKey] !== undefined ? String(root.hyprVars.defaults[aroot.varKey]) : "")

        onDeleted: root.hyprVars.remove(varKey)

        Loader {
            anchors.centerIn: parent
            active: aroot.popup.animDriver > 0

            sourceComponent: VerticalFadeListView {
                id: list

                implicitWidth: Tokens.sizes.nexus.popupWidth
                implicitHeight: CUtils.clamp(aroot.popupHeight, Tokens.sizes.nexus.minPopupHeight, Tokens.sizes.nexus.maxPopupHeight)

                model: {
                    const apps = [...DesktopEntries.applications.values];
                    const favourited = new Set(apps.filter(a => Strings.testRegexList(GlobalConfig.launcher.favouriteApps, a.id)));
                    return apps.sort((a, b) => (favourited.has(b) - favourited.has(a)) || a.name.localeCompare(b.name));
                }

                delegate: StateLayer {
                    id: appItem

                    required property DesktopEntry modelData
                    required property int index

                    anchors.fill: undefined
                    anchors.left: list.contentItem.left
                    anchors.right: list.contentItem.right
                    implicitHeight: itemLayout.implicitHeight + itemLayout.anchors.margins * 2
                    radius: Tokens.rounding.small

                    onClicked: {
                        aroot.popup.open = false;
                        root.hyprVars.save(aroot.varKey, modelData.command);
                    }

                    RowLayout {
                        id: itemLayout

                        anchors.fill: parent
                        anchors.margins: Tokens.padding.medium
                        spacing: Tokens.spacing.medium

                        IconImage {
                            asynchronous: true
                            implicitSize: Math.round(Tokens.font.icon.large.pointSize * 1.8)
                            source: Quickshell.iconPath(appItem.modelData.icon, "image-missing")
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            StyledText {
                                Layout.fillWidth: true
                                text: appItem.modelData.name
                                font: Tokens.font.body.small
                                elide: Text.ElideRight
                            }

                            StyledText {
                                Layout.fillWidth: true
                                visible: text
                                text: (appItem.modelData.comment || appItem.modelData.genericName) ?? ""
                                color: Colours.palette.m3outline
                                font: Tokens.font.label.small
                                elide: Text.ElideRight
                            }
                        }

                        MaterialIcon {
                            visible: Strings.testRegexList(GlobalConfig.launcher.favouriteApps, appItem.modelData.id)
                            text: "favorite"
                            fill: 1
                            color: Colours.palette.m3primary
                            fontStyle: Tokens.font.icon.small
                        }
                    }
                }
            }
        }
    }

    component BoolRow : ToggleRow {
        property string varKey

        showDelete: root.hyprVars.vars[varKey] !== undefined
        checked: root.hyprVars.vars[varKey] === true

        onDeleted: root.hyprVars.remove(varKey)
        onToggled: root.hyprVars.save(varKey, checked)
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Apps")
        }

        AppRow { first: true; icon: "terminal"; label: Tr.tr("Terminal"); varKey: "terminal" }
        AppRow { icon: "public"; label: Tr.tr("Browser"); varKey: "browser" }
        AppRow { icon: "code"; label: Tr.tr("Editor"); varKey: "editor" }
        AppRow { icon: "folder"; label: Tr.tr("File manager"); varKey: "fileExplorer" }
        AppRow { last: true; icon: "volume_up"; label: Tr.tr("Audio settings"); varKey: "audioSettings" }

        SectionHeader {
            text: Tr.tr("Touchpad")
        }

        BoolRow { first: true; text: Tr.tr("Disable while typing"); varKey: "touchpadDisableTyping" }
        FloatRow { label: Tr.tr("Scroll factor"); varKey: "touchScrollFactor" }
        IntRow { label: Tr.tr("Gesture fingers"); varKey: "gestureFingers"; from: 1; to: 10 }
        IntRow { label: Tr.tr("Fingers to switch workspace"); varKey: "workspaceSwipeFingers"; from: 1; to: 10 }
        IntRow { last: true; label: Tr.tr("Gesture fingers (extra)"); varKey: "gestureFingersMore"; from: 1; to: 10 }

        SectionHeader {
            text: Tr.tr("Blur")
        }

        BoolRow { first: true; text: Tr.tr("Blur enabled"); varKey: "blurEnabled" }
        BoolRow { text: Tr.tr("Blur special workspace"); varKey: "blurSpecialWs" }
        BoolRow { text: Tr.tr("Blur popups"); varKey: "blurPopups" }
        BoolRow { text: Tr.tr("Blur input methods"); varKey: "blurInputMethods" }
        IntRow { label: Tr.tr("Blur size"); varKey: "blurSize"; from: 1; to: 100 }
        IntRow { label: Tr.tr("Blur passes"); varKey: "blurPasses"; from: 1; to: 10 }
        BoolRow { last: true; text: Tr.tr("Xray blur"); varKey: "blurXray" }

        SectionHeader {
            text: Tr.tr("Shadow")
        }

        BoolRow { first: true; text: Tr.tr("Shadow enabled"); varKey: "shadowEnabled" }
        IntRow { label: Tr.tr("Shadow range"); varKey: "shadowRange"; from: 1; to: 100 }
        BoundedSliderRow { label: Tr.tr("Shadow strength"); varKey: "shadowRenderPower"; from: 1; to: 4; step: 1 }
        StringRow { last: true; label: Tr.tr("Shadow color"); varKey: "shadowColour" }

        SectionHeader {
            text: Tr.tr("Gaps")
        }

        IntRow { first: true; label: Tr.tr("Workspace gaps"); varKey: "workspaceGaps"; from: 0; to: 100 }
        IntRow { label: Tr.tr("Window inner gaps"); varKey: "windowGapsIn"; from: 0; to: 100 }
        IntRow { label: Tr.tr("Window outer gaps"); varKey: "windowGapsOut"; from: 0; to: 100 }
        IntRow { last: true; label: Tr.tr("Outer gaps with a single window"); varKey: "singleWindowGapsOut"; from: 0; to: 100 }

        SectionHeader {
            text: Tr.tr("Window styling")
        }

        BoundedSliderRow { first: true; label: Tr.tr("Window opacity"); varKey: "windowOpacity"; from: 0; to: 1; step: 0.01 }
        IntRow { label: Tr.tr("Window rounding"); varKey: "windowRounding"; from: 0; to: 100 }
        IntRow { label: Tr.tr("Window border size"); varKey: "windowBorderSize"; from: 0; to: 20 }
        StringRow { label: Tr.tr("Active window border color"); varKey: "activeWindowBorderColour" }
        StringRow { last: true; label: Tr.tr("Inactive window border color"); varKey: "inactiveWindowBorderColour" }

        SectionHeader {
            text: Tr.tr("Misc")
        }

        IntRow { first: true; label: Tr.tr("Volume step"); varKey: "volumeStep"; from: 1; to: 100 }
        StringRow { label: Tr.tr("Cursor theme"); varKey: "cursorTheme" }
        IntRow { label: Tr.tr("Cursor size"); varKey: "cursorSize"; from: 8; to: 128 }
        StringRow { last: true; label: Tr.tr("Sleep gesture command"); varKey: "sleepGestureCmd" }

        Item { Layout.preferredHeight: Tokens.padding.large; Layout.fillWidth: true }
    }
}

import QtQuick
import Eclipse.Config
import qs.components.controls
import qs.services
import qs.i18n

SearchBar {
    id: root

    placeholderText: Tr.tr("Search options and modules")
    font: Tokens.font.body.medium
    topPadding: 0
    bottomPadding: 0
    text: SettingsUi.query
    bg.color: Colours.tPalette.m3surfaceContainerHigh

    onTextChanged: if (text !== SettingsUi.query)
        SettingsUi.query = text

    Keys.onReturnPressed: SettingsUi.openFirst()
    Keys.onEscapePressed: {
        if (text !== "")
            SettingsUi.query = "";
        else
            SettingsUi.close();
    }
}

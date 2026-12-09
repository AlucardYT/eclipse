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
    Keys.onEnterPressed: SettingsUi.openFirst()
    Keys.onDownPressed: SettingsUi.step(1)
    Keys.onUpPressed: SettingsUi.step(-1)
    Keys.onTabPressed: event => {
        if (SettingsUi.results.length === 0) {
            event.accepted = false;
            return;
        }
        SettingsUi.step(1);
    }
    Keys.onBacktabPressed: SettingsUi.step(-1)
    Keys.onEscapePressed: {
        if (text !== "")
            SettingsUi.query = "";
        else
            SettingsUi.close();
    }
}

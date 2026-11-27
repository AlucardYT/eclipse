import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.i18n

Item {
    id: root

    property bool isFetching: false
    property string errorMessage: ""
    
    // Bind colors at the root to avoid delegate scope resolution issues
    readonly property color cBgHigh: Colours.tPalette.m3surfaceContainerHigh
    readonly property color cOnSurface: Colours.palette.m3onSurface
    readonly property color cOnSurfaceVariant: Colours.palette.m3onSurfaceVariant
    readonly property color cError: Colours.palette.m3error

    Component.onCompleted: fetchNews()

    function fetchNews() {
        if (root.isFetching) return;
        root.isFetching = true;
        root.errorMessage = "";
        
        var xhr = new XMLHttpRequest();
        xhr.open("GET", "https://archlinux.org/feeds/news/");
        xhr.onreadystatechange = function() {
            // The sidebar can be destroyed while the request is in flight;
            // the captured context dies with it, so bail out instead of writing.
            if (!root)
                return;
            if (xhr.readyState === XMLHttpRequest.DONE) {
                root.isFetching = false;
                if (xhr.status === 200) {
                    parseNews(xhr.responseText);
                } else {
                    root.errorMessage = Tr.tr("Não foi possível buscar as notícias (status: %1)").arg(xhr.status);
                }
            }
        };
        xhr.send();
    }

    function parseNews(xmlString) {
        newsModel.clear();
        
        var itemRegex = /<item>([\s\S]*?)<\/item>/g;
        var titleRegex = /<title>(.*?)<\/title>/;
        var linkRegex = /<link>(.*?)<\/link>/;
        var dateRegex = /<pubDate>(.*?)<\/pubDate>/;
        
        var match;
        while ((match = itemRegex.exec(xmlString)) !== null) {
            var itemContent = match[1];
            
            var titleMatch = titleRegex.exec(itemContent);
            var linkMatch = linkRegex.exec(itemContent);
            var dateMatch = dateRegex.exec(itemContent);
            
            if (titleMatch && linkMatch && dateMatch) {
                // Remove CDATA if present or unescape basic HTML entities
                var title = titleMatch[1].replace(/<!\[CDATA\[(.*?)\]\]>/g, "$1").replace(/&amp;/g, "&").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, "\"").replace(/&#039;/g, "'");
                var dateStr = dateMatch[1];
                
                // Format date nicely
                var dateObj = new Date(dateStr);
                var formattedDate = dateObj.toLocaleDateString(Tr.locale, Locale.ShortFormat);
                if (formattedDate === "Invalid Date") formattedDate = dateStr;
                
                newsModel.append({
                    "title": title,
                    "link": linkMatch[1],
                    "date": formattedDate
                });
            }
        }
        
        if (newsModel.count === 0) {
            root.errorMessage = Tr.tr("Nenhuma notícia encontrada.");
        }
    }

    ListModel {
        id: newsModel
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding.medium
        spacing: Tokens.spacing.medium

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Tokens.padding.extraSmall
            Layout.rightMargin: Tokens.padding.extraSmall
            Layout.topMargin: Tokens.padding.extraSmall
            spacing: Tokens.spacing.small

            StyledText {
                Layout.fillWidth: true
                text: Tr.tr("Notícias do Arch Linux")
                color: Colours.palette.m3outline
                font: Tokens.font.label.large
                elide: Text.ElideRight
            }

            IconButton {
                type: IconButton.Text
                icon: "refresh"
                font: Tokens.font.icon.small
                onClicked: root.fetchNews()
            }
        }

        StyledText {
            Layout.fillWidth: true
            Layout.leftMargin: Tokens.padding.extraSmall
            Layout.rightMargin: Tokens.padding.extraSmall
            visible: root.errorMessage !== ""
            text: root.errorMessage
            color: root.cError
            wrapMode: Text.WordWrap
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: root.isFetching && newsModel.count === 0

            LoadingIndicator {
                anchors.centerIn: parent
                implicitSize: Math.round(Tokens.font.icon.extraLarge.pointSize * 1.6)
            }
        }

        StyledListView {
            id: newsListView

            Layout.fillWidth: true
            Layout.fillHeight: true
            model: newsModel
            spacing: Tokens.spacing.small
            clip: true
            visible: !root.isFetching || newsModel.count > 0

            StyledScrollBar.vertical: StyledScrollBar {
                flickable: newsListView
            }

            delegate: StyledRect {
                id: delegateItem

                required property string title
                required property string link
                required property string date

                width: ListView.view.width
                implicitHeight: col.implicitHeight + Tokens.padding.medium * 2
                radius: Tokens.rounding.medium
                color: root.cBgHigh

                StateLayer {
                    color: root.cOnSurface
                    onClicked: Qt.openUrlExternally(delegateItem.link)
                }

                ColumnLayout {
                    id: col

                    anchors.fill: parent
                    anchors.margins: Tokens.padding.medium
                    spacing: Tokens.spacing.extraSmall

                    StyledText {
                        Layout.fillWidth: true
                        text: delegateItem.title
                        font: Tokens.font.label.large
                        color: root.cOnSurface
                        wrapMode: Text.WordWrap
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: delegateItem.date
                        font: Tokens.font.body.small
                        color: root.cOnSurfaceVariant
                    }
                }
            }
        }
    }
}

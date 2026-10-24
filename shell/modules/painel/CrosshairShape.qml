import QtQuick

// Desenho da mira (prévia na janela e a mira de verdade no meio da tela).
// cfg: { style: cruz|cruzponto|ponto|circulo|t, color, size, thickness, gap, outline }
Item {
    id: root

    property var cfg: ({})
    readonly property string style: cfg.style ?? "cruz"
    readonly property color colour: cfg.color ?? "#00ff66"
    readonly property real size: cfg.size ?? 20
    readonly property real thick: cfg.thickness ?? 2
    readonly property real gap: cfg.gap ?? 4
    readonly property bool outline: cfg.outline !== false
    readonly property real arm: Math.max(1, size / 2 - gap)
    readonly property bool hasArms: style === "cruz" || style === "cruzponto" || style === "t"
    readonly property bool hasDot: style === "ponto" || style === "cruzponto"

    implicitWidth: size + 4
    implicitHeight: size + 4

    // contorno primeiro (por baixo), depois a cor
    Repeater {
        model: root.outline ? 2 : 1

        delegate: Item {
            id: lyr

            required property int index
            readonly property bool border: root.outline && index === 0
            readonly property real pad: border ? 1 : 0
            readonly property color c: border ? "black" : root.colour

            anchors.fill: parent

            // braços: direita, esquerda, baixo, cima (o T não tem o de cima)
            Repeater {
                model: root.hasArms ? (root.style === "t" ? 3 : 4) : 0

                delegate: Rectangle {
                    required property int index
                    readonly property bool horiz: index < 2

                    color: lyr.c
                    width: (horiz ? root.arm : root.thick) + lyr.pad * 2
                    height: (horiz ? root.thick : root.arm) + lyr.pad * 2
                    x: root.width / 2 - width / 2 + (horiz ? (index === 0 ? 1 : -1) * (root.gap + root.arm / 2) : 0)
                    y: root.height / 2 - height / 2 + (horiz ? 0 : (index === 2 ? 1 : -1) * (root.gap + root.arm / 2))
                }
            }

            Rectangle {
                visible: root.hasDot
                readonly property real d: Math.max(3, root.thick * 2) + lyr.pad * 2
                anchors.centerIn: parent
                width: d
                height: d
                radius: d / 2
                color: lyr.c
            }

            Rectangle {
                visible: root.style === "circulo"
                anchors.centerIn: parent
                width: root.size + lyr.pad * 2
                height: width
                radius: width / 2
                color: "transparent"
                border.width: root.thick + lyr.pad * 2
                border.color: lyr.c
            }
        }
    }
}

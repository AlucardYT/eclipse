import QtQuick
import Caelestia.Config
import qs.components
import qs.components.effects
import qs.services

// Cartão do painel no estilo das gavetas do Caelestia (superfície translúcida + sombra leve)
StyledRect {
    id: root

    property alias elevated: elev.visible

    color: Colours.tPalette.m3surface
    radius: Tokens.rounding.extraLarge

    // segura o clique (o fundo do painel fecha ao clicar no vazio)
    MouseArea {
        z: -1
        anchors.fill: parent
    }

    Elevation {
        id: elev

        z: -1
        anchors.fill: parent
        radius: root.radius
        level: 2
    }
}

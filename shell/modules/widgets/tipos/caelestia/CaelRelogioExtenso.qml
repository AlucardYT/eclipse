pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import M3Shapes
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.misc
import qs.components.widgets
import qs.services
import qs.utils
import qs.i18n

// Relógio por extenso, em português (ex-"Word Clock" do ii).
Cartao {
    id: root

    readonly property var numeros: ["zero", "uma", "duas", "três", "quatro", "cinco", "seis", "sete", "oito", "nove", "dez", "onze", "doze", "treze", "quatorze", "quinze", "dezesseis", "dezessete", "dezoito", "dezenove"]
    readonly property var dezenas: ["", "", "vinte", "trinta", "quarenta", "cinquenta"]

    function minutos(m: int): string {
        if (m < 20)
            return m === 1 ? "um" : m === 2 ? "dois" : numeros[m];
        const u = m % 10;
        return u === 0 ? dezenas[Math.floor(m / 10)] : `${dezenas[Math.floor(m / 10)]} e ${u === 1 ? "um" : u === 2 ? "dois" : numeros[u]}`;
    }

    readonly property int h12: Time.hours % 12 === 0 ? 12 : Time.hours % 12
    readonly property string hora: Time.hours === 0 ? "meia-noite" : Time.hours === 12 ? "meio-dia" : numeros[h12] ?? "doze"
    readonly property string resto: Time.minutes === 0 ? (Time.hours === 0 || Time.hours === 12 ? "em ponto" : (h12 === 1 ? "hora em ponto" : "horas em ponto")) : Time.minutes === 30 ? "e meia" : `e ${minutos(Time.minutes)}`

    implicitWidth: 300
    implicitHeight: col.implicitHeight + Tokens.padding.large * 2

    Ref {
        service: Time
    }

    ColumnLayout {
        id: col

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: Tokens.padding.large
        spacing: 0

        StyledText {
            Layout.fillWidth: true
            text: root.hora
            color: Colours.palette.m3primary
            font: Tokens.font.headline.medium
            wrapMode: Text.WordWrap
        }

        StyledText {
            Layout.fillWidth: true
            text: root.resto
            color: Colours.palette.m3onSurface
            font: Tokens.font.title.large
            wrapMode: Text.WordWrap
        }

        StyledText {
            Layout.topMargin: Tokens.spacing.small
            text: Time.format("dddd, d MMMM")
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.body.small
        }
    }
}

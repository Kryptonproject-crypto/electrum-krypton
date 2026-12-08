import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

// Section title, Krypton style (as in the whitepaper): a short cyan bar
// followed by the title in bold.
RowLayout {
    id: root

    property string text
    property alias font: label.font

    Layout.fillWidth: true
    Layout.topMargin: constants.paddingLarge
    Layout.bottomMargin: constants.paddingSmall

    spacing: constants.paddingMedium

    Rectangle {
        Layout.preferredWidth: 4
        Layout.preferredHeight: label.implicitHeight * 0.9
        Layout.alignment: Qt.AlignVCenter
        radius: 2
        color: constants.brandCyan
    }

    Label {
        id: label
        Layout.fillWidth: true
        text: root.text
        color: constants.brandText
        font.pixelSize: constants.fontSizeLarge
        font.bold: true
        elide: Text.ElideRight
    }
}

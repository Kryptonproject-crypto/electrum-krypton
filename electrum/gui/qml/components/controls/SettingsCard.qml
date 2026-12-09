import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

// Krypton: a titled group of settings rows, drawn as a rounded card.
ColumnLayout {
    id: root

    property string title
    default property alias content: inner.data

    Layout.fillWidth: true
    spacing: constants.paddingSmall

    Label {
        Layout.leftMargin: constants.paddingSmall
        Layout.topMargin: constants.paddingLarge
        visible: root.title
        text: root.title.toUpperCase()
        font.pixelSize: constants.fontSizeSmall
        font.bold: true
        font.letterSpacing: 1.2
        color: constants.mutedForeground
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: inner.implicitHeight
        radius: constants.cardRadius
        color: constants.brandSurface
        border.color: constants.brandOutline
        border.width: 1

        ColumnLayout {
            id: inner
            width: parent.width
            spacing: 0
        }
    }
}

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

Rectangle {
    id: root
    radius: height/2
    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight
    // Krypton style: tinted pill
    color: constants.colorAlpha(border.color, 0.12)
    border.color: Material.accentColor

    property alias text: label.text
    property alias font: label.font
    property alias labelcolor: label.color

    property string iconSource

    RowLayout {
        id: layout
        spacing: 0

        Item {
            // spacer
            visible: iconSource
            Layout.preferredWidth: constants.paddingSmall
            Layout.preferredHeight: 1
        }

        Image {
            visible: iconSource
            Layout.preferredWidth: constants.iconSizeSmall
            Layout.preferredHeight: constants.iconSizeSmall
            source: iconSource
        }

        Item {
            // spacer
            visible: iconSource
            Layout.preferredWidth: constants.paddingXXSmall
            Layout.preferredHeight: 1
        }


        Label {
            id: label
            Layout.leftMargin: constants.paddingSmall
            Layout.rightMargin: constants.paddingSmall
            Layout.topMargin: constants.paddingXXSmall
            Layout.bottomMargin: constants.paddingXXSmall
            font.pixelSize: constants.fontSizeXSmall
            font.bold: true
            color: root.border.color
        }
    }
}

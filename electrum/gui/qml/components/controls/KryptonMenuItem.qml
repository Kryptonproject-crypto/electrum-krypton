import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

// Menu entry in the Krypton style: line icon in a tinted tile, label and
// optional one-line description. Use inside KryptonMenu.
MenuItem {
    id: control

    property string iconSource
    property string description

    implicitHeight: description ? 64 : 56
    leftPadding: constants.paddingMedium
    rightPadding: constants.paddingLarge
    topPadding: 0
    bottomPadding: 0
    font.pixelSize: constants.fontSizeMedium

    // width the entry needs to show its label and description unelided
    readonly property real wantedWidth: leftPadding + 40 + constants.paddingMedium
        + Math.max(_label.implicitWidth, control.description ? _desc.implicitWidth : 0) + rightPadding

    background: Rectangle {
        anchors.fill: parent
        anchors.leftMargin: constants.paddingXSmall
        anchors.rightMargin: constants.paddingXSmall
        radius: constants.paddingMedium
        color: control.down
            ? constants.brandSurfaceHigh
            : control.highlighted ? constants.colorAlpha(constants.brandSurfaceHigh, 0.6) : 'transparent'
        Behavior on color { ColorAnimation { duration: 100 } }
    }

    contentItem: RowLayout {
        spacing: constants.paddingMedium
        opacity: control.enabled ? 1.0 : 0.4

        Rectangle {
            Layout.preferredWidth: 40
            Layout.preferredHeight: 40
            radius: 12
            color: constants.colorAlpha(constants.brandBlue, 0.14)
            border.width: 1
            border.color: constants.colorAlpha(constants.brandCyan, 0.25)
            Image {
                anchors.centerIn: parent
                width: 22
                height: 22
                sourceSize.width: 44
                sourceSize.height: 44
                source: control.iconSource
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Label {
                id: _label
                Layout.fillWidth: true
                text: control.text
                font.pixelSize: control.font.pixelSize
                font.weight: Font.DemiBold
                color: constants.brandText
                elide: Text.ElideRight
            }
            Label {
                id: _desc
                Layout.fillWidth: true
                visible: control.description
                text: control.description
                font.pixelSize: constants.fontSizeSmall
                color: constants.mutedForeground
                elide: Text.ElideRight
            }
        }
    }
}

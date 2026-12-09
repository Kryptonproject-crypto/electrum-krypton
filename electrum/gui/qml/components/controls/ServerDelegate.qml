import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material

import org.electrum 1.0

ItemDelegate {
    id: root
    width: ListView.view.width
    height: itemLayout.implicitHeight + 2 * constants.paddingMedium

    property bool selected: false
    property bool selectable: true

    background: Rectangle {
        color: root.selected
            ? constants.colorAlpha(constants.brandCyan, 0.10)
            : root.pressed && root.selectable ? constants.brandSurfaceHigh : 'transparent'
    }

    RowLayout {
        id: itemLayout
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: constants.paddingLarge
            rightMargin: constants.paddingLarge
        }
        spacing: constants.paddingMedium

        Rectangle {
            Layout.preferredWidth: 10
            Layout.preferredHeight: 10
            radius: 5
            color: model.is_primary
                ? constants.brandCyan
                : model.is_connected ? constants.colorCredit : constants.brandOutline
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Label {
                Layout.fillWidth: true
                text: model.address
                font.family: FixedFont
                font.pixelSize: constants.fontSizeMedium
                color: constants.brandText
                elide: Text.ElideMiddle
            }
            Label {
                Layout.fillWidth: true
                visible: text
                text: model.is_primary
                    ? qsTr('Main server')
                    : model.is_connected ? qsTr('Connected') : ''
                font.pixelSize: constants.fontSizeSmall
                color: model.is_primary ? constants.brandCyan : constants.mutedForeground
            }
        }

        Label {
            visible: model.is_connected && model.height > 0
            text: qsTr('Block %1').arg(model.height)
            font.pixelSize: constants.fontSizeSmall
            color: constants.mutedForeground
        }

        Image {
            Layout.preferredWidth: constants.iconSizeSmall
            Layout.preferredHeight: constants.iconSizeSmall
            visible: root.selected
            source: '../../../icons/krypton/check.svg'
            sourceSize.width: constants.iconSizeSmall
            sourceSize.height: constants.iconSizeSmall
        }
    }
}

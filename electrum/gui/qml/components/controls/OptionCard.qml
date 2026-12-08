import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

// Selectable card with a title and an optional description. Drop-in
// replacement for ElRadioButton in the wizards: same `text`, `checked`
// and ButtonGroup behaviour.
AbstractButton {
    id: control

    property string description
    property string iconSource
    // square checkbox indicator instead of a radio dot (independent toggles)
    property bool checkStyle: false

    checkable: true
    Layout.fillWidth: true
    implicitHeight: content.implicitHeight + 2 * constants.paddingLarge
    implicitWidth: 200
    font.pixelSize: constants.fontSizeMedium

    background: Rectangle {
        radius: constants.paddingMedium
        color: control.checked
            ? constants.colorAlpha(constants.brandBlue, 0.14)
            : control.down ? constants.brandSurfaceHigh : constants.brandSurface
        border.width: control.checked ? 2 : 1
        border.color: control.checked ? constants.brandCyan : constants.brandOutline
        Behavior on border.color { ColorAnimation { duration: 120 } }
    }

    contentItem: Item {
        RowLayout {
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: constants.paddingLarge
            anchors.rightMargin: constants.paddingLarge
            spacing: constants.paddingMedium

            Image {
                visible: control.iconSource
                Layout.preferredWidth: constants.iconSizeMedium
                Layout.preferredHeight: constants.iconSizeMedium
                source: control.iconSource
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: constants.paddingXXSmall
                Label {
                    Layout.fillWidth: true
                    text: control.text
                    font.pixelSize: control.font.pixelSize
                    font.bold: true
                    wrapMode: Text.Wrap
                    color: control.enabled ? constants.brandText : Material.hintTextColor
                }
                Label {
                    visible: control.description
                    Layout.fillWidth: true
                    text: control.description
                    font.pixelSize: constants.fontSizeSmall
                    color: constants.mutedForeground
                    wrapMode: Text.Wrap
                }
            }

            // radio / checkbox indicator
            Rectangle {
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
                radius: control.checkStyle ? 4 : 10
                color: control.checkStyle && control.checked ? constants.brandCyan : 'transparent'
                border.width: 2
                border.color: control.checked ? constants.brandCyan : constants.mutedForeground
                Rectangle {
                    anchors.centerIn: parent
                    width: 10
                    height: 10
                    radius: 5
                    color: constants.brandCyan
                    visible: control.checked && !control.checkStyle
                }
                Label {
                    anchors.centerIn: parent
                    visible: control.checked && control.checkStyle
                    text: '✓'
                    font.bold: true
                    font.pixelSize: 14
                    color: constants.brandBackground
                }
            }
        }
    }
}

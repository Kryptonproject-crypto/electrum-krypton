import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

// Krypton: one row of a SettingsCard. Title (and optional description) on the left,
// a control (switch, combo box...) on the right.
Item {
    id: root

    property string text
    property string description
    default property alias control: controlSlot.data

    readonly property bool isSettingsRow: true
    // rows after the first one of a card get a separator line on top
    readonly property bool _first: {
        if (!parent)
            return true
        for (var i = 0; i < parent.children.length; i++) {
            var c = parent.children[i]
            if (c.visible && c.isSettingsRow === true)
                return c === root
        }
        return true
    }

    Layout.fillWidth: true
    implicitHeight: Math.max(row.implicitHeight + 2 * constants.paddingMedium, 56)

    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: constants.paddingLarge
        height: 1
        color: constants.brandOutline
        visible: !root._first
    }

    RowLayout {
        id: row
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: constants.paddingLarge
        anchors.rightMargin: constants.paddingSmall
        anchors.verticalCenter: parent.verticalCenter
        spacing: constants.paddingSmall

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Label {
                Layout.fillWidth: true
                text: root.text
                wrapMode: Text.Wrap
                font.pixelSize: constants.fontSizeMedium
                color: root.enabled ? constants.brandText : constants.mutedForeground
            }
            Label {
                Layout.fillWidth: true
                visible: root.description
                text: root.description
                wrapMode: Text.Wrap
                font.pixelSize: constants.fontSizeSmall
                color: constants.mutedForeground
            }
        }

        Item {
            id: controlSlot
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: children.length ? children[0].implicitWidth : 0
            implicitHeight: children.length ? children[0].implicitHeight : 0
        }
    }
}

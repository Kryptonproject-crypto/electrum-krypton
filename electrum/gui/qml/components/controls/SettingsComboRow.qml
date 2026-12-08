import QtQuick
import QtQuick.Controls

// Krypton: settings row with a combo box on the right. 'activated' is only emitted on user action.
SettingsRow {
    id: root

    property alias combo: cb
    signal activated(var value)

    ElComboBox {
        id: cb
        flat: true
        implicitHeight: 40
        implicitWidth: implicitChildrenWidth + constants.paddingLarge + constants.paddingSmall + 44
        topPadding: 0
        bottomPadding: 0
        topInset: 0
        bottomInset: 0
        contentItem: Label {
            text: cb.displayText
            leftPadding: constants.paddingLarge
            rightPadding: constants.paddingSmall
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            font.pixelSize: constants.fontSizeMedium
            color: constants.brandText
        }
        background: Rectangle {
            radius: 20
            color: cb.pressed ? constants.brandOutline : constants.brandSurfaceHigh
            border.width: 1
            border.color: cb.visualFocus ? constants.brandCyan : constants.brandOutline
            opacity: cb.enabled ? 1 : 0.5
        }
        onActivated: (index) => root.activated(cb.valueAt(index))
    }
}

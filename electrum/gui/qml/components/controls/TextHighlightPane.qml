import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

// Krypton card: navy surface, rounded, thin outline. When a borderColor is
// given (info / warning / error boxes) the card also gets a faint tint of it.
Pane {
    padding: constants.paddingMedium

    property color backgroundColor: constants.highlightBackground
    property color borderColor: 'transparent'

    readonly property bool _accented: borderColor.a > 0

    background: Rectangle {
        color: backgroundColor
        radius: constants.paddingMedium
        border.width: 1
        border.color: _accented ? constants.colorAlpha(borderColor, 0.6) : constants.brandOutline

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            visible: _accented
            color: constants.colorAlpha(borderColor, 0.07)
        }
    }
}

import QtQuick
import QtQuick.Controls.Material

// Krypton style: inset areas (text areas, lists) are drawn as an outlined surface card.
// The legacy properties are kept for compatibility with existing callers.
Rectangle {
    property color baseColor: Material.background
    property bool vertical: true
    property bool horizontal: true
    property int lineWidth: 1

    radius: 12
    color: constants.brandSurface
    border.width: lineWidth
    border.color: constants.brandOutline
}

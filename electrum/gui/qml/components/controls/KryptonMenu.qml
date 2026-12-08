import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material

// Popup menu in the Krypton style: rounded navy card with a soft shadow,
// kept away from the screen edges, opening with a short scale/fade.
Menu {
    id: menu

    // anchor corner: true opens from the right edge of the screen
    property bool alignRight: false
    property real margin: constants.paddingMedium

    parent: Overlay.overlay
    dim: true
    modal: true
    Overlay.modal: Rectangle {
        color: "#80000000"
    }

    topPadding: constants.paddingSmall
    bottomPadding: constants.paddingSmall

    background: Rectangle {
        implicitWidth: 240
        color: constants.dialogColor
        radius: constants.cardRadius
        border.color: constants.brandOutline

        // soft shadow, without a graphical effect module
        Rectangle {
            z: -1
            anchors.fill: parent
            anchors.margins: -6
            anchors.topMargin: -2
            radius: parent.radius + 6
            color: '#40000000'
        }
    }

    enter: Transition {
        NumberAnimation { property: 'opacity'; from: 0; to: 1; duration: 140; easing.type: Easing.OutCubic }
        NumberAnimation { property: 'scale'; from: 0.92; to: 1; duration: 160; easing.type: Easing.OutCubic }
    }
    exit: Transition {
        NumberAnimation { property: 'opacity'; from: 1; to: 0; duration: 100 }
    }

    function fitWidth() {
        var w = 240
        for (let i = 0; i < menu.count; i++) {
            var item = menu.itemAt(i)
            if (item && item.wantedWidth !== undefined)
                w = Math.max(w, item.wantedWidth)
        }
        var avail = (parent ? parent.width : 360) - 2 * margin
        menu.width = Math.min(Math.ceil(w), avail)
    }

    // open below the given y coordinate, at the left or right screen edge
    function openAt(y) {
        fitWidth()
        transformOrigin = alignRight ? Item.TopRight : Item.TopLeft
        menu.x = alignRight ? parent.width - menu.width - margin : margin
        menu.y = y + constants.paddingXSmall
        menu.open()
    }

    function deselect() {
        currentIndex = -1
    }

    delegate: KryptonMenuItem { }
}

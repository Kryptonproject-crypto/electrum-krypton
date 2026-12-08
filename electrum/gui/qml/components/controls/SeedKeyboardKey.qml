import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

Pane {
    id: root

    property string key
    property int keycode: -1

    property QtObject kbd
    padding: 2

    function emitKeyEvent() {
        if (keycode == -1) {
            keycode = parseInt(key, 36) - 9 + 0x40 // map a-z char to key code
        }
        kbd.keyEvent(keycode, key)
    }

    // Krypton style: rounded key caps
    background: Item {
        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 8
            color: constants.brandSurfaceHigh
            border.width: 1
            border.color: constants.brandOutline
        }
    }

    FlatButton {
        anchors.fill: parent

        focusPolicy: Qt.NoFocus
        autoRepeat: true
        autoRepeatDelay: 750

        padding: 0

        onClicked: {
            emitKeyEvent()
        }

        // send keyevent again, otherwise it is ignored
        onDoubleClicked: {
            emitKeyEvent()
        }

        Label {
            anchors.centerIn: parent
            text: key
            font.pixelSize: Math.max(root.height * 0.5, constants.fontSizeSmall)
            color: constants.brandText
            verticalAlignment: Text.AlignVCenter
        }
    }
}

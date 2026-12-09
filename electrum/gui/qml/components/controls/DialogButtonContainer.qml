import QtQuick
import QtQuick.Layouts

ButtonContainer {
    id: root
    separatorColor: constants.brandOutline
    background: Rectangle {
        color: "transparent"
    }
    headerComponent: Component {
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: constants.brandOutline
        }
    }
}

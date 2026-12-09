import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Controls.impl

// Large rounded gradient button used for the main wallet actions (Receive / Send).
AbstractButton {
    id: control

    property color gradientStart: constants.brandCyan
    property color gradientEnd: constants.brandBlue

    implicitHeight: 52
    implicitWidth: 140
    padding: constants.paddingMedium

    font.pixelSize: constants.fontSizeMedium
    font.bold: true
    icon.width: constants.iconSizeMedium
    icon.height: constants.iconSizeMedium
    icon.color: '#ffffff'
    display: AbstractButton.TextBesideIcon
    spacing: constants.paddingSmall

    contentItem: IconLabel {
        spacing: control.spacing
        display: control.display
        icon: control.icon
        text: control.text
        font: control.font
        color: '#ffffff'
    }

    background: Rectangle {
        radius: height / 2
        opacity: control.enabled ? 1 : 0.4
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: control.gradientStart }
            GradientStop { position: 1.0; color: control.gradientEnd }
        }

        // press feedback
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: '#000000'
            opacity: control.down ? 0.25 : 0
            Behavior on opacity { NumberAnimation { duration: 120 } }
        }

        // press-and-hold progress, mirrors FlatButton's indicator
        Rectangle {
            id: holdIndicator
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottomMargin: 6
            height: 3
            radius: 1.5
            color: '#ffffff'
            width: 0
            opacity: 0
            states: State {
                name: 'pressing'
                when: control.pressed
                PropertyChanges { target: holdIndicator; width: control.width * 0.6; opacity: 0.9 }
            }
            transitions: Transition {
                to: 'pressing'
                SequentialAnimation {
                    PauseAnimation { duration: 200 }
                    NumberAnimation { properties: 'width,opacity'; duration: 600 }
                }
            }
        }
    }
}

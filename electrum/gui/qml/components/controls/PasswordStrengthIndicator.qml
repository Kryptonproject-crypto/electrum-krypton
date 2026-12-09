import QtQuick 2.6
import QtQuick.Controls 2.1
import QtQuick.Controls.Material 2.0

Rectangle {
    property string password
    property int strength: 0
    property color strengthColor
    property string strengthText

    onPasswordChanged: checkPasswordStrength(password)

    function checkPasswordStrength() {
        var _strength = Daemon.passwordStrength(password)
        var map = {
            0: [constants.colorDebit, qsTr('Weak')],
            1: ['#ffc94d', qsTr('Medium')],
            2: [constants.colorCredit, qsTr('Strong')],
            3: [constants.colorCredit, qsTr('Very Strong')]
        }
        strength = password.length ? _strength + 1 : 0
        strengthText = password.length ? map[_strength][1] : ''
        strengthColor = map[_strength][0]
    }

    // Krypton style: four rounded segments with the strength text on the right
    implicitHeight: strengthLabel.implicitHeight
    height: implicitHeight
    color: 'transparent'

    Row {
        id: segments
        anchors.left: parent.left
        anchors.right: strengthLabel.left
        anchors.rightMargin: constants.paddingSmall
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
        Repeater {
            model: 4
            Rectangle {
                width: (segments.width - 3 * segments.spacing) / 4
                height: 6
                radius: 3
                color: index < strength ? strengthColor : constants.brandOutline
            }
        }
    }

    Label {
        id: strengthLabel
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 90
        horizontalAlignment: Text.AlignRight
        text: strengthText
        font.pixelSize: constants.fontSizeSmall
        color: strength ? strengthColor : constants.mutedForeground
    }
}

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import "../controls"

WizardComponent {
    valid: true
    last: true

    Flickable {
        anchors.fill: parent
        contentHeight: mainLayout.height
        clip: true
        interactive: height < contentHeight

        ColumnLayout {
            id: mainLayout
            width: parent.width
            spacing: constants.paddingLarge

            Image {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: constants.paddingLarge
                Layout.preferredWidth: 96
                Layout.preferredHeight: 96
                source: Qt.resolvedUrl('../../../icons/krypton_logo.png')
                sourceSize.width: 192
                sourceSize.height: 192
            }

            Label {
                Layout.fillWidth: true
                text: qsTr("Terms of Use")
                font.pixelSize: constants.fontSizeLarge
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
            }

            Label {
                Layout.fillWidth: true
                text: wiz.termsOfUseText
                wrapMode: Text.WordWrap
                font.pixelSize: constants.fontSizeMedium
                padding: constants.paddingSmall
            }
        }
    }
}

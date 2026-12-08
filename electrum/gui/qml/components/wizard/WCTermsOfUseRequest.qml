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
                Layout.preferredWidth: 88
                Layout.preferredHeight: 88
                source: Qt.resolvedUrl('../../../icons/krypton_logo.png')
                sourceSize.width: 192
                sourceSize.height: 192
            }

            Label {
                Layout.fillWidth: true
                text: qsTr('Welcome to Krypton Wallet')
                font.pixelSize: constants.fontSizeXLarge
                font.bold: true
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
            }
            Label {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: -constants.paddingSmall
                text: 'KYP'
                color: constants.brandCyan
                font.bold: true
                font.letterSpacing: 10
            }
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 96
                Layout.preferredHeight: 3
                radius: 1.5
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: constants.brandCyan }
                    GradientStop { position: 0.5; color: constants.brandBlue }
                    GradientStop { position: 1.0; color: constants.brandViolet }
                }
            }

            Heading {
                Layout.leftMargin: constants.paddingSmall
                text: qsTr('Terms of Use')
            }

            TextHighlightPane {
                Layout.fillWidth: true
                Layout.bottomMargin: constants.paddingLarge
                padding: constants.paddingLarge
                Label {
                    width: parent.width
                    text: wiz.termsOfUseText
                    wrapMode: Text.WordWrap
                    font.pixelSize: constants.fontSizeMedium
                    lineHeight: 1.15
                }
            }
        }
    }
}

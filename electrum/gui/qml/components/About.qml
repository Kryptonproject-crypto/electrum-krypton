import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import "controls"

Pane {
    objectName: 'About'

    property string title: qsTr("About Krypton Wallet")

    Flickable {
        anchors.fill: parent
        contentHeight: rootLayout.height
        interactive: height < contentHeight

        GridLayout {
            id: rootLayout
            columns: 2
            width: parent.width

            ColumnLayout {
                Layout.columnSpan: 2
                Layout.preferredWidth: rootLayout.width
                Layout.topMargin: constants.paddingXLarge
                Layout.bottomMargin: constants.paddingXLarge
                spacing: constants.paddingSmall

                Image {
                    id: electrum_logo
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 128
                    Layout.preferredHeight: 128
                    source: '../../icons/krypton_logo.png'
                    sourceSize.width: 256
                    sourceSize.height: 256
                }
                Label {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: constants.paddingMedium
                    text: 'Krypton Wallet'
                    font.pixelSize: constants.fontSizeXXLarge
                    font.bold: true
                }
                Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: 'KYP'
                    color: constants.brandCyan
                    font.pixelSize: constants.fontSizeMedium
                    font.bold: true
                    font.letterSpacing: 10
                }
                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: constants.paddingMedium
                    Layout.preferredWidth: 96
                    Layout.preferredHeight: 3
                    radius: 1.5
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: constants.brandCyan }
                        GradientStop { position: 1.0; color: constants.brandViolet }
                    }
                }
                Label {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: constants.paddingMedium
                    Layout.maximumWidth: rootLayout.width - 2 * constants.paddingXLarge
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: qsTr('A fast, lightweight and fair Proof-of-Work blockchain.')
                    color: constants.mutedForeground
                }
                Tag {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: constants.paddingMedium
                    text: qsTr('Version %1').arg(BUILD.krypton_wallet_version)
                    font.pixelSize: constants.fontSizeSmall
                    border.color: constants.brandCyan
                    labelcolor: constants.brandCyan
                }
            }

            Label {
                text: qsTr('Based on')
                Layout.alignment: Qt.AlignRight
                color: constants.mutedForeground
            }
            Label {
                text: 'Electrum ' + BUILD.electrum_version
            }
            Label {
                text: qsTr('Protocol version')
                Layout.alignment: Qt.AlignRight
                color: constants.mutedForeground
            }
            Label {
                text: BUILD.protocol_version
            }
            Label {
                text: qsTr('Qt Version')
                Layout.alignment: Qt.AlignRight
                color: constants.mutedForeground
            }
            Label {
                text: BUILD.qt_version
            }
            Label {
                text: qsTr('PyQt Version')
                Layout.alignment: Qt.AlignRight
                color: constants.mutedForeground
            }
            Label {
                text: BUILD.pyqt_version
            }
            Label {
                text: qsTr('License')
                Layout.alignment: Qt.AlignRight
                color: constants.mutedForeground
            }
            Label {
                text: qsTr('MIT License')
            }
            Label {
                text: qsTr('Homepage')
                Layout.alignment: Qt.AlignRight
                color: constants.mutedForeground
            }
            Label {
                text: '<a href="https://krypton-explorer.org">https://krypton-explorer.org</a>'
                textFormat: Text.RichText
                linkColor: constants.brandCyan
                onLinkActivated: Qt.openUrlExternally(link)
            }
            Label {
                text: qsTr('Developers')
                Layout.alignment: Qt.AlignRight
                color: constants.mutedForeground
            }
            Label {
                text: 'Krypton project\nBased on Electrum by Thomas Voegtlin,\nSomberNight, Sander van Grieken, Felix B.'
                Layout.fillWidth: true
                wrapMode: Text.Wrap
            }
            Item {
                width: 1
                height: constants.paddingXLarge
                Layout.columnSpan: 2
            }
            Label {
                text: qsTr('A fork of Electrum, adapted for the Krypton network. Not affiliated with Electrum Technologies GmbH.')
                Layout.columnSpan: 2
                Layout.fillWidth: true
                Layout.maximumWidth: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                font.pixelSize: constants.fontSizeSmall
            }
        }
    }

}

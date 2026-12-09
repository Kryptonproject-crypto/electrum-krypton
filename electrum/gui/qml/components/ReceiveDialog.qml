import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQml.Models

import org.electrum 1.0

import "controls"

ElDialog {
    id: dialog

    title: qsTr('Receive Payment')
    iconSource: Qt.resolvedUrl('../../icons/krypton/receive.svg')

    property string key
    property bool isLightning: request.isLightning

    property string _bolt11: request.bolt11
    property string _bip21uri: request.bip21
    property string _address: request.address
    property bool _render_qr: false // delay qr rendering until dialog is shown

    signal requestPaid

    padding: 0

    function getPaidTxid() {
        return request.paidTxid
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Flickable {
            Layout.preferredWidth: parent.width
            Layout.fillHeight: true

            leftMargin: constants.paddingLarge
            rightMargin: constants.paddingLarge

            contentHeight: rootLayout.height
            clip: true
            interactive: height < contentHeight

            ColumnLayout {
                id: rootLayout
                width: parent.width
                spacing: constants.paddingMedium

                // QR code on a rounded white card
                Rectangle {
                    id: qrbg
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: constants.paddingLarge
                    Layout.preferredWidth: Math.min(dialog.width * 0.82, 420)
                    Layout.preferredHeight: Layout.preferredWidth
                    radius: constants.cardRadius
                    color: 'white'

                    QRImage {
                        anchors.centerIn: parent
                        qrdata: _bolt11
                            ? _bolt11
                            : _bip21uri
                                ? _bip21uri
                                : _address
                        render: _render_qr
                        enableToggleText: true
                    }
                }

                Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: qsTr('Scan to pay with any Krypton wallet')
                    font.pixelSize: constants.fontSizeSmall
                    color: constants.mutedForeground
                }

                // the address itself, tap to copy
                TextHighlightPane {
                    id: addressPane
                    visible: _address !== ''
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: qrbg.width
                    padding: constants.paddingMedium

                    RowLayout {
                        width: parent.width
                        spacing: constants.paddingMedium
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: constants.paddingXXSmall
                            Label {
                                text: qsTr('KYP address').toUpperCase()
                                font.pixelSize: constants.fontSizeXSmall
                                font.bold: true
                                font.letterSpacing: 1.5
                                color: constants.brandCyan
                            }
                            Label {
                                Layout.fillWidth: true
                                text: _address
                                font.family: FixedFont
                                font.pixelSize: constants.fontSizeSmall
                                wrapMode: Text.WrapAnywhere
                            }
                        }
                        Image {
                            Layout.preferredWidth: constants.iconSizeMedium
                            Layout.preferredHeight: constants.iconSizeMedium
                            source: '../../icons/krypton/copy.svg'
                        }
                    }
                    TapHandler {
                        onTapped: {
                            AppController.textToClipboard(_address)
                            toaster.show(addressPane, qsTr('Address copied!'))
                        }
                    }
                }

                // request details
                TextHighlightPane {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: qrbg.width
                    Layout.bottomMargin: constants.paddingLarge
                    padding: constants.paddingMedium

                    GridLayout {
                        width: parent.width
                        columns: 2
                        columnSpacing: constants.paddingLarge

                        Label {
                            text: qsTr('Status')
                            color: constants.mutedForeground
                        }
                        Label {
                            Layout.fillWidth: true
                            text: request.status_str
                            font.bold: true
                            wrapMode: Text.Wrap
                        }
                        Label {
                            text: qsTr('Message')
                            color: constants.mutedForeground
                        }
                        Label {
                            visible: request.message
                            Layout.fillWidth: true
                            text: request.message
                            wrapMode: Text.Wrap
                        }
                        Label {
                            visible: !request.message
                            Layout.fillWidth: true
                            text: qsTr('unspecified')
                            color: constants.mutedForeground
                        }
                        Label {
                            text: qsTr('Amount')
                            color: constants.mutedForeground
                        }
                        FormattedAmount {
                            visible: !request.amount.isEmpty
                            valid: !request.amount.isEmpty
                            amount: request.amount
                        }
                        Label {
                            visible: request.amount.isEmpty
                            text: qsTr('any amount')
                            color: constants.mutedForeground
                        }
                    }
                }
            }

        }

        DialogButtonContainer {
            id: buttons
            Layout.fillWidth: true

            FlatButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1

                icon.source: '../../icons/krypton/copy.svg'
                icon.color: 'transparent'
                text: qsTr('Copy')
                onClicked: {
                    AppController.textToClipboard(_bolt11
                        ? _bolt11.toLowerCase()
                        : _bip21uri
                            ? _bip21uri
                            : _address
                    )
                    toaster.show(this, qsTr('Copied!'))
                }
            }
            FlatButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1

                icon.source: '../../icons/krypton/share.svg'
                text: qsTr('Share')
                onClicked: {
                    enabled = false
                    AppController.doShare(
                        _bolt11
                            ? _bolt11.toLowerCase()
                            : _bip21uri
                                ? _bip21uri
                                : _address,
                        _bolt11 || _bip21uri
                            ? qsTr('Payment Request')
                            : qsTr('Onchain address')
                    )
                    enabled = true
                }
            }
        }
    }

    RequestDetails {
        id: request
        wallet: Daemon.currentWallet
        onStatusChanged: {
            if (status == RequestDetails.Paid || status == RequestDetails.Unconfirmed) {
                requestPaid()
            }
        }
    }

    Toaster {
        id: toaster
    }

    Component.onCompleted: {
        request.key = dialog.key
    }

    // hack. delay qr rendering until dialog is shown
    Connections {
        target: dialog.enter
        function onRunningChanged() {
            if (!dialog.enter.running) {
                dialog._render_qr = true
            }
        }
    }
}

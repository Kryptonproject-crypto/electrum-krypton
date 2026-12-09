import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.electrum 1.0

import "controls"

Pane {
    id: rootItem
    objectName: 'BalanceDetails'

    padding: 0

    ColumnLayout {
        id: rootLayout
        anchors.fill: parent
        spacing: 0

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true

            contentHeight: flickableRoot.height
            clip:true
            interactive: height < contentHeight

            Pane {
                id: flickableRoot
                width: parent.width
                padding: constants.paddingLarge

                ColumnLayout {
                    width: parent.width
                    spacing: constants.paddingLarge

                    InfoTextArea {
                        Layout.fillWidth: true
                        Layout.bottomMargin: constants.paddingLarge
                        visible: Daemon.currentWallet.synchronizing || !Network.isConnected
                        text: Daemon.currentWallet.synchronizing
                                  ? qsTr('Your wallet is not synchronized. The displayed balance may be inaccurate.')
                                  : qsTr('Your wallet is not connected to a Krypton server. The displayed balance may be outdated.')
                        iconStyle: InfoTextArea.IconStyle.Warn
                    }

                    Heading {
                        text: qsTr('Wallet balance')
                    }

                    // total, in the "key figure" style of the Krypton whitepaper
                    TextHighlightPane {
                        Layout.fillWidth: true
                        padding: constants.paddingXLarge

                        ColumnLayout {
                            width: parent.width
                            spacing: constants.paddingXSmall

                            Label {
                                text: qsTr('Total').toUpperCase()
                                font.pixelSize: constants.fontSizeSmall
                                font.bold: true
                                font.letterSpacing: 1.5
                                color: constants.mutedForeground
                            }
                            RowLayout {
                                spacing: constants.paddingSmall
                                Label {
                                    Layout.alignment: Qt.AlignBaseline
                                    text: constants.trimAmount(Config.formatSats(Daemon.currentWallet.totalBalance))
                                    font.pixelSize: constants.fontSizeXXLarge + 4
                                    font.bold: true
                                    color: constants.brandVioletLight
                                }
                                Label {
                                    Layout.alignment: Qt.AlignBaseline
                                    text: Config.baseUnit
                                    font.pixelSize: constants.fontSizeLarge
                                    font.bold: true
                                    color: constants.brandCyan
                                }
                            }
                            Label {
                                visible: Daemon.fx.enabled
                                text: '≈ ' + Daemon.fx.fiatValue(Daemon.currentWallet.totalBalance, false) + ' ' + Daemon.fx.fiatCurrency
                                color: constants.mutedForeground
                            }

                            // composition bar
                            Rectangle {
                                id: compositionBar
                                visible: parts.length > 0
                                Layout.fillWidth: true
                                Layout.topMargin: constants.paddingMedium
                                Layout.preferredHeight: 10
                                radius: 5
                                color: constants.brandOutline
                                clip: true

                                property var parts: []
                                property real total: 0

                                function update() {
                                    var p = Daemon.currentWallet.getBalancesForPiechart()
                                    total = p['total']
                                    var all = [
                                        { key: 'confirmed', text: qsTr('Confirmed'), color: constants.brandCyan },
                                        { key: 'unconfirmed', text: qsTr('Unconfirmed'), color: constants.brandVioletLight },
                                        { key: 'frozen', text: qsTr('Frozen'), color: constants.colorPiechartFrozen },
                                        { key: 'unmatured', text: qsTr('Unmatured'), color: constants.colorWarning },
                                        { key: 'lightning', text: qsTr('Lightning'), color: constants.colorPiechartLightning }
                                    ]
                                    var result = []
                                    for (var i = 0; i < all.length; i++) {
                                        var v = p[all[i].key]
                                        if (v > 0) {
                                            all[i].sats = v
                                            all[i].v = total > 0 ? v / total : 0
                                            result.push(all[i])
                                        }
                                    }
                                    parts = result
                                }

                                Row {
                                    anchors.fill: parent
                                    Repeater {
                                        model: compositionBar.parts
                                        Rectangle {
                                            width: compositionBar.width * modelData.v
                                            height: compositionBar.height
                                            color: modelData.color
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // one line per part of the balance
                    Repeater {
                        model: compositionBar.parts
                        TextHighlightPane {
                            Layout.fillWidth: true
                            padding: constants.paddingLarge
                            RowLayout {
                                width: parent.width
                                spacing: constants.paddingMedium
                                Rectangle {
                                    Layout.preferredWidth: 4
                                    Layout.preferredHeight: 28
                                    radius: 2
                                    color: modelData.color
                                }
                                ColumnLayout {
                                    spacing: 0
                                    Label {
                                        text: modelData.text
                                        font.bold: true
                                    }
                                    Label {
                                        text: Math.round(modelData.v * 1000) / 10 + ' %'
                                        font.pixelSize: constants.fontSizeSmall
                                        color: constants.mutedForeground
                                    }
                                }
                                Label {
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignRight
                                    text: constants.trimAmount(Config.formatSats(modelData.sats)) + ' ' + Config.baseUnit
                                    font.bold: true
                                }
                            }
                        }
                    }

                    Heading {
                        text: qsTr('Lightning Liquidity')
                        visible: Daemon.currentWallet.isLightning
                    }
                    GridLayout {
                        Layout.alignment: Qt.AlignHCenter
                        visible: Daemon.currentWallet && Daemon.currentWallet.isLightning
                        columns: 2
                        Label {
                            text: qsTr('Can send')
                        }
                        FormattedAmount {
                            amount: Daemon.currentWallet.lightningCanSend
                        }
                        Label {
                            text: qsTr('Can receive')
                        }
                        FormattedAmount {
                            amount: Daemon.currentWallet.lightningCanReceive
                        }
                    }
                }
            }
        }

        ButtonContainer {
            Layout.fillWidth: true
            // only Lightning actions in here; Krypton has no Lightning
            visible: Daemon.currentWallet.isLightning
            FlatButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                text: qsTr('Lightning swap');
                visible: Daemon.currentWallet.isLightning
                enabled: Daemon.currentWallet.lightningCanSend.satsInt > 0 || Daemon.currentWallet.lightningCanReceive.satsInt > 0
                icon.source: Qt.resolvedUrl('../../icons/krypton/refresh.svg')
                onClicked: app.startSwap()
            }

            FlatButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                text: qsTr('Open Channel')
                visible: Daemon.currentWallet.isLightning
                enabled: Daemon.currentWallet.confirmedBalance.satsInt > 0
                onClicked: {
                    var dialog = openChannelDialog.createObject(rootItem)
                    dialog.open()
                }
                icon.source: '../../icons/lightning.png'
            }

        }
    }
    property color navigationBarBackgroundColor: constants.highlightBackground

    Component {
        id: openChannelDialog
        OpenChannelDialog {
            onClosed: destroy()
        }
    }

    Connections {
        target: Daemon.currentWallet
        function onBalanceChanged() {
            compositionBar.update()
        }
    }

    Component.onCompleted: {
        compositionBar.update()
    }

}

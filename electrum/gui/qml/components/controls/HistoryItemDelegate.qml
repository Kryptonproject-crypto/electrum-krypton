import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.electrum 1.0

Item {
    id: delegate
    width: ListView.view.width
    height: delegateLayout.height

    // expose delegate model for scroll indicator
    property var delegateModel: model

    readonly property bool listDragActive: ListView.view.dragScrolling
    onListDragActiveChanged:
        // refresh the fiat label once drags-scroll gets released
        if (!listDragActive) {
            fiatLabel.updateText()
    }

    // reuseItems is enabled on the parent ListView. If a delegate item goes out of view it is not destroyed but
    // stored in a pool and re-used when a new delegate is required.
    property bool pooled: false
    ListView.onPooled: pooled = true
    ListView.onReused: {
        // Variables that are not bound directly to the model have to be updated when the delegate instance is reused.
        pooled = false
        valueLabel.updateText()
        fiatLabel.updateText()
    }

    ColumnLayout {
        id: delegateLayout
        width: parent.width
        spacing: 0

        ItemDelegate {
            id: itemDelegate
            Layout.fillWidth: true
            Layout.leftMargin: constants.paddingLarge
            Layout.rightMargin: constants.paddingLarge
            Layout.preferredHeight: txinfo.height + 2 * constants.paddingMedium

            // plain card; the Material press ripple flickers on rows during touch scroll
            background: Rectangle {
                radius: constants.paddingMedium
                color: itemDelegate.down ? constants.brandSurfaceHigh : constants.brandSurface
            }

            onClicked: {
                if (model.lightning) {
                    var page = app.stack.push(Qt.resolvedUrl('../LightningPaymentDetails.qml'), {'key': model.key})
                    page.detailsChanged.connect(function() {
                        // update listmodel when details change
                        visualModel.model.updateTxLabel(model.key, page.label)
                    })
                } else {
                    var page = app.stack.push(Qt.resolvedUrl('../TxDetails.qml'), {'txid': model.key})
                    page.detailsChanged.connect(function() {
                        // update listmodel when details change
                        visualModel.model.updateTxLabel(model.key, page.label)
                    })
                }
            }

            RowLayout {
                id: txinfo
                x: constants.paddingMedium
                y: constants.paddingMedium
                width: itemDelegate.width - 2 * constants.paddingMedium
                spacing: constants.paddingMedium

                readonly property bool incoming: model.value.satsInt >= 0
                readonly property color directionColor: incoming ? constants.colorCredit : constants.colorDebit

                // direction badge, with the confirmation status in the corner
                Item {
                    Layout.preferredWidth: 40
                    Layout.preferredHeight: 40
                    Layout.alignment: Qt.AlignVCenter

                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: constants.colorAlpha(txinfo.directionColor, 0.14)
                    }
                    Image {
                        anchors.centerIn: parent
                        width: 22
                        height: 22
                        sourceSize.width: 44
                        sourceSize.height: 44
                        source: model.lightning
                            ? '../../../icons/lightning.png'
                            : txinfo.incoming
                                ? '../../../icons/krypton_tx_in.png'
                                : '../../../icons/krypton_tx_out.png'
                    }
                    Rectangle {
                        id: statusBadge
                        readonly property bool pending: !model.lightning &&
                            (!model.complete || model.section == 'local' || model.confirmations < 6)
                        visible: pending
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.rightMargin: -3
                        anchors.bottomMargin: -3
                        width: 18
                        height: 18
                        radius: 9
                        color: constants.brandSurface
                        Image {
                            readonly property variant tx_icons : [
                                '../../../icons/unconfirmed.png',
                                '../../../icons/clock1.png',
                                '../../../icons/clock2.png',
                                '../../../icons/clock3.png',
                                '../../../icons/clock4.png',
                                '../../../icons/clock5.png',
                                '../../../icons/krypton/check.svg'
                            ]
                            anchors.centerIn: parent
                            width: 14
                            height: 14
                            sourceSize.width: 28
                            sourceSize.height: 28
                            source: model.complete && model.section != 'local'
                                ? tx_icons[Math.max(0, Math.min(6, model.confirmations))]
                                : '../../../icons/offline_tx.png'
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: constants.paddingXXSmall
                    Label {
                        Layout.fillWidth: true
                        font.pixelSize: constants.fontSizeMedium
                        font.bold: model.label !== ''
                        text: model.label !== ''
                            ? model.label
                            : txinfo.incoming ? qsTr('Received') : qsTr('Sent')
                        color: Material.foreground
                        maximumLineCount: 1
                        elide: Text.ElideRight
                    }
                    Label {
                        Layout.fillWidth: true
                        font.pixelSize: constants.fontSizeSmall
                        text: model.date ? model.date : ''
                        color: constants.mutedForeground
                        elide: Text.ElideRight
                    }
                }

                ColumnLayout {
                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                    spacing: constants.paddingXXSmall
                    Label {
                        id: valueLabel
                        Layout.alignment: Qt.AlignRight
                        font.pixelSize: constants.fontSizeMedium
                        font.bold: true
                        color: txinfo.directionColor

                        function updateText() {
                            var amount = constants.trimAmount(Config.formatSats(model.value))
                            text = (model.value.satsInt > 0 ? '+' : '') + amount + ' ' + Config.baseUnit
                        }
                        Component.onCompleted: updateText()
                    }
                    Label {
                        id: fiatLabel
                        Layout.alignment: Qt.AlignRight
                        visible: text !== ''
                        font.pixelSize: constants.fontSizeSmall
                        color: constants.mutedForeground

                        function updateText() {
                            if (delegate.pooled || delegate.listDragActive || !Daemon.fx.enabled) {
                                text = ''
                            } else if (Daemon.fx.historicRates && model.timestamp) {
                                text = Daemon.fx.fiatValueHistoric(model.value, model.timestamp) + ' ' + Daemon.fx.fiatCurrency
                            } else {
                                if (Daemon.fx.isRecent(model.timestamp)) {
                                    text = Daemon.fx.fiatValue(model.value, false) + ' ' + Daemon.fx.fiatCurrency
                                } else {
                                    text = ''
                                }
                            }
                        }
                        Component.onCompleted: updateText()
                    }
                }
            }
        }

        // gap between cards
        Item {
            Layout.preferredWidth: 1
            Layout.preferredHeight: constants.paddingSmall
        }
    }
    // as the items in the model are not bindings to QObjects,
    // hook up events that might change the appearance
    Connections {
        target: Config
        function onBaseUnitChanged() { valueLabel.updateText() }
        function onThousandsSeparatorChanged() { valueLabel.updateText() }
    }

    Connections {
        target: Daemon.fx
        function onHistoricRatesChanged() { fiatLabel.updateText() }
        function onQuotesUpdated() { fiatLabel.updateText() }
        function onHistoryUpdated() { fiatLabel.updateText() }
        function onEnabledUpdated() { fiatLabel.updateText() }
    }

}

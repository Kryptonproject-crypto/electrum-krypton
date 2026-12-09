import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQml.Models
import QtQml

import "controls"

Pane {
    id: root

    padding: 0

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        ColumnLayout {
            Layout.fillWidth: true

            InfoTextArea {
                Layout.fillWidth: true
                Layout.margins: constants.paddingLarge
                Layout.bottomMargin: 0
                compact: true
                visible: !Config.userKnowsPressAndHold
                text: qsTr('To access this list from the main screen, press and hold the Send button')
            }

            Heading {
                Layout.leftMargin: constants.paddingLarge
                Layout.rightMargin: constants.paddingLarge
                text: qsTr('Saved Invoices')
            }

            Frame {
                background: Item { }

                verticalPadding: 0
                horizontalPadding: 0
                Layout.fillHeight: true
                Layout.fillWidth: true

                ElListView {
                    id: listview
                    anchors.fill: parent
                    clip: true
                    currentIndex: -1

                    model: DelegateModel {
                        id: delegateModel
                        model: Daemon.currentWallet.invoiceModel
                        delegate: InvoiceDelegate {
                            onClicked: {
                                var dialog = app.stack.getRoot().openInvoice(model.key)
                                dialog.invoiceAmountChanged.connect(function () {
                                    Daemon.currentWallet.invoiceModel.initModel()
                                })
                                listview.currentIndex = -1
                            }
                            onPressAndHold: listview.currentIndex = index
                        }
                    }

                    add: Transition {
                        NumberAnimation { properties: 'scale'; from: 0.75; to: 1; duration: 500 }
                        NumberAnimation { properties: 'opacity'; from: 0; to: 1; duration: 500 }
                    }
                    addDisplaced: Transition {
                        SpringAnimation { properties: 'y'; duration: 200; spring: 5; damping: 0.5; mass: 2 }
                    }

                    remove: Transition {
                        NumberAnimation { properties: 'scale'; to: 0.75; duration: 300 }
                        NumberAnimation { properties: 'opacity'; to: 0; duration: 300 }
                    }
                    removeDisplaced: Transition {
                        SequentialAnimation {
                            PauseAnimation { duration: 200 }
                            SpringAnimation { properties: 'y'; duration: 100; spring: 5; damping: 0.5; mass: 2 }
                        }
                    }

                    ScrollIndicator.vertical: ScrollIndicator { }

                    Label {
                        visible: listview.count == 0
                        anchors.centerIn: parent
                        width: listview.width * 4/5
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        text: qsTr('No saved invoices')
                        color: constants.mutedForeground
                        font.pixelSize: constants.fontSizeLarge
                    }
                }
            }

        }

        ButtonContainer {
            Layout.fillWidth: true

            FlatButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                text: qsTr('Delete')
                icon.source: '../../icons/krypton/delete.svg'
                visible: listview.currentIndex >= 0
                onClicked: {
                    Daemon.currentWallet.deleteInvoice(listview.currentItem.getKey())
                }
            }
            FlatButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                text: qsTr('View')
                icon.source: '../../icons/krypton/receive.svg'
                visible: listview.currentIndex >= 0
                onClicked: {
                    var dialog = app.stack.getRoot().openInvoice(listview.currentItem.getKey())
                    dialog.invoiceAmountChanged.connect(function () {
                        Daemon.currentWallet.invoiceModel.initModel()
                    })
                }
            }
        }
    }
    property color navigationBarBackgroundColor: constants.highlightBackground

}

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.electrum 1.0

import "controls"

Pane {
    id: rootItem
    objectName: 'Wallets'

    padding: 0

    property string title: qsTr('Wallets')

    function createWallet() {
        var dialog = app.newWalletWizard.createObject(app)
        dialog.open()
        dialog.walletCreated.connect(function() {
            Daemon.availableWallets.reload()
            // and load the new wallet
            Daemon.loadWallet(dialog.path, dialog.wizard_data['password'])
        })
    }

    ColumnLayout {
        id: rootLayout
        anchors.fill: parent
        spacing: 0

        ColumnLayout {
            Layout.fillWidth: true

            Heading {
                Layout.leftMargin: constants.paddingLarge
                Layout.rightMargin: constants.paddingLarge
                text: qsTr('Wallets')
            }

            Frame {
                id: detailsFrame
                Layout.fillWidth: true
                Layout.fillHeight: true
                verticalPadding: constants.paddingSmall
                horizontalPadding: 0
                background: Item { }

                ElListView {
                    id: listview
                    anchors.fill: parent
                    clip: true
                    model: Daemon.availableWallets

                    spacing: constants.paddingSmall
                    leftMargin: constants.paddingLarge
                    rightMargin: constants.paddingLarge
                    delegate: ItemDelegate {
                        id: walletDelegate
                        width: ListView.view.width - 2 * constants.paddingLarge
                        height: row.height + 2 * constants.paddingMedium
                        background: Rectangle {
                            radius: constants.paddingMedium
                            color: walletDelegate.down ? constants.brandSurfaceHigh : constants.brandSurface
                            border.color: Daemon.currentWallet && model.name == Daemon.currentWallet.name
                                ? constants.colorAlpha(constants.brandCyan, 0.6)
                                : constants.brandOutline
                        }

                        onClicked: {
                            if (!Daemon.currentWallet || Daemon.currentWallet.name != model.name) {
                                if (!Daemon.loading) // wallet load in progress
                                    Daemon.loadWallet(model.path)
                            } else {
                                app.stack.pop()
                            }
                        }

                        RowLayout {
                            id: row
                            spacing: constants.paddingMedium
                            x: constants.paddingMedium
                            y: constants.paddingMedium
                            width: parent.width - 2 * constants.paddingMedium

                            Image {
                                id: walleticon
                                source: "../../icons/krypton_logo.png"
                                fillMode: Image.PreserveAspectFit
                                Layout.preferredWidth: constants.iconSizeLarge + 8
                                Layout.preferredHeight: constants.iconSizeLarge + 8
                                sourceSize.width: 80
                                sourceSize.height: 80
                                opacity: model.active ? 1 : 0.5
                            }

                            Label {
                                Layout.fillWidth: true
                                font.pixelSize: constants.fontSizeLarge
                                font.bold: true
                                text: model.name
                                elide: Label.ElideRight
                                color: model.active ? Material.foreground : Qt.darker(Material.foreground, 1.20)
                            }

                            Tag {
                                visible: Daemon.currentWallet && model.name == Daemon.currentWallet.name
                                text: qsTr('Current')
                                border.color: constants.brandCyan
                                font.bold: true
                                labelcolor: constants.brandCyan
                            }
                            Tag {
                                visible: model.active
                                text: qsTr('Active')
                                border.color: constants.colorCredit
                                labelcolor: constants.colorCredit
                            }
                            Tag {
                                visible: !model.active
                                text: qsTr('Not loaded')
                                border.color: constants.mutedForeground
                                labelcolor: constants.mutedForeground
                            }
                        }
                    }

                    ScrollIndicator.vertical: ScrollIndicator { }
                }
            }

        }

        ButtonContainer {
            Layout.fillWidth: true
            FlatButton {
                Layout.fillWidth: true
                text: qsTr('Create Wallet')
                icon.source: '../../icons/krypton/add.svg'
                onClicked: {
                    if (Daemon.availableWallets.rowCount() > 0 && Config.walletShouldUseSinglePassword
                        && (!Daemon.singlePassword || Daemon.numWalletsWithPassword(Daemon.singlePassword) < 1)) {
                        // if the user has wallets but hasn't unlocked any wallet yet force them to do so.
                        // this ensures they know at least one wallets password and can complete the wizard
                        // where they will need to enter the password of an existing wallet.
                        var dialog = app.messageDialog.createObject(app, {
                            title: qsTr('Wallet unlock required'),
                            text: qsTr("You have to unlock any existing wallet first before creating a new wallet."),
                        })
                        dialog.open()
                    } else {
                        rootItem.createWallet()
                    }
                }
            }
        }
    }
    property color navigationBarBackgroundColor: constants.brandSurface

    Connections {
        target: Daemon
        function onWalletLoaded() {
            if (app.stack.currentItem.objectName == 'Wallets')
                if (app.stack.getRoot().objectName == 'Wallets') {
                    app.stack.replaceRoot('WalletMainView.qml')
                } else {
                    app.stack.pop()
                }
        }
    }

}

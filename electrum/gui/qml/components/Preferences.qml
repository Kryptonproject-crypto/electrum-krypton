import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.electrum 1.0

import "controls"

Pane {
    id: preferences
    objectName: 'Properties'

    property string title: qsTr("Preferences")

    padding: 0

    // Krypton : doit rester aligne sur base_units dans electrum/util.py.
    // Cette liste est independante du Python : la changer d'un seul cote
    // fait afficher des unites que l'autre ne connait pas.
    property var _baseunits: ['KYP','mKYP','sat']

    Flickable {
        anchors.fill: parent
        contentHeight: prefsLayout.implicitHeight + 2 * constants.paddingLarge
        interactive: height < contentHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: prefsLayout
            x: constants.paddingLarge
            y: constants.paddingSmall
            width: parent.width - 2 * constants.paddingLarge
            spacing: constants.paddingSmall

            SettingsCard {
                title: qsTr('User Interface')

                SettingsComboRow {
                    id: language
                    text: qsTr('Language')
                    combo.textRole: 'text'
                    combo.valueRole: 'value'
                    combo.model: Config.languagesAvailable
                    onActivated: (value) => {
                        if (Config.language != value) {
                            Config.language = value
                            var dialog = app.messageDialog.createObject(app, {
                                text: qsTr('Please restart Krypton Wallet to activate the new GUI settings')
                            })
                            dialog.open()
                        }
                    }
                }

                SettingsComboRow {
                    id: baseUnit
                    text: qsTr('Base unit')
                    combo.model: _baseunits
                    onActivated: (value) => Config.baseUnit = value
                }

                SettingsSwitchRow {
                    id: thousands
                    text: qsTr('Add thousands separators to KYP amounts')
                    onToggled: (checked) => Config.thousandsSeparator = checked
                }

                SettingsSwitchRow {
                    id: setMaxBrightnessOnQrDisplay
                    visible: AppController.isAndroid()
                    text: qsTr('Increase brightness when displaying QR codes')
                    onToggled: (checked) => Config.setMaxBrightnessOnQrDisplay = checked
                }
            }

            SettingsCard {
                title: qsTr('Fiat Currency')

                SettingsSwitchRow {
                    id: fiatEnable
                    text: qsTr('Show fiat amounts')
                    onToggled: (checked) => Daemon.fx.enabled = checked
                }

                SettingsComboRow {
                    id: currencies
                    enabled: Daemon.fx.enabled
                    text: qsTr('Currency')
                    combo.model: Daemon.fx.currencies
                    onActivated: (value) => Daemon.fx.fiatCurrency = value
                }

                SettingsComboRow {
                    id: rateSources
                    enabled: Daemon.fx.enabled
                    text: qsTr('Exchange rate provider')
                    combo.model: Daemon.fx.rateSources
                    combo.onModelChanged: {
                        combo.currentIndex = combo.indexOfValue(Daemon.fx.rateSource)
                    }
                    onActivated: (value) => Daemon.fx.rateSource = value
                }

                SettingsSwitchRow {
                    id: historicRates
                    // hidden when the rate provider offers no price history (CoinPaprika)
                    visible: Daemon.fx.historicRatesAvailable
                    enabled: Daemon.fx.enabled
                    text: qsTr('Historic rates')
                    onToggled: (checked) => Daemon.fx.historicRates = checked
                }
            }

            SettingsCard {
                title: qsTr('Security')

                SettingsSwitchRow {
                    id: paymentAuthentication
                    property bool noWalletPassword: Daemon.currentWallet ? Daemon.currentWallet.verifyPassword('') : true
                    enabled: Daemon.currentWallet && !noWalletPassword
                    text: qsTr('Request authentication for payments')
                    // showing the toggle as checked even if the wallet has no password would be misleading
                    checked: Config.paymentAuthentication && !(Daemon.currentWallet && noWalletPassword)
                    onToggled: (checked) => {
                        // will request authentication when checked = false
                        Config.paymentAuthentication = checked
                    }
                }

                SettingsSwitchRow {
                    id: useBiometrics
                    // isAvailable checks phone support and if a fingerprint is enrolled on the system
                    enabled: Biometrics.isAvailable && Daemon.currentWallet
                    text: qsTr('Biometric authentication')
                    checked: Biometrics.isEnabled
                    onToggled: (checked) => {
                        if (checked) {
                            if (Daemon.singlePasswordEnabled) {
                                Biometrics.enable(Daemon.singlePassword)
                            } else {
                                useBiometrics.checked = false
                                var err = app.messageDialog.createObject(app, {
                                    title: qsTr('Unavailable'),
                                    text: [
                                        qsTr("Cannot activate biometric authentication because you have wallets with different passwords."),
                                        qsTr("To use biometric authentication you first need to change all wallet passwords to the same password.")
                                    ].join("\n")
                                })
                                err.open()
                            }
                        } else {
                            Biometrics.disableProtected()
                        }
                    }

                    Connections {
                        target: Biometrics
                        function onEnablingFailed(error) {
                            if (error === 'CANCELLED') {
                                return // don't show error popup
                            }
                            var err = app.messageDialog.createObject(app, {
                                text: qsTr('Failed to enable biometric authentication: ') + error
                            })
                            err.open()
                        }
                    }
                }

                SettingsSwitchRow {
                    id: disableScreenshots
                    enabled: AppController.isAndroid()
                    text: qsTr('Protect secrets from screenshots')
                    onToggled: (checked) => Config.alwaysAllowScreenshots = !checked
                }
            }

            SettingsCard {
                title: qsTr('Wallet behavior')

                SettingsSwitchRow {
                    id: spendUnconfirmed
                    text: qsTr('Spend unconfirmed')
                    onToggled: (checked) => Config.spendUnconfirmed = checked
                }

                SettingsSwitchRow {
                    id: freezeReusedAddressUtxos
                    text: Config.shortDescFor('WALLET_FREEZE_REUSED_ADDRESS_UTXOS')
                    onToggled: (checked) => Config.freezeReusedAddressUtxos = checked
                }

                SettingsSwitchRow {
                    id: syncLabels
                    text: qsTr('Synchronize labels')
                    onToggled: (checked) => AppController.setPluginEnabled('labels', checked)
                }

                SettingsSwitchRow {
                    id: psbtNostr
                    text: qsTr('Nostr Cosigner')
                    onToggled: (checked) => AppController.setPluginEnabled('psbt_nostr', checked)
                }
            }

            SettingsCard {
                title: qsTr('Advanced')

                SettingsSwitchRow {
                    id: enableDebugLogs
                    enabled: Config.canToggleDebugLogs
                    text: qsTr('Enable debug logs (for developers)')
                    onToggled: (checked) => Config.enableDebugLogs = checked
                }
            }

            Label {
                Layout.fillWidth: true
                Layout.topMargin: constants.paddingXLarge
                horizontalAlignment: Text.AlignHCenter
                text: 'Krypton Wallet ' + BUILD.krypton_wallet_version
                font.pixelSize: constants.fontSizeSmall
                color: constants.mutedForeground
            }
        }
    }

    Component.onCompleted: {
        language.combo.currentIndex = language.combo.indexOfValue(Config.language)
        baseUnit.combo.currentIndex = _baseunits.indexOf(Config.baseUnit)
        thousands.checked = Config.thousandsSeparator
        currencies.combo.currentIndex = currencies.combo.indexOfValue(Daemon.fx.fiatCurrency)
        historicRates.checked = Daemon.fx.historicRates
        rateSources.combo.currentIndex = rateSources.combo.indexOfValue(Daemon.fx.rateSource)
        fiatEnable.checked = Daemon.fx.enabled
        spendUnconfirmed.checked = Config.spendUnconfirmed
        freezeReusedAddressUtxos.checked = Config.freezeReusedAddressUtxos
        enableDebugLogs.checked = Config.enableDebugLogs
        disableScreenshots.checked = !Config.alwaysAllowScreenshots && AppController.isAndroid()
        setMaxBrightnessOnQrDisplay.checked = Config.setMaxBrightnessOnQrDisplay && AppController.isAndroid()
        syncLabels.checked = AppController.isPluginEnabled('labels')
        psbtNostr.checked = AppController.isPluginEnabled('psbt_nostr')
    }
}

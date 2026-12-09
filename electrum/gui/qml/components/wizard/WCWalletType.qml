import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import "../controls"

WizardComponent {
    valid: wallettypegroup.checkedButton !== null

    function apply() {
        // apply gets called when the page is rendered and implicitly
        // sets the first radio button or the last selected one when going back
        wizard_data['wallet_type'] = wallettypegroup.checkedButton.wallettype
        delete wizard_data['seed_type']
        if (wizard_data['wallet_type'] == 'standard' || wizard_data['wallet_type'] == 'krypton_core')
            wizard_data['seed_type'] = 'segwit'
        else if (wizard_data['wallet_type'] == '2fa')
            wizard_data['seed_type'] = '2fa_segwit'
        else if (wizard_data['wallet_type'] == 'multisig')
            wizard_data['seed_type'] = 'segwit'
    }

    ButtonGroup {
        id: wallettypegroup
    }

    ColumnLayout {
        width: parent.width
        spacing: constants.paddingMedium

        Label {
            Layout.fillWidth: true
            Layout.bottomMargin: constants.paddingSmall
            text: qsTr('What kind of wallet do you want to create?')
            font.pixelSize: constants.fontSizeLarge
            font.bold: true
            wrapMode: Text.Wrap
        }
        OptionCard {
            Layout.fillWidth: true
            ButtonGroup.group: wallettypegroup
            property string wallettype: 'standard'
            checked: true
            text: qsTr('Standard wallet')
            description: qsTr('Recommended. A single seed phrase protects and restores your KYP.')
        }
        OptionCard {
            Layout.fillWidth: true
            ButtonGroup.group: wallettypegroup
            property string wallettype: 'krypton_core'
            text: qsTr('Import from Krypton Core')
            description: qsTr('Move the KYP of your Krypton Core wallet to a new wallet with a recovery phrase.')
        }
        OptionCard {
            Layout.fillWidth: true
            ButtonGroup.group: wallettypegroup
            property string wallettype: '2fa'
            // the 2FA cosigning service (TrustedCoin) only exists for Bitcoin
            visible: false
            enabled: false
            text: qsTr('Wallet with two-factor authentication')
        }
        OptionCard {
            Layout.fillWidth: true
            ButtonGroup.group: wallettypegroup
            property string wallettype: 'multisig'
            text: qsTr('Multi-signature wallet')
            description: qsTr('Several keys are needed to spend, e.g. shared or company funds.')
        }
        OptionCard {
            Layout.fillWidth: true
            ButtonGroup.group: wallettypegroup
            property string wallettype: 'imported'
            text: qsTr('Import addresses or private keys')
            description: qsTr('Watch KYP addresses, or sweep existing private keys.')
        }
    }
}

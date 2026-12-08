import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import "../controls"

WizardComponent {
    valid: true
    wizard_title: qsTr('Network Configuration')

    function apply() {
        wizard_data['use_defaults'] = !config_proxy.checked && !config_server.checked
        wizard_data['want_proxy'] = config_proxy.checked
        wizard_data['autoconnect'] = !config_server.checked
    }

    ColumnLayout {
        width: parent.width
        spacing: constants.paddingMedium

        Label {
            Layout.fillWidth: true
            Layout.bottomMargin: constants.paddingSmall
            text: qsTr('Optional settings to customize your network connection')
            wrapMode: Text.WordWrap
            font.pixelSize: constants.fontSizeLarge
            font.bold: true
        }

        OptionCard {
            id: config_proxy
            checkStyle: true
            text: qsTr('Configure proxy')
            description: qsTr('Connect through Tor or another SOCKS proxy.')
            checked: false
            onCheckedChanged: checkIsLast()
        }
        OptionCard {
            id: config_server
            checkStyle: true
            text: qsTr('Select server')
            description: qsTr('Choose which Krypton server your wallet connects to.')
            checked: false
            onCheckedChanged: checkIsLast()
        }

        InfoTextArea {
            Layout.fillWidth: true
            Layout.topMargin: constants.paddingMedium
            compact: true
            iconStyle: InfoTextArea.IconStyle.Info
            text: qsTr("If you are unsure what this is, leave them unchecked and Krypton Wallet will automatically select servers.")
        }
    }
}

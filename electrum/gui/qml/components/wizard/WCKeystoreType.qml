import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import "../controls"

WizardComponent {
    valid: keystoregroup.checkedButton !== null

    function apply() {
        wizard_data['keystore_type'] = keystoregroup.checkedButton.keystoretype
    }

    ButtonGroup {
        id: keystoregroup
    }

    ColumnLayout {
        width: parent.width
        spacing: constants.paddingMedium

        Label {
            Layout.fillWidth: true
            Layout.bottomMargin: constants.paddingSmall
            wrapMode: Text.Wrap
            font.pixelSize: constants.fontSizeLarge
            font.bold: true
            text: qsTr('How do you want to set up this wallet?')
        }
        OptionCard {
            Layout.fillWidth: true
            ButtonGroup.group: keystoregroup
            property string keystoretype: 'createseed'
            checked: true
            text: qsTr('Create a new seed')
            description: qsTr('Start fresh: the app generates a new seed phrase for you to write down.')
        }
        OptionCard {
            Layout.fillWidth: true
            ButtonGroup.group: keystoregroup
            property string keystoretype: 'haveseed'
            text: qsTr('I already have a seed')
            description: qsTr('Restore an existing wallet from its seed phrase.')
        }
        OptionCard {
            Layout.fillWidth: true
            ButtonGroup.group: keystoregroup
            property string keystoretype: 'masterkey'
            text: qsTr('Use a master key')
            description: qsTr('Restore from an extended public or private key (advanced).')
        }
        OptionCard {
            Layout.fillWidth: true
            enabled: false
            visible: false
            ButtonGroup.group: keystoregroup
            property string keystoretype: 'hardware'
            text: qsTr('Use a hardware device')
        }
    }
}


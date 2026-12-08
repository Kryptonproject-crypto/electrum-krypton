import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import org.electrum 1.0

WizardComponent {
    valid: Daemon.isValidWalletName(wallet_name.text)

    function apply() {
        wizard_data['wallet_name'] = wallet_name.text
    }

    ColumnLayout {
        width: parent.width
        spacing: constants.paddingMedium

        Label {
            Layout.fillWidth: true
            text: qsTr('Name your wallet')
            font.pixelSize: constants.fontSizeLarge
            font.bold: true
            wrapMode: Text.Wrap
        }

        Label {
            Layout.fillWidth: true
            Layout.bottomMargin: constants.paddingSmall
            text: qsTr('Choose a name to recognize this wallet. It is only stored on this device.')
            color: constants.mutedForeground
            wrapMode: Text.Wrap
        }

        TextField {
            id: wallet_name
            Layout.fillWidth: true
            focus: true
            text: Daemon.suggestWalletName()
            placeholderText: qsTr('Wallet name')
            inputMethodHints: Qt.ImhNoPredictiveText
        }
    }

    Component.onCompleted: {
        wallet_name.forceActiveFocus()
    }
}

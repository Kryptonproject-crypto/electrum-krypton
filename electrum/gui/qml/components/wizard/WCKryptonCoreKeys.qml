import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.electrum 1.0

import "../controls"

// Krypton Wallet: import from Krypton Core.
// The private keys exported with 'dumpprivkey' are kept in the wizard data
// only (never written to the wallet file). The wizard then creates a new
// standard wallet with a recovery phrase, and the funds of the keys are
// swept into it as soon as the new wallet is loaded and connected.
WizardComponent {
    id: root
    securePage: true

    valid: _keysValid

    property bool _keysValid: false
    property bool _isAddress: false
    property int _keyCount: 0

    function apply() {
        wizard_data['krypton_core_keys'] = keys_ta.text.trim()
        wizard_data['wallet_type'] = 'standard'
        wizard_data['keystore_type'] = 'createseed'
        wizard_data['seed_type'] = 'segwit'
    }

    function verify(text) {
        var t = text.trim()
        _isAddress = t != '' && bitcoin.isAddressList(t)
        _keysValid = t != '' && bitcoin.isPrivateKeyList(t)
        _keyCount = _keysValid ? t.split(/\s+/).filter(function(k) { return k != '' }).length : 0
    }

    function addText(data) {
        data = data.trim()
        if (data == '')
            return
        if (keys_ta.text.trim() != '')
            keys_ta.text = keys_ta.text.trim() + '\n' + data
        else
            keys_ta.text = data
    }

    Flickable {
        anchors.fill: parent
        contentHeight: mainLayout.height
        clip: true
        interactive: height < contentHeight

        ColumnLayout {
            id: mainLayout
            width: parent.width
            spacing: constants.paddingMedium

            Label {
                Layout.fillWidth: true
                text: qsTr('Import from Krypton Core')
                font.pixelSize: constants.fontSizeLarge
                font.bold: true
                wrapMode: Text.Wrap
            }
            Label {
                Layout.fillWidth: true
                text: qsTr('Your KYP will be moved to a new wallet protected by a recovery phrase. Your Krypton Core wallet is not modified.')
                color: constants.mutedForeground
                wrapMode: Text.Wrap
            }

            // how to export the keys from Krypton Core
            Rectangle {
                Layout.fillWidth: true
                Layout.topMargin: constants.paddingSmall
                implicitHeight: steps.implicitHeight + 2 * constants.paddingLarge
                radius: constants.paddingMedium
                color: constants.brandSurface
                border.width: 1
                border.color: constants.brandOutline

                ColumnLayout {
                    id: steps
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: constants.paddingLarge
                    spacing: constants.paddingMedium

                    Repeater {
                        model: [
                            { text: qsTr('In Krypton Core, open the menu Window > Console.'), code: '' },
                            { text: qsTr('If your wallet is encrypted, unlock it first:'), code: 'walletpassphrase "…" 120' },
                            { text: qsTr('Type dumpprivkey followed by the address that holds your KYP:'), code: 'dumpprivkey kTS6UN2n…' },
                            { text: qsTr('Copy the key that is displayed and paste it below. Repeat for each address.'), code: '' }
                        ]
                        delegate: RowLayout {
                            Layout.fillWidth: true
                            spacing: constants.paddingMedium

                            Rectangle {
                                Layout.alignment: Qt.AlignTop
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24
                                radius: 12
                                color: constants.colorAlpha(constants.brandCyan, 0.16)
                                border.width: 1
                                border.color: constants.brandCyan
                                Label {
                                    anchors.centerIn: parent
                                    text: index + 1
                                    font.pixelSize: constants.fontSizeSmall
                                    font.bold: true
                                    color: constants.brandCyan
                                }
                            }

                            ColumnLayout {
                                id: stepColumn
                                Layout.fillWidth: true
                                spacing: constants.paddingXXSmall
                                Label {
                                    Layout.fillWidth: true
                                    text: modelData.text
                                    font.pixelSize: constants.fontSizeSmall
                                    color: constants.brandText
                                    wrapMode: Text.Wrap
                                }
                                // command to type in the Krypton Core console
                                Rectangle {
                                    visible: modelData.code != ''
                                    Layout.maximumWidth: stepColumn.width
                                    implicitWidth: codeLabel.implicitWidth + 2 * constants.paddingSmall
                                    implicitHeight: codeLabel.implicitHeight + constants.paddingSmall
                                    radius: 4
                                    color: constants.darkerDialogBackground
                                    border.width: 1
                                    border.color: constants.brandOutline
                                    Label {
                                        id: codeLabel
                                        anchors.centerIn: parent
                                        width: Math.min(implicitWidth, stepColumn.width - 2 * constants.paddingSmall)
                                        text: modelData.code
                                        font.family: FixedFont
                                        font.pixelSize: constants.fontSizeSmall
                                        color: constants.brandCyan
                                        elide: Text.ElideRight
                                    }
                                }
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: constants.paddingSmall
                spacing: 0

                Label {
                    Layout.fillWidth: true
                    text: qsTr('Private keys')
                    font.bold: true
                    color: constants.brandText
                }
                ToolButton {
                    icon.source: '../../../icons/krypton/paste.svg'
                    icon.color: 'transparent'
                    icon.height: constants.iconSizeMedium
                    icon.width: constants.iconSizeMedium
                    onClicked: addText(AppController.clipboardToText())
                }
                ToolButton {
                    icon.source: '../../../icons/krypton/scan.svg'
                    icon.color: 'transparent'
                    icon.height: constants.iconSizeMedium
                    icon.width: constants.iconSizeMedium
                    onClicked: {
                        var dialog = app.scanDialog.createObject(app, {
                            hint: qsTr('Scan a private key')
                        })
                        dialog.onFoundText.connect(function(data) {
                            addText(data)
                            dialog.close()
                        })
                        dialog.open()
                    }
                }
                ToolButton {
                    enabled: keys_ta.text != ''
                    opacity: enabled ? 1 : 0.35
                    icon.source: '../../../icons/krypton/clear.svg'
                    icon.color: 'transparent'
                    icon.height: constants.iconSizeMedium
                    icon.width: constants.iconSizeMedium
                    onClicked: keys_ta.text = ''
                }
            }

            ElTextArea {
                id: keys_ta
                Layout.fillWidth: true
                Layout.minimumHeight: 96
                font.family: FixedFont
                wrapMode: TextEdit.WrapAnywhere
                placeholderText: qsTr('One key per line')
                onTextChanged: verify(text)
                inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                background: PaneInsetBackground {
                    baseColor: constants.darkerDialogBackground
                }
            }

            // validation feedback
            Label {
                Layout.fillWidth: true
                visible: keys_ta.text.trim() != ''
                wrapMode: Text.Wrap
                font.pixelSize: constants.fontSizeSmall
                color: _keysValid ? constants.brandCyan : constants.colorError
                text: _keysValid
                    ? '✓ ' + (_keyCount > 1
                        ? qsTr('%1 private keys ready').arg(_keyCount)
                        : qsTr('1 private key ready'))
                    : _isAddress
                        ? qsTr('This is an address, not a private key. In Krypton Core, use dumpprivkey to get the key of this address.')
                        : qsTr('This is not a valid Krypton private key.')
            }

            InfoTextArea {
                Layout.fillWidth: true
                Layout.topMargin: constants.paddingSmall
                compact: true
                iconStyle: InfoTextArea.IconStyle.Warn
                text: qsTr('Never share your private keys. They are only used on this device to move your funds, and are not stored.')
            }
        }
    }

    Bitcoin {
        id: bitcoin
    }
}

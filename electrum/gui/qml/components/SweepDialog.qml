import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.electrum

import "controls"

ElDialog {
    id: root

    title: qsTr('Sweep private keys')
    iconSource: Qt.resolvedUrl('../../icons/krypton/sweep.svg')

    property bool valid: false
    property bool _isAddress: false
    property int _keyCount: 0
    property string privateKeys

    width: parent.width
    height: parent.height
    padding: 0

    function verify(text) {
        var t = text.trim()
        _isAddress = t != '' && bitcoin.isAddressList(t)
        valid = t != '' && bitcoin.isPrivateKeyList(t)
        _keyCount = valid ? t.split(/\s+/).filter(function(k) { return k != '' }).length : 0
    }

    function addText(data) {
        data = data.trim()
        if (data == '' || sweepkeys.text.includes(data))
            return
        if (sweepkeys.text.trim() != '')
            sweepkeys.text = sweepkeys.text.trim() + '\n' + data
        else
            sweepkeys.text = data
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: content.height
            clip: true
            interactive: height < contentHeight

            ColumnLayout {
                id: content
                x: constants.paddingLarge
                width: parent.width - 2 * constants.paddingLarge
                spacing: constants.paddingMedium

                Label {
                    Layout.fillWidth: true
                    Layout.topMargin: constants.paddingSmall
                    text: qsTr('All the KYP held by these private keys will be sent to this wallet, in a single transaction.')
                    color: constants.mutedForeground
                    wrapMode: Text.Wrap
                }

                // where the keys come from
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: hints.implicitHeight + 2 * constants.paddingLarge
                    radius: constants.paddingMedium
                    color: constants.brandSurface
                    border.width: 1
                    border.color: constants.brandOutline

                    ColumnLayout {
                        id: hints
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.margins: constants.paddingLarge
                        spacing: constants.paddingSmall

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: constants.paddingMedium
                            Image {
                                Layout.alignment: Qt.AlignTop
                                source: Qt.resolvedUrl('../../icons/krypton/key.svg')
                                sourceSize.width: 22
                                sourceSize.height: 22
                            }
                            Label {
                                Layout.fillWidth: true
                                text: qsTr('Paste a private key exported from Krypton Core (dumpprivkey). Funds are looked for on all the addresses of the key: K..., k... and kyp1...')
                                font.pixelSize: constants.fontSizeSmall
                                color: constants.brandText
                                wrapMode: Text.Wrap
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
                        icon.source: '../../icons/krypton/paste.svg'
                        icon.color: 'transparent'
                        icon.height: constants.iconSizeMedium
                        icon.width: constants.iconSizeMedium
                        onClicked: addText(AppController.clipboardToText())
                    }
                    ToolButton {
                        icon.source: '../../icons/krypton/scan.svg'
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
                        enabled: sweepkeys.text != ''
                        opacity: enabled ? 1 : 0.35
                        icon.source: '../../icons/krypton/clear.svg'
                        icon.color: 'transparent'
                        icon.height: constants.iconSizeMedium
                        icon.width: constants.iconSizeMedium
                        onClicked: sweepkeys.text = ''
                    }
                }

                ElTextArea {
                    id: sweepkeys
                    Layout.fillWidth: true
                    Layout.minimumHeight: 140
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
                    visible: sweepkeys.text.trim() != ''
                    wrapMode: Text.Wrap
                    font.pixelSize: constants.fontSizeSmall
                    color: valid ? constants.brandCyan : constants.colorError
                    text: valid
                        ? '✓ ' + (_keyCount > 1
                            ? qsTr('%1 private keys ready').arg(_keyCount)
                            : qsTr('1 private key ready'))
                        : _isAddress
                            ? qsTr('This is an address, not a private key. In Krypton Core, use dumpprivkey to get the key of this address.')
                            : qsTr('This is not a valid Krypton private key.')
                }

                InfoTextArea {
                    Layout.fillWidth: true
                    Layout.bottomMargin: constants.paddingLarge
                    compact: true
                    iconStyle: InfoTextArea.IconStyle.Warn
                    text: qsTr('Never share your private keys. They are only used on this device to move your funds, and are not stored.')
                }
            }
        }

        DialogButtonContainer {
            Layout.fillWidth: true
            headerComponent: null

            FlatButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                enabled: valid
                icon.source: '../../icons/krypton/sweep.svg'
                text: qsTr('Continue')
                onClicked: {
                    root.privateKeys = sweepkeys.text.trim()
                    root.accept()
                }
            }
        }
    }

    Bitcoin {
        id: bitcoin
    }
}

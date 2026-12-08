import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.electrum 1.0

import "controls"

// Bottom sheet shown by the Send button: the user picks how to give the
// recipient (camera, clipboard or typing it) instead of landing directly
// on the camera.
ElDialog {
    id: dialog

    signal scanRequested()
    signal recipientEntered(string data)
    signal invoicesRequested()

    property string clipboardText: ''
    property bool manualEntry: false
    property bool busy: false

    header: null
    needsSystemBarPadding: false
    width: parent.width
    y: parent.height - height
    padding: 0
    topPadding: 0
    bottomPadding: app.keyboardFreeZone.state != 'visible' ? app.navigationBarHeight : 0

    background: Item {
        Rectangle {
            anchors.fill: parent
            color: constants.dialogColor
            radius: constants.cardRadius + 4
            border.color: constants.brandOutline
        }
        // square off the bottom corners: the sheet sits on the screen edge
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: parent.height / 2
            color: constants.dialogColor
        }
    }

    enter: Transition {
        NumberAnimation { property: 'opacity'; from: 0; to: 1; duration: 150 }
        NumberAnimation { property: 'y'; from: dialog.parent.height; to: dialog.parent.height - dialog.height; duration: 220; easing.type: Easing.OutCubic }
    }
    exit: Transition {
        NumberAnimation { property: 'opacity'; from: 1; to: 0; duration: 120 }
    }

    function refreshClipboard() {
        var t = AppController.clipboardToText()
        clipboardText = t ? t.trim() : ''
    }

    // short preview of long payloads: start ... end
    function preview(t) {
        var oneline = t.replace(/\s+/g, ' ')
        if (oneline.length <= 42)
            return oneline
        return oneline.substring(0, 22) + '…' + oneline.substring(oneline.length - 14)
    }

    function submit(data) {
        data = data.trim()
        if (!data)
            return
        recipientEntered(data)
        doAccept()
    }

    onAboutToShow: refreshClipboard()

    ColumnLayout {
        width: parent.width
        spacing: 0

        // drag handle
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: constants.paddingMedium
            width: 40
            height: 4
            radius: 2
            color: constants.brandOutline
        }

        Label {
            Layout.fillWidth: true
            Layout.topMargin: constants.paddingLarge
            Layout.leftMargin: constants.paddingXLarge
            Layout.rightMargin: constants.paddingXLarge
            text: qsTr('Send KYP')
            font.pixelSize: constants.fontSizeXLarge
            font.bold: true
            color: constants.brandText
        }
        Label {
            Layout.fillWidth: true
            Layout.leftMargin: constants.paddingXLarge
            Layout.rightMargin: constants.paddingXLarge
            Layout.topMargin: constants.paddingXXSmall
            Layout.bottomMargin: constants.paddingLarge
            text: dialog.manualEntry
                ? qsTr('Type or paste a KYP address manually')
                : qsTr('How do you want to enter the recipient?')
            wrapMode: Text.Wrap
            color: constants.mutedForeground
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.leftMargin: constants.paddingLarge
            Layout.rightMargin: constants.paddingLarge
            spacing: constants.paddingSmall
            visible: !dialog.manualEntry

            SendOption {
                iconSource: '../../icons/krypton/scan.svg'
                text: qsTr('Scan a QR code')
                description: qsTr('Use the camera to scan an address or a payment request')
                onClicked: {
                    dialog.scanRequested()
                    dialog.doAccept()
                }
            }

            SendOption {
                iconSource: '../../icons/krypton/paste.svg'
                text: qsTr('Paste from clipboard')
                description: dialog.clipboardText
                    ? dialog.preview(dialog.clipboardText)
                    : qsTr('The clipboard is empty')
                monoDescription: dialog.clipboardText != ''
                enabled: dialog.clipboardText != '' && !dialog.busy
                onClicked: dialog.submit(dialog.clipboardText)
            }

            SendOption {
                iconSource: '../../icons/krypton/keyboard.svg'
                text: qsTr('Enter an address')
                description: qsTr('Type or paste a KYP address manually')
                onClicked: {
                    dialog.manualEntry = true
                    recipientField.forceActiveFocus()
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.leftMargin: constants.paddingXLarge
            Layout.rightMargin: constants.paddingXLarge
            spacing: constants.paddingSmall
            visible: dialog.manualEntry

            Label {
                text: qsTr('Recipient')
                font.pixelSize: constants.fontSizeSmall
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 1
                color: constants.mutedForeground
            }

            TextArea {
                id: recipientField
                Layout.fillWidth: true
                Layout.minimumHeight: 96
                wrapMode: TextEdit.WrapAnywhere
                font.family: FixedFont
                font.pixelSize: constants.fontSizeMedium
                inputMethodHints: Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase | Qt.ImhSensitiveData
                leftPadding: constants.paddingMedium
                rightPadding: constants.paddingMedium
                topPadding: constants.paddingMedium
                bottomPadding: constants.paddingMedium
                background: Rectangle {
                    radius: 12
                    color: constants.brandSurface
                    border.width: 1
                    border.color: recipientField.activeFocus ? constants.brandCyan : constants.brandOutline
                }
                // own placeholder: the Material one floats over the outline
                Label {
                    x: recipientField.leftPadding
                    y: recipientField.topPadding
                    width: recipientField.width - recipientField.leftPadding - recipientField.rightPadding
                    visible: !recipientField.length && !recipientField.preeditText
                    text: qsTr('KYP address or payment request')
                    font: recipientField.font
                    color: constants.mutedForeground
                    elide: Text.ElideRight
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: constants.paddingSmall
                spacing: constants.paddingSmall

                FlatButton {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    text: qsTr('Back')
                    onClicked: {
                        recipientField.text = ''
                        dialog.manualEntry = false
                    }
                }
                KryptonActionButton {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    text: qsTr('Continue')
                    gradientStart: constants.brandBlue
                    gradientEnd: constants.brandViolet
                    enabled: recipientField.text.trim() != '' && !dialog.busy
                    onClicked: dialog.submit(recipientField.text)
                }
            }
        }

        FlatButton {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: constants.paddingSmall
            Layout.bottomMargin: constants.paddingMedium
            visible: !dialog.manualEntry
            icon.source: '../../icons/krypton/invoices.svg'
            icon.color: 'transparent'
            text: qsTr('Saved invoices')
            onClicked: {
                dialog.invoicesRequested()
                dialog.doAccept()
            }
        }

        Item {
            visible: dialog.manualEntry
            Layout.preferredHeight: constants.paddingLarge
            Layout.preferredWidth: 1
        }
    }

    component SendOption: AbstractButton {
        id: opt
        property string iconSource
        property string description
        property bool monoDescription: false

        Layout.fillWidth: true
        implicitHeight: optRow.implicitHeight + 2 * constants.paddingMedium

        background: Rectangle {
            radius: constants.cardRadius
            color: opt.down ? constants.brandSurfaceHigh : constants.brandSurface
            border.color: opt.down ? constants.brandCyan : constants.brandOutline
            Behavior on color { ColorAnimation { duration: 100 } }
        }

        contentItem: Item {
            RowLayout {
                id: optRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: constants.paddingMedium
                anchors.rightMargin: constants.paddingMedium
                spacing: constants.paddingMedium
                opacity: opt.enabled ? 1.0 : 0.45

                Rectangle {
                    Layout.preferredWidth: 48
                    Layout.preferredHeight: 48
                    radius: 14
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: constants.colorAlpha(constants.brandCyan, 0.18) }
                        GradientStop { position: 1.0; color: constants.colorAlpha(constants.brandViolet, 0.18) }
                    }
                    border.color: constants.colorAlpha(constants.brandCyan, 0.3)
                    Image {
                        anchors.centerIn: parent
                        width: 26
                        height: 26
                        sourceSize.width: 52
                        sourceSize.height: 52
                        source: opt.iconSource
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Label {
                        Layout.fillWidth: true
                        text: opt.text
                        font.pixelSize: constants.fontSizeMedium
                        font.weight: Font.DemiBold
                        color: constants.brandText
                        wrapMode: Text.Wrap
                    }
                    Label {
                        Layout.fillWidth: true
                        text: opt.description
                        font.pixelSize: constants.fontSizeSmall
                        font.family: opt.monoDescription ? FixedFont : Qt.application.font.family
                        color: constants.mutedForeground
                        wrapMode: opt.monoDescription ? Text.NoWrap : Text.Wrap
                        elide: Text.ElideRight
                    }
                }

                Image {
                    Layout.preferredWidth: 18
                    Layout.preferredHeight: 18
                    sourceSize.width: 36
                    sourceSize.height: 36
                    source: '../../icons/krypton/chevron.svg'
                    opacity: 0.6
                }
            }
        }
    }
}

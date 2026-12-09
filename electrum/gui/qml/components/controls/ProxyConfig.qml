import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.electrum 1.0

Item {
    id: pc

    implicitHeight: rootLayout.height

    property alias proxy_enabled: proxy_enabled_sw.checked
    property int proxy_type: 0
    property alias proxy_address: address.text
    property alias proxy_port: port.text
    property alias username: username_tf.text
    property alias password: password_tf.text

    property var proxy_type_map:  [
        { text: qsTr('SOCKS5 / Tor'), value: 'socks5' },
        { text: qsTr('SOCKS4'), value: 'socks4' }
    ]

    property bool _probing: false
    property string _probeResult: ''

    function toProxyDict() {
        var p = {}
        p['enabled'] = pc.proxy_enabled
        var type = proxy_type_map[Math.max(pc.proxy_type, 0)]['value']
        p['mode'] = type
        p['host'] = pc.proxy_address
        p['port'] = pc.proxy_port
        p['user'] = pc.username
        p['password'] = pc.password
        return p
    }

    component SectionTitle: Label {
        Layout.fillWidth: true
        Layout.topMargin: constants.paddingSmall
        font.pixelSize: constants.fontSizeSmall
        font.bold: true
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 1
        color: constants.mutedForeground
    }

    ColumnLayout {
        id: rootLayout

        width: parent.width
        spacing: constants.paddingMedium

        Label {
            Layout.fillWidth: true
            Layout.topMargin: constants.paddingSmall
            text: qsTr('Route the wallet traffic through a proxy, for example Tor (Orbot) to hide your IP address from Krypton servers.')
            wrapMode: Text.Wrap
            font.pixelSize: constants.fontSizeSmall
            color: constants.mutedForeground
        }

        // enable switch card
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: enableRow.implicitHeight + 2 * constants.paddingMedium
            radius: 14
            color: pc.proxy_enabled ? constants.colorAlpha(constants.brandCyan, 0.08) : constants.brandSurface
            border.color: pc.proxy_enabled ? constants.colorAlpha(constants.brandCyan, 0.5) : constants.brandOutline
            border.width: 1

            RowLayout {
                id: enableRow
                anchors.fill: parent
                anchors.leftMargin: constants.paddingLarge
                anchors.rightMargin: constants.paddingSmall
                spacing: constants.paddingMedium

                Image {
                    Layout.preferredWidth: constants.iconSizeMedium
                    Layout.preferredHeight: constants.iconSizeMedium
                    source: '../../../icons/krypton/proxy.svg'
                    sourceSize.width: constants.iconSizeMedium
                    sourceSize.height: constants.iconSizeMedium
                    opacity: pc.proxy_enabled ? 1 : 0.6
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Label {
                        Layout.fillWidth: true
                        text: qsTr('Use a proxy')
                        font.pixelSize: constants.fontSizeMedium
                        font.bold: true
                        color: constants.brandText
                    }
                    Label {
                        Layout.fillWidth: true
                        text: pc.proxy_enabled ? qsTr('Enabled') : qsTr('Disabled')
                        font.pixelSize: constants.fontSizeSmall
                        color: pc.proxy_enabled ? constants.brandCyan : constants.mutedForeground
                    }
                }
                Switch {
                    id: proxy_enabled_sw
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: constants.paddingMedium
            enabled: pc.proxy_enabled
            opacity: enabled ? 1 : 0.45

            SectionTitle { text: qsTr('Type') }

            // segmented type selector
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                radius: 22
                color: constants.brandSurface
                border.color: constants.brandOutline
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 4
                    spacing: 4
                    Repeater {
                        model: pc.proxy_type_map
                        delegate: Rectangle {
                            required property var modelData
                            required property int index
                            readonly property bool selected: pc.proxy_type == index
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: height / 2
                            color: selected ? constants.colorAlpha(constants.brandCyan, 0.18) : 'transparent'
                            border.color: selected ? constants.brandCyan : 'transparent'
                            border.width: 1
                            Label {
                                anchors.centerIn: parent
                                text: modelData.text
                                font.pixelSize: constants.fontSizeMedium
                                font.bold: parent.selected
                                color: parent.selected ? constants.brandCyan : constants.brandText
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: pc.proxy_type = index
                            }
                        }
                    }
                }
            }

            SectionTitle { text: qsTr('Proxy server') }

            RowLayout {
                Layout.fillWidth: true
                spacing: constants.paddingSmall

                TextField {
                    id: address
                    Layout.fillWidth: true
                    Layout.preferredWidth: 3
                    inputMethodHints: Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                    placeholderText: qsTr('Address (e.g. 127.0.0.1)')
                }

                TextField {
                    id: port
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    inputMethodHints: Qt.ImhDigitsOnly
                    placeholderText: qsTr('Port')
                }
            }

            FlatButton {
                Layout.fillWidth: true
                enabled: !pc._probing
                text: pc._probing ? qsTr('Searching for Tor...') : qsTr('Detect Tor proxy')
                icon.source: '../../../icons/krypton/search.svg'
                display: AbstractButton.TextBesideIcon
                onClicked: {
                    pc._probeResult = ''
                    pc._probing = true
                    Network.probeTor()
                }
                background: Rectangle {
                    radius: 12
                    color: constants.colorAlpha(constants.brandCyan, 0.08)
                    border.color: constants.colorAlpha(constants.brandCyan, 0.5)
                    border.width: 1
                }
            }

            Label {
                Layout.fillWidth: true
                visible: text
                text: pc._probeResult
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: constants.fontSizeSmall
                color: pc._probeResult == qsTr('No Tor proxy found. Is Orbot running?')
                    ? constants.colorWarning : constants.colorCredit
            }

            SectionTitle { text: qsTr('Authentication (optional)') }

            TextField {
                id: username_tf
                Layout.fillWidth: true
                inputMethodHints: Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                placeholderText: qsTr('Username')
            }

            PasswordField {
                id: password_tf
                Layout.fillWidth: true
                placeholderText: qsTr('Password')
            }
        }
    }

    Connections {
        target: Network
        function onTorProbeFinished(host, port) {
            pc._probing = false
            if (host && port) {
                pc.proxy_type = 0
                pc.proxy_port = '' + port
                pc.proxy_address = host
                pc._probeResult = qsTr('Tor proxy found on %1:%2').arg(host).arg(port)
            } else {
                pc._probeResult = qsTr('No Tor proxy found. Is Orbot running?')
            }
        }
    }
}

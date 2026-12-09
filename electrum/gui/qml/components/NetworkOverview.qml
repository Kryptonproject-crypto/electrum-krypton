import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import "controls"

Pane {
    id: root
    objectName: 'NetworkOverview'

    padding: 0

    property string title: qsTr("Network")

    function _getFeerateColor(sat_per_vbyte) {
        // To display a nice quickly graspable view of the mempool fee histogram, we map
        // feerates to fixed colors. E.g. when the histogram is full of red, the user can
        // instantly see fees are high.
        // In the 1-600 s/b range, play with hue:
        var hsv_hue = (2/3-(2/3*(
            Math.log(
                Math.min(600, Math.max(sat_per_vbyte, 1))
            )
            /Math.log(600))
        ))
        // In the 0-1 s/b range, play with value:
        var hsv_value = Math.min(sat_per_vbyte, 1)
        return Qt.hsva(hsv_hue, 0.8, hsv_value, 1)
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true

            contentHeight: contentLayout.implicitHeight + 2 * constants.paddingLarge
            clip: true
            interactive: height < contentHeight
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: contentLayout
                x: constants.paddingLarge
                y: constants.paddingLarge
                width: parent.width - 2 * constants.paddingLarge
                spacing: constants.paddingSmall

                // status hero card
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: statusLayout.implicitHeight + 2 * constants.paddingXLarge
                    radius: constants.cardRadius
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: '#0a7fd6' }
                        GradientStop { position: 0.55; color: '#2c55ee' }
                        GradientStop { position: 1.0; color: '#5410e0' }
                    }

                    ColumnLayout {
                        id: statusLayout
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.leftMargin: constants.paddingXLarge
                        anchors.rightMargin: constants.paddingXLarge
                        spacing: constants.paddingXSmall

                        RowLayout {
                            spacing: constants.paddingSmall
                            Rectangle {
                                Layout.preferredWidth: 10
                                Layout.preferredHeight: 10
                                radius: 5
                                color: Network.isConnected ? constants.colorCredit : constants.colorDebit
                            }
                            Label {
                                Layout.fillWidth: true
                                text: Network.status
                                font.pixelSize: constants.fontSizeSmall
                                font.bold: true
                                font.capitalization: Font.AllUppercase
                                font.letterSpacing: 1.2
                                color: '#e6ffffff'
                                elide: Text.ElideRight
                            }
                        }
                        Label {
                            text: Network.height
                            font.pixelSize: constants.fontSizeXXLarge + 6
                            font.bold: true
                            color: '#ffffff'
                        }
                        Label {
                            text: qsTr('Block height') + ' · ' + Network.networkName
                            font.pixelSize: constants.fontSizeSmall
                            color: '#ccffffff'
                        }
                    }
                }

                SettingsCard {
                    title: qsTr('Server')

                    SettingsRow {
                        text: Network.serverWithStatus
                        description: Network.autoConnect ? qsTr('Auto-connect') : qsTr('Manual server selection')
                        OnchainNetworkStatusIndicator {
                            width: constants.iconSizeMedium
                            height: constants.iconSizeMedium
                        }
                    }
                    SettingsRow {
                        visible: Network.serverHeight != 0 && Network.serverHeight != Network.height
                        text: qsTr('Server Height:').replace(/\s*:\s*$/, '')
                        Label {
                            text: Network.serverHeight + ' ' + (Network.serverHeight < Network.height ? qsTr('(lagging)') : qsTr('(syncing...)'))
                            color: constants.mutedForeground
                            rightPadding: constants.paddingSmall
                        }
                    }
                    SettingsRow {
                        visible: Network.chaintips > 1
                        text: qsTr('Chain tips:').replace(/\s*:\s*$/, '')
                        Label {
                            text: Network.chaintips
                            color: constants.mutedForeground
                            rightPadding: constants.paddingSmall
                        }
                    }
                }

                SettingsCard {
                    title: qsTr('Mempool fees')

                    Item {
                        Layout.fillWidth: true
                        implicitHeight: (Network.feeHistogram.total > 0 ? histogramRoot.implicitHeight : noFeeData.implicitHeight) + 2 * constants.paddingLarge

                        Label {
                            id: noFeeData
                            visible: !(Network.feeHistogram.total > 0)
                            x: constants.paddingLarge
                            y: constants.paddingLarge
                            width: parent.width - 2 * constants.paddingLarge
                            text: qsTr('No transactions waiting in the mempool')
                            wrapMode: Text.Wrap
                            color: constants.mutedForeground
                        }

                        Item {
                            x: constants.paddingLarge
                            y: constants.paddingLarge
                            width: parent.width - 2 * constants.paddingLarge
                            visible: Network.feeHistogram.total > 0
                            Item {
                                id: histogramRoot
                                width: parent.width
                                implicitHeight: histogramLayout.height

                                ColumnLayout {
                                    id: histogramLayout
                                    width: parent.width
                                    spacing: 0
                                    RowLayout {
                                        Layout.fillWidth: true
                                        height: 28
                                        spacing: 0
                                        Repeater {
                                            model: Network.feeHistogram.histogram
                                            Rectangle {
                                                Layout.preferredWidth: 300 * (modelData[1] / Network.feeHistogram.total)
                                                Layout.fillWidth: true
                                                height: parent.height
                                                color: _getFeerateColor(modelData[0])
                                                ToolTip.text: (qsTr("%1 around depth %2")
                                                    .arg(modelData[0] + " " + UI_UNIT_NAME.FEERATE_SAT_PER_VB)
                                                    .arg((modelData[2]/1000000).toFixed(2) + " " + UI_UNIT_NAME.MEMPOOL_MB)
                                                )
                                                ToolTip.visible: ma.containsMouse
                                                MouseArea {
                                                    id: ma
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                }
                                            }
                                        }
                                    }
                                    RowLayout {
                                        Layout.fillWidth: true
                                        height: 3
                                        spacing: 0

                                        Repeater {
                                            model: Network.feeHistogram.total / 1000000
                                            RowLayout {
                                                height: parent.height
                                                spacing: 0
                                                Rectangle {
                                                    Layout.preferredWidth: 1
                                                    Layout.fillWidth: false
                                                    height: parent.height
                                                    width: 1
                                                    color: 'white'
                                                }
                                                Item {
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: parent.height
                                                }
                                            }
                                        }
                                        Rectangle {
                                            Layout.preferredWidth: 1
                                            Layout.fillWidth: false
                                            height: parent.height
                                            width: 1
                                            color: 'white'
                                        }
                                    }
                                    RowLayout {
                                        Layout.fillWidth: true
                                        Label {
                                            text: '← ' + Math.ceil(Network.feeHistogram.max_fee) + " " + UI_UNIT_NAME.FEERATE_SAT_PER_VB
                                            font.pixelSize: constants.fontSizeXSmall
                                            color: constants.mutedForeground
                                        }
                                        Label {
                                            Layout.fillWidth: true
                                            horizontalAlignment: Text.AlignRight
                                            text: Math.floor(Network.feeHistogram.min_fee) + " " + UI_UNIT_NAME.FEERATE_SAT_PER_VB + ' →'
                                            font.pixelSize: constants.fontSizeXSmall
                                            color: constants.mutedForeground
                                        }
                                    }
                                }
                            }

                        }
                    }
                }

                SettingsCard {
                    title: qsTr('Proxy')

                    SettingsRow {
                        text: qsTr('Proxy')
                        Label {
                            text: Network.proxy.enabled ? qsTr('enabled') : qsTr('disabled')
                            color: Network.proxy.enabled ? constants.colorCredit : constants.mutedForeground
                            rightPadding: constants.paddingSmall
                        }
                    }
                    SettingsRow {
                        visible: Network.proxy.enabled
                        text: qsTr('Proxy server:').replace(/\s*:\s*$/, '')
                        description: Network.proxy.host ? Network.proxy.host + ':' + Network.proxy.port : ''
                    }
                    SettingsRow {
                        visible: Network.proxy.enabled
                        text: qsTr('Proxy type:').replace(/\s*:\s*$/, '')
                        RowLayout {
                            Image {
                                visible: Network.isProxyTor
                                Layout.preferredWidth: constants.iconSizeMedium
                                Layout.preferredHeight: constants.iconSizeMedium
                                source: '../../icons/tor_logo.png'
                            }
                            Label {
                                text: Network.isProxyTor ? 'TOR' : (Network.proxy.mode || '')
                                rightPadding: constants.paddingSmall
                            }
                        }
                    }
                }
            }
        }

        ButtonContainer {
            Layout.fillWidth: true

            FlatButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                text: qsTr('Server Settings');
                icon.source: '../../icons/network.png'
                onClicked: {
                    var dialog = serverConfig.createObject(root)
                    dialog.open()
                }
            }

            FlatButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                text: qsTr('Proxy Settings');
                icon.source: '../../icons/status_connected_proxy.png'
                onClicked: {
                    var dialog = proxyConfig.createObject(root)
                    dialog.open()
                }
            }
            FlatButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                text: qsTr('Nostr Settings');
                icon.source: '../../icons/nostr.png'
                onClicked: {
                    var dialog = nostrConfig.createObject(root)
                    dialog.open()
                }
            }
        }
    }
    property color navigationBarBackgroundColor: constants.highlightBackground

    Component {
        id: serverConfig
        ServerConfigDialog {
            onClosed: destroy()
        }
    }

    Component {
        id: proxyConfig
        ProxyConfigDialog {
            onClosed: destroy()
        }
    }

    Component {
        id: nostrConfig
        NostrConfigDialog {
            onClosed: destroy()
        }
    }
}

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
                                text: Network.isConnected ? qsTr('Connected') : qsTr('Not connected')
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

                    ColumnLayout {
                        id: mempoolCard
                        Layout.fillWidth: true
                        Layout.margins: constants.paddingLarge
                        spacing: constants.paddingMedium

                        readonly property var fh: Network.feeHistogram
                        readonly property real total: fh && fh.total ? fh.total : 0
                        readonly property bool empty: total < 1000
                        readonly property real minFee: fh && fh.min_fee ? fh.min_fee : 1
                        readonly property real maxFee: fh && fh.max_fee ? fh.max_fee : 1
                        // feerate at half of the mempool depth
                        readonly property real medianFee: {
                            if (empty || !fh.histogram)
                                return minFee
                            for (var i = 0; i < fh.histogram.length; i++) {
                                if (fh.histogram[i][2] >= total / 2)
                                    return fh.histogram[i][0]
                            }
                            return minFee
                        }
                        // fee rates recommended by the server (0 = no estimate)
                        readonly property var est: Network.feeEstimates
                        readonly property bool hasEstimates: est && (est.fast > 0 || est.normal > 0 || est.slow > 0)
                        // 'calm' < 0.5 MvB waiting < 'busy' < 2 MvB < 'congested'
                        readonly property int level: empty ? 0 : total < 500000 ? 0 : total < 2000000 ? 1 : 2

                        function formatFee(f) {
                            return (f < 10 ? Math.round(f * 10) / 10 : Math.round(f)) + ' ' + UI_UNIT_NAME.FEERATE_SAT_PER_VB
                        }
                        function formatSize(vbytes) {
                            return vbytes < 1000000
                                ? qsTr('%1 kvB waiting').arg(Math.max(1, Math.round(vbytes / 1000)))
                                : qsTr('%1 MvB waiting').arg((vbytes / 1000000).toFixed(1))
                        }

                        // status
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: constants.paddingSmall
                            Rectangle {
                                Layout.preferredWidth: 10
                                Layout.preferredHeight: 10
                                radius: 5
                                color: mempoolCard.level == 0
                                    ? constants.colorCredit
                                    : mempoolCard.level == 1 ? constants.colorWarning : constants.colorDebit
                            }
                            Label {
                                text: mempoolCard.level == 0
                                    ? qsTr('Calm')
                                    : mempoolCard.level == 1 ? qsTr('Busy') : qsTr('Congested')
                                font.bold: true
                                color: constants.brandText
                            }
                            Label {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignRight
                                text: mempoolCard.empty
                                    ? qsTr('Less than 100 kvB waiting')
                                    : mempoolCard.formatSize(mempoolCard.total)
                                font.pixelSize: constants.fontSizeSmall
                                color: constants.mutedForeground
                                elide: Text.ElideLeft
                            }
                        }

                        // highest / median / lowest feerates
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: constants.paddingSmall
                            Repeater {
                                model: mempoolCard.hasEstimates
                                    ? [
                                        { title: qsTr('Fast'), fee: mempoolCard.est.fast || mempoolCard.est.normal || mempoolCard.est.slow, sub: qsTr('≈ %1 blocks').arg(2) },
                                        { title: qsTr('Normal'), fee: mempoolCard.est.normal || mempoolCard.est.slow || mempoolCard.est.fast, sub: qsTr('≈ %1 blocks').arg(10) },
                                        { title: qsTr('Economy'), fee: mempoolCard.est.slow || mempoolCard.est.normal || mempoolCard.est.fast, sub: qsTr('≈ %1 blocks').arg(144) }
                                    ]
                                    : mempoolCard.empty
                                        ? [ { title: qsTr('Recommended fee'), fee: mempoolCard.minFee, sub: qsTr('Minimum fee') } ]
                                        : [
                                            { title: qsTr('Highest'), fee: mempoolCard.maxFee, sub: '' },
                                            { title: qsTr('Median'), fee: mempoolCard.medianFee, sub: '' },
                                            { title: qsTr('Lowest'), fee: mempoolCard.minFee, sub: '' }
                                        ]
                                delegate: Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1
                                    implicitHeight: tile.implicitHeight + 2 * constants.paddingMedium
                                    radius: constants.paddingSmall
                                    color: constants.brandSurfaceHigh
                                    ColumnLayout {
                                        id: tile
                                        anchors.centerIn: parent
                                        width: parent.width - 2 * constants.paddingSmall
                                        spacing: 2
                                        Label {
                                            Layout.fillWidth: true
                                            horizontalAlignment: Text.AlignHCenter
                                            text: modelData.title
                                            font.pixelSize: constants.fontSizeXSmall
                                            font.capitalization: Font.AllUppercase
                                            font.letterSpacing: 0.8
                                            color: constants.mutedForeground
                                            elide: Text.ElideRight
                                        }
                                        Label {
                                            Layout.fillWidth: true
                                            horizontalAlignment: Text.AlignHCenter
                                            text: mempoolCard.formatFee(modelData.fee)
                                            font.pixelSize: constants.fontSizeMedium
                                            font.bold: true
                                            color: constants.brandText
                                            elide: Text.ElideRight
                                        }
                                        Label {
                                            Layout.fillWidth: true
                                            visible: modelData.sub
                                            horizontalAlignment: Text.AlignHCenter
                                            text: modelData.sub
                                            font.pixelSize: constants.fontSizeXSmall
                                            color: constants.mutedForeground
                                            elide: Text.ElideRight
                                        }
                                    }
                                }
                            }
                        }

                        // fee histogram, highest fees on the left
                        ColumnLayout {
                            Layout.fillWidth: true
                            visible: !mempoolCard.empty
                            spacing: constants.paddingXXSmall
                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 10
                                radius: 5
                                color: constants.brandSurfaceHigh
                                clip: true
                                layer.enabled: true
                                RowLayout {
                                    anchors.fill: parent
                                    spacing: 0
                                    Repeater {
                                        model: mempoolCard.empty ? [] : mempoolCard.fh.histogram
                                        Rectangle {
                                            Layout.fillWidth: true
                                            Layout.preferredWidth: 1000 * (modelData[1] / mempoolCard.total)
                                            Layout.fillHeight: true
                                            color: _getFeerateColor(modelData[0])
                                        }
                                    }
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Label {
                                    text: qsTr('Confirmed first')
                                    font.pixelSize: constants.fontSizeXSmall
                                    color: constants.mutedForeground
                                }
                                Item { Layout.fillWidth: true }
                                Label {
                                    text: qsTr('Confirmed later')
                                    font.pixelSize: constants.fontSizeXSmall
                                    color: constants.mutedForeground
                                }
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            text: (mempoolCard.empty || mempoolCard.level == 0
                                ? qsTr('The network is calm: the minimum fee is enough for your transaction to be confirmed in the next blocks.')
                                : qsTr('Many transactions are waiting: a higher fee gets your transaction confirmed sooner.'))
                                + (mempoolCard.empty
                                    ? ' ' + qsTr('The Krypton server only details the waiting transactions beyond 100 kvB, so a few pending transactions do not show here.')
                                    : '')
                            font.pixelSize: constants.fontSizeSmall
                            color: constants.mutedForeground
                            wrapMode: Text.Wrap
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
                icon.source: '../../icons/krypton/network.svg'
                onClicked: {
                    var dialog = serverConfig.createObject(root)
                    dialog.open()
                }
            }

            FlatButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                text: qsTr('Proxy Settings');
                icon.source: '../../icons/krypton/proxy.svg'
                onClicked: {
                    var dialog = proxyConfig.createObject(root)
                    dialog.open()
                }
            }
            // Krypton : pas de swaps/Lightning, parametres Nostr retires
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

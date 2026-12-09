import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.electrum 1.0

import "controls"

ElDialog {
    id: rootItem

    title: qsTr('Proxy settings')
    iconSource: Qt.resolvedUrl('../../icons/krypton/proxy.svg')

    width: parent.width
    height: parent.height

    padding: 0

    ColumnLayout {
        width: parent.width
        height: parent.height
        spacing: 0

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: proxyconfig.implicitHeight + constants.paddingLarge
            clip: true
            interactive: height < contentHeight
            flickableDirection: Flickable.VerticalFlick

            ProxyConfig {
                id: proxyconfig
                x: constants.paddingLarge
                width: parent.width - 2 * constants.paddingLarge
            }
        }

        DialogButtonContainer {
            Layout.fillWidth: true

            FlatButton {
                Layout.fillWidth: true
                text: qsTr('Save')
                icon.source: '../../icons/krypton/check.svg'
                onClicked: {
                    Network.proxy = proxyconfig.toProxyDict()
                    rootItem.close()
                }
            }
        }
    }


    Component.onCompleted: {
        var p = Network.proxy

        proxyconfig.proxy_enabled = p['enabled']
        proxyconfig.proxy_address = p['host'] || ''
        proxyconfig.proxy_port = p['port'] || ''
        proxyconfig.username = p['user'] || ''
        proxyconfig.password = p['password'] || ''
        proxyconfig.proxy_type = Math.max(0, proxyconfig.proxy_type_map.map(function(x) {
            return x.value
        }).indexOf(p['mode']))
    }
}

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

// Krypton balance card: full-width gradient card with the total balance,
// its fiat value, and the sync/connection status when not ready.
Item {
    id: root

    implicitWidth: 320
    implicitHeight: card.implicitHeight

    property string formattedConfirmedBalance
    property string formattedTotalBalance
    property string formattedTotalBalanceFiat

    readonly property bool _ready: !Daemon.currentWallet.synchronizing && Network.isConnected

    function setBalances() {
        root.formattedConfirmedBalance = constants.trimAmount(Config.formatSats(Daemon.currentWallet.confirmedBalance))
        root.formattedTotalBalance = constants.trimAmount(Config.formatSats(Daemon.currentWallet.totalBalance))
        if (Daemon.fx.enabled) {
            root.formattedTotalBalanceFiat = Daemon.fx.fiatValue(Daemon.currentWallet.totalBalance, false)
        }
    }

    Rectangle {
        id: card
        width: parent.width
        implicitHeight: content.implicitHeight + 2 * constants.paddingXLarge
        radius: constants.cardRadius
        clip: true

        gradient: Gradient {
            orientation: Gradient.Horizontal
            // Krypton gradient (cyan -> blue -> violet), slightly deepened
            // so white text stays readable
            GradientStop { position: 0.0; color: '#0a7fd6' }
            GradientStop { position: 0.5; color: '#2c55ee' }
            GradientStop { position: 1.0; color: '#5410e0' }
        }

        // soft decorative circles, for depth
        Rectangle {
            width: card.height * 1.4; height: width; radius: width / 2
            x: card.width - width * 0.55; y: -height * 0.45
            color: '#ffffff'; opacity: 0.07
        }
        Rectangle {
            width: card.height * 0.9; height: width; radius: width / 2
            x: card.width - width * 0.9; y: card.height - height * 0.35
            color: '#ffffff'; opacity: 0.05
        }

        ColumnLayout {
            id: content
            anchors {
                left: parent.left; right: parent.right
                verticalCenter: parent.verticalCenter
                leftMargin: constants.paddingXLarge; rightMargin: constants.paddingXLarge
            }
            spacing: constants.paddingXXSmall

            Label {
                text: qsTr('Total balance').toUpperCase()
                font.pixelSize: constants.fontSizeSmall
                font.letterSpacing: 1.2
                font.bold: true
                color: '#ffffff'
                opacity: 0.75
            }

            RowLayout {
                visible: root._ready
                spacing: constants.paddingSmall
                Label {
                    Layout.alignment: Qt.AlignBaseline
                    Layout.maximumWidth: content.width - unitLabel.width - constants.paddingSmall
                    text: root.formattedTotalBalance
                    font.pixelSize: constants.fontSizeXXLarge + 6
                    font.bold: true
                    color: '#ffffff'
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: constants.fontSizeLarge
                    elide: Text.ElideRight
                }
                Label {
                    id: unitLabel
                    Layout.alignment: Qt.AlignBaseline
                    text: Config.baseUnit
                    font.pixelSize: constants.fontSizeLarge
                    font.bold: true
                    color: '#ffffff'
                    opacity: 0.85
                }
            }

            Label {
                visible: root._ready && Daemon.fx.enabled && root.formattedTotalBalanceFiat !== ''
                text: '≈ ' + root.formattedTotalBalanceFiat + ' ' + Daemon.fx.fiatCurrency
                font.pixelSize: constants.fontSizeMedium
                color: '#ffffff'
                opacity: 0.8
            }

            // shown instead of the balance while syncing or disconnected
            RowLayout {
                visible: !root._ready
                Layout.topMargin: constants.paddingXSmall
                spacing: constants.paddingSmall
                BusyIndicator {
                    visible: Network.isConnected
                    Layout.preferredWidth: constants.iconSizeMedium
                    Layout.preferredHeight: constants.iconSizeMedium
                    Material.accent: '#ffffff'
                    running: visible
                }
                Label {
                    Layout.fillWidth: true
                    text: Network.isConnected
                        ? Daemon.currentWallet.synchronizingProgress
                        : Network.serverStatus
                    font.pixelSize: constants.fontSizeLarge
                    color: '#ffffff'
                    wrapMode: Text.Wrap
                }
            }

            Label {
                Layout.topMargin: constants.paddingXSmall
                text: qsTr('Tap for details')
                font.pixelSize: constants.fontSizeXSmall
                color: '#ffffff'
                opacity: 0.55
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            app.stack.push(Qt.resolvedUrl('../BalanceDetails.qml'))
        }
    }

    // instead of all these explicit connections, we should expose
    // formatted balances directly as a property
    Connections {
        target: Config
        function onBaseUnitChanged() { setBalances() }
        function onThousandsSeparatorChanged() { setBalances() }
    }

    Connections {
        target: Daemon
        function onWalletLoaded() {
            setBalances()
        }
    }

    Connections {
        target: Daemon.fx
        function onEnabledUpdated() { setBalances() }
        function onQuotesUpdated() { setBalances() }
    }

    Connections {
        target: Daemon.currentWallet
        function onBalanceChanged() {
            setBalances()
        }
    }

    Component.onCompleted: setBalances()
}

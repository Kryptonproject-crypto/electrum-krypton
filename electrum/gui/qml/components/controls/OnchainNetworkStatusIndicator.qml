import QtQuick

// Connection status dot, Krypton style: flat dot with a soft halo.
//   green   connected
//   amber   syncing (pulsing) or lagging
//   orange  chain fork detected (pulsing)
//   red     disconnected
// A small cyan ring is added when connected through a proxy.
Item {
    id: root

    implicitWidth: constants.iconSizeMedium
    implicitHeight: constants.iconSizeMedium

    property bool connected: Network.isConnected
    property bool lagging: connected && Network.isLagging
    property bool fork: connected && Network.chaintips > 1
    property bool syncing: connected && Daemon.currentWallet && Daemon.currentWallet.synchronizing
    property bool proxy: connected && Network.proxy.enabled

    readonly property color statusColor: !connected
        ? '#ff5c6c'
        : fork
            ? '#ff9b45'
            : (syncing || lagging)
                ? '#ffc94d'
                : '#3ee0a0'

    Rectangle {
        id: halo
        anchors.centerIn: parent
        width: parent.width * 0.85
        height: width
        radius: width / 2
        color: root.statusColor
        opacity: 0.18
    }

    Rectangle {
        visible: root.proxy
        anchors.centerIn: parent
        width: parent.width * 0.85
        height: width
        radius: width / 2
        color: 'transparent'
        border.width: 1.5
        border.color: constants.brandCyan
    }

    Rectangle {
        id: dot
        anchors.centerIn: parent
        width: parent.width * 0.42
        height: width
        radius: width / 2
        color: root.statusColor
    }

    SequentialAnimation {
        running: root.syncing || root.fork
        loops: Animation.Infinite
        onRunningChanged: if (!running) { halo.scale = 1.0; halo.opacity = 0.18 }
        ParallelAnimation {
            NumberAnimation { target: halo; property: 'scale'; from: 0.6; to: 1.15; duration: 900; easing.type: Easing.OutCubic }
            NumberAnimation { target: halo; property: 'opacity'; from: 0.45; to: 0.0; duration: 900; easing.type: Easing.OutCubic }
        }
        PauseAnimation { duration: 300 }
    }
}

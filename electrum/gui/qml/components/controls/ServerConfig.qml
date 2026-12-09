import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.electrum 1.0


Item {
    id: root

    property bool showAutoselectServer: true
    property alias address: address_tf.text
    property int serverConnectMode: ServerConnectModeComboBox.Mode.Autoconnect
    property alias addressValid: address_tf.valid

    implicitHeight: rootLayout.height

    readonly property var _modes: [
        {
            value: ServerConnectModeComboBox.Mode.Autoconnect,
            title: qsTr('Automatic'),
            desc: qsTr('The wallet picks the best Krypton server for you')
        },
        {
            value: ServerConnectModeComboBox.Mode.Manual,
            title: qsTr('Preferred server'),
            desc: qsTr('Use the server of your choice, with other servers as backup')
        },
        {
            value: ServerConnectModeComboBox.Mode.Single,
            title: qsTr('Single server only'),
            desc: qsTr('Never connect to any other server')
        }
    ]

    onServerConnectModeChanged: {
        if (serverConnectMode == ServerConnectModeComboBox.Mode.Autoconnect)
            address_tf.text = ''
    }

    ColumnLayout {
        id: rootLayout

        width: parent.width
        height: parent.height
        spacing: constants.paddingMedium

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: constants.paddingSmall
            Label {
                Layout.fillWidth: true
                text: qsTr('Connection mode')
                font.pixelSize: constants.fontSizeSmall
                font.bold: true
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 1
                color: constants.mutedForeground
            }
            HelpButton {
                heading: qsTr('Connection mode') + ':'
                helptext: Config.getTranslatedMessage('MSG_CONNECTMODE_SERVER_HELP') + '<br/><br/>' +
                    Config.getTranslatedMessage('MSG_CONNECTMODE_NODES_HELP') + '<ul>' +
                    '<li><b>' + Config.getTranslatedMessage('MSG_CONNECTMODE_AUTOCONNECT') +
                    '</b>: ' + Config.getTranslatedMessage('MSG_CONNECTMODE_AUTOCONNECT_HELP') + '</li>' +
                    '<li><b>' + Config.getTranslatedMessage('MSG_CONNECTMODE_MANUAL') +
                    '</b>: ' + Config.getTranslatedMessage('MSG_CONNECTMODE_MANUAL_HELP') + '</li>' +
                    '<li><b>' + Config.getTranslatedMessage('MSG_CONNECTMODE_ONESERVER') +
                    '</b>: ' + Config.getTranslatedMessage('MSG_CONNECTMODE_ONESERVER_HELP') + '</li>' +
                    '</ul>'
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: modesLayout.implicitHeight + 8
            radius: 14
            color: constants.brandSurface
            border.color: constants.brandOutline
            border.width: 1
            clip: true

            ColumnLayout {
                id: modesLayout
                x: 4
                y: 4
                width: parent.width - 8
                spacing: 0

                Repeater {
                    model: root._modes
                    delegate: ItemDelegate {
                        id: modeItem
                        Layout.fillWidth: true
                        required property var modelData
                        required property int index
                        readonly property bool selected: root.serverConnectMode == modelData.value
                        implicitHeight: modeRow.implicitHeight + 2 * constants.paddingMedium
                        onClicked: root.serverConnectMode = modelData.value

                        background: Rectangle {
                            radius: 10
                            color: modeItem.selected
                                ? constants.colorAlpha(constants.brandCyan, 0.08)
                                : modeItem.pressed ? constants.brandSurfaceHigh : 'transparent'
                            Rectangle {
                                visible: modeItem.index > 0
                                anchors.top: parent.top
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.leftMargin: constants.paddingLarge
                                anchors.rightMargin: constants.paddingLarge
                                height: 1
                                color: constants.brandOutline
                            }
                        }

                        contentItem: RowLayout {
                            id: modeRow
                            spacing: constants.paddingMedium
                            Rectangle {
                                Layout.leftMargin: constants.paddingSmall
                                Layout.preferredWidth: 20
                                Layout.preferredHeight: 20
                                radius: 10
                                color: 'transparent'
                                border.width: 2
                                border.color: modeItem.selected ? constants.brandCyan : constants.mutedForeground
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 10
                                    height: 10
                                    radius: 5
                                    color: constants.brandCyan
                                    visible: modeItem.selected
                                }
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Label {
                                    Layout.fillWidth: true
                                    text: modeItem.modelData.title
                                    font.pixelSize: constants.fontSizeMedium
                                    font.bold: modeItem.selected
                                    color: constants.brandText
                                    wrapMode: Text.Wrap
                                }
                                Label {
                                    Layout.fillWidth: true
                                    text: modeItem.modelData.desc
                                    font.pixelSize: constants.fontSizeSmall
                                    color: constants.mutedForeground
                                    wrapMode: Text.Wrap
                                }
                            }
                        }
                    }
                }
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.topMargin: constants.paddingSmall
            text: qsTr('Server')
            font.pixelSize: constants.fontSizeSmall
            font.bold: true
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 1
            color: constants.mutedForeground
            visible: address_tf.enabled
        }

        TextField {
            id: address_tf
            Layout.fillWidth: true
            visible: enabled

            enabled: root.serverConnectMode != ServerConnectModeComboBox.Mode.Autoconnect
            inputMethodHints: Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
            placeholderText: qsTr('host:port:s')
            font.family: FixedFont

            property bool valid: true

            function validate() {
                if (!enabled) {
                    valid = true
                    return
                }
                valid = Network.isValidServerAddress(address_tf.text)
            }

            onTextChanged: validate()
            onEnabledChanged: validate()
        }

        Label {
            Layout.fillWidth: true
            visible: address_tf.enabled && !address_tf.valid
            text: address_tf.text
                ? qsTr('Invalid server address')
                : qsTr('Pick a server in the list below or type its address')
            font.pixelSize: constants.fontSizeSmall
            color: address_tf.text ? constants.colorError : constants.mutedForeground
            wrapMode: Text.Wrap
        }

        Label {
            Layout.fillWidth: true
            Layout.topMargin: constants.paddingSmall
            text: qsTr('Servers')
            font.pixelSize: constants.fontSizeSmall
            font.bold: true
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 1
            color: constants.mutedForeground
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 160
            Layout.bottomMargin: constants.paddingLarge
            radius: 14
            color: constants.brandSurface
            border.color: constants.brandOutline
            border.width: 1
            clip: true

            ElListView {
                id: serversListView
                anchors.fill: parent
                anchors.margins: 1
                model: Network.serverListModel
                delegate: ServerDelegate {
                    selected: model.name == address_tf.text
                    selectable: address_tf.enabled
                    onClicked: {
                        if (address_tf.enabled)
                            address_tf.text = model.name
                    }
                }

                section.property: 'chain'
                section.criteria: ViewSection.FullString
                section.delegate: Item {
                    width: ListView.view.width
                    height: sectionLabel.implicitHeight + constants.paddingMedium + constants.paddingXSmall
                    required property string section
                    Label {
                        id: sectionLabel
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        anchors.leftMargin: constants.paddingLarge
                        anchors.bottomMargin: constants.paddingXSmall
                        text: section
                            ? serversListView.model.chaintips > 1
                                ? qsTr('Connected @%1').arg(section)
                                : qsTr('Connected')
                            : qsTr('Other known servers')
                        font.pixelSize: constants.fontSizeSmall
                        color: section ? constants.colorCredit : constants.mutedForeground
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        if (!Network.autoConnectDefined) { // initial setup
            root.serverConnectMode = ServerConnectModeComboBox.Mode.Manual
        } else {
            root.serverConnectMode = Network.autoConnect
                ? ServerConnectModeComboBox.Mode.Autoconnect
                : Network.oneServer
                    ? ServerConnectModeComboBox.Mode.Single
                    : ServerConnectModeComboBox.Mode.Manual
        }
        if (root.serverConnectMode != ServerConnectModeComboBox.Mode.Autoconnect)
            root.address = Network.server
    }
}

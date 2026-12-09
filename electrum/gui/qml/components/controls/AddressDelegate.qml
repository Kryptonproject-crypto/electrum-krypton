import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material

import org.electrum 1.0

// One address of the wallet: status dot, address and label (or status) on
// the left, balance and number of transactions on the right.
ItemDelegate {
    id: delegate
    width: ListView.view.width
    height: row.implicitHeight + 2 * constants.paddingMedium
    highlighted: ListView.isCurrentItem

    font.pixelSize: constants.fontSizeMedium // set default font size for child controls

    readonly property bool _hasBalance: model.balance.satsInt != 0
    readonly property color _statusColor: model.held
        ? constants.colorAddressFrozen
        : model.numtx > 0
            ? _hasBalance
                ? constants.colorAddressUsedWithBalance
                : constants.colorAddressUsed
            : model.type == 'change'
                ? constants.colorAddressInternal
                : constants.colorAddressExternal
    readonly property string _statusText: model.held
        ? qsTr('Frozen')
        : model.numtx == 0
            ? qsTr('Not used yet')
            : _hasBalance ? '' : qsTr('Empty')

    background: Rectangle {
        color: delegate.highlighted || delegate.down
            ? constants.brandSurfaceHigh
            : 'transparent'
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: constants.paddingLarge
            anchors.rightMargin: constants.paddingLarge
            height: 1
            color: constants.brandOutline
            opacity: 0.6
        }
    }

    contentItem: Item {}

    RowLayout {
        id: row
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: constants.paddingLarge
        anchors.rightMargin: constants.paddingLarge
        spacing: constants.paddingMedium

        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: 10
            Layout.preferredHeight: 10
            radius: 5
            color: delegate._statusColor
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Label {
                Layout.fillWidth: true
                font.family: FixedFont
                font.pixelSize: constants.fontSizeMedium
                text: model.address
                elide: Text.ElideMiddle
                color: constants.brandText
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: constants.paddingSmall
                Label {
                    text: model.addridx < 10
                        ? '#' + ('0' + model.addridx).slice(-2)
                        : '#' + model.addridx
                    font.pixelSize: constants.fontSizeSmall
                    color: constants.mutedForeground
                    visible: model.addridx !== undefined && model.addridx >= 0
                }
                Label {
                    Layout.fillWidth: true
                    text: model.label != '' ? model.label : delegate._statusText
                    font.pixelSize: constants.fontSizeSmall
                    font.bold: model.label != ''
                    color: model.label != '' ? constants.brandText : constants.mutedForeground
                    elide: Text.ElideRight
                }
            }
        }

        ColumnLayout {
            Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
            spacing: 2
            visible: model.numtx > 0

            Label {
                Layout.alignment: Qt.AlignRight
                visible: delegate._hasBalance
                text: Config.formatSats(model.balance, false) + ' ' + Config.baseUnit
                font.pixelSize: constants.fontSizeMedium
                font.bold: true
                color: constants.brandText
            }
            Label {
                Layout.alignment: Qt.AlignRight
                text: model.numtx > 1
                    ? qsTr('%1 transactions').arg(model.numtx)
                    : qsTr('1 transaction')
                font.pixelSize: constants.fontSizeSmall
                color: constants.mutedForeground
            }
        }
    }
}

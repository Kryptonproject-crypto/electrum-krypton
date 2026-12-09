import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material

ItemDelegate {
    id: root

    height: item.height + 2 * constants.paddingSmall + 6
    width: ListView.view.width
    font.pixelSize: constants.fontSizeSmall // set default font size for child controls

    highlighted: ListView.isCurrentItem

    // card, Krypton style
    leftInset: constants.paddingLarge
    rightInset: constants.paddingLarge
    topInset: 3
    bottomInset: 3
    background: Rectangle {
        radius: constants.paddingMedium
        color: root.down || root.highlighted ? constants.brandSurfaceHigh : constants.brandSurface
        border.color: root.highlighted ? constants.brandCyan : constants.brandOutline
    }

    function getKey() {
        return model.key
    }

    GridLayout {
        id: item

        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: constants.paddingLarge + constants.paddingMedium
            rightMargin: constants.paddingLarge + constants.paddingMedium
        }

        columns: 2

        Rectangle {
            Layout.columnSpan: 2
            Layout.fillWidth: true
            Layout.preferredHeight: constants.paddingXXSmall
            color: 'transparent'
        }

        Image {
            Layout.rowSpan: 2
            Layout.preferredWidth: constants.iconSizeLarge
            Layout.preferredHeight: constants.iconSizeLarge
            source: model.is_lightning
                ? "../../../icons/lightning.png"
                : "../../../icons/krypton_logo.png"
            sourceSize.width: 64
            sourceSize.height: 64

            Image {
                visible: model.onchain_fallback
                z: -1
                source: "../../../icons/bitcoin.png"
                anchors {
                    right: parent.right
                    bottom: parent.bottom
                }
                width: parent.width /2
                height: parent.height /2
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Label {
                Layout.fillWidth: true
                text: model.message
                    ? model.message
                    : model.type == 'request'
                        ? model.address
                        : ''
                elide: Text.ElideRight
                wrapMode: Text.Wrap
                maximumLineCount: 2
                font.pixelSize: model.message ? constants.fontSizeMedium : constants.fontSizeSmall
            }

            Label {
                id: amount
                text: model.amount.isEmpty
                    ? ''
                    : model.amount.isMax
                        ? 'MAX'
                        : constants.trimAmount(Config.formatSats(model.amount))
                font.pixelSize: constants.fontSizeMedium
                font.bold: true
            }

            Label {
                text: model.amount.isEmpty || model.amount.isMax ? '' : Config.baseUnit
                font.pixelSize: constants.fontSizeMedium
                color: Material.accentColor
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Label {
                text: model.status_str
                color: Material.accentColor
            }
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: status_icon.height
                Image {
                    id: status_icon
                    source: model.status == 0
                                ? '../../../icons/unpaid.png'
                                : model.status == 1
                                    ? '../../../icons/expired.png'
                                    : model.status == 3
                                        ? '../../../icons/confirmed.png'
                                        : model.status == 7
                                            ? '../../../icons/unconfirmed.png'
                                            : ''
                    width: constants.iconSizeSmall
                    height: constants.iconSizeSmall
                }
            }
            Label {
                id: fiatValue
                visible: Daemon.fx.enabled && !model.amount.isMax
                Layout.alignment: Qt.AlignRight
                text: model.amount.isEmpty ? '' : Daemon.fx.fiatValue(model.amount, false)
                font.family: FixedFont
                font.pixelSize: constants.fontSizeSmall
            }
            Label {
                visible: Daemon.fx.enabled && !model.amount.isMax
                Layout.alignment: Qt.AlignRight
                text: model.amount.isEmpty ? '' : Daemon.fx.fiatCurrency
                font.pixelSize: constants.fontSizeSmall
                color: Material.accentColor
            }
        }

        Rectangle {
            Layout.columnSpan: 2
            Layout.fillWidth: true
            Layout.preferredHeight: constants.paddingXXSmall
            color: 'transparent'
        }

    }

    Connections {
        target: Config
        function onBaseUnitChanged() {
            amount.text = model.amount.isEmpty ? '' : constants.trimAmount(Config.formatSats(model.amount))
        }
        function onThousandsSeparatorChanged() {
            amount.text = model.amount.isEmpty ? '' : constants.trimAmount(Config.formatSats(model.amount))
        }
    }
    Connections {
        target: Daemon.fx
        function onQuotesUpdated() {
            fiatValue.text = model.amount.isEmpty ? '' : Daemon.fx.fiatValue(model.amount, false)
        }
    }

}

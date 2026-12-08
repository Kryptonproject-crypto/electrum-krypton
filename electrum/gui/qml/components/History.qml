import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQml.Models

import org.electrum 1.0

import "controls"

Pane {
    id: rootItem
    visible: Daemon.currentWallet
    padding: 0
    clip: true

    background: Rectangle {
        color: Material.background
    }

    ElListView {
        id: listview
        width: parent.width
        height: parent.height
        boundsBehavior: Flickable.StopAtBounds
        reuseItems: true
        property bool dragScrolling: vdragscroll.drag.active
        // keeps a buffer of delegate items outside the view, this makes normal scrolling (flicking) smoother
        cacheBuffer: dragScrolling ? 0 : 1000

        model: visualModel

        header: Item {
            width: ListView.view.width
            height: balanceSummary.height + constants.paddingLarge + constants.paddingSmall
            // the card changes height (e.g. syncing -> balance); keep it fully in view
            // instead of leaving the list scrolled to a stale offset
            onHeightChanged: {
                if (listview.contentY < listview.originY + 2 * height)
                    Qt.callLater(function() { listview.contentY = listview.originY })
            }
            BalanceSummary {
                id: balanceSummary
                x: constants.paddingLarge
                y: constants.paddingLarge
                width: parent.width - 2 * constants.paddingLarge
            }
        }
        headerPositioning: ListView.InlineHeader

        readonly property variant sectionLabels: {
            'local': qsTr('Local'),
            'mempool': qsTr('Mempool'),
            'today': qsTr('Today'),
            'yesterday': qsTr('Yesterday'),
            'lastweek': qsTr('Last week'),
            'lastmonth': qsTr('Last month'),
            'older': qsTr('Older')
        }

        section.property: 'section'
        section.criteria: ViewSection.FullString
        section.delegate: Item {
            width: ListView.view.width
            height: sectionLabel.height + constants.paddingLarge + constants.paddingXSmall
            required property string section
            Label {
                id: sectionLabel
                x: constants.paddingXLarge
                y: constants.paddingLarge
                text: listview.sectionLabels[section].toUpperCase()
                font.pixelSize: constants.fontSizeSmall
                font.bold: true
                font.letterSpacing: 1.2
                color: constants.mutedForeground
            }
        }

        DelegateModel {
            id: visualModel
            model: Daemon.currentWallet.historyModel

            groups: [
                DelegateModelGroup { name: 'today'; includeByDefault: false },
                DelegateModelGroup { name: 'yesterday'; includeByDefault: false },
                DelegateModelGroup { name: 'lastweek'; includeByDefault: false },
                DelegateModelGroup { name: 'lastmonth'; includeByDefault: false },
                DelegateModelGroup { name: 'older'; includeByDefault: false }
            ]

            delegate: HistoryItemDelegate { }
        }

        ScrollIndicator.vertical: ScrollIndicator { }

        ColumnLayout {
            visible: Daemon.currentWallet.historyModel.count == 0 && !Daemon.currentWallet.synchronizing
            anchors.centerIn: parent
            anchors.verticalCenterOffset: listview.headerItem ? listview.headerItem.height / 2 : 0
            width: listview.width * 4/5
            spacing: constants.paddingMedium

            Image {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: constants.iconSizeXXLarge
                Layout.preferredHeight: constants.iconSizeXXLarge
                source: '../../icons/electrum.png'
                sourceSize.width: constants.iconSizeXXLarge * 2
                sourceSize.height: constants.iconSizeXXLarge * 2
                opacity: 0.5
            }
            Label {
                Layout.fillWidth: true
                font.pixelSize: constants.fontSizeLarge
                font.bold: true
                text: qsTr('No transactions yet')
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
            }
            Label {
                Layout.fillWidth: true
                font.pixelSize: constants.fontSizeMedium
                color: constants.mutedForeground
                text: qsTr('Tap Receive to get your KYP address and start receiving payments.')
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    MouseArea {
        id: vdragscroll
        anchors {
            top: listview.top
            right: listview.right
            bottom: listview.bottom
        }
        width: constants.fingerWidth
        drag.target: dragb
        onPressedChanged: if (pressed) {
            dragb.y = mouseY + listview.y - dragb.height/2
        }
    }

    Rectangle {
        id: dragb
        anchors.right: vdragscroll.left
        width: postext.width + constants.paddingXXLarge
        height: postext.height + constants.paddingXXLarge
        radius: constants.paddingXSmall

        color: constants.colorAlpha(Material.accentColor, 0.33)
        border.color: Material.accentColor
        opacity : vdragscroll.drag.active ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 300 } }

        onYChanged: {
            if (vdragscroll.drag.active) {
                listview.contentY =
                    Math.max(listview.originY,
                    Math.min(listview.contentHeight - listview.height + listview.originY,
                        ((y-listview.y)/(listview.height - dragb.height)) * (listview.contentHeight - listview.height + listview.originY) ))
            }
        }
        Label {
            id: postext
            anchors.centerIn: parent
            text: dragb.opacity
                    ? listview.itemAt(0,listview.contentY + (dragb.y + dragb.height/2)).delegateModel.date
                    : ''
            font.pixelSize: constants.fontSizeLarge
        }
    }

    Connections {
        target: Network
        function onHeightChanged(height) {
            Daemon.currentWallet.historyModel.updateBlockchainHeight(height)
        }
    }

    Connections {
        target: Daemon
        function onWalletLoaded() {
            listview.reuseItems = false  // flush the reuseItems delegate instance pool
            listview.positionViewAtBeginning()
            listview.reuseItems = true  // re-enable delegate instance reuse
        }
    }

    StackView.onVisibleChanged: {
        // refresh model if History becomes visible and the model is dirty.
        if (StackView.visible) {
            listview.reuseItems = false
            Daemon.currentWallet.historyModel.initModel(false)
            listview.reuseItems = true
        }
    }
}

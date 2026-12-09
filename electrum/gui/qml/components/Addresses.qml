import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQml.Models

import org.electrum 1.0

import "controls"

Pane {
    id: rootItem
    objectName: 'Addresses'

    padding: 0

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        ColumnLayout {
            id: layout
            Layout.fillWidth: true
            Layout.fillHeight: true

            Pane {
                id: filtersPane
                Layout.fillWidth: true
                leftPadding: constants.paddingLarge
                rightPadding: constants.paddingLarge
                topPadding: constants.paddingMedium
                bottomPadding: constants.paddingMedium
                background: null

                ColumnLayout {
                    width: parent.width
                    spacing: constants.paddingMedium

                    // Addresses / Coins / Both
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 40
                        radius: 20
                        color: constants.brandSurface
                        border.width: 1
                        border.color: constants.brandOutline

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 3
                            spacing: 3

                            Repeater {
                                model: [
                                    { text: qsTr('Addresses'), value: 1 },
                                    { text: qsTr('Coins'), value: 2 },
                                    { text: qsTr('Both'), value: 3 }
                                ]
                                delegate: AbstractButton {
                                    id: segment
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    readonly property bool selected: listview.filterModel.showAddressesCoins == modelData.value
                                    onClicked: {
                                        listview.filterModel.showAddressesCoins = modelData.value
                                        Config.addresslistShowType = modelData.value
                                    }
                                    background: Rectangle {
                                        radius: height / 2
                                        color: segment.selected
                                            ? constants.colorAlpha(constants.brandCyan, 0.18)
                                            : segment.down ? constants.brandSurfaceHigh : 'transparent'
                                        border.width: segment.selected ? 1 : 0
                                        border.color: constants.brandCyan
                                    }
                                    contentItem: Label {
                                        text: modelData.text
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        font.pixelSize: constants.fontSizeSmall
                                        font.bold: segment.selected
                                        color: segment.selected ? constants.brandCyan : constants.mutedForeground
                                        elide: Text.ElideRight
                                    }
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: constants.paddingSmall

                        TextField {
                            id: searchEdit
                            Layout.fillWidth: true
                            rightPadding: 40
                            placeholderText: qsTr('Search an address or a label')
                            inputMethodHints: Qt.ImhNoPredictiveText
                            onTextChanged: listview.filterModel.filterText = text

                            Image {
                                anchors.right: parent.right
                                anchors.rightMargin: constants.paddingMedium
                                anchors.verticalCenter: parent.verticalCenter
                                source: Qt.resolvedUrl('../../icons/krypton/search.svg')
                                sourceSize.width: 20
                                sourceSize.height: 20
                                opacity: 0.8
                            }
                        }

                        // show used addresses
                        AbstractButton {
                            id: showUsed
                            checkable: true
                            enabled: listview.filterModel.showAddressesCoins != 2
                            opacity: enabled ? 1 : 0.4
                            implicitHeight: searchEdit.implicitHeight - 8
                            implicitWidth: usedRow.implicitWidth + 2 * constants.paddingMedium
                            onCheckedChanged: {
                                listview.filterModel.showUsed = checked
                            }
                            onClicked: Config.addresslistShowUsed = checked
                            Component.onCompleted: {
                                checked = Config.addresslistShowUsed
                                listview.filterModel.showUsed = checked
                            }
                            background: Rectangle {
                                radius: constants.paddingSmall
                                color: showUsed.checked
                                    ? constants.colorAlpha(constants.brandCyan, 0.18)
                                    : constants.brandSurface
                                border.width: 1
                                border.color: showUsed.checked ? constants.brandCyan : constants.brandOutline
                            }
                            contentItem: Item {
                                RowLayout {
                                    id: usedRow
                                    anchors.centerIn: parent
                                    spacing: constants.paddingXXSmall
                                    Label {
                                        text: showUsed.checked ? '✓' : ''
                                        visible: showUsed.checked
                                        font.bold: true
                                        color: constants.brandCyan
                                    }
                                    Label {
                                        text: qsTr('Used')
                                        font.pixelSize: constants.fontSizeSmall
                                        font.bold: showUsed.checked
                                        color: showUsed.checked ? constants.brandCyan : constants.mutedForeground
                                    }
                                }
                            }
                        }
                    }
                }

                Component.onCompleted: {
                    listview.filterModel.showAddressesCoins = Config.addresslistShowType
                }
            }

            Frame {
                id: channelsFrame
                Layout.fillWidth: true
                Layout.fillHeight: true

                verticalPadding: bg.lineWidth
                horizontalPadding: 0
                background: PaneInsetBackground { id: bg; vertical: false }

                ElListView {
                    id: listview

                    anchors.fill: parent
                    clip: true

                    property QtObject backingModel: Daemon.currentWallet.addressCoinModel
                    property QtObject filterModel: Daemon.currentWallet.addressCoinModel.filterModel
                    property bool selectMode: false
                    property bool freeze: true
                    model: visualModel
                    currentIndex: -1

                    section.property: 'type'
                    section.criteria: ViewSection.FullString
                    section.delegate: sectionDelegate

                    function getSelectedItems() {
                        var items = []
                        for (let i = 0; i < selectedGroup.count; i++) {
                            let modelitem = selectedGroup.get(i).model
                            if (modelitem.outpoint)
                                items.push(modelitem.outpoint)
                            else
                                items.push(modelitem.address)
                        }
                        return items
                    }

                    DelegateModel {
                        id: visualModel
                        model: listview.filterModel
                        groups: [
                            DelegateModelGroup {
                                id: selectedGroup;
                                name: 'selected'
                                onCountChanged: {
                                    if (count == 0)
                                        listview.selectMode = false
                                }
                            }
                        ]

                        delegate: Loader {
                            id: loader
                            width: parent.width

                            sourceComponent: model.outpoint ? _coinDelegate : _addressDelegate

                            function toggle() {
                                loader.DelegateModel.inSelected = !loader.DelegateModel.inSelected
                            }

                            Component {
                                id: _addressDelegate
                                AddressDelegate {
                                    id: addressDelegate
                                    width: parent.width
                                    property bool selected: loader.DelegateModel.inSelected
                                    highlighted: selected
                                    onClicked: {
                                        if (!listview.selectMode) {
                                            var page = app.stack.push(Qt.resolvedUrl('AddressDetails.qml'), {
                                                address: model.address
                                            })
                                            page.addressDetailsChanged.connect(function() {
                                                // update listmodel when details change
                                                listview.backingModel.updateAddress(model.address)
                                            })
                                            page.addressDeleted.connect(function() {
                                                // update listmodel when address removed
                                                listview.backingModel.deleteAddress(model.address)
                                            })
                                        } else {
                                            loader.toggle()
                                        }
                                    }
                                    onPressAndHold: {
                                        loader.toggle()
                                        if (!listview.selectMode && selectedGroup.count > 0)
                                            listview.selectMode = true
                                    }
                                }
                            }
                            Component {
                                id: _coinDelegate
                                Pane {
                                    height: coinDelegate.height
                                    padding: 0
                                    background: Rectangle {
                                        color: Qt.darker(constants.darkerBackground, 1.10)
                                    }

                                    CoinDelegate {
                                        id: coinDelegate
                                        width: parent.width
                                        property bool selected: loader.DelegateModel.inSelected
                                        highlighted: selected
                                        indent: listview.filterModel.showAddressesCoins == 2 ? 0 : constants.paddingLarge * 2
                                        onClicked: {
                                            if (!listview.selectMode) {
                                                var page = app.stack.push(Qt.resolvedUrl('TxDetails.qml'), {
                                                    txid: model.txid
                                                })
                                            } else {
                                                loader.toggle()
                                            }
                                        }
                                        onPressAndHold: {
                                            loader.toggle()
                                            if (!listview.selectMode && selectedGroup.count > 0)
                                                listview.selectMode = true
                                        }
                                    }
                                }
                            }
                        }

                    }
                    add: Transition {
                        NumberAnimation { properties: "opacity"; from: 0.0; to: 1.0; duration: 300
                            easing.type: Easing.OutQuad
                        }
                    }

                    onSelectModeChanged: {
                        if (selectMode) {
                            listview.freeze = !selectedGroup.get(0).model.held
                        }
                    }

                    ScrollIndicator.vertical: ScrollIndicator { }
                }
            }
        }

        ButtonContainer {
            Layout.fillWidth: true

            FlatButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                text: listview.freeze ? qsTr('Freeze') : qsTr('Unfreeze')
                icon.source: '../../icons/krypton/freeze.svg'
                visible: listview.selectMode
                onClicked: {
                    var items = listview.getSelectedItems()
                    listview.backingModel.setFrozenForItems(listview.freeze, items)
                    selectedGroup.remove(0, selectedGroup.count)
                }
            }
            // FlatButton {
            //     Layout.fillWidth: true
            //     Layout.preferredWidth: 1
            //     text: qsTr('Pay from...')
            //     icon.source: '../../icons/krypton/send.svg'
            //     visible: listview.selectMode
            //     enabled: false // TODO
            //     onClicked: {
            //         //
            //     }
            // }
        }

    }
    property color navigationBarBackgroundColor: constants.highlightBackground

    Component {
        id: sectionDelegate
        Item {
            id: root
            width: ListView.view.width
            height: childrenRect.height
            required property string section
            property string section_label: section == 'receive'
                ? qsTr('Receive addresses')
                : section == 'change'
                    ? qsTr('Change addresses')
                    : section == 'imported'
                        ? qsTr('Imported addresses')
                        : section + ' ' + qsTr('addresses')

            ColumnLayout {
                width: parent.width
                Heading {
                    Layout.leftMargin: constants.paddingLarge
                    Layout.rightMargin: constants.paddingLarge
                    text: root.section_label
                }
            }
        }
    }

    Component.onCompleted: {
        Daemon.currentWallet.addressCoinModel.initModel()
    }
}

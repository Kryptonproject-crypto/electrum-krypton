import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import org.electrum 1.0

import "../controls"

WizardComponent {
    securePage: true

    valid: seedtext.text != ''

    function apply() {
        wizard_data['seed'] = seedtext.text
        wizard_data['seed_variant'] = 'electrum' // generated seed always electrum variant
        wizard_data['seed_extend'] = true  // true so we get forwarded to the passphrase page
    }

    function setWarningText(numwords) {
        var t = [
            '<p>',
            qsTr('Please save these %1 words on paper (order is important).').arg(numwords),
            qsTr('This seed will allow you to recover your wallet in case of computer failure.'),
            '</p>',
            '<b>' + qsTr('WARNING') + ':</b>',
            '<ul>',
            '<li>' + qsTr('Never disclose your seed.') + '</li>',
            '<li>' + qsTr('Never type it on a website.') + '</li>',
            '<li>' + qsTr('Do not store it electronically.') + '</li>',
            '</ul>'
        ]
        warningtext.text = t.join(' ')
    }

    Flickable {
        anchors.fill: parent
        contentHeight: mainLayout.height
        clip:true
        interactive: height < contentHeight

        GridLayout {
            id: mainLayout
            width: parent.width
            columns: 1

            InfoTextArea {
                id: warningtext
                Layout.fillWidth: true
                iconStyle: InfoTextArea.IconStyle.Warn
            }

            Label {
                Layout.topMargin: constants.paddingMedium
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: qsTr('Your wallet generation seed is:')
            }

            // holds the seed; shown below as a numbered word grid
            SeedTextArea {
                id: seedtext
                readOnly: true
                visible: false
                Layout.fillWidth: true
            }

            BusyIndicator {
                Layout.alignment: Qt.AlignHCenter
                visible: seedtext.text == ''
                running: visible
            }

            GridLayout {
                id: wordGrid
                visible: seedtext.text != ''
                Layout.fillWidth: true
                columns: 3
                columnSpacing: constants.paddingSmall
                rowSpacing: constants.paddingSmall

                Repeater {
                    model: seedtext.text != '' ? seedtext.text.split(' ') : []
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: wordRow.implicitHeight + 2 * constants.paddingSmall
                        radius: constants.paddingSmall
                        color: constants.brandSurface
                        border.color: constants.brandOutline
                        RowLayout {
                            id: wordRow
                            anchors.fill: parent
                            anchors.leftMargin: constants.paddingSmall
                            anchors.rightMargin: constants.paddingXXSmall
                            spacing: constants.paddingXSmall
                            Label {
                                text: (index + 1)
                                font.pixelSize: constants.fontSizeXSmall
                                font.bold: true
                                color: constants.brandCyan
                                Layout.preferredWidth: constants.fontSizeXSmall * 1.6
                            }
                            Label {
                                Layout.fillWidth: true
                                text: modelData
                                font.family: FixedFont
                                font.bold: true
                                font.pixelSize: constants.fontSizeMedium
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }

            Component.onCompleted : {
                setWarningText(12)
            }
        }
    }

    Component.onCompleted: {
        bitcoin.generateSeed(wizard_data['seed_type'])
    }

    Bitcoin {
        id: bitcoin
        onGeneratedSeedChanged: {
            seedtext.text = generatedSeed
            setWarningText(generatedSeed.split(' ').length)
        }
    }
}

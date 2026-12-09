import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

Dialog {
    id: abstractdialog

    property bool allowClose: true
    property string iconSource
    property bool resizeWithKeyboard: true
    // inheriting classes can set needsSystemBarPadding this false to disable padding
    property bool needsSystemBarPadding: true

    property bool _result: false
    // workaround: remember opened state, to inhibit closed -> closed event
    property bool _wasOpened: false

    // Add bottom padding for Android navigation bar if needed
    bottomPadding: needsSystemBarPadding && app.keyboardFreeZone.state != 'visible' ? app.navigationBarHeight : 0

    // called to finally close dialog after checks by onClosing handler in main.qml
    function doClose() {
        doReject()
    }

    // avoid potential multiple signals, only emit once
    function doAccept() {
        if (_result)
            return
        _result = true
        accept()
    }

    // avoid potential multiple signals, only emit once
    function doReject() {
        if (_result)
            return
        _result = true
        reject()
    }

    parent: resizeWithKeyboard ? app.keyboardFreeZone : Overlay.overlay
    modal: true
    Overlay.modal: Rectangle {
        color: "#aa000000"
    }

    // Krypton style: navy card with a thin outline, instead of Material grey
    // (full-screen dialogs get square corners and no outline)
    readonly property bool _fullscreen: parent ? width >= parent.width - 1 : false
    background: Rectangle {
        color: constants.dialogColor
        radius: abstractdialog._fullscreen ? 0 : constants.cardRadius
        border.color: constants.brandOutline
        border.width: abstractdialog._fullscreen ? 0 : 1
    }

    closePolicy: allowClose
        ? Popup.CloseOnEscape | Popup.CloseOnPressOutside
        : Popup.NoAutoClose

    onOpenedChanged: {
        if (opened) {
            app.activeDialogs.push(abstractdialog)
            _wasOpened = true
            _result = false
        } else {
            if (!_wasOpened)
                return
            if (app.activeDialogs.indexOf(abstractdialog) < 0) {
                console.log('dialog should exist in activeDialogs!')
                app.activeDialogs.pop()
                return
            }
            app.activeDialogs.splice(app.activeDialogs.indexOf(abstractdialog),1)
        }
    }

    header: ColumnLayout {
        spacing: 0

        // Add top padding for status bar on Android when using edge-to-edge
        Item {
            visible: needsSystemBarPadding && app.statusBarHeight > 0
            Layout.fillWidth: true
            Layout.preferredHeight: app.statusBarHeight
        }

        RowLayout {
            spacing: 0

            // icon in a soft brand-tinted circle
            Rectangle {
                visible: iconSource
                Layout.preferredWidth: constants.iconSizeXLarge
                Layout.preferredHeight: constants.iconSizeXLarge
                Layout.leftMargin: constants.paddingLarge
                Layout.topMargin: constants.paddingMedium
                Layout.bottomMargin: constants.paddingMedium
                radius: width / 2
                color: constants.colorAlpha(constants.brandBlue, 0.15)
                border.color: constants.colorAlpha(constants.brandCyan, 0.35)
                Image {
                    anchors.centerIn: parent
                    width: parent.width * 0.6
                    height: width
                    sourceSize.width: width * 2
                    sourceSize.height: height * 2
                    source: iconSource
                }
            }

            Label {
                text: title
                wrapMode: Text.Wrap
                elide: Label.ElideRight
                Layout.fillWidth: true
                leftPadding: iconSource ? constants.paddingMedium : constants.paddingXLarge
                topPadding: constants.paddingXLarge
                bottomPadding: constants.paddingXLarge
                rightPadding: constants.paddingXLarge
                font.bold: true
                font.pixelSize: constants.fontSizeLarge
                color: constants.brandText
            }
        }

        // brand gradient rule under the title, as in the whitepaper
        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: constants.paddingXLarge
            Layout.rightMargin: constants.paddingXLarge
            Layout.preferredHeight: 2
            radius: 1
            opacity: 0.8
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: constants.brandCyan }
                GradientStop { position: 0.5; color: constants.brandBlue }
                GradientStop { position: 1.0; color: constants.brandViolet }
            }
        }
    }

}

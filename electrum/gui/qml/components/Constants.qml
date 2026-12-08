import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material

Item {
    readonly property int paddingXXSmall: 4
    readonly property int paddingXSmall: 6
    readonly property int paddingSmall: 8
    readonly property int paddingMedium: 12
    readonly property int paddingLarge: 16
    readonly property int paddingXLarge: 20
    readonly property int paddingXXLarge: 28

    readonly property int fontSizeXSmall: 10
    readonly property int fontSizeSmall: 12
    readonly property int fontSizeMedium: 15
    readonly property int fontSizeLarge: 18
    readonly property int fontSizeXLarge: 22
    readonly property int fontSizeXXLarge: 28

    readonly property int iconSizeXSmall: 12
    readonly property int iconSizeSmall: 16
    readonly property int iconSizeMedium: 24
    readonly property int iconSizeLarge: 32
    readonly property int iconSizeXLarge: 48
    readonly property int iconSizeXXLarge: 64

    readonly property int fingerWidth: 64 // TODO: determine finger width from screen dimensions and resolution

    // Krypton brand palette, taken from the Krypton whitepaper / website:
    // cyan -> blue -> violet gradient on a deep navy background.
    readonly property color brandCyan: '#00b4ff'
    readonly property color brandBlue: '#2c64ff'
    readonly property color brandViolet: '#5a0aff'
    readonly property color brandVioletLight: '#8b5cff'   // violet readable as text on dark
    readonly property color brandBackground: '#070b19'
    readonly property color brandBackgroundBottom: '#140c36'
    readonly property color brandSurface: '#0f1630'
    readonly property color brandSurfaceHigh: '#18214a'
    readonly property color brandOutline: '#222b52'
    readonly property color brandText: '#e8ecf7'
    readonly property int cardRadius: 16

    property color mutedForeground: '#7d8aa8'
    property color darkerBackground: '#050814'
    property color darkerDialogBackground: '#080d22'
    property color highlightBackground: brandSurface
    property color dialogColor: '#0c1229'
    property color seedTextAreaBackground: '#0f1630'
    property color notificationBackground: brandSurfaceHigh

    property color colorCredit: "#3ee0a0"
    property color colorDebit: "#ff6b81"

    property color colorInfo: Material.accentColor
    property color colorWarning: '#ffc94d'
    property color colorError: '#ffff8080'
    property color colorProgress: '#ffffff80'
    property color colorDone: '#ff80ff80'
    property color colorValidBackground: '#ff008000'
    property color colorInvalidBackground: '#ff800000'
    property color colorAcceptable: '#ff8080ff'
    property color colorOk: colorDone

    property color colorLightningLocal: "#6060ff"
    property color colorLightningLocalReserve: "#0000a0"
    property color colorLightningRemote: "yellow"
    property color colorLightningRemoteReserve: Qt.darker(colorLightningRemote, 1.5)
    property color colorChannelOpen: "#ff80ff80"

    property color colorPiechartTotal: Material.accentColor
    property color colorPiechartOnchain: brandBlue
    property color colorPiechartFrozen: 'gray'
    property color colorPiechartLightning: 'orange'
    property color colorPiechartLightningFrozen: Qt.darker('orange', 1.20)
    property color colorPiechartUnconfirmed: brandVioletLight
    property color colorPiechartUnmatured: 'magenta'

    property color colorPiechartParticipant: 'gray'
    property color colorPiechartSignature: 'yellow'

    property color colorAddressExternal: brandCyan
    property color colorAddressInternal: brandVioletLight
    property color colorAddressUsed: '#3a4466'
    property color colorAddressUsedWithBalance: colorCredit
    property color colorAddressFrozen: '#7d8aa8'
    property color colorAddressBilling: "#8cb3f2"
    property color colorAddressSwap: colorAddressBilling
    property color colorAddressAccounting: "#ff9b45"

    // Config.formatSats keeps a trailing decimal point on whole amounts
    // ("75."), which is meant for column alignment. Drop it for display.
    function trimAmount(text) {
        return String(text).replace(/\.$/, '')
    }

    function colorAlpha(baseColor, alpha) {
        return Qt.rgba(baseColor.r, baseColor.g, baseColor.b, alpha)
    }
}

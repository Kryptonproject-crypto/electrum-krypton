import QtQuick
import QtQuick.Controls

// Krypton: settings row with a switch on the right. 'toggled' is only emitted on user action.
SettingsRow {
    id: root

    property alias checked: sw.checked
    signal toggled(bool checked)

    Switch {
        id: sw
        onToggled: root.toggled(checked)
    }
}

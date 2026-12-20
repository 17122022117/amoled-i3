import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.services
import qs.widgets

// Tray icon menus, drawn in the shell's own style. Submenus replace the list.
Popup {
    id: root
    name: "tray"
    boxWidth: 260
    spacing: 2
    alignX: Ui.trayX
    property var path: []
    onVisibleChanged: path = []
    QsMenuOpener { id: opener; menu: root.path.length ? root.path[root.path.length - 1] : (root.visible ? Ui.trayItem?.menu ?? null : null) }

    component Entry: Rectangle {
        id: e
        property string label: ""
        property string glyph: ""
        property string image: ""
        property bool more: false
        signal clicked()
        width: parent.width; height: 30; radius: 10
        opacity: enabled ? 1 : 0.4
        color: area.containsMouse && enabled ? Theme.hover : "transparent"
        Icon { x: 8; height: parent.height; text: e.glyph; font.pixelSize: 14 }
        IconImage { visible: e.image !== "" && e.glyph === ""; x: 8; anchors.verticalCenter: parent.verticalCenter; implicitSize: 16; source: e.image }
        Txt { x: 32; width: parent.width - 60; height: parent.height; text: e.label.replace(/_(?=\w)/, "") }
        Icon { visible: e.more; anchors { right: parent.right; rightMargin: 8 } height: parent.height; text: Theme.icon.right; color: Theme.dim }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: e.clicked() }
    }
    Entry { visible: root.path.length > 0; label: "Back"; glyph: Theme.icon.left; onClicked: root.path = root.path.slice(0, -1) }
    Repeater {
        model: opener.children
        Item {
            id: slot
            required property var modelData
            width: parent.width; height: modelData.isSeparator ? 9 : 30
            Rectangle { visible: slot.modelData.isSeparator; width: parent.width; height: 1; y: 4; color: Theme.border }
            Entry {
                visible: !slot.modelData.isSeparator
                enabled: slot.modelData.enabled
                label: slot.modelData.text
                image: slot.modelData.icon
                glyph: slot.modelData.buttonType !== QsMenuButtonType.None && slot.modelData.checkState === Qt.Checked ? Theme.icon.check : ""
                more: slot.modelData.hasChildren
                onClicked: {
                    if (slot.modelData.hasChildren) { root.path = root.path.concat([slot.modelData]); return }
                    slot.modelData.triggered()
                    Ui.open = ""
                }
            }
        }
    }
}

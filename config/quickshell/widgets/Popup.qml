import QtQuick
import Quickshell
import qs
import qs.services

// Base for popups opened from the bar. Closes on outside click.
PopupWindow {
    id: root
    required property var bar
    required property string name
    default property alias content: col.data
    property int boxWidth: 360
    property real alignX: -1        // >= 0: center on this bar x
    property alias spacing: col.spacing

    // grabFocus does nothing on X11, so the window covers everything above the
    // bar and closes on a click outside the box. Shortcuts toggle via i3.
    anchor.window: bar
    anchor.rect.x: 0
    anchor.rect.y: 0
    anchor.edges: Edges.Top | Edges.Left
    anchor.gravity: Edges.Top | Edges.Right
    anchor.adjustment: PopupAdjustment.None
    implicitWidth: bar.width
    implicitHeight: bar.screen.height - bar.height
    color: "transparent"
    visible: Ui.open === name
    onVisibleChanged: if (visible) enter.restart()

    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: Ui.open = "" }

    Rectangle {
        id: box
        property real slide: 0
        x: {
            const c = root.alignX >= 0 ? root.alignX : root.bar.width
            return Math.max(Theme.edge, Math.min(root.bar.width - Theme.edge - width, c - width / 2))
        }
        y: parent.height - height - 8 + slide
        width: root.boxWidth
        height: col.implicitHeight + 32
        radius: Theme.radius
        color: Theme.bg
        border { width: 1; color: Theme.border }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        ParallelAnimation {
            id: enter
            NumberAnimation { target: box; property: "opacity"; from: 0; to: 1; duration: Theme.anim }
            NumberAnimation { target: box; property: "slide"; from: 12; to: 0; duration: Theme.anim; easing.type: Easing.OutCubic }
        }
        Column { id: col; x: 16; y: 16; width: parent.width - 32; spacing: 12 }
    }
}

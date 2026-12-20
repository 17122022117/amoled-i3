import QtQuick

// Two voice waves on a dot-matrix display (shaders/wave.frag)
ShaderEffect {
    id: root
    property var bars: []
    property real time: 40
    property real level: 0
    property real busy: 0
    readonly property size size: Qt.size(width, height)
    function v(i) { return Qt.vector4d(bars[i] ?? 0, bars[i + 1] ?? 0, bars[i + 2] ?? 0, bars[i + 3] ?? 0) }
    readonly property vector4d b0: v(0)
    readonly property vector4d b1: v(4)
    readonly property vector4d b2: v(8)
    readonly property vector4d b3: v(12)
    Behavior on busy { NumberAnimation { duration: 350 } }
    FrameAnimation { running: root.visible; onTriggered: root.time += Math.min(frameTime, 0.1) * (1 + root.busy) }
    blending: true
    fragmentShader: Qt.resolvedUrl("../shaders/wave.frag.qsb")
}

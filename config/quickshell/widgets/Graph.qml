import QtQuick
import qs

Canvas {
    id: root
    property var values: []
    property var second: []
    property real max: 1      // 0: scale to the data
    property int keep: 60
    onValuesChanged: if (visible) requestPaint()
    onSecondChanged: if (visible) requestPaint()
    onVisibleChanged: if (visible) requestPaint()
    onPaint: {
        const c = getContext("2d")
        c.reset()
        const top = max > 0 ? max : Math.max(102400, ...values, ...second)
        const line = (v, stroke, fill) => {
            if (v.length < 2) return
            const x = i => width - (v.length - 1 - i) * width / (keep - 1)
            const y = n => height - 1 - Math.min(1, n / top) * (height - 3)
            c.beginPath()
            v.forEach((n, i) => i ? c.lineTo(x(i), y(n)) : c.moveTo(x(i), y(n)))
            c.strokeStyle = stroke; c.lineWidth = 1.5; c.stroke()
            if (!fill) return
            c.lineTo(width, height); c.lineTo(x(0), height); c.closePath()
            c.fillStyle = fill; c.fill()
        }
        line(second, "#7a7a7a", "")
        line(values, "#ffffff", "#1fffffff")
    }
}

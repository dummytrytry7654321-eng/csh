import Quickshell
import QtQuick

Canvas {
  id: indicator

  property real value: 0.7
  property real thickness: 8
  property real gapDegrees: 8
  property color remainderColor: "#4d4d4d"
  property color progressColor: "#e8e8e8"

  // Angles in degrees. Defaults draw a full circle starting at the top,
  // matching the previous behaviour. Set startAngle:-225, sweepAngle:270
  // for caelestia's "gauge" style (open at the bottom).
  property real startAngle: -90
  property real sweepAngle: 360

  width: 80
  height: 80

  Behavior on value {
    NumberAnimation { duration: 200 }
  }

  onPaint: {
    const ctx = getContext("2d")
    ctx.reset()
    const cx = width / 2
    const cy = height / 2
    const r = width / 2 - thickness

    ctx.lineWidth = thickness
    ctx.lineCap = "round"
    const gap = gapDegrees * Math.PI / 180
    const start = startAngle * Math.PI / 180
    const sweep = sweepAngle * Math.PI / 180
    const end = start + Math.max(value, 0.001) * sweep

    // Progress segment
    ctx.beginPath()
    ctx.strokeStyle = progressColor
    ctx.arc(cx, cy, r,
      start + (sweepAngle >= 360 ? gap : 0),
      end - (sweepAngle >= 360 ? gap : 0),
    )
    ctx.stroke()

    // Remaining segment
    ctx.beginPath()
    ctx.strokeStyle = remainderColor
    ctx.arc(cx, cy, r,
      end + gap,
      start + sweep - (sweepAngle >= 360 ? gap : 0)
    )
    ctx.stroke()
  }
  onValueChanged: requestPaint()
  onStartAngleChanged: requestPaint()
  onSweepAngleChanged: requestPaint()
  onThicknessChanged: requestPaint()
}

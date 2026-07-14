import QtQuick
import QtQuick.Layouts
import M3Shapes
import qs.components

Rectangle {
  id: root

  required property string icon
  required property string label
  required property string subLabel
  required property color accent
  required property real usage
  required property real temperature
  property bool hasTemp: true

  color: "#161616"
  radius: 24

  implicitHeight: Math.max(ring.height, detailsCol.y + detailsCol.height - ring.y) + 24 * 2
  implicitWidth: 500

  CircProgress {
    id: ring
    anchors.left: parent.left
    anchors.top: parent.top
    anchors.margins: 20

    width: 72
    height: 72
    thickness: 6
    value: isNaN(root.usage) ? 0 : root.usage
    progressColor: root.accent
    remainderColor: "#3a3a3a"

    Icon {
      anchors.centerIn: parent
      icon: root.icon
      textSize: 20
      color: root.accent
    }
  }

  ColumnLayout {
    anchors.left: ring.right
    anchors.right: usageShape.left
    anchors.verticalCenter: ring.verticalCenter
    anchors.leftMargin: 16
    anchors.rightMargin: 12
    spacing: 2

    StyledText {
      text: root.label
      font.pointSize: 11
      color: root.accent
    }

    StyledText {
      Layout.fillWidth: true
      text: root.subLabel
      font.pointSize: 8
      font.bold: false
      color: "#909090"
      elide: Text.ElideRight
    }
  }

  ColumnLayout {
    id: detailsCol
    anchors.left: parent.left
    anchors.top: ring.bottom
    anchors.margins: 20
    anchors.topMargin: 14
    spacing: 6
    visible: root.hasTemp

    RowLayout {
      spacing: 6

      Icon {
        icon: "\uf2c9"
        textSize: 13
        color: root.temperature > 90 ? "#e05252" : root.accent
      }

      StyledText {
        text: Math.ceil(root.temperature) + "°C"
        font.pointSize: 9
        font.bold: false
      }
    }

    Rectangle {
      Layout.preferredWidth: 90
      Layout.preferredHeight: 4
      radius: 2
      color: "#3a3a3a"

      Rectangle {
        height: parent.height
        radius: 2
        color: root.accent
        width: parent.width * Math.max(0, Math.min(1, root.temperature / 100))
      }
    }
  }

  MaterialShape {
    id: usageShape
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.margins: 16

    implicitSize: 58
    color: "#262626"
    shape: {
      const u = isNaN(root.usage) ? 0 : root.usage
      if (u >= 0.8) return MaterialShape.SoftBurst
      if (u >= 0.4) return MaterialShape.Sunny
      return MaterialShape.Cookie4Sided
    }

    StyledText {
      anchors.bottom: parent.top
      anchors.horizontalCenter: parent.horizontalCenter
      text: "Usage"
      font.pointSize: 7
      font.bold: false
      color: "#909090"
    }

    StyledText {
      anchors.centerIn: parent
      text: isNaN(root.usage) ? "…" : Math.round(root.usage * 100) + "%"
      font.pointSize: 10
      color: root.accent
    }
  }
}

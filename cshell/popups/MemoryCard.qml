import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

Rectangle {
  id: root
  readonly property color accent: "#e8e8e8"

  color: "#161616"
  radius: 24

  implicitHeight: layout.implicitHeight + 20 * 2
  implicitWidth: Math.max(220, layout.implicitWidth + 40 * 2)

  ColumnLayout {
    id: layout
    anchors.centerIn: parent
    spacing: 4

    RowLayout {
      Layout.alignment: Qt.AlignHCenter
      spacing: 8

      Icon {
        icon: "󰍛"
        textSize: 15
        color: root.accent
      }

      StyledText {
        text: "Memory"
        font.pointSize: 11
      }
    }

    CircProgress {
      id: ring
      Layout.topMargin: 12
      Layout.alignment: Qt.AlignHCenter

      width: 110
      height: 110
      thickness: 8
      startAngle: -225
      sweepAngle: 270
      value: System.memoryUsage
      progressColor: root.accent
      remainderColor: "#3a3a3a"

      ColumnLayout {
        anchors.centerIn: parent
        spacing: 0

        StyledText {
          Layout.alignment: Qt.AlignHCenter
          text: Math.round(System.memoryUsage * 100) + "%"
          font.pointSize: 14
          color: root.accent
        }

        StyledText {
          Layout.alignment: Qt.AlignHCenter
          text: "Used"
          font.pointSize: 8
          font.bold: false
          color: "#909090"
        }
      }
    }

    StyledText {
      Layout.alignment: Qt.AlignHCenter
      Layout.topMargin: 4
      text: System.memUsedGB.toFixed(1) + " / " + System.memTotalGB.toFixed(1) + " GB"
      font.pointSize: 9
      font.bold: false
      color: "#c0c0c0"
    }
  }
}

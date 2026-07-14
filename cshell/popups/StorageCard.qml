import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

Rectangle {
  id: root
  readonly property color accent: "#e8e8e8"

  color: "#161616"
  radius: 24

  implicitHeight: row.implicitHeight + 32
  implicitWidth: row.implicitWidth + 64

  RowLayout {
    id: row
    anchors.centerIn: parent
    spacing: 16

    CircProgress {
      id: ring
      width: 90
      height: 90
      thickness: 8
      startAngle: -225
      sweepAngle: 270
      value: System.diskUsage
      progressColor: root.accent
      remainderColor: "#3a3a3a"

      ColumnLayout {
        anchors.centerIn: parent
        spacing: 0

        Icon {
          Layout.alignment: Qt.AlignHCenter
          icon: "\uf0a0"
          textSize: 15
          color: root.accent
        }

        StyledText {
          Layout.alignment: Qt.AlignHCenter
          text: Math.round(System.diskUsage * 100) + "%"
          font.pointSize: 13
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

    ColumnLayout {
      spacing: 2

      StyledText {
        text: "Storage"
        font.pointSize: 11
      }

      StyledText {
        text: System.diskTotalGB > 0
          ? System.diskUsedGB.toFixed(1) + " / " + System.diskTotalGB.toFixed(1) + " GB"
          : "No disks detected"
        font.pointSize: 9
        font.bold: false
        color: root.accent
      }
    }
  }
}

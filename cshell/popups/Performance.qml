import QtQuick
import QtQuick.Layouts
import qs.services
import qs.popups

Item {
  id: root
  anchors.fill: parent

  ColumnLayout {
    anchors.centerIn: parent
    width: 640
    spacing: 16

    HeroCard {
      Layout.fillWidth: true
      icon: "\uf2db"
      label: "CPU"
      subLabel: System.cpuModel
      usage: System.cpuUsage
      temperature: System.cpuTemp
      hasTemp: System.cpuTempAvailable
      accent: "#e8e8e8"
    }

    RowLayout {
      Layout.fillWidth: true
      spacing: 16

      StorageCard {
        Layout.fillWidth: true
      }

      MemoryCard {
        Layout.fillWidth: true
      }
    }
  }
}

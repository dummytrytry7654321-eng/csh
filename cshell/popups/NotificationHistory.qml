pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.popups

Item {
  id: root
  anchors.fill: parent
  anchors.margins: 16
  opacity: (parent.width >= 300 && parent.height >= 300) ? 1 : 0
  Behavior on opacity { NumberAnimation { duration: 200 } }

  Component.onCompleted: Notifs.markAllSeen()

  ColumnLayout {
    anchors.fill: parent
    spacing: 12

    RowLayout {
      Layout.fillWidth: true

      StyledText {
        text: "Notifications"
        font.pointSize: 12
      }

      Item { Layout.fillWidth: true }

      StyledText {
        text: "Clear all"
        font.pointSize: 9
        font.bold: false
        color: "#808080"

        MouseArea {
          anchors.fill: parent
          anchors.margins: -6
          cursorShape: Qt.PointingHandCursor
          onClicked: Notifs.clearAll()
        }
      }
    }

    ListView {
      id: list
      Layout.fillWidth: true
      Layout.fillHeight: true
      clip: true
      spacing: 8
      model: Notifs.list

      delegate: NotifToast {
        id: rowDelegate
        required property var modelData
        width: list.width
        notif: modelData
      }

      StyledText {
        anchors.centerIn: parent
        visible: list.count === 0
        text: "No notifications"
        color: "#555555"
        font.pointSize: 10
        font.bold: false
      }
    }
  }
}

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import qs.components
import qs.popups

// Self-sizing tray menu list. Reads PopupComm.trayMenuItem directly so it
// can be dropped in wherever it needs to render (currently: Tray.qml's own
// positioned flyout beside the icon).
Item {
  id: root
  implicitWidth: 220
  implicitHeight: col.implicitHeight + 24

  property var item: PopupComm.trayMenuItem

  QsMenuOpener {
    id: opener
    menu: (root.item && root.item.hasMenu) ? root.item.menu : null
  }

  ColumnLayout {
    id: col
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    anchors.margins: 12
    spacing: 10

    RowLayout {
      Layout.fillWidth: true
      spacing: 8

      Image {
        Layout.preferredWidth: 18
        Layout.preferredHeight: 18
        source: root.item ? root.item.icon : ""
      }

      StyledText {
        Layout.fillWidth: true
        elide: Text.ElideRight
        text: root.item ? (root.item.title || root.item.id || "App") : ""
        font.pointSize: 11
      }
    }

    Repeater {
      id: entryRepeater
      model: opener.children

      delegate: Item {
        id: entryDelegate
        required property QsMenuEntry modelData
        Layout.fillWidth: true
        implicitHeight: entryDelegate.modelData.isSeparator ? 9 : 32

        Rectangle {
          visible: entryDelegate.modelData.isSeparator
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          height: 1
          color: "#2a2a2a"
        }

        Rectangle {
          visible: !entryDelegate.modelData.isSeparator
          anchors.fill: parent
          radius: 10
          color: hoverArea.containsMouse ? "#242424" : "transparent"

          StyledText {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            text: entryDelegate.modelData.text
            font.pointSize: 9
            font.bold: false
            elide: Text.ElideRight
          }

          MouseArea {
            id: hoverArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
              entryDelegate.modelData.triggered()
              PopupComm.trayMenuItem = null
            }
          }
        }
      }
    }

    StyledText {
      Layout.fillWidth: true
      visible: entryRepeater.count === 0
      text: "No menu"
      color: "#555555"
      font.pointSize: 9
      font.bold: false
    }
  }
}

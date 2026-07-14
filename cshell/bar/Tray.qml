pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import qs.components
import qs.config
import qs.popups

Item {
  id: root
  property real mariginLR: 14
  width: parent.width - mariginLR
  implicitHeight: items.count > 0 ? layout.implicitHeight + width / 2 : 0
  visible: items.count > 0

  // Exposed so shell.qml can add this to the input mask - it renders
  // outside the tray pill's own bounds, next to whichever icon is clicked.
  property alias flyoutRegion: flyout

  Timer {
    id: closeTimer
    interval: 250
    onTriggered: PopupComm.trayMenuItem = null
  }

  Rectangle {
    anchors.fill: parent
    color: "#161616"
    radius: width / 2
  }

  ColumnLayout {
    anchors.centerIn: parent
    id: layout
    width: parent.width
    spacing: 12

    function resolveIcon(icon) {
      if (!icon) return ""
      if (icon.includes("?path=")) {
        const parts = icon.split("?path=")
        const name = parts[0]
        const path = parts[1]
        return Qt.resolvedUrl(path + "/" + name.slice(name.lastIndexOf("/") + 1))
      }
      if (icon.startsWith("file://") || icon.startsWith("image://") || icon.startsWith("/") || icon.startsWith("qrc:")) {
        return icon
      }
      // bare icon-theme name: ask Quickshell to resolve it, but request ""
      // instead of its default purple/black missing-icon square on failure
      return Quickshell.iconPath(icon, true)
    }

    Repeater {
      id: items
      model: SystemTray.items.values

      delegate: Item {
        id: trayDelegate
        required property SystemTrayItem modelData
        required property int index

        Layout.alignment: Qt.AlignHCenter
        implicitWidth: 22
        implicitHeight: 22

        Image {
          id: trayIcon
          anchors.fill: parent
          source: layout.resolveIcon(trayDelegate.modelData.icon)
          sourceSize: Qt.size(22, 22)
          smooth: true
          visible: source.toString().length > 0
        }

        Icon {
          anchors.fill: parent
          visible: trayIcon.source.toString().length === 0
          icon: "\uf2d0"
          textSize: 14
        }

        MouseArea {
          anchors.fill: parent
          hoverEnabled: true
          acceptedButtons: Qt.LeftButton | Qt.RightButton
          onClicked: mouse => {
            if (trayDelegate.modelData.hasMenu) {
              // clicking the same icon again closes it (toggle)
              if (PopupComm.trayMenuItem === trayDelegate.modelData) {
                PopupComm.trayMenuItem = null
              } else {
                closeTimer.stop()
                PopupComm.trayMenuItem = trayDelegate.modelData
                PopupComm.trayMenuY = trayDelegate.mapToItem(root, 0, 0).y
              }
            } else if (mouse.button === Qt.RightButton) {
              trayDelegate.modelData.secondaryActivate()
            } else {
              trayDelegate.modelData.activate()
            }
          }

          onEntered: closeTimer.stop()
          onExited: {
            if (PopupComm.trayMenuItem !== null)
              closeTimer.start()
          }
        }
      }
    }
  }

  Rectangle {
    id: flyout
    visible: PopupComm.trayMenuItem !== null
    anchors.left: parent.right
    anchors.leftMargin: 10
    y: Math.max(0, PopupComm.trayMenuY - 8)

    implicitWidth: menuContent.implicitWidth
    implicitHeight: menuContent.implicitHeight
    radius: 20
    color: "#161616"
    border.color: "#242424"
    border.width: 1

    HoverHandler {
      onHoveredChanged: {
        if (hovered) closeTimer.stop()
        else if (PopupComm.trayMenuItem !== null) closeTimer.start()
      }
    }

    TrayMenuContent {
      id: menuContent
      anchors.fill: parent
    }
  }
}

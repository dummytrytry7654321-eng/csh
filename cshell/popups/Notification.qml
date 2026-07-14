import Quickshell.Services.Notifications
import QtQuick
import qs.config
import qs.services
import qs.popups

TopRightPopup {
  id: root

  expandWidth: 360
  expandHeight: Math.min(520, list.contentHeight + 24)
  expand: Notifs.popups.length > 0

  ListView {
    id: list
    anchors.fill: parent
    anchors.margins: 12
    spacing: 8
    clip: true
    interactive: false
    model: Notifs.popups

    delegate: NotifToast {
      id: toastDelegate
      required property var modelData
      width: list.width
      notif: modelData
    }
  }
}

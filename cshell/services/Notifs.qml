pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

Singleton {
  id: root

  property list<NotifData> list: []
  readonly property list<NotifData> popups: list.filter(n => n.popup)
  readonly property int unreadCount: list.filter(n => !n.seen).length

  property bool loaded: false

  function markAllSeen() {
    for (const n of list) n.seen = true
  }

  function clearAll() {
    for (const n of list.slice()) n.close()
    list = []
  }

  function removeOne(n) {
    n.close()
    list = list.filter(x => x !== n)
  }

  onListChanged: {
    if (loaded) saveTimer.restart()
  }

  Timer {
    id: saveTimer
    interval: 800
    onTriggered: {
      storage.setText(JSON.stringify(root.list.filter(n => !n.closed).map(n => ({
        time: n.time,
        notificationId: n.notificationId,
        summary: n.summary,
        body: n.body,
        appIcon: n.appIcon,
        appName: n.appName,
        image: n.image,
        urgency: n.urgency,
        seen: n.seen
      }))))
    }
  }

  FileView {
    id: storage
    printErrors: false
    path: Quickshell.dataPath("notifs.json")

    onLoaded: {
      try {
        const data = JSON.parse(text())
        const arr = []
        for (const n of data) {
          arr.push(notifComp.createObject(root, {
            notificationId: n.notificationId ?? "",
            summary: n.summary ?? "",
            body: n.body ?? "",
            appIcon: n.appIcon ?? "",
            appName: n.appName ?? "",
            image: n.image ?? "",
            urgency: n.urgency ?? 1,
            seen: n.seen ?? true,
            time: n.time ? new Date(n.time) : new Date(),
            popup: false
          }))
        }
        arr.sort((a, b) => b.time - a.time)
        root.list = arr
      } catch (e) {}
      root.loaded = true
    }

    onLoadFailed: err => {
      root.loaded = true
      Qt.callLater(() => storage.setText("[]"))
    }
  }

  NotificationServer {
    id: server
    keepOnReload: false
    actionsSupported: true
    imageSupported: true

    onNotification: notification => {
      notification.tracked = true
      const comp = notifComp.createObject(root, {
        popup: true,
        seen: false,
        notification: notification
      })
      root.list = [comp, ...root.list]
    }
  }

  Component {
    id: notifComp
    NotifData { }
  }
}

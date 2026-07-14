pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Notifications

QtObject {
  id: notif

  property bool popup: false
  property bool closed: false
  property bool seen: false

  property date time: new Date()
  property string timeStr: "now"

  property Notification notification
  property string notificationId: ""
  property string summary: ""
  property string body: ""
  property string appIcon: ""
  property string appName: ""
  property string image: ""
  property real expireTimeout: 5000
  property int urgency: NotificationUrgency.Normal
  property var actions: []

  readonly property Timer timeStrTimer: Timer {
    running: !notif.closed
    repeat: true
    interval: 60000
    onTriggered: notif.updateTimeStr()
  }

  readonly property Timer timer: Timer {
    running: notif.popup
    interval: notif.expireTimeout > 0 ? notif.expireTimeout : 5000
    onTriggered: notif.popup = false
  }

  readonly property Connections conn: Connections {
    target: notif.notification

    function onClosed() {
      notif.popup = false
    }
  }

  function updateTimeStr() {
    const diff = Date.now() - time.getTime()
    const m = Math.floor(diff / 60000)
    if (m < 1) timeStr = "now"
    else if (m < 60) timeStr = m + "m"
    else if (m < 1440) timeStr = Math.floor(m / 60) + "h"
    else timeStr = Math.floor(m / 1440) + "d"
  }

  function close() {
    popup = false
    closed = true
    notification?.dismiss()
  }

  Component.onCompleted: {
    if (!notification) return
    notificationId = notification.id.toString()
    summary = notification.summary
    body = notification.body
    appIcon = notification.appIcon
    appName = notification.appName
    image = notification.image
    expireTimeout = notification.expireTimeout > 0 ? notification.expireTimeout : 5000
    urgency = notification.urgency
    actions = notification.actions.map(a => ({
      identifier: a.identifier,
      text: a.text,
      invoke: () => a.invoke()
    }))
  }
}

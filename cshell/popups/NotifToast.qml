pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs.components
import qs.services

Rectangle {
  id: root
  required property NotifData notif
  property bool showClose: true

  readonly property bool critical: notif.urgency === NotificationUrgency.Critical

  radius: 20
  color: critical ? "#3a1f1f" : "#161616"
  implicitHeight: contentCol.implicitHeight + 24

  HoverHandler {
    id: hover
    onHoveredChanged: {
      if (hovered) root.notif.timer.stop()
      else if (root.notif.popup) root.notif.timer.restart()
    }
  }

  ColumnLayout {
    id: contentCol
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    anchors.margins: 12
    spacing: 6

    RowLayout {
      Layout.fillWidth: true
      spacing: 10

      Rectangle {
        Layout.preferredWidth: 28
        Layout.preferredHeight: 28
        radius: 14
        color: root.critical ? "#5c2323" : "#2a2a2a"

        Image {
          anchors.centerIn: parent
          visible: root.notif.appIcon.length > 0
          width: 16
          height: 16
          source: root.notif.appIcon.length > 0 ? Quickshell.iconPath(root.notif.appIcon, true) : ""
        }

        Icon {
          anchors.centerIn: parent
          visible: root.notif.appIcon.length === 0
          icon: "\uf0f3"
          textSize: 13
          color: "#e8e8e8"
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 0

        StyledText {
          Layout.fillWidth: true
          elide: Text.ElideRight
          text: root.notif.summary
          font.pointSize: 10
        }

        StyledText {
          Layout.fillWidth: true
          elide: Text.ElideRight
          text: root.notif.appName
          font.pointSize: 8
          font.bold: false
          color: "#808080"
          visible: text.length > 0
        }
      }

      StyledText {
        text: root.notif.timeStr
        font.pointSize: 8
        font.bold: false
        color: "#808080"
      }

      Icon {
        visible: root.showClose
        icon: "\uf00d"
        textSize: 11
        color: "#808080"

        MouseArea {
          anchors.fill: parent
          anchors.margins: -6
          cursorShape: Qt.PointingHandCursor
          onClicked: Notifs.removeOne(root.notif)
        }
      }
    }

    StyledText {
      Layout.fillWidth: true
      text: root.notif.body
      font.pointSize: 9
      font.bold: false
      color: "#c0c0c0"
      wrapMode: Text.WordWrap
      maximumLineCount: 3
      elide: Text.ElideRight
      visible: text.length > 0
    }

    RowLayout {
      Layout.fillWidth: true
      Layout.topMargin: 2
      spacing: 8
      visible: root.notif.actions.length > 0

      Repeater {
        model: root.notif.actions

        Rectangle {
          required property var modelData
          Layout.preferredHeight: 26
          Layout.preferredWidth: actionText.implicitWidth + 20
          radius: 13
          color: "#2a2a2a"

          StyledText {
            id: actionText
            anchors.centerIn: parent
            text: parent.modelData.text
            font.pointSize: 8
            font.bold: false
          }

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.modelData.invoke()
          }
        }
      }
    }
  }
}

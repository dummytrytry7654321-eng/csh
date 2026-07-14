import QtQuick
import QtQuick.Layouts
import qs.config
import qs.components
import qs.popups
import qs.services

Item {
  id: root

  // Exposed so shell.qml can include the tray's positioned flyout menu in
  // its input mask - it renders outside the tray pill's own bounds.
  property alias trayFlyout: trayInstance.flyoutRegion

  anchors.left: parent.left
  anchors.top: parent.top
  anchors.bottom: parent.bottom
  implicitWidth: Tokens.barSize

  Icon {
    id: logo
    icon: ""
    anchors.top: parent.top
    anchors.topMargin: 10
    anchors.horizontalCenter: parent.horizontalCenter
    color: "#ffffff"

    MouseArea {
      anchors.fill: parent
      onClicked: PopupComm.toggleLauncher()
    }
  }

  Workspaces {
    id: workspaces
    anchors.top: logo.bottom
    anchors.topMargin: 10
    anchors.horizontalCenter: parent.horizontalCenter
  }

  Item {
    // anchors.fill: winTitleText
    anchors.top: workspaces.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.topMargin: 20

    implicitWidth: winTitleText.height
    implicitHeight: winTitleText.width

    StyledText {
      id: winTitleText
      anchors.centerIn: parent
      text: ""
      rotation: -90
      property string newTitle: Niri.winTitle
      onNewTitleChanged: {
        anim.restart()
      }

      SequentialAnimation {
        id: anim
        NumberAnimation {
          target: winTitleText
          property: "opacity"
          duration: 150
          to: 0
        }
        ScriptAction { 
          script: winTitleText.text = winTitleText.newTitle
        }
        NumberAnimation {
          target: winTitleText
          property: "opacity"
          duration: 300
          to: 1
        }
      }
    }
  }


  ColumnLayout {
    width: parent.width
    anchors.bottom: clipboard.top
    anchors.bottomMargin: 10
    spacing: 10

    Clock {
      Layout.alignment: Qt.AlignHCenter
    }

    Tray {
      id: trayInstance
      Layout.alignment: Qt.AlignHCenter
    }
  }

  Icon {
    id: clipboard
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: notifBell.top
    anchors.bottomMargin: 15

    icon: "\uf0ea"
    textSize: 15
    color: "#ffffff"

    MouseArea {
      anchors.fill: parent
      onClicked: {
        PopupComm.blComponent = clipboardHistory
        PopupComm.showBL(460, 520)
      }

      Component {
        id: clipboardHistory
        ClipboardHistory { }
      }
    }
  }

  Icon {
    id: notifBell
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: power.top
    anchors.bottomMargin: 15

    icon: "\uf0f3"
    textSize: 15
    color: "#ffffff"

    Rectangle {
      visible: Notifs.unreadCount > 0
      width: 13
      height: 13
      radius: 7
      color: "#e05252"
      anchors.top: parent.top
      anchors.right: parent.right
      anchors.topMargin: -4
      anchors.rightMargin: -4

      StyledText {
        anchors.centerIn: parent
        text: Notifs.unreadCount > 9 ? "9+" : Notifs.unreadCount
        font.pointSize: 6
        color: "#ffffff"
      }
    }

    MouseArea {
      anchors.fill: parent
      onClicked: {
        PopupComm.blComponent = notifHistory
        PopupComm.showBL(420, 520)
      }

      Component {
        id: notifHistory
        NotificationHistory { }
      }
    }
  }

  Icon {
    id: power
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 15

    icon: ""
    textSize: 15
    color: "#ffffff"

    MouseArea {
      anchors.fill: parent
      onClicked: {
        PopupComm.blComponent = powerbuttons
        PopupComm.showBL(520, 120)
      }

      Component {
        id: powerbuttons
        Item {
          anchors.fill: parent
          anchors.margins: 28
          opacity: parent.width >= 300 ? 1 : 0
          Behavior on opacity { NumberAnimation { duration: 250 } }

          RowLayout {
            spacing: 15
            anchors.centerIn: parent

            StyledText {
              text: "Bye\nBye"
              font.pointSize: 15
              Layout.margins: 10
            }

            Button {
              id: sleep
              icon: ""
              command: [ "systemctl", "suspend" ]
            }

            Button {
              id: hibernate
              icon: ""
              command: [ "systemctl", "hibernate"]
            }

            Button {
              id: restart
              icon: ""
              command: [ "systemctl", "reboot" ]
            }

            Button {
              id: power
              icon: ""
              color: "#0a0a0a"
              shapeColor: "#d9d9d9"
              command: [ "systemctl", "poweroff" ]
            }


            component Button : MaterialButton {
              Layout.alignment: Qt.AlignHCenter
              anchors.leftMargin: 14
              height: 80
              width: 80
            }
          }


        }
      }
    }
  }
}

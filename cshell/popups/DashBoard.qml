import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import M3Shapes
import qs.services
import qs.components

Item {
  id: dash

  anchors.fill: parent
  anchors.margins: 10
  opacity: parent.height >= 500 ? 1 : 0
  Behavior on opacity {
    NumberAnimation { duration: 250 }
  }

  // Rectangle {
  //   anchors.fill: parent
  //   color: "#262626"
  //   radius: 20
  // }

  Item {
    id: topBar
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: 80

    RowLayout {
      id: tabRow
      anchors.centerIn: parent
      spacing: 50

      component TabBtn: Item {
        id: btn
        required property int index
        required property string iconName
        required property string label

        implicitWidth: col.implicitWidth
        implicitHeight: col.implicitHeight

        ColumnLayout {
          id: col
          anchors.centerIn: parent
          spacing: 4

          Icon {
            Layout.alignment: Qt.AlignHCenter
            icon: btn.iconName
            textSize: 15
            color: PopupComm.dashboardTab === btn.index ? "#ffffff" : "#808080"
          }

          StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: btn.label
            font.pointSize: 9
            font.bold: false
            color: PopupComm.dashboardTab === btn.index ? "#ffffff" : "#808080"
          }
        }

        MouseArea {
          anchors.fill: parent
          anchors.margins: -8
          cursorShape: Qt.PointingHandCursor
          onClicked: PopupComm.dashboardTab = btn.index
        }
      }

      TabBtn {
        id: homeBtn
        index: 0
        iconName: "\uf015"
        label: "Home"
      }

      TabBtn {
        id: mediaBtn
        index: 1
        iconName: "\uf001"
        label: "Media"
      }

      TabBtn {
        id: perfBtn
        index: 2
        iconName: "\uf201"
        label: "Performance"
      }
    }

    Rectangle {
      height: 3
      radius: 1.5
      color: "#ffffff"
      y: tabRow.y + tabRow.height + 6
      width: [homeBtn, mediaBtn, perfBtn][PopupComm.dashboardTab].width
      x: tabRow.x + [homeBtn, mediaBtn, perfBtn][PopupComm.dashboardTab].x

      Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
      Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    }
  }

  MediaTab {
    anchors.top: topBar.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    visible: PopupComm.dashboardTab === 1
  }

  Performance {
    anchors.top: topBar.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    visible: PopupComm.dashboardTab === 2
  }

  Rectangle {
    visible: PopupComm.dashboardTab === 0
    anchors.left: parent.left
    anchors.right: sys.left
    anchors.bottom: clock.top
    anchors.top: topBar.bottom
    anchors.margins: 10
    anchors.leftMargin: 0
    anchors.topMargin: 0

    radius: 35
    color: "#161616"

    Calender {
      anchors.centerIn: parent
    }
  }

  Rectangle {
    id: sys
    visible: PopupComm.dashboardTab === 0
    anchors.bottom: clock.top
    anchors.top: topBar.bottom
    anchors.right: player.left
    anchors.margins: 10
    anchors.topMargin: 0

    radius: 20
    width: 240
    color: "#161616"

    MaterialShapeMask {
      id: profile
      implicitWidth: 200
      implicitHeight: 200
      anchors.top: parent.top
      anchors.topMargin: 40
      anchors.horizontalCenter: parent.horizontalCenter
      source: Quickshell.env("HOME") + "/.face"
      shape: Math.floor(Math.random() * 28)

      MouseArea {
        anchors.fill: parent
        onClicked: {
          parent.shape = Math.floor(Math.random() * 28)
        }
      }
    }

    StyledText {
      anchors.top: profile.bottom
      anchors.topMargin: 10
      anchors.horizontalCenter: parent.horizontalCenter
      id: user
      text: ""
      font.pointSize: 15

      Process {
        id: whoamiProc
        running: true
        command: [ "sh", "-c", "echo \"$USER@$(hostname)\"" ]
        stdout: StdioCollector {
          onStreamFinished: user.text = text.trim()
        }
      }
    }

    Item {
      anchors.top: user.bottom
      anchors.horizontalCenter: parent.horizontalCenter
      implicitWidth: uptext.implicitWidth + up.implicitWidth
      implicitHeight: uptext.implicitHeight + up.implicitHeight

      StyledText {
        id: uptext
        text: "up: "
        color: "#ffffff"
        font.pointSize: 11
      }

      StyledText {
        id: up
        anchors.left: uptext.right
        text: uptimeString
        font.pointSize: 11
        font.bold: true
        color: "#a0a0a0"
        property string uptimeString

        FileView {
          id: uptime_file
          path: "/proc/uptime"
          onLoaded: {
            const seconds = Math.floor(parseFloat(text().split(" ")[0]))
            up.uptimeString = formatUptime(seconds)
          }
          function formatUptime(seconds) {
            const hours = Math.floor((seconds % 86400) / 3600)
            const minutes = Math.floor((seconds % 3600) / 60)

            return `${hours} hours ${minutes} mins`
          }
        }
      }
    }
  }

  MusicPlayer {id: player; visible: PopupComm.dashboardTab === 0}

  Rectangle {
    visible: PopupComm.dashboardTab === 0
    anchors.left: clock.right
    anchors.right: player.left
    anchors.bottom: parent.bottom
    anchors.margins: 10
    anchors.bottomMargin: 0

    height: clock.height
    radius: 20
    color: "#161616"

    AnimatedImage {
      anchors.fill: parent
      anchors.margins: 10
      source: "../assets/bongocat.gif"
      fillMode: Image.PreserveAspectFit
      playing: System.get_player()?.isPlaying ?? false
    }
  }


  Rectangle {
    id: clock
    visible: PopupComm.dashboardTab === 0
    anchors.left: parent.left
    anchors.bottom: parent.bottom
    width: 350
    height: 100

    radius: 20
    color: "#101010"

    StyledText {
      // anchors.left: parent.left
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.top: parent.top
      anchors.margins: 10
      text: System.time
      font.pointSize: 22
    }
    StyledText {
      text: System.date
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottom: parent.bottom
      anchors.margins: 10
      font.pointSize: 15
      color: "#808080"
    }
  }
}

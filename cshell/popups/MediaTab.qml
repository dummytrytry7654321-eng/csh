import QtQuick
import QtQuick.Layouts
import M3Shapes
import qs.services
import qs.components

Item {
  id: root
  anchors.fill: parent

  readonly property var player: System.get_player()
  readonly property bool hasPlayer: player !== null && player !== undefined

  function lengthStr(len) {
    if (!len || len < 0) return "0:00"
    const mins = Math.floor(len / 60)
    const secs = Math.floor(len % 60).toString().padStart(2, "0")
    return mins + ":" + secs
  }

  // MPRIS position doesn't tick on its own - needs an explicit refresh, same as caelestia does
  Timer {
    running: root.hasPlayer && root.player.isPlaying
    interval: 1000
    repeat: true
    triggeredOnStart: true
    onTriggered: root.player.positionChanged()
  }

  // Nothing playing state
  ColumnLayout {
    anchors.centerIn: parent
    visible: !root.hasPlayer
    spacing: 10

    MaterialShape {
      Layout.alignment: Qt.AlignHCenter
      implicitSize: 70
      color: "#262626"
      shape: MaterialShape.ClamShell

      Icon {
        anchors.centerIn: parent
        icon: "\uf001"
        textSize: 26
      }
    }

    StyledText {
      Layout.alignment: Qt.AlignHCenter
      text: "Nothing playing"
      font.pointSize: 13
    }

    StyledText {
      Layout.alignment: Qt.AlignHCenter
      text: "Play something for it to show up here"
      font.pointSize: 9
      font.bold: false
      color: "#808080"
    }
  }

  // Now playing content
  RowLayout {
    anchors.fill: parent
    anchors.margins: 20
    spacing: 30
    visible: root.hasPlayer

    MaterialShapeMask {
      id: cover
      Layout.preferredWidth: 190
      Layout.preferredHeight: 190
      Layout.alignment: Qt.AlignVCenter
      shape: MaterialShape.Cookie9Sided
      source: root.hasPlayer ? (root.player.trackArtUrl || "") : ""
    }

    ColumnLayout {
      Layout.fillWidth: true
      Layout.fillHeight: true
      spacing: 4

      Item { Layout.fillHeight: true }

      StyledText {
        Layout.fillWidth: true
        text: root.hasPlayer ? (root.player.trackTitle || "Unknown title") : ""
        font.pointSize: 15
        elide: Text.ElideRight
      }

      StyledText {
        Layout.fillWidth: true
        text: root.hasPlayer ? (root.player.trackArtist || "Unknown artist") : ""
        font.pointSize: 11
        font.bold: false
        color: "#a0a0a0"
        elide: Text.ElideRight
      }

      StyledText {
        Layout.fillWidth: true
        Layout.bottomMargin: 10
        text: root.hasPlayer ? (root.player.trackAlbum || "") : ""
        font.pointSize: 9
        font.bold: false
        color: "#808080"
        elide: Text.ElideRight
        visible: text.length > 0
      }

      RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 14
        spacing: 10

        StyledText {
          text: root.lengthStr(root.hasPlayer ? root.player.position : 0)
          font.pointSize: 8
          font.bold: false
          color: "#808080"
        }

        Rectangle {
          id: seekTrack
          Layout.fillWidth: true
          height: 4
          radius: 2
          color: "#3a3a3a"

          Rectangle {
            height: parent.height
            radius: 2
            color: "#e8e8e8"
            width: parent.width * (root.hasPlayer && root.player.length > 0 ? root.player.position / root.player.length : 0)
          }

          MouseArea {
            anchors.fill: parent
            anchors.margins: -6
            enabled: root.hasPlayer && root.player.canSeek
            onClicked: mouse => {
              if (root.hasPlayer && root.player.canSeek)
                root.player.position = (mouse.x / width) * root.player.length
            }
          }
        }

        StyledText {
          text: root.lengthStr(root.hasPlayer ? root.player.length : 0)
          font.pointSize: 8
          font.bold: false
          color: "#808080"
        }
      }

      RowLayout {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: 18
        spacing: 16

        AltMaterialButton {
          id: prevBtn
          width: 46
          height: 46
          icon: "\uf048"
          baseShape: MaterialShape.Cookie4Sided
          bgColor: "#262626"

          MouseArea {
            anchors.fill: parent
            enabled: root.hasPlayer && root.player.canGoPrevious
            onClicked: {
              prevBtn.click(MaterialShape.Sunny)
              root.player.previous()
            }
          }
        }

        AltMaterialButton {
          id: playBtn
          width: 58
          height: 58
          icon: root.hasPlayer && root.player.isPlaying ? "\uf04c" : "\uf04b"
          baseShape: MaterialShape.Sunny
          bgColor: "#e8e8e8"
          iconColor: "#161616"

          MouseArea {
            anchors.fill: parent
            enabled: root.hasPlayer && root.player.canTogglePlaying
            onClicked: {
              playBtn.click(MaterialShape.Cookie4Sided)
              root.player.togglePlaying()
            }
          }
        }

        AltMaterialButton {
          id: nextBtn
          width: 46
          height: 46
          icon: "\uf051"
          baseShape: MaterialShape.Cookie4Sided
          bgColor: "#262626"

          MouseArea {
            anchors.fill: parent
            enabled: root.hasPlayer && root.player.canGoNext
            onClicked: {
              nextBtn.click(MaterialShape.Sunny)
              root.player.next()
            }
          }
        }
      }

      Item { Layout.fillHeight: true }
    }
  }

  Rectangle {
    visible: root.hasPlayer
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.margins: 20
    width: 110
    height: 70
    radius: 16
    color: "#161616"

    AnimatedImage {
      anchors.fill: parent
      anchors.margins: 8
      source: "../assets/bongocat.gif"
      fillMode: Image.PreserveAspectFit
      playing: root.hasPlayer && root.player.isPlaying
    }
  }
}

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.components
import qs.popups

Item {
  id: root
  anchors.fill: parent
  anchors.margins: 16
  opacity: (parent.width >= 300 && parent.height >= 300) ? 1 : 0
  Behavior on opacity { NumberAnimation { duration: 200 } }

  property var entries: []
  property var filteredEntries: {
    const q = search.text.trim().toLowerCase()
    if (q === "") return root.entries
    return root.entries.filter(e => e.preview.toLowerCase().includes(q))
  }

  function refresh() {
    listProc.running = true
  }

  Component.onCompleted: refresh()

  // list all clipboard entries
  Process {
    id: listProc
    command: [ "cliphist", "list" ]
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = text.split("\n").filter(l => l.length > 0)
        root.entries = lines.map(l => {
          const tab = l.indexOf("\t")
          return {
            raw: l,
            preview: tab >= 0 ? l.substring(tab + 1) : l
          }
        })
      }
    }
  }

  // copy an entry back to the clipboard
  Process {
    id: copyProc
    property string entryLine: ""
    command: [ "sh", "-c", "printf '%s' \"$1\" | cliphist decode | wl-copy", "_", entryLine ]
    onRunningChanged: {
      if (!running) PopupComm.hideBL()
    }
  }

  // delete a single entry
  Process {
    id: deleteProc
    property string entryLine: ""
    command: [ "sh", "-c", "printf '%s' \"$1\" | cliphist delete", "_", entryLine ]
    onRunningChanged: {
      if (!running) root.refresh()
    }
  }

  // wipe everything
  Process {
    id: wipeProc
    command: [ "cliphist", "wipe" ]
    onRunningChanged: {
      if (!running) root.refresh()
    }
  }

  function copyEntry(raw) {
    copyProc.entryLine = raw
    copyProc.running = true
  }

  function deleteEntry(raw) {
    deleteProc.entryLine = raw
    deleteProc.running = true
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: 12

    RowLayout {
      Layout.fillWidth: true

      StyledText {
        text: "Clipboard"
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
          onClicked: wipeProc.running = true
        }
      }
    }

    ListView {
      id: list
      Layout.fillWidth: true
      Layout.fillHeight: true
      clip: true
      spacing: 6
      model: root.filteredEntries

      delegate: Rectangle {
        id: delegateRoot
        required property var modelData
        required property int index
        width: list.width
        height: 46
        radius: 12
        color: hoverArea.containsMouse ? "#1c1c1c" : "transparent"

        MouseArea {
          id: hoverArea
          anchors.fill: parent
          hoverEnabled: true
          z: -1
          onClicked: root.copyEntry(delegateRoot.modelData.raw)
        }

        RowLayout {
          anchors.fill: parent
          anchors.leftMargin: 12
          anchors.rightMargin: 12
          spacing: 10

          StyledText {
            Layout.fillWidth: true
            elide: Text.ElideRight
            font.pointSize: 9
            font.bold: false
            text: delegateRoot.modelData.preview
          }

          StyledText {
            text: "\uf1f8"
            font.family: "Symbols Nerd Font"
            font.pointSize: 10
            color: "#808080"

            MouseArea {
              anchors.fill: parent
              anchors.margins: -6
              cursorShape: Qt.PointingHandCursor
              onClicked: root.deleteEntry(delegateRoot.modelData.raw)
            }
          }
        }
      }

      StyledText {
        anchors.centerIn: parent
        visible: list.count === 0
        text: "Clipboard is empty"
        color: "#555555"
        font.pointSize: 10
      }
    }

    Rectangle {
      Layout.fillWidth: true
      implicitHeight: 44
      radius: height / 2
      color: "#161616"
      border.color: "#2f2f2f"
      border.width: 1

      RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 10

        StyledText {
          text: "\uf002"
          font.family: "Symbols Nerd Font"
          font.pointSize: 11
          color: "#808080"
        }

        TextInput {
          id: search
          Layout.fillWidth: true
          color: "#e8e8e8"
          font.family: "JetBrainsMono NerdFont"
          font.pointSize: 10
          clip: true

          Keys.onEscapePressed: PopupComm.hideBL()

          StyledText {
            visible: search.text.length === 0
            text: "Search clipboard..."
            color: "#555555"
            font.pointSize: 10
            anchors.verticalCenter: parent.verticalCenter
          }
        }
      }
    }
  }
}

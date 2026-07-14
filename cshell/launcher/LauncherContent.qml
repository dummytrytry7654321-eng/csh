pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import qs.config
import qs.components
import qs.popups

Item {
  id: root
  anchors.fill: parent

  readonly property int itemHeight: 56

  property var filteredApps: {
    const q = query.text.trim().toLowerCase()
    const all = [...DesktopEntries.applications.values]
      .filter(a => a.name)
      .sort((a, b) => a.name.localeCompare(b.name))

    if (q === "") return all

    return all.filter(a => {
      const name = (a.name || "").toLowerCase()
      const comment = (a.comment || "").toLowerCase()
      const keywords = (a.keywords || []).join(" ").toLowerCase()
      return name.includes(q) || comment.includes(q) || keywords.includes(q)
    })
  }

  function launchSelected() {
    if (filteredApps.length === 0) return
    const idx = list.currentIndex >= 0 ? list.currentIndex : 0
    filteredApps[idx].execute()
    PopupComm.closeLauncher()
  }

  Component.onCompleted: {
    query.forceActiveFocus()
  }

  ColumnLayout {
    anchors.fill: parent
    anchors.margins: 22
    spacing: 16

    // results list (sits above the search pill, caelestia-style)
    ListView {
      id: list
      Layout.fillWidth: true
      Layout.fillHeight: true
      clip: true
      spacing: 6
      model: root.filteredApps
      currentIndex: 0

      highlightFollowsCurrentItem: true
      highlightMoveDuration: 120
      highlight: Rectangle {
        radius: 16
        color: "#1c1c1c"
      }

      delegate: Item {
        id: delegateRoot
        required property var modelData
        required property int index
        width: list.width
        height: root.itemHeight

        RowLayout {
          anchors.fill: parent
          anchors.leftMargin: 14
          anchors.rightMargin: 14
          spacing: 14

          IconImage {
            implicitSize: 30
            source: Quickshell.iconPath(delegateRoot.modelData.icon, true)
          }

          ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            StyledText {
              Layout.fillWidth: true
              elide: Text.ElideRight
              text: delegateRoot.modelData.name
              font.pointSize: 11
              color: list.currentIndex === delegateRoot.index ? "#ffffff" : "#e0e0e0"
            }

            StyledText {
              Layout.fillWidth: true
              elide: Text.ElideRight
              text: delegateRoot.modelData.comment || delegateRoot.modelData.genericName || ""
              font.pointSize: 9
              font.bold: false
              color: "#808080"
              visible: text.length > 0
            }
          }
        }

        MouseArea {
          anchors.fill: parent
          hoverEnabled: true
          onEntered: list.currentIndex = delegateRoot.index
          onClicked: {
            delegateRoot.modelData.execute()
            PopupComm.closeLauncher()
          }
        }
      }

      StyledText {
        anchors.centerIn: parent
        visible: list.count === 0
        text: "No results"
        color: "#555555"
        font.pointSize: 11
      }
    }

    // search pill (fixed at the bottom)
    Rectangle {
      Layout.fillWidth: true
      implicitHeight: 40
      radius: height / 2
      color: "#161616"
      border.color: "#2f2f2f"
      border.width: 1

      RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        spacing: 14

        StyledText {
          text: "\uf002"
          font.family: "Symbols Nerd Font"
          font.pointSize: 11
          color: "#808080"
        }

        TextInput {
          id: query
          Layout.fillWidth: true
          color: "#e8e8e8"
          font.family: "JetBrainsMono NerdFont"
          font.pointSize: 11
          clip: true
          focus: true

          Keys.onEscapePressed: PopupComm.closeLauncher()
          Keys.onReturnPressed: root.launchSelected()
          Keys.onEnterPressed: root.launchSelected()
          Keys.onDownPressed: list.incrementCurrentIndex()
          Keys.onUpPressed: list.decrementCurrentIndex()

          onTextChanged: list.currentIndex = 0

          StyledText {
            visible: query.text.length === 0
            text: "Search apps..."
            color: "#555555"
            font.pointSize: 11
            anchors.verticalCenter: parent.verticalCenter
          }
        }
      }
    }
  }
}

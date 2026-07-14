import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.config
import qs.popups
import qs.bar
import qs.launcher

ShellRoot {
  Exclusions { }
  Launcher { }

  // Persistent clipboard watcher: must run for the whole shell lifetime,
  // not just while the clipboard popup is open, or new copies never get recorded.
  Process {
    running: true
    command: [ "wl-paste", "--watch", "cliphist", "store" ]
  }

  // The launcher lives in its own dedicated PanelWindow (LauncherWindow.qml)
  // instead of the shared one below, so niri sees a freshly-mapped surface
  // each time it opens and actually grants it keyboard focus immediately -
  // same reason standalone launchers like fuzzel/rofi/wofi work with no
  // special config. Kept open a little past launcherShown:false so the
  // close animation can finish before the window is destroyed.
  property bool launcherWindowActive: false

  Connections {
    target: PopupComm
    function onLauncherShownChanged() {
      if (PopupComm.launcherShown) {
        closeDelay.stop()
        launcherWindowActive = true
      } else {
        closeDelay.start()
      }
    }
  }

  Timer {
    id: closeDelay
    interval: 240
    onTriggered: launcherWindowActive = false
  }

  Loader {
    active: launcherWindowActive
    sourceComponent: LauncherWindow { }
  }

  PanelWindow {
    id: root
    anchors {
      left: true
      bottom: true
      right: true
      top: true
    }
    color: "transparent"
    focusable: PopupComm.blExpand
    WlrLayershell.keyboardFocus: PopupComm.blExpand ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: Region {
      item: bar
      Region {
        item: topPopup
      }
      Region {
        item: blPopup
      }
      Region {
        item: trPopup
      }
      Region {
        item: bar.trayFlyout
      }
    }
    exclusionMode: ExclusionMode.Ignore

    Border {
      barSize: Tokens.barSize
      borderSize: Tokens.borderSize
    }

    Bar { id: bar }

    TopPopup {
      id: topPopup
      anchors.top: parent.top
      anchors.horizontalCenter: parent.horizontalCenter
    }

    RightPopup {}

    BotLeftPopup { id: blPopup }
    // TopRightPopup { id: trPopup }
    Notification { id: trPopup }
  }
}

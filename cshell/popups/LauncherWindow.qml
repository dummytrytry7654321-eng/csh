import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.popups
import qs.config

PanelWindow {
  id: launcherWin
  color: "transparent"

  anchors {
    left: true
    right: true
    top: true
    bottom: true
  }

  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "cshell-launcher"
  WlrLayershell.layer: WlrLayer.Overlay
  focusable: true
  // Constant, not reactive - this whole window only exists while the
  // launcher is meant to be open, so there's no "off" state to switch from.
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

  mask: Region {
    item: botPopup
  }

  // Starts collapsed on purpose, even though the window is only created
  // when the launcher should already be open - this guarantees at least
  // one rendered frame in the collapsed state before the spring animation
  // runs, so the grow-in animation still plays instead of popping in at
  // full size instantly.
  property bool shouldExpand: false

  Component.onCompleted: Qt.callLater(() => launcherWin.shouldExpand = true)

  // shouldExpand only ever gets set true by the timer above (once, on open).
  // Nothing was setting it back to false on close, so BotPopup stayed fully
  // expanded the whole time and just got destroyed abruptly instead of
  // collapsing. This makes it react immediately to the launcher closing.
  Connections {
    target: PopupComm
    function onLauncherShownChanged() {
      if (!PopupComm.launcherShown) {
        launcherWin.shouldExpand = false
      }
    }
  }

  BotPopup {
    id: botPopup
    expand: launcherWin.shouldExpand
  }
}

pragma Singleton
import Quickshell
import QtQuick

Singleton {
  property bool blExpand: false
  property real blExpandWidth: 0;
  property real blExpandHeight: 0;

  function showBL(w, h) {
    blExpandWidth = w
    blExpandHeight = h
    blExpand = true
  }

  function hideBL() {
    blComponent = null
    blExpandWidth = 0
    blExpandHeight = 0
    blExpand = false
  }

  property Component blComponent

  property bool rExpand: false

  // App launcher
  property bool launcherShown: false
  function toggleLauncher() { launcherShown = !launcherShown }
  function openLauncher() { launcherShown = true }
  function closeLauncher() { launcherShown = false }

  // Dashboard: persists which tab was last selected across
  // open/close, since the Dashboard content itself gets destroyed
  // and recreated (Loader active:expand) every time the popup closes.
  property int dashboardTab: 0

  // System tray: which item's menu to render (null = closed) and where
  // vertically to position it, next to the hovered/clicked icon.
  property var trayMenuItem: null
  property real trayMenuY: 0
}

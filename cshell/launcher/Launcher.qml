import Quickshell
import Quickshell.Io
import qs.popups

Scope {
  IpcHandler {
    target: "launcher"
    function toggle(): void { PopupComm.toggleLauncher() }
    function open(): void { PopupComm.openLauncher() }
    function close(): void { PopupComm.closeLauncher() }
  }
}

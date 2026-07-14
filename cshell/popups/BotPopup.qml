import QtQuick
import qs.config
import qs.popups
import qs.launcher

PopupBase {
  id: root
  topLeftRadius: 30
  topRightRadius: 30

  anchors.bottom: parent.bottom
  anchors.horizontalCenter: parent.horizontalCenter

  expandWidth: 640
  expandHeight: 460
  expand: PopupComm.launcherShown

  Corn {
    flip: true
    anchors.left: parent.right
  }
  Corn {
    anchors.right: parent.left
  }

  component Corn : Corners {
    flipH: true
    width: 60
    moveDuration: 0
    y: root.expand ? (parent.height - Tokens.borderSize - height) :
    (parent.height <= 40) ? parent.height : (parent.height - Tokens.borderSize - height)
  }

  Loader {
    active: root.expand
    anchors.fill: parent
    sourceComponent: Component {
      LauncherContent { }
    }
  }
}

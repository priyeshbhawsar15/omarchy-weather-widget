import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons as Commons

// Left column of the DP-4 widget grid, between the photo frame and System.
// The grid uses plain pixels so neighbouring widgets keep exact 16px gaps.
PanelWindow {
  id: hudWindow

  property var pluginService: null

  readonly property bool isPinned: pluginService ? pluginService.isPinned : false
  readonly property bool autohideEnabled: pluginService ? pluginService.autohideEnabled : false
  property bool isHovered: false
  readonly property bool isRevealed: !autohideEnabled || isHovered

  readonly property int cardWidth: 390
  readonly property int edgeRevealSize: 14
  readonly property int horizontalInset: 16
  readonly property int gridTop: 562

  Glass { id: g }

  anchors {
    top: true
    left: true
  }

  margins {
    top: gridTop
    left: 0
  }

  implicitWidth: cardWidth + horizontalInset
  implicitHeight: card.implicitHeight
  color: "transparent"

  WlrLayershell.namespace: "omarchy-weather-widget"
  StayClickable { id: stay }
  WlrLayershell.layer: isPinned ? WlrLayer.Overlay : stay.hopping ? WlrLayer.Background : WlrLayer.Bottom
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore

  mask: Region {
    x: 0
    y: 0
    width: hudWindow.isRevealed ? hudWindow.width : hudWindow.edgeRevealSize
    height: hudWindow.height
  }

  Timer {
    id: autoHideTimer
    interval: 700
    onTriggered: {
      if (hudWindow.autohideEnabled && !cardHoverArea.containsMouse && !edgeHoverArea.containsMouse) {
        hudWindow.isHovered = false
      }
    }
  }

  function requestShow() {
    autoHideTimer.stop()
    hudWindow.isHovered = true
  }

  function requestHide() {
    if (hudWindow.autohideEnabled) autoHideTimer.restart()
  }

  // Left-edge sensor while collapsed.
  MouseArea {
    id: edgeHoverArea
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.left: parent.left
    width: hudWindow.edgeRevealSize
    hoverEnabled: true
    acceptedButtons: Qt.NoButton
    z: 100
    onEntered: hudWindow.requestShow()
    onExited: hudWindow.requestHide()
  }

  Item {
    id: cardWrapper
    width: hudWindow.cardWidth
    height: card.implicitHeight
    anchors.top: parent.top
    x: hudWindow.isRevealed ? hudWindow.horizontalInset : (hudWindow.edgeRevealSize - hudWindow.cardWidth)

    Behavior on x {
      NumberAnimation { duration: g.duration(320); easing.type: Easing.OutCubic }
    }

    // A HoverHandler keeps the card open while the pointer is on its buttons.
    HoverHandler {
      id: cardHoverArea
      readonly property bool containsMouse: hovered
      onHoveredChanged: hovered ? hudWindow.requestShow() : hudWindow.requestHide()
    }

    WeatherCard {
      id: card
      anchors.fill: parent
      pluginService: hudWindow.pluginService
      weatherData: hudWindow.pluginService ? hudWindow.pluginService.weatherData : null
    }
  }

  // Grab handle against the left edge while collapsed.
  Rectangle {
    anchors.right: cardWrapper.right
    anchors.verticalCenter: cardWrapper.verticalCenter
    width: 6
    height: 80
    radius: 3
    color: g.accent
    opacity: hudWindow.isRevealed ? 0 : 0.85
    z: 90

    Behavior on opacity {
      NumberAnimation { duration: g.duration(200) }
    }
  }
}

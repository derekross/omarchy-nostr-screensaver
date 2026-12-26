import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// The screensaver: a full-screen overlay on every display, in the current
// theme's colors. Any key, click, scroll or mouse movement closes it. It runs
// as its own process, so nothing here can take the Omarchy shell down.
ShellRoot {
  id: root

  readonly property string home: Quickshell.env("HOME")
  // Seconds into the animation; NOSTR_SCREENSAVER_START skips ahead, for tests.
  readonly property real startAt: Number(Quickshell.env("NOSTR_SCREENSAVER_START")) || 0
  property real time: startAt
  property var palette: ({})

  function themeColor(name, fallback) {
    return palette[name] || fallback
  }

  FileView {
    path: root.home + "/.local/state/omarchy/current/theme/colors.toml"
    blockLoading: true
    printErrors: false
    onLoaded: {
      const found = {}
      for (const line of text().split("\n")) {
        const match = line.match(/^\s*(\w+)\s*=\s*"(#[0-9A-Fa-f]{6})"/)
        if (match) found[match[1]] = match[2]
      }
      root.palette = found
    }
  }

  // 30 frames a second is smooth for falling text and easy on the GPU.
  Timer {
    property real began: Date.now()
    interval: 33
    repeat: true
    running: true
    onTriggered: root.time = root.startAt + (Date.now() - began) / 1000
  }

  // The lock screen covers this, so don't keep drawing underneath it.
  Timer {
    interval: 5000
    repeat: true
    running: true
    onTriggered: if (!lockCheck.running) lockCheck.running = true
  }
  Process {
    id: lockCheck
    command: ["omarchy-shell", "lock", "isLocked"]
    stdout: StdioCollector {
      onStreamFinished: if (text.trim() === "true") Qt.quit()
    }
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: window
      required property var modelData

      screen: modelData
      anchors { top: true; bottom: true; left: true; right: true }
      exclusionMode: ExclusionMode.Ignore
      color: scene.background
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.namespace: "derekross.nostr-screensaver"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

      Scene {
        id: scene
        anchors.fill: parent
        time: root.time
        background: root.themeColor("background", "#09050f")
        accent: root.themeColor("accent", "#a03df0")
        bright: root.themeColor("bright_foreground", "#fbf5ff")
        spark: root.themeColor("orange", "#ffa53d")
      }

      Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: Qt.quit()
      }

      MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.AllButtons
        cursorShape: Qt.BlankCursor
        // The first position is just where the pointer already was.
        property real fromX: -1
        property real fromY: -1
        onPositionChanged: function(mouse) {
          if (fromX < 0) {
            fromX = mouse.x
            fromY = mouse.y
          } else if (Math.abs(mouse.x - fromX) + Math.abs(mouse.y - fromY) > 8) {
            Qt.quit()
          }
        }
        onPressed: Qt.quit()
        onWheel: Qt.quit()
      }
    }
  }
}

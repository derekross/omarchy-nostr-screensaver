import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Starts the screensaver when the session goes idle. Omarchy's own idle
// service keeps handling the lock; set idle.screensaver to 0 in shell.json so
// its screensaver doesn't start as well (see the README).
Item {
  id: root
  property var manifest: null
  property var shell: null

  // Seconds without input before the screensaver starts.
  readonly property int startAfter: 150

  readonly property string pluginDir: decodeURIComponent(Qt.resolvedUrl(".").toString().replace("file://", "")).replace(/\/$/, "")
  property int lockAfter: 300

  FileView {
    path: Quickshell.env("HOME") + "/.config/omarchy/shell.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      try {
        const idle = JSON.parse(text()).idle || {}
        root.lockAfter = idle.lock === undefined ? 300 : Math.max(0, Number(idle.lock) || 0)
      } catch (error) {
        // Half-written file: keep the last value, the next change reloads it.
      }
    }
  }

  IdleMonitor {
    enabled: true
    timeout: root.startAfter
    respectInhibitors: true
    onIsIdleChanged: if (isIdle && !saver.running) saver.running = true
  }

  Process {
    id: saver
    command: [root.pluginDir + "/bin/nostr-screensaver", "--idle"]
    onRunningChanged: {
      if (running && root.lockAfter > root.startAfter) {
        lockTimer.interval = (root.lockAfter - root.startAfter) * 1000
        lockTimer.restart()
      } else {
        lockTimer.stop()
      }
    }
  }

  // Opening a window can count as activity and restart Omarchy's countdown to
  // the lock. Any real input closes the screensaver, so if it's still up when
  // the lock is due, nobody is here: lock on time.
  Timer {
    id: lockTimer
    onTriggered: if (saver.running) Quickshell.execDetached(["omarchy-system-lock"])
  }
}

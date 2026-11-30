import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Item {
  id: root

  property var shell: null

  PersistentProperties {
    id: persisted
    reloadableId: "marcos-battery-warnings"
    property bool notified20: false
    property bool notified5: false
  }

  function checkBattery() {
    var device = UPower.displayDevice
    var discharging = !!(device && device.isPresent && UPower.onBattery && device.state === UPowerDeviceState.Discharging)
    var level = device && device.isPresent ? Math.round(Number(device.percentage || 0) * 100) : -1

    if (level < 0 || !discharging || level > 20) {
      persisted.notified20 = false
      persisted.notified5 = false
      return
    }

    if (level <= 5) {
      persisted.notified20 = true
      if (!persisted.notified5) {
        persisted.notified5 = true
        sendWarning(level)
      }
    } else if (level <= 10) {
      // omarchy.battery owns the 10% tier; mark 20% passed so small bounces don't re-fire it.
      persisted.notified20 = true
    } else if (!persisted.notified20) {
      persisted.notified20 = true
      sendWarning(level)
    }
  }

  function sendWarning(level) {
    if (warningProcess.running) return
    warningProcess.command = ["omarchy-battery-low", String(level)]
    warningProcess.running = true
  }

  Process { id: warningProcess }

  Timer {
    interval: 30000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.checkBattery()
  }

  Connections {
    target: UPower.displayDevice
    ignoreUnknownSignals: true
    function onPercentageChanged() { root.checkBattery() }
    function onStateChanged() { root.checkBattery() }
  }

  Connections {
    target: UPower
    function onOnBatteryChanged() { root.checkBattery() }
  }
}

pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Services.Notifications
import Quickshell.Services.Mpris
import QtQuick

Singleton {
  id: root
  // AUDIO
  property var sink: Pipewire.defaultAudioSink
  property real volume: sink?.audio?.volume ?? 0
  property bool muted: sink?.audio?.muted ?? false
  PwObjectTracker {
    objects: [root.sink]
  }

  // PLAYER
  function get_player() {
    if (Mpris.players.values.length < 1) {
      // console.log("no player")
      return null
    }
    for (let i = 0; Mpris.players.values.length; i++) {
      // console.log("player found")
      // console.log(JSON.stringify(Mpris.players.values[i]))
      return Mpris.players.values[i]
    }
  }

  // POWER PROFILE (kept: useful for perf/quiet modes on desktop too, no battery required)
  property bool isPowerSaver: PowerProfiles.profile === PowerProfile.PowerSaver
  property bool isBalanced: PowerProfiles.profile === PowerProfile.Balanced
  property bool isPerformance: PowerProfiles.profile === PowerProfile.Performance

  function set_power_profile(prof) {
    switch (prof) {
      case 1: PowerProfiles.profile = PowerProfile.PowerSaver
      break
      case 2: PowerProfiles.profile = PowerProfile.Balanced
      break
      case 3: PowerProfiles.profile = PowerProfile.Performance
      break
    }
  }

  // CLOCK
  SystemClock {
    id: clock
    precision: SystemClock.Seconds
  }
  property string time: Qt.formatDateTime(clock.date, "hh:mm AP")
  property string date: Qt.formatDateTime(clock.date, "dddd dd MMM")
  property string monthYear: Qt.formatDateTime(clock.date, "MMMM yyyy")

  // CPU
  property var previous: null
  property real cpuUsage: 0

  FileView {
    id: cpuReader
    path: "/proc/stat"
    onLoaded: {
      updateUsage(text())
    }
  }

  Timer {
    id: cpuTimer
    interval: 2000
    repeat: true
    running: true
    onTriggered: {
      cpuReader.reload()
    }
  }

  function parseStat(text) {
    const firstLine = text.split("\n")[0];
    const values = firstLine
      .trim()
      .split(/\s+/)
      .slice(1)
      .map(Number);
    const idle = values[3] + values[4];
    const nonIdle =
      values[0] +
      values[1] +
      values[2] +
      values[5] +
      values[6] +
      values[7];
    return {
      idle: idle,
      total: idle + nonIdle
    };
  }

  function updateUsage(text) {
    const current = parseStat(text);
    if (previous !== null) {
      const totalDiff = current.total - previous.total;
      const idleDiff = current.idle - previous.idle;
      cpuUsage = (totalDiff - idleDiff) / totalDiff;
    }
    previous = current;
  }

  // MEMORY
  property real memoryUsage: 0
  property real memUsedGB: 0
  property real memTotalGB: 0
  Process {
    id: memReader
    running: true
    command: [
      "awk",
      "/MemTotal:/ {total=$2} /MemAvailable:/ {avail=$2} END { printf \"%.4f %.3f %.3f\\n\", (total-avail)/total, (total-avail)/1024/1024, total/1024/1024 }",
      "/proc/meminfo"
    ]
    stdout: StdioCollector {
      onStreamFinished: {
        const parts = text.trim().split(/\s+/).map(Number)
        memoryUsage = parts[0]
        memUsedGB = parts[1]
        memTotalGB = parts[2]
      }
    }
  }

  Timer {
    id: memTimer
    interval: 300
    running: true
    repeat: true
    onTriggered: memReader.running = true
  }

  // CPU THREADS (static, read once)
  property int cpuThreads: 4
  Process {
    running: true
    command: [ "nproc" ]
    stdout: StdioCollector {
      onStreamFinished: {
        const n = parseInt(text.trim())
        if (!isNaN(n)) cpuThreads = n
      }
    }
  }

  // STORAGE (root filesystem)
  property real diskUsage: 0
  property real diskUsedGB: 0
  property real diskTotalGB: 0

  Process {
    id: diskReader
    command: [ "sh", "-c", "df -B1 / | awk 'NR==2 {print $3, $2}'" ]
    stdout: StdioCollector {
      onStreamFinished: {
        const parts = text.trim().split(/\s+/).map(Number)
        if (parts.length === 2 && parts[1] > 0) {
          diskUsedGB = parts[0] / (1024 ** 3)
          diskTotalGB = parts[1] / (1024 ** 3)
          diskUsage = parts[0] / parts[1]
        }
      }
    }
  }

  Timer {
    interval: 30000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: diskReader.running = true
  }

  // CPU MODEL NAME (static, read once)
  property string cpuModel: "CPU"
  Process {
    running: true
    command: [ "sh", "-c", "grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ *//'" ]
    stdout: StdioCollector {
      onStreamFinished: {
        const t = text.trim()
        if (t.length > 0) cpuModel = t
      }
    }
  }

  // CPU TEMPERATURE (via lm-sensors; works across AMD "Tctl"/"Tdie" and Intel "Package id 0"/"Core 0")
  property real cpuTemp: 0
  property bool cpuTempAvailable: false

  Process {
    id: tempReader
    command: [ "sensors" ]
    stdout: StdioCollector {
      onStreamFinished: {
        const match = text.match(/(?:Tctl|Tdie|Package id 0|Core 0)\s*:\s*\+?(-?\d+\.?\d*)/)
        if (match) {
          cpuTemp = parseFloat(match[1])
          cpuTempAvailable = true
        } else {
          cpuTempAvailable = false
        }
      }
    }
  }

  Timer {
    interval: 2000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: tempReader.running = true
  }

  function truncate(text, num) {
    if (!text) return text
    if (text.length <= num) return text;
    let truncated = text.slice(0, num);
    return truncated + "…"
  }

}

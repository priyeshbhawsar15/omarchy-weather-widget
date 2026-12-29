import QtQuick
import Quickshell
import Quickshell.Io
import "ScreenTarget.js" as ScreenTarget

Scope {
  id: root

  property var manifest: null
  property var shell: null

  readonly property string homeDir: Quickshell.env("HOME") || ""
  readonly property string helperBin: (manifest && manifest.__sourceDir)
    ? (manifest.__sourceDir + "/bin/weather-widget")
    : (homeDir + "/.config/omarchy/plugins/priyesh.weather-widget/bin/weather-widget")
  readonly property string stateFilePath: homeDir + "/.local/state/omarchy/weather-widget/state.json"
  readonly property string settingsFilePath: homeDir + "/.local/state/omarchy/weather-widget/settings.json"

  property var weatherData: null
  property string lastUpdatedText: ""
  property string targetScreen: ""
  property bool hudVisible: true
  property bool isPinned: false
  property bool autohideEnabled: false

  function loadSettings(jsonText) {
    if (!jsonText || jsonText.length === 0) return
    try {
      var s = JSON.parse(jsonText)
      if (s.isPinned !== undefined) root.isPinned = (s.isPinned === true)
      if (s.autohideEnabled !== undefined) root.autohideEnabled = (s.autohideEnabled === true)
    } catch (e) {}
  }

  function saveSettings() {
    saveSettingsProc.command = [
      "python3", "-c",
      "import json, os, sys; p = sys.argv[1]; os.makedirs(os.path.dirname(p), exist_ok=True); open(p, 'w').write(json.dumps({'isPinned': sys.argv[2] == '1', 'autohideEnabled': sys.argv[3] == '1'}))",
      root.settingsFilePath, root.isPinned ? "1" : "0", root.autohideEnabled ? "1" : "0"
    ]
    saveSettingsProc.running = true
  }

  function togglePin() {
    root.isPinned = !root.isPinned
    root.saveSettings()
  }

  function toggleAutohide() {
    root.autohideEnabled = !root.autohideEnabled
    root.saveSettings()
  }

  function formatTime(timestamp) {
    if (!timestamp) return ""
    var d = new Date(timestamp * 1000)
    var h = d.getHours()
    var m = d.getMinutes()
    var s = d.getSeconds()
    return (h < 10 ? "0" + h : h) + ":" + (m < 10 ? "0" + m : m) + ":" + (s < 10 ? "0" + s : s)
  }

  function handleState(jsonText) {
    if (!jsonText || jsonText.length === 0) return
    try {
      var data = JSON.parse(jsonText)
      root.weatherData = data
      if (data.lastUpdated) root.lastUpdatedText = formatTime(data.lastUpdated)
    } catch (e) {
      console.warn("weather-widget: parse error", e)
    }
  }

  function refresh() {
    if (fetchProc.running) fetchProc.running = false
    fetchProc.command = ["python3", root.helperBin, "refresh"]
    fetchProc.running = true
  }

  function toggle() {
    root.hudVisible = !root.hudVisible
  }

  FileView {
    id: stateWatcher
    path: root.stateFilePath
    printErrors: false
    watchChanges: true
    onLoaded: {
      root.handleState(stateWatcher.text())
    }
  }

  FileView {
    id: settingsWatcher
    path: root.settingsFilePath
    printErrors: false
    watchChanges: true
    onLoaded: root.loadSettings(settingsWatcher.text())
    onTextChanged: root.loadSettings(settingsWatcher.text())
  }

  FileView {
    id: configWatcher
    path: root.homeDir + "/.config/omarchy/weather-widget.json"
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      try {
        const config = JSON.parse(configWatcher.text())
        root.targetScreen = typeof config.targetScreen === "string" ? config.targetScreen : ""
      } catch (error) {
        console.warn("weather-widget: invalid screen configuration", error)
      }
    }
  }

  Process {
    id: saveSettingsProc
  }

  Process {
    id: fetchProc
    command: ["python3", root.helperBin, "refresh"]
    stdout: StdioCollector {
      id: fetchOut
      waitForEnd: true
      onStreamFinished: {
        root.handleState(fetchOut.text)
      }
    }
    onExited: function(exitCode, exitStatus) {
      if (exitCode === 0 && fetchOut.text.length > 0) {
        root.handleState(fetchOut.text)
      }
    }
  }

  Timer {
    id: autoRefreshTimer
    interval: 900000 // 15 minutes
    running: true
    repeat: true
    onTriggered: root.refresh()
  }

  Component.onCompleted: {
    if (settingsWatcher.loaded) {
      root.loadSettings(settingsWatcher.text())
    }
    if (stateWatcher.loaded) {
      root.handleState(stateWatcher.text())
    }
    root.refresh()
  }

  // Own windows by screen identity, so hotplug replaces closed surfaces.
  Variants {
    model: {
      const screens = Quickshell.screens || []
      const selected = ScreenTarget.chooseScreen(screens, root.targetScreen)
      return selected ? [selected] : []
    }
    HudOverlay {
      required property var modelData
      screen: modelData
      pluginService: root
      visible: root.hudVisible
    }
  }

  IpcHandler {
    target: "priyesh.weather-widget"

    function refresh(): void { root.refresh() }
    function toggle(): void { root.toggle() }
    function show(): void { root.hudVisible = true }
    function hide(): void { root.hudVisible = false }
    function togglePin(): void { root.togglePin() }
    function toggleAutohide(): void { root.toggleAutohide() }
  }
}

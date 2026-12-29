import QtQuick
import QtQuick.Layouts

// Glass weather card: where and what in the header, the temperature large
// beside its condition icon, and the next three readings as small tiles.
Rectangle {
  id: root

  property var pluginService: null
  property var weatherData: null

  Glass { id: g }

  readonly property bool isPinned: pluginService ? pluginService.isPinned : false
  readonly property bool autohideEnabled: pluginService ? pluginService.autohideEnabled : false
  readonly property bool hasReading: !!weatherData && weatherData.currentTemp !== null
    && weatherData.currentTemp !== undefined && weatherData.status !== "error"
  readonly property bool stale: hasReading && weatherData.stale === true
  readonly property string location: weatherData && weatherData.location ? String(weatherData.location) : "Weather"
  readonly property string condition: hasReading && weatherData.condition ? String(weatherData.condition) : ""
  readonly property var forecastList: hasReading && weatherData.forecast ? weatherData.forecast : []

  function glyph(icon) {
    if (icon === "sunny" || icon === "clear_day") return "󰖙"
    if (icon === "clear_night") return "󰖔"
    if (icon === "partly_cloudy_day") return "󰖕"
    if (icon === "snowy") return "󰼶"
    if (icon === "thunderstorm") return "󰖓"
    if (icon === "rainy") return "󰖗"
    if (icon === "foggy") return "󰖑"
    return "󰖐"
  }

  implicitWidth: 390
  implicitHeight: content.implicitHeight + 2 * g.pad
  radius: g.radius
  color: g.card
  border.width: 1
  border.color: g.cardBorder

  ColumnLayout {
    id: content
    x: g.pad; y: g.pad
    width: parent.width - 2 * g.pad
    spacing: 12

    RowLayout {
      Layout.fillWidth: true
      spacing: 8
      Rectangle {
        Layout.preferredWidth: 34; Layout.preferredHeight: 34
        radius: 17
        color: g.accentSoft
        Txt { anchors.centerIn: parent; text: root.hasReading ? root.glyph(root.weatherData.icon) : "󰖐"; font.pixelSize: 17; color: g.accent }
      }
      ColumnLayout {
        Layout.fillWidth: true
        spacing: 0
        Txt { Layout.fillWidth: true; text: root.location; font.pixelSize: g.title; font.weight: Font.Bold }
        Txt {
          Layout.fillWidth: true
          text: !root.weatherData ? "Reading…"
            : !root.hasReading ? "Weather unavailable"
            : root.condition + "  󰖎 " + root.weatherData.humidity + "%  󰖝 " + root.weatherData.windSpeed + " km/h" + (root.stale ? " · last known" : "")
          font.pixelSize: g.caption
          color: root.hasReading && !root.stale ? g.quiet : g.warning
        }
      }
      IconButton {
        icon: root.autohideEnabled ? "󰘖" : "󱊒"
        checked: root.autohideEnabled
        tip: "Auto-hide at the left edge"
        onClicked: if (root.pluginService) root.pluginService.toggleAutohide()
      }
      IconButton {
        icon: root.isPinned ? "󰐃" : "󰤱"
        checked: root.isPinned
        tip: "Pin above applications"
        onClicked: if (root.pluginService) root.pluginService.togglePin()
      }
    }

    RowLayout {
      Layout.fillWidth: true
      spacing: 12

      Txt {
        Layout.preferredWidth: 58
        Layout.alignment: Qt.AlignVCenter
        visible: root.hasReading
        horizontalAlignment: Text.AlignHCenter
        text: root.hasReading ? root.glyph(root.weatherData.icon) : ""
        font.pixelSize: 50
        color: g.accent
        elide: Text.ElideNone
      }

      ColumnLayout {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        spacing: 0
        Txt {
          text: root.hasReading ? Math.round(Number(root.weatherData.currentTemp)) + "°" : "—"
          font.pixelSize: g.big
          font.weight: Font.Bold
        }
      }

      // The next three readings, three hours apart.
      Repeater {
        model: root.forecastList
        Rectangle {
          required property var modelData
          Layout.preferredWidth: 54
          Layout.preferredHeight: 74
          radius: 14
          color: g.panel
          border.width: 1
          border.color: g.panelBorder
          Column {
            anchors.centerIn: parent
            spacing: 2
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.time ? String(modelData.time) : ""; font.pixelSize: g.caption; color: g.quiet }
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: root.glyph(modelData.icon); font.pixelSize: 18; color: g.accent }
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.temp !== undefined ? modelData.temp + "°" : "—"; font.pixelSize: g.small; font.weight: Font.DemiBold }
          }
        }
      }
    }
  }
}

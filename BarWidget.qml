import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ms007.omarchy-mouse-battery"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  // -1 until the kernel reports a level; the widget stays hidden until then.
  property int level: -1
  property bool charging: false
  property bool full: false
  property bool online: false
  readonly property bool low: level >= 0 && level <= 15 && !charging
  readonly property string statusText: strings.t(full ? "status.full" : charging ? "status.charging"
    : online ? "status.discharging" : "status.offline")
  property bool popupOpen: false

  function close() { popupOpen = false }

  function refresh() {
    if (!reader.running) reader.running = true
  }

  function apply(output) {
    var fields = String(output).trim().split("\n")
    var value = /^\d{1,3}$/.test(fields[0]) ? parseInt(fields[0], 10) : -1
    root.level = value <= 100 ? value : -1
    root.full = fields[1] === "Full"
    root.charging = root.full || fields[1] === "Charging"
    root.online = fields[2] === "1"
    if (root.level < 0) root.close()
  }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  // The number in hidpp_battery_N can change on reconnect, so look it up on every read.
  Process {
    id: reader
    command: ["sh", "-c", "for d in /sys/class/power_supply/hidpp_battery_*; do [ -r \"$d/capacity\" ] && cat \"$d/capacity\" \"$d/status\" \"$d/online\" && break; done"]
    stdout: StdioCollector { onStreamFinished: root.apply(text) }
  }

  Timer {
    interval: 60000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    active: root.low
    // Neither on the radio nor charging: the level is the last one reported.
    dimmed: !root.online && !root.charging
    text: root.level < 0 ? "" : "󰍽"
    onPressed: {
      root.refresh()
      root.popupOpen = !root.popupOpen
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Math.ceil(Math.max(levelLabel.implicitWidth, statusLabel.implicitWidth)) + popup.verticalContentInset)
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(4)

      Text {
        id: levelLabel
        textFormat: Text.PlainText
        text: strings.t("level").arg(Commons.I18n.formatNumber(root.level))
        color: root.low ? Commons.Color.urgent : Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }

      Text {
        id: statusLabel
        textFormat: Text.PlainText
        text: root.statusText
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.body
      }
    }
  }
}

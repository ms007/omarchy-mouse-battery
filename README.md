# Mouse battery widget

Omarchy bar widget that shows the battery level of a Logitech wireless mouse. Built for and tested with a PRO X 2 on a LIGHTSPEED receiver.

| Display | Meaning |
|---|---|
| Mouse icon | The mouse is connected by radio, charging or full |
| Urgent color | 15% or less and not charging |
| Dimmed | Not connected and not charging. The level is the last one reported |

The widget is hidden while the kernel reports no level. Click the icon to open a small popup with the level in percent and the charging status, in English or German. The click also reads the level again.

## Requirements

The kernel driver `hid_logitech_hidpp` has to report the mouse. This command prints a number if it does:

```sh
cat /sys/class/power_supply/hidpp_battery_*/capacity
```

With several Logitech devices, the widget shows the first one it finds.

## Install

```sh
omarchy plugin add https://github.com/ms007/omarchy-mouse-battery.git --enable
```

For development, link a clone instead:

```sh
ln -s ~/Projects/omarchy-mouse-battery ~/.config/omarchy/plugins/ms007.omarchy-mouse-battery
omarchy-shell shell rescanPlugins
omarchy bar put ms007.omarchy-mouse-battery --section right
```

The shell does not pick up changes in a linked clone on its own. Run `omarchy restart shell` after saving.

## How it works

`BarWidget.qml` reads `capacity`, `status` and `online` from `/sys/class/power_supply/hidpp_battery_*` every 60 seconds. It needs no root access and makes no network requests. The warning threshold is the `level <= 15` check in the same file.

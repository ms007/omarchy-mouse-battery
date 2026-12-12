# Mouse battery widget

Omarchy bar widget for the battery of a Logitech wireless mouse. Click the mouse icon to see the level and the charging status.

The icon turns red at 15% or less and gray when the mouse is neither connected nor charging. It is hidden while no level is reported.

## Install

```sh
omarchy plugin add https://github.com/ms007/omarchy-mouse-battery.git --enable
```

## Requirements

A Logitech mouse that the Linux kernel reports a battery level for. This command prints a number if yours works:

```sh
cat /sys/class/power_supply/hidpp_battery_*/capacity
```

Tested with a PRO X 2 on a LIGHTSPEED receiver.

## License

[MIT](LICENSE)

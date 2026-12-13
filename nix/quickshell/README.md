# Quickshell bar

Hyprland starts Quickshell at login. The full bar is on `DP-2` and the slim bar
is on `HDMI-A-1`. Both reserve 24 pixels.

Weather defaults to Toronto. To set a different location, put a city name or
`City,CountryCode` in `$XDG_CONFIG_HOME/eww/weather_city` (usually
`~/.config/eww/weather_city`). The bar shows air temperature, relative humidity,
and wind speed. Hover for the feels-like temperature and today's and tomorrow's
low, high, and peak hourly chance of precipitation. The widget checks every
10 minutes. Left-click to fetch immediately. Right-click for the
[Open-Meteo data source and licence](https://open-meteo.com/en/licence).

Either mouse button opens a tray item's menu. Hover or click to open a submenu.
Use Up and Down to select, Right to enter a submenu, Enter to activate, Left to
go back, and Escape to close. Left-click activates tray apps that have no menu.

To switch back to Eww for the current session, run:

```sh
qs kill --path "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell"
eww daemon
eww open-many bar0 bar1
```

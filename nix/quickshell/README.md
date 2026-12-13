# Quickshell bar

Hyprland starts Quickshell at login. The full bar is on `DP-2` and the slim bar
is on `HDMI-A-1`. Both reserve 24 pixels.

Either mouse button opens a tray item's menu. Hover or click to open a submenu.
Use Up and Down to select, Right to enter a submenu, Enter to activate, Left to
go back, and Escape to close. Left-click activates tray apps that have no menu.

To switch back to Eww for the current session, run:

```sh
qs kill --path "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell"
eww daemon
eww open-many bar0 bar1
```


## TODOS

### critical

- [x] clipmenu broken
- [x] scrolling slow
- [x] what are these mouse binding?

    ```
    bindm = $mainMod, mouse:272, movewindow
    bindm = $mainMod, mouse:273, resizewindow
    ```

- [x] `grim -g "$(slurp)"` not saving copy to clipboard
- [x] opening workspaces on different monitors by simply focusing on it first
- [x] neovim copilot can't accept suggestions?


### enhancements

- [ ] eww laggy af reacting to workspace changes
- [ ] more descriptive workspace names?
- [x] tweak program binds
- [ ] tweak layout settings

## Screenshots

Super+Shift+S opens Flameshot's editor on the monitor beneath the cursor,
without a monitor picker, with clipboard output. Home Manager installs
`flameshot-cursor`: it reads `hyprctl -j cursorpos` and finds the containing
screen using Qt's logical geometries and screen ordering, not Hyprland monitor
IDs. The Hyprland startup/shutdown hooks manage NixOS's graphical-session
target, which the desktop portal requires for capture.

After rebuilding, run `hyprctl reload`. Check the selected Qt index and output
name without capturing anything:

```bash
flameshot-cursor --print-screen
```

Move the cursor to each monitor and press Super+Shift+S: the region editor
should open directly on that monitor. Escape cancels without copying anything.
The helper's source and test live in `nix/hosts/main/`. Its build runs
`flameshot-cursor.test.sh` using Qt's headless platform
and fake commands; it checks screen ordering, boundaries, negative coordinates,
fractional scaling, and failure handling without real captures.

Regression check (captures and discards the image, without changing the clipboard):

```bash
timeout 10s env QT_QPA_PLATFORM=wayland flameshot full --raw > /dev/null
```

Flameshot v14 can bypass its monitor picker with
`env QT_QPA_PLATFORM=wayland flameshot screen --number <index> --edit --clipboard`.
Despite the CLI help, omitting `--number` does not select the cursor's monitor:
the [v14 CLI implementation](https://github.com/flameshot-org/flameshot/blob/v14.0.0/src/main.cpp#L527-L549)
only preselects an explicit index. On Wayland, `captureActiveMonitor` is rejected;
an explicit index bypasses the picker in the
[screen grabber](https://github.com/flameshot-org/flameshot/blob/v14.0.0/src/utils/screengrabber.cpp#L144-L256).

## Automatic suspend

Click the sleep / coffee icon in either Eww bar to toggle the 30-minute
idle suspend and its 29-minute warning. Yellow coffee means disabled; blue
sleep means enabled. Hover for details. Both bars
refresh their state every second. Manual suspend and display sleep/resume
hooks are unaffected.

The override lives in `$XDG_RUNTIME_DIR`, so it resets when that runtime
directory is cleared (normally on final logout, always on reboot).
The toggle gates timeout actions; it does not restart hypridle's timers.

After changing this config, run `eww reload` and restart hypridle:
`pkill -x hypridle; nohup hypridle > "$XDG_RUNTIME_DIR/hypridle.log" 2>&1 &`.

Regression check: `bash hypr/idle-suspend.test.sh` (no real suspend calls).

# [FocusME](https://github.com/dixflat/FocusME/)
Helper script to focus open Linux/X window apps or launch another instance if window is already active or not found. 
You can forget the hordes of orphaned terminals or myriads of app windows.

It works by querying the open window classes for a string, then:

- If found it activates/focuses it.
- If not found it will launch the specified command.
- If the window is found and it's active it will launch a new one.

## Installation / required packages
1. Install xdotool (apt install xdotool / apk add xdotool)
2. Copy focusme to /usr/local/bin or somewhere inside your PATH
3. chmod ug+x /usr/local/bin/focusme
4. Setup shortcuts in your favorite window manager

Note: X11 only. xdotool cannot see native Wayland windows (XWayland apps still work).

## Usage, examples
```
focusme [-n|--next] [-a|--all] [-w|--workspace] <windowname> <command_to_launch>

windowname - text part of the window class
command_to_launch - the command to launch if window not found or already active

Options:
-a, --all        include minimized/hidden windows in the search
-n, --next       if a matching window is active, activate the next matching window instead of launching a new instance
-w, --workspace  only search windows on the current workspace
-h, --help       show this help

Omit command_to_launch for focus-only mode: focus an existing window or do nothing.

focusme terminal xfce4-terminal
focusme firefox "firefox -P MAIN"

```

## In action
![FocusME in action](https://raw.githubusercontent.com/dixflat/focusME/main/focusme_example.gif)

# OmniWM

macOS tiling with Dwindle, Niri, and the default OmniShell style in Rosé Pine. Run from the repo root:

```sh
make omniwm # Link configs, build Karabiner, activate; also included in make macos-setup
```

## Setup

- Grant Accessibility and Input Monitoring; Screen Recording enables previews.
- Setup enables **Displays have separate Spaces**. Log out/in after changing it;
  prefer one native macOS Space per display.
- Leave OmniWM's **Start at Login** off: `~/Library/LaunchAgents/com.dotfiles.omniwm.plist`
  handles startup and enables Karabiner's OmniWM shortcuts.
- `com.dotfiles.window-focus.plist` records focus events for Hyper + O + A, bypassing
  OmniWM's previous-window history. It includes floating windows.
- Changing Reduce Motion may require an admin password. Reopen apps to apply the
  8-point system window corners; custom app chrome may ignore them.
- Gestures are disabled. If enabled, avoid conflicting finger counts/axes and
  disable matching macOS gestures.

Setup applies `wallpapers/min-apple.jpg` to all displays. Original preferences and
wallpapers remain backed up at `~/.local/state/dotfiles/window-manager/preferences.json`
for manual recovery; repeat runs and failures preserve that backup. SketchyVim's
mode hook is a no-op.

## Shortcuts

| Shortcut                            | Action                                                              |
| ----------------------------------- | ------------------------------------------------------------------- |
| Alt + H/J/K/L                       | Focus left/down/up/right                                            |
| Alt + Shift + H/J/K/L               | Swap whole tiles/containers                                         |
| Alt + 1–9 / 0                       | Workspace 1–9 / 10; add Shift to move window and follow             |
| Alt + A                             | Previous active workspace                                           |
| Alt + Enter / Tab                   | Toggle floating / switch floating–tiled focus                       |
| Alt + F                             | Tile fullscreen or float maximize/restore; add Shift for native fullscreen         |
| Alt + /; Alt + .                    | Toggle Dwindle split / toggle Dwindle–Niri                          |
| Alt + − / =                         | Shrink/grow Dwindle window or Niri column (Niri: 5% steps)          |
| Alt + Shift + B                     | Balance sizes                                                       |
| Ctrl + Alt + Shift + H/J/K/L        | Move workspace to adjacent display                                  |
| Alt + Space                         | Window/app/file/command palette                                     |
| Ctrl + Alt + M                      | App menus at cursor                                                 |
| Alt + Shift + ; / S                 | Ghostty / screenshot selection to clipboard                         |
| Title-bar / edge drag               | Native move / resize; Option + edge drag resizes from center |
| Option + Command + Z / Shift + Z    | Undo / redo layout changes |
| Alt + Shift + O; Alt + grave accent | Overview / Quake terminal (currently disabled)                      |

Caps Lock Hyper layers stay in [Karabiner](../karabiner/README.md). `wps` picks windows
with fzf. [dotfiles-window](../macos/window) handles app/emulator reuse and layout-aware
resizing; IPC failures abort those actions. App launchers use native activation when
OmniWM isn't running; native resize bindings stay unassigned.

## Behavior overrides

| Action                    | Native behavior replaced                                                                                                                                                                              | Dotfiles behavior                                                                                                                                                                      |
| ------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Hyper + O + A             | The old binding sent macOS Command+Tab, which switches apps and lets macOS choose the window. OmniWM's `focus previous` instead selects the previous tiled window, including windows of the same app. | Selects the last observed window of a different app across workspaces and displays; includes floating windows and skips closed windows.                                                |
| Hyper app launchers       | `open -a` activates an app; macOS chooses its window.                                                                                                                                                 | Reuses the app's focused window, reading its remembered macOS focus when several windows exist, then navigates to its workspace/display. Launches the app if no managed window exists. |
| Android emulator launcher | Starting the emulator directly can create another instance.                                                                                                                                           | Navigates to an existing managed emulator window; otherwise starts the first configured AVD.                                                                                           |
| Alt + − / =               | OmniWM exposes separate Dwindle and Niri resize commands.                                                                                                                                             | Chooses the command for the current layout: Dwindle grow/shrink or a five-percent Niri column-width change.                                                                            |
| Desktop setup/login       | Preferences, wallpaper, and login startup are configured manually.                                                                                                                                    | Backs up preferences/wallpaper, applies this setup, and installs the OmniWM and focus-history login agents.                                                                            |

For example, after focusing Ghostty on 3, Chrome on 9, then Chrome on 10,
Hyper + O + A skips Chrome on 9 and returns to Ghostty. Pressing it again returns
to Chrome on 10.

[window](../macos/window) dispatches shortcuts;
[window-history.py](../macos/window-history.py) records focus events and selects the
previous app; [window-manager.py](../macos/window-manager.py) handles setup.
The history tracker bypasses OmniWM's built-in history, but still depends on its
focus events and navigation. It cannot recover focus changes OmniWM never reports.
The earlier 3↔9 failure was not conclusively isolated from stale Karabiner bindings.
App focus lookup requires Accessibility access from Karabiner's execution context;
lookup/IPC failures abort rather than select an arbitrary window.
The `test-window*` scripts only validate these helpers and do not run at login.
Tiling, workspace navigation, floating, and fullscreen remain handled by OmniWM.

## Layout and displays

Workspaces 1–10 start on Main. Move one to an external display before tiling there.
Number shortcuts are global; transfers reset to Home Monitor on restart/config reapply.
Tab joining/extraction is available through the palette.

Niri fits up to two visible containers, with 49% default column width and a 3%
Peripheral Vision peek. Strip ends stay on screen; widths survive unstacking and
workspace display moves. There is no automatic centering or looping. Width presets
are ⅓, 49%, ⅔ and full; keyboard resizing uses 5% steps. App minimum sizes still apply.
Unified palette search and reopened-app window restoration are enabled.

Focus follows the mouse. In Niri, only fully visible tiled windows receive hover
focus, and hovering at screen edges does not navigate columns. Clicks, keyboard
navigation, Dwindle, and floating windows are unaffected by this restriction.

New Finder and Free Download Manager floats open centered at 875×600 points,
clamped to their display's working area, through `floating.luau`. Placement runs
only when a window opens; manual moves and resizes remain yours. Preview and LuLu
keep their own sizes. OmniWM refuses frame changes to attached sheets; app minimum
sizes can still prevent the requested size. Other automatically floating apps and
manually toggled floats keep OmniWM's behavior.

## Config and checks

`~/.config/omniwm` links here: UI edits and upgrades change tracked settings, so review
Git diffs. Keep runtime/clipboard state outside Git. Luau settings reload on save; check
Settings → Troubleshooting for configuration issues.
Hidden Bar needs macOS 27+. Focus borders are enabled at 2 points in Rosé Pine Iris
(`#C4A7E7`), with full opacity. Overview and Quake remain disabled.
Borders draw above windows to avoid shadow dimming; Webex may react by opening its
floating meeting window.

OmniWM 0.9.5 uses IPC protocol 25; keep `omniwmctl` updated alongside the app.
Edit `settings.luau` for window management and `shell/shell.luau` for the Rosé Pine
bar. The obsolete `settings.toml` has been removed; Git retains its history.
Generated type definitions and managed `shell/default/` stay ignored in Git.
Package backups (`.backups/`) and installation staging (`.install-*`) are ignored too.
Keep customizations in profile overrides or `shell/widgets/`.

The shell bar uses the `floating` window level so the revealed native menu bar can
take clicks at overlapping placement. Hyper + S + B remains available for moving
the shell bar below it.

Hyper + S + B switches between overlapping and below the native menu bar through
`dotfiles-window toggle-bar-position`. It edits the literal returned by
`shell/bar-position.luau`, which the default profile requires. Space reserved for
the bar and tiled window sizes may change. The toggle snapshots visible workspaces
and restores the original focused window after 0.9's bar reflow, avoiding a jump
to workspace 10 on the other display. Profiles using the toggle must use this
same placement module.

```sh
python3 macos/test-window-manager.py
lua omniwm/test-floating.lua
python3 macos/test-window-history.py
bash macos/test-window.sh
python3 macos/window-manager.py --dry-run
bash macos-setup.sh --dry-run
omniwmctl ping
omniwmctl query workspaces --json
```

Manually check focus, motion, splits/swaps, fullscreen restore, workspace transfers,
emulator reuse, bar placement, display reconnects, and login startup.

[Configuration](https://omniwm.app/config/configuration/) ·
[Compatibility](https://omniwm.app/help/known-limitations/) ·
[v0.9.5 source](https://github.com/OmniNull/OmniWM/tree/v0.9.5)

## Native popouts

Wi-Fi and Bluetooth left-clicks open Apple's panels. Wi-Fi right-click opens
OmniShell's network list for joining networks (requires Location access).
Notifications toggles native Notification Center using Fn+N. The new built-in
`notifications center` action failed the live check here on 0.9.0, so this workaround
remains. No notification database or Full Disk Access is needed for the bell.
Other popouts stay unchanged; native panels remain positioned by macOS.

`init.luau` exports the three native-menu commands to the shell and palette. They run
`~/.local/bin/dotfiles-native-menu` without activating an application. `make omniwm`
installs the helper; `make native-menu` rebuilds it separately using Xcode command-line
tools. Only OmniWM's normal Accessibility grant is needed; there is no helper-app
permission, URL registration, provider trust or System Events Automation grant.
Unchanged setup runs reuse the binary. The previous `Dotfiles Native Menu.app`
and its Accessibility entry can be removed after upgrading.

Notification Center follows the display containing the keyboard-focused window,
which can differ from the display where the bell was clicked. Focus a window on
the desired display before clicking the bell. Empty external displays remain a
limitation: the tested native actions and invisible focus anchors did not reliably
target them. The helper does not move the pointer or change app focus.

The center window title truncates with an ellipsis at rest and scrolls only while
hovered. Its tooltip keeps the full title.

The helper accepts only Wi-Fi, Bluetooth and notification actions. Its last submitted action/error
is at `~/.local/state/dotfiles/native-menu/last-result.json`; success means the AX
request was submitted. Notifications uses the macOS toggle; Wi-Fi and Bluetooth press their native icons.

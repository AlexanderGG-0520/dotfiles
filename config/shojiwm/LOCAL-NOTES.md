# ShojiWM local configuration

The config uses the installed `/usr/lib/shojiwm/packages/shoji_wm` package.
After copying this configuration to another machine, install ShojiWM and run
`npm install` in this directory to recreate the ignored `node_modules` link.
The shell binary is built separately in `~/.config/shoji-bar-4`.

New workspaces start tiled. The upstream layout is a horizontally scrolling
strip, with 12 logical pixel gaps and margins. Resizable non-transient windows
are tiled; transient and non-resizable windows float. Existing workspaces may
retain their previous mode across a hot reload; use Super+S to toggle it.

- Super+Return / Super+T: Ghostty; Super+D / Super+A: launcher.
- Super+E: Dolphin; Super+Q: close; Super+F: fullscreen.
- Super+H/L or Super+Left/Right: focus adjacent tiles.
- Super+mouse wheel up/down: focus the previous/next tile (discrete steps).
- Super+Ctrl+C: animate the focused tile toward the center of its viewport;
  strip boundaries can prevent exact centering. The pointer must be on its monitor.
- Super+Shift+H/L or Super+Shift+Left/Right: reorder tiles.
- Super+1..9: activate a workspace on the monitor under the pointer.
- Super+Shift+1..9: move the focused window to that workspace and follow it.
- Super+Ctrl+Up/Down: change workspace; Super+Shift+Up/Down: move
  the focused window to an adjacent workspace and follow it.
- Super+V: clipboard; Super+Ctrl+L: lock; Super+N: quick settings.
- Print: save all outputs; Super+Print: select and save a region.
- Ctrl+Print: copy all outputs as PNG; Ctrl+Shift+Print: select and copy.
- Super+P: select a region and open it in Swappy.

The stock manager currently exposes horizontal tile operations only. Individual
floating toggles, vertical focus/reorder, keyboard resize and explicit
monitor moves are not provided by these bindings. Super+drag and Super+right
drag use the existing mouse move/resize bindings. Avoid relying on unsupported
operations without implementing and testing them first.

The bar reads pictures from `~/Pictures/wallpapers`; choose one under Quick
Settings → Style and color. It saves settings under
`~/.local/state/shoji-bar-4/settings.json`. This file is runtime state and its
atomic replacement prevents managing the file itself as a stable symlink; it
is intentionally left in place. The existing shell source checkout and release
binary remain in `~/.config/shoji-bar-4`.

The screenshot helper is `scripts/screenshot` in this configuration. It needs
grim, slurp, swappy, wl-clipboard and optionally notify-send. Captures are saved
to `~/Pictures/Screenshots`; Escape cancels region selection. The bar's settings
are deliberately runtime state, not a symlink: the bar saves them by renaming a
new file over settings.json. Back up that state separately when migrating.

Reload deliberately with `shoji_wm --reload` (or Super+Shift+R). Output changes
may affect the display layout. For recovery, from a TTY or SSH session, first
move the symlink aside, restore the dated `~/.config/shojiwm.backup-*` directory
to `~/.config/shojiwm`, then reload deliberately. A verified copy of the
original also exists under `.migration-backup/` in this repository.

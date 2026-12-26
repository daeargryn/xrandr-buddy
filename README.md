# xrandr-buddy (`mon` & `mon-gui`)

Port-independent X11/i3 display manager (CLI + GTK 4 GUI) built on `xrandr` and EDID detection.

## Features
- **Port-independent**: detects internal (`eDP*`/`LVDS*`) and external displays dynamically via `xrandr --props` + EDID vendor/model decoding.
- **Laptop-only default**: `mon laptop` enables your laptop panel as primary and turns off all external outputs.
- **Interactive CLI wizard**: run `mon` for step-by-step configuration with a 15-second auto-revert safety check.
- **GTK 4 visual GUI**: run `mon gui` (or `mon-gui`) for a draggable, edge-snapping canvas, per-monitor controls, profile management, and 15-second auto-revert dialog.
- **EDID auto-matching**: `mon auto` applies the saved profile matching your currently connected monitor.

## Install
```bash
./install.sh
```

Uninstall:
```bash
./install.sh --uninstall
```

## Usage
```bash
mon              # Interactive CLI setup wizard
mon gui          # Launch GTK 4 visual GUI (mon-gui)
mon laptop       # Laptop screen only
mon status       # List connected displays & EDID info
mon auto         # Auto-apply profile matching connected monitor's EDID
mon <profile>    # Apply a saved profile (e.g. mon dell, mon samsung)
mon profiles     # List saved profiles (~/.config/mon/profiles.json)
```

## i3 Startup Integration
Add to `~/.config/i3/config`:
```
exec --no-startup-id ~/.local/bin/mon laptop
```

# Roblox Rapper Tycoon

This folder is the local source project. The Roblox experience and its published place remain in Roblox Creator Hub.

## Connect to Roblox Studio

1. Open Start Place `94522988971929` (Universe `10787510723`) in Roblox Studio.
2. The Rojo 7.7.1 CLI is installed at `%LOCALAPPDATA%/Programs/Rojo/rojo.exe`.
3. The Rojo server runs from this directory on `localhost:34872`; if it is stopped, run `rojo serve default.project.json` in a new terminal.
4. Open the Rojo plugin in Studio and select Connect. The plugin should be version 7.x.

Rojo currently manages scripts in `src/shared`, `src/server`, and `src/client`. Other objects in the place are preserved during sync. `servePlaceIds` limits syncing to Start Place `94522988971929`.

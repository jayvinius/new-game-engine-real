# Minimal Odin + Sokol + Luau

This project is a stripped-down desktop/web template.

What it does:
- builds on desktop and web
- runs `assets/main.luau` at startup
- uses a minimal fullscreen shader pass
- clears the screen with a color controlled by Luau

## Build

Requirements:
- Odin
- `git`
- `cmake`
- Emscripten for web builds

Desktop:
- `./build_desktop.sh`
- `build_desktop.bat`

Web:
- `./build_web.sh`
- `build_web.bat`

The Luau static libraries are fetched and built automatically into `source/luau/lib`.

Web output is written to `build/web`.
Desktop output is written to `build/desktop`.

## Script

`assets/main.luau` runs during startup.

Available functions:
- `jay.log(message)`
- `jay.is_web()`
- `jay.set_clear_color(r, g, b, a)`

The script can also return:

```lua
return {
    clear_color = {0.12, 0.14, 0.18, 1.0},
}
```

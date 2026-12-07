# Presets, Theming & Asset Pipeline Reference

## Built-In Genre Presets (`addons/game_shell/presets/`)

| Preset ID | Aesthetic | Default Transition | Primary Font (+ AR/JA Fallback) |
| :--- | :--- | :--- | :--- |
| `&"storybook"` | Warm parchment ink & enchanted woodland | `&"page_curl"` | `Fraunces` + `Nunito` |
| `&"horror"` | Distressed slate, VHS scanlines & analog dread | `&"horror_static"` | `CaveatBrush` + `SpecialElite` |
| `&"fantasy"` | Obsidian & gilded runic stone + embers | `&"arcane_wipe"` | `Lora` (Title & Body) |
| `&"action"` | Tactical carbon HUD & neon amber/crimson sparks | `&"diagonal_slash"` | `Teko` + `Rajdhani` |
| `&"casual"` | Glossy sky-island candy pills & pastel bokeh | `&"bubble_iris"` | `Fredoka` + `Nunito` |

## Hot-Swapping Presets at Runtime

```gdscript
GameShell.apply_preset(&"fantasy") # Applies Theme, Palette, Shader, BGM crossfade & UI SFX bank
```

## Authoring a New `MenuPreset`

1. Create `res://addons/game_shell/presets/<new_id>/` with `assets/` and `audio/` subdirectories.
2. Generate a **textless `16:9` backdrop** at `assets/bg_<new_id>.png` and optional atmospheric `backdrop_<new_id>.gdshader`.
3. Generate or drop 10 zero-latency WAV SFX (`hover`, `click`, `back`, `toggle_on`, `toggle_off`, `slider_tick`, `tab_switch`, `pause_open`, `pause_close`, `error`) plus `bgm_<new_id>.wav` into `audio/`.
4. Pair primary fonts with `NotoSansArabic.ttf` and `NotoSansJP.otf` in `FontVariation.fallbacks` so all 4 locales render cleanly.
5. Add the spec to `tools/build_presets.gd` and run:

```powershell
& "f:\Godot\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path "f:\Godot\Projects\MenuManager" --import
& "f:\Godot\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path "f:\Godot\Projects\MenuManager" --script "res://tools/build_presets.gd"
```

6. Register the resulting `<new_id>_preset.tres` inside `addons/game_shell/resources/default_menu_config.tres`.

## Upgrading UI Visuals (Top-Down Root-Linked Procedure)

Never jump directly to isolated widget prompts or asset generation when upgrading a theme. Activate `../ui-upgrade/SKILL.md` and follow `../ui-upgrade/references/ui-upgrade-procedure.md`:

- **Gate 1A (Whole-Screen Prompts First)**: Define one shared `Theme Root Style Anchor` and at least one complete whole-screen prompt for every screen (`S01`–`S09`), then **wait for user confirmation**.
- **Gate 1B (Whole-Screen Reference Mockups Second)**: Generate full-screen mockups (`S01`–`S09`), verify cross-screen visual consistency, then **wait for user visual confirmation**.
- **Gate 2 (Shared-Root Element Prompts Third)**: Decompose the approved screens via the Screen-to-Root Matrix into deduplicated theme-root element prompts (`R01`–`R29`) linked to `addons/game_shell/presets/<id>/`, then **wait for user confirmation** before generating/cutting out sprites and rebuilding `<id>_theme.tres` via `tools/build_presets.gd`.

## Upgrading Presets with Google Flow & Google Flow Music

The addon includes `storyboard.md` at the project root for authoring motion stingers and audio without changing any menu GDScript:

- **Chroma-Keyed Scene Transition Stingers (`flow.google.com`)**: Generate a `16:9` closed reference plate (`ref_transition_<id>.png`), animate it opening to flat `#FF00FF` magenta or `#00FF00` green in `Video -> Frames` (`Omni 1.2 Flash`), encode `transition_<id>_out.ogv`, reversed `transition_<id>_in.ogv`, and `transition_<id>_hold.png` into `addons/game_shell/presets/<id>/assets/`, and rebuild `<id>_preset.tres` via `tools/build_presets.gd`.
- **Optional Animated Backdrops**: Static `bg_<id>.png` + `backdrop_<id>.gdshader` is the default zero-seam backdrop architecture, while `MenuPreset.background_video` (`.ogv`) and `MenuPreset.background_frames` (`SpriteFrames`) remain supported by `MenuBackground`.
- **Studio Music & Foley (`flowmusic.google`)**: Export `.wav`/`.ogg` tracks, trim seamless loop crossfades and `0ms` leading silence on UI transients, drop them into `addons/game_shell/presets/<id>/audio/`, and rebuild `<id>_preset.tres` via `tools/build_presets.gd`.


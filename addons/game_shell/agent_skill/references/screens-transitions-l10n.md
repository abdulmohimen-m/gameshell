# Screens, Transitions & Localization Reference

## Managed Screens (`addons/game_shell/screens/`)

| Screen | Scene Path | Purpose |
| :--- | :--- | :--- |
| `SplashScreen` | `res://addons/game_shell/screens/splash_screen.tscn` | Boot logo sequence with skip input handing off to `MainMenu`. |
| `MainMenu` | `res://addons/game_shell/screens/main_menu.tscn` | Continue, New Game, Load, UI Showcase, Settings, Quit + live theme/language switchers. |
| `SettingsMenu` | `res://addons/game_shell/screens/settings_menu.tscn` | Tabbed modal (Audio, Display & Theme, Controls & Mobile, Language). |
| `SaveSlotsMenu` | `res://addons/game_shell/screens/save_slots_menu.tscn` | Slot browser supporting `"SAVE"` and `"LOAD"` modes with thumbnails and notes. |
| `PauseMenu` | `res://addons/game_shell/screens/pause_menu.tscn` | `PROCESS_MODE_ALWAYS` pause modal with `pause_blur.gdshader` backdrop. |
| `LoadingScreen` | `res://addons/game_shell/screens/loading_screen.tscn` | Threaded loader displaying localized tips + horizontal & `CircularProgressBar`. |
| `TransitionOverlay` | `res://addons/game_shell/screens/transition_overlay.tscn` | High-priority overlay (`layer = 120`) driving chroma-keyed `.ogv` video stingers with shader fallback. |

## Scene Transitions (Chroma-Keyed Video Stingers + Shader Fallback)

Pass a transition ID to `GameShell.change_scene(path, transition_id)` or set `MenuPreset.default_transition`:

- `&"fade"` — Clean universal fade (used automatically when `reduce_motion` is enabled)
- `&"page_curl"` — Turning fairytale parchment page stinger + diagonal page-curl shader fallback (*Storybook*)
- `&"horror_static"` — Creeping ink tendrils & VHS tape stinger + analog glitch shader fallback (*Horror*)
- `&"arcane_wipe"` — Celestial astrolabe & runic iris stinger + diamond iris shader fallback (*Fantasy*)
- `&"diagonal_slash"` — `45°` cyber-visor armor slam stinger + angled shutter shader fallback (*Action*)
- `&"bubble_iris"` — Bouncy 4-corner cloud blanket stinger + circular iris shader fallback (*Casual*)

When `MenuPreset.transition_video_in` and `transition_video_out` are assigned (and `transition_id != &"fade"` in non-headless mode), `TransitionOverlay` plays the full-color `.ogv` stingers keyed in real time via `transition_video_chroma.gdshader` (`transition_chroma_color` = `#FF00FF` or `#00FF00`) and bridges the scene swap seamlessly with `transition_hold_texture`. Otherwise, it falls back to the procedural `.gdshader` (`progress` `0.0 -> 1.0`).

## Localization & RTL Mirroring

- Translations live in `addons/game_shell/localization/translations.csv` (`keys,en,ar,es,ja`).
- Add new keys as CSV rows and call `GameShell.set_language("ar")` to test automatic `LAYOUT_DIRECTION_RTL` mirroring on all registered menu roots.
- Any custom root `Control` added by a host game gets automatic theme + RTL updates by calling:

```gdscript
GameShell.register_managed_root(self)
```

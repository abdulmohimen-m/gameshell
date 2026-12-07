# GameShell — Modular UI, Theme, Save & Mobile Shell for Godot 4

**GameShell** (`res://addons/game_shell/`) is a production-ready, decoupled outer-loop framework for **Godot 4.7+** supporting Desktop (Mouse/Keyboard), Gamepad, and Mobile (`16:9` Landscape & `9:16` Portrait + Virtual Joysticks) out of the box—complete with hot-swappable genre presets, shader transitions, atomic save slots with live thumbnails, localization with automatic Arabic RTL mirroring, and built-in **AI Agent Skills**.

> **📖 Step-by-Step Manual User Guide (With Screenshots):**
> - **Online Docs:** [https://abdulmohimen-m.github.io/gameshell/](https://abdulmohimen-m.github.io/gameshell/)
> - **Offline Guide:** Double-click `USER_GUIDE.html` (or click **Project → Tools → GameShell: Open User Guide** inside Godot)

---

## Lite vs. Pro Edition Comparison

| Feature | GameShell Lite (Free / MIT) | GameShell Pro (Commercial) |
| :--- | :---: | :---: |
| **Core `GameShell` Autoload & 7 Decoupled Services** | Yes | Yes |
| **All 9 Screens & Components** (Splash, Main, Settings, Saves, Pause, Loading, Transitions, Touch HUD, UI Showcase) | Yes | Yes |
| **Desktop + Gamepad + `16:9` / `9:16` Mobile Reflow & Virtual Joysticks** | Yes | Yes |
| **Save Slots with Live Viewport Thumbnails (`SaveProvider`)** | Yes | Yes |
| **Multi-Language (`en`, `ar`, `es`, `ja`) + Automatic Arabic RTL Mirroring** | Yes | Yes |
| **Zero-Code Inspector Checkboxes + Offline & Web Step-by-Step User Guide (`USER_GUIDE.html`)** | Yes | Yes |
| **`godot-game-shell` AI Agent Integration Skill** (`Tools -> GameShell: Sync AI Agent Skill`) | Yes | Yes |
| **Production Genre Presets** (UI Sprites + Icons + Backdrop Shaders + BGM + 10-Event UI SFX) | **1 Preset** (*Casual*) | **All 5 Presets** (*Storybook, Horror, Fantasy, Action, Casual*) |
| **Custom Scene Transition Shaders** | 2 (*Fade, Bubble Iris*) | **All 6** (*Page Curl, Horror Static, Arcane Wipe, Diagonal Slash, Bubble Iris, Fade*) |
| **`ui-upgrade` 3-Gate AI Theme Generation Skill & Prompt Blueprints** | — | **Included** |
| **Automated Preset Builder & Python Asset Cutout Pipeline (`tools/`)** | — | **Included** |
| **License** | MIT (`LICENSE_LITE.md`) | Standard Commercial (`LICENSE_PRO.md`) |

---

## Quick Start (Under 2 Minutes)

1. Copy `addons/game_shell/` into your project's `res://addons/` folder.
2. Enable **GameShell** in **Project → Project Settings → Plugins** (registers the `/root/GameShell` autoload, audio buses `Music` / `UI_SFX` / `SFX`, and `mm_pause` input action automatically).
3. *(Optional)* Set your main scene to `res://addons/game_shell/screens/splash_screen.tscn` (or `main_menu.tscn`) and set `first_gameplay_scene` in `res://addons/game_shell/resources/default_menu_config.tres`.
4. *(Optional — AI Coding Agents)* Click **Project → Tools → GameShell: Sync AI Agent Skill** to install `.agents/skills/godot-game-shell` into your workspace for Antigravity, Cursor, or Claude Code.

### Hooking Up Your Gameplay Scene

```gdscript
extends Node2D

func _ready() -> void:
	GameShell.set_pause_enabled(true)
	GameShell.register_game_state_handlers(_collect_save_data, _apply_save_data)

func _exit_tree() -> void:
	GameShell.unregister_game_state_handlers()
	GameShell.set_pause_enabled(false)

func _collect_save_data() -> Dictionary:
	return {"score": score, "health": health, "pos": [position.x, position.y]}

func _apply_save_data(data: Dictionary) -> void:
	score = int(data.get("score", 0))
	health = float(data.get("health", 100.0))
```

### Hot-Swapping Genre Presets & Orientation at Runtime

```gdscript
GameShell.apply_preset(&"horror")               # &"storybook", &"horror", &"fantasy", &"action", &"casual"
GameShell.set_language("ar")                    # Automatic RTL mirroring across all menus & popups
GameShell.set_screen_orientation("portrait")    # Reflows 1920x1080 <-> 720x1280 live
```

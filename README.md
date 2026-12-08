# GameShell — Modular UI, Theme, Save & Mobile Shell for Godot 4

<p align="center">
  <img src="https://abdulmohimen-m.github.io/gameshell/promo/gif_01_five_genres_hotswap.gif" alt="GameShell — 5 Hot-Swappable Genre UI Themes & Shader Transitions for Godot 4" width="100%">
</p>

<p align="center">
  <a href="https://abdulmohimen-m.github.io/gameshell/"><strong>📖 13-Chapter Illustrated User Guide</strong></a> &nbsp;•&nbsp;
  <a href="https://abdulmohimen-m.itch.io/gameshell"><strong>🎮 Play Live Browser Demo &amp; Get GameShell Pro (itch.io)</strong></a> &nbsp;•&nbsp;
  <strong>Engine: Godot 4.4 – 4.7+ (Pure GDScript)</strong> &nbsp;•&nbsp;
  <strong>Lite License: MIT</strong>
</p>

**GameShell** (`res://addons/game_shell/`) is a production-ready, decoupled outer-loop UI framework for **Godot 4.4 – 4.7+** supporting Desktop (Mouse/Keyboard), Gamepad, and Mobile (`16:9` Landscape & `9:16` Portrait + Dual Virtual Joysticks) out of the box—complete with hot-swappable genre presets, shader transitions, atomic save slots with live viewport screenshot thumbnails, localization with automatic Arabic RTL mirroring, and built-in **AI Coding Agent Skills**.

> **📖 Beginner-Friendly Visual User Guide (With 20 Annotated Screenshots & 1-Click "Copy for AI" Advisor):**
> - **Online Manual:** [https://abdulmohimen-m.github.io/gameshell/](https://abdulmohimen-m.github.io/gameshell/) (also accessible in Godot via **Project → Tools → GameShell: Open User Guide**)
> - **AI Manual Feed:** Click **`🤖 Copy Full Manual for AI`** at the top of the guide (or use [`llms-full.txt`](https://abdulmohimen-m.github.io/gameshell/llms-full.txt)) to turn free ChatGPT, Claude, Gemini, or NotebookLM into a zero-hallucination Godot setup tutor.

---

## Mobile `9:16` Portrait Reflow & Automatic Arabic RTL Mirroring

<p align="center">
  <img src="https://abdulmohimen-m.github.io/gameshell/promo/gif_02_mobile_portrait_arabic_rtl.gif" alt="GameShell Automatic Arabic RTL Mirroring & 9:16 Mobile Portrait Reflow" width="100%">
</p>

---

## Lite (Free MIT) vs. Pro Edition Comparison

| Feature | GameShell Lite (Free / MIT) | GameShell Pro ($19.99 Commercial) |
| :--- | :---: | :---: |
| **Core `GameShell` Autoload & 7 Decoupled Services** | ✅ | ✅ |
| **All 9 Screens & Components** (Splash, Main, Settings, Saves, Pause, Loading, Transitions, Touch HUD, UI Showcase) | ✅ | ✅ |
| **Desktop + Gamepad + `16:9` / `9:16` Mobile Reflow & Virtual Joysticks** | ✅ | ✅ |
| **Save Slots with Live `320×180` Viewport Thumbnails (`SaveProvider`)** | ✅ | ✅ |
| **Multi-Language (`en`, `ar`, `es`, `ja`) + Automatic Arabic RTL Mirroring** | ✅ | ✅ |
| **Zero-Code Inspector Nodes/Checkboxes + [13-Chapter Visual User Guide](https://abdulmohimen-m.github.io/gameshell/) (w/ 1-Click *Copy for AI* Advisor)** | ✅ | ✅ |
| **`godot-game-shell` IDE Agent Skill** (`Tools -> GameShell: Sync AI Agent Skill` — Coach & Integration Modes) | ✅ | ✅ |
| **Production Genre Presets** (UI Sprites + Icons + Backdrop Shaders + BGM + 10-Event UI SFX) | **1 Preset** (*Casual*) | **All 5 Presets** (*Storybook, Horror, Fantasy, Action, Casual*) |
| **Custom Scene Transition Shaders & Chroma Stingers** | **2** (*Fade, Bubble Iris*) | **All 6** (*Page Curl, Horror Static, Arcane Wipe, Diagonal Slash, Bubble Iris, Fade*) |
| **`ui-upgrade` 3-Gate AI Theme Generation Skill & Prompt Blueprints** | — | **✅ Included** |
| **Automated Preset Builder & Python Asset Cutout Pipeline (`tools/`)** | — | **✅ Included** |
| **License** | MIT (`LICENSE.md`) | Commercial — Unlimited Games (`LICENSE_PRO.md`) |

---

## Quick Start (Under 2 Minutes)

1. Copy `addons/game_shell/` into your Godot 4.4+ project's `res://addons/` folder *(or open this repository directly in Godot 4.7+)*.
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

### Hot-Swapping Genre Presets, RTL Language & Orientation at Runtime

```gdscript
GameShell.apply_preset(&"horror")               # &"storybook", &"horror", &"fantasy", &"action", &"casual"
GameShell.set_language("ar")                    # Automatic RTL mirroring across all menus & popups
GameShell.set_screen_orientation("portrait")    # Reflows 1920x1080 <-> 720x1280 live
```

---

## Support & Community

If **GameShell** saves you time on a commercial game or a weekend Game Jam, please consider **starring this GitHub repository** ⭐ or upgrading to **GameShell Pro** to unlock all 5 complete audio-visual genre presets, 6 transition wipes, and the `ui-upgrade` AI Theme Generation pipeline!

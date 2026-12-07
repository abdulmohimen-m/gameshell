---
name: godot-game-shell
description: >-
  Use this skill when building, configuring, integrating, theming, localizing,
  or verifying menus, UI controls, settings persistence, save slots, scene transitions,
  mobile virtual joysticks, or theme presets with the Godot 4 GameShell addon
  (res://addons/game_shell/) and the GameShell autoload singleton.
---

# Godot GameShell — AI Agent Integration Guide

`GameShell` is a modular, decoupled Godot 4 UI lifecycle addon (`res://addons/game_shell/`) supporting desktop (mouse/keyboard/gamepad) and mobile (touch/safe-area/virtual joysticks) out of the box.

## Architecture Cheat-Sheet

- **Autoload Facade**: `/root/GameShell` (`addons/game_shell/core/game_shell.gd`)
- **Plugin Entry**: `addons/game_shell/plugin.gd` (registers autoload & `Project -> Tools -> GameShell: Sync AI Agent Skill`)
- **Decoupled Services** (`addons/game_shell/services/`):
  - `ThemeService` — hot-swaps `MenuPreset` resources & crossfades BGM on `Music` bus
  - `UIAudioService` — auto-wires hover/click/toggle/slider SFX on `UI_SFX` bus
  - `SettingsService` — persists Audio, Display, `InputMap`, Mobile Touch, and Locale in `user://settings.cfg`
  - `SaveService` — manages save slots via abstract `SaveProvider` (`JsonSaveProvider` default)
  - `LocalizationService` — manages `TranslationServer` (`en`, `ar`, `es`, `ja`) + automatic RTL mirroring
  - `ResponsiveInputService` — detects Desktop/Gamepad/Touch, restores focus, computes safe-area insets, and manages `16:9` / `9:16` Landscape & Portrait orientation scaling (`1920×1080` / `720×1280`)
  - `SceneService` — async threaded loading + `TransitionOverlay` shader choreography

## Progressive Reference Guides

Load only the reference file relevant to your current task:

1. **Core API, Settings & Save Integration**: [core-api-and-saves.md](./references/core-api-and-saves.md)
2. **UI Components & Mobile Touch Controls**: [ui-components-and-mobile.md](./references/ui-components-and-mobile.md)
3. **Screens, Transitions & Localization**: [screens-transitions-l10n.md](./references/screens-transitions-l10n.md)
4. **Presets, Fonts, Audio & Theming**: [presets-and-theming.md](./references/presets-and-theming.md)
5. **UI Visual Upgrade Procedure (Screen-First, Shared Theme Root)**: Activate the companion [ui-upgrade](../ui-upgrade/SKILL.md) skill and follow [ui-upgrade-procedure.md](../ui-upgrade/references/ui-upgrade-procedure.md) (mandatory 3-gate workflow: whole-screen prompts -> whole-screen mockups -> shared-root element prompts -> theme build).

## Quick Self-Verification

After modifying addon files, scenes, presets, or translations, run the verification script:

```powershell
powershell -ExecutionPolicy Bypass -File .agents/skills/godot-game-shell/scripts/verify_addon.ps1
```

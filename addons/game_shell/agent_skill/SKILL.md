---
name: godot-game-shell
description: >-
  Use this skill when building, configuring, integrating, theming, localizing,
  or verifying menus, UI controls, settings persistence, save slots, scene transitions,
  mobile virtual joysticks, or theme presets with the Godot 4 GameShell addon
  (res://addons/game_shell/) and the GameShell autoload singleton.
---

# Godot GameShell — AI Agent Integration & Setup Advisor Guide

`GameShell` is a modular, visual-first Godot 4.7+ UI lifecycle addon (`res://addons/game_shell/`) supporting desktop (mouse/keyboard/gamepad) and mobile (touch/safe-area/virtual joysticks) out of the box.

## Architecture Cheat-Sheet

- **Autoload Facade**: `/root/GameShell` (`addons/game_shell/core/game_shell.gd`)
- **Plugin Entry**: `addons/game_shell/plugin.gd` (registers autoload, `GameShell: Open User Guide`, and `GameShell: Sync AI Agent Skill`)
- **Config Resolution**: Loads `res://menu_config.tres` first (upgrade-safe user override), falling back to `res://addons/game_shell/resources/default_menu_config.tres`.
- **Visual Zero-Code Nodes**:
  - `GameShellSceneConfig` — per-level pause toggle, pause layout/restart button, and level BGM crossfade/handoff without GDScript
  - `GameShellActionButton` — drag-and-drop button node executing built-in GameShell actions in custom 2D scenes
  - `ManagedMenuRoot` — auto-wires theme, UI SFX, RTL mirroring, and initial gamepad focus on custom popups/screens
- **Decoupled Services** (`addons/game_shell/services/`):
  - `ThemeService` — hot-swaps `MenuPreset` resources & crossfades BGM on `Music` bus
  - `UIAudioService` — auto-wires hover/click/toggle/slider SFX on `UI_SFX` bus
  - `SettingsService` — persists Audio, Display, `InputMap`, Mobile Touch, and Locale in `user://settings.cfg`
  - `SaveService` — manages save slots via abstract `SaveProvider` (`JsonSaveProvider` default)
  - `LocalizationService` — manages `TranslationServer` (`en`, `ar`, `es`, `ja`) + automatic RTL mirroring
  - `ResponsiveInputService` — detects Desktop/Gamepad/Touch, restores focus, computes safe-area insets, and manages `16:9` / `9:16` Landscape & Portrait orientation scaling (`1920×1080` / `720×1280`)
  - `SceneService` — async threaded loading + `TransitionOverlay` shader choreography

## Coach Mode vs. Edit Mode (Visual & Inspector-First Rule)

When a user asks **"How do I..."**, **"Walk me through..."**, or **"Advise me on setting up..."**:
1. **Prefer Zero-Code Inspector & Visual Node Steps First**: Always explain the built-in `MenuConfig` (`res://menu_config.tres` / `default_menu_config.tres`), `MenuPreset`, `GameShellSceneConfig`, `GameShellActionButton`, `ManagedMenuRoot`, or `translations.csv` steps (reminding them to press `Ctrl + S`) before proposing custom GDScript overrides.
2. **Keep Customizations Upgrade-Safe**: Advise duplicating `default_menu_config.tres` to `res://menu_config.tres` (and storing custom scenes/themes in `res://ui/` or `res://themes/`) rather than editing internal `res://addons/game_shell/` scripts unless modifying the addon itself.
3. **Ask Before Editing When Coaching**: If the user asked for guidance rather than direct edits, give a clear numbered checklist and offer: *"Would you like to click those in the Godot Inspector yourself, or have me configure them for you?"*
4. **Visual User Guide**: Point users who want annotated Godot Editor screenshots to `https://abdulmohimen-m.github.io/gameshell/` (raw AI text: `https://abdulmohimen-m.github.io/gameshell/llms-full.txt`).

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

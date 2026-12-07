# GameShell — Complete Step-by-Step User Guide

Welcome to **GameShell** (`res://addons/game_shell/`) for **Godot 4.7+**.

Whether you are opening Godot for the very first time and want to set everything up **manually with mouse clicks in the Inspector**, or you are an experienced programmer customizing menus and save systems in GDScript, this guide walks you through every task step by step with screenshots.

![GameShell 5 Built-In Genre Presets](/images/ig_07_five_themes_showcase.png)

---

## How to Read Badges in This Guide

Every tutorial begins with two badges so you immediately know which edition it applies to and whether any code is needed:

- <span class="gs-badge gs-lite">Lite + Pro</span> Works in both **GameShell Lite (Free / MIT)** and **GameShell Pro**.
- <span class="gs-badge gs-pro">Pro</span> Uses extra genre themes, transition shaders/stingers, or automated theme-builder tools included in **GameShell Pro**.
- <span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span> 100% point-and-click inside the Godot Editor—zero programming required.
- <span class="gs-badge gs-snippet">🟡 Copy-Paste Snippet</span> Paste 1–8 lines of ready-made GDScript into your level or player script.

---

## Pick What You Want to Do

### Getting Your Game Running (0 Lines of Code)
1. **[01. Install & Enable GameShell](./01-quick-start.md)** — Copy the `addons/game_shell` folder, turn on the plugin, and verify audio buses & inputs.
2. **[02. Main Menu, Splash Screen & First Level](./02-main-menu-and-boot.md)** — Connect your first playable `.tscn` level, customize or turn off the Splash Screen, and set your game's Title & Subtitle.

### Customizing Menus, Buttons & Settings
3. **[03. Adding & Removing Menu Buttons](./03-buttons-customization.md)** — Hide demo bars or unused buttons with Inspector checkboxes, add custom buttons (*Credits*, *Discord*, *Level Select*), or build a 100% visual `.tscn` Main Menu.
4. **[04. Pause Menu Setup & Frosted Blur](./04-pause-menu.md)** — Turn on `Esc` / Gamepad pausing in your levels, change the pause shortcut key, tweak background blur, and add a *Restart Level* button.
5. **[05. Settings Menu, Custom Options & Key Remapping](./05-settings-menu.md)** — Hide tabs/rows you don't need (like Mobile Joysticks on a PC game), add your own custom settings (*Screen Shake*, *Difficulty*), and add your game's controls (`jump`, `attack`) to the keybinding screen.

### Changing Art, Audio & Scene Transitions
6. **[06. Changing, Locking & Creating Themes](./06-themes-and-presets.md)** — Switch between *Casual*, *Storybook*, *Horror*, *Fantasy*, and *Action*, lock your game to one art style, or build your own custom visual theme.
7. **[07. Changing Backgrounds, Music & UI Sound Effects](./07-backgrounds-and-audio.md)** — Drop in your own background image, `.ogv` video loop, animated shader, menu BGM, and 10 UI click/hover sounds.
8. **[08. Scene Transitions & Loading Screens](./08-transitions-and-loading.md)** — Switch levels smoothly with shader wipes or video stingers, remove transitions for instant swaps, and customize loading screen tips.

### Saves, Mobile Controls, Widgets & Languages
9. **[09. Save & Load Slots with Live Screenshots](./09-save-and-load.md)** — Save player health, score, position, and live screenshot thumbnails in 5 lines—or turn save slots off for arcade games.
10. **[10. Mobile Virtual Joysticks & 9:16 Portrait Mode](./10-mobile-and-portrait.md)** — Drag dual virtual joysticks into your game, test touch controls with your mouse on PC, and support `9:16` Portrait phones.
11. **[11. Reusable UI Widgets in Your Own HUD](./11-reusable-ui-widgets.md)** — Use radial health/cooldown rings (`CircularProgressBar`), touch-momentum scroll lists, and auto-themed panels inside your gameplay HUD.
12. **[12. Multi-Language Localization & Arabic RTL](./12-localization-and-rtl.md)** — Edit all text in Excel/Google Sheets (`translations.csv`), add or remove languages, and get automatic Arabic Right-to-Left layout mirroring.
13. **[13. Troubleshooting FAQ & Optional AI Skills](./13-troubleshooting-and-ai.md)** — Quick answers to common beginner questions, plus optional 1-click setup if you ever use AI coding assistants.

# GameShell — Complete Step-by-Step User Guide

Welcome to **GameShell** (`res://addons/game_shell/`) for **Godot 4.4 – 4.7+** *(100% pure GDScript addon; bundled showcase project pre-configured for Godot 4.7+)*.

GameShell is designed **visual-first**: you can position menus, swap in a PNG game logo, add custom buttons, enable level pausing, crossfade level music, remap custom controls, and build drag-and-drop Game Over screens **directly in the Godot Inspector and 2D Viewport with zero code**—while still giving programmers clean 1-line GDScript hooks whenever needed.

![GameShell 5 Built-In Genre Presets](/images/ig_07_five_themes_showcase.png)

---

## How to Read Badges in This Guide

Every tutorial begins with badges so you immediately know which edition it applies to and whether any code is needed:

- <span class="gs-badge gs-lite">Lite + Pro</span> Works in both **GameShell Lite (Free / MIT)** and **GameShell Pro**.
- <span class="gs-badge gs-pro">Pro</span> Uses extra genre themes, transition shaders/stingers, or automated theme-builder tools included in **GameShell Pro**.
- <span class="gs-badge gs-nocode">🟢 No Code (Inspector / 2D Editor)</span> 100% point-and-click inside the Godot Inspector or 2D Viewport—zero programming required.
- <span class="gs-badge gs-snippet">🟡 Optional Snippet</span> Optional 1–8 line GDScript alternative if you prefer scripting.

---

## 🤖 Optional Shortcut: Let AI Build a Custom Checklist From This Manual

Don't want to read through all 13 chapters to figure out which checkboxes and nodes match your specific game?

1. Click **`🤖 Copy Full Manual for AI`** in the bar at the top of any page (or share `https://abdulmohimen-m.github.io/gameshell/llms-full.txt` with URL-capable tools like **NotebookLM**, **Gemini**, or **Perplexity**).
2. Paste into any free chat AI (**ChatGPT**, **Claude**, **Gemini**) and describe your game in plain words—in **any language**.
3. Because the copied manual includes built-in **Advisor Rules**, the AI won't guess or invent broken scripts—it will give you a **numbered, Inspector-first click list** citing the exact chapters and screenshots below. See **[4 Ready-to-Copy Starter Prompts in Chapter 13](./13-troubleshooting-and-ai.md#part-4-use-any-free-ai-as-your-personal-manual-advisor)**.

---

## Pick What You Want to Do

### Getting Your Game Running (0 Lines of Code)
1. **[01. Install & Enable GameShell](./01-quick-start.md)** — Copy `addons/game_shell`, enable the plugin, and verify audio buses & inputs.
2. **[02. Main Menu, Repositioning, PNG Logo & First Level](./02-main-menu-and-boot.md)** — Connect your first `.tscn` level, dock or nudge the Main Menu (*Left / Center / Right / Split*), swap in a transparent `.png` Game Logo, and customize the Splash Screen.

### Customizing Menus, Buttons & Settings Visually
3. **[03. Adding, Removing & Drag-and-Drop Menu Buttons](./03-buttons-customization.md)** — Hide unused buttons with checkboxes, add *Credits* / *Discord* buttons in the Inspector (`MenuCustomButton`), or drag **`GameShellActionButton`** nodes anywhere in Godot's 2D Viewport with zero scripts!
4. **[04. Pause Menu Setup, Left/Right Docking & Frosted Blur](./04-pause-menu.md)** — Drop **`GameShellSceneConfig`** into your level to turn on `Esc` / Gamepad pausing visually, dock the Pause card *Left / Center / Right*, enable a *Restart Level* button, and tune frosted blur.
5. **[05. Settings Menu, Zero-Code Key Remapping & Custom Options](./05-settings-menu.md)** — Hide unused tabs/rows, add your game's actions (`jump`, `attack`) to the Controls screen in the Inspector (`Extra Rebindable Actions`), and add custom gameplay options.

### Changing Art, Audio & Scene Transitions
6. **[06. Changing, Locking & Creating Themes (+ Sprite Size Cheat-Sheet)](./06-themes-and-presets.md)** — Switch or lock genre presets, duplicate a theme visually, and check the **2D Artist Sprite Dimensions & 9-Slice Cheat-Sheet**.
7. **[07. Backgrounds, Level Music Crossfading & UI Sound Effects](./07-backgrounds-and-audio.md)** — Swap menu art/shaders/videos, auto-stop menu BGM or crossfade per-level music visually, replace all 10 UI SFX slots, and customize single-button sound roles via Inspector Metadata.
8. **[08. Scene Transitions & Loading Screens](./08-transitions-and-loading.md)** — Switch levels smoothly with shader wipes or video stingers, remove stingers for pure shaders, and customize loading tips.

### Saves, Mobile Controls, Widgets, Game Over & Shipping
9. **[09. Save & Load Slots, Thumbnails & Save Versioning](./09-save-and-load.md)** — Save player state with live `320×180` screenshots, manage multi-level global `GameState` autoloads, and version save files safely across game patches.
10. **[10. Mobile Virtual Joysticks & 9:16 Portrait Mode](./10-mobile-and-portrait.md)** — Drag dual virtual joysticks into your game, test touch controls with your mouse on PC, and support `9:16` Portrait phones.
11. **[11. HUD Widgets, Gamepad Focus & Visual Game Over Screens](./11-reusable-ui-widgets.md)** — Use radial progress rings, momentum scroll lists, **`ManagedMenuRoot`** controller focus, dynamic input prompts, and a **zero-code Game Over / Victory popup**.
12. **[12. Multi-Language Localization & Arabic RTL](./12-localization-and-rtl.md)** — Edit all text in Excel/Google Sheets (`translations.csv`), add or remove languages, and get automatic Arabic Right-to-Left layout mirroring.
13. **[13. Release Checklist, Safe Addon Updates, FAQ & AI Advisor](./13-troubleshooting-and-ai.md)** — Pre-launch checklist for Steam/Web/Mobile, keeping your config in `res://menu_config.tres` for worry-free addon updates, troubleshooting FAQ, free AI manual advisor prompts, and 1-click IDE agent skills.

# 13. Release Checklist, Safe Addon Updates, FAQ & AI Skills

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-pro">Pro: ui-upgrade AI Theme Skill</span>

Ready to export your game for **Steam, itch.io (Web / Desktop), Android, or iOS**—or updating GameShell to a newer version? Start with the checklists below!

---

## Part 1: "Before You Ship" Pre-Launch Checklist (0 Code)

Before exporting your public build or jam submission, open `res://menu_config.tres` (or `res://addons/game_shell/resources/default_menu_config.tres`) in the **Inspector** and review these switches:

1. **Hide Developer Preview Controls:**
   - Uncheck **`Show Main Menu Demo Bar`** (`Off`) — hides the top theme/language/portrait switcher bar.
   - Uncheck **`Show UI Showcase Button`** (`Off`) — hides the widget gallery button on Main Menu and Pause Menu.
2. **Lock Your Game's Signature Theme & Trim Unused Assets:**
   - Confirm **`Default Preset Id`** matches your game's theme, and uncheck **`Show Theme Selector In Settings`** (`Off`).
   - *(Optional — Cut Export Size by 60–80%)* Remove unused presets from **`Presets`**, delete unused preset folders under `res://addons/game_shell/presets/`, and delete the `res://demo/` sandbox folder (`demo_game.tscn`).
3. **Check Music Handoff:**
   - If your gameplay levels play their own music tracks, check **`Stop Menu Bgm On Gameplay`** (`On`) (or drop **`GameShellSceneConfig`** into each level).
4. **Match Your Target Platform:**
   - **PC / Steam / Console Only:** Uncheck **`Show Mobile Touch Settings`** (`Off`) and **`Show Orientation In Settings`** (`Off`).
   - **iOS / Android Mobile:** Uncheck **`Show Quit Button`** (`Off`) (Apple iOS guidelines discourage Quit buttons in mobile apps).
   - **Single-Language Games:** Keep only your shipped language in **`Supported Locales`** (e.g. `en`) and uncheck **`Show Language Tab`** (`Off`).
   - **itch.io HTML5 Web Builds:** In itch.io's *Edit game → Embed options*, leave *"Automatically start on page load"* **OFF** so the player's *"Click to Run"* tap unlocks browser WebAudio immediately!
5. **Reset Local Test Settings Once:** Run your game (`F5`) and click **Settings → Reset Defaults** (or delete `settings.cfg` via **Project → Open User Data Folder**) to test the exact first-boot experience new players will see!

---

## Part 2: How to Update GameShell Without Losing Your Customizations

Want to be able to drop in future `addons/game_shell/` updates cleanly without overwriting a single setting, button, or custom theme? Keep your project files outside `res://addons/game_shell/`:

1. **Save Your Config at `res://menu_config.tres`:**
   - In Godot's **FileSystem** dock, right-click `res://addons/game_shell/resources/default_menu_config.tres` → **Duplicate…** and save it at the root of your project as:
     **`res://menu_config.tres`**
   - GameShell automatically checks for **`res://menu_config.tres` first** at boot (falling back to `default_menu_config.tres` only if `res://menu_config.tres` doesn't exist)!
2. **Keep Custom Visual Menus & Themes in Your Own Folders:**
   - Save custom drag-and-drop scenes (`ManagedMenuRoot` + `GameShellActionButton`) in **`res://ui/`**.
   - Save duplicated custom `MenuPreset` themes in **`res://themes/`**.
   - Keep custom keybinds in `res://menu_config.tres` → **`Extra Rebindable Actions`**, and custom buttons in **`Custom Menu Buttons`**.
   - *(If you also customized `addons/game_shell/localization/translations.csv`, keep a backup copy before replacing `addons/game_shell/`!)*

---

## Part 3: Top Beginner Questions & Instant Fixes

### 1. "Why does `main_menu.tscn` or `pause_menu.tscn` look empty when I open it in Godot's 2D Viewport?"
Built-in screens generate their responsive containers dynamically at runtime so they can automatically reflow between `16:9` Desktop Landscape and `9:16` Mobile Portrait and mirror for Arabic RTL.
- To **reposition, dock (*Left / Center / Right / Split*), nudge `(X, Y)` offsets, or add a PNG Logo** with zero code, use **`Main Menu Layout & Branding`** and **`Pause Menu Layout`** in `default_menu_config.tres` / `res://menu_config.tres` ([Chapter 02](./02-main-menu-and-boot.md) & [Chapter 04](./04-pause-menu.md)).
- To drag buttons around freely on Godot's 2D canvas, create a scene with **`ManagedMenuRoot`** + **`GameShellActionButton`** ([Chapter 03 → Method C](./03-buttons-customization.md)).

### 2. "Why does Main Menu music keep playing when I enter Level 1?"
Open `default_menu_config.tres` (or `res://menu_config.tres`) and check **`Audio & Music Handoff → Stop Menu Bgm On Gameplay`** (`On`)—or add a **`GameShellSceneConfig`** node to your level to crossfade smoothly into a level-specific track ([Chapter 07 → Part 4](./07-backgrounds-and-audio.md)).

### 3. "I entered my gameplay level and pressed `Escape`, why didn't the Pause Menu open?"
Pausing is disabled on title menus so players can't pause the Main Menu. Add a **`GameShellSceneConfig`** node (`Enable Pause In Scene = On`) to your gameplay level—or call `GameShell.set_pause_enabled(true)` in `_ready()` ([Chapter 04](./04-pause-menu.md)).

### 4. "Why is the `Continue` button missing on my Main Menu?"
`Continue` hides itself automatically when the player has **zero saved games** (or when **Show Save Load Buttons** is unchecked). Once you save at least one slot in-game, `Continue` appears automatically!

### 5. "I changed `Default Preset Id`, why did the old theme still load?"
GameShell remembers the player's last active theme in `user://settings.cfg`. Click **Settings → Reset Defaults** once in-game (twice to confirm) to load your new `Default Preset Id`.

### 6. "Where are `user://settings.cfg` and `user://saves/` stored on my computer?"
In the Godot Editor, click **Project → Open User Data Folder** in the top menu bar to open the folder in Windows Explorer / macOS Finder.

### 7. "My own gameplay sounds aren't affected by the Settings → `SFX` volume slider!"
Select your `AudioStreamPlayer` / `AudioStreamPlayer2D` / `AudioStreamPlayer3D` nodes in your gameplay scenes and change their **Bus** dropdown in the Inspector from `Master` to **`SFX`** (and level music nodes to **`Music`**).

### 8. "My custom enemy or timer keeps moving even while the Pause Menu is open!"
Check that node's **Process → Mode** property at the bottom of the Godot Inspector and set it to **`Inherit`** (default) or **`Pausable`**—not `Always`.

### 9. "Controller D-pad doesn't highlight buttons on my custom Shop / Game Over popup!"
Use **`ManagedMenuRoot`** as the popup's root node and assign **Initial Focus Node** in the Inspector to your default button so gamepads and Steam Deck grab focus automatically ([Chapter 11](./11-reusable-ui-widgets.md)).

### 10. "How do I reopen this User Guide directly from inside the Godot Editor?"
Click **Project → Tools → GameShell: Open User Guide** in Godot's top menu bar!

---

## Part 4: Optional 1-Click AI Coding Assistant Skills

Even when you work visually in the Godot Editor, GameShell bundles portable **AI Agent Skills** in case you ever use **Antigravity, Cursor, Claude Code, or Codex** and want your AI assistant to know every visual node, Inspector option, and API without guessing:

1. In Godot's top menu bar, click **Project → Tools → GameShell: Sync AI Agent Skill**.
2. GameShell copies the skill reference files into `res://.agents/skills/`:
   - <span class="gs-badge gs-lite">Lite + Pro</span> **`godot-game-shell`** — Full reference of `MenuConfig`, `ManagedMenuRoot`, `GameShellActionButton`, `GameShellSceneConfig`, save handlers, and headless verification (`verify_addon.ps1`).
   - <span class="gs-badge gs-pro">Pro</span> **`ui-upgrade`** — Structured 3-gate AI art workflow (whole-screen prompts → full-screen mockups → 9-slice element slicing & `tools/build_presets.gd` theme compilation) for generating custom UI themes.

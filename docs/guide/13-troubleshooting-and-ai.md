# 13. Beginner Troubleshooting FAQ & Optional AI Agent Skills

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-pro">Pro: ui-upgrade AI Theme Skill</span>

Hit a snag while setting up your game? Check the quick Plain-English fixes below first!

---

## Top 10 Beginner Questions & Instant Fixes

### 1. "I entered my gameplay level and pressed `Escape`, why didn't the Pause Menu open?"
Pausing is intentionally disabled on boot/title menus so players can't pause the Main Menu. Add **`GameShell.set_pause_enabled(true)`** inside `_ready()` of your gameplay level script (and `GameShell.set_pause_enabled(false)` in `_exit_tree()`). See [Chapter 04](./04-pause-menu.md).

### 2. "Why is the `Continue` button missing on my Main Menu?"
`Continue` hides itself automatically when the player has **zero saved games** (or when **Show Save Load Buttons** is unchecked in `default_menu_config.tres`). Once you save at least one slot in-game, `Continue` appears at the top of the Main Menu automatically!

### 3. "I changed `Default Preset Id` in `default_menu_config.tres`, why did the old theme still load?"
GameShell saves the player's last active theme in `user://settings.cfg` so their preferences persist across launches! Click **Settings → Reset Defaults** once in-game (or delete `settings.cfg` below) to load your new `Default Preset Id`.

### 4. "Where are `user://settings.cfg` and `user://saves/` stored on my computer?"
In the Godot Editor, click **Project → Open User Data Folder** in the top menu bar! Explorer / Finder will open the exact folder containing `settings.cfg` and the `saves/` directory so you can inspect or delete them anytime while testing.

### 5. "I clicked `New Game`, why did `demo_game.tscn` open instead of my level?"
Open `res://addons/game_shell/resources/default_menu_config.tres` in the Inspector, click the folder icon next to **First Gameplay Scene**, pick your level `.tscn`, and press **`Ctrl + S`**.

### 6. "Why doesn't menu music play on HTML5 / Web builds until the player clicks once?"
All modern web browsers (Chrome, Safari, Firefox, Mobile iOS/Android) block WebAudio playback until the user clicks or taps inside the page. When uploading a Web export to **itch.io**, leave *"Automatically start on page load"* **OFF** so the player's *"Click to Run"* click unlocks browser audio immediately!

### 7. "My own gameplay sounds aren't affected by the Settings → `SFX` volume slider!"
Select your `AudioStreamPlayer` / `AudioStreamPlayer2D` / `AudioStreamPlayer3D` nodes in your gameplay scenes and change their **Bus** property in the Inspector from `Master` to **`SFX`** (and level music nodes to **`Music`**).

### 8. "How do I hide the Theme Pills bar at the top of the Main Menu and the `UI Showcase` button?"
Open `res://addons/game_shell/resources/default_menu_config.tres` in the Inspector and uncheck **Show Main Menu Demo Bar** and **Show UI Showcase Button**, then press **`Ctrl + S`**. Zero code needed!

### 9. "My custom enemy or timer keeps moving even while the Pause Menu is open!"
Check that node's **Process → Mode** property near the bottom of the Godot Inspector. Make sure it is set to **`Inherit`** (default) or **`Pausable`**—not `Always`!

### 10. "How do I reopen this User Guide directly from inside the Godot Editor?"
In Godot's top menu bar, click **Project → Tools → GameShell: Open User Guide**!

---

## Optional Bonus: 1-Click AI Coding Assistant Skills

Even if you prefer doing most things manually in the Godot Editor, GameShell also bundles portable **AI Agent Skills** in case you ever use **Antigravity, Cursor, or Claude Code** and want your AI assistant to understand GameShell's architecture without guessing or breaking files:

1. In Godot's top menu bar, click **Project → Tools → GameShell: Sync AI Agent Skill**.
2. GameShell copies the skill reference files into `res://.agents/skills/`:
   - <span class="gs-badge gs-lite">Lite + Pro</span> **`godot-game-shell`** — Teaches AI coding assistants every `GameShell` method, signal, save handler pattern, and automated headless verification (`verify_addon.ps1`).
   - <span class="gs-badge gs-pro">Pro</span> **`ui-upgrade`** — A structured 3-gate AI art workflow (whole-screen art prompts → full-screen visual mockups → 9-slice element extraction & `tools/build_presets.gd` theme compilation) for generating cohesive custom UI themes.

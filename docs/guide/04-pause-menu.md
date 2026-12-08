# 04. Pause Menu Setup, Left/Right Docking & Frosted Blur

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 100% No Code (Visual Node & Inspector)</span>

GameShell includes a ready-to-use **Pause Menu** (`res://addons/game_shell/screens/pause_menu.tscn`) that freezes gameplay (`get_tree().paused = true`), blurs your live 2D or 3D game behind a frosted-glass shader, plays pause open/close sound effects, and lets players **Resume, Restart, Save, Load, open Settings, Return to Main Menu, or Quit**.

![In-Game Pause Menu with Frosted Gameplay Blur](/images/ig_04_pause_menu_annotated.png)

---

## Step 1: Turn On Pausing Inside Your Gameplay Levels (0 Lines of Code)

<span class="gs-badge gs-nocode">🟢 No Code (Drag-and-Drop Node)</span>

By default, pausing is **turned off** while the player is on the Splash Screen or Main Menu (so pressing `Escape` on the title screen never pauses the title screen).

To turn pausing **on** inside any playable level visually:

1. Open your playable 2D or 3D level scene (for example, `level_01.tscn`).
2. Select your level's root node in the **Scene** dock, click **`+` (Add Child Node)**, search **`GameShellSceneConfig`**, and click **Create**.
3. In the **Inspector**, verify **Enable Pause In Scene** is checked (**`On`**)—and save your scene (`Ctrl + S`)!

That's it! When the level loads, `GameShellSceneConfig` automatically turns `Escape` / Gamepad pausing **on** (and turns it cleanly back **off** when leaving the level):
- If **Settings** or **Save Slots** is open on top of the Pause Menu, pressing `Escape` closes that sub-window first instead of unpausing by mistake.
- Pressing `Escape` again unpauses gameplay smoothly.

::: tip Prefer GDScript Instead of Adding a Node?
You can also toggle pause permission anywhere in code—handy for temporarily blocking pause during a boss cutscene:
```gdscript
GameShell.set_pause_enabled(true)  # Allow Esc / Start pausing
GameShell.set_pause_enabled(false) # Block pausing during cutscenes
GameShell.toggle_pause()           # Open/close Pause Menu from a HUD button
```
*(Or drop a **`GameShellActionButton`** into your HUD with **`Action = Toggle Pause Menu`** for a zero-code on-screen pause button!)*
:::

::: warning Moving Nodes While Paused? Check `Process → Mode`!
When GameShell pauses the game, Godot freezes every node whose **Process → Mode** at the bottom of the Inspector is `Inherit` (default) or `Pausable`—freezing your enemies, bullets, physics, and timers automatically. Leave gameplay nodes on `Inherit`!
:::

---

## Step 2: Change the Pause Key or Add a Gamepad `Start` Button (0 Code)

<span class="gs-badge gs-nocode">🟢 No Code (Project Settings)</span>

GameShell listens for the **`mm_pause`** action in Godot's Input Map:

1. Click **Project → Project Settings…** → **Input Map** tab.
2. Find **`mm_pause`** in the action list (if you don't see it yet, run the project once or add `mm_pause`).
3. Click **`+`** on the `mm_pause` row, press `P` or the **Start / Options** button on your Xbox/PlayStation/Switch controller, and click **OK**.
4. Players can also rebind **Pause** themselves in-game under **Settings → Controls**!

![Adding Keys or Gamepad Start Button to mm_pause in Input Map](/images/ed_03_input_map_pause.png)

---

## Step 3: Show "Restart Level", Remove Unused Buttons, or Add Custom Pause Buttons (0 Code)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Checkboxes)</span>

Open `default_menu_config.tres` (or `res://menu_config.tres`) in the **Inspector** under **Menu Buttons & Visibility**:

- **Show Pause Restart Button (`On`):** Adds a translated **Restart Level** button right below **Resume** that cleanly reloads the active level with a smooth fade!
- **Show Save Load Buttons (`Off`):** Hides *Save Game* and *Load Game* on the Pause Menu.
- **Show UI Showcase Button (`Off`):** Hides *UI Showcase* (uncheck before shipping!).
- **Show Quit Button (`Off`):** Hides *Quit* on mobile builds.
- **Custom Menu Buttons:** Expand **Custom Menu Buttons**, add a **`MenuCustomButton`** (for example, *World Map* or *Unstuck / Respawn*), and check **`Show On Pause Menu = On`**!

---

## Step 4: Visually Dock Left/Right, Nudge Offset & Tune Frosted Blur (0 Code)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Tuning)</span>

Don't want the Pause card sitting dead-center on top of your player character? You can dock it to the **Left** (like *Hollow Knight* or *Hades*) or **Right** in two clicks:

1. **Dock Left, Center, or Right:** Open `default_menu_config.tres` (or `res://menu_config.tres`) → **Pause Menu Layout**:
   - Change **Pause Menu Alignment** to **`Left`**, **`Center`** *(default)*, or **`Right`**.
   - Adjust **Pause Menu Offset (`X, Y`)** to nudge the Pause panel by exact pixel amounts!
2. **Tune Blur Tint & Card Width:** Open your active preset (`res://addons/game_shell/presets/<name>/<name>_preset.tres`):
   - Under **Palette → Pause Tint Color**, pick any color and alpha transparency for the frosted glass backdrop.
   - Under **Screen Layout Metrics → Pause Modal Width**, drag the width slider (default `520` px) narrower or wider.
3. Press **`Ctrl + S`** and test with **`F5`**!

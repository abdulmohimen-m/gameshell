# 04. Pause Menu Setup, Input Keys & Frosted Blur

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 No Code</span> <span class="gs-badge gs-snippet">🟡 Copy-Paste 2 Lines</span>

GameShell includes a ready-to-use **Pause Menu** (`res://addons/game_shell/screens/pause_menu.tscn`) that freezes gameplay (`get_tree().paused = true`), blurs the live 3D or 2D game behind a frosted-glass shader, plays pause open/close sound effects, and lets players **Resume, Save, Load, open Settings, Return to Main Menu, or Quit**.

![In-Game Pause Menu with Frosted Gameplay Blur](/images/ig_04_pause_menu_annotated.png)

---

## Step 1: Turn On Pausing Inside Your Gameplay Levels (2 Lines)

<span class="gs-badge gs-snippet">🟡 Copy-Paste 2 Lines</span>

By default, pausing is **turned off** while the player is on the Splash Screen or Main Menu (so pressing `Escape` on the title screen doesn't accidentally pause the title screen!).

To turn pausing **on** inside any playable level:

1. Open your gameplay level's main script (for example, `level_01.gd` or `game_world.gd`).
2. Add `GameShell.set_pause_enabled(true)` inside `_ready()`, and turn it back off in `_exit_tree()`:

```gdscript
extends Node2D # (or Node3D / Control)

func _ready() -> void:
	GameShell.set_pause_enabled(true)

func _exit_tree() -> void:
	GameShell.set_pause_enabled(false)
```

That's it! Pressing **`Escape`** (or closing open sub-menus like Settings/Save Slots with `Escape`) now works automatically:
- If **Settings** or **Save Slots** is open on top of the Pause Menu, pressing `Escape` closes that sub-window first instead of unpausing by mistake.
- Pressing `Escape` again unpauses gameplay smoothly.

::: tip Temporarily Blocking Pause During Cutscenes or Game Over
Starting a boss cutscene or showing a *Game Over* screen? Simply call `GameShell.set_pause_enabled(false)` when the cutscene starts, and `GameShell.set_pause_enabled(true)` when control returns to the player!
You can also open or toggle the Pause Menu manually from a HUD button with `GameShell.toggle_pause()` or `GameShell.set_paused(true)`.
:::

::: warning Moving Nodes While Paused? Check `process_mode`!
When GameShell pauses the game, Godot freezes every node whose **Process → Mode** in the Inspector is `Inherit` (default) or `Pausable`—which automatically pauses your enemies, bullets, physics, and timers! GameShell's own Pause and Settings overlays already use `PROCESS_MODE_ALWAYS` so their buttons keep working while frozen.
:::

---

## Step 2: Change the Pause Key or Add a Gamepad `Start` Button (No Code)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

GameShell listens for the **`mm_pause`** action in Godot's Input Map:

1. Click **Project → Project Settings…** in the top menu bar.
2. Click the **Input Map** tab.
3. Find **`mm_pause`** in the action list (if you don't see it yet, run the project once or type `mm_pause` in **Add New Action** and click **+ Add**).
4. Click the **`+`** icon on the right side of the `mm_pause` row:
   - Press `P` on your keyboard, or press the **Start / Options** button on your Xbox/PlayStation/Switch controller, and click **OK**.
5. Players can also rebind **Pause** themselves in-game under **Settings → Controls**!

![Adding Keys or Gamepad Start Button to mm_pause in Input Map](/images/ed_03_input_map_pause.png)

---

## Step 3: Remove or Add Buttons on the Pause Menu

### Removing Save/Load, UI Showcase, or Quit (0 Code)
Open `res://addons/game_shell/resources/default_menu_config.tres` in the Inspector and uncheck:
- **Show Save Load Buttons** → hides *Save Game* and *Load Game* on the Pause Menu.
- **Show UI Showcase Button** → hides *UI Showcase* on the Pause Menu.
- **Show Quit Button** → hides *Quit* on the Pause Menu.

### Adding a Custom "Restart Level" Button (5 Lines of GDScript)
Want a **Restart Level** button right below **Resume**?
1. Open `res://addons/game_shell/screens/pause_menu.gd`.
2. Right below `vbox.add_child(_resume_btn)` (around **line 97**), paste:

```gdscript
	vbox.add_child(_make_btn("Restart Level", &"SecondaryButton", func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null and get_tree().current_scene != null:
			var current_path := get_tree().current_scene.scene_file_path
			mm.change_scene(current_path, &"fade", false)
	))
```

---

## Step 4: Adjust the Frosted Blur Tint or Width (No Code)

Want a darker or warmer tint behind the Pause Menu—or a wider Pause card?
1. Double-click your active preset in `res://addons/game_shell/presets/<preset_name>/<preset_name>_preset.tres` (for example, `casual/casual_preset.tres`).
2. In the **Inspector**:
   - Under **Palette → Pause Tint Color**, pick any color and alpha transparency you want.
   - Under **Screen Layout Metrics → Pause Modal Width**, drag the width (default `520` px) narrower or wider.
3. Press **`Ctrl + S`** to save!

---

## Press F5 to Test It!

Run your project (`F5`), click **New Game** to enter your gameplay scene (or `demo/demo_game.tscn`), and press **`Escape`**. Your game world will freeze behind the frosted blur while the Pause Menu plays its open sound and highlights **Resume**!

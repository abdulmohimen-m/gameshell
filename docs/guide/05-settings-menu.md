# 05. Settings Menu: Hiding Options, Adding Custom Settings & Key Remapping

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 No Code</span> <span class="gs-badge gs-snippet">🟡 Copy-Paste GDScript</span>

GameShell's **Settings Menu** (`res://addons/game_shell/screens/settings_menu.tscn`) automatically saves every player preference to `user://settings.cfg` and restores it the next time the game launches.

![Settings Menu Audio & Display Tabs](/images/ig_05_settings_audio_and_display.png)

Out of the box, it gives players four tabs:
1. **Audio:** Volume sliders + Mute checkboxes for `Master`, `Music`, `UI_SFX`, and `SFX` buses + a *Test Sound* button.
2. **Display & Theme:** Theme Preset, Screen Orientation (`16:9` / `9:16`), Window Mode (Windowed / Fullscreen / Exclusive), Resolution, VSync, Max FPS cap, UI Scale (`80%–135%`), and Reduce Motion.
3. **Controls & Mobile:** Keyboard & Gamepad action remapping, Controller Vibration, and Mobile Virtual Joystick mode/scale/opacity/deadzone.
4. **Language:** Instant language selector with RTL status badge.

::: tip Routing Your Gameplay Sound Effects to the `SFX` Slider
In your own player, enemy, or weapon scenes, select each `AudioStreamPlayer` / `AudioStreamPlayer2D` / `AudioStreamPlayer3D` node and set its **Bus** dropdown in the Inspector to **`SFX`** (or **`Music`** for level music). Now the player's Settings Menu sliders control your game's audio automatically!
:::

---

## Part A: Hide Tabs or Rows You Don't Need (0 Lines of Code)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

Building a **PC-only Steam game** that only has one art theme and one language? You don't need to touch a single script to clean up the Settings Menu:

1. Double-click `res://addons/game_shell/resources/default_menu_config.tres` in the **FileSystem** dock.
2. In the **Inspector** under **Settings Menu Tabs & Options**, check or uncheck any option:

![MenuConfig Checkboxes for Settings Tabs and Rows](/images/ed_05_menu_config_toggles.png)

- **Show Theme Selector In Settings (`Off`):** Locks your game's visual art style so players cannot switch presets.
- **Show Orientation In Settings (`Off`):** Hides the *Landscape / Portrait* dropdown on desktop-only games.
- **Show Mobile Touch Settings (`Off`):** Hides the Virtual Joystick sliders on PC/Console games while **keeping Keyboard & Gamepad remapping and Controller Vibration visible**!
- **Show Audio Tab / Show Display Tab / Show Controls Tab / Show Language Tab:** Uncheck any entire tab to hide it completely (for example, uncheck `Show Language Tab` if your game only ships in English).
3. Save with **`Ctrl + S`**.

---

## Part B: Add Your Game's Own Controls (`jump`, `attack`, `dash`) to Key Remapping

<span class="gs-badge gs-snippet">🟡 Copy-Paste GDScript</span>

![Settings Menu Controls & Key Remapping Tab](/images/ig_06_settings_controls_remap.png)

Want players to rebind your game's own actions (like `jump`, `attack`, or `interact`) with keyboard keys or gamepad buttons—and have **Reset to Defaults** restore your original keys automatically?

1. **First**, add your actions (`jump`, `attack`) and their default keys in **Project → Project Settings → Input Map**.
2. Open `res://addons/game_shell/services/settings_service.gd` and add your action names to `REBINDABLE_ACTIONS` (around **line 24**):
   ```gdscript
   const REBINDABLE_ACTIONS: Array[StringName] = [
   	&"move_up",
   	&"move_down",
   	&"move_left",
   	&"move_right",
   	&"action_primary",
   	&"jump",      # <-- Your new action!
   	&"attack",    # <-- Your new action!
   	&"mm_pause",
   ]
   ```
3. Open `res://addons/game_shell/screens/settings_menu.gd` and add friendly display names inside `action_labels` in `_build_controls_tab()` (around **line 416**):
   ```gdscript
   	var action_labels := {
   		&"move_up": "SETTINGS_ACT_UP",
   		&"move_down": "SETTINGS_ACT_DOWN",
   		&"move_left": "SETTINGS_ACT_LEFT",
   		&"move_right": "SETTINGS_ACT_RIGHT",
   		&"action_primary": "SETTINGS_ACT_PRIMARY",
   		&"jump": "Jump",
   		&"attack": "Primary Attack",
   		&"mm_pause": "SETTINGS_ACT_PAUSE",
   	}
   ```

Done! Your new controls now appear in **Settings → Controls**, save automatically to `user://settings.cfg`, and reset cleanly when the player clicks **Reset Defaults**.

---

## Part C: Add a Brand-New Custom Setting (e.g., *Camera Shake* or *Difficulty*)

<span class="gs-badge gs-snippet">🟡 Copy-Paste GDScript</span>

Let's walk through adding a **Camera Shake** On/Off toggle to the Settings Menu and reading it inside your camera script!

### Step 1: Register the Default Value in `settings_service.gd`
Open `res://addons/game_shell/services/settings_service.gd` and add `"camera_shake": true` under `"general"` inside `DEFAULTS` (around **line 61**):

```gdscript
	"general": {
		"locale": "en",
		"active_preset": "storybook",
		"reduce_motion": false,
		"camera_shake": true, # <-- Default value when the player first boots
	},
```

### Step 2: Add the Toggle UI Row in `settings_menu.gd`
Open `res://addons/game_shell/screens/settings_menu.gd`:
1. Near the top (around **line 48**), declare a variable for your toggle:
   ```gdscript
   var _camera_shake_toggle: CheckButton
   ```
2. At the bottom of `_build_display_tab()` (around **line 402**), create the toggle and connect it:
   ```gdscript
   	_camera_shake_toggle = CheckButton.new()
   	_camera_shake_toggle.toggled.connect(func(on: bool) -> void:
   		if not _syncing:
   			_set_setting("general", "camera_shake", on)
   	)
   	_add_labeled_control(body, "Camera Shake", _camera_shake_toggle)
   ```
3. Inside `_sync_from_settings()` (around **line 740**, right below `_reduce_motion_toggle.set_pressed_no_signal(...)`), sync its saved value when the menu opens:
   ```gdscript
   	if _camera_shake_toggle != null:
   		_camera_shake_toggle.set_pressed_no_signal(bool(ss.get_value("general", "camera_shake", true)))
   ```

### Step 3: Read Your Setting Inside Any Gameplay Script!
Anywhere in your player, camera, or enemy script, read the saved value in 1 line:

```gdscript
var shake_on: bool = GameShell.settings_service.get_value("general", "camera_shake", true)
if shake_on:
	apply_explosion_shake()
```

Or listen for live changes while the player is paused:
```gdscript
func _ready() -> void:
	GameShell.settings_service.settings_changed.connect(_on_setting_changed)

func _on_setting_changed(section: String, key: String, value: Variant) -> void:
	if section == "general" and key == "camera_shake":
		print("Camera shake is now: ", value)
```

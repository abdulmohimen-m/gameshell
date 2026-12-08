# 05. Settings Menu: Hiding Options, Zero-Code Key Remapping & Custom Settings

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 No Code (Tabs & Key Remapping)</span> <span class="gs-badge gs-snippet">🟡 Optional Snippet (Custom Gameplay Sliders)</span>

GameShell's **Settings Menu** (`res://addons/game_shell/screens/settings_menu.tscn`) automatically saves every player preference to `user://settings.cfg` and restores it the next time the game launches.

![Settings Menu Audio & Display Tabs](/images/ig_05_settings_audio_and_display.png)

Out of the box, it gives players four tabs:
1. **Audio:** Volume sliders + Mute checkboxes for `Master`, `Music`, `UI_SFX`, and `SFX` buses + a *Test Sound* button.
2. **Display & Theme:** Theme Preset, Screen Orientation (`16:9` / `9:16`), Window Mode (Windowed / Fullscreen / Exclusive), Resolution, VSync, Max FPS cap, UI Scale (`80%–135%`), and Reduce Motion.
3. **Controls & Mobile:** Keyboard & Gamepad action remapping, Controller Vibration, and Mobile Virtual Joystick mode/scale/opacity/deadzone.
4. **Language:** Instant language selector with RTL status badge.

::: tip Routing Your Gameplay Sound Effects to the `SFX` Slider (0 Code)
In your own player, enemy, or weapon scenes, select each `AudioStreamPlayer` / `AudioStreamPlayer2D` / `AudioStreamPlayer3D` node and set its **Bus** dropdown in the Inspector to **`SFX`** (or **`Music`** for level music). Now the player's Settings Menu sliders control your game's audio automatically!
:::

---

## Part A: Hide Tabs or Rows You Don't Need (0 Lines of Code)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

Building a **PC-only Steam game** that only has one art theme and one language? Clean up the Settings Menu visually:

1. Double-click `res://addons/game_shell/resources/default_menu_config.tres` (or `res://menu_config.tres`) in the **FileSystem** dock.
2. In the **Inspector** under **Settings Menu Tabs & Options**, check or uncheck any option:

![MenuConfig Checkboxes for Settings Tabs and Rows](/images/ed_05_menu_config_toggles.png)

- **Show Theme Selector In Settings (`Off`):** Locks your game's visual art style so players cannot switch presets.
- **Show Orientation In Settings (`Off`):** Hides the *Landscape / Portrait* dropdown on desktop-only games.
- **Show Mobile Touch Settings (`Off`):** Hides the Virtual Joystick sliders on PC/Console games while **keeping Keyboard & Gamepad remapping and Controller Vibration visible**!
- **Show Audio Tab / Show Display Tab / Show Controls Tab / Show Language Tab:** Uncheck any entire tab to hide it completely (for example, uncheck `Show Language Tab` if your game only ships in English).
3. Save with **`Ctrl + S`**.

---

## Part B: Add Your Game's Controls (`jump`, `attack`, `dash`) to Key Remapping (0 Lines of Code!)

<span class="gs-badge gs-nocode">🟢 No Code (Project Settings + Inspector)</span>

![Settings Menu Controls & Key Remapping Tab](/images/ig_06_settings_controls_remap.png)

Want players to rebind your game's own actions (like `jump`, `attack`, or `interact`) with keyboard keys or gamepad buttons—and have **Reset Defaults** restore your original keys automatically—without editing a single script?

1. **Add your actions to Godot's Input Map:**
   - Open **Project → Project Settings → Input Map**.
   - Type `jump` in **Add New Action**, click **+ Add**, and assign its default keyboard key (e.g. `Space`) and/or gamepad button (e.g. `Joypad Button 0 / Bottom Action`). Repeat for `attack`, `dash`, etc.
2. **List them in `Extra Rebindable Actions`:**
   - Open `default_menu_config.tres` (or `res://menu_config.tres`) in the **Inspector** → **Settings Menu Tabs & Options → Extra Rebindable Actions** (`PackedStringArray`).
   - Click **+ Add Element** for each action:
     - Type **`jump`** → displays automatically as **"Jump"**.
     - Or type **`attack:Primary Attack`** *(action name + `:` + friendly display label)* → displays as **"Primary Attack"**.
     - *(Multi-language tip: Type **`attack:SETTINGS_ACT_ATTACK`** and add `SETTINGS_ACT_ATTACK` to `translations.csv` to translate the label across all languages!)*
3. Save with **`Ctrl + S`** and run **`F5`**! Your controls now appear in **Settings → Controls**, persist to `user://settings.cfg`, and reset cleanly when **Reset Defaults** is clicked.

---

## Part C: Add a Custom Gameplay Option (e.g., *Camera Shake* or *Screen Flash*)

<span class="gs-badge gs-snippet">🟡 Optional Copy-Paste GDScript</span>

You can also store and read any custom gameplay preference (`camera_shake`, `auto_aim`, `damage_numbers`) using `GameShell.settings_service`—it automatically writes to `user://settings.cfg`!

### Saving & Reading Any Custom Setting From Your Own UI or Gameplay Script
If you drop a `CheckButton` or `HSlider` onto your own menu or HUD (or add a toggle inside `settings_menu.gd`):

```gdscript
# Save a custom setting anywhere (auto-writes to user://settings.cfg):
GameShell.settings_service.set_value("gameplay", "camera_shake", true)

# Read it anywhere in your camera or player script (with fallback default `true`):
var shake_on: bool = GameShell.settings_service.get_value("gameplay", "camera_shake", true)
if shake_on:
	apply_explosion_shake()
```

You can also react live the instant a setting changes:
```gdscript
func _ready() -> void:
	GameShell.settings_service.settings_changed.connect(_on_setting_changed)

func _on_setting_changed(section: String, key: String, value: Variant) -> void:
	if section == "gameplay" and key == "camera_shake":
		print("Camera shake is now: ", value)
```

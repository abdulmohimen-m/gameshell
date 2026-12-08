# UI Components & Mobile Touch Controls Reference

## Reusable Components (`addons/game_shell/components/`)

| Component Class | Base Type | Key Properties & Behavior |
| :--- | :--- | :--- |
| `CircularProgressBar` | `Control` (`@tool`) | Shader-backed radial progress (`min_value`, `max_value`, `value`, `ring_thickness`, `start_angle_degrees`, `clockwise`, `rounded_caps`, `show_percentage`, `sync_with_preset`). |
| `MenuVirtualJoystick` | `Control` (`@tool`) | Multi-touch stick (`FIXED`, `DYNAMIC`, `FOLLOWING`), `deadzone_ratio`, `clamp_radius`, `knob_radius`, `emulate_with_mouse`, `inject_input_actions`, `joystick_updated(output: Vector2)`. |
| `TouchControlsHUD` | `CanvasLayer` | Dual sticks + Mobile Action + Pause button wrapped in `SafeAreaContainer`; auto-shows on mobile or when `simulate_mobile_hud` is enabled. |
| `KineticScrollContainer` | `ScrollContainer` | Single-finger touch drag & momentum inertia while preserving child button taps. |
| `MobileLineEdit` | `LineEdit` | Clear button enabled + virtual keyboard auto-scroll into view. |
| `InputRemapButton` | `Button` | Captures keyboard or gamepad button press and persists via `SettingsService.rebind_action()`. |
| `SafeAreaContainer` | `MarginContainer` | Automatically pads `DisplayServer.get_display_safe_area()` notch/cutout insets. |
| `MenuBackground` | `Control` (`@tool`) | Layered backdrop (`ColorRect` + `TextureRect` + `VideoStreamPlayer`/`AnimatedSprite2D` + preset `ShaderMaterial`). |
| `ManagedMenuRoot` | `Control` | Zero-code root for custom `.tscn` menus/HUDs/Game Over overlays (`pause_behavior`, `initial_focus_node` for gamepads, `pause_tree_when_visible`, `silence_ui_sfx`). |
| `GameShellActionButton` | `Button` (`@tool`) | Zero-code 2D Viewport button (`action` dropdown for New Game, Continue, Load/Save, Settings, Change Scene, Main Menu, Resume/Pause, Restart, External URL, Quit + `button_style` & `sfx_role`). |
| `GameShellSceneConfig` | `Node` | Drop-in level helper enabling `Esc`/Gamepad pause, stopping menu BGM or crossfading `custom_bgm_stream`, and applying optional `preset_override_id` with zero code. |
| `UIShowcasePanel` | `Control` | Built-in interactive gallery testing every UI control and live preset switching. |

## Theme Type Variations

Assign `theme_type_variation` on standard Godot Controls inside managed roots to match any active `MenuPreset`:

- Buttons: `&"PrimaryButton"`, `&"SecondaryButton"`, `&"DangerButton"`, `&"IconButton"`
- Panels: `&"CardPanel"`, `&"ModalPanel"`
- Labels: `&"TitleLabel"`, `&"SubtitleLabel"`, `&"MutedLabel"`

## Adding `TouchControlsHUD` to Any Gameplay Scene

```gdscript
const TOUCH_HUD := preload("res://addons/game_shell/components/touch_controls_hud.tscn")

func _ready() -> void:
	var hud: TouchControlsHUD = TOUCH_HUD.instantiate()
	add_child(hud)
	hud.move_vector_changed.connect(func(v: Vector2) -> void: move_dir = v)
```

> Use `GameShell.responsive_input_service.set_simulate_mobile(true)` (or toggle it in Settings / Demo HUD) to test mobile virtual sticks with a mouse on desktop, and `GameShell.set_screen_orientation("portrait")` (or **Settings -> Display & Theme -> Screen Orientation**) to preview the `720×1280` `9:16` Portrait layout with `PORTRAIT_RESOLUTIONS` (`450×800`, `540×960`, `720×1280`, `1080×1920`).

# 11. Using GameShell UI Widgets in Your Own Gameplay HUD

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 @tool Inspector Controls</span> <span class="gs-badge gs-snippet">🟡 Copy-Paste Snippets</span>

GameShell isn't just title and pause screens—every custom UI control inside `res://addons/game_shell/components/` is registered as a global Godot class (`class_name`) that you can add to your own inventory screens, dialogue boxes, skill trees, and gameplay HUDs via **+ Add Child Node**!

![Interactive UI Showcase Gallery](/images/ig_11_ui_showcase_widgets.png)

::: info Preview Every Widget Live
Run the project (`F5`) and click **UI Showcase** on the Main Menu (or call `GameShell.open_ui_showcase()`) to interactively test all widgets below across every theme preset!
:::

---

## 1. `CircularProgressBar` (Radial Health, Stamina & Cooldown Rings)

A `@tool` radial gauge that updates live right inside Godot's 2D Editor Viewport!

1. Click **+ Add Child Node** (`Ctrl + A`), search **`CircularProgressBar`**, and click **Create**.
2. In the **Inspector**, customize:
   - **Min Value / Max Value / Value:** e.g., `0` to `100`, value `75`.
   - **Ring Thickness:** Thickness of the radial arc (`0.04` thin ring → `0.45` thick pie).
   - **Start Angle Degrees & Clockwise:** Start at the top (`-90°`) and fill clockwise or counter-clockwise.
   - **Rounded Caps & Show Percentage:** Toggle smooth rounded arc tips or the centered `%` label.
   - **Sync With Preset:** When checked (`On`), the ring automatically adopts the active theme preset's colors and ornamental ring textures! Uncheck (`Off`) to pick custom green/red/blue health or mana colors.
3. Update it smoothly from your player script:
   ```gdscript
   $HealthRing.value = current_hp
   ```

---

## 2. `KineticScrollContainer` (Touch-Drag Momentum Lists)

Standard Godot `ScrollContainer` nodes often feel stiff on touchscreens or accidentally trigger child buttons while dragging.

Replace `ScrollContainer` with **`KineticScrollContainer`** for level-select grids, shop inventories, or leaderboards:
- Supports smooth **single-finger touch drag with momentum/inertia coasting** after lifting your finger.
- Automatically cancels accidental button clicks once a drag exceeds the tap threshold, while normal taps still click buttons cleanly!

---

## 3. `MobileLineEdit` (Player Name & Search Boxes)

Use **`MobileLineEdit`** anywhere players type a character name, seed code, or lobby password:
- Enables a built-in one-tap **`×` Clear** button automatically.
- On mobile devices, automatically scrolls parent scroll containers so the text box stays visible above the on-screen virtual keyboard.

---

## 4. `MenuVirtualJoystick` & `InputRemapButton`

- **`MenuVirtualJoystick`:** Need just **one** custom joystick (for example, a steering wheel or fishing reel corner stick) instead of the full `TouchControlsHUD`? Add `MenuVirtualJoystick` directly to any `Control` tree and read its `joystick_updated(output: Vector2)` signal.
- **`InputRemapButton`:** Building your own custom Controls popup? Add `InputRemapButton`, type any `InputMap` action name into **Action Name** in the Inspector (e.g., `jump`), and it handles *"Press any key..."* capture and `user://settings.cfg` saving automatically!

---

## 5. Auto-Style & Auto-Wire Sound Effects on Your Own Custom Menus!

Want your own Shop Menu, Inventory Screen, or Game Over popup to **automatically match the active GameShell theme, play hover/click sound effects on every button, and flip cleanly for Arabic RTL**?

Add **two lines** to the root `Control` script of your custom UI scene:

```gdscript
extends Control

func _ready() -> void:
	GameShell.register_managed_root(self)

func _exit_tree() -> void:
	GameShell.unregister_managed_root(self)
```

Then, on any child `Button`, `PanelContainer`, or `Label`, open **Theme → Theme Type Variation** in the Inspector and type one of GameShell's built-in style names:
- **Buttons:** `PrimaryButton`, `SecondaryButton`, `DangerButton`, `IconButton`
- **Panels:** `CardPanel`, `ModalPanel`, `SettingRowPanel`
- **Labels:** `TitleLabel`, `SubtitleLabel`, `MutedLabel`

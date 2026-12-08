# 11. HUD Widgets, Gamepad Focus & Visual Game Over Screens

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 @tool Visual Nodes (0 Code)</span> <span class="gs-badge gs-snippet">🟡 Optional Snippets</span>

Every custom UI control inside `res://addons/game_shell/components/` is registered as a global Godot node (`class_name`) that you can drop into your own gameplay HUDs, inventory screens, shops, and **Game Over / Victory popups** via **+ Add Child Node** (`Ctrl + A`)!

![Interactive UI Showcase Gallery](/images/ig_11_ui_showcase_widgets.png)

::: info Preview Every Widget Live
Run the project (`F5`) and click **UI Showcase** on the Main Menu (or call `GameShell.open_ui_showcase()`) to interactively test all widgets below across every theme preset!
:::

---

## 1. `CircularProgressBar` (Radial Health, Stamina & Cooldown Rings)

A `@tool` radial gauge that updates live right inside Godot's 2D Editor Viewport!

1. Click **+ Add Child Node** (`Ctrl + A`), search **`CircularProgressBar`**, and click **Create**.
2. In the **Inspector**, tune visually:
   - **Min Value / Max Value / Value:** e.g., `0` to `100`, value `75`.
   - **Ring Thickness:** `0.04` thin ring → `0.45` thick pie.
   - **Start Angle Degrees & Clockwise:** Start at top (`-90°`) and fill clockwise or counter-clockwise.
   - **Rounded Caps & Show Percentage:** Toggle smooth rounded arc tips or the centered `%` label.
   - **Sync With Preset:** When checked (`On`), adopts the active theme preset's colors and ornamental ring textures! Uncheck (`Off`) to pick custom health/mana colors.
3. Update its `value` from an `AnimationPlayer` track or 1 line of script (`$HealthRing.value = current_hp`).

---

## 2. `KineticScrollContainer` (Touch-Drag Momentum Lists)

Replace standard `ScrollContainer` nodes with **`KineticScrollContainer`** for level-select grids, shop inventories, or leaderboards:
- Smooth **single-finger touch drag with momentum coasting** after lifting your finger.
- Automatically prevents accidental child button clicks while dragging!

---

## 3. `MobileLineEdit`, `MenuVirtualJoystick` & `InputRemapButton`

- **`MobileLineEdit`:** Drop-in `LineEdit` with a one-tap **`×` Clear** button that auto-scrolls above mobile on-screen keyboards.
- **`MenuVirtualJoystick`:** Standalone virtual stick (`FIXED`, `DYNAMIC`, or `FOLLOWING`) emitting `joystick_updated(output: Vector2)`.
- **`InputRemapButton`:** Drop into any custom controls popup, type an `InputMap` action into **Action Name** in the Inspector (e.g., `jump`), and it handles key/gamepad capture and `user://settings.cfg` saving automatically!

---

## 4. `ManagedMenuRoot` & Steam Deck / Gamepad Focus (0 Code!)

<span class="gs-badge gs-nocode">🟢 No Code (2D Editor Node)</span>

Whenever you build your own Shop, Dialogue Box, Inventory, or Credits scene:

1. Use **`ManagedMenuRoot`** (**+ Add Child Node → `ManagedMenuRoot`**) as the root `Control` of your UI!
   - It automatically applies the active **GameShell Theme**, wires **all 10 hover/click UI sound effects** onto every child button/slider/tab, and flips cleanly for **Arabic RTL**—with zero code.
2. **Make Xbox, PlayStation & Steam Deck D-Pads Work Instantly:**
   - On controllers, players cannot press D-pad Down/Up unless a button holds focus!
   - Select your **`ManagedMenuRoot`** node, click **Assign…** next to **Initial Focus Node** in the Inspector, and click your default button (for example, `BuyButton` or `CloseButton`). Whenever your menu opens or becomes visible, GameShell focuses that button automatically for controller players!
3. **Style Any Child Node Visually:** On any child `Button`, `PanelContainer`, or `Label`, open **Theme → Theme Type Variation** in the Inspector and type:
   - **Buttons:** `PrimaryButton`, `SecondaryButton`, `DangerButton`, `IconButton`
   - **Panels:** `CardPanel`, `ModalPanel`, `SettingRowPanel`
   - **Labels:** `TitleLabel`, `SubtitleLabel`, `MutedLabel`

::: tip Optional Snippet: Swapping `"Press [E]"` vs `"Press (A)"` Prompts Live
Want your HUD interaction prompt to switch automatically the moment the player touches an Xbox/PlayStation controller, keyboard, or mobile screen? Connect to `GameShell.input_device_changed`:
```gdscript
func _ready() -> void:
	GameShell.input_device_changed.connect(_on_device_changed)

func _on_device_changed(device: int) -> void:
	# 0 = Desktop Mouse/Keyboard, 1 = Gamepad, 2 = Touch
	match device:
		1: $InteractHint.text = "Press (A) to Open Chest"
		2: $InteractHint.text = "Tap to Open Chest"
		_: $InteractHint.text = "Press [E] to Open Chest"
```
:::

---

## 5. Recipe: Build a Visual "Game Over" or "Victory" Screen in 60 Seconds (0 Code Setup!)

<span class="gs-badge gs-nocode">🟢 No Code UI Assembly</span>

Every game needs an end-of-run overlay when the player dies or clears a stage. Here is how to build one visually in Godot's 2D Viewport without writing a UI script:

1. Inside your gameplay level (or as a reusable `res://ui/game_over_overlay.tscn` scene), add a **`CanvasLayer`** node (set **Layer** to `85`).
2. Inside the `CanvasLayer`, add a **`ManagedMenuRoot`** node named `GameOverPopup` (set **Anchors Preset → Full Rect**):
   - Set **Pause Behavior** = **`Disable Pause (Title / Cutscene / Game Over)`** *(blocks the `Esc` Pause Menu while Game Over is on screen)*.
   - Check **Pause Tree When Visible** = **`On`** *(automatically freezes remaining enemies & bullets the instant `GameOverPopup` becomes visible!)*.
   - Click the **eye icon** next to `GameOverPopup` in the Scene Tree to start it **hidden** (`Visible = Off`).
3. Inside `GameOverPopup`, add a centered **`PanelContainer`** (`Theme Type Variation` = `ModalPanel`), a `VBoxContainer`, a `Label` (`"GAME OVER"`, `Theme Type Variation` = `TitleLabel`), and three **`GameShellActionButton`** nodes:
   - **Retry Button:** `Text = "Try Again"`, `Button Style = PrimaryButton`, **`Action = Restart Current Scene`**, `Show Loading Screen = Off`.
   - **Load Checkpoint Button:** `Text = "Load Last Save"`, `Button Style = SecondaryButton`, **`Action = Continue Latest Save`** *(auto-hides if no save exists!)*.
   - **Main Menu Button:** `Text = "Main Menu"`, `Button Style = SecondaryButton`, **`Action = Return To Main Menu`**.
4. Select `GameOverPopup` and assign **Initial Focus Node** → your **Retry Button** (so controller players can press `(A)` immediately to retry!).

Now, triggering the entire Game Over freeze, theme styling, UI audio, gamepad focus, and Retry/Main Menu flow when your player's health reaches `0` is literally **one property** (or an `AnimationPlayer` track):
```gdscript
$CanvasLayer/GameOverPopup.visible = true
```

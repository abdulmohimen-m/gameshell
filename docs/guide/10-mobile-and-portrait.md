# 10. Mobile Virtual Joysticks, Safe Areas & `9:16` Portrait Mode

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 Drag-and-Drop Scene</span> <span class="gs-badge gs-snippet">🟡 Copy-Paste 3 Lines</span>

Shipping on **Android, iOS, or Mobile Web** (or building a vertical `9:16` mobile game)? GameShell handles touch virtual joysticks, phone camera notches, and live `16:9` ↔ `9:16` screen reflow out of the box.

![9:16 Portrait Layout and In-Game TouchControlsHUD](/images/ig_10_mobile_portrait_and_hud.png)

---

## Part 1: Drop Dual Virtual Joysticks Into Any Level (`TouchControlsHUD`)

1. Open your playable 2D or 3D level scene in Godot.
2. Select your level's root node in the **Scene** dock (top-left) and click the **Chain Link icon** (*Instantiate Child Scene*, or press **`Ctrl + Shift + A`**).
3. Pick **`res://addons/game_shell/components/touch_controls_hud.tscn`** and click **Open**.

![Adding TouchControlsHUD and Widgets in the 2D Scene Editor](/images/ed_08_scene_2d_widgets.png)

### How Your Player Script Reads the Joysticks:
- **Left Stick (`Move`):** Automatically injects Godot's `move_left`, `move_right`, `move_up`, and `move_down` actions! If your player script already uses `Input.get_vector("move_left", "move_right", "move_up", "move_down")`, **movement works with zero extra code**!
- **Action Button & Pause Button:** The HUD's **Action** button automatically triggers `action_primary`, and the top-right **Pause** button opens GameShell's Pause Menu!
- **Right Stick (`Aim / Camera`):** Connect to `aim_vector_changed` (or `move_vector_changed`) in 3 lines if you are building a twin-stick shooter or 3D camera controller:
  ```gdscript
  func _ready() -> void:
  	$TouchControlsHUD.aim_vector_changed.connect(func(aim_dir: Vector2) -> void:
  		player_aim_direction = aim_dir
  	)
  ```

::: tip Smart Auto-Hide on Desktop!
On Windows/macOS/Linux desktop builds, `TouchControlsHUD` **hides itself automatically** so PC players don't see mobile joysticks on their monitor—and **shows itself automatically** on Android, iOS, or whenever a touchscreen tap is detected!
:::

---

## Part 2: Test Mobile Joysticks on Your PC With a Mouse (0 Code)

You don't need to export to an Android phone every time you want to test touch controls:

1. Run your game (`F5`) and open **Settings → Controls**.
2. Turn **Simulate Mobile HUD** **On**.
3. Start your game—the virtual joysticks appear on your PC monitor, and you can **click and drag them with your mouse**!
4. Try changing **Joystick Mode** in Settings between:
   - **Fixed:** Sticks stay anchored in the bottom corners.
   - **Dynamic:** Stick appears wherever the player's thumb touches inside the touch zone.
   - **Following:** Stick base smoothly follows the player's thumb if they drag past the outer ring!

---

## Part 3: Switch Your Game to `9:16` Portrait Mode (`720 × 1280`)

Building a vertical one-handed mobile game? Every single GameShell screen (`SplashScreen`, `MainMenu`, `SettingsMenu`, `SaveSlotsMenu`, `PauseMenu`, `LoadingScreen`, and `UIShowcasePanel`) automatically reflows into a vertical `9:16` layout!

- **Test it live in-game:** Click **Portrait** in the top-right corner of the Main Menu (or switch **Settings → Display → Screen Orientation** to **Portrait**).
- **Lock your game to Portrait at startup:** Call one line in your boot/level script (or set your project viewport in **Project Settings → Display → Window** to `720 × 1280`):
  ```gdscript
  GameShell.set_screen_orientation("portrait")
  ```

---

## Part 4: Protect Your Own HUD From Phone Camera Notches (`SafeAreaContainer`)

Modern iPhones and Android phones have rounded corners, front camera cutouts, and bottom home-swipe bars that can cut off health bars placed at `(0, 0)`.

Whenever you build your own gameplay HUD:
1. Add a **`SafeAreaContainer`** node (**+ Add Child Node → search `SafeAreaContainer`**) set to **Full Rect** anchors inside your HUD `CanvasLayer`.
2. Put your health bar, score counter, and minimap **inside** `SafeAreaContainer`.
3. In the **Inspector**, set `Base Margin Horizontal` and `Base Margin Vertical` (e.g., `24` px)—`SafeAreaContainer` automatically adds the phone's hardware notch inset on top of your base margin!

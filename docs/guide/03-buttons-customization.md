# 03. Adding, Removing & Customizing Menu Buttons

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 No Code</span> <span class="gs-badge gs-snippet">🟡 Copy-Paste GDScript</span>

Every game needs slightly different menu buttons:
- An arcade or roguelike game might only want **New Game**, **Settings**, and **Quit** (no Save/Load slots).
- When shipping your finished game, you will want to **hide the Top Demo Switcher Bar** and the **UI Showcase** button.
- You might also want to add a **Credits**, **Level Select**, or **Join Our Discord** button!

This chapter shows you **three ways** to do it—starting with **zero-code checkboxes** in the Inspector.

---

## Method A: Hide Built-In Bars & Buttons with Checkboxes (0 Lines of Code)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

![Before vs After Unchecking 3 Checkboxes in MenuConfig](/images/ig_03_before_after_clean_menu.png)

1. In the **FileSystem** dock, double-click `res://addons/game_shell/resources/default_menu_config.tres`.
2. In the **Inspector** dock on the right, look under **Menu Buttons & Visibility**:

![Zero-Code Button & Tab Visibility Checkboxes in MenuConfig](/images/ed_05_menu_config_toggles.png)

| Inspector Checkbox | What Unchecking (`Off`) Does |
| :--- | :--- |
| **Show Main Menu Demo Bar** | Hides the top header bar (Theme Preset pills, Language dropdown, and Portrait toggle) on the Main Menu. **Uncheck this before releasing your game!** |
| **Show UI Showcase Button** | Hides the **UI Showcase** button on **both** the Main Menu and the Pause Menu. **Uncheck this before releasing your game!** |
| **Show Save Load Buttons** | Hides **Continue** and **Load Game** on the Main Menu, and hides **Save Game** and **Load Game** on the Pause Menu (perfect for arcade, score-attack, or autosave-only games). |
| **Show Quit Button** | Hides the red **Quit** button on the Main Menu and Pause Menu (useful for iOS/Android mobile builds; Web builds hide `Quit` automatically). |

3. Press **`Ctrl + S`** to save `default_menu_config.tres`, then press **`F5`** to see your clean, production-ready menu!

---

## Method B: Add Your Own Custom Buttons (`Credits`, `Discord`, `Level Select`)

<span class="gs-badge gs-snippet">🟡 Copy-Paste GDScript</span>

Want to add a custom button to the built-in Main Menu that **automatically matches the active theme's art, plays hover/click sound effects, resizes in `9:16` Portrait mode, and works with gamepads**?

1. In Godot's **FileSystem** dock, open `res://addons/game_shell/screens/main_menu.gd` (double-click it to open the **Script** editor).
2. Scroll down to around **line 255** (right above `var settings_btn := _make_menu_btn(...)`).
3. Paste any of these ready-made button blocks into `btn_stack`:

### Example 1: Add a "Credits" or "Level Select" Scene Button
```gdscript
	var credits_btn := _make_menu_btn("Credits", &"SecondaryButton", func() -> void:
		GameShell.change_scene("res://screens/credits_screen.tscn", &"fade", false)
	)
	btn_stack.add_child(credits_btn)
```

### Example 2: Add a "Join Discord" / Steam Wishlist External Link Button
```gdscript
	var discord_btn := _make_menu_btn("Join Discord", &"SecondaryButton", func() -> void:
		OS.shell_open("https://discord.gg/your-invite-code")
	)
	btn_stack.add_child(discord_btn)
```

::: tip Choosing Button Visual Styles (`theme_type_variation`)
Change the second argument in `_make_menu_btn(...)` to control the button's look across every theme:
- `&"PrimaryButton"` — Bright gold/hero call-to-action button (used for *New Game* and *Continue*).
- `&"SecondaryButton"` — Clean standard menu button (used for *Settings* and *Load Game*).
- `&"DangerButton"` — Crimson/destructive button (used for *Quit* and *Delete*).
:::

::: info Optional: Multi-Language Button Text
If you type `"MENU_CREDITS"` instead of `"Credits"` as the button text and add a `MENU_CREDITS` row to `addons/game_shell/localization/translations.csv`, Godot will translate your new button automatically whenever the player switches languages!
:::

---

## Method C: Build a 100% Visual Drag-and-Drop `.tscn` Main Menu

Prefer designing your Main Menu **completely visually** in Godot's 2D Viewport by dragging `Button`, `VBoxContainer`, and `TextureRect` nodes around by hand? You can!

1. Click **Scene → New Scene** and choose **User Interface (`Control`)** as the root node. Name it `MyCustomMainMenu` and save it as `res://my_custom_main_menu.tscn`.
2. Add a **`MenuBackground`** node as the first child (**+ Add Child Node → search `MenuBackground`**) so your custom scene gets GameShell's animated background art & shaders automatically.
3. Add any standard Godot `PanelContainer`, `Label`, and `Button` nodes you want anywhere on screen.
   - In the **Inspector** for each `Button` or `PanelContainer`, scroll down to **Theme → Theme Type Variation** and type `PrimaryButton`, `SecondaryButton`, `DangerButton`, `CardPanel`, or `ModalPanel` to give them GameShell's art!
4. Attach a tiny script to `MyCustomMainMenu` (`Right-click root node → Attach Script`) so GameShell applies themes, UI sounds, and Arabic RTL mirroring to your visual scene automatically:
   ```gdscript
   extends Control

   func _ready() -> void:
       GameShell.set_pause_enabled(false)
       GameShell.register_managed_root(self)

   func _exit_tree() -> void:
       GameShell.unregister_managed_root(self)

   # Connect your visual Buttons' pressed() signals in the Node -> Signals dock to these:
   func _on_play_button_pressed() -> void:
       GameShell.start_new_game()

   func _on_settings_button_pressed() -> void:
       GameShell.open_settings()

   func _on_load_button_pressed() -> void:
       GameShell.open_save_slots("LOAD")

   func _on_quit_button_pressed() -> void:
       get_tree().quit()
   ```
5. Finally, open `res://addons/game_shell/resources/default_menu_config.tres`, click the folder icon next to **Main Menu Scene**, and pick `res://my_custom_main_menu.tscn`! Now even clicking *Return to Main Menu* from the Pause Menu will return to **your** visual scene.

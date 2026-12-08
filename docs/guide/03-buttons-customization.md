# 03. Adding, Removing & Drag-and-Drop Menu Buttons

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 100% No Code (Inspector & 2D Viewport)</span>

Every game needs different menu buttons:
- An arcade or roguelike game might only want **New Game**, **Settings**, and **Quit** (no Save/Load slots).
- Before shipping, you will want to **hide the Top Demo Switcher Bar** and the **UI Showcase** button.
- You might want to add **Credits**, **Level Select**, or **Join Our Discord**—or design a **100% freeform drag-and-drop `.tscn` Main Menu** in Godot's 2D Viewport!

All **three** methods below require **zero lines of code**.

---

## Method A: Hide Built-In Bars & Buttons with Checkboxes (0 Code)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

![Before vs After Unchecking 3 Checkboxes in MenuConfig](/images/ig_03_before_after_clean_menu.png)

1. In the **FileSystem** dock, double-click `res://addons/game_shell/resources/default_menu_config.tres` (or your root `res://menu_config.tres`).
2. In the **Inspector** dock on the right, look under **Menu Buttons & Visibility**:

![Zero-Code Button & Tab Visibility Checkboxes in MenuConfig](/images/ed_05_menu_config_toggles.png)

| Inspector Checkbox | What Unchecking (`Off`) Does |
| :--- | :--- |
| **Show Main Menu Demo Bar** | Hides the top header bar (Theme Preset pills, Language dropdown, and Portrait toggle) on the Main Menu. **Uncheck this before releasing your game!** |
| **Show UI Showcase Button** | Hides the **UI Showcase** button on **both** the Main Menu and the Pause Menu. **Uncheck this before releasing your game!** |
| **Show Save Load Buttons** | Hides **Continue** and **Load Game** on the Main Menu, and hides **Save Game** and **Load Game** on the Pause Menu (ideal for arcade or autosave-only games). |
| **Show Quit Button** | Hides the red **Quit** button on the Main Menu and Pause Menu (useful for iOS/Android builds; Web builds hide `Quit` automatically). |

3. Press **`Ctrl + S`** to save, then press **`F5`** to see your clean menu!

---

## Method B: Add Custom Buttons (*Credits*, *Level Select*, *Discord*) in the Inspector (0 Code)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

Want to add new buttons to the built-in Main Menu (or Pause Menu) without opening any script?

1. Open `default_menu_config.tres` (or `res://menu_config.tres`) in the **Inspector**.
2. Under **Menu Buttons & Visibility**, find **Custom Menu Buttons** (`Array[MenuCustomButton]`) and click **+ Add Element**.
3. Click `<empty>` on the new slot and choose **New MenuCustomButton**, then click it to expand its visual fields:
   - **Text:** Type `"Credits"` (or type a translation key like `"MENU_CREDITS"` from `translations.csv` for automatic multi-language support!).
   - **Button Style:** Choose **`SecondaryButton`** (standard), **`PrimaryButton`** (hero highlight), or **`DangerButton`** (red accent).
   - **To open a Godot scene (e.g., Credits or Level Select):** Click the folder icon next to **Target Scene** and pick `res://screens/credits_screen.tscn` (plus your preferred **Transition Style** and **Show Loading Screen** checkbox).
   - **To open an external link (e.g., Discord or Steam Wishlist):** Paste `"https://discord.gg/your-invite"` into **External Url**.
   - **Where should it appear?** Check **Show On Main Menu** (`On`), **Show On Pause Menu** (`On`), or both!
   - **Sfx Role:** Leave on `click`, or pick `back`, `tab_switch`, `error`, or `silent`.
4. Press **`Ctrl + S`**! Your button automatically adopts the active theme's art, plays hover/click SFX, resizes in `9:16` Portrait mode, and works with gamepads.

---

## Method C: Build a 100% Freeform Drag-and-Drop `.tscn` Menu in Godot's 2D Viewport (0 Code!)

<span class="gs-badge gs-nocode">🟢 No Code (2D Scene Editor Drag-and-Drop)</span>

Prefer dragging buttons, logos, and animated characters around **by hand on Godot's 2D Canvas**—completely outside `addons/game_shell/` so addon updates never touch your UI? GameShell includes two visual nodes built specifically for this: **`ManagedMenuRoot`** and **`GameShellActionButton`**.

1. Click **Scene → New Scene**, click **Other Node**, search **`ManagedMenuRoot`**, and click **Create**.
   - Set its **Layout → Anchors Preset** at the top of the 2D toolbar to **Full Rect**.
   - In the **Inspector**, set **Pause Behavior** to **`Disable Pause (Title / Cutscene / Game Over)`**.
   - Save the scene in your own folder, e.g. `res://ui/my_main_menu.tscn`.
2. *(Optional Animated Background)* Click **+ Add Child Node**, search **`MenuBackground`**, and click **Create** to pull in your active theme's background art and atmosphere shader automatically.
3. Add **`GameShellActionButton`** nodes (**+ Add Child Node → search `GameShellActionButton`**) anywhere in your 2D Viewport—inside a `VBoxContainer`, `HBoxContainer`, or positioned freely by hand!
4. Select each **`GameShellActionButton`** and pick what it does from the **Inspector → Action** dropdown:
   - **`Start New Game`** *(set `Button Style = PrimaryButton`)*
   - **`Continue Latest Save`** *(automatically hides itself when no save files exist!)*
   - **`Open Load Slots`** / **`Open Settings`** *(set `Button Style = SecondaryButton`)*
   - **`Change Scene`** *(pick any `.tscn` file such as `res://ui/credits.tscn` in `Target Scene`!)*
   - **`Open External URL`** *(paste your Steam / Discord link in `External Url`)*
   - **`Quit Game`** *(set `Button Style = DangerButton`—automatically hides itself on HTML5 Web builds!)*
5. **Enable Gamepad / Steam Deck D-Pad Focus (1 Click):** Select your root **`ManagedMenuRoot`** node, click **Assign…** next to **Initial Focus Node** in the Inspector, and pick your *Play / New Game* button!
6. Finally, open `default_menu_config.tres` (or `res://menu_config.tres`), click the folder icon next to **Main Menu Scene**, and select `res://ui/my_main_menu.tscn`.

Press **`F5`**—your hand-crafted visual scene automatically receives GameShell's 9-slice theme textures, all 10 UI hover/click sounds, gamepad focus, and Arabic RTL mirroring with **zero lines of GDScript**!

::: info Optional: Prefer Wiring a Custom Callback in GDScript?
On any `Button` inside a `ManagedMenuRoot` (or inside `main_menu.gd`), you can still connect its `pressed` signal normally in GDScript and call `GameShell.start_new_game()`, `GameShell.open_settings()`, `GameShell.open_save_slots("LOAD")`, or `GameShell.change_scene("res://levels/hub.tscn")`.
:::

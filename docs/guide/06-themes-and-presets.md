# 06. Changing, Locking & Creating Visual Themes

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-pro">Pro: 5 Genre Presets</span> <span class="gs-badge gs-nocode">🟢 No Code</span>

In GameShell, a **Theme Preset** (`MenuPreset`) is much more than just colors—changing a single preset swaps the **9-slice UI button/panel textures, typography fonts, color palette, animated background art & shader, default scene transition, looping menu music, and all 10 UI sound effects** at once!

![All 5 Built-In Genre Presets](/images/ig_07_five_themes_showcase.png)

| Preset ID | Included In | Visual Style & Default Transition |
| :--- | :---: | :--- |
| **`casual`** | <span class="gs-badge gs-lite">Lite + Pro</span> | Glossy sky-island candy pills, `Fredoka` + `Nunito` fonts, `&"bubble_iris"` transition |
| **`storybook`** | <span class="gs-badge gs-pro">Pro</span> | Warm fairytale parchment & ink woodland, `Fraunces` + `Nunito`, `&"page_curl"` transition |
| **`horror`** | <span class="gs-badge gs-pro">Pro</span> | Distressed slate, VHS scanlines & analog dread, `CaveatBrush` + `SpecialElite`, `&"horror_static"` |
| **`fantasy`** | <span class="gs-badge gs-pro">Pro</span> | Obsidian & gilded runic stone + arcane embers, `Lora` serif, `&"arcane_wipe"` |
| **`action`** | <span class="gs-badge gs-pro">Pro</span> | Tactical carbon HUD & neon amber/crimson sparks, `Teko` + `Rajdhani`, `&"diagonal_slash"` |

---

## Task 1: Change Your Game's Default Theme (0 Lines of Code)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

1. In the **FileSystem** dock, double-click `res://addons/game_shell/resources/default_menu_config.tres`.
2. In the **Inspector** under **Scenes & Boot → Default Preset Id**, type the exact lowercase ID of the theme you want:
   - `casual`
   - `storybook` *(Pro)*
   - `horror` *(Pro)*
   - `fantasy` *(Pro)*
   - `action` *(Pro)*
3. Save with **`Ctrl + S`**.

![Selecting Default Preset Id in default_menu_config.tres](/images/ed_04_menu_config_scenes.png)

::: warning Why Did My Previous Theme Still Load When I Pressed F5?
Remember: GameShell remembers the last theme you picked in `user://settings.cfg`! If you previously clicked another theme while testing, click **Settings → Reset Defaults** once in-game (or lock your game to a single preset in Task 2 below) so your new `Default Preset Id` takes over immediately.
:::

---

## Task 2: Lock Your Shipped Game to One Theme (0 Lines of Code)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

Most commercial games ship with **one** signature look and don't want players switching UI skins in Settings (and don't want unused theme music/textures taking up download size!):

1. Open `res://addons/game_shell/resources/default_menu_config.tres` in the **Inspector**.
2. Uncheck **Menu Buttons & Visibility → Show Main Menu Demo Bar**.
3. Uncheck **Settings Menu Tabs & Options → Show Theme Selector In Settings**.
4. *(Optional — Reduce Export Size)* Expand **Scenes & Boot → Presets** (`Array[MenuPreset]`), remove the 4 presets you aren't using with the trash-can icon so only your chosen preset remains, and delete the unused folders inside `res://addons/game_shell/presets/`.
5. Save with **`Ctrl + S`**.

---

## Task 3: Switch Themes Live From Gameplay Code (1 Line)

Want your game's Pause Menu and HUD to dynamically transform from *Whimsical Storybook* into *Survival Horror* after a plot twist in Chapter 3? Call one function anywhere in GDScript:

```gdscript
GameShell.apply_preset(&"horror")
```

- Pass `persist_setting = false` and `play_bgm = false` if you want to switch the UI visuals during gameplay **without** starting menu background music:
  ```gdscript
  GameShell.apply_preset(&"horror", true, false)
  ```

---

## Task 4: Create Your Own Custom Visual Theme Manually

<span class="gs-badge gs-nocode">🟢 No Code (Duplicate & Edit in Inspector)</span>

Want to reskin GameShell with your own painted UI boxes, colors, and fonts without writing a builder script? The fastest beginner way is **duplicating the closest built-in preset**:

1. In Godot's **FileSystem** dock, expand `res://addons/game_shell/presets/`.
2. **Right-click** the `casual` folder (or whichever Pro preset matches your layout best) → **Duplicate…** and name the new folder `my_game`.
3. Expand `res://addons/game_shell/presets/my_game/`:
   - Rename `casual_preset.tres` → `my_game_preset.tres`
   - Rename `casual_theme.tres` → `my_game_theme.tres`
   - Rename `casual_sfx_bank.tres` → `my_game_sfx_bank.tres`
4. Double-click **`my_game_preset.tres`** to open it in the **Inspector**:
   - Change **Preset Id** at the top to `my_game`.
   - Under **Palette**, pick your brand colors (`Primary Color`, `Secondary Color`, `Accent Color`, `Text Color`, `Pause Tint Color`, `Transition Fill Color`).
   - Double-click **`my_game_theme.tres`** to open Godot's **Visual Theme Editor** at the bottom of the screen! Here you can replace fonts, font sizes, and 9-slice `StyleBoxTexture` PNG margins for `PrimaryButton`, `SecondaryButton`, `DangerButton`, `CardPanel`, and `ModalPanel` visually.
5. Finally, open `res://addons/game_shell/resources/default_menu_config.tres`:
   - Expand **Presets**, click **+ Add Element**, and drag `my_game_preset.tres` into the new slot.
   - Change **Default Preset Id** to `my_game` and press **`Ctrl + S`**!

# 06. Changing, Locking & Creating Visual Themes

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-pro">Pro: 5 Genre Presets</span> <span class="gs-badge gs-nocode">🟢 No Code (Inspector & Visual Theme Editor)</span>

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

1. In the **FileSystem** dock, double-click `res://addons/game_shell/resources/default_menu_config.tres` (or `res://menu_config.tres`).
2. In the **Inspector** under **Scenes & Boot → Default Preset Id**, type the exact lowercase ID of the theme you want:
   - `casual`
   - `storybook` *(Pro)*
   - `horror` *(Pro)*
   - `fantasy` *(Pro)*
   - `action` *(Pro)*
3. Save with **`Ctrl + S`**.

![Selecting Default Preset Id in default_menu_config.tres](/images/ed_04_menu_config_scenes.png)

::: warning Why Did My Previous Theme Still Load When I Pressed F5?
GameShell remembers the last theme you picked in `user://settings.cfg`! Click **Settings → Reset Defaults** once in-game (twice to confirm) so your new `Default Preset Id` takes over immediately.
:::

---

## Task 2: Lock Your Shipped Game to One Theme (0 Lines of Code)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

Most commercial games ship with **one** signature look and don't want players switching UI skins in Settings (and don't want unused theme music/textures taking up download size!):

1. Open `default_menu_config.tres` (or `res://menu_config.tres`) in the **Inspector**.
2. Uncheck **Menu Buttons & Visibility → Show Main Menu Demo Bar**.
3. Uncheck **Settings Menu Tabs & Options → Show Theme Selector In Settings**.
4. *(Optional — Shrink Export Download Size)* Expand **Scenes & Boot → Presets** (`Array[MenuPreset]`), remove the presets you aren't using with the trash-can icon, and delete their unused folders inside `res://addons/game_shell/presets/`.
5. Save with **`Ctrl + S`**.

---

## Task 3: Switch Themes Per Level Visually (or From 1 Line of Code)

Want your game's Pause Menu and HUD to dynamically transform from *Whimsical Storybook* into *Survival Horror* when the player enters a haunted dungeon level?

- **Visual Node Way (0 Code):** Select the **`GameShellSceneConfig`** node inside your dungeon `.tscn` scene and type **`horror`** into **Preset Override Id** in the Inspector!
- **GDScript Way (1 Line):** Call `GameShell.apply_preset(&"horror", false, false)` anywhere in code (`play_bgm = false` switches UI visuals without starting menu background music).

---

## Task 4: Create Your Own Custom Visual Theme in Godot's Theme Editor (0 Code)

<span class="gs-badge gs-nocode">🟢 No Code (Duplicate & Edit Visually)</span>

Want to reskin GameShell with your own painted UI boxes, colors, and fonts without running a builder script? Duplicate the closest preset into your own project folder (outside `addons/game_shell/` so addon updates never touch it!):

1. In Godot's **FileSystem** dock, expand `res://addons/game_shell/presets/`.
2. **Right-click** the `casual` folder (or whichever Pro preset matches your layout best) → **Duplicate…** and save/move it to `res://themes/my_game/`.
3. Inside `res://themes/my_game/`, rename:
   - `casual_preset.tres` → `my_game_preset.tres`
   - `casual_theme.tres` → `my_game_theme.tres`
   - `casual_sfx_bank.tres` → `my_game_sfx_bank.tres`
4. Double-click **`my_game_preset.tres`** in the **Inspector**:
   - Change **Preset Id** to `my_game`, and drag `my_game_theme.tres` and `my_game_sfx_bank.tres` onto **Ui Theme** and **Sfx Bank**.
   - Under **Palette**, pick your brand colors (`Primary Color`, `Secondary Color`, `Accent Color`, `Text Color`, `Pause Tint Color`, `Transition Fill Color`).
5. Double-click **`my_game_theme.tres`** to open Godot's **Visual Theme Editor** at the bottom of the screen! Click any type (`PrimaryButton`, `SecondaryButton`, `DangerButton`, `CardPanel`, `ModalPanel`), click its `StyleBoxTexture`, and drag the yellow **9-Slice Texture Margin lines** visually!
6. Register `my_game_preset.tres` inside `default_menu_config.tres` (or `res://menu_config.tres`) → **Presets**, set **Default Preset Id** to `my_game`, and press **`Ctrl + S`**.

---

## Task 5: 2D Artist Sprite Dimensions & 9-Slice Margin Cheat-Sheet

Handing sprite specs to a 2D artist painting custom PNGs in **Aseprite, Photoshop, Procreate, or Illustrator** (or feeding assets into Pro's `tools/build_presets.gd`)? Use these exact pixel sizes so every button, panel, and mobile control scales razor-sharp without stretching corners:

| UI Asset / Sprite | Recommended PNG Size | 9-Slice `Texture Margins` (L / T / R / B) | Where It Is Used |
| :--- | :---: | :---: | :--- |
| **Menu Backdrop (`bg_<id>.png`)** | `1920 × 1080` px | Full bleed (cover-scaled) | `MenuPreset → Background Texture` |
| **Modal Panel (`modal_panel.png`)** | `384 × 384` px | `40`–`56` px all sides | Main Menu button box, Pause, Settings, Save Browser (`ModalPanel`) |
| **Card Panel (`card_panel.png`)** | `320 × 320` px | `28`–`40` px all sides | Title card, Save slot cards, Showcase cards (`CardPanel`) |
| **Action Buttons (`btn_primary/secondary/danger*.png`)** | `260 × 58` px | `24` px Left/Right, `18` px Top/Bottom | `PrimaryButton`, `SecondaryButton`, `DangerButton` (`normal`, `hover`, `pressed`, `focus`, `disabled`) |
| **Square Icon Button (`btn_icon*.png`)** | `58 × 58` px | `16` px all sides | Compact square icon buttons (`IconButton`) |
| **Tab Header (`tab_selected / tab_unselected.png`)** | `240 × 52` px | `22` px Left/Right, `16` px Top/Bottom | `SettingsMenu` top tabs (`TabContainer` / `TabBar`) |
| **Dropdown Box (`option_normal / hover / focus.png`)** | `220 × 48` px | `20` px Left/Right, `14` px Top/Bottom | Language, Resolution & Mode selectors (`OptionButton`) |
| **Keybind Keycap (`keycap_normal / active.png`)** | `110 × 46` px | `16` px Left/Right, `14` px Top/Bottom | `InputRemapButton` keycaps (`KeycapButton`) |
| **Horizontal Progress (`progress_track / fill.png`)** | `260 × 30` px | `14` px Left/Right, `10` px Top/Bottom | Loading bar & HUD bars (`ProgressBar`) |
| **Sliders (`slider_h_*` / `slider_grabber*.png`)** | `180 × 22` / `40 × 40` px | Track: `10` px L/R; Grabber: centered | Volume, UI Scale & Touch sliders (`HSlider` / `VSlider`) |
| **Radial Rings (`circular_ring_under / progress.png`)** | `256 × 256` px | Centered square `1:1` ring | `CircularProgressBar` (`MenuPreset → Custom Control Textures`) |
| **Virtual Joystick (`joystick_base / knob.png`)** | `256 × 256` / `116 × 116` px | Centered `1:1` circles | `TouchControlsHUD` & `MenuVirtualJoystick` |
| **Crest Emblem & Divider (`emblem` / `divider_gem`)** | `236 × 236` / `64 × 28` px | Centered ornament | Splash / empty save watermark & Settings divider ornament |
| **Checkboxes, Pill Toggles & Arrows (`icons/*.svg`)** | Vector `.svg` (`24`–`56` px) | Crisp vector scaling (`_rtl` mirrored variants for toggles) | `CheckBox`, `CheckButton`, `OptionButton`, `PopupMenu`, `LineEdit` |

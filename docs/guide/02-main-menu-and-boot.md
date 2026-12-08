# 02. Main Menu, Repositioning, PNG Logo & Connecting Your First Level

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

Now that GameShell is enabled, let's connect **your first playable level**, customize or turn off the **Splash Screen**, set your game's **Title or transparent `.png` Logo**, and **visually position the Main Menu** so it frames your background artwork cleanly—all without writing a single line of code.

---

## Understanding the Main Menu Layout

![Annotated GameShell Main Menu](/images/ig_02_main_menu_overview.png)

1. **Top Demo Switcher Bar:** Lets you preview themes, languages, and `9:16` Portrait mode live. *(Uncheck one box to hide it before shipping—see [Chapter 03](./03-buttons-customization.md).)*
2. **Title / Logo Card:** Displays your game's title (`APP_TITLE`), subtitle (`APP_SUBTITLE`), or a custom transparent `.png` **Game Logo** (and can be hidden completely if your logo is already painted into the background art).
3. **Action Button Panel:**
   - **Continue** appears automatically **only when at least one save slot exists**.
   - **New Game** launches the level you pick in `First Gameplay Scene`.
   - **Load Game**, **UI Showcase**, **Settings**, and **Quit** open their built-in screens automatically (`Quit` hides itself automatically on Web builds).

::: info Why Does `main_menu.tscn` Look Blank If I Open It in Godot's 2D Viewport?
GameShell's built-in screens (`main_menu.tscn`, `pause_menu.tscn`, `settings_menu.tscn`) build their containers dynamically at runtime so they can automatically reflow between **`16:9` Desktop Landscape** and **`9:16` Mobile Portrait** and mirror cleanly for **Arabic Right-to-Left (`RTL`)**.
- **To reposition, dock, or nudge the built-in Main Menu visually:** Use the **Inspector dropdowns & offset sliders** in **Step 5** below!
- **Want 100% freeform 2D Canvas drag-and-drop placement instead?** See **[Chapter 03 → Method C](./03-buttons-customization.md)** to drag `GameShellActionButton` nodes anywhere on screen by hand with zero scripts!
:::

---

## Step 1: Choose What Opens When Your Game Boots (`F5`)

You have two built-in boot scenes to choose from:

- **Option A (Recommended):** `res://addons/game_shell/screens/splash_screen.tscn` — Plays a smooth logo card fade-in (skippable with any key, mouse click, tap, or controller button), then transitions into the Main Menu.
- **Option B (Instant Main Menu):** `res://addons/game_shell/screens/main_menu.tscn` — Skips the splash screen and opens the Main Menu immediately.

To set your boot scene:
1. In the **FileSystem** dock (bottom-left), navigate to `res://addons/game_shell/screens/`.
2. **Right-click** `splash_screen.tscn` (or `main_menu.tscn`) and click **Set as Main Scene**.

---

## Step 2: Connect Your First Gameplay Level (`First Gameplay Scene`)

Next, tell GameShell which scene to load when the player clicks **New Game**:

1. In the **FileSystem** dock, open `res://addons/game_shell/resources/` and **double-click `default_menu_config.tres`**.
   *(Tip: You can also duplicate `default_menu_config.tres` to **`res://menu_config.tres`** at the root of your project—GameShell automatically loads `res://menu_config.tres` first so future addon updates never overwrite your settings!)*
2. Look at the **Inspector** dock on the right under **Scenes & Boot**.
3. Next to **First Gameplay Scene**, click the **folder icon** and select your game's starting level (for example, `res://levels/level_01.tscn`).
4. Press **`Ctrl + S`** (`Cmd + S` on macOS) to save.

![Configuring First Gameplay Scene and Splash Settings in default_menu_config.tres](/images/ed_04_menu_config_scenes.png)

---

## Step 3: Customize or Turn Off the Splash Screen

While `default_menu_config.tres` (or `res://menu_config.tres`) is open in the **Inspector**, look at the three splash settings right below **Main Menu Scene**:

![GameShell Boot Splash Screen](/images/ig_01_splash_screen.png)

- **Splash Enabled (`On` / `Off`):** Uncheck this box to skip the splash sequence completely—even if `splash_screen.tscn` is still set as your Main Scene!
- **Splash Skippable (`On` / `Off`):** Leave checked so players can press any key, click, tap, or press a gamepad button to jump straight to the Main Menu.
- **Adding Extra Studio / Publisher Slides (`Splash Slides`):**
  1. Click `Array[Dictionary] (size 0)` next to **Splash Slides** in the Inspector and click **+ Add Element**.
  2. Inside the new Dictionary, add keys for `"presenter"` (e.g., `"A Game By"`), `"title"` (e.g., `"Pixel Forge Studio"`), `"icon"` (e.g., `"res://my_logo.png"`), and `"hold"` (seconds, e.g., `1.8`).
  3. Save with **`Ctrl + S`**.

---

## Step 4: Change Your Game's Title & Subtitle Text (No Code)

1. Open `addons/game_shell/localization/translations.csv` in **LibreOffice Calc, Excel, Google Sheets, VS Code, or Notepad** (save as UTF-8 CSV).
2. Find the top rows `APP_TITLE`, `APP_SUBTITLE`, and `SPLASH_PRESENTING`:
   ```csv
   keys,en,ar,es,ja
   APP_TITLE,My Awesome RPG,لعبتي الرائعة,Mi Gran RPG,マイ・オーサムRPG
   APP_SUBTITLE,Chapter I: The Lost Citadel,الفصل الأول,Capítulo I,第一章
   SPLASH_PRESENTING,Pixel Forge Presents,تقدم لكم,Presenta,プレゼンツ
   ```
3. Edit the text and save—Godot re-imports `translations.csv` automatically!

---

## Step 5: Visually Reposition the Main Menu & Add a PNG Game Logo (0 Code)

Does your background illustration feature your main character standing on the **right side** of the screen—or did your artist paint a **transparent `.png` Game Logo**?

Open `default_menu_config.tres` (or `res://menu_config.tres`) in the **Inspector** and expand **Main Menu Layout & Branding**:

| Inspector Property | Visual Effect (0 Code) |
| :--- | :--- |
| **Main Menu Layout** | Pick from 5 presets in the dropdown:<br>• **Split (Title Left / Buttons Right)** *(Default)*<br>• **Split (Buttons Left / Title Right)** — Moves buttons to the left so right-side character art stays uncovered!<br>• **Centered Stack** — Classic centered Logo/Title on top with Buttons centered underneath.<br>• **Left Docked Stack** — *Hollow Knight / Visual Novel* left column (Logo + Buttons stacked on the left, leaving 65% of the right canvas open).<br>• **Right Docked Stack** — Logo + Buttons stacked cleanly on the right. |
| **Main Menu Vertical Align** | Dock the menu toward the **Top**, **Center** *(default)*, or **Bottom** of the screen. |
| **Main Menu Offset (`X, Y`)** | Fine-tune the pixel position (e.g., `X = -30, Y = 20` nudges the layout 30 px left and 20 px down) to frame your painting! |
| **Main Menu Panel Width** | Drag the slider (`280`–`820` px, default `446`) to make the button box narrower or wider. |
| **Show Main Menu Title Card** | Uncheck (`Off`) if your game's logo is already painted directly into your background PNG! *(In Split modes, the button box stays docked on its side cleanly.)* |
| **Show Title Card Backdrop** | Uncheck (`Off`) to remove the panel box behind your Title / Logo so your logo floats directly over the background art! |
| **Main Menu Logo Texture** | Drag and drop your transparent `.png` or `.svg` Game Logo here! Adjust **Main Menu Logo Max Size** (`480 × 180` default) and check **Hide Text Title When Logo Set** (`On`) if your PNG already contains the game's name. |

Press **`Ctrl + S`** and hit **`F5`** to preview your layout—every option above also adapts cleanly so `9:16` Portrait phones never overflow!

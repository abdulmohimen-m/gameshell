# 02. Main Menu, Splash Screen & Connecting Your First Level

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

Now that GameShell is enabled, let's make your project boot into the **Splash Screen** (or straight into the **Main Menu**), launch **your own gameplay level** when the player clicks **New Game**, and display **your game's Title and Subtitle**.

---

## Understanding the Main Menu Layout

![Annotated GameShell Main Menu](/images/ig_02_main_menu_overview.png)

1. **Top Demo Switcher Bar:** Lets you preview themes, languages, and `9:16` Portrait mode live. *(You can hide this with one checkbox before releasing your game—see [Chapter 03](./03-buttons-customization.md).)*
2. **Title & Subtitle Card:** Displays your game's title (`APP_TITLE`), subtitle (`APP_SUBTITLE`), and optional tagline.
3. **Action Button Stack:**
   - **Continue** appears automatically **only when at least one save slot exists** (and hides automatically when no saves exist yet).
   - **New Game** launches the level you pick in `First Gameplay Scene`.
   - **Load Game**, **UI Showcase**, **Settings**, and **Quit** open their built-in screens automatically (`Quit` hides itself automatically on Web builds).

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
2. Look at the **Inspector** dock on the right side of Godot under **Scenes & Boot**.
3. Next to **First Gameplay Scene**, click the **folder icon** and select your game's starting level (for example, `res://levels/level_01.tscn`).
4. Press **`Ctrl + S`** (`Cmd + S` on macOS) to save `default_menu_config.tres`.

![Configuring First Gameplay Scene and Splash Settings in default_menu_config.tres](/images/ed_04_menu_config_scenes.png)

---

## Step 3: Customize or Turn Off the Splash Screen

While `default_menu_config.tres` is open in the **Inspector**, look at the three splash settings right below **Main Menu Scene**:

![GameShell Boot Splash Screen](/images/ig_01_splash_screen.png)

- **Splash Enabled (`On` / `Off`):** Uncheck this box to skip the splash sequence completely—even if `splash_screen.tscn` is still set as your Main Scene!
- **Splash Skippable (`On` / `Off`):** Leave checked so players can press any key, click, tap, or press a gamepad button to jump straight to the Main Menu. Uncheck if you want the logo to finish playing every time.
- **Adding Extra Studio / Publisher Slides (`Splash Slides`):**
  1. Click `Array[Dictionary] (size 0)` next to **Splash Slides** in the Inspector and click **+ Add Element**.
  2. Inside the new Dictionary, add keys for `"presenter"` (e.g., `"A Game By"`), `"title"` (e.g., `"Pixel Forge Studio"`), `"icon"` (e.g., `"res://my_logo.png"`), and `"hold"` (seconds, e.g., `1.8`).
  3. Save with **`Ctrl + S`**.

---

## Step 4: Change Your Game's Title & Subtitle Text (No Code)

GameShell reads all menu labels from a plain spreadsheet file so your game is ready for multiple languages from day one:

1. Open `addons/game_shell/localization/translations.csv` in **LibreOffice Calc, Excel, Google Sheets, VS Code, or Notepad** (save as UTF-8 CSV).
2. Find the top rows `APP_TITLE`, `APP_SUBTITLE`, and `SPLASH_PRESENTING`:
   ```csv
   keys,en,ar,es,ja
   APP_TITLE,My Awesome RPG,لعبتي الرائعة,Mi Gran RPG,マイ・オーサムRPG
   APP_SUBTITLE,Chapter I: The Lost Citadel,الفصل الأول,Capítulo I,第一章
   SPLASH_PRESENTING,Pixel Forge Presents,تقدم لكم,Presenta,プレゼンツ
   ```
3. Edit the English (`en`) column (and any other languages you use—or leave the other columns matching your title) and save the file.
4. Click back into the Godot Editor window—Godot re-imports `translations.csv` automatically!

---

## Press F5 to Test It!

Press **`F5`** (*Run Project*):
1. Your **Splash Screen** fades in with your new title (click or press `Space` to skip).
2. Your **Main Menu** appears with your updated Title & Subtitle.
3. Click **New Game**—GameShell plays the transition + loading screen and drops you straight into your gameplay level!

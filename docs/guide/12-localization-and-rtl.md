# 12. Multi-Language Localization, Fonts & Automatic Arabic RTL

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 No Code (Spreadsheet + Inspector)</span>

GameShell ships translated into **4 languages** out of the box—**English (`en`), Arabic (`ar`), Spanish (`es`), and Japanese (`ja`)**—including bundled open-source fallback fonts (`NotoSansArabic` and `NotoSansJP`) and **automatic Right-to-Left (`RTL`) layout mirroring** whenever Arabic (or Hebrew/Persian/Urdu) is selected!

![Automatic Arabic RTL Layout Mirroring and Japanese CJK Font Support](/images/ig_12_localization_rtl_cjk.png)

---

## Task 1: Edit Existing Text or Add Your Own Translation Keys (0 Code)

<span class="gs-badge gs-nocode">🟢 No Code (Spreadsheet Only)</span>

1. Open `addons/game_shell/localization/translations.csv` in **Google Sheets, LibreOffice Calc, Excel, or VS Code** (always save as **UTF-8 Comma-Separated `.csv`**).
2. Each row starts with a unique uppercase key (`keys`), followed by one column per language (`en,ar,es,ja`):
   ```csv
   keys,en,ar,es,ja
   HUD_QUEST_COMPLETE,Quest Complete!,اكتملت المهمة!,¡Misión completada!,クエスト完了！
   HUD_GOLD_COINS,Gold Coins,عملات ذهبية,Monedas de oro,ゴールド
   ```
3. To use your new key on **any** `Label` or `Button` in Godot, simply type `HUD_QUEST_COMPLETE` into the node's **Text** property in the Inspector! Godot's `TranslationServer` automatically displays the translated text for the active language.

---

## Task 2: Remove Languages You Don't Support (0 Code)

Shipping your game in **English and Spanish only**? You don't need to edit any scripts to remove unused languages from the Main Menu and Settings Menu dropdowns:

1. Open `res://addons/game_shell/resources/default_menu_config.tres` in the **Inspector**.
2. Scroll down to **Saves & Localization → Supported Locales** (`PackedStringArray`).
3. Delete the language codes you don't need (for example, keep only `en` and `es`).
4. Press **`Ctrl + S`** to save—both the Main Menu language bar and **Settings → Language** will immediately list only English and Spanish!

---

## Task 3: Add a Brand-New Language (e.g., French `fr` or German `de` — 0 Code)

1. Open `addons/game_shell/localization/translations.csv` and add a new column header (`fr` or `de`) at the end of row 1:
   ```csv
   keys,en,ar,es,ja,fr
   MENU_PLAY,New Game,لعبة جديدة,Nueva partida,ニューゲーム,Nouvelle Partie
   ```
2. Fill in the `fr` column for your rows and save the CSV (Godot will generate `translations.fr.translation` automatically!).
3. Open `res://addons/game_shell/resources/default_menu_config.tres` in the **Inspector** → **Supported Locales**, click **+ Add Element**, and type `fr`.
4. *(Optional Friendly Label)* If you want `"Français"` instead of `"FR"` in the dropdown, add `{"code": "fr", "label": "Français"}` to `LANG_OPTIONS` in `main_menu.gd` and `LOCALES` in `settings_menu.gd`.

---

## Task 4: How Automatic Right-to-Left (RTL) Mirroring Works

In Arabic (`ar`), Hebrew (`he`), Persian (`fa`), and Urdu (`ur`), players read from **right to left**—meaning labels align right, `HBoxContainer` rows reverse order so labels sit on the right and sliders/dropdowns sit on the left, and checkboxes mirror cleanly.

GameShell's `LocalizationService` handles this automatically:
- Whenever `GameShell.set_language("ar")` is called, GameShell switches every registered menu root (`MainMenu`, `SettingsMenu`, `SaveSlotsMenu`, `PauseMenu`, `LoadingScreen`, plus any custom scene where you called `GameShell.register_managed_root(self)`) to `Control.LAYOUT_DIRECTION_RTL`.
- Switching back to `"en"`, `"es"`, or `"ja"` restores `Control.LAYOUT_DIRECTION_LTR` instantly—no scene reload required!
- Using a custom Latin display font on a new theme? Add `res://addons/game_shell/assets/fonts/NotoSansArabic.ttf` and `NotoSansJP.otf` into your font's **Fallbacks** array in the Godot Inspector so Arabic and Japanese characters never render as blank `□` boxes!

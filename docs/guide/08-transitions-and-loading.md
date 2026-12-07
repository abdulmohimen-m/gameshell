# 08. Scene Transitions & Loading Screens

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-pro">Pro: 6 Shaders & Video Stingers</span> <span class="gs-badge gs-nocode">🟢 No Code</span> <span class="gs-badge gs-snippet">🟡 1-Line GDScript</span>

Whenever a player starts a new game, loads a save, returns to the Main Menu, or walks through a portal into Level 2, GameShell handles **both** the screen transition animation and background multi-threaded scene loading so your game never stutters or shows a frozen white window.

![Threaded Loading Screen and Scene Transition Overlay](/images/ig_08_loading_and_transitions.png)

---

## Built-In Scene Transition Styles

| Transition ID | Included In | Visual Effect |
| :--- | :---: | :--- |
| **`fade`** | <span class="gs-badge gs-lite">Lite + Pro</span> | Clean universal fade to `Transition Fill Color` *(also used automatically when **Reduce Motion** is enabled)* |
| **`bubble_iris`** | <span class="gs-badge gs-lite">Lite + Pro</span> | Bouncy cloud/circle iris wipe (*Casual* default) |
| **`page_curl`** | <span class="gs-badge gs-pro">Pro</span> | Turning fairytale parchment page stinger + diagonal curl shader (*Storybook* default) |
| **`horror_static`** | <span class="gs-badge gs-pro">Pro</span> | Creeping ink/VHS analog static glitch wipe (*Horror* default) |
| **`arcane_wipe`** | <span class="gs-badge gs-pro">Pro</span> | Glowing runic astrolabe diamond iris wipe (*Fantasy* default) |
| **`diagonal_slash`** | <span class="gs-badge gs-pro">Pro</span> | High-speed `45°` tactical armor shutter slam (*Action* default) |

---

## Task 1: Change a Theme's Default Transition (0 Code)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

1. Open your active preset (`res://addons/game_shell/presets/<name>/<name>_preset.tres`) in the **Inspector**.
2. Expand **Backdrop & Transitions** (see screenshot in [Chapter 07](./07-backgrounds-and-audio.md)).
3. Change **Default Transition** to any ID from the table above (for example, `fade` or `arcane_wipe`).
4. *(Optional — Change Transition Colors)* Under **Palette**, tweak **Transition Fill Color** and **Transition Accent Color** to match your game's colors!
5. Save with **`Ctrl + S`**.

---

## Task 2: Remove `.ogv` Video Stingers (Use Pure Shaders Only — 0 Code)

By default, each preset includes pre-rendered `.ogv` chroma-keyed video stingers (`Transition Video In`, `Transition Video Out`, and `Transition Hold Texture`). If you prefer **lightweight procedural shader wipes** (or want a smaller export size):

1. Open your `<name>_preset.tres` in the **Inspector** → **Backdrop & Transitions**.
2. Click the dropdown arrow next to **Transition Video In → Clear** and **Transition Video Out → Clear**.
3. Save with **`Ctrl + S`**. GameShell automatically falls back to the crisp `.gdshader` wipe (`transition_<id>.gdshader`)!

::: info Want Zero Fancy Wipes Everywhere?
Simply set **Default Transition** to `fade` in your preset! Whenever the transition ID is `fade`, GameShell skips video stingers and plays a clean, fast color fade.
:::

---

## Task 3: Switch Levels From Doors, Portals, or Boss Triggers (1 Line)

<span class="gs-badge gs-snippet">🟡 Copy-Paste 1 Line</span>

Instead of calling Godot's raw `get_tree().change_scene_to_file(...)` (which freezes the screen while loading heavy 3D/2D assets), call **`GameShell.change_scene(...)`** anywhere in your scripts:

```gdscript
# 1. Switch to Level 2 using the active theme's default transition + Loading Screen:
GameShell.change_scene("res://levels/level_02.tscn")

# 2. Switch to a specific scene with a chosen transition AND skip the Loading Screen (great for tiny fast 2D rooms!):
GameShell.change_scene("res://levels/shop_room.tscn", &"fade", false)

# 3. Return from a Victory / Game Over screen back to the Main Menu:
GameShell.show_main_menu(&"fade")
```

Want to run code the exact moment a transition finishes? Connect to GameShell's signals:
```gdscript
GameShell.scene_transition_started.connect(func(target: String, trans_id: StringName) -> void:
	print("Leaving for: ", target)
)
GameShell.scene_transition_completed.connect(func(target: String) -> void:
	print("Arrived at: ", target)
)
```

---

## Task 4: Customize or Speed Up the Loading Screen (0 Code)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector + CSV)</span>

### Change How Long the Loading Screen Stays Visible
Small 2D scenes often finish loading in `0.02` seconds! To keep the loading screen from flashing for a single frame when `show_loading_screen = true`, GameShell holds it smoothly for **Min Loading Time (sec)**:
1. Open `res://addons/game_shell/resources/default_menu_config.tres` in the **Inspector**.
2. Drag **Scenes & Boot → Min Loading Time Sec** anywhere from `0.65` seconds down to **`0.0`** (if you only want it visible while big scenes are genuinely still loading) or up to **`2.0`** seconds so players have time to read your gameplay tips!
3. Save with **`Ctrl + S`**.

### Customize the Gameplay Tips on the Loading Screen
1. Open `addons/game_shell/localization/translations.csv`.
2. Edit `LOADING_TITLE`, `LOADING_TIP_1`, `LOADING_TIP_2`, and `LOADING_TIP_3` with hints for your own game:
   ```csv
   LOADING_TITLE,Entering the Dungeon...,جاري التحميل...,Cargando...,読み込み中...
   LOADING_TIP_1,Tip: Hold Dodge right before an attack lands to parry!,...
   LOADING_TIP_2,Tip: Campfires restore full health and save your progress.,...
   LOADING_TIP_3,Tip: Secret walls crack when struck with heavy weapons.,...
   ```
3. Save the CSV—your custom tips will rotate automatically on every load!

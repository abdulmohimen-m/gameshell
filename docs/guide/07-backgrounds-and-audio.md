# 07. Changing Backgrounds, Level Music Crossfading & UI Sound Effects

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 100% No Code (Inspector & Visual Nodes)</span>

Replacing the Main Menu's background artwork, looping title music, automatic level-music crossfades, or any of the 10 UI button sound effects requires **zero code**—just drag and drop your `.png`, `.ogv`, `.wav`, or `.ogg` files in the Godot Inspector!

---

## Part 1: Change the Menu Background Image, Video, or Shader

Every GameShell screen (`SplashScreen`, `MainMenu`, and `LoadingScreen`) uses the **`MenuBackground`** component, which layers up to 4 visual elements automatically:
1. Solid fallback `Surface Color`
2. Static `16:9` Artwork (`Background Texture`)
3. Optional Looping Video (`Background Video`) or Sprite Animation (`Background Frames`)
4. Optional Atmospheric Overlay Shader (`Background Shader` — floating dust motes, embers, bokeh, or VHS scanlines)

### Step-by-Step: Swap Your Background in the Inspector

1. Import your background image (recommended `1920 × 1080` `.png` or `.webp`) or `.ogv` Theora video into your Godot project folder.
2. In the **FileSystem** dock, open your active preset (`res://addons/game_shell/presets/<preset_name>/<preset_name>_preset.tres` or your custom preset).
3. In the **Inspector**, expand **Backdrop & Transitions**:

![Swapping Background Texture, Video, Transitions & Audio in MenuPreset](/images/ed_06_preset_backdrop_transitions.png)

- **Static painted or screenshot background:** Drag your `.png` / `.webp` onto **Background Texture**.
- **Keep or remove floating particles/shader:** Leave **Background Shader** to keep subtle floating bokeh/embers over your image, or click the dropdown arrow → **Clear** for a completely clean image.
- **Looping animated `.ogv` video background:** Drag an `.ogv` Ogg Theora file onto **Background Video**.
- **Frame-by-frame pixel art (`SpriteFrames`):** Drag a `SpriteFrames` `.tres` onto **Background Frames**—GameShell automatically cover-scales it across both `16:9` Landscape and `9:16` Portrait!
4. Press **`Ctrl + S`** to save.

::: tip Reusing `MenuBackground` Inside Your Own Visual Scenes
In any custom `Control` or `ManagedMenuRoot` scene (such as Credits or Level Select), click **+ Add Child Node → `MenuBackground`** and place it as the first child so it draws behind your buttons!
:::

---

## Part 2: Change Menu Background Music (`BGM`)

1. Import your title music (`.ogg`, `.mp3`, or `.wav`) into Godot.
   - **Making it loop seamlessly:** Select your audio file in the **FileSystem** dock, click the **Import** tab (top-left next to Scene), check **Loop** (`Loop Mode = Forward` for `.wav`), and click **Reimport**.
2. Open your active `<preset_name>_preset.tres` in the **Inspector** and expand **Audio**.
3. Drag your audio file onto **Bgm Stream** (or click **Clear** if you want a silent Main Menu).
4. *(Optional)* Have a second ambient wind/rain loop? Drag it onto **Ambience Stream**.
5. Press **`Ctrl + S`**. GameShell automatically crossfades your BGM on the `Music` bus!

---

## Part 3: Replace Any of the 10 UI Button Sound Effects (`MenuSfxBank`)

GameShell automatically wires every button, tab, checkbox, toggle, and slider in your menus to play crisp feedback sounds on the `UI_SFX` audio bus—without you connecting a single audio node by hand!

1. Open your active preset (`<preset_name>_preset.tres`) in the **Inspector** → **Audio** → click **`Sfx Bank`** (or double-click `<preset_name>_sfx_bank.tres` directly):

![Editing the 10 UI Interaction Sound Slots in MenuSfxBank](/images/ed_07_preset_sfx_bank.png)

| Slot Name | When GameShell Plays It Automatically |
| :--- | :--- |
| **`Hover`** | Mouse cursor enters a button/tab, or gamepad D-pad moves focus |
| **`Click`** | Standard button (`New Game`, `Load`, `Settings`) is pressed |
| **`Back`** | *Close*, *Back*, *Cancel*, or *Quit* button is pressed |
| **`Toggle On` / `Toggle Off`** | `CheckButton` or `CheckBox` is switched On or Off |
| **`Slider Tick`** | Volume or UI Scale `HSlider` is dragged (throttled smoothly by `Slider Cooldown Ms`) |
| **`Tab Switch`** | Player switches tabs in `TabContainer` (e.g., Audio → Display → Controls) |
| **`Pause Open` / `Pause Close`** | Player presses `Escape` to open or dismiss the Pause Menu |
| **`Error`** | Invalid action (e.g., missing save slot, or button with `Sfx Role = error`) |

2. Drag your own `.wav` or `.ogg` sounds into any slot (trim leading silence to `0 ms` so clicks feel instant!).
3. Under **Playback Tuning**, adjust **Pitch Min** (`0.96`) and **Pitch Max** (`1.04`)—set both to `1.0` if you want zero random pitch variation—and press **`Ctrl + S`**.

---

## Part 4: Stop Menu Music or Crossfade Into Level Music Automatically (0 Code!)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Checkbox or Level Node)</span>

Because GameShell's music player lives on the global `/root/GameShell` autoload, **title music stays alive across scenes unless you tell GameShell how to hand off music when gameplay begins**. You have two zero-code ways to control it:

### Way A: Auto-Stop Menu Music Whenever Gameplay Starts (1 Checkbox)
Use this if your gameplay levels already have their own `AudioStreamPlayer` node (`Bus = Music`, `Autoplay = On`):
1. Open `default_menu_config.tres` (or `res://menu_config.tres`) in the **Inspector**.
2. Expand **Audio & Music Handoff** and check **Stop Menu Bgm On Gameplay** (**`On`**).
3. Adjust **Menu Bgm Fade Sec** (default `0.5` sec) and save (`Ctrl + S`).
   - Now title music fades out smoothly whenever the player enters a level—and fades right back in whenever they return to the Main Menu!

### Way B: Smoothly Crossfade Different Music Tracks Per Level (`GameShellSceneConfig`)
Want GameShell's built-in dual-deck crossfader to transition seamlessly from *Title Music* → *Forest Level Music* → *Boss Arena Music* without creating extra `AudioStreamPlayer` nodes?
1. Select the **`GameShellSceneConfig`** node inside your level `.tscn` (see [Chapter 04](./04-pause-menu.md)).
2. In the **Inspector**, set **Music Mode** to **`Crossfade Custom Track`**.
3. Drag that level's `.ogg` / `.wav` / `.mp3` track onto **Custom Bgm Stream** and save!

::: info Optional 1-Line GDScript Audio Control
Need to cut or swap music mid-level during a boss phase transition?
```gdscript
GameShell.stop_bgm(0.5)                       # Fade out active BGM over 0.5s
GameShell.crossfade_bgm(boss_phase_2_ogg, 0.8) # Smoothly crossfade to a new AudioStream
```
:::

---

## Part 5: Change Single-Button Sounds or Silence Specific Controls Visually (0 Code!)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Dropdown or Metadata)</span>

What if you have one special button that should play the **`back`** or **`error`** sound instead of `click`—or a decorative slider/button that should make **no sound at all**?

- **On `GameShellActionButton` nodes:** Simply pick **`Sfx Role`** (`Auto`, `click`, `back`, `tab_switch`, `error`, or `Silent`) from the Inspector dropdown!
- **On any standard Godot `Button`, `CheckBox`, or container `Control`:**
  1. Select the node in the Scene Tree and scroll to the very bottom of Godot's **Inspector**.
  2. Click **+ Add Metadata**:
     - To change its click sound: Name = **`mm_sfx_role`**, Type = **`String`** → click **Add**, then type `back`, `error`, or `tab_switch`!
     - To mute hover & click sounds on that node (and all its children): Name = **`mm_silent`**, Type = **`bool`** → click **Add**, then check **`On`**!
- **Triggering a UI sound manually from gameplay code (e.g. "Not Enough Gold" in a shop):**
  ```gdscript
  GameShell.play_ui_sfx(&"error") # Accepts &"hover", &"click", &"back", &"error", &"toggle_on", etc.
  ```

# 07. Changing Menu Backgrounds, Music & UI Sound Effects

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

Replacing the Main Menu's background artwork, animated atmosphere, looping title music, or button click sounds requires **zero code**—you just drag and drop your `.png`, `.ogv`, `.wav`, or `.ogg` files into your active `MenuPreset` in the Godot Inspector!

---

## Part 1: Change the Menu Background Image, Video, or Shader

Every GameShell screen (`SplashScreen`, `MainMenu`, and `LoadingScreen`) uses the **`MenuBackground`** component, which layers up to 4 visual elements automatically:
1. Solid fallback `Surface Color`
2. Static `16:9` Artwork (`Background Texture`)
3. Optional Looping Video (`Background Video`) or Sprite Animation (`Background Frames`)
4. Optional Atmospheric Overlay Shader (`Background Shader` — floating dust motes, embers, bokeh, or VHS scanlines)

### Step-by-Step: Swap Your Background in the Inspector

1. Import your background image (recommended `1920 × 1080` `.png` or `.webp`) or `.ogv` Theora video into your Godot project folder.
2. In the **FileSystem** dock, open your active preset in `res://addons/game_shell/presets/<preset_name>/<preset_name>_preset.tres` (for example, `res://addons/game_shell/presets/casual/casual_preset.tres`).
3. In the **Inspector**, expand **Backdrop & Transitions**:

![Swapping Background Texture, Video, Transitions & Audio in MenuPreset](/images/ed_06_preset_backdrop_transitions.png)

- **To use a static painted or screenshot background:** Drag your `.png` / `.webp` onto **Background Texture**.
- **To remove or keep the animated particle/atmosphere shader:**
  - Leave **Background Shader** as-is to keep subtle floating bokeh/embers over your new image!
  - Or click the dropdown arrow next to **Background Shader → Clear** if you want your image completely untouched.
- **To use a looping animated `.ogv` video background:** Drag your `.ogv` file onto **Background Video** (Godot 4 natively plays `.ogv` Ogg Theora videos across Desktop, Mobile, and Web).
- **To use frame-by-frame pixel art (`SpriteFrames`):** Drag a `SpriteFrames` `.tres` resource onto **Background Frames**—GameShell automatically centers and cover-scales it across both `16:9` Landscape and `9:16` Portrait!
4. Press **`Ctrl + S`** to save.

::: tip Reusing `MenuBackground` Inside Your Own Credits or Level-Select Scenes
In any custom `Control` scene you create, click **+ Add Child Node**, search **`MenuBackground`**, and move it to the top of your Scene Tree (so it draws behind your buttons). It will automatically display your active preset's background!
:::

---

## Part 2: Change Menu Background Music (`BGM`)

1. Import your title music (`.ogg`, `.mp3`, or `.wav`) into Godot.
   - **Making it loop seamlessly:** Select your audio file in the **FileSystem** dock, click the **Import** tab (top-left next to the Scene tab), check **Loop** (`Loop Mode = Forward` for `.wav`), and click **Reimport**.
2. Open your active `<preset_name>_preset.tres` in the **Inspector** and expand **Audio**.
3. Drag your audio file onto **Bgm Stream** (or click **Clear** if you want a silent Main Menu).
4. *(Optional)* Have a second ambient wind/rain loop? Drag it onto **Ambience Stream**.
5. Press **`Ctrl + S`**. GameShell automatically crossfades your BGM on the `Music` bus!

---

## Part 3: Replace Any of the 10 UI Button Sound Effects (`MenuSfxBank`)

GameShell automatically wires every button, tab, checkbox, toggle, and slider in your menus to play crisp feedback sounds on the `UI_SFX` audio bus—without you connecting a single audio node by hand!

1. Open your active preset (`<preset_name>_preset.tres`) in the **Inspector** and expand **Audio**.
2. Click **`Sfx Bank`** (or double-click `<preset_name>_sfx_bank.tres` directly in the FileSystem dock) to inspect all **10 UI sound slots**:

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
| **`Error`** | Invalid action (e.g., trying to load a corrupted/missing slot, or called manually via `GameShell.play_ui_sfx(&"error")`) |

3. Drag your own `.wav` or `.ogg` sounds into any slot (tip: keep leading silence trimmed to `0 ms` so clicks feel instant!).
4. Under **Playback Tuning**, adjust **Pitch Min** (`0.96`) and **Pitch Max** (`1.04`)—set both to `1.0` if you want zero random pitch variation.
5. Save with **`Ctrl + S`** and press **`F5`** to hear your custom soundscape!

# 01. Quick Start: Install & Enable GameShell

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

In this chapter, you will add **GameShell** to a new or existing **Godot 4.7+** project and turn it on. The entire setup takes under **2 minutes** and requires zero code.

---

## Step 1: Copy the `addons/game_shell` Folder Into Your Project

1. Unzip your downloaded `GameShell-Lite` or `GameShell-Pro` archive.
2. Inside the unzipped folder, find the `addons` folder (which contains `game_shell`).
3. Copy `addons/game_shell` into the root folder of your Godot project (right next to your project's `project.godot` file) so the path inside Godot becomes:
   `res://addons/game_shell/`
4. Switch back to the **Godot Editor**. Godot will automatically import the fonts, icons, shaders, and audio files for a few seconds.

::: tip Starting a Brand-New Project?
You can also open the unzipped **GameShell** folder directly from Godot's Project Manager (**Import → select `project.godot`**) to start with everything pre-enabled and a playable `demo/demo_game.tscn` arena ready to test!
:::

---

## Step 2: Enable the Plugin in Project Settings

1. In Godot's top-left menu bar, click **Project → Project Settings…**.
2. Click the **Plugins** tab near the top center of the Project Settings window.
3. Find **GameShell** in the list and check the **On** box under the **Enabled** column.
4. Click **Close** at the bottom of the window.

![Enabling GameShell in Project Settings -> Plugins](/images/ed_01_enable_plugin.png)

---

## Step 3: What GameShell Just Configured for You Automatically

The moment you checked **On**, GameShell automatically set up three things behind the scenes so you don't have to build them by hand:

1. **Global Autoload (`/root/GameShell`):** If you click the **Globals** (Autoload) tab in **Project Settings**, you will see `GameShell` registered automatically. This keeps your settings, audio crossfades, pause menu, and transition overlay alive even when switching levels.

![Verifying /root/GameShell Autoload in Project Settings](/images/ed_02_verify_autoload.png)

2. **Audio Buses (`Music`, `UI_SFX`, `SFX`):** GameShell checks your project's Audio Bus Layout and creates `Music`, `UI_SFX`, and `SFX` buses routed to `Master` if they don't already exist—so the Settings Menu volume sliders work immediately.
3. **Default Input Actions:** GameShell ensures `mm_pause` (`Escape`), `move_up`, `move_down`, `move_left`, `move_right`, and `action_primary` exist in your `InputMap`.

::: info Helpful Editor Shortcut
Enabling GameShell also adds **Project → Tools → GameShell: Open User Guide** to Godot's top menu bar, so you can reopen this manual anytime straight from the editor!
:::

---

## Press F6 to Test It Right Now!

1. In the **FileSystem** dock (bottom-left of Godot), expand `res://addons/game_shell/screens/`.
2. Double-click **`main_menu.tscn`**.
3. Press **`F6`** (*Run Current Scene*) in the top-right corner of Godot.
4. You should immediately see and hear the **GameShell Main Menu**—hover over buttons to hear UI sound effects, open **Settings**, or switch languages!

Next, let's connect your own game level to the **New Game** button in **[Chapter 02: Main Menu, Splash Screen & First Level](./02-main-menu-and-boot.md)**.

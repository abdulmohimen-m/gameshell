# 09. Save & Load Slots, Live Thumbnails & Save Versioning

<span class="gs-badge gs-lite">Lite + Pro</span> <span class="gs-badge gs-nocode">🟢 Inspector Slot Count</span> <span class="gs-badge gs-snippet">🟡 Copy-Paste 8 Lines</span>

GameShell includes a complete **Save & Load Slots Browser** (`res://addons/game_shell/screens/save_slots_menu.tscn`) with **automatic live `320 × 180` gameplay screenshot thumbnails**, custom player notes, timestamps, two-click overwrite confirmation (so players never overwrite a 40-hour save by accident!), and atomic file writes (so a power outage mid-save never corrupts an existing slot).

![Save & Load Slots Browser with Live Viewport Screenshot Thumbnails](/images/ig_09_save_slots_thumbnails.png)

---

## Step 1: Connect Your Gameplay Scene to Save & Load (Copy-Paste)

<span class="gs-badge gs-snippet">🟡 Copy-Paste Snippet</span>

Your player and level scripts **never** need to talk to the Save Menu UI directly. Instead, you simply tell GameShell:
1. **"Here is a function that returns a `Dictionary` of what I want saved."**
2. **"Here is a function that puts those values back when a save is loaded."**

Paste this into your main gameplay level script (for example, `level_01.gd` or `game_world.gd`):

```gdscript
extends Node2D # (or Node3D)

var score: int = 0
var health: float = 100.0

func _ready() -> void:
	GameShell.set_pause_enabled(true)
	GameShell.register_game_state_handlers(_collect_save_data, _apply_save_data)

func _exit_tree() -> void:
	GameShell.unregister_game_state_handlers()
	GameShell.set_pause_enabled(false)

# 1. GameShell calls this automatically whenever the player clicks "Save"
func _collect_save_data() -> Dictionary:
	return {
		"save_version": 1,
		"score": score,
		"health": health,
		"player_x": $Player.global_position.x,
		"player_y": $Player.global_position.y,
	}

# 2. GameShell calls this automatically after loading the saved level scene!
func _apply_save_data(data: Dictionary) -> void:
	score = int(data.get("score", 0))
	health = float(data.get("health", 100.0))
	$Player.global_position = Vector2(
		float(data.get("player_x", 0.0)),
		float(data.get("player_y", 0.0))
	)
```

### What GameShell Handles Automatically When Saving & Loading:
- **Live Screenshot Capture:** When the player saves from the Pause Menu, GameShell momentarily hides the Pause and Save overlays for 1 rendered frame, snaps a clean `320 × 180` PNG thumbnail of your live game world, and restores the menu invisibly!
- **Cross-Scene Loading:** GameShell records which `.tscn` level the player was in (`meta["scene_path"]`) and which theme preset was active. Even if the player clicks **Continue** or **Load Game** from the Main Menu, GameShell transitions into the exact level `.tscn` first, waits for `_ready()` to register your handlers, and then hands your `Dictionary` to `_apply_save_data(data)`!

::: warning Save Plain Data Types Inside Your Dictionary
JSON save files love plain numbers (`int`, `float`), strings (`String`), booleans (`bool`), `Array`, and `Dictionary`. Convert Godot `Vector2` / `Vector3` into `player_x` / `player_y` numbers or `{"x": pos.x, "y": pos.y}` dictionaries just like the example above!
:::

---

## Step 2: Trigger Autosaves or Campfire Checkpoints

- **Visual Save Statue / Campfire Button (0 Code):** Place a **`GameShellActionButton`** on your campfire prompt with **`Action = Open Save Slots`**!
- **Quiet Background Autosave (1 Line of Code):**
  ```gdscript
  await GameShell.save_game("slot_1", "Crystal Cavern Campfire", true)
  ```

---

## Step 3: Change the Number of Save Slots — or Turn Saves Off (0 Code)

<span class="gs-badge gs-nocode">🟢 No Code (Inspector Only)</span>

1. Open `default_menu_config.tres` (or `res://menu_config.tres`) in the **Inspector**.
2. **To change how many slots appear (`1` to `20`):** Under **Saves & Localization → Max Save Slots**, set any number (default is `6`).
3. **To turn Save/Load buttons off completely** (for arcade, multiplayer, or roguelike games): Under **Menu Buttons & Visibility**, uncheck **Show Save Load Buttons**.
4. Save with **`Ctrl + S`**.

---

## Step 4: Multi-Level Games (`GameState` Autoload) & Safe Save Versioning Across Patches

### Combining Global Player Inventory with Per-Level State
If your RPG or Metroidvania has 20 rooms and stores persistent gold, inventory, and quests in your own global Autoload (for example, `/root/PlayerData`), you don't have to copy-paste inventory code into every level! Connect your Autoload directly to GameShell's `save_data_requested` and `save_data_loaded` signals once:

```gdscript
# Inside your own persistent PlayerData.gd Autoload:
extends Node

var gold: int = 50
var unlocked_double_jump: bool = false

func _ready() -> void:
	GameShell.save_data_requested.connect(_on_save_requested)
	GameShell.save_data_loaded.connect(_on_save_loaded)

func _on_save_requested(_slot_id: String, out_payload: Dictionary) -> void:
	var data: Dictionary = out_payload.get("data", {})
	data["save_version"] = 2
	data["gold"] = gold
	data["unlocked_double_jump"] = unlocked_double_jump
	out_payload["data"] = data

func _on_save_loaded(_slot_id: String, data: Dictionary) -> void:
	gold = int(data.get("gold", 50))
	unlocked_double_jump = bool(data.get("unlocked_double_jump", false))
```

### Protecting Old Player Saves When You Ship Patch 1.1+
Always read keys using **`data.get("new_feature_key", safe_default)`** and include `"save_version": 1`. When you ship Patch 1.1 on Steam or itch.io with new abilities or stats, players loading an older v1 save file automatically receive `safe_default` instead of crashing!

---

## Advanced: Swap In Encrypted Saves or Steam Cloud (`SaveProvider`)

Need encrypted binary files or custom Steam Cloud sync instead of JSON files in `user://saves/`? Subclass `SaveProvider` (`res://addons/game_shell/services/save_provider.gd`), override `list_slots()`, `save_slot()`, `load_slot()`, `delete_slot()`, and `has_slot()`, and register it once at startup:
```gdscript
GameShell.save_service.set_provider(MyEncryptedSaveProvider.new())
```

# Add your mod to Console Mod Settings

Your mod gets its own page under **Mod Settings** in the pause menu. You don't need to edit or compile the menu.

## 1. Register with one tweak file
`r6/tweaks/<YourMod>/<YourMod>.yaml`

```yaml
Debug.CW_ImmuneSystem.items:
  - !append YourMod

ConsoleModSettings.YourMod.name: Your Mod Name
ConsoleModSettings.YourMod.options:
  - "yourmod_speed|Speed|Normal|Fast|Turbo|?How fast it runs"
  - "yourmod_hud|Show HUD|On|Off"
```

The first two lines add your mod to the menu's list. Keep that list name exactly: it is an empty list already in the game, and `!append` does not work on a list you create yourself.

Each option is `fact|Label|Value 1|Value 2|...` with at least two values. Don't use `|` inside text.
To add a short description, end the entry with `|?Your description`. It shows at the bottom of the screen while the option is selected.
Every page gets **Reset to defaults** automatically, and mods are sorted by name.
Use a unique `YourMod` id and start every fact name with it.

## 2. Read the value in your script

```swift
var speed : Int32;
speed = GameInstance.GetQuestsSystem( GetGame() ).GetFactStr( "yourmod_speed" );
// 0 = Normal (default), 1 = Fast, 2 = Turbo
```

The number is the position in the list, starting at 0. A player who never opened the menu gets 0, so **put your default first**.

## 3. Tell players
List "Console Mod Settings" as required in your mod's description. Without it your mod still runs with its defaults.

## Testing locally
With `-LoadScriptMods`, copy the converted `.json` tweak file into `<game>/r6/cache/tweaks/`, and the compiled scripts into `<game>/r6/c77/<YourMod>/` (with `about.json` and `r6/cache/`).

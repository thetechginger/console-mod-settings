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

For a number, use a slider instead of values: `fact|Label|slider <min> <max> <step> <default>`
```yaml
  - "yourmod_damage|Damage percent|slider 0 500 5 100"
  - "yourmod_scale|Scale|slider 0.5 3 0.25 1|?Size of the marker"
```
Choose a step that divides the range evenly and lands on the default. Holding left or right speeds the slider up, and the mouse can click or drag it. Players can also type a number, which moves to the nearest step.

To add a short description, end the entry with `|?Your description`. It shows at the bottom of the screen while the option is selected.
To split a long page into sections, add an entry that starts with `#`. It shows as a title above the options that follow it:
```yaml
  - "# Combat"
  - "yourmod_damage|Damage percent|slider 0 500 5 100"
  - "# Interface"
  - "yourmod_hud|Show HUD|On|Off"
```
Keep the quotes, or YAML reads the line as a comment. Titles can be up to 48 letters. Players skip over them, and versions of CMS without headings ignore them.

Every page gets **Reset to defaults** automatically, and mods are sorted by name.
Use a unique `YourMod` id and start every fact name with it.

## 2. Read the value in your script

```swift
var speed : Int32;
speed = GameInstance.GetQuestsSystem( GetGame() ).GetFactStr( "yourmod_speed" );
// 0 = Normal (default), 1 = Fast, 2 = Turbo
```

The number is the position in the list, starting at 0. A player who never opened the menu gets 0, so **put your default first**.

### Sliders
A slider saves how far the player moved it **from the default**, so 0 still means "default". Add your default back:

```swift
damage = 100 + GameInstance.GetQuestsSystem( GetGame() ).GetFactStr( "yourmod_damage" );
```

Facts are whole numbers. If any of the four slider numbers has decimals, the fact counts in the smallest one: tenths for one decimal, hundredths for two. `slider 0.5 3 0.25 1` has two, so divide by 100:

```swift
scale = 1.0 + ( ( Float )( GameInstance.GetQuestsSystem( GetGame() ).GetFactStr( "yourmod_scale" ) ) ) / 100.0;
```

If you change a slider's default or its number of decimals in an update, use a new fact name. Otherwise saved values will mean something else.

### Reading a setting inside a game event
To replace one of the game's event handlers, declare it as `event`:

```swift
@replaceMethod(PlayerPuppet)
event OnDamageInflicted( evt : DamageInflictedEvent )
{
	// copy the game's own code here, then add yours
}
```

- `function OnDamageInflicted( ... )` compiles, but the game never calls it.
- `protected event` does not compile here, even though the game's own scripts say it.
- If the body returns a value, add the type: `event OnSomething( ... ) : Bool`.
- `wrappedMethod()` does not compile in mod.io script mods, so copy the whole original body. Two mods that replace the same event conflict.

`src/settings_example` uses both.

## 3. Tell players
List "Console Mod Settings" as required in your mod's description. Without it your mod still runs with its defaults.

## Testing locally
With `-LoadScriptMods`, copy the converted `.json` tweak file into `<game>/r6/cache/tweaks/`, and the compiled scripts into `<game>/r6/c77/<YourMod>/` (with `about.json` and `r6/cache/`).

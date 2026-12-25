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

## 2. Add the helper file
Copy [`helper/YourModSettings.script`](helper/YourModSettings.script) into your `r6/scripts/<YourMod>/` folder. Rename it, and replace every `YourMod` in it with your mod's id. The rename matters: the game refuses to load two mods that have a class with the same name.

The helper reads your own tweak file, so your script never repeats a slider's default or its decimals. It also works when CMS is not installed: every setting then has its default.

## 3. Read a value

```swift
YourModSettings.GetInt( GetGame(), "yourmod_speed" )      // 0 = Normal (default), 1 = Fast, 2 = Turbo
YourModSettings.GetInt( GetGame(), "yourmod_damage" )     // 100, the number on the slider
YourModSettings.GetFloat( GetGame(), "yourmod_scale" )    // 1.0, for a slider with decimals
```

A list gives the position of the chosen value, starting at 0. A player who never opened the menu gets 0, so **put your default first**.

Each read looks through your options, which is fine in an event. For something that runs every frame, keep the value in a variable and update it as shown below.

If you change a slider's default or its number of decimals in an update, your script needs no change, but use a new fact name. Saved values would mean something else otherwise.

## 4. Get told when a setting changes
Extend the helper and override `OnChanged`:

```swift
class YourModHandler extends YourModSettings
{
	var player : weak< PlayerPuppet >;
	var damage : Int32;

	public override function OnChanged( fact : String, value : Float, starting : Bool )
	{
		if( fact == "yourmod_damage" )
		{
			damage = RoundF( value );
		}
	}
}

@addField(PlayerPuppet)
var m_yourModHandler : YourModHandler;

@wrapMethod(PlayerPuppet)
function GracePeriodAfterSpawn()
{
	GracePeriodAfterSpawn(); // the game's own code
	if( !( this.m_yourModHandler ) )
	{
		this.m_yourModHandler = new YourModHandler;
		this.m_yourModHandler.player = this;
		this.m_yourModHandler.Start( GetGame() );
	}
}
```

- **`value`** is the new value, already converted. Use it, and don't call `GetInt` or `GetFloat` for that setting inside `OnChanged`: in our test that gave the default.
- **Loading a save:** `Start` calls `OnChanged` once for every setting, with `starting` set to true. The code above runs on every load, so your mod always begins with that save's values.
- **Changing a value:** you get one call for each press. While a button is held or a slider is dragged, you get the final value once, on release.
- **Reset to defaults:** you get one call for each setting that was not at its default.
- The game is paused while the player is in the menu.
- Keep the handler in a field, as above. Without that it is removed and the calls stop.

## 5. Change the game's functions with `@wrapMethod`
mod.io's guide lists [`@wrapMethod` and `@replaceMethod` as supported](https://mod.io/g/cyberpunk-2077/r/how-to-create-mods-for-cross-platform-mod-support). Prefer `@wrapMethod`. A wrapper keeps the game's own code, and several mods can wrap the same function. Two mods that replace the same function conflict.

The guide does not show how to run the original from a wrapper. The [community page it links to](https://wiki.redmodding.org/scripting-cyberpunk/redscript/language-reference/hook-annotations) uses `wrappedMethod()`, but that did not compile in our tests with the REDmod compiler. Calling the function **by its own name** did, so CMS does that. This is our test result, not a mod.io rule:

```swift
@wrapMethod(PlayerPuppet)
event OnDamageInflicted( evt : DamageInflictedEvent )
{
	OnDamageInflicted( evt ); // the original, or the next mod's wrapper
	// your code
}
```

- Leave out the call to skip the original.
- Write the game's event handlers as `event`. `function OnDamageInflicted( ... )` compiles, but the game never calls it.
- Leave out `private`, `protected` and `public`. They don't compile after `@wrapMethod`, even though the game's own scripts have them.
- If the body returns a value, add the type: `event OnSomething( ... ) : Bool`.
- In `@replaceMethod` the same call does not reach the original. Only a wrapper can do that.

`src/settings_example` uses all of this.

## Without the helper
The helper is optional, and mods that read the facts themselves keep working:

```swift
GameInstance.GetQuestsSystem( GetGame() ).GetFactStr( "yourmod_damage" )
```

For a list this is the position. For a slider it is the distance from the default, so add your default back. If any of the four slider numbers has decimals, the fact counts in the smallest one: divide by 10 for one decimal, by 100 for two.

## 6. Tell players
List "Console Mod Settings" as required in your mod's description. Without it your mod still runs with its defaults.

## Testing locally
[mod.io's guide](https://mod.io/g/cyberpunk-2077/r/how-to-create-mods-for-cross-platform-mod-support) says to copy the compiled files from your mod's `r6/cache` into `<game>/r6/c77` and start the game with `-LoadScriptMods`.

`install.sh` uses a layout that the guide does not describe: `<game>/r6/c77/<YourMod>/` with `about.json` and `r6/cache/`. The guide does not say where tweaks go for a local test. We copy the converted `.json` file into `<game>/r6/cache/tweaks/`.

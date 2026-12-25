# CMS: Console Mod Settings

![CMS](cover.png)

Configure settings for mods from an ingame menu. CMS adds a **Mod Settings** button to the Cyberpunk 2077 pause menu. Mods that support it get their own page there, so console players can change options in game and mod authors don't have to build a menu.

Project page: https://thetechginger.github.io/console-mod-settings/

mod.io: https://mod.io/g/cyberpunk-2077/m/console-mod-settings (awaiting approval)

## See it in action
**[Watch the video on YouTube (52 seconds)](https://youtu.be/zAYtbs3Cvag)**, or on the [project page](https://thetechginger.github.io/console-mod-settings/#media).

| | |
|---|---|
| [![The Mod Settings button in the pause menu](docs/media/pause-menu.webp)](docs/media/pause-menu.webp)<br>The Mod Settings button in the pause menu | [![The mod list, with the selected mod's options beside it](docs/media/mod-list.webp)](docs/media/mod-list.webp)<br>The mod list, with the selected mod's options beside it |
| [![Options with a list of values](docs/media/list-options.webp)](docs/media/list-options.webp)<br>Options with a list of values | [![Sliders for number settings](docs/media/sliders.webp)](docs/media/sliders.webp)<br>Sliders for number settings |
| [![Typing a number for a slider](docs/media/typing-a-number.webp)](docs/media/typing-a-number.webp)<br>Typing a number for a slider | [![Section headings](docs/media/more-sections.webp)](docs/media/more-sections.webp)<br>Section headings |

[![A long page of settings](docs/media/long-settings-page.webp)](docs/media/long-settings-page.webp)  
A long page of settings

The mods shown in the video and photos are examples. They are not a list of supported mods. Recorded on PC.

## Layout
- `src/settings_menu/` the menu itself (redscript).
- `src/settings_example/`, `src/example_two/` example mods that use it.
- `AUTHORS.md` how a mod adds support (one tweak file, no menu code).
- `build.sh` (run from the repo root) compiles the scripts with REDmod and converts tweak YAML to JSON.
- `install.sh` installs for local testing with the Steam launch option `-LoadScriptMods`. `--check` and `--remove` are available.
- `fake_mods.sh` adds 30 pretend mods to test scrolling. `--remove` deletes them.
- `docs/` the project page, with the photos and video in `docs/media/`.

## Controls
| Action | Controller | Keyboard / mouse |
|---|---|---|
| Move | D-pad up/down | Arrow keys, mouse wheel |
| Open a mod / next value | A | Enter, click |
| Change a value (hold to speed up a slider) | D-pad left/right | Arrow left/right, click or drag a slider |
| Type a number for a slider | A, then the on-screen keyboard | Enter, or click the number |
| Back | B | Esc |

## For mod authors
See [AUTHORS.md](AUTHORS.md).

## Status
Completed. Not affiliated with or endorsed by CD PROJEKT RED.

Claude, an AI assistant, is used to assist with development. All code was originally created by me using autocorrect via a Claude plugin in a JetBrains IDE. Claude was used to fix bugs, find workarounds, and make the mod as smooth as possible.

## License
[MIT](LICENSE). It covers this project's own code only, not Cyberpunk 2077 or other people's mods. Four functions marked `@replaceMethod` include code from the game's own scripts, which belongs to CD PROJEKT RED and is not covered: `GoBack` and `PopulateMenuItemList` in `settings_menu.script`, and `GracePeriodAfterSpawn` and `OnDamageInflicted` in `settings_example.script`.

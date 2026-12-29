# Switches in the game's Settings menu

Optional. [Native Settings](https://gitlab.com/rdtg/native-settings) by rdtg adds rows to the game's own Settings menu. With these files, Realistic Guns gets three switches there:

| Switch | When it applies |
| --- | --- |
| Realistic sounds | Guns: right away. Explosions: the next time the game starts |
| Real gun names | Right away |
| Gun smoke | Right away |

## Install

You need Realistic Guns, VISE, and Native Settings 0.2.2 or newer. Close the game first.

1. Build `real_guns_settings.asi`: copy `vise.h` from [VISE](https://github.com/letilav0/VISE/blob/main/sdk/include/vise.h) into this folder and run `build.bat` (needs the Visual Studio C++ Build Tools).
2. Copy `real_guns_settings.asi` and `RealisticGuns.ini` into the `plugins` folder of the game. Keep the name of the `.asi`: VISE loads plugins in alphabetical order, and this one must come before `vise-luau.asi` and `vise-vfs.asi`.
3. Open `NativeSettings.xml`, beside `NativeSettings.asi`, and paste the content of `native-settings.xml` into a tab. For a tab of its own, put it between `<tab type="custom" label="Mods">` and `</tab>`, just before `</native-settings>`.

## How it works

Native Settings writes the choice to `plugins\RealisticGuns.ini`. A Luau script cannot read files, so the small plugin does it.

- **Names and smoke:** it sends the `real_guns:names` and `real_guns:smoke` events that the END menu already uses. A change in the END menu is written to the file too.
- **Gun sounds:** at the start of the game, the plugin moves the silent `gun_*.awc` files to `real_guns_off`, so the game keeps its own gun sounds. While the real sounds are on, `real_guns_sound.luau` turns the game's sound off for the gun of each person it plays for. While they are off, it stays quiet and gives the game's sound back. The plugin tells it with the event `real_guns:sounds`. Without the plugin, the script works as before.
- **Explosions:** they have no gun to turn off, so the plugin moves the `explosions*.awc` files aside, or back, at the start of the game.

If one file cannot be moved, nothing is moved and the sounds switch does nothing until the next start.

With these switches, guns fixed on vehicles keep the sound of the game: a script cannot turn that one off.

## Remove

Close the game. Move the two folders in `real_guns_off` back into `mods\audio\sfx`, then delete `real_guns_settings.asi` and `RealisticGuns.ini`, and take the section out of `NativeSettings.xml`.

# Switches in the game's Settings menu

Optional. [Native Settings](https://gitlab.com/rdtg/native-settings) by rdtg adds rows to the game's own Settings menu. With these files, Realistic Guns gets three switches there:

| Switch | When it applies |
| --- | --- |
| Realistic sounds (next start) | The next time the game starts |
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
- **Sounds:** the game reads its gun sounds only while it starts. When they are off, the plugin moves the `gun_*.awc` and `explosions*.awc` files and `real_guns_sound.luau` to `real_guns_off` at the start of the game, so the game's own sounds play. When they are on again, it moves them back. If one file cannot be moved, nothing changes. The END menu is part of the sound script, so it is not there while the sounds are off.

## Remove

Turn the sounds on and start the game once, so that the files are back in place. Then close it, delete `real_guns_settings.asi` and `RealisticGuns.ini`, and take the section out of `NativeSettings.xml`.

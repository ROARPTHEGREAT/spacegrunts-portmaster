## Notes

Thanks to [Orangepixel](https://orangepixel.net/) for creating Space Grunts, a fast-paced turn-based roguelike set on a moonbase.

This port needs the game files from [GOG](https://www.gog.com/en/game/space_grunts), version 1.7.5:

1. Install the game on a PC.
2. Copy `spacegrunts.dat` from the game folder into `ports/spacegrunts/gamedata`.

The Weston and Java runtimes are downloaded by PortMaster, so be online for the install or the first launch.

- Saves are kept in `ports/spacegrunts/saves`.
- Leave Options > Resolution alone. If the picture ends up the wrong size, set `useFullscreen` to `true` in `saves/spacegrunts/config.prefs.xml`.
- If the game does not start, check `ports/spacegrunts/log.txt`.

`steamstub.jar` replaces the Steam library loader, because Steam has no ARM64 Linux library. It reports Steam as unavailable, so online leaderboards and Steam achievements are off. Its source is in `spacegrunts/src`. On first launch the script also makes a copy of one game class with a changed save file name, because the original name ends in spaces and FAT cards refuse it. Your `spacegrunts.dat` is not modified.

## Controls

| Button | Action |
|--|--|
| D-Pad / Left stick | Move, menu navigation |
| A / X | Select, use weapon |
| B / Start | Cancel, menu |
| Y | Inventory |
| Select | Map |
| L1 / R1 / L2 | Weapon 1 / 2 / 3 |
| R2 | Melee |
| Select + Start | Exit |

On-screen prompts show the keyboard keys: `X` is select, `I` inventory, `M` map.

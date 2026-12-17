# Monster Hunter 3 Ultimate mods for Cemu

Four custom graphic packs for the USA Wii U version with update v32.

- Hub Key Quest Markers prefixes 40 English Port Tanzia progression quest titles with **[KEY]**. [Installation instructions](HUB-KEYS.md).
- Always Mark Large Monsters shows large monsters on the local map without equipment slots.
- Free Smithy Materials v2 waives material costs while retaining the original smithy discovery checks and zenny prices.
- Weapon Rank Guide adds estimated Port Hunter Ranks to English weapon descriptions. A question mark indicates an unverified route.

## Restore

1. Download this repository, then extract the ZIP.
2. For the rank guide, run the command below from the extracted folder using Python 3. Supply the original update archive from your own v32 installation. The script builds the English resource inside the rank guide pack.
3. Close Cemu and copy the folders for the packs you have prepared inside this repository's graphicPacks folder into your Cemu graphicPacks folder.
4. Start Cemu, open Options → Graphic packs → Monster Hunter 3 Ultimate → Mods, and enable the packs you want.

```powershell
py build_rank_guide.py "C:\path\to\mlc01\usr\title\0005000e\10118300\content\nativeCafe\arc\ID\ID_lb_eng.arc"
```

The two gameplay packs work directly from the repository. For the multiplayer bundle, Event Quest Fix, and FPS pack, use [MH3U Revival](https://github.com/Matt-Wood-23/mh3u-revival). Rank estimates use [MH3U Database](https://github.com/dbooga/MonsterHunter3UDatabase) and the [Port quest listings](https://www.monsterhunterwiki.org/wiki/MH3U/Quests/Port_Quests).

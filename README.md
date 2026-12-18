# Monster Hunter 3 Ultimate mods for Cemu

Six custom graphic packs for the USA Wii U version with update v32.

- Automatic Pouch Restock restores your saved pouch after each quest and remembers it across game restarts. [Download the standalone ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/Automatic-Pouch-Restock-USA-v32.zip).
- Quest Clear Shortcut lets you finish an active hunt or delivery quest with a controller shortcut. [Download the standalone ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/Quest-Clear-Shortcut-USA-v32.zip).
- Hub Key Quest Markers prefixes 40 English Port Tanzia progression quest titles with **[KEY]**. [Installation instructions](HUB-KEYS.md).
- Always Mark Large Monsters shows large monsters on the local map without equipment slots.
- Free Smithy Materials v2 waives material costs while retaining the original smithy discovery checks and zenny prices.
- Weapon Rank Guide adds estimated Port Hunter Ranks to English weapon descriptions. A question mark indicates an unverified route.

## Automatic Pouch Restock

1. Close Cemu and extract the [restock ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/Automatic-Pouch-Restock-USA-v32.zip). Copy `MH3U_AutoRestock` from the extracted `graphicPacks` folder into Cemu's `graphicPacks` folder. For a portable install, use `portable/graphicPacks`. If you're updating, replace the two files in the existing pack folder.
2. In Cemu, open Options → Graphic packs → Monster Hunter 3 Ultimate → Mods. Enable **Automatic Pouch Restock** and choose a refill mode.
3. Start the game with the Wii U GamePad controller profile. In town, arrange your pouch and press **Minus + L + R** together (**View + LB + RB** on Xbox) to save it. Repeat to replace the loadout.

**From item box** is the default. It takes only the missing quantities from your box, up to what you have. **Free refill** restores the saved quantities without using box supplies. Both modes deposit extra items into the box when you return from a quest. If the extras won't fit, the mod skips the whole transfer.

The mod remembers one Blademaster pouch and one Gunner pouch per hunter name on each Wii U account. If you're upgrading from the session-only version, register each pouch once after updating.

## Quest Clear Shortcut

1. Close Cemu and extract the standalone ZIP. Copy `MH3U_QuestShortcut` from the extracted `graphicPacks` folder into Cemu's `graphicPacks` folder. For a portable install, use `portable/graphicPacks`.
2. Open Cemu → Options → Graphic packs → Monster Hunter 3 Ultimate → Mods and enable **Quest Clear Shortcut**.
3. Start the game with the Wii U GamePad controller profile. During a quest, press **Plus + L + R + B** together. On the Xbox layout with A mapped to GamePad B, press **Start + LB + RB + A**.

The shortcut starts quest completion immediately. Use it solo or in a private group where everyone wants to finish the quest. Live multiplayer sync still needs testing.

## Restore

1. Download this repository, then extract the ZIP.
2. For the rank guide, run the command below from the extracted folder using Python 3. Supply the original update archive from your own v32 installation. The script builds the English resource inside the rank guide pack.
3. Close Cemu and copy the folders for the packs you have prepared inside this repository's graphicPacks folder into your Cemu graphicPacks folder.
4. Start Cemu, open Options → Graphic packs → Monster Hunter 3 Ultimate → Mods, and enable the packs you want.

```powershell
py build_rank_guide.py "C:\path\to\mlc01\usr\title\0005000e\10118300\content\nativeCafe\arc\ID\ID_lb_eng.arc"
```

Automatic Pouch Restock, Quest Clear Shortcut, Always Mark Large Monsters, and Free Smithy Materials work directly from the repository. For the multiplayer bundle, Event Quest Fix, and FPS pack, use [MH3U Revival](https://github.com/Matt-Wood-23/mh3u-revival). Rank estimates use [MH3U Database](https://github.com/dbooga/MonsterHunter3UDatabase) and the [Port quest listings](https://www.monsterhunterwiki.org/wiki/MH3U/Quests/Port_Quests).

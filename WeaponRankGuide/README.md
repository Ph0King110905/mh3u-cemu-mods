# Weapon Rank Guide v2

For the English USA Wii U game with update v32. The guide estimates the earliest personal Port progression rank needed to obtain every material and prerequisite weapon for a forge or upgrade route. Lower joining requirements are excluded from the normal progression estimate. An urgent quest counts at the rank unlocked by its successful completion.

## Installation

Extract the builder ZIP. With Python 3 installed, open PowerShell in the extracted folder and run the following command against the original English v32 resource from your own portable Cemu update. The builder verifies the original resource hash.

```powershell
py build_rank_guide.py "C:\path\to\mlc01\usr\title\0005000e\10118300\content\nativeCafe\arc\ID\ID_lb_eng.arc"
```

Close Cemu, copy the generated `graphicPacks/MH3U_WeaponRankGuide` folder into your Cemu `graphicPacks` folder (or `portable/graphicPacks`), and enable **Weapon Rank Guide** under the MH3U Mods category.

## Village request markers

Talk to Junior in Moga Village and open Village Requests. The same graphic pack marks `[FISH] Reel Deal`, `[DAIRY] Milk Run`, `[GRAIN] Yeast Rising`, and `[DRINK] Dragonship Duty`, with an explanation in each request description. Dragonship Duty unlocks the Port HR5 drink-upgrade quest Desert Rumble! The [Canteen guide](../HUB-KEYS.md) has the delivery requirements and additional quests.

## Reading the estimates

| Label | Meaning |
| --- | --- |
| `Forge 4` or `Up 4` | Normal Port progression at HR4. |
| `8E` | An event quest is required. |
| `70(8E)` | Normal progression at HR70, or an earlier HR8 event route. |
| `4V` | At least HR4 for the Port ingredients, plus separate village progression. |
| `?` | Unresolved acquisition. |

The v2 audit covers 1,414 US-version weapons, 657 distinct crafting materials, all 12 classes, and 7,041 recipe-component entries. It checks the specific source quest and gathering location, material rank, prerequisite weapon tree, special late-game unlocks, and event and village dependencies. Firecell Stone uses the HR4 Volcano route. The estimates cover normal material acquisition and are not an in-game unlock test for every weapon.

[Material audit](material-rank-audit.csv) · [Recipe audit](weapon-route-audit.csv)

Data sources include [MH3U Database](https://github.com/dbooga/MonsterHunter3UDatabase), [Port quest listings](https://www.monsterhunterwiki.org/wiki/MH3U/Quests/Port_Quests), [event quest listings](https://www.monsterhunterwiki.org/wiki/MH3U/Quests/Event_Quests), and [Firecell Stone](https://kiranico.com/en/mh3u/item/firecell-stone).
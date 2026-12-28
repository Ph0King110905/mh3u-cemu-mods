# Village, Hub & Canteen Guide

For the USA Wii U release of Monster Hunter 3 Ultimate with update v32, in English. This replaces Hub Key Quest Markers in the same graphic pack folder. It marks the original 40 Port key quests, 30 Village key quests, 15 Village urgent quests, two groups of alternative Village quests, and food-related quests. The markers are static and persist after clearing a quest.

## Install

1. Download the [standalone builder ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-Village-Hub-Canteen-USA-v32-builder.zip) and extract it. Install Python 3 if needed.
2. Run the command below using the folder containing your extracted USA base game's `content` directory, or the path to the original `content/nativeCafe/arc/quest/us/quest00.arc` resource.
3. Close Cemu. Copy the generated `graphicPacks/MH3U_HubKeyQuests` folder into your Cemu graphicPacks folder (portable installations use `portable/graphicPacks`). Merge with the older pack if you have it.
4. Enable **Village, Hub & Canteen Guide** in Cemu's MH3U Mods category. Restart the game.

```powershell
py build_hub_keys.py "D:\Games\MH3U USA"
```

With a WUX image, first extract the original USA quest archive from your own game. On Linux use `python3` instead of `py`.

## Quest marker legend

| Marker | Meaning |
| --- | --- |
| `[KEY]` | A progression key quest. |
| `[URG]` | A Village urgent or the Port drinks unlock urgent. |
| `[2/5]` | Do any two of the five marked Village 4-star quests to unlock Trial of the Sea Dragon. |
| `[1/2]` | Do either of the two marked Village 5-star quests to unlock Shakalaka Savior II. |
| `[MEAT]`, `[FISH]`, `[GRAIN]`, `[VEG]`, `[DAIRY]`, `[DRINK]`, `[FOOD]` | Canteen ingredient or facility unlock. A combined marker such as `[KEY+GRAIN]` is both a progression quest and a canteen unlock. |

The quest details have short notes about choice groups and food unlocks. For the Moga Village finale, finish the Ancient Mask request and take Cha-Cha to the statue behind the farm waterfall before The Wrath of Rathalos. Bring both Shakalakas to Save Moga Village! Mark of a Hero and The Brilliant Darkness are completion challenges requiring additional Village quests.

## Canteen unlock checklist

Village canteen starts after No Love for Ludroth. Port canteen is available from the start. Speak to the relevant NPC after completing progression quests when indicated.

| Ingredient | Quest or request | Where |
| --- | --- | --- |
| Grain | Pain in the Plains, then speak to the Itinerant Cook | Village 2-star |
| Vegetable | Shakalaka Savior, then speak to the Head Farmer | Village 3-star urgent |
| Grain | Accident Investigation, then speak to the Itinerant Cook | Village 4-star urgent |
| Vegetable | Fell the Lagiacrus!, then speak to the Head Farmer | Village 5-star urgent |
| Vegetable | Save Moga Village!, then speak to the Head Farmer | Village 5-star urgent |
| Dairy | The Endless Hunt | Village 8-star |
| Fish | The Fisher King | Port HR1 |
| Dairy | Forecast: Lagombi | Port HR1 |
| Meat | Road Work | Port HR2 |
| Drinks | Double Trouble, then speak to the Port Guildmaster | Port HR2 urgent |
| Meat | Grab a Gobul! | Port HR3 |
| Fish | Fishing Failure | Port HR4 |
| Meat | End of the Roads | Port HR5 |
| Drink | Desert Rumble! (requires Dragonship Duty) | Port HR5 |
| Drink | Cold Day in Hell | Port HR7 |
| Drink | Submarine Struggle | Port HR8 |

Complete these separate Moga requests through Junior as Village progression unlocks them. Install the [updated Weapon Rank Guide builder](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-Weapon-Rank-Guide-USA-v32-v2-builder.zip) to see food-type markers in the Village Requests menu. The request markers share the smithy description resource. Resources and items are required in addition to any quest prerequisites.

| Request | Unlock / effect | Delivery |
| --- | --- | --- |
| Reel Deal | Village level 15, fish upgrade | 500 points, Gobul Whisker x1, Bone x10, Frog x3 |
| Milk Run | Village level 17, dairy upgrade | 500 points, Ivy x10, Mega Nutrients x10, Pale Extract x2 |
| Yeast Rising | Village level 28, grain upgrade | 800 points, Shroom Germ+ x5, Slagtoth Hide+ x5, Torrent Sac x2 |
| Dragonship Duty | Village level 30, unlocks the HR5 canteen quest Desert Rumble! | 2,000 points, Rathian Carapace x2, Barroth Ridge+ x2, Carbalite Ore x10 |

Sources include the [Village quest listing](https://monsterhunterwiki.org/wiki/MH3U/Quests/Village_Quests), [Port quest listing](https://monsterhunterwiki.org/wiki/MH3U/Quests/Port_Quests), [MH3U Felyne Kitchen](https://mhkita.com/mh3u/extra/felyne-kitchen), [official Nintendo canteen guide](https://www.guiasnintendo.com/2b_WIIU/monster_hunter_3_ultimate/Monster_hunter_3_ultimate_sp/lug_cantina.html), and [Village request materials](https://kiranico.com/en/mh3u/item/village-request). The original English quest titles and descriptions were cross-checked against the local USA archive. All 103 changed quest records were validated for their title, original description, goal, client, languages, and binary quest data.
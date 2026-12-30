# Monster Hunter 3 Ultimate mods for Cemu

Custom graphic packs and tools for the USA Wii U version with update v32.

- [Dual Blades - Whirling Dervish](WhirlingDervish/) adds a traveling Demon Mode spin on Kick with a dash cancel and Y follow-up. [Download the ready-to-install ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-Whirling-Dervish-v2-Ready-to-Install.zip). No Python or MH4U dump needed.
- Radial Item Wheel gives you 32 shortcuts with live pouch counts and MH3U icons. [Download the standalone ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-Radial-Item-Wheel-USA-v32.zip).
- Great Sword - True Charged Slash r5 adds Iceborne motion values and a powered finisher after a weak-spot hit. [Download the standalone ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/Great-Sword-World-Tackle-and-TCS-USA-v32-r5.zip).
- Automatic Pouch Restock restores your saved pouch after each quest and remembers it across game restarts. [Download the standalone ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/Automatic-Pouch-Restock-USA-v32.zip).
- Quest Clear Shortcut lets you finish an active hunt or delivery quest with a controller shortcut. [Download the standalone ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/Quest-Clear-Shortcut-USA-v32.zip).
- Quest Damage Summary shows total and peak hit damage per hunter, damage share and percentage of target maximum HP. Experimental. [Download the standalone ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-Quest-Damage-Stats-USA-v32-test.zip) · [Instructions](QuestStats/README.txt).
- Damage Numbers shows the damage of each hit where it lands on the monster. Prototype. [Download the standalone ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-Damage-Numbers-USA-v32.zip).
- Long Sword - Iceborne Counters adds smoother Special Sheathe, Iai Slash, Foresight and Spirit Jumping Slash. [Download the Windows installer](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/LongSwordIceborne-Installer.zip) · [Download the source builder](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/Long-Sword-Iceborne-USA-v32-builder.zip) · [Build and controls](LongSwordIceborne/README.md).
- Endless Whetstones and Tools keeps your whetstones when you sharpen and stops pickaxes, bug nets and harpoons from breaking.
- Full Map From The Start shows the whole local map without picking up the Map.
- TEST - Long Sword Always Max Red Spirit Gauge keeps the gauge full and red. For testing only.
- Village, Hub & Canteen Guide marks Village and Port progression quests and ingredient unlocks, including the choice quests and Village urgent quests. [Download the builder](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-Village-Hub-Canteen-USA-v32-builder.zip) · [Install and canteen checklist](HUB-KEYS.md).
- Always Mark Large Monsters shows large monsters on the local map without equipment slots. A marker flashes when that monster is weak enough to capture.
- Free Smithy Materials v2 waives material costs while retaining the original smithy discovery checks and zenny prices.
- Free Village Requests waives all resource point and item costs at Junior in Moga Village while retaining normal request progression and rewards. [Download the standalone ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-Free-Village-Requests-USA-v32.zip).
- Monster Weakness Icons adds native elemental weakness badges to monster portraits and supports the existing smithy and quest guides. [Download the combined builder](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-Monster-Weakness-USA-v32-builder.zip) · [Installation](MonsterWeakness/README.md).
- Weapon Rank Guide v2 audits all 1,414 US weapons against material availability, gathering zones and prerequisite upgrades, and marks the Village canteen requests. [Download the standalone builder](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-Weapon-Rank-Guide-USA-v32-v2-builder.zip) · [Install, label legend and audit](WeaponRankGuide/README.md).

- Monster Status Weakness Icons shows poison, paralysis, sleep, blast, exhaust and stun effectiveness with native icons and red immunity slashes. [Download the combined builder](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-Monster-Status-Weakness-USA-v32-builder.zip) · [Install instructions](STATUS-WEAKNESS.md).

## Radial Item Wheel

[Download the wheel ZIP for Windows x64](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-Radial-Item-Wheel-USA-v32.zip) · [Controls and starter pages](ItemWheel/README.txt) · [Display source](ItemWheel/ItemWheel.cs)

1. Close Cemu. Extract the ZIP and copy the `ItemWheel` and `portable` folders into the folder containing `Cemu_release.exe`. Merge the folders. If you already have the earlier wheel, replace only `ItemWheel/ItemWheel.exe` to keep your shortcuts.
2. In Cemu, open Options > Graphic packs > Monster Hunter 3 Ultimate > Mods and enable **Radial Item Wheel**. Use the Wii U GamePad profile.
3. Start MH3U, then run `ItemWheel/ItemWheel.exe` each time you play. The display closes with Cemu. It reads the English USA v32 update's icons locally and uses drawn symbols if they are unavailable.

| While on a quest | Action |
| --- | --- |
| Hold L (Xbox LB) | Open the wheel above the item bar |
| Aim the right stick, then center it while holding L | Use the highlighted item once |
| Release L before centering | Cancel |
| Tap a D-pad direction while holding L | Switch between four pages |
| Select an item on the normal bar, then hold L, aim and click the right stick | Assign the item to that slot |

The wheel uses items in your pouch and does no crafting. It saves the 32 shortcuts in the pack's `patch_wheel.asm`. Disable the pack when playing without the display because shortcuts can still activate. Multiplayer and underwater use are untested.

The standalone ZIP includes the display executable. To build it yourself from this repository, open PowerShell in the repository's `ItemWheel` folder and run the following command with the .NET Framework 4.x compiler installed.

```powershell
& "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /platform:x64 /optimize+ /r:System.Drawing.dll /r:System.Windows.Forms.dll /out:ItemWheel.exe ItemWheel.cs
```

## Great Sword - True Charged Slash

[Download Great Sword r5 for USA v32](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/Great-Sword-World-Tackle-and-TCS-USA-v32-r5.zip)

In World style, True Charged Slash uses Iceborne motion values. The first hit must deal damage on a cut hitzone of 45 or higher to power up the second hit. At full charge, the two hits are 22 + 211 MV, or 22 + 264 MV when powered. The finisher retains the heavier hitstop from r4.

The pack includes selectable World and Classic styles, smoother charge transitions, a wider shoulder tackle, and more forward travel on True Charged Slash. You can tackle out of both forward and side rolls.

1. Close Cemu. Copy `MH3U_TrueChargedSlash` from the ZIP's `graphicPacks` folder into your Cemu `graphicPacks` folder. Portable installations use `portable/graphicPacks`. Replace the two existing files if upgrading.
2. Open Cemu > Options > Graphic packs > Monster Hunter 3 Ultimate > Mods and enable **Great Sword - True Charged Slash**.
3. Use the Wii U GamePad profile. Equip a Great Sword in town. Hold **L3** and tap **D-pad Up** for World or **D-pad Down** for Classic. World is the default each launch.

| World move | Input on land |
| --- | --- |
| Strong Charged Slash | Hold overhead again as the first slash connects. |
| True Charged Slash | Hold overhead again during Strong recovery. Release for both hits. |
| Tackle | Tap wide slash during a charge, after a kick or wide slash, or as you recover from a forward or side roll with the sword drawn. |
| Double tackle into True | Hold charge through the first landing. Tap wide during the next charge, hold charge through the second landing, then release. |
| Leaping Wide Slash | Tap wide again as the tackle lands. |
| Strong Wide Slash | Tap wide during Strong recovery. |

The pack runs in Cemu without a separate World or Blender installation. The r5 damage logic passed offline checks and loaded in Cemu. Live hunt testing is pending for r5.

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

## Damage Numbers

[Download the ZIP for Windows x64](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-Damage-Numbers-USA-v32.zip) · [Instructions](DamageNumbers/README.txt) · [Overlay source](DamageNumbers/DamageNumbers.cs)

1. Close Cemu and extract the ZIP. Copy `MH3U_DamageNumbers` from the extracted `graphicPacks` folder into Cemu's `graphicPacks` folder. For a portable install, use `portable/graphicPacks`. Keep the `DamageNumbers` folder anywhere you like.
2. In Cemu, open Options > Graphic packs > Monster Hunter 3 Ultimate > Mods and enable **Damage Numbers**. Close Cemu.
3. Run `DamageNumbers/DamageNumbers.exe`. The first time, choose `Cemu.exe` and your game file. It can create a **Play MH3U** desktop shortcut that starts the game and the numbers together.

Orange and yellow are strong hits, white is normal and grey is weak. Small blue numbers come from other hunters, bombs and other sources. The pack records hits without changing damage. Multiplayer and underwater use are untested.

## Long Sword

The current Iceborne Counters release is available as a [source builder](LongSwordIceborne/README.md). The instructions below are for the legacy pack. Enable only one Long Sword pack.

Copy `graphicPacks/MH3U_LongSwordWorld` into Cemu's `graphicPacks` folder and enable **Long Sword - Special Sheathe, Iai and Helm Breaker**. Presets change the damage of the new moves (1.0x, 0.8x or 1.25x).

Equip a Long Sword in town and hold **L3** (left stick click). Tap **D-pad Up** for World style, or **D-pad Down** for Classic MH3U style. The game plays a confirmation sound. World is the default each launch. The shortcut is independent of the Great Sword style toggle.

Buttons below are for an Xbox pad mapped by position. While a Long Sword is drawn, RT (GamePad ZR) is the spirit button. RB (GamePad R) still works too.

| Move | Input |
| --- | --- |
| Special Sheathe | RT + A during or just after an attack |
| Iai Slash | Y or B in the stance |
| Iai Spirit Slash | RT in the stance. Counters physical attacks and roars in its first 12 frames, as in World |
| Spirit Thrust | RT + Y. A two-step run-up, steered with the left stick. Dodge to stop |
| Helm Breaker | Follows a Spirit Thrust that hits while the gauge has a colour, and spends one colour. Steer in the air with the left stick |

Leave the stance with a dodge. The pack uses motions already in the game. Solo and on land only: multiplayer and underwater use are untested. The stance was fitted to the hunter's skeleton, so some armor may clip.

## Restore

For the wheel and Damage Numbers, follow their instructions above so you also install the Windows display.

1. Download this repository, then extract the ZIP.
2. For the rank guide, run the command below from the extracted folder using Python 3. Supply the original update archive from your own v32 installation. The script builds the English resource inside the rank guide pack.
3. Close Cemu and copy the folders for the packs you have prepared inside this repository's graphicPacks folder into your Cemu graphicPacks folder.
4. Start Cemu, open Options → Graphic packs → Monster Hunter 3 Ultimate → Mods, and enable the packs you want.

```powershell
py build_rank_guide.py "C:\path\to\mlc01\usr\title\0005000e\10118300\content\nativeCafe\arc\ID\ID_lb_eng.arc"
```

Great Sword - True Charged Slash, Automatic Pouch Restock, Quest Clear Shortcut, Always Mark Large Monsters, Free Smithy Materials, Long Sword, Endless Whetstones and Tools, and Full Map From The Start work directly from the repository. For the multiplayer bundle, Event Quest Fix, and FPS pack, use [MH3U Revival](https://github.com/Matt-Wood-23/mh3u-revival). Rank estimates use [MH3U Database](https://github.com/dbooga/MonsterHunter3UDatabase) and the [Port quest listings](https://www.monsterhunterwiki.org/wiki/MH3U/Quests/Port_Quests).

[Download Long Sword Iceborne � ready-to-install ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/Long-Sword-Iceborne-Ready-to-Install.zip)

[True Weapon Stats � download ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-True-Weapon-Stats-USA-v32.zip) removes displayed attack and elemental inflation. USA v32.

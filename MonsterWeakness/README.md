# Monster Weakness Icons

Monster portraits show small color-coded badges using the original MH3U elemental symbols. The guide covers 49 distinct large-monster portraits, including multi-target quests. Ties and state-dependent weaknesses display two badges. Alatreon and Dire Miralis share the question-mark portrait, so their original quest titles receive `[I/D]` or `[D]` instead. Event titles stored separately by the game may still use their original text.

Element recommendations use the local MH3U hitzone database, averaging the documented elemental values over body parts. Barroth, Jade Barroth and the two Agnaktor variants show their armor-state alternatives. The badge is an elemental recommendation, independent of raw damage or individual weapon builds.

## Install

1. Download and extract the standalone builder ZIP. Install Python 3 and Pillow (`py -m pip install Pillow`).
2. Pass the original USA update v32 ID folder and the original USA base-game quest archive (or extracted base-game folder). Both files come from your own game.

```powershell
py build_weakness.py "C:\path\to\mlc01\usr\title\0005000e\10118300\content\nativeCafe\arc\ID" "D:\Games\MH3U USA"
```

3. Close Cemu. Copy the two generated folders `MH3U_WeaponRankGuide` and `MH3U_HubKeyQuests` from the builder's `graphicPacks` folder into your Cemu graphicPacks folder (or `portable/graphicPacks`). Merge with older installs. Enable Weapon Rank Guide and Village, Hub & Canteen Guide.

They combine the portraits with the existing smithy rank labels, Village request markers, Hub and Village key quests and canteen guide. The builder uses your local UI artwork and edits only the portrait texture. Offline archive validation passed. The data sources are [MH3U Database](https://github.com/dbooga/MonsterHunter3UDatabase) and [MH3U elemental weakness reference](https://gamefaqs.gamespot.com/3ds/642342-monster-hunter-3-ultimate/faqs/68671).
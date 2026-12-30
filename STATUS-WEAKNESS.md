# Monster Status Weakness Icons

Native MH3U icons show poison, paralysis, sleep, blast, exhaust and stun on large monster portraits. Green means effective, cream means small effect, amber means resistance, and a red slash means immune. A blue question mark means the shared elder dragon portrait has different ratings. Alatreon and Dire Miralis quest titles include a status warning where the title can be edited.

## Build and install

1. Extract the builder ZIP. Install Python 3 and Pillow with `py -m pip install Pillow`.
2. Run the following command with paths to your own original USA v32 update ID folder and original USA base-game quest archive (or extracted base-game folder).

```powershell
py build_status_weakness.py "C:\path\to\mlc01\usr\title\0005000e\10118300\content\nativeCafe\arc\ID" "D:\Games\MH3U USA"
```

3. Close Cemu. Merge the generated `graphicPacks/MH3U_WeaponRankGuide` and `graphicPacks/MH3U_HubKeyQuests` folders into Cemu's graphicPacks folder (portable installs use portable/graphicPacks). Enable Weapon Rank Guide and Village, Hub & Canteen Guide.

These packs also include elemental badges, weapon rank labels and canteen and quest markers. The builder uses your local game artwork. Ratings are qualitative and come from https://mhkita.com/mh3u/monster/big. Some separately stored event titles may retain their original text.

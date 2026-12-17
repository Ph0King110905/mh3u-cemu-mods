# Hub Key Quest Markers

For the USA Wii U version of Monster Hunter 3 Ultimate with update v32, in English. Look for **[KEY] Playing with Fire** at the Port Tanzia counter.

1. Download and extract the ZIP. Have Python 3 and your own extracted USA base game handy.
2. Open a terminal in the extracted ZIP folder. Run the command below, replacing the path with the folder that contains your game's `content` directory. You can also pass the full path to `content/nativeCafe/arc/quest/us/quest00.arc`.
3. Close Cemu. Copy the generated `graphicPacks/MH3U_HubKeyQuests` folder into your Cemu `graphicPacks` folder.
4. Open Cemu → Options → Graphic packs → Monster Hunter 3 Ultimate → Mods and enable **Hub Key Quest Markers**. Restart the game.

```powershell
py build_hub_keys.py "D:\Games\MH3U USA"
```

With a WUX disc image, extract the USA quest archive from your own image first. On Linux use `python3` in place of `py`.

The builder edits the English titles in a local copy. Quest IDs were cross-checked against the [Cha-Cha Plus key quest table](https://github.com/SilversRayGA/Cha-Cha-Plus/tree/HEAD/mods/key-quests) and the [Port quest list](https://kiranico.com/en/mh3u/quest/port).

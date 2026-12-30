DAMAGE NUMBERS FOR MONSTER HUNTER 3 ULTIMATE (CEMU)
USA version with update v32. Windows x64. Prototype.

Shows the damage of each hit where it lands on the monster. It does not change
damage. The overlay only reads Cemu's memory.

INSTALL
1. Close Cemu.
2. Copy graphicPacks\MH3U_DamageNumbers into Cemu's graphicPacks folder.
   Portable Cemu:  portable\graphicPacks
   Otherwise:      %APPDATA%\Cemu\graphicPacks
3. Put the DamageNumbers folder anywhere you like and keep it there.
4. In Cemu, open Options > Graphic packs > Monster Hunter 3 Ultimate > Mods and
   enable Damage Numbers. Close Cemu.

PLAY
Run DamageNumbers.exe. The first time, it asks for Cemu.exe and your game file,
and offers to create a "Play MH3U" desktop shortcut. After that, the shortcut
starts the game and the numbers together. The overlay closes with Cemu.
If Cemu is already open, DamageNumbers.exe only adds the numbers.
To choose different files, delete DamageNumbers.txt and run it again.
The display owns the selected Cemu viewport so it can remain visible in fullscreen as well as windowed or borderless mode.

COLOURS
Orange  strongest hits        White  normal hits
Yellow  strong hits           Grey   weak hits or bounces
Small blue  other hunters, bombs and other sources

NOT TESTED OR NOT INCLUDED
Multiplayer and underwater hunts are untested. Poison and other damage over time
are not expected to show. Windows may warn about an unknown publisher because
the program is not signed. DamageNumbers.cs is the full source, and the build
command is at the top of that file.
Blast damage appears in orange with a BLAST label. Poison ticks appear in purple.

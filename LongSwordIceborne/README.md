# Ready-to-install download

[Download the ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/Long-Sword-Iceborne-Ready-to-Install.zip). Extract its MH3U_LongSwordIceborne folder into Cemu graphicPacks while Cemu is closed. Enable Long Sword - Iceborne Counters and disable the legacy Long Sword pack. No World extraction or Python needed.

# Long Sword - Iceborne Counters

For MH3U USA update v32 in Cemu. This is the source builder for the latest tested Long Sword style. Animation data is generated locally from your own extracted Monster Hunter World: Iceborne files.

## Windows installer

Download the [installer ZIP](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/LongSwordIceborne-Installer.zip), extract it, and run **Start Installer.cmd**. [Instructions](INSTALLER.md). The installer guides you through extracting your own animation file, then builds and installs the pack.

## Build and install

1. Extract this folder. Install Python 3.10 or later and NumPy (`py -m pip install numpy`).
2. Extract `hm/wp/wp03/mot/w03_00/w03_00.lmt` from your World installation using your usual game archive extractor.
3. Open PowerShell in this folder and run:

```powershell
py build.py "C:\path\to\w03_00.lmt"
```

4. Close Cemu. Copy the resulting `MH3U_LongSwordIceborne` folder into Cemu's `graphicPacks` folder (or `portable/graphicPacks` in a portable install).
5. Enable **Long Sword - Iceborne Counters**, and disable **Long Sword - Special Sheathe, Iai and Helm Breaker** if installed. They share hooks.

## Controls

With a Long Sword equipped in town, hold L3 and tap D-pad Up to select Iceborne style or Down for Classic. Iceborne is the default each restart. The controls below use the Xbox face-button layout and the spirit trigger.

- RT + A after an attack, then Y or B for Iai Slash, or RT for Iai Spirit Slash.
- RT + B after an attack for Foresight Slash. With at least 10 spirit, evade a hit, land the return slash, and tap RT for Spirit Roundslash.
- RT + Y with the sword drawn, including from idle, for Spirit Thrust. A hit with white, yellow or red spirit color leads to Helm Breaker.
- Y + B for Fade Slash, then RT for Spirit Jumping Slash, RT for Spirit Blade III, and RT for Spirit Roundslash if you have enough gauge. Early input buffers until the retreat has progressed. Later presses can follow up immediately.
- Iai Spirit Slash no longer inherits an unintended Spirit Roundslash on repeated trigger presses.

General special-move inputs have a shorter recovery buffer of 18 frames. Repeated Foresight or Spirit Thrust inputs during their own animations cannot queue a second copy. The dedicated Fade Slash and Spirit Jumping Slash follow-ups retain their combo timing.

Spirit Jumping Slash uses 18 MV with low spirit and 28 MV with at least 20 spirit. The animation and its movement are derived from your extracted file. Tested in solo land hunts and through offline input, damage and pose checks. Multiplayer behavior has not been verified.

The generated graphic pack is specific to the supported game update. The builder ZIP contains source and instructions; it does not contain game motion files or generated animation tables.

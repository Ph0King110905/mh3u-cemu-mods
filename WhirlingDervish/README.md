# Dual Blades - Whirling Dervish

For MH3U USA v32 on Cemu. Tested in solo land quests. Multiplayer sync is untested. The finishing pose has a shoulder correction, although some crossing may still be visible.

## Ready-to-install ZIP

1. [Download Whirling Dervish v2](https://github.com/Ph0King110905/mh3u-cemu-mods/raw/refs/heads/main/downloads/MH3U-Whirling-Dervish-v2-Ready-to-Install.zip) and extract it. The animation is included.
2. Close Cemu and copy the extracted **MH3U_WhirlingDervish** folder into **graphicPacks**. Replace the previous version if installed.
3. Enable **Monster Hunter 3 Ultimate > Mods > Dual Blades - Whirling Dervish** in Graphic Packs and launch the game.

## Optional local build

Only use the [builder ZIP](../downloads/Whirling-Dervish-USA-v32-Builder.zip) if you want to generate the animation yourself.


1. Extract the ZIP into a new folder. Install Python 3 with the Windows launcher and run `py -3 -m pip install numpy` in a terminal.
2. Double-click **Build.cmd** and select your own readable MH4U USA .3ds dump. The builder reads the Dual Blades motion locally. Encrypted images are unsupported.
3. Close Cemu. Copy the generated **MH3U_WhirlingDervish** folder into Cemu's **graphicPacks** directory. Enable **Monster Hunter 3 Ultimate > Mods > Dual Blades - Whirling Dervish** in Graphic Packs, then launch the game.

## Controls

With Dual Blades drawn in Demon Mode, tap Kick while standing or walking on land. Press Y (Xbox layout) at the paired finish to continue attacking, or dash mid-spin to cancel the remaining hits. The four cuts have 8 base MV each and the paired finish has 11 per blade, for 54 total. Native MH3U elemental scaling applies.

Disable the pack and restart Cemu to remove the move.

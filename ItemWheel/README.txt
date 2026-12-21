Radial Item Wheel for Monster Hunter 3 Ultimate
USA Wii U v32 | Cemu portable on Windows x64 | test build

This wheel uses items from your current quest pouch. There is no crafting.
The Cemu pack handles the GamePad controls and calls the game's touch item
shortcut. The separate Windows display reads the wheel and pouch state.
The wheel appears just above the item bar in the game window.

ITEM ART
The display loads MH3U item icons at startup from the installed English
USA v32 update under portable/mlc01. It reads ID_com_eng.arc directly and
uses the same item types and colors as the game. If the file is missing or
incompatible, the display uses the previous drawn symbols instead.
To upgrade an existing wheel installation, exit the display and replace
only ItemWheel/ItemWheel.exe. Keep your own patch_wheel.asm for saved slots.

INSTALL
Close Cemu. Copy ItemWheel and portable into the folder containing
Cemu_release.exe. Enable Monster Hunter 3 Ultimate > Mods > Radial Item Wheel.
Start MH3U and run ItemWheel/ItemWheel.exe. Run it once each time Cemu starts.
Use windowed or borderless mode if the overlay is hidden by fullscreen.
The helper exits when Cemu closes. Use a Wii U GamePad profile.

CONTROLS
Hold L (Xbox LB) on a quest to open the wheel. Keep holding it.
Aim the right stick. Center the stick to request one use.
Release L before centering to cancel. The left stick still moves your hunter.
Tap D-pad Up, Right, Down or Left while holding L to switch pages.
The number beside each icon is the amount in your pouch. Zero means empty.
The game's restrictions still apply. Try it with the weapon put away.

ASSIGN AN ITEM
Select the desired item using the normal item bar. With L held, point
the right stick at its new slot and click that stick once. Let go of L.
The wheel binds the item by ID, so sorting your pouch is fine. The display
saves new bindings to the marked table in patch_wheel.asm for the next run.
One set of four pages is shared per installation. Back up the pack before
updating if you want to retain your edits.

STARTER PAGES (clockwise from the top)
Up     Mega Potion, Potion, Cool Drink, Hot Drink, Whetstone, Nulberry,
       Herb, First-aid Med
Right  Shock Trap, Pitfall Trap, Tranq Bomb, Paintball, Flash Bomb,
       Sonic Bomb, Dung Bomb, Farcaster
Down   Mega Demondrug, Mega Armorskin, Mega Dash Juice, Well-done Steak,
       Ration, Max Potion, Lifepowder, Antidote
Left   Old Pickaxe, Old Bug Net, Worm, BBQ Spit, Adamant Seed,
       Antidote Herb, Might Seed, Mini Whetstone

Disable Radial Item Wheel in Graphic packs before playing without the display.
While enabled, the shortcuts can still fire if the display is closed.
The wheel does not pause a hunt. Multiplayer and underwater use are untested.

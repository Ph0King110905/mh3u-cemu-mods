"""Build the English Village, Port Tanzia and canteen guide from the player's USA quest archive."""

import argparse
import hashlib
from pathlib import Path
import struct
import zlib

SOURCE_SHA256 = "87f195b9158a744d0cc6249757f34c4ef250a829fbe380b642f28140c083e338"
PORT_KEYS = {
    11105, 11109, 11110, 11112, 11204, 11205, 11208, 11210, 11306, 11311,
    11312, 11317, 11411, 11412, 11413, 11504, 11505, 11508, 11509, 11609,
    11611, 11616, 11618, 11619, 11621, 11622, 11623, 11626, 11628, 11703,
    11705, 11706, 11708, 11710, 11714, 11715, 11718, 11720, 11721, 11723,
}

# IDs are the quest IDs stored in the original archive, including village
# prefixes 01xxx (ordinary quests) and 02xxx (urgent quests).
VILLAGE_KEYS = {
    1101: "Harvest 'Shroom", 1102: "Farm Aid", 1103: "Guts: It's What's for Dinner",
    1204: "Bear Trap", 1205: "Pain in the Plains",
    1302: "Playing with Fire", 1304: "Save Our Boat", 1306: "Leading the Charge",
    1407: "Dragon Lady",
    1506: "Walk 'n' Roll", 1507: "The Desert Gourmand", 1508: "The Wrath of Rathalos",
    1509: "A Bard's Tale", 1512: "The Volcano's Fury",
    1605: "Bye-Bye, Bloom", 1607: "Pink Queen of the Peaks", 1611: "The Jaggia Menace",
    1702: "Snowball Fight", 1704: "Shocking Development", 1711: "Rockslide",
    1803: "The Fisherman's Fiend", 1805: "Denizen of the Molten Deep",
    1807: "The Moving Mountain", 1810: '"Brachydios" Means Trouble',
    1901: "Jumping at Shadows", 1902: "Desert Storm", 1903: "Heaven and Earth",
    1904: "Midnight Madness", 1907: "Ace in the Hole", 1908: "Echo Location",
}
VILLAGE_URGENTS = {
    2201: "No Love for Ludroth", 2301: "Shakalaka Savior", 2401: "Accident Investigation",
    2402: "Trial of the Sea Dragon", 2501: "Fell the Lagiacrus!", 2502: "Save Moga Village!",
    2503: "Shakalaka Savior II", 2601: "Poison Control", 2701: "Splash Damage",
    2801: "Masked Robbery", 2901: "Howl at the Moon", 2902: "Conqueror of Land and Sea",
    2903: "Into the Fire", 2904: "Mark of a Hero", 2905: "The Brilliant Darkness",
}
CHOICE_QUESTS = {
    1403: ("Hunter Killer", "2/5"), 1406: ("The Snowbound Slider", "2/5"),
    1402: ("Leader of the Icepack", "2/5"), 1404: ("Lost in Blue", "2/5"),
    1405: ("Cold Stones", "2/5"), 1503: ("The Lord of the Seas", "1/2"),
    1502: ("Heat Exhaustion", "1/2"),
}
# Food type and a concise instruction to display at the start of the English
# quest description. The original title, client, goal and quest data are kept.
CANTEEN_QUESTS = {
    2201: ("No Love for Ludroth", "FOOD", "Unlocks the village canteen.\r\nTalk to the Itinerant Cook."),
    1205: ("Pain in the Plains", "GRAIN", "Grain upgrade: Jumbo Bread.\r\nTalk to the Itinerant Cook."),
    2301: ("Shakalaka Savior", "VEG", "Vegetable upgrade: Rapscallion.\r\nTalk to the Head Farmer."),
    2401: ("Accident Investigation", "GRAIN", "Grain upgrade: Heaven Bread.\r\nTalk to the Itinerant Cook."),
    2501: ("Fell the Lagiacrus!", "VEG", "Vegetable upgrade: Fatty Tomato.\r\nTalk to the Head Farmer."),
    2502: ("Save Moga Village!", "VEG", "Vegetable upgrade: King Truffle.\r\nTalk to the Head Farmer after\r\nrepelling Ceadeus."),
    1811: ("[Canteen] The Endless Hunt", "DAIRY", "Dairy upgrade: Kirin Butter."),
    11107: ("[Canteen] The Fisher King", "FISH", "Fish upgrade: Hairy Tuna."),
    11111: ("[Canteen] Forecast: Lagombi", "DAIRY", "Dairy upgrade: Buffalo Butter."),
    11207: ("[Canteen] Road Work", "MEAT", "Meat upgrade: Popo Tongue."),
    11314: ("[Canteen] Grab a Gobul!", "MEAT", "Meat upgrade: King Turkey."),
    11406: ("[Canteen] Fishing Failure", "FISH", "Fish ingredient upgrade: Pink Caviar."),
    11506: ("[Canteen] End of the Roads", "MEAT", "Meat upgrade: Dragon Head."),
    11510: ("[Canteen] Desert Rumble!", "DRINK", "Drink upgrade: Panish.\r\nRequires the Dragonship Duty\r\nvillage request."),
    11725: ("[Canteen] Cold Day in Hell", "DRINK", "Drink ingredient upgrade: Blessed Wine."),
    11809: ("[Canteen] Submarine Struggle", "DRINK", "Drink ingredient upgrade: Goldenfish Brew."),
    12202: ("Double Trouble", "DRINK", "Unlocks drinks at the canteen.\r\nTalk to the Port Guildmaster."),
}
GUIDE_NOTES = {
    1403: "Complete any 2 of the 5 [2/5]\r\nquests to unlock Trial of the\r\nSea Dragon.",
    1406: "Complete any 2 of the 5 [2/5]\r\nquests to unlock Trial of the\r\nSea Dragon.",
    1402: "Complete any 2 of the 5 [2/5]\r\nquests to unlock Trial of the\r\nSea Dragon.",
    1404: "Complete any 2 of the 5 [2/5]\r\nquests to unlock Trial of the\r\nSea Dragon.",
    1405: "Complete any 2 of the 5 [2/5]\r\nquests to unlock Trial of the\r\nSea Dragon.",
    1503: "Complete either this or Heat\r\nExhaustion to unlock Shakalaka\r\nSavior II.",
    1502: "Complete either this or The\r\nLord of the Seas to unlock\r\nShakalaka Savior II.",
    1508: "Requires Ancient Mask request.\r\nTake Cha-Cha to the statue\r\nbehind the farm waterfall.",
    2502: "Bring Cha-Cha and Kayamba.\r\nComplete all 5-star key quests.",
    2904: "Final challenge. Complete the\r\nother village quests to unlock.",
    2905: "Final challenge. Complete\r\nMark of a Hero to unlock.",
}


def read_group(data, offset):
    """Read the five length-prefixed UTF-8 language variants."""
    fields = []
    for _ in range(5):
        length = struct.unpack_from("<I", data, offset)[0]
        start = offset + 4
        end = start + length
        if end > len(data) or length > 4096:
            raise ValueError("Invalid quest text group")
        fields.append((offset, end, data[start:end].decode("utf-8")))
        offset = end
    return fields, offset


def replace_english(data, field, text):
    start, end, _ = field
    payload = text.encode("utf-8")
    return data[:start] + struct.pack("<I", len(payload)) + payload + data[end:]


def guide_text(quest, number):
    if quest[:4] != b"QTDS" or quest[4:8] != b"\x05\x00\x00\x00":
        raise ValueError(f"Unexpected quest format {number}")
    titles, at = read_group(quest, 8)
    if struct.unpack_from("<H", quest, at)[0] != number:
        raise ValueError(f"Quest ID mismatch: {number}")
    original = titles[0][2]
    expected = VILLAGE_KEYS.get(number) or VILLAGE_URGENTS.get(number)
    if number in CHOICE_QUESTS:
        expected = CHOICE_QUESTS[number][0]
    if number in CANTEEN_QUESTS:
        expected = CANTEEN_QUESTS[number][0]
    if expected is not None and original != expected:
        raise ValueError(f"Quest {number}: expected {expected}, found {original}")

    tag = "KEY" if number in PORT_KEYS or number in VILLAGE_KEYS else None
    if number in VILLAGE_URGENTS or number == 12202:
        tag = "URG"
    if number in CHOICE_QUESTS:
        tag = CHOICE_QUESTS[number][1]
    notes = []
    if number in CANTEEN_QUESTS:
        _, food, note = CANTEEN_QUESTS[number]
        tag = f"{tag}+{food}" if tag else food
        notes.append(note)
    if number in GUIDE_NOTES:
        notes.append(GUIDE_NOTES[number])
    if notes:
        _, at = read_group(quest, at + 2)  # goal
        _, at = read_group(quest, at + 24) # failure text
        _, at = read_group(quest, at + 6)  # client
        descriptions, _ = read_group(quest, at)
        original_description = descriptions[0][2]
        quest = replace_english(quest, descriptions[0], "\r\n".join(notes) + "\r\n\r\n" + original_description)
    if not tag:
        raise ValueError(f"Missing marker for quest {number}")
    # Keep the original quest name; replace the stock generic Canteen prefix
    # with the more informative food category so the title stays compact.
    title = original[len("[Canteen] "):] if original.startswith("[Canteen] ") else original
    return replace_english(quest, titles[0], f"[{tag}] {title}")

PACK = Path(__file__).resolve().parent / "graphicPacks" / "MH3U_HubKeyQuests"
RESOURCE = Path("content/nativeCafe/arc/quest/us/quest00.arc")


def build(source):
    if hashlib.sha256(source).hexdigest() != SOURCE_SHA256:
        raise ValueError("Expected the original USA base game's " + RESOURCE.as_posix())
    count = int.from_bytes(source[6:8], "big")
    output = bytearray(source[:struct.unpack_from(">I", source, 88)[0]])
    quest_ids = set(PORT_KEYS) | set(VILLAGE_KEYS) | set(VILLAGE_URGENTS) | set(CHOICE_QUESTS) | set(CANTEEN_QUESTS)
    targets = {f"quest\\us\\q_{number:05d}".encode(): number for number in quest_ids}
    for index in range(count):
        header = 12 + 80 * index
        name = source[header:header + 64].split(b"\0", 1)[0]
        size, flags, offset = struct.unpack_from(">III", source, header + 68)
        payload = source[offset:offset + size]
        if name in targets:
            number = targets.pop(name)
            quest = guide_text(zlib.decompress(payload), number)
            payload = zlib.compress(quest, 9)
            flags = (len(quest) << 3) | (flags & 7)
        struct.pack_into(">III", output, header + 68, len(payload), flags, len(output))
        output.extend(payload)
    if targets:
        raise ValueError("Missing one or more quest markers.")
    return output


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Original USA quest00.arc or extracted game folder")
    args = parser.parse_args()
    source = args.source / RESOURCE if args.source.is_dir() else args.source
    dest = PACK / RESOURCE
    try:
        result = build(source.read_bytes())
        dest.parent.mkdir(parents=True, exist_ok=True)
        temp = dest.with_suffix(".arc.tmp")
        temp.write_bytes(result)
        temp.replace(dest)
    except (OSError, ValueError) as exc:
        parser.exit(1, f"Could not build the pack: {exc}\n")
    print(f"Ready. Copy {PACK} into your Cemu graphicPacks folder.")


if __name__ == "__main__":
    main()

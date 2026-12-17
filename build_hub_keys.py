"""Build the English Port Tanzia marker pack from the player's USA quest archive."""

import argparse
import hashlib
from pathlib import Path
import struct
import zlib

SOURCE_SHA256 = "87f195b9158a744d0cc6249757f34c4ef250a829fbe380b642f28140c083e338"
KEY_QUESTS = {
    11105, 11109, 11110, 11112, 11204, 11205, 11208, 11210, 11306, 11311,
    11312, 11317, 11411, 11412, 11413, 11504, 11505, 11508, 11509, 11609,
    11611, 11616, 11618, 11619, 11621, 11622, 11623, 11626, 11628, 11703,
    11705, 11706, 11708, 11710, 11714, 11715, 11718, 11720, 11721, 11723,
}
PACK = Path(__file__).resolve().parent / "graphicPacks" / "MH3U_HubKeyQuests"
RESOURCE = Path("content/nativeCafe/arc/quest/us/quest00.arc")


def build(source):
    if hashlib.sha256(source).hexdigest() != SOURCE_SHA256:
        raise ValueError("Expected the original USA base game's " + RESOURCE.as_posix())
    count = int.from_bytes(source[6:8], "big")
    output = bytearray(source[:struct.unpack_from(">I", source, 88)[0]])
    targets = {f"quest\\us\\q_{number}".encode() for number in KEY_QUESTS}
    for index in range(count):
        header = 12 + 80 * index
        name = source[header:header + 64].split(b"\0", 1)[0]
        size, flags, offset = struct.unpack_from(">III", source, header + 68)
        payload = source[offset:offset + size]
        if name in targets:
            targets.remove(name)
            quest = zlib.decompress(payload)
            title_length = int.from_bytes(quest[8:12], "little")
            tag = b"[KEY] "
            quest = quest[:8] + struct.pack("<I", title_length + len(tag)) + tag + quest[12:]
            payload = zlib.compress(quest, 9)
            flags = (len(quest) << 3) | (flags & 7)
        struct.pack_into(">III", output, header + 68, len(payload), flags, len(output))
        output.extend(payload)
    if targets:
        raise ValueError("Missing one or more Port quests.")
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

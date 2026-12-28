import hashlib, json, struct, zlib
from pathlib import Path
import sys

base = Path(__file__).resolve().parent
source = Path(sys.argv[1])
original = source.read_bytes()
guide = json.loads((base / 'rank-labels.json').read_text())
if hashlib.sha256(original).hexdigest() != guide['source_sha256']:
    sys.exit('Expected the original English USA v32 ID_lb_eng.arc.')
# The Village request titles and descriptions share ID_lb_eng.arc with the
# weapon descriptions. Patch both in the same pack so they do not conflict.
REQUEST_TABLE = 56
REQUESTS = {
    49: (b"Reel Deal", b"[FISH]", b"Canteen: Fish ingredient upgrade."),
    50: (b"Milk Run", b"[DAIRY]", b"Canteen: Dairy ingredient upgrade."),
    52: (b"Yeast Rising", b"[GRAIN]", b"Canteen: Grain ingredient upgrade."),
    54: (b"Dragonship Duty", b"[DRINK]", b"Unlocks Desert Rumble!\r\nPort HR5 drink upgrade."),
}


def mark_requests(entries):
    for slot, (name, tag, note) in REQUESTS.items():
        if entries[slot] != name or not entries[slot + 32]:
            raise ValueError(f"Unexpected Village request record {slot}")
        entries[slot] = tag + b" " + entries[slot]
        entries[slot + 32] = note + b"\r\n\r\n" + entries[slot + 32]

count = int.from_bytes(original[6:8], 'big')
output = bytearray(original[:struct.unpack_from('>I', original, 88)[0]])
for index in range(count):
    header = 12 + 80 * index
    size, flags, offset = struct.unpack_from('>III', original, header + 68)
    payload = original[offset:offset + size]
    labels = guide['tables'].get(str(index))
    if labels or index == REQUEST_TABLE:
        table = zlib.decompress(payload)
        length = int.from_bytes(table[32:36], 'big')
        entries = table[-length:].split(b'\0')
        for slot, label in (labels or {}).items():
            entries[int(slot)] = label.encode('ascii') + b'\r\n' + entries[int(slot)]
        if index == REQUEST_TABLE:
            name = original[header:header + 64].split(b'\0', 1)[0]
            if name != b'GUI\\font\\lobby\\Delivery_eng':
                raise ValueError('Unexpected Village request table')
            mark_requests(entries)
        blob = b'\0'.join(entries)
        table = bytearray(table[:-length]) + blob
        struct.pack_into('>I', table, 32, len(blob))
        payload = zlib.compress(table, 9)
        flags = len(table) * 8 + (flags & 7)
    struct.pack_into('>III', output, header + 68, len(payload), flags, len(output))
    output.extend(payload)
target = base / 'graphicPacks/MH3U_WeaponRankGuide/content/nativeCafe/arc/ID/ID_lb_eng.arc'
target.parent.mkdir(parents=True, exist_ok=True)
target.write_bytes(output)
print(target)

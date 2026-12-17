import hashlib, json, struct, zlib
from pathlib import Path
import sys

base = Path(__file__).resolve().parent
source = Path(sys.argv[1])
original = source.read_bytes()
guide = json.loads((base / 'rank-labels.json').read_text())
if hashlib.sha256(original).hexdigest() != guide['source_sha256']:
    sys.exit('Expected the original English USA v32 ID_lb_eng.arc.')
count = int.from_bytes(original[6:8], 'big')
output = bytearray(original[:struct.unpack_from('>I', original, 88)[0]])
for index in range(count):
    header = 12 + 80 * index
    size, flags, offset = struct.unpack_from('>III', original, header + 68)
    payload = original[offset:offset + size]
    labels = guide['tables'].get(str(index))
    if labels:
        table = zlib.decompress(payload)
        length = int.from_bytes(table[32:36], 'big')
        entries = table[-length:].split(b'\0')
        for slot, label in labels.items():
            entries[int(slot)] = label.encode('ascii') + b'\r\n' + entries[int(slot)]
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

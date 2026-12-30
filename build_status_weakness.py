"""Build combined MH3U status, elemental, rank and quest guides from local game files."""
from pathlib import Path
import json
import sys
import build_weakness as combined
from MonsterStatusWeakness import build_status

def main():
    # Use the existing builder's arguments and preserve all its other guides.
    for number, (title, tag) in list(combined.SPECIAL.items()):
        status = "[Pa/Sl/KO OK]" if tag == "[I/D]" else "[Pa/Sl/KO X]"
        combined.SPECIAL[number] = (title, tag + " " + status)
    combined.main()
    ratings = json.loads((build_status.ROOT / "status-ratings.json").read_text(encoding="utf-8-sig"))
    folder = combined.RANK_PACK / combined.ID_PATH
    for name in ("ID_com_eng.arc", "ID_lb_eng.arc"):
        path = folder / name
        combined.write_atomic(path, build_status.patch_arc(path.read_bytes(), ratings))
    print("Status icons added. Install both generated packs with Cemu closed.")

if __name__ == "__main__":
    main()

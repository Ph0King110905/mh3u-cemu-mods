"""Build a combined MH3U weakness, rank and canteen quest resource pack."""
import argparse
import hashlib
from pathlib import Path
import struct
import subprocess
import sys
import zlib

from MonsterWeakness import build_badges

ROOT = Path(__file__).resolve().parent
RANK_PACK = ROOT/'graphicPacks/MH3U_WeaponRankGuide'
QUEST_PACK = ROOT/'graphicPacks/MH3U_HubKeyQuests'
ID_PATH = Path('content/nativeCafe/arc/ID')
QUEST_PATH = Path('content/nativeCafe/arc/quest/us/quest00.arc')
SPECIAL = {
    2905: ('The Brilliant Darkness','[I/D]'),
    12801: ('The Black Flame of Calamity','[D]'),
    20210: ('Where Gods Fear to Tread','[I/D]'),
    20316: ('The Second Coming','[I/D]'),
    20321: ('Fanning the Flames','[D]'),
}


def mark_special_quests(original):
    output=bytearray(original[:struct.unpack_from('>I',original,88)[0]])
    seen=set()
    for i in range(int.from_bytes(original[6:8],'big')):
        header=12+i*80
        name=original[header:header+64].split(b'\0')[0]
        size,flags,offset=struct.unpack_from('>III',original,header+68)
        payload=original[offset:offset+size]
        suffix=name.rsplit(b'_',1)[-1]
        number=int(suffix) if suffix.isdigit() else -1
        if number in SPECIAL:
            expected,tag=SPECIAL[number]
            quest=zlib.decompress(payload)
            length=int.from_bytes(quest[8:12],'little')
            title=quest[12:12+length].decode('utf-8')
            if not title.endswith(expected):
                raise ValueError(f'Unexpected quest title: {number}: {title}')
            revised=(tag+' '+title).encode('utf-8')
            quest=quest[:8]+struct.pack('<I',len(revised))+revised+quest[12+length:]
            payload=zlib.compress(quest,9)
            flags=(len(quest)<<3)|(flags&7)
            seen.add(number)
        struct.pack_into('>III',output,header+68,len(payload),flags,len(output))
        output.extend(payload)
    if seen!=set(SPECIAL):
        raise ValueError('Missing special monster quest titles')
    return output


def write_atomic(path,data):
    path.parent.mkdir(parents=True,exist_ok=True)
    temp=path.with_suffix('.tmp')
    temp.write_bytes(data)
    temp.replace(path)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('update_id_folder',type=Path,help='Original USA v32 content/nativeCafe/arc/ID folder')
    parser.add_argument('quest_archive',type=Path,help='Original USA base game quest00.arc or extracted base game folder')
    parser.add_argument('--preview',type=Path,help='Optional portrait preview PNG')
    args=parser.parse_args()
    lb=args.update_id_folder/'ID_lb_eng.arc'
    common=args.update_id_folder/'ID_com_eng.arc'
    if not lb.is_file() or not common.is_file():
        parser.error('The update ID folder must contain ID_lb_eng.arc and ID_com_eng.arc.')
    subprocess.run([sys.executable,str(ROOT/'build_rank_guide.py'),str(lb)],check=True)
    subprocess.run([sys.executable,str(ROOT/'build_hub_keys.py'),str(args.quest_archive)],check=True)
    weaknesses=build_badges.calculate()
    id_dir=RANK_PACK/ID_PATH
    lb_output=id_dir/lb.name
    write_atomic(lb_output,build_badges.patch_arc(lb_output.read_bytes(),weaknesses,args.preview))
    write_atomic(id_dir/common.name,build_badges.patch_arc(common.read_bytes(),weaknesses))
    quest_output=QUEST_PACK/QUEST_PATH
    write_atomic(quest_output,mark_special_quests(quest_output.read_bytes()))
    print('Ready. Merge both generated graphic pack folders into Cemu, with Cemu closed.')


if __name__=='__main__':main()
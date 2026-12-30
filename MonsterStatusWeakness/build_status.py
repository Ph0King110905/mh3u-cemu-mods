"""Add status resistance badges to an existing local MH3U portrait atlas."""
from pathlib import Path
import argparse, struct, zlib, json, sys
from PIL import Image,ImageDraw
ROOT=Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT.parent/'MonsterWeakness'))
from build_badges import CELLS,TEXTURE_NAME,ELEMENT_ATLAS_NAME,decode,encode_block,block_pos
ORDER=('poison','paralysis','sleep','blast','exhaust','stun')
# Native common icon sheet, 32-pixel cells.
CELLS_STATUS={'poison':(8,1),'paralysis':(6,1),'sleep':(9,1),'blast':(7,8),'exhaust':(10,1),'stun':(7,1)}
BORDERS={'\u25ce':(78,226,107),'\u25cb':(229,225,213),'\u25b3':(237,170,57),'\u00d7':(179,116,50),'--':(207,52,49),'?':(119,172,232)}
def entries(archive):
    for i in range(int.from_bytes(archive[6:8],'big')):
        at=12+80*i
        name=archive[at:at+64].split(b'\0')[0]
        size,flags,offset=struct.unpack_from('>III',archive,at+68)
        yield at,name,flags,archive[offset:offset+size]
def symbols(archive):
    tex=next(zlib.decompress(payload) for _,n,_,payload in entries(archive) if n==ELEMENT_ATLAS_NAME)
    atlas=decode(tex)
    result={}
    for name,(col,row) in CELLS_STATUS.items():
        sprite=atlas.crop((col*32,row*32,col*32+32,row*32+32))
        bounds=sprite.getchannel('A').getbbox()
        assert bounds,name
        result[name]=sprite.crop(bounds)
    return result
def badge(size,icon,rating):
    im=Image.new('RGBA',(size,size),(16,20,24,255)); d=ImageDraw.Draw(im)
    d.rectangle((1,1,size-2,size-2),fill=BORDERS[rating]+(255,))
    d.rectangle((3,3,size-4,size-4),fill=(28,33,39,255))
    sprite=icon.copy()
    sprite.thumbnail((size-7,size-7),Image.Resampling.NEAREST)
    im.alpha_composite(sprite,((size-sprite.width)//2,(size-sprite.height)//2))
    if rating=='--':
        d.line((4,size-5,size-5,4),fill=(30,5,5,255),width=5)
        d.line((4,size-5,size-5,4),fill=(255,48,49,255),width=3)
    if rating=='?':
        d.rectangle((size-7,1,size-2,8),fill=(25,44,69,255))
        d.text((size-7,-1),'?',fill=(240,248,255,255))
    return im
def boxes(cell):
    left,top=(cell%9)*112,(cell//9)*112
    return [(left+4+24*i,top+4,24,status) for i,status in enumerate(ORDER[:4])]+[(left+4+20*i,top+88,20,status) for i,status in enumerate(ORDER[4:])]
def patch_texture(data,ratings,icons,preview=None):
    canvas=decode(data)
    source=canvas.copy()
    result=bytearray(data)
    blocks=set()
    mon=dict(CELLS)
    # Shared question-mark icon, mixed values are explicitly marked unknown.
    mon[35]='Shared elder'
    ratings=dict(ratings)
    ratings['Shared elder']={s:ratings['Alatreon'][s] if ratings['Alatreon'][s]==ratings['Dire Miralis'][s] else '?' for s in ORDER}
    for cell,name in mon.items():
        for x,y,size,status in boxes(cell):
            canvas.paste(badge(size,icons[status],ratings[name][status]),(x,y))
            for by in range(y//4,(y+size)//4):
                for bx in range(x//4,(x+size)//4):blocks.add((bx,by))
    for bx,by in blocks:
        at=16+16*block_pos(bx,by,256)
        result[at:at+16]=encode_block(list(canvas.crop((bx*4,by*4,bx*4+4,by*4+4)).getdata()))
    actual=decode(result)
    for cell in mon:
        x,y=(cell%9)*112,(cell//9)*112
        # Entire central area and bottom-right element badge are identical.
        for rect in [(x,y+28,x+112,y+76),(x+44,y+76,x+112,y+112)]:
            assert actual.crop(rect).tobytes()==source.crop(rect).tobytes()
    if preview:
        bg=Image.new('RGBA',actual.size,(55,65,72,255))
        bg.alpha_composite(actual)
        bg.convert('RGB').save(preview)
    return bytes(result),len(blocks)
def patch_arc(original,ratings,preview=None):
    icons=symbols(original)
    output=bytearray(original[:struct.unpack_from('>I',original,88)[0]])
    count=0
    for at,name,flags,payload in entries(original):
        if name==TEXTURE_NAME:
            raw,blocks=patch_texture(zlib.decompress(payload),ratings,icons,preview)
            payload=zlib.compress(raw,9)
            count+=1
        struct.pack_into('>III',output,at+68,len(payload),flags,len(output))
        output.extend(payload)
    assert count==1
    # Confirm all other entries remain byte-identical even when offsets move.
    for (_,n,f,p),(_,nn,ff,pp) in zip(entries(original),entries(output)):
        assert (n,f)==(nn,ff)
        if n!=TEXTURE_NAME:assert p==pp
    print('Patched',len(CELLS)+1,'portraits;',blocks,'texture blocks')
    return bytes(output)
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('source',type=Path)
    p.add_argument('output',type=Path)
    p.add_argument('--preview',type=Path)
    args=p.parse_args()
    ratings=json.loads((ROOT/'status-ratings.json').read_text())
    assert set(ratings)==set(CELLS.values())|{'Alatreon','Dire Miralis'}
    args.output.parent.mkdir(parents=True,exist_ok=True)
    args.output.write_bytes(patch_arc(args.source.read_bytes(),ratings,args.preview))
if __name__=='__main__':main()


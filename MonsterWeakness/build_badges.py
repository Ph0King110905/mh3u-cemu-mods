"""Mark the MH3U USA v32 monster portrait atlas using local hitzone data.

Produces a local ARC with only the portrait texture changed. The other archive
entries (including any existing rank and Village request labels) are preserved.
"""
from pathlib import Path
import argparse


import json

import struct
import zlib
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent

TEXTURE_NAME = b'GUI\\Texture\\common\\td_icon_m_ID_eng'
ELEMENT_ATLAS_NAME = b'GUI\\Texture\\common\\td_icon01_ID'
ELEMENT_CELLS = {'F':(160,64), 'W':(224,64), 'I':(288,64), 'T':(352,64), 'D':(32,96)}
ELEMENTS = ('F','W','I','T','D')
NAMES = {'F':'Fire','W':'Water','I':'Ice','T':'Thunder','D':'Dragon'}
PALETTE = {'F':(191,58,40),'W':(43,109,201),'I':(30,145,166),'T':(197,157,22),'D':(145,53,158)}
# Coordinates are the 112-pixel cells on the locally decoded US monster atlas.
# The question-mark sprite is shared by Alatreon and Dire Miralis, so it cannot
# be given a single truthful elemental label.
CELLS = {
 17:'Great Jaggi',18:'Great Baggi',19:'Barroth',20:'Uragaan',21:'Qurupeco',
 22:'Rathian',23:'Rathalos',24:'Diablos',25:'Gigginox',26:'Barioth',
 27:'Royal Ludroth',28:'Gobul',29:'Lagiacrus',30:'Agnaktor',31:'Ceadeus',
 32:'Deviljho',33:'Jhen Mohran',36:'Zinogre',37:'Arzuros',38:'Lagombi',
 39:'Volvidon',40:'Great Wroggi',41:'Duramboros',42:'Nibelsnarf',
 45:'Crimson Qurupeco',46:'Baleful Gigginox',47:'Sand Barioth',48:'Jade Barroth',
 49:'Steel Uragaan',50:'Purple Ludroth',51:'Glacial Agnaktor',52:'Black Diablos',
 53:'Nargacuga',54:'Green Nargacuga',55:'Lucent Nargacuga',56:'Pink Rathian',
 57:'Gold Rathian',58:'Azure Rathalos',59:'Silver Rathalos',60:'Plesioth',
 61:'Green Plesioth',62:'Ivory Lagiacrus',63:'Abyssal Lagiacrus',64:'Goldbeard Ceadeus',
 65:'Savage Deviljho',66:'Stygian Zinogre',67:'Rust Duramboros',68:'Brachydios',
 70:'Hallowed Jhen Mohran',
}
# Both state-specific elements are shown for the four armor-dependent monsters.
STATE_CHANGE = {
 'Barroth':('W','F'), 'Jade Barroth':('F','T'),
 'Agnaktor':('W','D'), 'Glacial Agnaktor':('F','D'),
 'Alatreon':('I','D'), 'Dire Miralis':('D',),
}

def calculate():
    result=json.loads((ROOT/'weaknesses.json').read_text(encoding='utf-8'))
    assert len(result)==51 and set(CELLS.values())|{'Alatreon','Dire Miralis'}==set(result)
    return result

def block_pos(x,y,width):
    micro=(y&1)|((x&7)<<1)|((y&6)<<3)
    pipe=((y>>3)^(x>>3))&1
    bank=(((y>>5)^(x>>3))&1)|((((y>>4)^(x>>4))&1)<<1)
    tile=((y>>4)*(width>>5)+(x>>5))*64+micro
    return (tile&15)|((tile&~15)<<3)|(pipe<<4)|(bank<<5)


def decode(data):
    if data[:4]!=b'\x00XET' or data[12:16]!=bytes.fromhex('010c0008'):
        raise ValueError('Unexpected texture format')
    dim=int.from_bytes(data[8:12],'big');width=dim&8191;height=(dim>>13)&8191
    if (width,height) not in ((1024,1024),(512,512)) or len(data)!=16+width*height:
        raise ValueError('Unexpected atlas dimensions')
    linear=b''.join(data[16+16*block_pos(x,y,width//4):32+16*block_pos(x,y,width//4)]
                    for y in range(height//4) for x in range(width//4))
    return Image.frombytes('RGBA',(width,height),linear,'bcn',2)


def rgb565(c):
    return ((c[0]*31+127)//255)<<11|((c[1]*63+127)//255)<<5|((c[2]*31+127)//255)


def expand(c):
    return ((c>>11)*255//31,((c>>5)&63)*255//63,(c&31)*255//31)


def encode_block(pixels):
    """DXT3 alpha and forced four-color interpolation. Fit quantized endpoints."""
    colors=[tuple(p[:3]) for p in pixels]
    candidates=sorted({rgb565(c) for c in colors})
    if len(candidates)==1:
        candidates.append(candidates[0])
    best=None
    for i,a in enumerate(candidates):
        for b in candidates[i:]:
            c0,c1=expand(a),expand(b)
            palette=[c0,c1,tuple((2*x+y)//3 for x,y in zip(c0,c1)),tuple((x+2*y)//3 for x,y in zip(c0,c1))]
            error=0; indices=0
            for j,(color,pixel) in enumerate(zip(colors,pixels)):
                distances=[sum((v-u)**2 for v,u in zip(color,c)) for c in palette]
                k=min(range(4),key=lambda k: distances[k]);error+=distances[k]*pixel[3];indices|=k<<(2*j)
            if best is None or error<best[0]:best=(error,a,b,indices)
    alpha=sum(((p[3]*15+127)//255)<<(4*j) for j,p in enumerate(pixels))
    return struct.pack('<QHHI',alpha,best[1],best[2],best[3])


def element_symbols(original):
    """Extract the authentic single-element sprites from the local UI atlas."""
    for index in range(int.from_bytes(original[6:8],'big')):
        header=12+80*index
        name=original[header:header+64].split(b'\0')[0]
        if name!=ELEMENT_ATLAS_NAME:
            continue
        size,_,offset=struct.unpack_from('>III',original,header+68)
        atlas=decode(zlib.decompress(original[offset:offset+size]))
        if atlas.size!=(512,512):
            raise ValueError('Unexpected native element icon atlas')
        symbols={}
        for element,(x,y) in ELEMENT_CELLS.items():
            sprite=atlas.crop((x,y,x+32,y+32))
            bounds=sprite.getchannel('A').getbbox()
            if bounds is None:
                raise ValueError(f'Missing native element icon {element}')
            symbols[element]=sprite.crop(bounds)
        return symbols
    raise ValueError('Missing native element icon texture')


def make_badge(element,size,symbols):
    badge=Image.new('RGBA',(size,size),(15,21,24,255));draw=ImageDraw.Draw(badge)
    draw.rectangle((2,2,size-3,size-3),fill=(221,220,203,255))
    background=tuple((c*2+15)//3 for c in PALETTE[element])
    draw.rectangle((4,4,size-5,size-5),fill=background+(255,))
    sprite=symbols[element].copy()
    sprite.thumbnail((size-8,size-8),Image.Resampling.NEAREST)
    x=(size-sprite.width)//2;y=(size-sprite.height)//2
    badge.alpha_composite(sprite,(x,y))
    return badge

def badge_boxes(cell,badges):
    size=36 if len(badges)==1 else 32
    left=(cell%9)*112; top=(cell//9)*112
    return [(left+108-size*(len(badges)-n),top+108-size,size,element) for n,element in enumerate(badges)]


def patch_texture(data,weaknesses,symbols,preview=None):
    canvas=decode(data);result=bytearray(data); blocks=set()
    for cell,name in CELLS.items():
        badges=weaknesses[name]['badges']
        for x,y,size,element in badge_boxes(cell,badges):
            canvas.paste(make_badge(element,size,symbols),(x,y))
            for by in range(y//4,(y+size)//4):
                for bx in range(x//4,(x+size)//4):blocks.add((bx,by))
    for bx,by in blocks:
        p=list(canvas.crop((bx*4,by*4,bx*4+4,by*4+4)).getdata()); at=16+16*block_pos(bx,by,256)
        result[at:at+16]=encode_block(p)
    # Decode the actual encoded texture, rather than displaying a mock-up.
    if preview:
        actual=decode(result);bg=Image.new('RGBA',actual.size,(55,65,72,255));bg.alpha_composite(actual);bg.convert('RGB').save(preview)
    return bytes(result),len(blocks)


def patch_arc(original,weaknesses,preview=None):
    count=int.from_bytes(original[6:8],'big');output=bytearray(original[:struct.unpack_from('>I',original,88)[0]])
    hit=0;symbols=element_symbols(original)
    for index in range(count):
        header=12+80*index
        name=original[header:header+64].split(b'\0')[0]
        size,flags,offset=struct.unpack_from('>III',original,header+68);payload=original[offset:offset+size]
        if name==TEXTURE_NAME:
            raw=zlib.decompress(payload);data,blocks=patch_texture(raw,weaknesses,symbols,preview)
            payload=zlib.compress(data,9);hit+=1
            print(f'Patched {len(CELLS)} portraits using {blocks} atlas blocks')
        struct.pack_into('>III',output,header+68,len(payload),flags,len(output));output.extend(payload)
    if hit!=1:raise ValueError('Expected exactly one monster atlas')
    return output


def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('source',type=Path);p.add_argument('output',type=Path);p.add_argument('--preview',type=Path)
    args=p.parse_args();weaknesses=calculate();args.output.parent.mkdir(parents=True,exist_ok=True)
    args.output.write_bytes(patch_arc(args.source.read_bytes(),weaknesses,args.preview))


if __name__=='__main__':main()

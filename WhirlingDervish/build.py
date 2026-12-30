"""Build Whirling Dervish locally from a readable MH4U USA .3ds dump."""
from pathlib import Path
import sys,struct,shutil
db=Path(__file__).resolve().parent
pack=db/'MH3U_WhirlingDervish'
if len(sys.argv)>1:
 src=Path(sys.argv[1])
else:
 from tkinter.filedialog import askopenfilename
 selection=askopenfilename(title="Select your MH4U USA .3ds dump",filetypes=[("3DS dump","*.3ds")])
 if not selection:sys.exit("Cancelled")
 src=Path(selection)
f=src.open('rb')
def read(at,n):
 f.seek(at);return f.read(n)
def i32(at):return int.from_bytes(read(at,4),'little')
def i64(at):return int.from_bytes(read(at,8),'little')
nc=i32(0x120)*512
rom=nc+i32(nc+0x1b0)*512

base=rom+0x1000
assert i32(base)==40
dirT=base+i32(base+12);fileT=base+i32(base+28);data=base+i32(base+36)
def listing(off=0,folder=''):
 par,sib,child,file,_,n=struct.unpack('<6I',read(dirT+off,24))
 path=folder+read(dirT+off+24,n).decode('utf16')+'/'
 while file!=0xffffffff:
  _,file2,s,size,_,n=struct.unpack('<IIQQII',read(fileT+file,32))
  name=read(fileT+file+32,n).decode('utf16')
  yield path+name,(data+s,size)
  file=file2
 while child!=0xffffffff:
  yield from listing(child,path)
  child=i32(dirT+child+4)
files=dict(listing())
import zlib
def arc(key):
 a,n=files['/data/'+key+'.arc']
 for i in range(int.from_bytes(read(a+6,2),'little')):
  name,tp,l,n,o=struct.unpack('<64s4I',read(a+12+i*80,80))
  yield name.rstrip(b'\0').decode(),tp,l,n&0x1fffffff,o+a
def unpack(e):
 name,tp,l,n,a=e
 raw=read(a,l)
 return zlib.decompress(raw) if raw[:1]==b'x' else raw
import collections,numpy as np
def tracks(i):
 a=u(8+4*i)
 for j in range(u(a+4)):
  yield struct.unpack_from('<BBbbfII4fI',b,u(a)+36*j)
def u(i):return struct.unpack_from('<I',b,i)[0]
def clips():
 return [i for i in range(struct.unpack_from('<H',b,6)[0]) if u(8+4*i)]
def duration(i):return u(u(8+i*4)+8)
def read_curve(t):
 typ,mode,_,joint,weight,n,at,x,y,z,w,bounds=t
 if typ in [1,2]:
  return np.array([0]),np.array([[x,y,z,w]])[:,:4 if typ==2 else 3]
 bits,ch,size={4:(16,3,8),5:(8,3,4),6:(14,4,8),7:(7,4,4),11:(14,2,4),12:(14,2,4),13:(14,2,4)}[typ]
 assert n%size==0 and n>0 and at+n<=len(b)
 packed=np.frombuffer(b,dtype='<u%d'%size,offset=at,count=n//size)
 ts=np.cumsum(np.r_[0,(packed>>(bits*ch)).astype(int)[:-1]])
 v=np.column_stack([(packed>>(j*bits))&((1<<bits)-1) for j in range(ch)]).astype(float)
 if typ==6:
  v[v>=8192]-=16384
  return ts,v[:,::-1]/4096
 if typ==7:v=v[:,::-1]
 scale=np.frombuffer(b,dtype='<f4',count=8,offset=bounds).astype(float).reshape(2,4)
 v/=((1<<bits)-1)
 if ch==2:
  dst=np.tile([x,y,z,w],(len(v),1));idx=[typ-11,3];dst[:,idx]=v*scale[0,idx]+scale[1,idx];v=dst
 else:v=v*scale[0,:ch]+scale[1,:ch]
 return ts,v
def eval_track(track,frames):
 ts,keys=read_curve(track)
 if track[1]==0:
  signs=np.cumprod(np.r_[1,np.where((keys[1:]*keys[:-1]).sum(1)<0,-1,1)])
  keys=keys*signs[:,None]
 result=np.column_stack([np.interp(frames,ts,col) for col in keys.T])
 if track[1]==0:
  lengths=np.linalg.norm(result,axis=1)
  assert np.all(lengths>0.001)
  result/=lengths[:,None]
 assert np.isfinite(result).all()
 return result
b=unpack(next(arc('pl_w11')))
def clip(i):
 return {(tr[3],tr[1]):eval_track(tr,np.arange(duration(i))) for tr in tracks(i)}

data={f'121_{j}_{k}':v for (j,k),v in clip(121).items()}
f.close()
def norm(x):return x/np.maximum(1e-8,np.linalg.norm(x,axis=-1,keepdims=True))
def mul(x,y):
 return np.column_stack((x[:,:3]*y[:,3:]+y[:,:3]*x[:,3:]+np.cross(x[:,:3],y[:,:3]),x[:,3]*y[:,3]-(x[:,:3]*y[:,:3]).sum(1)))
def capture(i):
 get=lambda j:data[f'{i}_{j}_0']
 out=np.stack([get(j) for j in [0,1,2,3,4,9,10,11,12,5,6,7,8,0,17,18,19,14,15,16]],axis=1)
 out[:,1]=mul(out[:,13],out[:,1])
 out[:,0,:3]=data[f'{i}_0_1']
 out[:,0,3]=1
 return out
def sample(i,at):
 p=capture(i);at=np.clip(at,0,len(p)-1.001)
 a=at.astype(int);f=(at-a)[:,None,None];q=p[a];r=p[a+1].copy()
 r[:,1:]*=np.where((q[:,1:]*r[:,1:]).sum(-1,keepdims=True)<0,-1,1)
 x=q*(1-f)+r*f;x[:,1:]=norm(x[:,1:])
 return x
def blend(a,b,f):
 q=b.copy()
 q[:,1:]*=np.where((a[:,1:]*b[:,1:]).sum(-1,keepdims=True)<0,-1,1)
 x=a+(q-a)*f[:,None,None]
 x[:,1:]=norm(x[:,1:])
 return x
def ease(a,b,f):
 x=np.clip((f-a)/(b-a),0,1)
 return x*x*(3-2*x)
def at(i,f,*points):
 return sample(i,np.interp(f,*zip(*points)))
moves={}
def motion(tag,p,begin=12,end=17):
 f=np.arange(len(p))
 p[:,0,3]=ease(0,begin,f)*ease(f[-1],f[-1]-end,f)
 # Keep local horizontal travel small. World movement stays with the game.
 p[:,0,0]=np.clip(p[:,0,0],-14,14)
 p[:,0,2]=np.clip(p[:,0,2],-17,17)
 for k in range(1,len(p)):
  p[k,1:]*=np.where((p[k-1,1:]*p[k,1:]).sum(-1,keepdims=True)<0,-1,1)
 assert np.isfinite(p).all() and np.allclose(np.linalg.norm(p[:,1:],axis=-1),1,atol=1e-5)
 moves[tag]=p.astype('f4')
# Low entry, open blades through the spin, then sweep up from the cross.
frames=np.arange(171)
t=np.interp(frames,[0,10,24,40,48,61,72,82,104,129,155,170],
                     [0,6,16,26,33,41,48,57,79,107,128,128])
pose=sample(121,t)
# Raise the arms on the paired exit in hunter space, not local wrist space.
for side,j in [(-1,6),(1,10)]:
 parent=pose[:,1]
 for idx in [2,j-1]:parent=mul(parent,pose[:,idx])
 angle=side*.52*ease(69,84,frames)*ease(117,90,frames)
 rot=np.column_stack([np.zeros((len(t),2)),np.sin(angle),np.cos(angle)])
 pose[:,j]=mul(mul(mul(parent*np.array([-1,-1,-1,1]),rot),parent),pose[:,j])
# Smooth the rotation tracks in time while preserving the original motion path.
# Align quaternion signs continuously before averaging nearby frames.
rotations=pose[:,1:].copy()
for i in range(1,len(rotations)):
 rotations[i]*=np.where((rotations[i-1]*rotations[i]).sum(-1,keepdims=True)<0,-1,1)
padded=np.pad(rotations,((3,3),(0,0),(0,0)),mode='edge')
weights=np.array([1,3,6,8,6,3,1],dtype=float)
weights/=weights.sum()
pose[:,1:]=norm(sum(w*padded[i:i+len(rotations)] for i,w in enumerate(weights)))
# Check both arm chains in chest coordinates. The MH3U shoulder, elbow
# and wrist offsets differ from the source motion. Open a shoulder only
# when its wrist approaches or crosses the torso centerline.
def rotate_vector(q,v):
 return v+2*np.cross(q[:3],np.cross(q[:3],v)+q[3]*v)

def arm_points(frame,j,side):
 clavicle=frame[j-1]
 shoulder=np.array([4*side,19.6,-2])+rotate_vector(clavicle,np.array([14.5*side,2,0]))
 upper=mul(clavicle[None],frame[j][None])[0]
 fore=mul(upper[None],frame[j+1][None])[0]
 elbow=shoulder+rotate_vector(upper,np.array([27.5*side,0,0]))
 wrist=elbow+rotate_vector(fore,np.array([26*side,0,0]))
 return shoulder,elbow,wrist

def open_arms(pose):
 for j,side in [(6,1),(10,-1)]:
  for frame in pose:
   shoulder,elbow,wrist=arm_points(frame,j,side)
   lateral=np.array([side,0.,0.])
   direction=wrist-shoulder
   length=np.linalg.norm(direction)
   if length<1e-6:continue
   direction/=length
   current=np.clip(np.dot(direction,lateral),-1,1)
   target=np.clip((26-side*shoulder[0])/length,-1,1)
   if current>=target:continue
   axis=np.cross(direction,lateral)
   norm_axis=np.linalg.norm(axis)
   if norm_axis<1e-6:continue
   axis/=norm_axis
   angle=np.arccos(current)-np.arccos(target)
   # Keep the correction in chest space and transform it back to the
   # clavicle-local space before composing it with the shoulder.
   correction=np.r_[axis*np.sin(angle/2),np.cos(angle/2)]
   clavicle=frame[j-1]
   inv=clavicle*np.array([-1,-1,-1,1])
   frame[j]=mul(mul(mul(inv[None],correction[None]),clavicle[None]),frame[j][None])[0]
   frame[j]/=np.linalg.norm(frame[j])
 return pose

pose=open_arms(pose)
for j,side in [(6,1),(10,-1)]:
 values=np.array([side*arm_points(f,j,side)[2][0] for f in pose])
 print('Wrist lateral clearance',j,round(values.min(),2),'units')
motion('Spin',pose,16,34)
z=np.maximum.accumulate(np.interp(t,np.arange(len(data['121_-1_4'])),data['121_-1_4'][:,2]))
z-=z[0]
assert 400<z[-1]<430 and z[0]==0
s=(db/'base.asm').read_text().replace('0x57445231','0x57445232')
s=s.replace('_wdReady:\n','''_wdReady:
lbz r11, 0x672(r10)
andi. r11, r11, 1
beq _wdClear
''').replace('stw r10, 4(r12)','''stw r10, 4(r12)
stw r31, 24(r12)
lwz r11, 0x234(r31)
stw r11, 28(r12)''')
s=s.replace('spin, full native collision, hitstop, effects and recovery.', 'strike timing, collision and hitstop under the new motion.')
# Copy stock command records into private storage. Preserve conditions,
# priority and stamina checks. Insert the Y chain just after forced exits.
s+="""
0x028E5BE0 = b _wdCommands
_wdCommands:
lwz r4, 0x18(r30)
lis r11, 0x102C
addi r11, r11, 0x2A5C
cmplw r30, r11
bne _wdCmdPass
lis r12, _wd@ha
addi r12, r12, _wd@l
lwz r10, 24(r12)
cmplw r10, r29
bne _wdCmdPass
lwz r10, 4(r12)
cmpwi r10, 0
beq _wdCmdPass
lwz r11, 0xE30(r29)
cmplw r10, r11
bne _wdCmdPass
lis r9, _wdInputs@ha
addi r9, r9, _wdInputs@l
mr r8, r9
"""
for k,(offset,count) in enumerate([(0,1),(0x6ae8-0x4948,3),(32,13)]):
 s+=f'''addi r10, r4, {offset}
li r11, {count*8}
_wdCopy{k}:
lwz r12, 0(r10)
stw r12, 0(r8)
addi r8, r8, 4
addi r10, r10, 4
addi r11, r11, -1
cmpwi r11, 0
bne _wdCopy{k}
'''
for start,delay,buffer in [(1,80,10),(10,12,2)]:
 for j in range(start,start+3):
  s+=f'''li r10, {delay}
sth r10, {j*32+24}(r9)
li r10, {buffer}
sth r10, {j*32+28}(r9)
'''
s+="""
mr r4, r9
_wdCmdPass:
b 0x028E5BE4

; Scale only the unpaused attack clock, all eight player animation tracks.
0x028A168C = b _wdClock
_wdClock:
lwz r11, 8(r6)
bgt 0x028A1694
lis r9, _wd@ha
addi r9, r9, _wd@l
lwz r10, 4(r9)
cmplw r10, r12
bne _wdTimePass
lbz r10, 0x3E(r12)
cmpwi r10, 4
bne _wdTimePass
lhz r10, 0x40(r12)
cmpwi r10, 23
bne _wdTimePass
lis r9, _wdSpeed@ha
lfs f12, _wdSpeed@l(r9)
fmuls f13, f13, f12
_wdTimePass:
b 0x028A16B0
_wdSpeed:
.float 1.35

; Replace only the horizontal step. Keep the game's ground tracking.
0x028A38B0 = b _wdMove
_wdMove:
lwz r28, 0xE30(r31)
lis r12, _wd@ha
addi r12, r12, _wd@l
lwz r11, 4(r12)
cmpwi r11, 0
beq _wdTravelPass
cmplw r11, r28
bne _wdTravelPass
lbz r11, 0x3E(r28)
cmpwi r11, 4
bne _wdTravelPass
lhz r11, 0x40(r28)
cmpwi r11, 23
bne _wdTravelPass
""".replace('bgt 0x028A1694','ble _wdRunning\nb 0x028A1694\n_wdRunning:')
part='''lwz r11, 0x2A0(r31)
lwz r10, 0x29C(r31)
cmplw r10, r11
ble _cbAdvanceStill
lis r9, 0x4288
cmplw r10, r9
bge _cbAdvanceStill
lis r9, _cbAdvanceZ@ha
addi r9, r9, _cbAdvanceZ@l
stwu r1, -0x10(r1)
lfs f11, 0x2A0(r31)
fctiwz f12, f11
stfd f12, 8(r1)
lwz r11, 12(r1)
slwi r8, r11, 4
add r8, r8, r9
lfs f12, 0(r8)
fsubs f11, f11, f12
lfs f12, 4(r8)
lfs f13, 8(r8)
fmadds f10, f11, f13, f12
lfs f11, 0x29C(r31)
fctiwz f12, f11
stfd f12, 8(r1)
lwz r10, 12(r1)
slwi r8, r10, 4
add r8, r8, r9
lfs f12, 0(r8)
fsubs f11, f11, f12
lfs f12, 4(r8)
lfs f13, 8(r8)
fmadds f11, f11, f13, f12
addi r1, r1, 0x10
subf r8, r11, r10
cmplwi r8, 3
bgt _cbAdvanceStill
fsubs f11, f11, f10
b _cbAdvanceStep
_cbAdvanceStill:
lis r9, _cbAdvanceZ@ha
lfs f11, _cbAdvanceZ@l(r9)
_cbAdvanceStep:
lfs f12, 0xE0(r28)
lfs f13, 0x90(r31)
fmadds f13, f13, f11, f12
stfs f13, 0x40(r30)
lfs f12, 0xE8(r28)
lfs f13, 0x98(r31)
fmadds f13, f13, f11, f12
stfs f13, 0x48(r30)
b _cbTravelPass
'''
s+=part.replace('_cb','_wd').replace('0x4288','0x42C8')
s+="""
_wdTravelPass:
b 0x028A38B4

; Filter on the cached bone range before dereferencing the owner.
0x02A307D0 = b _wdPose
_wdPose:
lis r11, _wd@ha
addi r11, r11, _wd@l
lwz r12, 4(r11)
cmpwi r12, 0
beq _wdPass
lwz r9, 28(r11)
subf r8, r9, r4
addi r8, r8, -96
cmplwi r8, 3040
bgt _wdPass
lwz r11, 24(r11)
lwz r9, 0x38(r4)
cmplw r9, r11
bne _wdPass
lwz r9, 0x230(r11)
cmpwi r9, 20
bne _wdPass
lwz r9, 0xE30(r11)
cmplw r9, r12
bne _wdPass
lbz r9, 0x3E(r12)
cmpwi r9, 4
bne _wdPass
lhz r9, 0x40(r12)
cmpwi r9, 23
bne _wdPass
lbz r9, 7(r12)
cmpwi r9, 0
beq _wdPass
rlwinm r8, r8, 27, 5, 31
mulli r8, r8, 3277
rlwinm r8, r8, 18, 14, 31
slwi r8, r8, 4
lis r7, _wdSpin@ha
addi r7, r7, _wdSpin@l
li r6, 170
"""
s+='''_cbSample:
stwu r1, -0x70(r1)
mflr r0
stw r0, 0x74(r1)
stw r4, 0x58(r1)
stw r5, 0x5C(r1)
stw r7, 0x60(r1)
stw r6, 0x64(r1)
lfs f0, 0x2A0(r11)
fctiwz f2, f0
stfd f2, 8(r1)
lwz r10, 12(r1)
lis r11, 0x4330
stw r11, 8(r1)
lfd f2, 8(r1)
li r11, 0
stw r11, 12(r1)
lfd f3, 8(r1)
fsub f2, f2, f3
fsubs f13, f0, f2
cmplw r10, r6
bge _cbBypass
mulli r10, r10, 320
add r7, r7, r10
lfs f5, 12(r7)
lfs f6, 332(r7)
fsubs f6, f6, f5
fmadds f5, f13, f6, f5
stfs f5, 76(r1)
add r12, r7, r8
lfs f1, 0(r12)
lfs f2, 320(r12)
fsubs f2, f2, f1
fmadds f1, f13, f2, f1
stfs f1, 64(r1)
lfs f1, 4(r12)
lfs f2, 324(r12)
fsubs f2, f2, f1
fmadds f1, f13, f2, f1
stfs f1, 68(r1)
lfs f1, 8(r12)
lfs f2, 328(r12)
fsubs f2, f2, f1
fmadds f1, f13, f2, f1
stfs f1, 72(r1)
addi r7, r1, 64
cmpwi r8, 0
bne _cbJoint
lfs f1, 0(r5)
lfs f2, 0(r7)
fsubs f2, f2, f1
fmadds f1, f5, f2, f1
stfs f1, 48(r1)
lfs f1, 4(r5)
lfs f2, 4(r7)
fsubs f2, f2, f1
fmadds f1, f5, f2, f1
stfs f1, 52(r1)
lfs f1, 8(r5)
lfs f2, 8(r7)
fsubs f2, f2, f1
fmadds f1, f5, f2, f1
stfs f1, 56(r1)
addi r5, r1, 48
b _cbUse
_cbJoint:
lfs f1, 12(r12)
lfs f2, 332(r12)
fsubs f2, f2, f1
fmadds f1, f13, f2, f1
stfs f1, 80(r1)
addi r12, r1, 64
lfs f0, 0(r4)
lfs f8, 0(r12)
lfs f1, 4(r4)
lfs f9, 4(r12)
lfs f2, 8(r4)
lfs f10, 8(r12)
lfs f3, 12(r4)
lfs f11, 16(r12)

fmuls f4, f0, f8
fmadds f4, f1, f9, f4
fmadds f4, f2, f10, f4
fmadds f4, f3, f11, f4
_cbQDotDone:
lis r9, _cbMixConstants@ha
addi r9, r9, _cbMixConstants@l
lfs f5, 0(r9)
fcmpu cr0, f4, f5
bge _cbMixSame
fneg f8, f8
fneg f9, f9
fneg f10, f10
fneg f11, f11
_cbMixSame:
lfs f5, 12(r7)
fsubs f8, f8, f0
fmadds f0, f8, f5, f0
fsubs f9, f9, f1
fmadds f1, f9, f5, f1
fsubs f10, f10, f2
fmadds f2, f10, f5, f2
fsubs f11, f11, f3
fmadds f3, f11, f5, f3

fmuls f4, f0, f0
fmadds f4, f1, f1, f4
fmadds f4, f2, f2, f4
fmadds f4, f3, f3, f4
lfs f5, 4(r9)
lfs f6, 8(r9)
lfs f7, 12(r9)
fmuls f4, f4, f6
fmuls f8, f5, f5
fnmsubs f8, f8, f4, f7
fmuls f5, f5, f8
fmuls f8, f5, f5
fnmsubs f8, f8, f4, f7
fmuls f5, f5, f8
fmuls f8, f5, f5
fnmsubs f8, f8, f4, f7
fmuls f5, f5, f8
fmuls f8, f5, f5
fnmsubs f8, f8, f4, f7
fmuls f5, f5, f8
fmuls f0, f0, f5
stfs f0, 16(r1)
fmuls f1, f1, f5
stfs f1, 20(r1)
fmuls f2, f2, f5
stfs f2, 24(r1)
fmuls f3, f3, f5
stfs f3, 28(r1)

_cbMixUse:
addi r4, r1, 16

'''.replace('_cb','_wd')
s+="""
_wdUse:
stwu r1, -0x18(r1)
stfd f31, 8(r1)
stfs f31, 0x10(r1)
lfs f0, 8(r4)
bl 0x02A307D4
lwz r0, 0x74(r1)
mtlr r0
addi r1, r1, 0x70
b 0x02A3089C
_wdBypass:
addi r1, r1, 0x70
_wdPass:
lfs f0, 8(r4)
b 0x02A307D4
_wdMixConstants:
.float 0.0
.float 1.0
.float 0.5
.float 1.5
_wdInputs:
"""+'.uint 0\n'*(17*8)+'_wdAdvanceZ:\n'
for i,(v,dv) in enumerate(zip(z,np.diff(z,append=z[-1]))):
 s+=f'.float {i}.0\n.float {v:.7f}\n.float {dv:.7f}\n.uint 0\n'
s+='_wdSpin:\n'+''.join(f'.float {v:.9f}\n' for v in moves['Spin'].flat)
pack.mkdir(exist_ok=True)
shutil.copyfile(db/'rules.txt',pack/'rules.txt')
(pack/'patch_dervish.asm').write_text(s)
print('Copy this folder to Cemu graphicPacks:',pack)

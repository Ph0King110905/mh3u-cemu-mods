"""Read the supplied Long Sword LMT with the same joint mapping as our Great Sword."""
from pathlib import Path
import struct, numpy as np
import sys
if len(sys.argv) != 2:
    raise SystemExit('Usage: python build.py <path to your extracted w03_00.lmt>')
src=Path(sys.argv[1]).expanduser()
b=src.read_bytes()
assert b[:6]==b"LMT\x00_\x00"
def un(f,k):return struct.unpack_from('<'+f,b,k)
def u(k):return un("I",k)[0]
def hx(k,n):
 for i in range(k,k+n,16): print(hex(i),b[i:i+16].hex(' '))
def clip(i):return u(16+i*8)
clips=[i for i in range(un("H",6)[0]) if clip(i)]
def tracks(i):
 a=clip(i)
 for j in range(u(a+8)):
  k=u(a)+48*j
  yield un('BB2xifIQ4fQ',k)
def decode(t):
 typ,mode,j,_,n,off,*_=t
 if not n:return np.array([0]),np.array([t[6:10]])
 dims={4:(16,3,8),5:(8,3,4),6:(14,4,8),7:(7,4,4),11:(14,2,4),12:(14,2,4),13:(14,2,4),14:(11,4,6),15:(9,4,5)}
 bits,ch,size=dims[typ]
 v=np.array([int.from_bytes(b[o:o+size],'little') for o in range(off,off+n,size)],dtype=np.uint64)
 dt=(v>>(bits*ch)).astype(int)
 times=np.cumsum(np.r_[0,dt[:-1]])
 x=np.column_stack([((v>>(bits*i))&((1<<bits)-1)) for i in range(ch)]).astype(float)
 if typ in (14,15):
  for i in range(4):
   remain=(16 if typ==14 else 8)-(i*bits)%(16 if typ==14 else 8)
   if remain<bits:
    w=x[:,i].astype(int);x[:,i]=((w%(1<<remain))<<(bits-remain))+(w>>remain)
 if typ==7:x=x[:,::-1]
 if typ==6:
  x[x>=8192]-=16384
  return times,x[:,::-1]/4096
 x/=((1<<bits)-1)
 if t[-1]:
  scale=np.array(un('8f',t[-1])).reshape(2,4)
  if ch==2:
   idx=[typ-11,3];y=np.zeros((len(v),4));y[:,idx]=x*scale[0,idx]+scale[1,idx];x=y
  else:x=x*scale[0,:ch]+scale[1,:ch]
 return times,x
def raw(i):
 a=clip(i)
 return {t[2]:decode(t) for t in tracks(i) if t[2] in range(-1,22) and t[1] in (0,1,4)}
def norm(q):return q/np.maximum(1e-8,np.linalg.norm(q,axis=-1,keepdims=True))
def rot(q):
 x,y,z,w=q.T
 return np.stack([1-2*y*y-2*z*z,2*x*y-2*w*z,2*x*z+2*w*y,2*x*y+2*w*z,1-2*x*x-2*z*z,2*y*z-2*w*x,2*x*z-2*w*y,2*y*z+2*w*x,1-2*x*x-2*y*y],axis=-1).reshape(-1,3,3)
def interp(t,frames):
 ts,x=t
 if x.shape[1]==4:
  sign=np.cumprod(np.r_[1,np.where((x[:-1]*x[1:]).sum(1)<0,-1,1)])
  x=norm(x)*sign[:,None]
 return np.column_stack([np.interp(frames,ts,s) for s in x.T])
# Bone numbers are in the physical order of the MH3U skeleton
mapj=[0,1,2,3,4,9,10,11,12,5,6,7,8,13,18,19,20,14,15,16]
par=[-1,0,1,2,3,2,5,6,7,2,9,10,11,0,13,14,15,13,17,18]
offsets=[[0,0,0],[0,0,0],[0,15.4,0],[0,22.7,-5.5],[0,12.8,3.5],[-4,19.6,-2],[-14.5,2,0],[-27.5,0,0],[-26,0,0],[4,19.6,-2],[14.5,2,0],[27.5,0,0],[26,0,0],[0,0,0],[-10,-18.6,0],[0,-40,0],[0,-36,0],[10,-18.6,0],[0,-40,0],[0,-36,0]]
def sample(i,frames):
 t=raw(i);out={j:interp(t[j],frames) for j in t}
 for j in out:
  if j>0:out[j]=norm(out[j])
 return out
def fk(out):
 xyz=[out[0][:,:3]]; mats=[np.eye(3)[None,:,:]]
 for j in range(1,20):
  xyz.append(xyz[par[j]]+mats[par[j]]@offsets[j])
  mats.append(mats[par[j]]@rot(out[mapj[j]]))
 return np.stack(xyz,axis=1)
def markers(i,frames):
 return {t[2]:interp(decode(t),frames)[:,:3] for t in tracks(i) if t[1]==1 and t[2]>240}
def mul(a,b):
 v=a[:,:3]*b[:,3:]+b[:,:3]*a[:,3:]+np.cross(a[:,:3],b[:,:3])
 return np.column_stack([v,a[:,3]*b[:,3]-(a[:,:3]*b[:,:3]).sum(1)])
def adapt(i,frames):
 t=sample(i,frames);t[1]=mul(t[13],t[1]);return t


"""Local Smithy Test build only. Retarget the supplied Long Sword clips."""
import numpy as np
from ls_lmt import adapt, clip, u, un, markers, fk, mapj, norm, rot, mul, par, tracks, decode, interp

def extract():
    i=140
    n=u(clip(i)+12)
    assert n==187
    event=u(u(clip(i)+88))
    assert u(event+16)==0x38ff82ea
    keys=u(u(event)+24)
    assert [(u(keys+j*20),un('f',keys+j*20+12)[0]) for j in range(3)]==[(0,0),(1,70),(0,80)]
    f=np.arange(n,dtype=float)
    t=adapt(i,f)
    bones=fk(t)
    check=markers(i,f)
    errors=[np.linalg.norm(bones[:,j]-check[k],axis=1).max() for k,j in ((252,4),(249,16),(250,19))]
    assert max(errors)<0.5,errors
    travel=t[-1][:,[0,2]]-t[-1][0,[0,2]]
    assert np.argmin(travel[:,1]) in range(42,47) and -349<travel[:,1].min()<-346
    assert np.max(np.abs(np.diff(travel,axis=0)))<20
    poses=np.zeros((n,20,4))
    poses[:,0,:3]=t[0][:,:3]
    def ramp(x):
        x=x.clip(0,1)
        return x*x*(3-2*x)
    poses[:,0,3]=ramp(f/6)*ramp((186-f)/22)
    for j in range(1,20):
        poses[:,j]=norm(t[mapj[j]])
    assert np.isfinite(poses).all() and np.allclose(np.linalg.norm(poses[:,1:],axis=2),1.)
    return travel,poses

def smooth_retime(frames, game_keys, source_keys):
    """Monotone cubic interpolation with continuous speed at the hit markers."""
    x,y=np.asarray(game_keys,dtype=float),np.asarray(source_keys,dtype=float)
    scale=np.diff(y)/np.diff(x)
    slope=np.zeros(len(x))
    for i in range(1,len(x)-1):
        if scale[i-1]>0 and scale[i]>0:
            slope[i]=2/(1/scale[i-1]+1/scale[i])
    index=np.clip(np.searchsorted(x,frames,side='right')-1,0,len(x)-2)
    step=x[index+1]-x[index]
    t=(frames-x[index])/step
    t2,t3=t*t,t*t*t
    return ((2*t3-3*t2+1)*y[index]+(t3-2*t2+t)*step*slope[index]
            +(-2*t3+3*t2)*y[index+1]+(t3-t2)*step*slope[index+1])

def smooth(x):
    x=np.clip(x,0,1)
    return x*x*(3-2*x)

def mixq(a,b,w):
    a,b=np.broadcast_arrays(a,b)
    b=np.where((a*b).sum(1,keepdims=True)<0,-b,b)
    return norm(a+(b-a)*w[:,None])

def euler(q):
    r=rot(q)
    return np.rad2deg(np.column_stack([np.arctan2(r[:,2,1],r[:,2,2]),
        np.arcsin(np.clip(-r[:,2,0],-1,1)),np.arctan2(r[:,1,0],r[:,0,0])]))

def ease_tracks(clip_id,game,motion):
    # Average in a continuous quaternion hemisphere. Keep the contact keys
    # intact and ease the very fast wrist turn as the blade seats and the
    # short grip adjustment at the end of the return to idle.
    if clip_id==306:
        sigma=2.2*smooth((game-104)/5)*smooth((128-game)/5)
    else:
        sigma=2.1*smooth((game-46)/10)*smooth((80-game)/5)
    distance=game[None,:]-game[:,None]
    k=np.exp(-.5*(distance/np.maximum(.01,sigma[:,None]))**2)
    k/=k.sum(1,keepdims=True)
    def average(z,is_rot):
        if not is_rot:return k@z
        sign=np.cumprod(np.r_[1,np.where((z[:-1]*z[1:]).sum(1)<0,-1,1)])
        return norm(k@(z*sign[:,None]))
    return {j:average(motion[j],j!=0) for j in mapj},average

def grip_frames(i,f,raw,t,average,game,weights):
    """Native sword socket 8 and scabbard socket 2, evaluated at the exact body pose.
    World track 47 follows the cutting hand. 30 follows the sheath until the cut.
    Express the sword in MH3U's usual two-handed socket even on the one-hand cut.
    This keeps the game from changing the parent as the idle carrier passes 112.
    """
    n=len(f)
    positions=fk(t)
    def absolute(clip):
        q=[np.tile([0.,0,0,1],(n,1))]
        for j in range(1,20):
            q.append(norm(mul(q[par[j]],clip[mapj[j]])))
        return q
    q=absolute(t)
    source=absolute(raw)
    def transform(hand,track,parent):
        a,b=[interp(decode(next(v for v in tracks(i) if v[2]==track and v[1]==mode)),f)
             for mode in (0,1)]
        pt=positions[:,hand]+average((rot(source[hand])@b[:,:3,None])[:,:,0],False)
        direction=average(mul(source[hand],norm(a)),True)
        inv=q[parent]*[-1,-1,-1,1]
        x=(rot(inv)@(pt-positions[:,parent])[:,:,None])[:,:,0]
        return x,norm(mul(inv,direction))
    blade,bq=transform(8,47,12)
    sheath,sq=transform(12,30,2)
    seated,same=transform(8,47,2)
    def blend(a,b,w):return a+(b-a)*w[:,None]
    normal=np.array([10.,0,58])
    rest=np.array([-47.,51,-24])
    stock=np.array([0.,0,1,0])
    # Stock scabbard angles in degrees are (89, -4, 41), applied XYZ.
    x,y,z=np.deg2rad([89.,-4,41])*.5
    back=mul(mul(np.array([[0,0,np.sin(z),np.cos(z)]]),
        np.array([[0,np.sin(y),0,np.cos(y)]])),np.array([[np.sin(x),0,0,np.cos(x)]]))
    if i==306:
        # Rotate once around the grip. A small arc toward +w keeps the long
        # tip above the floor instead of plunging straight down at mid-blend.
        w=weights
        blade=blend(normal,blade,w)
        bq=np.where(bq[:,1:2]>0,-bq,bq)
        bq=blend(stock,bq,w)
        bq[:,3]+=2.2*w*(1-w)
        bq=norm(bq)
        align=smooth((f-68)/7)
        sheath=blend(sheath,seated,align)
        sq=mixq(sq,same,align)
        s=smooth((game-81)/23)
    else:
        # The sheath stays with the blade until the draw, then returns to the
        # back independently. Do not follow track 30 when it re-grips the hilt.
        k=np.searchsorted(f,8.,side='right')-1
        sheath[:k+1],sq[:k+1]=seated[:k+1],same[:k+1]
        sheath[k+1:],sq[k+1:]=sheath[k],sq[k]
        s=1-smooth((game-game[k])/33)
        w=1-smooth((game-37)/9)
        blade=blend(normal,blade,w)
        bq=mixq(stock,bq,w)
    sheath=blend(rest,sheath,s)
    sq=mixq(back,sq,s)
    out=np.column_stack((blade,euler(bq),1-.10*s,sheath,euler(sq),.8+.10*s))
    assert out.shape==(n,14) and np.isfinite(out).all()
    return out

def iai_poses(hit_frames=(14,34),with_grips=False):
    """Fit the supplied stance and the two-hit draw to MH3U's existing timing."""
    def fit(clip_id, game_frames, game_keys, source_keys, weights):
        frames=smooth_retime(game_frames,game_keys,source_keys)
        motion=adapt(clip_id,frames)
        bones=fk(motion)
        check=markers(clip_id,frames)
        errors=[np.linalg.norm(bones[:,j]-check[k],axis=1).max() for k,j in ((252,4),(249,16),(250,19))]
        assert max(errors)<1.5,errors
        raw=motion
        motion,average=ease_tracks(clip_id,game_frames,raw)
        poses=np.zeros((len(frames),20,4))
        poses[:,0,:3]=motion[0][:,:3]
        poses[:,0,3]=weights
        for j in range(1,20):
            poses[:,j]=norm(motion[mapj[j]])
        return poses,grip_frames(clip_id,frames,raw,motion,average,game_frames,weights)
    # 306 ends in the same held stance where 307 starts. In 307 the two
    # contact events begin at source frames 13 and 33.
    assert (u(clip(306)+12),u(clip(306)+16),u(clip(307)+12))==(272,129,138)
    event=u(u(clip(307)+88))
    bank=u(event)
    assert u(event+16)==0x38ff82ea and u(bank+64)==0x08fd20a6
    keys=u(bank+48)
    assert [(u(keys+j*20),un('f',keys+j*20+12)[0]) for j in range(5)]==[(0,0.),(1,13.),(0,19.),(1,33.),(0,37.)]
    stance=np.arange(80,133,dtype=float)
    slash=np.arange(8,81,dtype=float)
    # Start at the actual outgoing attack and go straight to the insertion.
    # Holding the target still during the mix prevents near-180-degree joints
    # from choosing opposite paths on consecutive frames.
    ready,up=fit(306,stance,[80,104,108,116,120,128,132],[68,68,69,75,82,129,129],
                 smooth((stance-80)/24))
    # Keep the final resting pose over the native overhead wind-up. Only
    # release once control actually goes to idle, walking or another attack.
    draw,down=fit(307,slash,[8,10,*hit_frames,39,48,54,70,80],
                  [0,6,13,33,38,70,97,117,137],np.ones_like(slash))
    if with_grips:return ready,draw,up,down
    return ready,draw

def generate(hit_frames=(14,34)):
    path,poses=extract()
    print('World clip 140, %d frames. Retreat %.2f, finish %.2f, contact [70,80).'%(len(path),path[:,1].min(),path[-1,1]))
    def table(name,values):
        return '\n'+name+':\n'+''.join('.float %.9f\n'%v for v in values.ravel())
    # Each path record has x,z,frame,padding for subframe interpolation.
    # A duplicate end record keeps the final interpolation in bounds.
    path=np.vstack((path,path[-1]))
    stance,slash,up,down=iai_poses(hit_frames,True)
    jump_path,jump_pose=jump_poses()
    print('Special Sheathe and Iai Slash poses from supplied clips 306 and 307.')
    return (table('_lsWorldPath',np.column_stack((path,np.arange(len(path)),np.zeros(len(path)))))
            +table('_lsWorldFrames',poses)
            +table('_lsSheatheFrames',stance)
            +table('_lsIaiFrames',slash)
            +table('_lsJumpFrames',jump_pose)
            +table('_lsSheatheGrip',up)
            +table('_lsIaiGrip',down)
            +table('_lsJumpPath',np.column_stack((jump_path,np.arange(len(jump_path)),np.zeros(len(jump_path))))))

def jump_poses():
    """Read the supplied ground Spirit Jumping Slash motion and contact event."""
    i=110
    n=u(clip(i)+12)
    assert n==117
    event=u(u(clip(i)+88))
    bank=u(event)
    assert u(event+16)==0x38ff82ea and u(bank+112)==0x08fd20a6
    keys=u(bank+96)
    assert [(u(keys+k*20),un('f',keys+k*20+12)[0]) for k in range(3)]==[(0,0.),(3,31.),(0,44.)]
    frames=np.arange(n,dtype=float)
    t=adapt(i,frames)
    bones=fk(t)
    check=markers(i,frames)
    assert max(np.linalg.norm(bones[:,j]-check[k],axis=1).max() for k,j in ((252,4),(249,16),(250,19)))<1.
    poses=np.zeros((n,20,4))
    poses[:,0,:3]=t[0][:,:3]
    poses[:,0,3]=smooth(frames/18)*smooth((116-frames)/18)
    for j in range(1,20):
        poses[:,j]=norm(t[mapj[j]])
    travel=t[-1][:,[0,2]]-t[-1][0,[0,2]]
    assert 175<travel[-1,1]<185 and np.max(np.abs(np.diff(travel,axis=0)))<30
    print('Spirit Jumping Slash: supplied clip 110, contact [31,44), forward distance %.2f.'%travel[-1,1])
    return np.vstack((travel,travel[-1])),poses
if __name__=='__main__':generate()

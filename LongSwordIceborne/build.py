"""Build the self-contained Smithy Test pack, without editing the Git checkout."""
from pathlib import Path
here = Path(__file__).resolve().parent
base = (here/'base-LongSwordWorld.asm').read_text()
def part(start,end=None):
    i=base.index(start)
    return base[i:base.index(end,i) if end else None]
def fragment(name):
    return (here/(name+'.asm')).read_text().strip()+'\n\n'
def replace(s,a,b):
    assert s.count(a)==1, a
    return s.replace(a,b)

header="""[MH3U_LongSword_Iceborne_US_v32]
moduleMatches = 0x9D2F15E5
.origin = codecave

; Iceborne Counters. Local Long Sword on land only.
; 40 stance, 41 Iai, 42 Iai Spirit, 43 thrust, 44 breaker, 45 Foresight, 46 Spirit Jumping Slash.
; Reuses the town selector, MH3U pose and movement helpers and native
; effects from our LongSwordWorld pack. Never enable both packs together.
"""
s=header+part('; Session-only','; Hits, in the stock')
s=s.replace('cost of a missed counter, run pace, run speed far and near, near and far distance','legacy movement constants, near and far distance')
s=s.replace('end of the counter and of the protection, two frames less for the press itself.','reserved legacy timing slots (new counters use _lsTiming).')
s=s.replace('Set when an attack was countered before the slash itself had begun.', 'Counter state, 0 ready, 1 pending feedback, 2 confirmed.')
s+=fragment('native')
s+='_lsHits:\n'
# The shape and effects are MH3U collision settings. MV is the first
# halfword at +4. The game applies sharpness, rank and hitzones itself.
records=[('Iai first',18,8),('Iai second',13,8),
         ('Iai Spirit plain',17,8),('Iai Spirit white',19,8),
         ('Iai Spirit yellow',31,8),('Iai Spirit red',39,8),
         ('Iai Spirit white second',55,7),('Iai Spirit yellow second',72,7),
         ('Iai Spirit red second',86,7),('Spirit Thrust',26,8),
         ('Foresight low',12,10),('Foresight',26,10),
         ('Breaker white',10,13),('Breaker yellow',15,13),('Breaker red',25,13),
         ('Breaker white tick',10,2),('Breaker yellow tick',15,2),('Breaker red tick',25,2),
         ('Spirit Jumping Slash low',18,13),('Spirit Jumping Slash powered',28,13)]
for i,(name,mv,duration) in enumerate(records):
    s+=f'; {i} {name}\n'
    data=[duration,(mv<<16)|0x100,0x28,0x20000,0,0x2600 if i==9 else 0x100,
          0x00000602 if i in (2,3,4,5) else 0x00020602,0x08000000 if i<2 else 0]
    s+=''.join(f'.uint 0x{v:08X}\n' for v in data)
s+=part('_lsC:\n','; ---------------------------------------------------------------- input')
s+=fragment('input')+part('_lsInLeave:', 'lis r9, _lsPower@ha').replace('cmplwi r6, 5','cmplwi r6, 12')
s=replace(s,'blt _lsArmGo\nlis r9, _lsReach@ha','blt _lsArmGo\ncmplwi r6, 17\nbgt _lsArmGo\nlis r9, _lsReach@ha')
s+='''lwz r0, 0x14(r1)
mtlr r0
blr

'''
s+=part('; Remember the current gauge level.', '; r3 = 1 when the monster hit last')
s+=part('; One after-slice', '; ---------------------------------------------------------------- actions').replace('cmpwi r9, 8\nbne _lsSlDone','cmpwi r9, 6\nbne _lsSlDone')
s+='_lsOutgoing:\n'+'.uint 0\n'*80
s+=fragment('world_drive')+fragment('world_tick')+fragment('counters')
s+=fragment('jump_slash')
x=part('; ---------------------------------------------------------------- actions','; ---- Iai Spirit Slash:')
x=replace(x,'cmplwi r11, 0x44\nbgt _lsUnknown','''cmplwi r11, 0x46
bgt _lsUnknown
lbz r9, 2(r12)
cmpwi r9, 7
bne _lsUnknown
lbz r9, 0x3D(r12)
cmpwi r9, 3
beq _lsUnknown''')
x=replace(x,'beq _lsIdle\nlis r9, _lsHunter@ha','beq _lsInRemote\nlis r9, _lsHunter@ha')
x=replace(x,'beq _lsThrust\nb _lsHelm','''beq _lsThrust
cmpwi r11, 0x45
beq _lsForesight
cmpwi r11, 0x46
beq _lsJump
b _lsHelm

_lsInRemote:
mr r3, r31
lwz r0, 0x34(r1)
lwz r31, 0x2C(r1)
lwz r30, 0x28(r1)
lwz r29, 0x24(r1)
addi r1, r1, 0x30
mtlr r0''')
x=replace(x,'bne _lsShInput\nli r4, 0x467\nli r5, 6',
          'bne _lsShInput\nbl _lsGrabPose\nli r4, 0x467\nli r5, 1')
x=replace(x,'_lsIaiRun:\n','_lsIaiRun:\nbl _lsCue\n')
x=replace(x,'''_lsShEarly:
; A slash asked for on the way in starts at frame 104 already.
lfs f0, 0x2A0(r31)
lfs f1, 108(r29)
fcmpu cr0, f0, f1
blt _lsDone
lbz r9, 9(r30)
cmpwi r9, 1
beq _lsShIai
cmpwi r9, 2
beq _lsShSpirit
; So does a dodge, unless the spirit button is still held from the way in.''','''_lsShEarly:
; Keep early sword inputs buffered until the blade is seated.
lfs f0, 0x2A0(r31)
lfs f1, 108(r29)
fcmpu cr0, f0, f1
blt _lsDone
lfs f1, 24(r29)
fcmpu cr0, f0, f1
blt _lsShDodge
lbz r9, 9(r30)
cmpwi r9, 1
beq _lsShIai
cmpwi r9, 2
beq _lsShSpirit
_lsShDodge:
; A dodge keeps the existing frame 104 cancel window.''')
x=replace(x,'li r9, 20\nstw r9, _lsRegen@l(r8)','''lis r9, _lsParry@ha
lwz r9, _lsParry@l(r9)
cmpwi r9, 0
li r9, 20
beq _lsIaiRegen
li r9, 30
_lsIaiRegen:
stw r9, _lsRegen@l(r8)''')
# Do not lose the second cut to the stock Spirit follow-up input.
s+=x+"""; Direct Spirit Thrust. Do not add the old two-step run-up.
_lsThrust:
cmpwi r10, 0
bne _lsThRun
"""
x=part('_lsThStab:', '; Untouchable while in the air')
x=replace(x,'li r4, 4\nbl _lsArm','li r4, 9\nbl _lsArm')
x=replace(x,'bl _lsSaveLevel\nmr r3, r31','''bl _lsSaveLevel
lis r9, _lsLevel@ha
lwz r9, _lsLevel@l(r9)
cmpwi r9, 0
beq _lsIdle
mr r3, r31''')
s+=x+''' ; A queued follow-up belongs after the automatic leap. Refresh it
; once here to cover the slowed airborne frames even on a very early chord.
lis r9, _lsBuf@ha
addi r9, r9, _lsBuf@l
lwz r8, 0(r9)
cmpwi r8, 0
beq _lsDone
li r8, 128
stw r8, 4(r9)
b _lsDone
'''
s+=part('_lsHeRun:', 'lfs f1, 36(r29)\nbl _lsAt\nbne _lsHeFall')
s+='''; One continuous impact checks the descending blade through landing.
; The six subsequent hits are conditional on this one connecting.
lfs f1, 36(r29)
bl _lsAt
beq _lsHeLand
lis r9, _lsLevel@ha
lwz r4, _lsLevel@l(r9)
addi r4, r4, 11
bl _lsArm
_lsHeLand:
lfs f1, 48(r29)
bl _lsAt
beq _lsHeTicks
'''
s+=part('bl _lsRumble\nlfs f0, 0x608(r30)','; Eight quick slices')
x=part('lbz r9, 9(r30)\ncmpwi r9, 0\nbeq _lsHeOpen','; ---------------------------------------------------------------- hooks')
x=x.replace('cmplwi r7, 8','cmplwi r7, 6')
x=replace(x,'li r4, 7\nbl _lsArm\nbl _lsByLevel','''lis r9, _lsLevel@ha
lwz r4, _lsLevel@l(r9)
addi r4, r4, 14
bl _lsArm''')
s+=x
x=part("; The local hunter's attack has just landed.")
x=replace(x,'lwz r12, 0xE30(r26)\nlbz r11, 0x3E(r12)','''lwz r12, 0xE30(r26)
lbz r11, 2(r12)
cmpwi r11, 7
bne _lsHitStock
lbz r11, 0x3D(r12)
cmpwi r11, 3
beq _lsHitStock
addi r11, r12, 0x9D0
cmplw r31, r11
bne _lsHitStock
lbz r11, 0x3E(r12)''')
x=replace(x,'; Any other hit only names the monster, for the run-up.\nlis r10, _lsTarget@ha\nstw r29, _lsTarget@l(r10)','''cmpwi r11, 0x45
bne _lsHitIai
lbz r11, 7(r12)
cmpwi r11, 2
bne _lsHitStock
lis r10, _lsParry@ha
lwz r11, _lsParry@l(r10)
cmpwi r11, 0
beq _lsHitStock
b _lsHitOnce
_lsHitIai:''')
x=replace(x,'cmpwi r11, 0x41\nbne _lsHitStock\nlbz','cmpwi r11, 0x41\nbne _lsHitStock\n_lsHitOnce:\nlbz')
x=replace(x,'stw r29, 0(r10)\nlfs f0, 0(r23)','''lbz r9, 9(r12)
cmpwi r9, 0
bne _lsHitStock
lhz r11, 0x40(r12)
cmpwi r11, 0x44
bne _lsMarkNow
lis r9, _lsRegen@ha
li r8, 20
stw r8, _lsRegen@l(r9)
_lsMarkNow:
stw r29, 0(r10)
lfs f0, 0(r23)''')
# Clear any remaining stance, meter and trigger state on weapon / environment changes.
x=replace(x,'''lwz r12, 0xE30(r31)
lbz r11, 0x3E(r12)
cmpwi r11, 4
bne _lsTkLower''','''lwz r12, 0xE30(r31)
lbz r11, 2(r12)
cmpwi r11, 7
bne _lsTkClear
lbz r11, 0x3D(r12)
cmpwi r11, 3
bne _lsTkLocal
_lsTkClear:
lis r11, _lsHunter@ha
addi r11, r11, _lsHunter@l
li r10, 0
stw r10, 0(r11)
stw r10, 4(r11)
stw r10, 24(r11)
stw r10, 28(r11)
stw r10, 32(r11)
stw r10, 36(r11)
stw r10, 44(r11)
stw r10, 48(r11)
stw r10, 52(r11)
stw r10, 56(r11)
lis r11, _lsV@ha
addi r11, r11, _lsV@l
stw r10, 0(r11)
stw r10, 4(r11)
stw r10, 8(r11)
stw r10, 12(r11)
stw r10, 16(r11)
stw r10, 20(r11)
b _lsTkDone
_lsTkLocal:
lbz r11, 0x3E(r12)
cmpwi r11, 4
bne _lsTkLower''')
# Preserve the Charge Blade pack's hook at the function entry.
x=replace(x,'_lsPoseStock:\nstwu r1, -0x18(r1)\nb 0x02A307C4','_lsPoseStock:\nstfd f31, 8(r1)\nb 0x02A307C8')
x=replace(x,'0x02A307C0 = b _lsPose','0x02A307C4 = b _lsPose')
x=replace(x,"_lsTkLocal:\n","_lsTkLocal:\nbl _lsWorldTick\n")
# Retire the legacy hip pose and the conditional hand/chest switches.
x=replace(x,'bl _lsHip\n','')
x=x[:x.index('; The hip stance, once per frame')]+fragment('world_grip')+x[x.index('; Controller bits to game buttons'):]
x=x[:x.index('_lsPoseTurn:\n')]+'_lsPoseTurn:\nb _lsPoseStock\n'+x[x.index('_lsPoseMix:\n'):]
s=s[:s.index('; Sword and scabbard at the left hip')]+s[s.index('_lsQOut:\n'):]
x=replace(x,"_lsTkClear:\n","_lsTkClear:\nlis r10, _lsWorldPose@ha\naddi r10, r10, _lsWorldPose@l\nbl _lsWorldClear\n")
x=replace(x,"bne _lsPoseStock\nlis r12, _lsRootQ@ha","bne _lsPoseStock\n"+fragment("world_pose")+"lis r12, _lsRootQ@ha")
s=replace(s,"stw r10, 0(r9)\n; Clear the prior owner","stw r10, 0(r9)\nlis r11, _lsWorldPose@ha\nli r12, 0\nstw r12, _lsWorldPose@l(r11)\n; Clear the prior owner")
s+=x
from world_motion import generate
# Read the same game-frame landmarks used by the runtime hit checks.
timings=s.split('_lsF:\n',1)[1].split('\n\n',1)[0].splitlines()
hit_frames=tuple(float(line.removeprefix('.float ')) for line in timings[:2])
s+=generate(hit_frames)
out=here/'MH3U_LongSwordIceborne'/'patch_iceborne.asm'
out.write_text(s,encoding='ascii')
print(out.name,len(s.splitlines()),'lines')

; Once per local hunter update. Cache the exact joint range and the World
; pose row. The joint hook never needs to dereference a saved player pointer.
_lsWorldPose:
.uint 0
.uint 0
.float 0.0
.float 12.0
.uint 0
.float 0.0
.float 0.0
; Grace ticks on the idle handoff. This only covers the native wind-up
; under a finished Iai, never rolls or player-directed follow-ups.
.float 0.0
.float 6.0
_lsWorldTick:
lis r10, _lsWorldPose@ha
addi r10, r10, _lsWorldPose@l
lwz r9, 0x234(r31)
cmpwi r9, 0
beq _lsWorldClear
addi r9, r9, 96
lbz r11, 0x3E(r12)
cmpwi r11, 4
bne _lsWorldRelease
lhz r11, 0x40(r12)
cmpwi r11, 0x45
beq _lsWorldActive
cmpwi r11, 0x40
beq _lsWorldActive
cmpwi r11, 0x41
beq _lsWorldActive
cmpwi r11, 0x46
bne _lsWorldRelease
lbz r11, 7(r12)
cmpwi r11, 0
beq _lsRet
_lsWorldActive:
lbz r11, 7(r12)
cmpwi r11, 0
beq _lsWorldRelease
stwu r1, -0x10(r1)
lfs f1, 0x2A0(r31)
fctiwz f0, f1
stfd f0, 8(r1)
lwz r11, 12(r1)
addi r1, r1, 0x10
lhz r8, 0x40(r12)
cmpwi r8, 0x40
beq _lsWorldSheathe
cmpwi r8, 0x41
beq _lsWorldIai
cmpwi r8, 0x46
beq _lsWorldJump
cmplwi r11, 186
bgt _lsWorldClear
lis r7, _lsV@ha
addi r7, r7, _lsV@l
li r8, 0
stw r8, 0(r7)
stw r8, 4(r7)
stw r8, 8(r7)
lis r8, _lsWorldFrames@ha
addi r8, r8, _lsWorldFrames@l
b _lsWorldRow
_lsWorldJump:
cmplwi r11, 116
bgt _lsWorldClear
lis r7, _lsV@ha
addi r7, r7, _lsV@l
li r8, 0
stw r8, 4(r7)
; Retain the saved Fade Slash pose during the eighteen-frame entry blend.
cmpwi r11, 18
blt _lsJumpRow
stw r8, 0(r7)
stw r8, 8(r7)
_lsJumpRow:
lis r8, _lsJumpFrames@ha
addi r8, r8, _lsJumpFrames@l
b _lsWorldRow
_lsWorldSheathe:
cmpwi r11, 80
blt _lsWorldRelease
addi r11, r11, -80
cmplwi r11, 52
ble _lsWorldSheatheRow
; The stock carrier can advance beyond the ready pose while holding.
li r11, 52
_lsWorldSheatheRow:
lis r7, _lsSheatheGrip@ha
addi r7, r7, _lsSheatheGrip@l
lis r8, _lsSheatheFrames@ha
addi r8, r8, _lsSheatheFrames@l
b _lsSetGrip
_lsWorldIai:
cmplwi r11, 8
blt _lsWorldRelease
addi r11, r11, -8
cmplwi r11, 72
ble _lsDrawIndex
li r11, 72
_lsDrawIndex:
lis r7, _lsV@ha
addi r7, r7, _lsV@l
li r8, 0
stw r8, 8(r7)
lis r7, _lsIaiGrip@ha
addi r7, r7, _lsIaiGrip@l
lis r8, _lsIaiFrames@ha
addi r8, r8, _lsIaiFrames@l
_lsSetGrip:
mulli r6, r11, 56
add r7, r7, r6
lis r6, _lsV@ha
addi r6, r6, _lsV@l
stw r9, 0(r6)
stw r7, 4(r6)
_lsWorldRow:
mulli r11, r11, 320
add r8, r8, r11
lfs f0, 12(r8)
stw r8, 4(r10)
stfs f0, 8(r10)
stfs f0, 24(r10)
li r11, 0
stw r11, 20(r10)
stw r11, 28(r10)
stw r31, 16(r10)
stw r9, 0(r10)
blr
_lsWorldRelease:
; Ease out of the last visible pose, including mid-recovery exits.
lwz r11, 0(r10)
cmpwi r11, 0
beq _lsRet
cmplw r11, r9
bne _lsWorldClear
lwz r11, 16(r10)
cmplw r11, r31
bne _lsWorldClear
lis r7, _lsV@ha
addi r7, r7, _lsV@l
lwz r8, 4(r7)
cmpwi r8, 0
beq _lsWorldReleaseGroup
; Do not drop a held blade on the dispatcher tick before Iai starts.
lbz r11, 0x3E(r12)
cmpwi r11, 4
bne _lsCheckIdle
lhz r11, 0x40(r12)
cmpwi r11, 0x41
beq _lsRet
b _lsDropGrip
_lsCheckIdle:
cmpwi r11, 0
bne _lsDropGrip
lhz r11, 0x40(r12)
cmpwi r11, 0
bne _lsDropGrip
lis r11, _lsIaiGrip@ha
addi r11, r11, _lsIaiGrip@l
addi r11, r11, 3920
cmplw r8, r11
blt _lsDropGrip
lfs f0, 28(r10)
lfs f1, 32(r10)
fcmpu cr0, f0, f1
bge _lsDropGrip
lfs f2, 0x1C(r31)
fadds f0, f0, f2
stfs f0, 28(r10)
blr
_lsDropGrip:
li r8, 0
stw r8, 0(r7)
stw r8, 4(r7)
stw r8, 8(r7)
_lsWorldReleaseGroup:
lbz r11, 0x3E(r12)
cmpwi r11, 4
beq _lsWorldDecay
cmplwi r11, 1
bgt _lsWorldClear
_lsWorldDecay:
lfs f0, 20(r10)
lfs f1, 12(r10)
lis r11, _lsK@ha
addi r11, r11, _lsK@l
lfs f4, 28(r11)
; A jumping slash exits into a long native wind-up. Give it a little
; longer to hand the sword back without changing Foresight or Iai.
lwz r8, 4(r10)
lis r7, _lsJumpFrames@ha
addi r7, r7, _lsJumpFrames@l
cmplw r8, r7
blt _lsWorldFadeDuration
lis r7, _lsSheatheGrip@ha
addi r7, r7, _lsSheatheGrip@l
cmplw r8, r7
bge _lsWorldFadeDuration
lis r7, _lsJumpTiming@ha
addi r7, r7, _lsJumpTiming@l
lfs f1, 8(r7)
lfs f4, 12(r7)
_lsWorldFadeDuration:
lfs f2, 0x1C(r31)
fadds f0, f0, f2
fcmpu cr0, f0, f1
bge _lsWorldClear
stfs f0, 20(r10)
; Fade with smoothstep of remaining time, starting at the visible weight.
fsubs f0, f1, f0
fmuls f0, f0, f4
fadds f2, f0, f0
lfs f3, 56(r11)
fsubs f3, f3, f2
fmuls f0, f0, f0
fmuls f0, f0, f3
lfs f2, 24(r10)
fmuls f0, f0, f2
stfs f0, 8(r10)
blr
_lsWorldClear:
li r9, 0
stw r9, 0(r10)
stw r9, 4(r10)
stw r9, 8(r10)
stw r9, 16(r10)
stw r9, 20(r10)
stw r9, 24(r10)
stw r9, 28(r10)
lis r7, _lsV@ha
addi r7, r7, _lsV@l
stw r9, 0(r7)
stw r9, 4(r7)
stw r9, 8(r7)
blr

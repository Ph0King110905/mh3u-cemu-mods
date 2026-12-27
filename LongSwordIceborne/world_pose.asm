; Only the local Long Sword hunter's 20 physical joints. Other skeletons,
; prop transforms and misaligned inputs go through the original path.
lis r12, _lsWorldPose@ha
addi r12, r12, _lsWorldPose@l
lwz r11, 0(r12)
cmpwi r11, 0
beq _lsWorldPass
subf r11, r11, r4
cmplwi r11, 3040
bgt _lsWorldPass
mulli r9, r11, 3277
rlwinm r9, r9, 13, 27, 31
mulli r8, r9, 160
cmplw r8, r11
bne _lsWorldPass
lwz r8, 0x38(r4)
lwz r10, 16(r12)
cmplw r8, r10
bne _lsWorldPass
lwz r10, 4(r12)
; Enter from the pose before the carrier ever starts rotating, including
; ticks at zero World weight. r4/r5 otherwise retain their native source.
lis r8, _lsV@ha
addi r8, r8, _lsV@l
lwz r11, 0(r8)
lwz r8, 8(r8)
cmpwi r8, 0
beq _lsWorldSourceReady
lwz r7, 0(r12)
cmplw r11, r7
bne _lsWorldSourceReady
cmpwi r9, 0
bne _lsWorldSourceLimb
mr r5, r8
b _lsWorldSourceReady
_lsWorldSourceLimb:
slwi r11, r9, 4
add r4, r8, r11
_lsWorldSourceReady:
cmpwi r9, 0
bne _lsWorldLimb
; Root XYZ is hip offset within the pose. World travel is applied separately.
lis r11, _lsPos@ha
addi r11, r11, _lsPos@l
lfs f0, 8(r12)
lfs f1, 0(r5)
lfs f2, 0(r10)
fsubs f2, f2, f1
fmadds f1, f2, f0, f1
stfs f1, 0(r11)
lfs f1, 4(r5)
lfs f2, 4(r10)
fsubs f2, f2, f1
fmadds f1, f2, f0, f1
stfs f1, 4(r11)
lfs f1, 8(r5)
lfs f2, 8(r10)
fsubs f2, f2, f1
fmadds f1, f2, f0, f1
stfs f1, 8(r11)
mr r5, r11
b _lsPoseStock
_lsWorldLimb:
slwi r9, r9, 4
add r10, r10, r9
lwz r11, 8(r12)
lis r9, 0x3F80
cmplw r11, r9
bne _lsWorldBlend
mr r4, r10
b _lsPoseStock
_lsWorldBlend:
lfs f4, 0(r10)
lfs f5, 4(r10)
lfs f6, 8(r10)
lfs f7, 12(r10)
b _lsPoseMix
_lsWorldPass:

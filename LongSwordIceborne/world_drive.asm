; One continuous stationary native motion supplies timing. Add only changes
; in the source path, using MH3U's horizontal land movement accumulator.
; The game still resolves terrain, collisions and hitstop.
_lsFSDrive:
lis r8, _lsTiming@ha
addi r8, r8, _lsTiming@l
lfs f0, 28(r8)
lis r7, _lsWorldPath@ha
addi r7, r7, _lsWorldPath@l
b _lsPathDrive
_lsJumpDrive:
lis r8, _lsJumpTiming@ha
addi r8, r8, _lsJumpTiming@l
lfs f0, 4(r8)
lis r7, _lsJumpPath@ha
addi r7, r7, _lsJumpPath@l
_lsPathDrive:
lfs f4, 0x2A0(r31)
lfs f5, 0x29C(r31)
fcmpu cr0, f5, f4
ble _lsRet
fsubs f6, f5, f4
lfs f1, 64(r29)
fcmpu cr0, f6, f1
bgt _lsRet
fcmpu cr0, f4, f0
bge _lsRet
fcmpu cr0, f5, f0
ble _lsFSBound
fadds f5, f0, f0
; Copy the clamped endpoint without a floating move opcode.
fsubs f5, f5, f0
_lsFSBound:
fctiwz f0, f4
fctiwz f1, f5
stfd f0, 8(r1)
stfd f1, 16(r1)
lwz r10, 12(r1)
lwz r11, 20(r1)
cmplwi r10, 185
bgt _lsRet
cmplwi r11, 186
bgt _lsRet
mr r8, r7
slwi r10, r10, 4
slwi r11, r11, 4
add r10, r10, r8
add r11, r11, r8
lfs f0, 8(r10)
lfs f1, 8(r11)
fsubs f4, f4, f0
fsubs f5, f5, f1
lfs f6, 0(r10)
lfs f7, 4(r10)
lfs f8, 16(r10)
lfs f9, 20(r10)
fsubs f8, f8, f6
fsubs f9, f9, f7
fmadds f6, f8, f4, f6
fmadds f7, f9, f4, f7
lfs f8, 0(r11)
lfs f9, 4(r11)
lfs f10, 16(r11)
lfs f11, 20(r11)
fsubs f10, f10, f8
fsubs f11, f11, f9
fmadds f8, f10, f5, f8
fmadds f9, f11, f5, f9
fsubs f0, f8, f6
fsubs f1, f9, f7
lfs f2, 0x90(r31)
lfs f3, 0x98(r31)
lfs f4, 0xE0(r30)
lfs f5, 0xE8(r30)
fmadds f4, f2, f1, f4
fmadds f5, f3, f1, f5
fmadds f4, f3, f0, f4
fmuls f6, f2, f0
fsubs f5, f5, f6
stfs f4, 0xE0(r30)
stfs f5, 0xE8(r30)
blr

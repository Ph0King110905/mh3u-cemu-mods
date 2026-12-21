[MH3U_RadialWheel_US_v32]
moduleMatches = 0x9D2F15E5
.origin = codecave

; Status shared with the read-only display. All fields are guest-endian.
_rw:
.uint 0x52574C31
.uint 0x4D483355
; quest and player timeouts, live local state pointer
.uint 0
.uint 0
.uint 0
; open, sector (1..8), page, pending command, wait for neutral
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
; edit counter, feedback, request count, heartbeat, hold frames
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.float 0.41421356
; WHEEL BEGIN
.uint 10
.uint 9
.uint 23
.uint 24
.uint 167
.uint 208
.uint 176
.uint 1011
.uint 80
.uint 79
.uint 74
.uint 64
.uint 65
.uint 66
.uint 70
.uint 73
.uint 18
.uint 21
.uint 16
.uint 51
.uint 1012
.uint 28
.uint 36
.uint 13
.uint 157
.uint 160
.uint 146
.uint 165
.uint 198
.uint 177
.uint 197
.uint 1014
; WHEEL END

; Gate VPAD capture on a recent live quest and a local hunter update.
_rwQuest:
lis r12, _rw@ha
addi r12, r12, _rw@l
li r11, 0
lwz r10, 0(r29)
cmpwi r10, 0
beq _rwGate
lhz r9, 0x2C(r10)
cmpwi r9, 0x100
bne _rwGate
lwz r9, 0x24(r10)
cmpwi r9, 0
ble _rwGate
li r11, 6
_rwGate:
stw r11, 8(r12)
mr r3, r31
b 0x0216F9D4

; VPAD sampled immediately after the two existing shortcut hooks.
; Only volatile registers are used, keeping the memcpy arguments r4, r5.
_rwPad:
lis r12, _rw@ha
addi r12, r12, _rw@l
lwz r9, 52(r12)
addi r9, r9, 1
stw r9, 52(r12)
lwz r9, 8(r12)
cmpwi r9, 0
beq _rwOff
addi r9, r9, -1
stw r9, 8(r12)
lwz r9, 12(r12)
cmpwi r9, 0
beq _rwOff
addi r9, r9, -1
stw r9, 12(r12)
lwz r7, 12(r1)
andi. r8, r7, 0x2C
cmpwi r8, 0x20
bne _rwOff
lwz r6, 16(r1)
lwz r9, 56(r12)
cmpwi r9, 15
bge _rwPage
addi r9, r9, 1
stw r9, 56(r12)
cmpwi r9, 4
blt _rwPage
li r9, 1
stw r9, 20(r12)
_rwPage:
li r10, 0
andi. r8, r6, 0x200
bne _rwPageSet
li r10, 1
andi. r8, r6, 0x400
bne _rwPageSet
li r10, 2
andi. r8, r6, 0x100
bne _rwPageSet
li r10, 3
andi. r8, r6, 0x800
beq _rwAim
_rwPageSet:
stw r10, 28(r12)
li r10, 0
stw r10, 24(r12)
stw r10, 44(r12)
li r10, 1
stw r10, 20(r12)

; Enter above 0.52 per axis, keep the last direction during spring-back,
; commit only below 0.24. Compare the smaller component with tan(pi/8).
_rwAim:
lwz r7, 32(r1)
lwz r8, 36(r1)
clrlwi r9, r7, 1
clrlwi r10, r8, 1
lis r11, 0x3F05
cmplw r9, r11
bge _rwTilt
cmplw r10, r11
bge _rwTilt
lis r11, 0x3E76
cmplw r9, r11
bgt _rwFilter
cmplw r10, r11
bgt _rwFilter
lwz r9, 24(r12)
li r10, 0
stw r10, 24(r12)
stw r10, 36(r12)
cmpwi r9, 0
beq _rwFilter
lwz r10, 28(r12)
slwi r10, r10, 3
add r9, r9, r10
stw r9, 32(r12)
b _rwFilter

_rwTilt:
lwz r11, 36(r12)
cmpwi r11, 0
bne _rwFilter
li r11, 1
stw r11, 20(r12)
lfs f0, 32(r1)
lfs f1, 36(r1)
fabs f0, f0
fabs f1, f1
lfs f2, 60(r12)
fmuls f3, f1, f2
fcmpu cr0, f0, f3
blt _rwVertical
fmuls f3, f0, f2
fcmpu cr0, f1, f3
blt _rwHorizontal
li r9, 2
cmpwi r8, 0
bge _rwMirror
li r9, 4
_rwMirror:
cmpwi r7, 0
bge _rwMark
subfic r9, r9, 10
b _rwMark
_rwVertical:
li r9, 1
cmpwi r8, 0
bge _rwMark
li r9, 5
b _rwMark
_rwHorizontal:
li r9, 3
cmpwi r7, 0
bge _rwMark
li r9, 7
_rwMark:
stw r9, 24(r12)
li r11, 0
stw r11, 44(r12)
andis. r10, r6, 2
beq _rwFilter
lwz r10, 28(r12)
slwi r10, r10, 3
add r9, r9, r10
ori r9, r9, 0x100
stw r9, 32(r12)
li r11, 1
stw r11, 36(r12)
li r11, 0
stw r11, 24(r12)

; Leave the usual L + face buttons and the movement stick alone.
_rwFilter:
li r10, 0
stw r10, 32(r1)
stw r10, 36(r1)
lis r11, 0x0782
ori r11, r11, 0x0F00
lwz r7, 12(r1)
lwz r8, 16(r1)
lwz r9, 20(r1)
andc r7, r7, r11
andc r8, r8, r11
andc r9, r9, r11
stw r7, 12(r1)
stw r8, 16(r1)
stw r9, 20(r1)
b _rwResume
_rwOff:
li r9, 0
stw r9, 20(r12)
stw r9, 24(r12)
stw r9, 32(r12)
stw r9, 36(r12)
stw r9, 44(r12)
stw r9, 56(r12)
_rwResume:
addi r3, r30, 0x2D0
b 0x02BCBD00

; Called on the local item bar tick after the game's own gameplay gates.
; Use exactly one press of the touch-item panel (action 0x65).
_rwTick:
lis r12, _rw@ha
addi r12, r12, _rw@l
lwz r10, 0xE30(r31)
li r11, 5
stw r11, 12(r12)
stw r10, 16(r12)
b 0x028945F4

; The engine sets the normal item availability flag just before this call.
_rwDispatch:
lis r12, _rw@ha
addi r12, r12, _rw@l
lwz r10, 16(r12)
cmplw r10, r28
bne _rwReturn
lwz r9, 32(r12)
cmpwi r9, 0
beq _rwReturn
li r11, 0
stw r11, 32(r12)
lwz r11, 8(r12)
cmpwi r11, 0
beq _rwReturn
lis r11, 0x1020
lwz r11, -0x2464(r11)
lbz r8, 0x4B(r11)
lbz r7, 0x3C(r10)
cmplw r7, r8
bne _rwReturn
clrlwi r8, r9, 24
addi r8, r8, -1
cmplwi r8, 31
bgt _rwReturn
slwi r8, r8, 2
add r7, r12, r8
andi. r9, r9, 0x100
beq _rwUse
lhz r8, 0x568(r10)
cmplwi r8, 23
bgt _rwMissing
slwi r8, r8, 2
add r8, r10, r8
lhz r9, 0x4D8(r8)
cmplwi r9, 1
ble _rwMissing
cmplwi r9, 0x5FD
bge _rwMissing
lha r6, 0x4DA(r8)
cmpwi r6, 0
ble _rwMissing
stw r9, 64(r7)
lwz r6, 40(r12)
addi r6, r6, 1
stw r6, 40(r12)
li r6, 3
stw r6, 44(r12)
b _rwReturn

_rwUse:
lwz r4, 64(r7)
cmplwi r4, 1
ble _rwMissing
cmplwi r4, 0x5FD
bge _rwMissing
li r6, 0
_rwScan:
slwi r7, r6, 2
add r7, r10, r7
lhz r8, 0x4D8(r7)
cmplw r8, r4
bne _rwNext
lha r9, 0x4DA(r7)
cmpwi r9, 0
bgt _rwFound
_rwNext:
addi r6, r6, 1
cmpwi r6, 24
blt _rwScan
_rwMissing:
li r11, 2
stw r11, 44(r12)
b _rwReturn

_rwFound:
stwu r1, -0x40(r1)
mflr r0
stw r0, 0x44(r1)
stmw r27, 0x2C(r1)
mr r27, r12
mr r28, r10
mr r29, r6
mr r30, r4
li r11, 4
stw r11, 44(r27)
; Same item metadata check as the touch palette, plus usable quantity.
mr r3, r30
bl 0x0203A6DC
lbz r11, 2(r3)
andi. r11, r11, 8
beq _rwFinish
lbz r11, 0(r3)
cmpwi r11, 1
beq _rwFinish
cmpwi r11, 4
beq _rwFinish
mr r3, r31
mr r4, r30
bl 0x0289AD20
cmpwi r3, 0
beq _rwFinish
lbz r11, 0x570(r28)
cmpwi r11, 0
bne _rwCheckWeapon
mr r3, r31
mr r4, r28
mr r5, r30
bl 0x029148E8
cmpwi r3, 0
beq _rwFinish
_rwCheckWeapon:
mr r3, r31
bl 0x0285F770
cmpwi r3, 1
bne _rwAllowed
lbz r11, 2(r28)
cmpwi r11, 1
bne _rwFinish
_rwAllowed:
mr r3, r31
bl 0x02848B90
cmpwi r3, 0
beq _rwFinish
lis r3, 0x1031
lwz r3, 0x4578(r3)
cmpwi r3, 0
beq _rwFinish
sth r29, 0x56A(r28)
li r4, 0x65
bl 0x02142F84
li r11, 1
stw r11, 44(r27)
lwz r11, 48(r27)
addi r11, r11, 1
stw r11, 48(r27)
_rwFinish:
lmw r27, 0x2C(r1)
lwz r0, 0x44(r1)
mtlr r0
addi r1, r1, 0x40
_rwReturn:
mr r3, r31
b 0x028A387C

0x028A3878 = b _rwDispatch

0x02BCBCFC = b _rwPad
0x0216F9D0 = b _rwQuest
0x028945F0 = b _rwTick

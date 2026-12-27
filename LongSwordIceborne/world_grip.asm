; Before the native roundslash is started, save the outgoing pose once.
; While MH3U crossfades its carrier it can show frame 80 for eight ticks.
; Sampling its moving arms as the blend source would spin the blade twice.
; r31 hunter, r30 state. Never change the actual animation buffers.
_lsGrabPose:
li r0, 0
b _lsGrabStart
; Jump starts from the last visible Fade Slash pose and uses normal
; sword attachments. Share the same local skeleton and owner checks.
_lsGrabJumpPose:
li r0, 1
_lsGrabStart:
lis r8, _lsV@ha
addi r8, r8, _lsV@l
li r7, 0
stw r7, 8(r8)
lwz r7, 0x230(r31)
cmpwi r7, 20
bne _lsRet
lwz r7, 0x234(r31)
cmpwi r7, 0
beq _lsRet
addi r7, r7, 96
lis r10, _lsWorldPose@ha
addi r10, r10, _lsWorldPose@l
lwz r11, 0(r10)
cmplw r7, r11
bne _lsGrabNative
lwz r11, 16(r10)
cmplw r11, r31
bne _lsGrabNative
lwz r11, 8(r10)
lis r9, 0x3F80
cmplw r11, r9
bne _lsGrabNative
; A direct cancel from another fully active World move.
lwz r9, 4(r10)
cmpwi r9, 0
bne _lsGrabReady
_lsGrabNative:
lis r9, _lsOutgoing@ha
addi r9, r9, _lsOutgoing@l
mr r11, r9
mr r6, r7
li r5, 20
_lsGrabJoint:
lwz r4, 0x38(r6)
cmplw r4, r31
bne _lsRet
mr r4, r6
cmpwi r5, 20
bne _lsGrabCopy
addi r4, r4, 32
_lsGrabCopy:
lwz r3, 0(r4)
stw r3, 0(r11)
lwz r3, 4(r4)
stw r3, 4(r11)
lwz r3, 8(r4)
stw r3, 8(r11)
lwz r3, 12(r4)
stw r3, 12(r11)
addi r6, r6, 160
addi r11, r11, 16
addi r5, r5, -1
cmpwi r5, 0
bne _lsGrabJoint
_lsGrabReady:
stw r9, 8(r8)
stw r7, 0(r8)
cmpwi r0, 1
beq _lsGrabJumpReady
lis r9, _lsSheatheGrip@ha
addi r9, r9, _lsSheatheGrip@l
stw r9, 4(r8)
lis r9, _lsSheatheFrames@ha
addi r9, r9, _lsSheatheFrames@l
b _lsGrabWorld
_lsGrabJumpReady:
li r9, 0
stw r9, 4(r8)
lis r9, _lsJumpFrames@ha
addi r9, r9, _lsJumpFrames@l
_lsGrabWorld:
stw r7, 0(r10)
stw r31, 16(r10)
stw r9, 4(r10)
li r9, 0
stw r9, 8(r10)
stw r9, 20(r10)
stw r9, 24(r10)
blr

; Keep the same two-handed attachment for the entire sequence, including
; while the game sets drawn to zero. The placement table accounts for the
; other hand taking over on the one-handed cut. All other models stay native.
_lsHang:
lis r12, _lsStyle@ha
lwz r12, _lsStyle@l(r12)
cmpwi r12, 1
bne _lsHgStock
lis r12, _lsHunter@ha
lwz r12, _lsHunter@l(r12)
cmplw r24, r12
bne _lsHgStock
lis r12, _lsV@ha
addi r12, r12, _lsV@l
lwz r11, 4(r12)
cmpwi r11, 0
beq _lsHgStock
cmpwi r31, 7
bne _lsHgStock
li r11, 1
stb r11, 0x11(r27)
li r11, 8
stw r11, 0xC(r27)
_lsHgStock:
addi r11, r29, 0x28
b 0x02841538

; The game has calculated its attachment tables. Write XYZ and Euler XYZ
; only for the local sword or scabbard. Preserve f0 for the stock copy loop.
_lsPlace:
cmpwi r10, 0
bne _lsPlStock
lis r12, _lsStyle@ha
lwz r12, _lsStyle@l(r12)
cmpwi r12, 1
bne _lsPlStock
lis r12, _lsHunter@ha
lwz r12, _lsHunter@l(r12)
lwz r11, 4(r29)
cmplw r11, r12
bne _lsPlStock
lis r12, _lsV@ha
addi r12, r12, _lsV@l
lwz r7, 4(r12)
cmpwi r7, 0
beq _lsPlStock
lbz r11, 0x10(r30)
cmpwi r11, 0x12
beq _lsPlSheath
cmpwi r11, 7
bne _lsPlStock
li r11, 1
stb r11, 0x11(r30)
li r11, 8
stw r11, 0xC(r30)
addi r8, r30, 0x20
b _lsPlCopy
_lsPlSheath:
addi r7, r7, 28
addi r8, r30, 0xE0
_lsPlCopy:
lwz r9, 0(r7)
stw r9, 0x10(r8)
lwz r9, 4(r7)
stw r9, 0x14(r8)
lwz r9, 8(r7)
stw r9, 0x18(r8)
lwz r9, 12(r7)
stw r9, 0x20(r8)
lwz r9, 16(r7)
stw r9, 0x24(r8)
lwz r9, 20(r7)
stw r9, 0x28(r8)
lwz r8, 8(r30)
cmpwi r8, 0
beq _lsPlStock
lwz r9, 24(r7)
stw r9, 0x60(r8)
stw r9, 0x64(r8)
stw r9, 0x68(r8)
_lsPlStock:
mulli r0, r10, 0x30
b 0x028417BC

[MH3U_QuestShortcut_US_v32]
moduleMatches = 0x9D2F15E5

.origin = codecave

; 0 released, 1 pressed, 2 consumed until release
_qcButtons:
.uint 2

; Sample the first valid VPAD status just before the game copies it.
_qcRead:
lis r12, _qcButtons@ha
lwz r10, 0xC(r1)
andi. r10, r10, 0x4038
cmpwi r10, 0x4038
bne _qcRelease
lwz r11, _qcButtons@l(r12)
cmpwi r11, 0
bne _qcResumeRead
li r11, 1
b _qcStore
_qcRelease:
li r11, 0
_qcStore:
stw r11, _qcButtons@l(r12)
_qcResumeRead:
li r5, 0xAC
b 0x02BCBCF8

; This path runs on the active quest tick before the objective checks.
; r31 owns the quest and r29 points to its current data pointer.
_qcTick:
lis r12, _qcButtons@ha
lwz r11, _qcButtons@l(r12)
cmpwi r11, 1
bne _qcResumeTick
li r11, 2
stw r11, _qcButtons@l(r12)
lwz r10, 0(r29)
lhz r9, 0x2C(r10)
cmpwi r9, 0x100
bne _qcResumeTick
lwz r9, 0x24(r10)
cmpwi r9, 0
ble _qcResumeTick
lbz r9, 0x84(r10)
cmplwi r9, 2
bgt _qcResumeTick
mr r3, r31
li r4, 1
bl 0x0216A820
cmpwi r3, 0
bne _qcResumeTick

li r4, 0
bl _qcObjective
lwz r10, 0(r29)
lbz r9, 0x84(r10)
cmpwi r9, 1
bne _qcResumeTick
li r4, 1
bl _qcObjective
_qcResumeTick:
mr r3, r31
b 0x0216F9CC

; Follow the delivery and hunt handlers for active, unfinished objectives.
_qcObjective:
lwz r10, 0(r29)
slwi r9, r4, 3
add r10, r10, r9
lwz r8, 0x88(r10)
andi. r9, r8, 0x68
cmpwi r9, 8
bne _qcSkip
lha r9, 0x8E(r10)
cmpwi r9, 0
ble _qcSkip
li r9, 0
sth r9, 0x8E(r10)
mr r3, r31
li r5, 0
andi. r8, r8, 1
beq _qcSubmit
li r5, 0x100
_qcSubmit:
b 0x0216AE60
_qcSkip:
blr

0x02BCBCF4 = b _qcRead
0x0216F9C8 = b _qcTick

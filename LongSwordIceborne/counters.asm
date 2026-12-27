; All timings below use MH3U animation frames. The Iai animations begin
; at frame 8. The Foresight return has its own substate and cannot parry.
_lsTiming:
.float 14.0
.float 20.0
.float 36.0
.float 21.0
.float 38.0
.float 70.0
.float 82.0
.float 186.0
.float 96.0
.float 0.0
.float 0.0
.float 0.0
.float 0.0
.float 0.0
.float 1.30
.float 80.0
_lsRound:
.uint 0
_lsEnough:
.uint 0

; Take a counter only when the game's incoming contact callback actually
; resolves an eligible attack against this hunter. Nothing is granted by
; pressing a button in empty space. No change to the source monster.
_lsCounter:
lis r12, _lsStyle@ha
lwz r12, _lsStyle@l(r12)
cmpwi r12, 1
bne _lsCoStock
lis r12, _lsHunter@ha
lwz r12, _lsHunter@l(r12)
cmplw r4, r12
bne _lsCoStock
lwz r12, 0xE30(r4)
lbz r11, 2(r12)
cmpwi r11, 7
bne _lsCoStock
lbz r11, 0x3D(r12)
cmpwi r11, 3
beq _lsCoStock
lbz r11, 0x3E(r12)
cmpwi r11, 4
bne _lsCoStock
lbz r11, 6(r5)
cmpwi r11, 0
beq _lsCoStock
lbz r11, 0x48(r5)
cmpwi r11, 0x20
beq _lsCoKind
cmpwi r11, 0xE
beq _lsCoKind
cmpwi r11, 0xF
beq _lsCoKind
cmpwi r11, 0
beq _lsCoStock
cmplwi r11, 9
bgt _lsCoStock
_lsCoKind:
lhz r11, 0x40(r12)
lbz r10, 7(r12)
cmplwi r10, 1
bgt _lsCoStock
lis r9, _lsTiming@ha
addi r9, r9, _lsTiming@l
cmpwi r11, 0x41
beq _lsCoLight
cmpwi r11, 0x42
beq _lsCoHeavy
cmpwi r11, 0x45
bne _lsCoStock
cmpwi r10, 0
bne _lsCoLoaded
lha r11, 0x66E(r12)
cmpwi r11, 10
blt _lsCoStock
b _lsCoSuccess
_lsCoLoaded:
lis r11, _lsEnough@ha
lwz r11, _lsEnough@l(r11)
cmpwi r11, 1
bne _lsCoStock
lfs f13, 8(r9)
b _lsCoTime
_lsCoLight:
lfs f13, 0(r9)
b _lsCoTime
_lsCoHeavy:
lfs f13, 4(r9)
_lsCoTime:
cmpwi r10, 0
beq _lsCoSuccess
lfs f0, 0x2A0(r4)
fcmpu cr0, f0, f13
bge _lsCoStock
_lsCoSuccess:
lis r12, _lsParry@ha
lwz r11, _lsParry@l(r12)
cmpwi r11, 0
bne _lsRet
li r11, 1
stw r11, _lsParry@l(r12)
; Short contact protection for the same lingering monster hitbox.
mr r3, r4
li r4, 12
b 0x028A5E40
_lsCoStock:
b 0x021283EC

; Consume a pending counter cue just once. The latch stays set until the
; next action so contact before the first animation update is not lost.
_lsCue:
lis r9, _lsParry@ha
lwz r8, _lsParry@l(r9)
cmpwi r8, 1
bne _lsRet
li r8, 2
stw r8, _lsParry@l(r9)
mflr r0
stw r0, 0x20(r1)
bl _lsGlow
bl _lsRumble
lwz r0, 0x20(r1)
mtlr r0
blr

; Iai Spirit Slash, with the two attacks priced separately by starting
; color. A missed parry spends one rank as the counter window closes,
; even if the attack later whiffs. There is no extra parry MV multiplier.
_lsSpirit:
cmpwi r10, 0
bne _lsISRun
bl _lsSaveLevel
li r4, 0x467
li r5, 3
li r6, 8
lis r7, _lsIaiSpiritFollow@ha
addi r7, r7, _lsIaiSpiritFollow@l
bl _lsBegin
bl _lsGlow
b _lsDone
_lsISRun:
bl _lsCue
lis r9, _lsTiming@ha
addi r9, r9, _lsTiming@l
lfs f1, 12(r9)
bl _lsAt
beq _lsISFirst
lis r9, _lsParry@ha
lwz r8, _lsParry@l(r9)
cmpwi r8, 0
bne _lsISFirst
lha r8, 0x670(r30)
cmpwi r8, 0
ble _lsISFirst
mr r3, r31
li r4, -1
bl 0x02892754
_lsISFirst:
lfs f1, 12(r29)
bl _lsAt
beq _lsISLast
lis r9, _lsLevel@ha
lwz r4, _lsLevel@l(r9)
addi r4, r4, 2
bl _lsArm
bl _lsRumble
_lsISLast:
lis r9, _lsTiming@ha
addi r9, r9, _lsTiming@l
lfs f1, 16(r9)
bl _lsAt
beq _lsISEnd
lis r9, _lsLevel@ha
lwz r4, _lsLevel@l(r9)
cmpwi r4, 0
beq _lsISEnd
addi r4, r4, 5
bl _lsArm
_lsISEnd:
mr r3, r31
bl 0x028654E8
cmpwi r3, 0
bne _lsIdle
lfs f1, 24(r29)
bl _lsAt
beq _lsDone
li r9, 0
stb r9, 0x58(r30)
b _lsShFinish

; Foresight. Snapshot the meter before draining it. One stationary
; sword-drawn carrier supports all 187 samples of the uploaded clip.
_lsForesight:
cmpwi r10, 0
bne _lsFSRun
lis r9, _lsRound@ha
addi r9, r9, _lsRound@l
li r8, 0
stw r8, 0(r9)
lha r7, 0x66E(r30)
sth r8, 0x66E(r30)
cmpwi r7, 10
blt _lsFSSpent
li r8, 1
_lsFSSpent:
stw r8, 4(r9)
li r4, 0x3E9
li r5, 4
li r6, 0
lis r7, _lsEmpty@ha
addi r7, r7, _lsEmpty@l
bl _lsBegin
b _lsDone
_lsFSRun:
bl _lsCue
bl _lsFSDrive
lis r9, _lsTiming@ha
addi r9, r9, _lsTiming@l
lfs f0, 0x2A0(r31)
lfs f1, 8(r9)
fcmpu cr0, f0, f1
blt _lsFSFinish
li r10, 2
stb r10, 7(r30)
lfs f1, 20(r9)
bl _lsAt
beq _lsFSResolve
li r4, 10
lis r9, _lsEnough@ha
lwz r8, _lsEnough@l(r9)
cmpwi r8, 0
beq _lsFSArm
li r4, 11
_lsFSArm:
bl _lsArm
lis r9, _lsParry@ha
lwz r8, _lsParry@l(r9)
cmpwi r8, 0
beq _lsFSResolve
lis r9, _lsTiming@ha
addi r9, r9, _lsTiming@l
lfs f1, 56(r9)
lfs f0, 0xA14(r30)
fmuls f0, f0, f1
stfs f0, 0xA14(r30)
_lsFSResolve:
lbz r8, 9(r30)
cmpwi r8, 0
beq _lsFSExit
cmpwi r8, 2
beq _lsFSChain
; The hit callback only sets this byte after an actual counter.
li r8, 2
stb r8, 9(r30)
mr r3, r31
li r4, 100
bl 0x028A473C
bl _lsGlow
bl _lsRumble
_lsFSChain:
lis r9, _lsRound@ha
lwz r8, _lsRound@l(r9)
cmpwi r8, 0
beq _lsFSExit
lfs f0, 0x2A0(r31)
lis r9, _lsTiming@ha
addi r9, r9, _lsTiming@l
lfs f1, 60(r9)
fcmpu cr0, f0, f1
blt _lsDone
; Use the stock Roundslash so the game awards the color only on a hit.
mr r3, r31
li r4, 4
li r5, 0x1E
li r6, 0
ori r6, r6, 0x8000
bl 0x02895564
b _lsDone
_lsFSExit:
lis r9, _lsTiming@ha
addi r9, r9, _lsTiming@l
lfs f0, 0x2A0(r31)
lfs f1, 28(r9)
fcmpu cr0, f0, f1
bge _lsIdle
lfs f1, 24(r9)
fcmpu cr0, f0, f1
blt _lsFSFinish
lbz r8, 8(r30)
cmpwi r8, 0
bne _lsFSFree
; Reuse the native Long Sword poke follow-ups once the return has finished.
li r8, 1
stb r8, 8(r30)
mr r3, r31
lis r4, 0x102C
addi r4, r4, 0x478
li r5, 0
bl 0x028B2C4C
_lsFSFree:
lhz r8, 0x1A0(r30)
andi. r8, r8, 0x40
beq _lsFSWalk
lhz r8, 0x19C(r30)
andi. r8, r8, 0x80
beq _lsShRoll
_lsFSWalk:
lis r9, _lsTiming@ha
addi r9, r9, _lsTiming@l
lfs f0, 0x2A0(r31)
lfs f1, 32(r9)
fcmpu cr0, f0, f1
blt _lsFSFinish
mr r3, r31
li r4, 0
li r5, 0
bl 0x02869BB8
cmpwi r3, 0
bne _lsIdle
_lsFSFinish:
mr r3, r31
bl 0x028654E8
cmpwi r3, 0
bne _lsIdle
b _lsDone

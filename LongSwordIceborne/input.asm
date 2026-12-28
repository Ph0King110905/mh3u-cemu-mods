; Grounded attack recovery, in MH3U animation frames. These are explicit
; because the native Roundslash and some multi-stage moves lack combo tables.
; Each row is four byte pairs [minimum substate, earliest exit frame].
; Entries 0x00..0x1f. 07 is recoil and 1f is the auto-sheathe tail.
_lsGates:
.uint 0x02440244
.uint 0x023E023E
.uint 0x01220224
.uint 0x02440000
.uint 0x0244022E
.uint 0x022E022E
.uint 0x022E022E
.uint 0x022E022E
.uint 0x012E012E
.uint 0x02380238
.uint 0x02380238
.uint 0x02380238
.uint 0x0222022E
.uint 0x022E0124
.uint 0x02600260
.uint 0x01300000
; 41 Iai, 42 Iai Spirit, 43 Thrust, 44 Breaker, 45 Foresight, 46 Spirit Jumping Slash
_lsAddedGates:
.uint 0x012E0134
.uint 0x01240156
.uint 0x0252012C
; Short chord grace. The face button and the trigger have different
; actuation thresholds. Keep the normal attack responsive on the first tap.
_lsChord:
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0 ; Y grace
.uint 0 ; Y started from neutral
.uint 0 ; last attack
.uint 0 ; queued source action

; The buffer belongs to the current local Long Sword. Only a fresh button
; edge creates a request. A buffered chord owns the native follow-up check,
; so the stock dodge / Spirit I cannot steal its button while we wait.
_lsInput:
lis r11, _lsStyle@ha
lwz r11, _lsStyle@l(r11)
cmpwi r11, 1
bne _lsInStock
lwz r12, 0xE30(r3)
lbz r11, 2(r12)
cmpwi r11, 7
bne _lsInStock
stwu r1, -0x30(r1)
mflr r0
stw r0, 0x34(r1)
stw r31, 0x2C(r1)
stw r30, 0x28(r1)
stw r29, 0x24(r1)
mr r31, r3
mr r30, r12
bl 0x0285E67C
cmpwi r3, 0
beq _lsInLeave
lis r10, _lsBuf@ha
addi r10, r10, _lsBuf@l
lbz r11, 0x3D(r30)
cmpwi r11, 3
beq _lsInReset
lis r9, _lsHunter@ha
lwz r8, _lsHunter@l(r9)
cmplw r8, r31
beq _lsInOwner
stw r31, _lsHunter@l(r9)
li r8, 0
stw r8, 0(r10)
stw r8, 8(r10)
stw r8, 12(r10)
stw r8, 20(r10)
stw r8, 32(r10)
lis r7, _lsChord@ha
addi r7, r7, _lsChord@l
stw r8, 0(r7)
stw r8, 4(r7)
stw r8, 16(r7)
stw r8, 20(r7)
stw r8, 24(r7)
_lsInOwner:
lbz r11, 0x3E(r30)
cmpwi r11, 4
beq _lsInFight
lbz r7, 0x58(r30)
cmpwi r7, 1
bne _lsInReset
li r7, 8
stw r7, 28(r10)
cmplwi r11, 1
bgt _lsInBreak
cmpwi r11, 0
bne _lsNeutralTable
lhz r7, 0x40(r30)
cmpwi r7, 0
bne _lsInBreak
_lsNeutralTable:
lwz r7, 0x5AC(r30)
lis r6, 0x102C
addi r6, r6, 0x1E58
cmplw r7, r6
bne _lsInBreak
lwz r7, 8(r10)
cmpwi r7, 0
ble _lsInNeutral
addi r7, r7, -1
stw r7, 8(r10)
_lsInNeutral:
li r11, -1
b _lsReadChord

_lsInFight:
li r7, 8
stw r7, 28(r10)
lhz r11, 0x40(r30)
cmpwi r11, 0x1F
beq _lsInTail
cmpwi r11, 7
beq _lsInBreak
cmplwi r11, 0x1E
ble _lsInMark
cmplwi r11, 0x41
blt _lsInBreak
cmplwi r11, 0x46
bgt _lsInBreak
_lsInMark:
li r7, 14
stw r7, 8(r10)
lis r7, _lsChord@ha
addi r7, r7, _lsChord@l
stw r11, 24(r7)
b _lsReadChord
_lsInTail:
; Only permit the natural Roundslash / Iai Spirit tail. Do not restart a
; timed-out stance or turn ordinary sheathing into a fresh attack.
lhz r7, 0x44(r30)
cmpwi r7, 0x1E
beq _lsTailGrace
cmpwi r7, 0x42
bne _lsInBreak
_lsTailGrace:
lwz r7, 8(r10)
cmpwi r7, 0
ble _lsInBreak
addi r7, r7, -1
stw r7, 8(r10)

_lsReadChord:
lhz r9, 0x19C(r30)
lhz r8, 0x1A0(r30)
lis r12, _lsChord@ha
addi r12, r12, _lsChord@l
lwz r6, 0(r12)
cmpwi r6, 0
ble _lsChordSpirit
addi r6, r6, -1
stw r6, 0(r12)
_lsChordSpirit:
lwz r6, 4(r12)
cmpwi r6, 0
ble _lsChordRead
addi r6, r6, -1
stw r6, 4(r12)
_lsChordRead:
lwz r6, 16(r12)
cmpwi r6, 0
ble _lsChordButtons
addi r6, r6, -1
stw r6, 16(r12)
_lsChordButtons:
or r7, r9, r8
andi. r5, r7, 0x80
beq _lsOtherInput
li r5, 0x40
andi. r6, r8, 0x40
bne _lsRemember
andi. r6, r8, 0x80
beq _lsCheckB
andi. r6, r7, 0x40
bne _lsRemember
andi. r6, r7, 0x20
beq _lsCheckB
lwz r6, 0(r12)
cmpwi r6, 0
ble _lsCheckB
li r5, 0x45
b _lsRemember
_lsCheckB:
li r5, 0x45
andi. r6, r8, 0x20
bne _lsRemember
li r5, 0x43
andi. r6, r8, 0x100
bne _lsRemember
andi. r6, r8, 0x80
beq _lsTryBuffer
andi. r6, r7, 0x100
beq _lsNoYGrace
lwz r6, 16(r12)
cmpwi r6, 0
ble _lsNoYGrace
lwz r6, 20(r12)
cmpwi r6, 1
bne _lsRemember
; Y won the race from neutral. Supersede only its opening frames.
cmpwi r11, -1
beq _lsRemember
cmplwi r11, 6
bgt _lsRemember
lfs f0, 0x2A0(r31)
fctiwz f0, f0
stfd f0, 8(r1)
lwz r6, 12(r1)
cmpwi r6, 4
bgt _lsRemember
mr r29, r5
b _lsInStart
_lsNoYGrace:
; If RT wins the race, record the action and meter before the stock combo.
; Never delay a standalone Spirit input.
; Native actions 09-0F are centered Fade Slash from different preceding
; attacks. 10 and 11 are the lateral variants. None has a stock Spirit link.
; A fresh trigger queues the jump until the preceding swing is finished.
li r5, 0x46
cmplwi r11, 0x09
blt _lsJumpFollowInput
cmplwi r11, 0x11
ble _lsRemember
_lsJumpFollowInput:
cmpwi r11, 0x46
bne _lsNormalSpirit
lha r6, 0x66E(r30)
cmpwi r6, 20
blt _lsTryBuffer
li r5, 0x1C
b _lsRemember
_lsNormalSpirit:
li r6, 4
stw r6, 4(r12)
lhz r6, 0x40(r30)
stw r6, 8(r12)
lha r6, 0x66E(r30)
stw r6, 12(r12)
; Fresh RT alone during the second half of Foresight can be buffered.
cmpwi r11, 0x45
bne _lsTryBuffer
lbz r6, 7(r30)
cmpwi r6, 2
bne _lsTryBuffer
lis r6, _lsRound@ha
li r5, 1
stw r5, _lsRound@l(r6)
lbz r6, 9(r30)
cmpwi r6, 0
beq _lsForget
li r6, 0
stw r6, 0(r10)
stw r6, 4(r10)
b _lsPop
_lsOtherInput:
andi. r6, r8, 0x160
cmpwi r6, 0x100
bne _lsOtherB
li r6, 4
stw r6, 16(r12)
li r6, 0
cmpwi r11, -1
bne _lsRecordY
li r6, 1
_lsRecordY:
stw r6, 20(r12)
b _lsForget
_lsOtherB:
andi. r6, r9, 0x100
bne _lsOtherBCheck
li r6, 0
stw r6, 16(r12)
_lsOtherBCheck:
andi. r6, r8, 0x160
cmpwi r6, 0x20
bne _lsOtherClear
li r6, 4
stw r6, 0(r12)
b _lsForget
_lsOtherClear:
cmpwi r6, 0
bne _lsOtherChanged
andi. r6, r9, 0x20
bne _lsTryBuffer
_lsOtherChanged:
li r6, 0
stw r6, 0(r12)
andi. r6, r8, 0x160
bne _lsForget
b _lsTryBuffer
_lsRemember:
cmpwi r5, 0x45
bne _lsCheckRepeatThrust
lwz r6, 24(r12)
cmpwi r6, 0x45
beq _lsPop
_lsCheckRepeatThrust:
cmpwi r5, 0x43
bne _lsRequireRecent
cmpwi r11, 0x43
beq _lsPop
cmpwi r11, 0x44
beq _lsPop
b _lsQueue
_lsRequireRecent:
lwz r6, 8(r10)
cmpwi r6, 0
ble _lsForget
cmpwi r11, 0x1F
bne _lsQueue
cmpwi r5, 0x40
bne _lsForget
_lsQueue:
stw r5, 0(r10)
lwz r6, 4(r12)
li r7, 0
stw r7, 0(r12)
stw r7, 4(r12)
stw r7, 16(r12)
cmpwi r6, 0
ble _lsQueueNormal
lwz r6, 8(r12)
cmpw r6, r11
beq _lsQueueNormal
lhz r7, 0x44(r30)
cmpw r6, r7
bne _lsQueueNormal
; Only the just-started stock Spirit cut may be superseded. A real
; committed attack and the last two cuts of Spirit III still finish.
cmplwi r11, 0x12
blt _lsQueueNormal
cmplwi r11, 0x1E
bgt _lsQueueNormal
cmpwi r11, 0x18
beq _lsQueueNormal
cmpwi r11, 0x1B
beq _lsQueueNormal
lwz r6, 12(r12)
cmplwi r6, 100
bgt _lsQueueNormal
lha r7, 0x66E(r30)
cmpw r6, r7
ble _lsChordStart
sth r6, 0x66E(r30)
_lsChordStart:
mr r29, r5
b _lsInStart
_lsQueueNormal:
stw r11, 28(r12)
li r6, 18
cmpwi r5, 0x46
beq _lsComboBuffer
cmpwi r5, 0x1C
bne _lsQueueTimer
_lsComboBuffer:
li r6, 128
_lsQueueTimer:
stw r6, 4(r10)
li r6, 0
lis r7, _lsRound@ha
stw r6, _lsRound@l(r7)
_lsTryBuffer:
lwz r29, 0(r10)
cmpwi r29, 0
beq _lsInLeave
; The two new combo requests belong specifically to Fade or Jump.
; A monster interrupt or a different attack must discard the request.
cmpwi r29, 0x46
bne _lsCheckJumpFollow
cmplwi r11, 0x09
blt _lsForget
cmplwi r11, 0x11
bgt _lsForget
b _lsLiveBuffer
_lsCheckJumpFollow:
cmpwi r29, 0x1C
bne _lsCheckQueuedSource
cmpwi r11, 0x46
bne _lsForget
lha r6, 0x66E(r30)
cmpwi r6, 20
blt _lsForget
b _lsLiveBuffer
_lsCheckQueuedSource:
lwz r6, 28(r12)
cmpw r6, r11
beq _lsLiveBuffer
; An ordinary attack may finish into neutral before the final poll.
cmpwi r11, -1
bne _lsForget
lwz r7, 24(r12)
cmpw r6, r7
bne _lsForget
_lsLiveBuffer:
lwz r6, 4(r10)
addi r6, r6, -1
stw r6, 4(r10)
cmpwi r6, 0
ble _lsForget
cmpwi r11, -1
beq _lsInStart
cmpwi r11, 0x1F
beq _lsInStart
cmplwi r11, 0x1E
bgt _lsCustomGate
lis r7, _lsGates@ha
addi r7, r7, _lsGates@l
b _lsGate
_lsCustomGate:
; Never interrupt a connecting thrust before the game dispatches the leap.
cmpwi r11, 0x43
bne _lsGateHelm
lbz r7, 9(r30)
cmpwi r7, 0
beq _lsGateAdded
lha r7, 0x670(r30)
cmpwi r7, 0
bgt _lsPop
b _lsGateAdded
_lsGateHelm:
cmpwi r11, 0x44
bne _lsGateAdded
lbz r7, 9(r30)
cmpwi r7, 0
beq _lsGateAdded
lbz r7, 8(r30)
cmpwi r7, 6
blt _lsPop
_lsGateAdded:
addi r11, r11, -0x41
lis r7, _lsAddedGates@ha
addi r7, r7, _lsAddedGates@l
_lsGate:
slwi r11, r11, 1
add r7, r7, r11
lbz r6, 0(r7)
lbz r5, 7(r30)
cmpw r5, r6
blt _lsPop
lbz r6, 1(r7)
; A Spirit follow-up must wait until the Fade Slash retreat has advanced.
; Centered Fade commits a little later than the two lateral variants.
; Other cancels continue to use their own existing timings.
cmpwi r29, 0x46
bne _lsCheckJumpFinish
li r6, 60
lhz r5, 0x40(r30)
cmplwi r5, 0x0F
bgt _lsGateFrame
li r6, 64
b _lsGateFrame
_lsCheckJumpFinish:
cmpwi r29, 0x1C
bne _lsGateFrame
; Let the jumping cut finish and the blade settle before Spirit III.
li r6, 48
_lsGateFrame:
lfs f0, 0x2A0(r31)
fctiwz f0, f0
stfd f0, 8(r1)
lwz r5, 12(r1)
cmpw r5, r6
blt _lsPop
_lsInStart:
li r11, 0
lis r9, _lsChord@ha
addi r9, r9, _lsChord@l
stw r11, 0(r9)
stw r11, 4(r9)
stw r11, 16(r9)
stw r29, 24(r9)
stw r11, 0(r10)
stw r11, 4(r10)
stw r11, 12(r10)
stb r11, 0x9D5(r30)
lis r9, _lsRootQ@ha
stw r11, _lsRootQ@l(r9)
cmpwi r29, 0x46
bne _lsInFlags
; Capture the outgoing Fade before the transition changes its animation.
bl _lsGrabJumpPose
_lsInFlags:
mr r3, r31
li r4, 4
mr r5, r29
li r6, 0
cmpwi r29, 0x1C
bne _lsInThrustFlag
ori r6, r6, 0x8000
b _lsInGo
_lsInThrustFlag:
cmpwi r29, 0x43
bne _lsInGo
li r6, 0x1000
_lsInGo:
bl 0x02895564
mr r3, r31
lis r4, _lsEmpty@ha
addi r4, r4, _lsEmpty@l
li r5, 0
bl 0x028B2C4C
b _lsPop
_lsInReset:
li r6, 0
stw r6, 28(r10)
_lsInBreak:
li r6, 0
stw r6, 8(r10)
lis r7, _lsChord@ha
addi r7, r7, _lsChord@l
stw r6, 0(r7)
stw r6, 4(r7)
stw r6, 16(r7)
stw r6, 24(r7)
_lsForget:
li r6, 0
stw r6, 0(r10)
stw r6, 4(r10)
b _lsInLeave

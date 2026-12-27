[MH3U_Long_Sword_World_US_v32]
moduleMatches = 0x9D2F15E5
.origin = codecave

; Long Sword: Special Sheathe, Iai Slash, Iai Spirit Slash, Spirit Thrust, Helm Breaker.
; New action numbers in the weapon group (4): 40 sheathe, 41 iai, 42 iai spirit,
; 43 thrust, 44 helm breaker. Stock Long Sword actions stop at 3C.
; Motions, sounds and effects are the ones Monster Hunter 3 Ultimate already has.
; Only the local hunter, on land, holding a Long Sword is affected.

; Session-only Long Sword style. World is default.
_lsStyle:
.uint 1
.uint 0
; Separate pad hook immediately after the Great Sword mod's pad hook.
; Preserve the live vtable pointer in r12.
_lsStylePad:
lis r9, _lsStyle@ha
addi r9, r9, _lsStyle@l
lwz r10, 0x2D0(r30)
li r11, 0
andis. r7, r10, 4
beq _lsStylePadStore
andi. r7, r10, 0x300
cmpwi r7, 0
beq _lsStylePadStore
cmpwi r7, 0x300
beq _lsStylePadStore
lwz r11, 4(r9)
cmpwi r11, 3
beq _lsStylePadExit
li r11, 1
cmpwi r7, 0x200
beq _lsStylePadStore
li r11, 2
_lsStylePadStore:
stw r11, 4(r9)
_lsStylePadExit:
lwz r0, 0x4C(r12)
b 0x02BCBD0C

; Town update after the Great Sword town hook. Town equipment category 14
; maps to combat weapon class 7 (the native category minus seven).
_lsStyleTown:
lis r9, _lsStyle@ha
addi r9, r9, _lsStyle@l
lwz r10, 4(r9)
addi r11, r10, -1
cmplwi r11, 1
bgt _lsStyleTownExit
li r11, 3
stw r11, 4(r9)
lis r12, 0x1031
lwz r12, 0x5F50(r12)
cmpwi r12, 0
beq _lsStyleTownExit
lbz r11, 0x3B(r12)
cmpwi r11, 0
beq _lsStyleTownExit
lbz r11, 0x60(r12)
cmpwi r11, 14
bne _lsStyleTownExit
stw r10, 0(r9)
; Clear the prior owner, queued inputs, gauge regeneration and hit state.
lis r11, _lsHunter@ha
addi r11, r11, _lsHunter@l
li r12, 0
stw r12, 0(r11)
stw r12, 4(r11)
stw r12, 8(r11)
stw r12, 12(r11)
stw r12, 16(r11)
stw r12, 20(r11)
stw r12, 24(r11)
stw r12, 28(r11)
stw r12, 32(r11)
stw r12, 36(r11)
stw r12, 40(r11)
stw r12, 44(r11)
stw r12, 48(r11)
stw r12, 52(r11)
stw r12, 56(r11)
stw r12, 60(r11)
stw r12, 64(r11)
stw r12, 68(r11)
stw r12, 72(r11)
stw r12, 76(r11)
stw r12, 80(r11)
stw r12, 84(r11)
stw r12, 88(r11)
stw r12, 92(r11)
lis r11, _lsV@ha
addi r11, r11, _lsV@l
stw r12, 0(r11)
stw r12, 4(r11)
stw r12, 8(r11)
stw r12, 12(r11)
stw r12, 16(r11)
stw r12, 20(r11)
; Match the two confirmation sounds in the Great Sword selector.
li r4, 5
cmpwi r10, 1
beq _lsStyleSound
li r4, 2
_lsStyleSound:
mflr r0
stwu r1, -0x40(r1)
stw r0, 0x44(r1)
addi r3, r1, 0x18
bl 0x020BFC74
lwz r0, 0x44(r1)
mtlr r0
addi r1, r1, 0x40
_lsStyleTownExit:
lis r3, 0x1031
lwz r3, 0x4890(r3)
b 0x0214D100

0x02BCBD08 = b _lsStylePad
0x0214D0FC = b _lsStyleTown

_lsHunter:
.uint 0
_lsRootQ:
.uint 0
_lsLift:
.float 0.0
_lsPos:
.float 0.0
.float 0.0
.float 0.0
_lsBuf:
.uint 0
_lsBufT:
.uint 0
; Above zero during an attack and just after it: Special Sheathe is allowed.
_lsRecent:
.uint 0
; Set when an attack was countered before the slash itself had begun.
_lsParry:
.uint 0
_lsLevel:
.uint 0
_lsRegen:
.uint 0
_lsRegenT:
.uint 0
; Above zero while a Long Sword is out: ZR counts as R.
_lsZr:
.uint 0

; The monster last hit, and where the thrust or the Helm Breaker hit it.
_lsTarget:
.uint 0
_lsRel:
.float 0.0
.float 0.0
.float 0.0
_lsCut:
.float 0.0
.float 0.0
.float 0.0
_lsNext:
.float 0.0
_lsSpeed:
.float 0.0
; Wide blade reach for the Helm Breaker: joint 8, radius 110, from 60 to 260.
_lsReachP:
.uint 0
_lsReach:
.uint 0x00080008
.uint 0x00010000
.float 0.0
.float 110.0
.float 0.0
.float 0.0
.float 60.0
.float 0.0
.float 0.0
.float 260.0
.uint 0xFFFF0000
; Where each after-slice opens, around the point that was hit.
_lsSpots:
.float 0.0
.float 0.0
.float 0.0
.float 45.0
.float 30.0
.float -20.0
.float -40.0
.float 50.0
.float 25.0
.float 25.0
.float -25.0
.float 45.0
.float -55.0
.float 15.0
.float -35.0
.float 50.0
.float 60.0
.float 30.0
.float -20.0
.float -35.0
.float -50.0
.float 0.0
.float 40.0
.float 0.0
; Turn by the stick, turn by the lock-on, speeds, stop distance squared, turn
; from and to, first slice, slice gap, follow-ups, sheathe speeds, back step;
; cost of a missed counter, run pace, run speed far and near, near and far distance
; squared, last frame of the shortest and of the longest run;
; end of the counter and of the protection, two frames less for the press itself.
_lsH:
.float 480.0
.float 224.0
.float 2.0
.float 3.2
.float 22500.0
.float 2.0
.float 48.0
.float 64.0
.float 3.0
.float 88.0
.float 1.6
.float 0.6
.float -1.5
.float 92.0
.float 62.0
.float 1.6
.float 7.3
.float 2.5
.float 78400.0
.float 2250000.0
.float 34.0
.float 43.0
.float 18.0
.float 20.0

; Hip stance: root joint rotation address, sword held at the hip, weights of the
; pose, of the scabbard and of the push into it, and how far out the sword still is.
_lsV:
.uint 0
.uint 0
.float 0.0
.float 0.0
.float 0.0
.float 0.0
_lsK:
.float 92.0
.float 0.05
.float 0.0625
.float 112.0
.float 0.34
.float 0.1
.float 0.125
.float 0.0833333
.float 96.0
.float -18.0
.float 40.0
.float 0.9
.float 0.0
.float 1.0
.float 3.0
.float 1.5
.float 0.5
.float 1.2
; Sword and scabbard at the left hip, from the chest joint: position, rotation in
; degrees, direction of the blade.
_lsHipAt:
.float 22.9037121
.float 0.7203586
.float 18.1030165
.float 180.9027801
.float -41.6497792
.float -87.2584725
.float 0.0475208
.float -0.6629790
.float -0.7471282
; Where the hips are held, both feet flat on the ground, and a small rise halfway in.
_lsHipRoot:
.float -2.3305862
.float 60.6280212
.float -11.7912691
.float 30.7000000
; Joint rotations of the stance, joints 1 to 19.
_lsQB:
.float 0.1334763
.float -0.0863699
.float 0.0116777
.float 0.9872122
.float 0.1093167
.float -0.0866294
.float 0.0095640
.float 0.9901786
.float -0.0730124
.float 0.0782484
.float 0.0057462
.float 0.9942401
.float -0.1334763
.float 0.0863699
.float 0.0116777
.float 0.9872122
.float -0.0135348
.float 0.1013478
.float 0.0661644
.float 0.9925561
.float 0.5185513
.float -0.0887033
.float -0.4736057
.float 0.7063525
.float -0.0011331
.float -0.8445619
.float -0.0003885
.float 0.5354565
.float -0.1197955
.float 0.3235648
.float 0.5765908
.float 0.7406064
.float -0.1551936
.float 0.1630025
.float -0.1447070
.float 0.9635378
.float 0.2051019
.float 0.7071293
.float 0.2108716
.float 0.6429888
.float -0.0247150
.float 0.6081097
.float -0.0180353
.float 0.7932632
.float 0.6347720
.float 0.1206335
.float -0.0352667
.float 0.7624095
.float -0.0005841
.float -0.4304590
.float -0.1950596
.float 0.8812811
.float -0.3092457
.float -0.0645917
.float 0.6336228
.float 0.7061991
.float 0.6676337
.float -0.0900199
.float -0.0406103
.float 0.7379108
.float -0.1332842
.float 0.0589200
.float -0.4254877
.float 0.8931539
.float -0.3302685
.float -0.0894483
.float -0.2599000
.float 0.9029805
.float 0.7808761
.float -0.0057581
.float 0.0418433
.float 0.6232564
.float -0.2690019
.float -0.0269676
.float 0.3070455
.float 0.9124877
; The sword arm, joints 9 to 12, with the tip just inside the scabbard.
_lsQA:
.float -0.1336549
.float 0.3059531
.float -0.1739179
.float 0.9264349
.float -0.0673441
.float 0.5947518
.float 0.0915385
.float 0.7958365
.float -0.0347829
.float 0.1679428
.float 0.0033073
.float 0.9851774
.float 0.4284408
.float 0.5638644
.float 0.0404738
.float 0.7048811
_lsQOut:
.float 0.0
.float 0.0
.float 0.0
.float 0.0

; An empty follow-up table: no stock combo may leave the move.
_lsEmpty:
.uint 0xFF000000
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0

; Hits, in the stock 32 byte layout: delay and duration, power, ..., gauge gain.
_lsHits:
; 0 iai, first cut
.uint 0x00000008
.uint 0x000C0100
.uint 0x00000028
.uint 0x00020000
.uint 0x00000000
.uint 0x00000100
.uint 0x00020602
.uint 0x08000000
; 1 iai, second cut
.uint 0x00000008
.uint 0x00100100
.uint 0x00000028
.uint 0x00020000
.uint 0x00000000
.uint 0x00000100
.uint 0x00020602
.uint 0x08000000
; 2 iai spirit, main cut
.uint 0x00000006
.uint 0x001A0100
.uint 0x00000028
.uint 0x00020000
.uint 0x00000000
.uint 0x00000100
.uint 0x00000602
.uint 0x00000000
; 3 iai spirit, after cuts
.uint 0x00000005
.uint 0x000C0100
.uint 0x00000028
.uint 0x00020000
.uint 0x00000000
.uint 0x00000100
.uint 0x00020602
.uint 0x00000000
; 4 spirit thrust
.uint 0x00000008
.uint 0x00120100
.uint 0x00000028
.uint 0x00020000
.uint 0x00000000
.uint 0x00002600
.uint 0x00020602
.uint 0x00000000
; 5 helm breaker, falling cuts
.uint 0x00000003
.uint 0x00060100
.uint 0x00000028
.uint 0x00020000
.uint 0x00000000
.uint 0x00000100
.uint 0x00020602
.uint 0x00000000
; 6 helm breaker, landing cut
.uint 0x00000008
.uint 0x00120100
.uint 0x00000028
.uint 0x00020000
.uint 0x00000000
.uint 0x00000100
.uint 0x00000402
.uint 0x00000000
; 7 helm breaker, after-slices
.uint 0x00000002
.uint 0x00040100
.uint 0x00000028
.uint 0x00020000
.uint 0x00000000
.uint 0x00000100
.uint 0x00020602
.uint 0x00000000

; Damage by the gauge level that was spent: none, white, yellow, red.
_lsScale:
.float 0.7
.float 1.0
.float 1.25
.float 1.5
_lsPower:
.float $damage

_lsC:
.float 0.0
.float 1.0
.float 0.65
.float 160.0
.float 60.0
_lsF:
.float 14.0
.float 34.0
.float 80.0
.float 26.0
.float 33.0
.float 40.0
.float 128.0
.float 24.0
.float 132.0
.float 44.0
.float 48.0
.float 52.0
.float 56.0
.float 62.0
.float 68.0
.float 74.0
.float 6.0
.float 30.0
.float 7.0
.float 8.0
.float 4.0
.float 50.0
.float 1.5
.float 1.3
.float 300.0
.float 0.0384615385
.float 90.0
.float 104.0

; ---------------------------------------------------------------- input
; Runs at the start of the game's own follow-up check, once per frame.
; Hold ZR or R, then X: Spirit Thrust. Hold ZR or R, then B: Special Sheathe.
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
; ZR as the spirit button, with the sword drawn or during any weapon move.
lbz r11, 0x58(r30)
cmpwi r11, 1
beq _lsInZr
lbz r11, 0x3E(r30)
cmpwi r11, 4
bne _lsInLand
_lsInZr:
li r11, 8
lis r10, _lsZr@ha
stw r11, _lsZr@l(r10)
_lsInLand:
lbz r11, 0x3D(r30)
cmpwi r11, 3
beq _lsInLeave
lis r10, _lsBuf@ha
addi r10, r10, _lsBuf@l
lhz r9, 0x19C(r30)
lhz r8, 0x1A0(r30)
lbz r11, 0x3E(r30)
cmpwi r11, 4
beq _lsInFight
cmpwi r11, 1
bne _lsInForget
lwz r7, 8(r10)
cmpwi r7, 0
ble _lsInRead
addi r7, r7, -1
stw r7, 8(r10)
b _lsInRead
_lsInFight:
li r7, 45
stw r7, 8(r10)
; Presses that belong to the new moves themselves are not kept for later.
lhz r7, 0x40(r30)
cmpwi r7, 0x40
beq _lsInForget
cmpwi r7, 0x43
beq _lsInOwn
cmpwi r7, 0x44
bne _lsInRead
_lsInOwn:
lwz r6, 0(r10)
cmpwi r6, 0x43
bne _lsInRead
li r6, 0
stw r6, 0(r10)

; A move asked for early is kept until the attack allows it, or for 90 frames.
_lsInRead:
or r7, r9, r8
andi. r6, r7, 0x80
beq _lsInAlone
li r5, 0x43
andi. r6, r8, 0x100
bne _lsInKeep
li r5, 0x40
andi. r6, r8, 0x40
bne _lsInKeep
; The dodge button first and the spirit button second also counts.
andi. r6, r8, 0x80
beq _lsInHeld
andi. r6, r7, 0x40
bne _lsInKeep
_lsInHeld:
lwz r5, 0(r10)
cmpwi r5, 0
beq _lsInLeave
andi. r6, r7, 0x140
beq _lsInAge
_lsInKeep:
stw r5, 0(r10)
li r6, 90
stw r6, 4(r10)
b _lsInAge
_lsInAlone:
; Any other attack or a dodge is a change of mind.
andi. r6, r8, 0x160
bne _lsInForget
_lsInAge:
lwz r29, 0(r10)
cmpwi r29, 0
beq _lsInLeave
lwz r6, 4(r10)
addi r6, r6, -1
stw r6, 4(r10)
cmpwi r6, 0
bgt _lsInWhere
_lsInForget:
li r6, 0
stw r6, 0(r10)
b _lsInLeave

_lsInWhere:
lbz r11, 0x58(r30)
cmpwi r11, 1
bne _lsInLeave
lbz r11, 0x3E(r30)
cmpwi r11, 1
bne _lsInAttack
; Standing or walking with the sword drawn, under the stock neutral table only.
; Special Sheathe still works for a moment after an attack has ended.
cmpwi r29, 0x43
beq _lsInNeutral
lwz r9, 8(r10)
cmpwi r9, 0
ble _lsInLeave
_lsInNeutral:
lwz r9, 0x5AC(r30)
lis r11, 0x102C
addi r11, r11, 0x1E58
cmplw r9, r11
bne _lsInLeave
b _lsInStart

_lsInAttack:
cmpwi r11, 4
bne _lsInLeave
lhz r11, 0x40(r30)
cmpwi r11, 7
beq _lsInLeave
cmplwi r11, 0x1F
blt _lsInMoves
cmplwi r11, 0x41
blt _lsInLeave
cmplwi r11, 0x44
bgt _lsInLeave
_lsInMoves:
lfs f0, 0x2A0(r31)
fctiwz f0, f0
stfd f0, 8(r1)
lwz r8, 12(r1)
; The spirit button alone has begun a spirit slash that has not hit yet:
; take it back and return its cost.
li r7, 0
cmplwi r11, 0x12
blt _lsInWindow
cmplwi r11, 0x1E
bgt _lsInWindow
cmpwi r11, 0x18
beq _lsInWindow
cmpwi r11, 0x1B
beq _lsInWindow
cmplwi r11, 0x18
blt _lsInFirst
li r7, 15
li r6, 30
cmplwi r11, 0x1C
blt _lsInRefund
li r7, 20
li r6, 16
cmplwi r11, 0x1E
blt _lsInRefund
li r7, 25
li r6, 24
b _lsInRefund
_lsInFirst:
li r6, 40
andi. r5, r11, 1
bne _lsInRefund
li r7, 15
_lsInRefund:
cmpw r8, r6
bge _lsInWindow
lha r6, 0x66E(r30)
add r6, r6, r7
cmpwi r6, 100
ble _lsInRefundOk
li r6, 100
_lsInRefundOk:
sth r6, 0x66E(r30)
b _lsInStart

; Otherwise wait until the cut is over: right after it for the slow attacks,
; or the first frame at which the move allows any follow-up.
_lsInWindow:
lwz r9, 0x5AC(r30)
cmpwi r9, 0
beq _lsInLeave
li r7, 68
cmplwi r11, 1
ble _lsInEarly
li r7, 62
cmpwi r11, 2
beq _lsInEarly
li r7, 34
cmpwi r11, 4
beq _lsInEarly
li r7, 46
cmpwi r11, 9
beq _lsInEarly
cmpwi r11, 0x41
beq _lsInEarly
li r7, 0x7FFF
_lsInEarly:
li r6, 0
_lsInScan:
lbz r5, 0(r9)
cmpwi r5, 0xFF
beq _lsInScanned
lha r5, 0x18(r9)
cmpw r5, r7
bge _lsInNext
mr r7, r5
_lsInNext:
addi r9, r9, 32
addi r6, r6, 1
cmpwi r6, 32
blt _lsInScan
_lsInScanned:
cmpw r8, r7
blt _lsInLeave

_lsInStart:
lis r10, _lsBuf@ha
li r11, 0
stw r11, _lsBuf@l(r10)
stb r11, 0x9D5(r30)
mr r3, r31
li r4, 4
mr r5, r29
li r6, 0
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

_lsInLeave:
mr r3, r31
lwz r0, 0x34(r1)
lwz r31, 0x2C(r1)
lwz r30, 0x28(r1)
lwz r29, 0x24(r1)
addi r1, r1, 0x30
mtlr r0
_lsInStock:
mr r11, r1
b 0x0289D174

; Drop the 30 byte frame and return to the game.
_lsPop:
lwz r0, 0x34(r1)
lwz r31, 0x2C(r1)
lwz r30, 0x28(r1)
lwz r29, 0x24(r1)
addi r1, r1, 0x30
mtlr r0
blr

; ---------------------------------------------------------------- helpers
; r31 hunter, r30 state, frame as in _lsAction. LR is kept in 0x10(r1) or 0x14(r1).

; f1 = frame number. CR0 not equal on the frame the motion passes it.
_lsAt:
mflr r0
stw r0, 0x10(r1)
mr r3, r31
li r4, 0
lis r9, _lsC@ha
lfs f2, _lsC@l(r9)
bl 0x0285DE94
lwz r0, 0x10(r1)
mtlr r0
cmpwi r3, 0
blr

; r4 = entry in _lsHits.
_lsArm:
mflr r0
stw r0, 0x14(r1)
mr r3, r31
mr r6, r4
addi r4, r30, 0x9D0
lis r5, _lsHits@ha
addi r5, r5, _lsHits@l
lis r7, 0x102C
addi r7, r7, -0x560
cmplwi r6, 5
blt _lsArmGo
lis r9, _lsReach@ha
addi r9, r9, _lsReach@l
lis r7, _lsReachP@ha
addi r7, r7, _lsReachP@l
stw r9, 0(r7)
_lsArmGo:
li r8, 7
bl 0x028617D4
lis r9, _lsPower@ha
lfs f1, _lsPower@l(r9)
lfs f0, 0xA14(r30)
fmuls f0, f0, f1
stfs f0, 0xA14(r30)
lwz r0, 0x14(r1)
mtlr r0
blr

; Scale the hit just armed by the gauge level that was spent.
_lsByLevel:
lis r9, _lsLevel@ha
lwz r9, _lsLevel@l(r9)
slwi r9, r9, 2
lis r8, _lsScale@ha
addi r8, r8, _lsScale@l
lfsx f1, r8, r9
lfs f0, 0xA14(r30)
fmuls f0, f0, f1
stfs f0, 0xA14(r30)
blr

; Remember the current gauge level.
_lsSaveLevel:
lha r9, 0x670(r30)
cmpwi r9, 0
bge _lsSaveLow
li r9, 0
_lsSaveLow:
cmpwi r9, 3
ble _lsSaveHigh
li r9, 3
_lsSaveHigh:
lis r8, _lsLevel@ha
stw r9, _lsLevel@l(r8)
blr

; Walk forward along the facing direction. f1 units per frame, frames f2 to f3.
_lsMove:
lfs f4, 0x2A0(r31)
lfs f5, 0x29C(r31)
fcmpu cr0, f4, f2
blt _lsRet
fcmpu cr0, f4, f3
bge _lsRet
fsubs f5, f5, f4
lis r9, _lsC@ha
lfs f0, _lsC@l(r9)
fcmpu cr0, f5, f0
ble _lsRet
lis r9, _lsF@ha
addi r9, r9, _lsF@l
lfs f0, 64(r9)
fcmpu cr0, f5, f0
bgt _lsRet
fmuls f1, f1, f5
lfs f2, 0x90(r31)
lfs f3, 0x98(r31)
lfs f4, 0xE0(r30)
lfs f5, 0xE8(r30)
fmadds f4, f2, f1, f4
fmadds f5, f3, f1, f5
stfs f4, 0xE0(r30)
stfs f5, 0xE8(r30)
_lsRet:
blr

; Common first frame. r4 motion, r5 blend, r6 first frame, r7 follow-up table.
_lsBegin:
mflr r0
stw r0, 0x14(r1)
stw r4, 8(r1)
stw r5, 0xC(r1)
stw r6, 0x18(r1)
stw r7, 0x1C(r1)
li r9, 1
stb r9, 7(r30)
stb r9, 0x58(r30)
li r9, 0
stb r9, 8(r30)
stb r9, 9(r30)
stb r9, 0x9D5(r30)
mr r3, r31
li r4, 0
li r5, 1
li r6, 0
bl 0x028A3B90
mr r3, r31
lwz r4, 8(r1)
lwz r5, 0xC(r1)
lwz r6, 0x18(r1)
bl 0x02865354
mr r3, r31
bl 0x028A3A98
mr r3, r31
li r4, 0x3C
bl 0x028A5F98
mr r3, r31
lwz r4, 0x1C(r1)
li r5, 0
bl 0x028B2C4C
lwz r0, 0x14(r1)
mtlr r0
blr

; The stock spirit slash glow.
_lsGlow:
mflr r0
stw r0, 0x14(r1)
lis r9, _lsC@ha
addi r9, r9, _lsC@l
lfs f1, 4(r9)
lis r9, 0x102D
lwz r3, -0x1804(r9)
mr r4, r31
li r5, 0xB
bl 0x020D5924
lwz r0, 0x14(r1)
mtlr r0
blr

; Turn in the air: with the stick, or else slowly towards the monster that was hit.
; Also picks the forward speed: none when already above the monster.
_lsSteer:
mflr r0
stw r0, 0x14(r1)
lis r9, _lsH@ha
addi r9, r9, _lsH@l
lis r10, _lsSpeed@ha
lfs f0, 8(r9)
stfs f0, _lsSpeed@l(r10)
lfs f0, 0x2A0(r31)
lfs f1, 20(r9)
fcmpu cr0, f0, f1
blt _lsStDone
lfs f1, 24(r9)
fcmpu cr0, f0, f1
bge _lsStDone
mr r3, r31
li r4, 0
li r5, 0
bl 0x02869BB8
cmpwi r3, 0
beq _lsStAim
mr r3, r31
bl 0x0286C5F8
lwz r3, 0x180(r30)
li r9, 0
b _lsStTurn
_lsStAim:
lis r8, _lsTarget@ha
lwz r8, _lsTarget@l(r8)
cmpwi r8, 0
beq _lsStDone
; Still loaded, by the same test the game uses.
lwz r9, 0xC(r8)
rlwinm r9, r9, 3, 29, 31
cmpwi r9, 1
beq _lsStSee
cmpwi r9, 2
bne _lsStDone
_lsStSee:
lfs f1, 0x40(r31)
lfs f2, 0x48(r31)
lfs f3, 0x40(r8)
lfs f4, 0x48(r8)
fsubs f0, f3, f1
fmuls f0, f0, f0
fsubs f5, f4, f2
fmadds f0, f5, f5, f0
lis r9, _lsH@ha
addi r9, r9, _lsH@l
lis r10, _lsSpeed@ha
lfs f5, 76(r9)
fcmpu cr0, f0, f5
bge _lsStDone
lfs f5, 16(r9)
fcmpu cr0, f0, f5
bge _lsStFar
lis r9, _lsC@ha
lfs f0, _lsC@l(r9)
stfs f0, _lsSpeed@l(r10)
b _lsStDone
_lsStFar:
lfs f0, 12(r9)
stfs f0, _lsSpeed@l(r10)
bl 0x0205D04C
li r9, 4
_lsStTurn:
lis r8, _lsH@ha
addi r8, r8, _lsH@l
lfsx f1, r8, r9
lfs f0, 0x1C(r31)
fmuls f1, f1, f0
fctiwz f1, f1
stfd f1, 8(r1)
lwz r8, 12(r1)
lwz r9, 0x120(r30)
subf r10, r9, r3
sth r10, 8(r1)
lha r10, 8(r1)
cmpw r10, r8
ble _lsStLow
mr r10, r8
_lsStLow:
neg r7, r8
cmpw r10, r7
bge _lsStSet
mr r10, r7
_lsStSet:
add r9, r9, r10
andi. r9, r9, 0xFFFF
stw r9, 0x120(r30)
stw r9, 0x180(r30)
_lsStDone:
lwz r0, 0x14(r1)
mtlr r0
blr

; r3 = 1 when the monster hit last is close by.
_lsNear:
li r3, 0
lis r8, _lsTarget@ha
lwz r8, _lsTarget@l(r8)
cmpwi r8, 0
beq _lsRet
lwz r9, 0xC(r8)
rlwinm r9, r9, 3, 29, 31
cmpwi r9, 1
beq _lsNrSee
cmpwi r9, 2
bne _lsRet
_lsNrSee:
lfs f1, 0x40(r31)
lfs f2, 0x48(r31)
lfs f3, 0x40(r8)
lfs f4, 0x48(r8)
fsubs f0, f3, f1
fmuls f0, f0, f0
fsubs f5, f4, f2
fmadds f0, f5, f5, f0
lis r9, _lsH@ha
addi r9, r9, _lsH@l
lfs f5, 72(r9)
fcmpu cr0, f0, f5
bge _lsRet
li r3, 1
blr

; One after-slice on the monster, wherever it has moved to. r7 = slice number.
_lsSlice:
mflr r0
stw r0, 0x14(r1)
lis r8, _lsTarget@ha
lwz r8, _lsTarget@l(r8)
cmpwi r8, 0
beq _lsSlDone
lwz r9, 0xC(r8)
rlwinm r9, r9, 3, 29, 31
cmpwi r9, 1
beq _lsSlSee
cmpwi r9, 2
bne _lsSlDone
_lsSlSee:
slwi r9, r7, 3
slwi r10, r7, 2
add r9, r9, r10
lis r10, _lsSpots@ha
addi r10, r10, _lsSpots@l
add r10, r10, r9
lis r11, _lsRel@ha
addi r11, r11, _lsRel@l
lfs f0, 0x40(r8)
lfs f1, 0(r11)
fadds f0, f0, f1
lfs f1, 0(r10)
fadds f0, f0, f1
stfs f0, 12(r11)
lfs f0, 0x44(r8)
lfs f1, 4(r11)
fadds f0, f0, f1
lfs f1, 4(r10)
fadds f0, f0, f1
stfs f0, 16(r11)
lfs f0, 0x48(r8)
lfs f1, 8(r11)
fadds f0, f0, f1
lfs f1, 8(r10)
fadds f0, f0, f1
stfs f0, 20(r11)
; The game's own Long Sword cut mark, at its strong size.
li r9, 3
stb r9, 0x9DE(r30)
mr r3, r8
mr r4, r31
addi r5, r30, 0x9D0
addi r6, r11, 12
bl 0x020BD784
; The last one also bursts.
lbz r9, 8(r30)
cmpwi r9, 8
bne _lsSlDone
lis r3, _lsCut@ha
addi r3, r3, _lsCut@l
li r4, 2
bl 0x020C0880
_lsSlDone:
lwz r0, 0x14(r1)
mtlr r0
blr

; Motion speed: f1 times the normal speed.
_lsPace:
lfs f0, 0x608(r30)
fmuls f0, f0, f1
stfs f0, 0x2AC(r31)
blr

; Controller rumble used by the third spirit slash.
_lsRumble:
mflr r0
stw r0, 0x14(r1)
mr r3, r31
li r4, 4
lis r9, _lsF@ha
addi r9, r9, _lsF@l
lfs f1, 76(r9)
bl 0x028A6078
lwz r0, 0x14(r1)
mtlr r0
blr

; ---------------------------------------------------------------- actions
; Replaces the dispatcher's "unknown action" exit. r3 hunter, r11 action, r12 state.
_lsAction:
lis r9, _lsStyle@ha
lwz r9, _lsStyle@l(r9)
cmpwi r9, 1
bne _lsUnknown
cmplwi r11, 0x40
blt _lsUnknown
cmplwi r11, 0x44
bgt _lsUnknown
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
beq _lsIdle
lis r9, _lsHunter@ha
stw r31, _lsHunter@l(r9)
lis r29, _lsF@ha
addi r29, r29, _lsF@l
lbz r10, 7(r30)
lhz r11, 0x40(r30)
cmpwi r11, 0x40
beq _lsSheathe
cmpwi r11, 0x41
beq _lsIai
cmpwi r11, 0x42
beq _lsSpirit
cmpwi r11, 0x43
beq _lsThrust
b _lsHelm

_lsUnknown:
li r4, 0
b 0x028E3554

_lsIdle:
mr r3, r31
li r4, 0
li r5, 4
li r6, 0
bl 0x028B3988
_lsDone:
b _lsPop

; ---- Special Sheathe: the end of the Spirit Roundslash, held at the scabbard.
_lsSheathe:
cmpwi r10, 0
bne _lsShInput
li r4, 0x467
li r5, 6
li r6, 80
lis r7, _lsEmpty@ha
addi r7, r7, _lsEmpty@l
bl _lsBegin
lis r9, _lsParry@ha
li r8, 0
stw r8, _lsParry@l(r9)
; A quick whirl of the blade first.
lis r9, _lsH@ha
addi r9, r9, _lsH@l
lfs f1, 40(r9)
bl _lsPace
b _lsDone
_lsShInput:
; Presses count from frame 90, so the ones that opened the stance do not.
lfs f0, 0x2A0(r31)
lfs f1, 104(r29)
fcmpu cr0, f0, f1
blt _lsShNoSpirit
lhz r8, 0x1A0(r30)
andi. r9, r8, 0x120
beq _lsShNoSlash
li r9, 1
stb r9, 9(r30)
_lsShNoSlash:
andi. r9, r8, 0x80
beq _lsShNoSpirit
li r9, 2
stb r9, 9(r30)
_lsShNoSpirit:
cmpwi r10, 1
bne _lsShHold
mr r3, r31
bl 0x028654E8
cmpwi r3, 0
bne _lsShFinish
; A short slide back, then the blade glides slowly into the scabbard.
lis r9, _lsH@ha
addi r9, r9, _lsH@l
lfs f1, 48(r9)
lfs f2, 8(r29)
lfs f3, 52(r9)
bl _lsMove
lfs f1, 108(r29)
bl _lsAt
beq _lsShEarly
lis r9, _lsH@ha
addi r9, r9, _lsH@l
lfs f1, 44(r9)
bl _lsPace
_lsShEarly:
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
; So does a dodge, unless the spirit button is still held from the way in.
lhz r8, 0x19C(r30)
andi. r8, r8, 0x80
bne _lsShStay
lhz r8, 0x1A0(r30)
andi. r8, r8, 0x40
bne _lsShRoll
_lsShStay:
lfs f1, 24(r29)
fcmpu cr0, f0, f1
blt _lsDone
li r9, 0
stb r9, 0x58(r30)
lfs f1, 32(r29)
fcmpu cr0, f0, f1
blt _lsDone
; Freeze here. Starting any other motion restores the speed.
lis r9, _lsC@ha
lfs f0, _lsC@l(r9)
stfs f0, 0x2AC(r31)
; The click: a flash and a kick in the controller.
li r9, 2
stb r9, 7(r30)
bl _lsGlow
bl _lsRumble
b _lsDone
_lsShHold:
lbz r9, 9(r30)
cmpwi r9, 1
beq _lsShIai
cmpwi r9, 2
beq _lsShSpirit
lhz r8, 0x1A0(r30)
andi. r9, r8, 0x40
bne _lsShRoll
lbz r9, 8(r30)
addi r9, r9, 1
stb r9, 8(r30)
cmpwi r9, 200
bge _lsShFinish
; The aura pulses while waiting.
andi. r8, r9, 0x3F
cmpwi r8, 0x30
bne _lsDone
bl _lsGlow
b _lsDone
_lsShFinish:
mr r3, r31
li r4, 4
li r5, 0x1F
li r6, 2
bl 0x02895564
b _lsDone
_lsShIai:
mr r3, r31
li r4, 4
li r5, 0x41
li r6, 0x1000
bl 0x02895564
b _lsDone
_lsShSpirit:
mr r3, r31
li r4, 4
li r5, 0x42
li r6, 0x1000
bl 0x02895564
b _lsDone
_lsShRoll:
mr r3, r31
li r4, 0
li r5, 8
li r6, 0
bl 0x02895564
b _lsDone

; ---- Iai Slash: the two quick cuts that open the third spirit slash.
_lsIai:
cmpwi r10, 0
bne _lsIaiRun
li r4, 0x454
li r5, 2
li r6, 8
lis r7, 0x102C
addi r7, r7, 0x918
bl _lsBegin
b _lsDone
_lsIaiRun:
lfs f1, 0(r29)
bl _lsAt
beq _lsIaiTwo
li r4, 0
bl _lsArm
bl _lsRumble
_lsIaiTwo:
lfs f1, 4(r29)
bl _lsAt
beq _lsIaiHit
li r4, 1
bl _lsArm
bl _lsRumble
_lsIaiHit:
; A clean hit makes the gauge fill by itself for a while.
lbz r9, 9(r30)
cmpwi r9, 1
bne _lsIaiEnd
li r9, 2
stb r9, 9(r30)
lis r8, _lsRegen@ha
li r9, 20
stw r9, _lsRegen@l(r8)
_lsIaiEnd:
lfs f0, 0x2A0(r31)
lfs f1, 8(r29)
fcmpu cr0, f0, f1
bge _lsIdle
mr r3, r31
bl 0x028654E8
cmpwi r3, 0
bne _lsIdle
b _lsDone

; ---- Iai Spirit Slash: the Spirit Roundslash motion, opened with a counter.
_lsSpirit:
cmpwi r10, 0
bne _lsSpRun
bl _lsSaveLevel
li r4, 0x467
li r5, 2
li r6, 8
lis r7, 0x102C
addi r7, r7, 0xE78
bl _lsBegin
lis r9, _lsParry@ha
lwz r8, _lsParry@l(r9)
stb r8, 8(r30)
bl _lsGlow
b _lsDone
_lsSpRun:
lfs f1, 12(r29)
bl _lsAt
beq _lsSpTwo
li r4, 2
bl _lsArm
bl _lsByLevel
bl _lsCounterBonus
bl _lsRumble
_lsSpTwo:
lfs f1, 16(r29)
bl _lsAt
beq _lsSpThree
li r4, 3
bl _lsArm
bl _lsByLevel
bl _lsCounterBonus
_lsSpThree:
lfs f1, 20(r29)
bl _lsAt
beq _lsSpCost
li r4, 3
bl _lsArm
bl _lsByLevel
bl _lsCounterBonus
_lsSpCost:
lis r9, _lsH@ha
addi r9, r9, _lsH@l
lfs f1, 56(r9)
bl _lsAt
beq _lsSpEnd
; Without a counter the slash costs one colour.
lbz r9, 8(r30)
cmpwi r9, 0
bne _lsSpEnd
lha r9, 0x670(r30)
cmpwi r9, 0
ble _lsSpEnd
mr r3, r31
li r4, -1
bl 0x02892754
_lsSpEnd:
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

_lsCounterBonus:
lbz r9, 8(r30)
cmpwi r9, 0
beq _lsRet
lfs f1, 92(r29)
lfs f0, 0xA14(r30)
fmuls f0, f0, f1
stfs f0, 0xA14(r30)
blr

; ---- Spirit Thrust: two steps. The run motion lands the left foot at frame 43, and the stock thrust steps through with the right and lunges. A hit with gauge colour leaps.
_lsThrust:
cmpwi r10, 0
bne _lsThGo
li r4, 0x3EC
li r5, 4
li r6, 28
lis r7, _lsEmpty@ha
addi r7, r7, _lsEmpty@l
bl _lsBegin
lis r9, _lsH@ha
addi r9, r9, _lsH@l
lfs f1, 60(r9)
bl _lsPace
b _lsDone
_lsThGo:
cmpwi r10, 1
bne _lsThRun
; A dodge, without the spirit button, breaks off the run.
lhz r8, 0x1A0(r30)
andi. r9, r8, 0x40
beq _lsThSteer
lhz r8, 0x19C(r30)
andi. r9, r8, 0x80
beq _lsShRoll
_lsThSteer:
bl _lsSteer
bl _lsNear
lis r9, _lsH@ha
addi r9, r9, _lsH@l
lfs f3, 84(r9)
lfs f1, 64(r9)
cmpwi r3, 0
beq _lsThFar
lfs f3, 80(r9)
lfs f1, 68(r9)
_lsThFar:
lfs f0, 0x2A0(r31)
fcmpu cr0, f0, f3
bge _lsThStab
lfs f3, 84(r9)
lis r9, _lsC@ha
lfs f2, _lsC@l(r9)
bl _lsMove
b _lsDone
_lsThStab:
li r4, 0x451
li r5, 6
li r6, 0
lis r7, 0x102C
addi r7, r7, 0x478
bl _lsBegin
li r9, 2
stb r9, 7(r30)
bl _lsGlow
b _lsDone
_lsThRun:
lfs f1, 72(r29)
lfs f2, 64(r29)
lfs f3, 68(r29)
bl _lsMove
lfs f1, 28(r29)
bl _lsAt
beq _lsThHit
li r4, 4
bl _lsArm
bl _lsRumble
_lsThHit:
lbz r9, 9(r30)
cmpwi r9, 0
beq _lsThEnd
lha r9, 0x670(r30)
cmpwi r9, 0
ble _lsThEnd
lfs f0, 0x2A0(r31)
lfs f1, 68(r29)
fcmpu cr0, f0, f1
blt _lsThEnd
mr r3, r31
li r4, 4
li r5, 0x44
li r6, 0
bl 0x02895564
b _lsDone
_lsThEnd:
mr r3, r31
bl 0x028654E8
cmpwi r3, 0
bne _lsIdle
b _lsDone

; ---- Helm Breaker: the overhead motion, slowed while the body is lifted.
_lsHelm:
cmpwi r10, 0
bne _lsHeRun
bl _lsSaveLevel
mr r3, r31
li r4, -1
bl 0x02892754
li r4, 0x44D
li r5, 4
li r6, 0
lis r7, _lsEmpty@ha
addi r7, r7, _lsEmpty@l
bl _lsBegin
bl _lsGlow
lis r9, _lsC@ha
addi r9, r9, _lsC@l
lfs f0, 8(r9)
lfs f1, 0x608(r30)
fmuls f0, f0, f1
stfs f0, 0x2AC(r31)
lis r9, _lsH@ha
addi r9, r9, _lsH@l
lfs f0, 28(r9)
lis r9, _lsNext@ha
stfs f0, _lsNext@l(r9)
; Untouchable while in the air: the body is above the ground hit area.
mr r3, r31
li r4, 92
bl 0x028A5E40
b _lsDone
_lsHeRun:
bl _lsSteer
lis r9, _lsSpeed@ha
lfs f1, _lsSpeed@l(r9)
lfs f2, 80(r29)
lfs f3, 84(r29)
bl _lsMove
; Height: 300 at frame 30, zero at frames 4 and 56.
lis r8, _lsRootQ@ha
addi r8, r8, _lsRootQ@l
li r9, 0
lfs f0, 0x2A0(r31)
lfs f1, 80(r29)
fcmpu cr0, f0, f1
ble _lsHeGround
lfs f1, 48(r29)
fcmpu cr0, f0, f1
bge _lsHeGround
lfs f1, 68(r29)
fsubs f0, f0, f1
lfs f1, 100(r29)
fmuls f0, f0, f1
fmuls f0, f0, f0
lis r7, _lsC@ha
addi r7, r7, _lsC@l
lfs f1, 4(r7)
fsubs f0, f1, f0
lfs f1, 96(r29)
fmuls f0, f0, f1
stfs f0, 4(r8)
lwz r9, 0x234(r31)
addi r9, r9, 0x60
_lsHeGround:
stw r9, 0(r8)
lfs f1, 36(r29)
bl _lsAt
bne _lsHeFall
lfs f1, 40(r29)
bl _lsAt
bne _lsHeFall
lfs f1, 44(r29)
bl _lsAt
beq _lsHeLand
_lsHeFall:
li r4, 5
bl _lsArm
bl _lsByLevel
b _lsHeEnd
_lsHeLand:
lfs f1, 48(r29)
bl _lsAt
beq _lsHeTicks
li r4, 6
bl _lsArm
bl _lsByLevel
bl _lsRumble
lfs f0, 0x608(r30)
stfs f0, 0x2AC(r31)
; Ground impact and spirit burst of the third spirit slash.
lis r9, _lsC@ha
addi r9, r9, _lsC@l
lfs f1, 4(r9)
lfs f2, 0(r9)
lfs f3, 16(r9)
lis r9, 0x102D
lwz r3, -0x1804(r9)
mr r4, r31
li r5, 0x10
li r6, 0xC
li r7, 0
bl 0x020D1764
lis r9, _lsC@ha
addi r9, r9, _lsC@l
lfs f1, 4(r9)
lfs f2, 0(r9)
lfs f3, 12(r9)
lis r9, 0x102D
lwz r3, -0x1804(r9)
mr r4, r31
li r5, 0xB
li r6, 0xC
li r7, 0
bl 0x020D1764
b _lsHeEnd
_lsHeTicks:
; Eight quick slices on the monster, only if the leap has hit it.
lbz r9, 9(r30)
cmpwi r9, 0
beq _lsHeOpen
lbz r7, 8(r30)
cmplwi r7, 8
bge _lsHeOpen
lis r8, _lsNext@ha
lfs f1, _lsNext@l(r8)
lfs f0, 0x2A0(r31)
fcmpu cr0, f0, f1
blt _lsHeOpen
lis r9, _lsH@ha
addi r9, r9, _lsH@l
lfs f0, 32(r9)
fadds f1, f1, f0
stfs f1, _lsNext@l(r8)
addi r8, r7, 1
stb r8, 8(r30)
stw r7, 0x1C(r1)
li r4, 7
bl _lsArm
bl _lsByLevel
lwz r7, 0x1C(r1)
bl _lsSlice
bl _lsRumble
_lsHeOpen:
; The next attack may follow only when the slices are done.
lis r9, _lsH@ha
addi r9, r9, _lsH@l
lfs f1, 36(r9)
bl _lsAt
beq _lsHeEnd
mr r3, r31
lis r4, 0x102C
addi r4, r4, 0x2F8
li r5, 0
bl 0x028B2C4C
_lsHeEnd:
mr r3, r31
bl 0x028654E8
cmpwi r3, 0
bne _lsIdle
b _lsDone

; ---------------------------------------------------------------- hooks
; An enemy attack is touching a hunter. r4 hunter, r5 attack.
; Iai Spirit Slash, as in World: for its first 12 frames an attack passes and the cut is
; stronger. For 2 more frames an attack passes without a counter.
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
lbz r11, 0x3E(r12)
cmpwi r11, 4
bne _lsCoStock
lhz r11, 0x40(r12)
cmpwi r11, 0x42
bne _lsCoStock
lbz r11, 7(r12)
cmpwi r11, 0
beq _lsCoKind
lfs f0, 0x2A0(r4)
lis r11, _lsH@ha
addi r11, r11, _lsH@l
lfs f13, 92(r11)
fcmpu cr0, f0, f13
bge _lsCoStock
lfs f13, 88(r11)
fcmpu cr0, f0, f13
blt _lsCoKind
li r10, 1
b _lsCoTouch
_lsCoKind:
li r10, 0
_lsCoTouch:
; Not other hunters, and only physical hits and roars.
lbz r11, 6(r5)
cmpwi r11, 0
beq _lsCoStock
lbz r11, 0x48(r5)
cmpwi r11, 0x20
beq _lsCoYes
cmpwi r11, 0xE
beq _lsCoYes
cmpwi r11, 0xF
beq _lsCoYes
cmpwi r11, 0
beq _lsCoStock
cmplwi r11, 9
bgt _lsCoStock
_lsCoYes:
; The last two frames only let the attack pass.
cmpwi r10, 0
bne _lsRet
_lsCoFull:
li r11, 1
stb r11, 8(r12)
lis r12, _lsParry@ha
stw r11, _lsParry@l(r12)
mr r3, r4
li r4, 75
b 0x028A5E40
_lsCoStock:
b 0x021283EC

; The local hunter's attack has just landed. r26 attacker.
_lsHit:
lis r12, _lsStyle@ha
lwz r12, _lsStyle@l(r12)
cmpwi r12, 1
bne _lsHitStock
lis r12, _lsHunter@ha
lwz r12, _lsHunter@l(r12)
cmplw r26, r12
bne _lsHitStock
lwz r12, 0xE30(r26)
lbz r11, 0x3E(r12)
cmpwi r11, 4
bne _lsHitStock
lhz r11, 0x40(r12)
cmpwi r11, 0x43
beq _lsHitMark
cmpwi r11, 0x44
beq _lsHitMark
; Any other hit only names the monster, for the run-up.
lis r10, _lsTarget@ha
stw r29, _lsTarget@l(r10)
cmpwi r11, 0x41
bne _lsHitStock
lbz r11, 9(r12)
cmpwi r11, 0
bne _lsHitStock
b _lsHitSet
_lsHitMark:
; r29 monster, r23 the point that was hit. After the first slice the mark stays.
lis r10, _lsTarget@ha
addi r10, r10, _lsTarget@l
lbz r11, 8(r12)
cmpwi r11, 0
bne _lsHitStock
stw r29, 0(r10)
lfs f0, 0(r23)
lfs f13, 0x40(r29)
fsubs f0, f0, f13
stfs f0, 4(r10)
lfs f0, 4(r23)
lfs f13, 0x44(r29)
fsubs f0, f0, f13
stfs f0, 8(r10)
lfs f0, 8(r23)
lfs f13, 0x48(r29)
fsubs f0, f0, f13
stfs f0, 12(r10)
_lsHitSet:
li r11, 1
stb r11, 9(r12)
_lsHitStock:
mr r5, r21
b 0x0212A5DC

; Once per frame for each hunter, beside the stock gauge decay. r31 hunter.
_lsTick:
lis r12, _lsStyle@ha
lwz r12, _lsStyle@l(r12)
cmpwi r12, 1
bne _lsTkDone
lis r12, _lsHunter@ha
lwz r12, _lsHunter@l(r12)
cmplw r31, r12
bne _lsTkDone
lwz r12, 0xE30(r31)
lbz r11, 0x3E(r12)
cmpwi r11, 4
bne _lsTkLower
lhz r11, 0x40(r12)
cmpwi r11, 0x44
beq _lsTkGauge
_lsTkLower:
lis r11, _lsRootQ@ha
li r10, 0
stw r10, _lsRootQ@l(r11)
_lsTkGauge:
bl _lsHip
lwz r12, 0xE30(r31)
lis r11, _lsRegen@ha
addi r11, r11, _lsRegen@l
lwz r10, 0(r11)
cmpwi r10, 0
ble _lsTkDone
lbz r9, 2(r12)
cmpwi r9, 7
beq _lsTkCount
li r9, 0
stw r9, 0(r11)
b _lsTkDone
_lsTkCount:
lwz r9, 4(r11)
addi r9, r9, 1
stw r9, 4(r11)
cmpwi r9, 24
blt _lsTkDone
li r9, 0
stw r9, 4(r11)
addi r10, r10, -1
stw r10, 0(r11)
lha r9, 0x66E(r12)
cmpwi r9, 100
bge _lsTkDone
mr r3, r31
li r4, 2
bl 0x028A473C
_lsTkDone:
lwz r7, 0xE30(r31)
b 0x02893624

; The hip stance, once per frame. r31 hunter, r12 state.
_lsHip:
mflr r6
lis r7, _lsV@ha
addi r7, r7, _lsV@l
lis r8, _lsK@ha
addi r8, r8, _lsK@l
li r5, 0
lfs f4, 0x1C(r31)
lfs f5, 8(r7)
lfs f6, 12(r7)
lfs f7, 16(r7)
lfs f8, 48(r8)
lfs f9, 48(r8)
lfs f10, 52(r8)
lbz r10, 2(r12)
cmpwi r10, 7
beq _lsHpSword
fmuls f5, f5, f9
fmuls f6, f6, f9
b _lsHpStore
_lsHpSword:
li r10, 0
lbz r9, 0x3E(r12)
cmpwi r9, 4
bne _lsHpOut
lhz r10, 0x40(r12)
cmpwi r10, 0x40
beq _lsHpIn
cmpwi r10, 0x41
beq _lsHpKeep
cmpwi r10, 0x42
bne _lsHpOut
lbz r9, 7(r12)
cmpwi r9, 0
beq _lsHpKeep
lfs f1, 0x2A0(r31)
lfs f2, 32(r8)
fcmpu cr0, f1, f2
bge _lsHpOut
_lsHpKeep:
; The slash: the body lets go at once, the scabbard stays at the hip.
lfs f1, 16(r8)
fmuls f1, f1, f4
fsubs f5, f5, f1
lfs f1, 24(r8)
fmadds f6, f1, f4, f6
b _lsHpLimit
_lsHpOut:
; Anything else: the scabbard glides back to the back.
lfs f1, 20(r8)
fmuls f1, f1, f4
fsubs f5, f5, f1
lfs f1, 28(r8)
fmuls f1, f1, f4
fsubs f6, f6, f1
b _lsHpLimit
_lsHpIn:
lbz r9, 7(r12)
cmpwi r9, 0
beq _lsHpLimit
lfs f11, 0x2A0(r31)
lfs f0, 0(r8)
fsubs f12, f11, f0
lfs f0, 4(r8)
fmuls f1, f12, f0
bl _lsSmooth
fsubs f5, f1, f9
lfs f0, 8(r8)
fmuls f1, f12, f0
bl _lsSmooth
fsubs f6, f1, f9
lfs f0, 12(r8)
fsubs f12, f11, f0
lfs f0, 8(r8)
fmuls f1, f12, f0
bl _lsSmooth
fsubs f7, f1, f9
fcmpu cr0, f12, f9
blt _lsHpLimit
li r5, 1
fsubs f8, f10, f7
lfs f0, 40(r8)
fmuls f8, f8, f0
_lsHpLimit:
fcmpu cr0, f5, f9
bge _lsHpLow
fsubs f5, f5, f5
_lsHpLow:
fcmpu cr0, f6, f9
bge _lsHpLow2
fsubs f6, f6, f6
_lsHpLow2:
fcmpu cr0, f6, f10
ble _lsHpStore
lfs f6, 52(r8)
_lsHpStore:
stw r5, 4(r7)
stfs f5, 8(r7)
stfs f6, 12(r7)
stfs f7, 16(r7)
stfs f8, 20(r7)
li r9, 0
fcmpu cr0, f5, f9
ble _lsHpBase
lwz r9, 0x234(r31)
addi r9, r9, 0x60
_lsHpBase:
stw r9, 0(r7)
mtlr r6
blr

; f1 from 0 to 1, eased at both ends. Uses f2, f3 and f9 = 0, f10 = 1.
_lsSmooth:
fcmpu cr0, f1, f9
bge _lsSmLow
fsubs f1, f1, f1
_lsSmLow:
fcmpu cr0, f1, f10
ble _lsSmHigh
lfs f1, 52(r8)
_lsSmHigh:
fadds f2, f1, f1
lfs f3, 56(r8)
fsubs f2, f3, f2
fmuls f1, f1, f1
fmuls f1, f1, f2
blr

; Where a weapon part hangs, just decided. r24 hunter, r25 place, r27 part, r31 kind.
; The sword is held at the hip from the moment its tip is in the scabbard.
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
li r11, 2
stb r11, 0x11(r27)
stw r11, 0xC(r27)
_lsHgStock:
addi r11, r29, 0x28
b 0x02841538

; All parts of one weapon model are placed. r29 equipment, r30 part, r10 counter.
; Slides the scabbard, and the sword inside it, between the back and the hip.
_lsPlace:
lis r12, _lsStyle@ha
lwz r12, _lsStyle@l(r12)
cmpwi r12, 1
bne _lsPlStock
cmpwi r10, 0
bne _lsPlStock
lis r12, _lsHunter@ha
lwz r12, _lsHunter@l(r12)
lwz r11, 4(r29)
cmplw r11, r12
bne _lsPlStock
lis r12, _lsV@ha
addi r12, r12, _lsV@l
lis r9, _lsK@ha
addi r9, r9, _lsK@l
lfs f1, 12(r12)
lfs f2, 48(r9)
fcmpu cr0, f1, f2
ble _lsPlStock
lbz r11, 0x10(r30)
addi r8, r30, 0xE0
cmpwi r11, 0x12
beq _lsPlGo
cmpwi r11, 7
bne _lsPlStock
lbz r11, 0x11(r30)
cmpwi r11, 2
bne _lsPlStock
addi r8, r30, 0x20
lfs f2, 20(r12)
_lsPlGo:
lis r7, _lsHipAt@ha
addi r7, r7, _lsHipAt@l
lfs f3, 0x10(r8)
lfs f4, 0(r7)
lfs f5, 24(r7)
fmuls f5, f5, f2
fsubs f4, f4, f5
fsubs f4, f4, f3
fmadds f3, f4, f1, f3
stfs f3, 0x10(r8)
lfs f3, 0x14(r8)
lfs f4, 4(r7)
lfs f5, 28(r7)
fmuls f5, f5, f2
fsubs f4, f4, f5
fsubs f4, f4, f3
fmadds f3, f4, f1, f3
stfs f3, 0x14(r8)
lfs f3, 0x18(r8)
lfs f4, 8(r7)
lfs f5, 32(r7)
fmuls f5, f5, f2
fsubs f4, f4, f5
fsubs f4, f4, f3
fmadds f3, f4, f1, f3
stfs f3, 0x18(r8)
lfs f3, 0x20(r8)
lfs f4, 12(r7)
fsubs f4, f4, f3
fmadds f3, f4, f1, f3
stfs f3, 0x20(r8)
lfs f3, 0x24(r8)
lfs f4, 16(r7)
fsubs f4, f4, f3
fmadds f3, f4, f1, f3
stfs f3, 0x24(r8)
lfs f3, 0x28(r8)
lfs f4, 20(r7)
fsubs f4, f4, f3
fmadds f3, f4, f1, f3
stfs f3, 0x28(r8)
; Swords on the back are drawn smaller than in the hand. At the hip, in between.
lwz r8, 8(r30)
cmpwi r8, 0
beq _lsPlStock
lfs f3, 0x60(r8)
lfs f4, 44(r9)
fsubs f4, f4, f3
fmadds f3, f4, f1, f3
stfs f3, 0x60(r8)
stfs f3, 0x64(r8)
stfs f3, 0x68(r8)
_lsPlStock:
mulli r0, r10, 0x30
b 0x028417BC

; Controller bits to game buttons. r30 controller, r31 game buttons so far.
; Before the game's own ZL/ZR option, so ZR works with every setting of it.
_lsConv:
lis r7, _lsStyle@ha
lwz r7, _lsStyle@l(r7)
cmpwi r7, 1
bne _lsConvDone
lis r7, _lsZr@ha
lwz r8, _lsZr@l(r7)
cmpwi r8, 0
ble _lsConvDone
addi r8, r8, -1
stw r8, _lsZr@l(r7)
andi. r8, r30, 0x800
beq _lsConvDone
ori r31, r31, 0x80
xori r30, r30, 0x800
; The table above has just set this bit from ZR alone.
xoris r31, r31, 0x40
_lsConvDone:
lis r3, 0x1020
b 0x0202C9C0

; Joint matrix builder, only for the local hunter's own joints: raises or lowers the
; root joint and turns the others into the hip stance.
; r4 joint rotation, r5 joint position. Nothing in the model is written.
_lsPose:
lis r12, _lsStyle@ha
lwz r12, _lsStyle@l(r12)
cmpwi r12, 1
bne _lsPoseStock
lis r12, _lsRootQ@ha
lwz r12, _lsRootQ@l(r12)
cmplw r4, r12
bne _lsPoseTurn
lis r12, _lsPos@ha
addi r12, r12, _lsPos@l
lfs f0, 0(r5)
stfs f0, 0(r12)
lfs f0, 8(r5)
stfs f0, 8(r12)
lfs f0, 4(r5)
lfs f13, -4(r12)
fadds f0, f0, f13
stfs f0, 4(r12)
mr r5, r12
b _lsPoseStock
_lsPoseTurn:
lis r12, _lsV@ha
addi r12, r12, _lsV@l
lwz r11, 0(r12)
cmpwi r11, 0
beq _lsPoseStock
subf r11, r11, r4
cmplwi r11, 0xD20
bge _lsPoseStock
cmpwi r11, 0
bne _lsPoseLimb
; The hips: from where the motion has them to the fixed spot of the stance, so the
; body neither rises nor drifts while the feet stay put.
lis r10, _lsHipRoot@ha
addi r10, r10, _lsHipRoot@l
lis r11, _lsPos@ha
addi r11, r11, _lsPos@l
lfs f0, 8(r12)
lfs f1, 0(r5)
lfs f2, 0(r10)
fsubs f2, f2, f1
fmadds f1, f2, f0, f1
stfs f1, 0(r11)
lfs f1, 8(r5)
lfs f2, 8(r10)
fsubs f2, f2, f1
fmadds f1, f2, f0, f1
stfs f1, 8(r11)
lfs f1, 4(r5)
lfs f2, 4(r10)
fsubs f2, f2, f1
fmadds f1, f2, f0, f1
fmuls f2, f0, f0
fsubs f2, f0, f2
lfs f3, 12(r10)
fmadds f1, f2, f3, f1
stfs f1, 4(r11)
mr r5, r11
b _lsPoseStock
_lsPoseLimb:
; The joint's own number, 1 to 19.
lbz r11, 0x33(r4)
cmpwi r11, 0
beq _lsPoseStock
cmplwi r11, 19
bgt _lsPoseStock
slwi r11, r11, 4
lis r10, _lsQB@ha
addi r10, r10, _lsQB@l
add r10, r10, r11
lfs f4, -16(r10)
lfs f5, -12(r10)
lfs f6, -8(r10)
lfs f7, -4(r10)
cmplwi r11, 144
blt _lsPoseMix
cmplwi r11, 192
bgt _lsPoseMix
; The sword arm follows the sword on its way in.
lis r10, _lsQA@ha
addi r10, r10, _lsQA@l
add r10, r10, r11
addi r10, r10, -144
lfs f0, 16(r12)
lfs f8, 0(r10)
lfs f9, 4(r10)
lfs f10, 8(r10)
lfs f11, 12(r10)
fsubs f4, f4, f8
fsubs f5, f5, f9
fsubs f6, f6, f10
fsubs f7, f7, f11
fmadds f4, f4, f0, f8
fmadds f5, f5, f0, f9
fmadds f6, f6, f0, f10
fmadds f7, f7, f0, f11
_lsPoseMix:
lfs f8, 0(r4)
lfs f9, 4(r4)
lfs f10, 8(r4)
lfs f11, 12(r4)
lfs f0, 8(r12)
fmuls f1, f4, f8
fmadds f1, f5, f9, f1
fmadds f1, f6, f10, f1
fmadds f1, f7, f11, f1
lis r11, _lsK@ha
addi r11, r11, _lsK@l
lfs f2, 48(r11)
fcmpu cr0, f1, f2
bge _lsPoseSame
; The same rotation, the short way round.
fsubs f4, f2, f4
fsubs f5, f2, f5
fsubs f6, f2, f6
fsubs f7, f2, f7
_lsPoseSame:
fsubs f4, f4, f8
fsubs f5, f5, f9
fsubs f6, f6, f10
fsubs f7, f7, f11
fmadds f4, f4, f0, f8
fmadds f5, f5, f0, f9
fmadds f6, f6, f0, f10
fmadds f7, f7, f0, f11
; Back to length one: four steps towards one over the length.
fmuls f1, f4, f4
fmadds f1, f5, f5, f1
fmadds f1, f6, f6, f1
fmadds f1, f7, f7, f1
lfs f3, 64(r11)
fmuls f1, f1, f3
lfs f3, 60(r11)
lfs f2, 68(r11)
li r10, 4
_lsPoseUnit:
fmuls f0, f2, f2
fmuls f0, f0, f1
fsubs f0, f3, f0
fmuls f2, f2, f0
addi r10, r10, -1
cmpwi r10, 0
bgt _lsPoseUnit
lis r11, _lsQOut@ha
addi r11, r11, _lsQOut@l
fmuls f4, f4, f2
stfs f4, 0(r11)
fmuls f5, f5, f2
stfs f5, 4(r11)
fmuls f6, f6, f2
stfs f6, 8(r11)
fmuls f7, f7, f2
stfs f7, 12(r11)
mr r4, r11
_lsPoseStock:
stwu r1, -0x18(r1)
b 0x02A307C4

0x0289D170 = b _lsInput
0x028E3550 = b _lsAction
0x02129530 = bl _lsCounter
0x0212A5D8 = b _lsHit
0x02893620 = b _lsTick
0x02A307C0 = b _lsPose
0x0202C9BC = b _lsConv
0x02841534 = b _lsHang
0x028417B8 = b _lsPlace

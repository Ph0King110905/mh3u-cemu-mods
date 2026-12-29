[MH3U_WhirlingDervish_US_v32]
moduleMatches = 0x9D2F15E5
.origin = codecave

; Local attack state. The two slots at +32 and +64 hold temporary
; parameters for the two blades. No changes to shared damage tables.
_wd:
.uint 0x57445231
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
_wdLeft:
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
_wdRight:
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0

; After MH3U checks for a controllable player. Retain its busy path
; and return to the wheel/Charge Blade hook sequence at 028945F0.
0x028945E8 = b _wdTick
_wdTick:
li r30, 0
bne _wdBusy
lwz r10, 0xE30(r31)
cmpwi r10, 0
beq _wdContinue
lis r12, 0x1020
lwz r12, -0x2464(r12)
cmpwi r12, 0
beq _wdContinue
lbz r9, 0x4B(r12)
lbz r8, 0x3C(r10)
cmplw r8, r9
bne _wdContinue
lbz r9, 0x49(r12)
lis r12, _wd@ha
addi r12, r12, _wd@l
cmpwi r9, 3
bne _wdClear
lbz r9, 2(r10)
cmpwi r9, 11
bne _wdClear
lbz r9, 0x3D(r10)
cmpwi r9, 3
beq _wdClear
lbz r9, 0x58(r10)
cmpwi r9, 1
bne _wdClear
lbz r9, 0x3E(r10)
lhz r8, 0x40(r10)
cmpwi r9, 4
bne _wdReady
cmpwi r8, 23
beq _wdContinue
b _wdClear
_wdReady:
cmplwi r9, 1
bgt _wdClear
cmpwi r8, 0
bne _wdClear
; Kick is 8000 in the game's own controls. Use the press edge, and
; ignore button chords. Holding it through recovery cannot repeat.
lhz r9, 0x1A0(r10)
andi. r9, r9, 0x8000
beq _wdClear
lhz r9, 0x19C(r10)
andi. r9, r9, 0x87FF
cmplwi r9, 0x8000
bne _wdClear
stw r10, 4(r12)
lwz r9, 8(r12)
addi r9, r9, 1
stw r9, 8(r12)
li r9, 0
stw r9, 12(r12)
; Use the normal player transition. Action 23 runs the two-blade
; spin, full native collision, hitstop, effects and recovery.
mr r3, r31
li r4, 4
li r5, 23
li r6, 0
bl 0x02895564
li r30, 0
b _wdContinue
_wdClear:
li r9, 0
stw r9, 4(r12)
_wdContinue:
b 0x028945F0
_wdBusy:
b 0x028947C0

; DB attack construction for ordinary cuts and the paired finish.
; r4 is the live hit record, r5 the parameters, r6 the strike index,
; r7 the collision definitions and r8 the original weapon flags.
0x028E5B18 = b _wdStrike
0x028E5B48 = b _wdStrike
_wdStrike:
cmplwi r6, 31
blt _wdOriginal
cmplwi r6, 36
bgt _wdOriginal
lis r12, _wd@ha
addi r12, r12, _wd@l
lwz r11, 4(r12)
cmpwi r11, 0
beq _wdOriginal
lwz r10, 0xE30(r3)
cmplw r10, r11
bne _wdOriginal
lbz r9, 2(r11)
cmpwi r9, 11
bne _wdOriginal
lbz r9, 0x3E(r11)
cmpwi r9, 4
bne _wdOriginal
lhz r9, 0x40(r11)
cmpwi r9, 23
bne _wdOriginal
addi r9, r11, 0x9D0
addi r10, r12, 32
cmplw r4, r9
beq _wdRow
addi r9, r9, 0x7C
cmplw r4, r9
bne _wdOriginal
addi r10, r12, 64
_wdRow:
slwi r9, r6, 5
add r11, r5, r9
subf r5, r9, r10
lwz r9, 0(r11)
stw r9, 0(r10)
lwz r9, 4(r11)
stw r9, 4(r10)
lwz r9, 8(r11)
stw r9, 8(r10)
lwz r9, 12(r11)
stw r9, 12(r10)
lwz r9, 16(r11)
stw r9, 16(r10)
lwz r9, 20(r11)
stw r9, 20(r10)
lwz r9, 24(r11)
stw r9, 24(r10)
lwz r9, 28(r11)
stw r9, 28(r10)
li r9, 8
cmplwi r6, 35
blt _wdValue
li r9, 11
_wdValue:
sth r9, 4(r10)
lwz r11, 12(r12)
addi r11, r11, 1
stw r11, 12(r12)
stw r6, 16(r12)
stw r9, 20(r12)
_wdOriginal:
b 0x028617D4

[MH3U_DamageNumbers_US_v32]
moduleMatches = 0x9D2F15E5
.origin = codecave

; Shared with the read-only overlay. All fields are big-endian.
; +0 magic, +4 magic, +8 layout version, +12 hits written since boot
_dn:
.uint 0x444D474E
.uint 0x4D483355
.uint 1
.uint 0
; 16 hits of 32 bytes: number, monster, damage, part, x, y, z, info
; info: bits 0-7 local hunter, 8-15 source type, 16-23 hit strength
_dnHits:
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0

; Runs inside 025C7CE4, which adds a hit's final damage to a monster part.
; r29 monster, r30 part, r31 final damage. r0, r9 and r12 are still in use.
; The only caller is the hit routine 02129EF4 (frame 0x120), itself only called
; by 0212BA80, which keeps the contact point at 0x50 in its own frame:
; 0x18 + 0x120 + 0x50 = 0x188. The hit record is the caller's r31, at 0x14(r1).
_dnHit:
cmpwi r31, 0
ble _dnDone
lwz r8, 0x14(r1)
lbz r6, 0x36(r8)
slwi r7, r6, 8
lbz r5, 0xE(r8)
slwi r5, r5, 16
or r7, r7, r5
cmpwi r6, 1
bne _dnStore
; Hunter weapon hit, or a hunter's projectile
lbz r6, 6(r8)
cmpwi r6, 0
bne _dnShot
lwz r5, 0x10(r8)
b _dnOwner
_dnShot:
cmpwi r6, 2
bne _dnStore
lbz r6, 7(r8)
cmpwi r6, 0
bne _dnStore
lwz r5, 0x14(r8)
_dnOwner:
cmpwi r5, 0
beq _dnStore
lwz r5, 0xE30(r5)
cmpwi r5, 0
beq _dnStore
lbz r5, 0x3C(r5)
lis r6, 0x1020
lwz r6, -0x2464(r6)
cmpwi r6, 0
beq _dnStore
lbz r6, 0x4B(r6)
cmplw r5, r6
bne _dnStore
ori r7, r7, 1

_dnStore:
lis r11, _dn@ha
addi r11, r11, _dn@l
lwz r10, 12(r11)
rlwinm r8, r10, 0, 28, 31
slwi r8, r8, 5
add r8, r11, r8
addi r10, r10, 1
stw r29, 20(r8)
stw r31, 24(r8)
stw r30, 28(r8)
lwz r5, 0x188(r1)
stw r5, 32(r8)
lwz r5, 0x18C(r1)
stw r5, 36(r8)
lwz r5, 0x190(r1)
stw r5, 40(r8)
stw r7, 44(r8)
stw r10, 16(r8)
stw r10, 12(r11)
_dnDone:
mr r3, r29
b 0x025C7D2C

0x025C7D28 = b _dnHit

_dnBlast:
stwu r1, -64(r1)
stw r3, 8(r1)
stw r4, 12(r1)
stw r5, 16(r1)
stw r6, 20(r1)
stw r7, 24(r1)
stw r8, 28(r1)
stw r9, 32(r1)
stw r10, 36(r1)
stw r11, 40(r1)
stw r12, 44(r1)
cmpwi r29, 0
ble _dnBlastDone
lis r11, _dn@ha
addi r11, r11, _dn@l
lwz r10, 12(r11)
rlwinm r8, r10, 0, 28, 31
slwi r8, r8, 5
add r8, r11, r8
addi r10, r10, 1
stw r31, 20(r8)
stw r29, 24(r8)
li r5, 0
stw r5, 28(r8)
lwz r5, 0x40(r31)
stw r5, 32(r8)
lwz r5, 0x44(r31)
stw r5, 36(r8)
lwz r5, 0x48(r31)
stw r5, 40(r8)
li r5, -32768
stw r5, 44(r8)
stw r10, 16(r8)
stw r10, 12(r11)
_dnBlastDone:
lwz r3, 8(r1)
lwz r4, 12(r1)
lwz r5, 16(r1)
lwz r6, 20(r1)
lwz r7, 24(r1)
lwz r8, 28(r1)
lwz r9, 32(r1)
lwz r10, 36(r1)
lwz r11, 40(r1)
lwz r12, 44(r1)
addi r1, r1, 64
mr r3, r31
b 0x025BAB98
0x025BAB94 = b _dnBlast

_dnPoison:
stwu r1, -64(r1)
stw r3, 8(r1)
stw r4, 12(r1)
stw r5, 16(r1)
stw r6, 20(r1)
stw r7, 24(r1)
stw r8, 28(r1)
stw r9, 32(r1)
stw r10, 36(r1)
stw r11, 40(r1)
stw r12, 44(r1)
mr r12, r8
cmpwi r12, 0
ble _dnPoisonDone
lis r11, _dn@ha
addi r11, r11, _dn@l
lwz r10, 12(r11)
rlwinm r8, r10, 0, 28, 31
slwi r8, r8, 5
add r8, r11, r8
addi r10, r10, 1
stw r31, 20(r8)
stw r12, 24(r8)
li r5, 0
stw r5, 28(r8)
lwz r5, 0x40(r31)
stw r5, 32(r8)
lwz r5, 0x44(r31)
stw r5, 36(r8)
lwz r5, 0x48(r31)
stw r5, 40(r8)
li r5, -32512
stw r5, 44(r8)
stw r10, 16(r8)
stw r10, 12(r11)
_dnPoisonDone:
lwz r3, 8(r1)
lwz r4, 12(r1)
lwz r5, 16(r1)
lwz r6, 20(r1)
lwz r7, 24(r1)
lwz r8, 28(r1)
lwz r9, 32(r1)
lwz r10, 36(r1)
lwz r11, 40(r1)
lwz r12, 44(r1)
addi r1, r1, 64
mr r3, r31
b 0x025CBB9C
0x025CBB98 = b _dnPoison





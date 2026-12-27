; Intercept only the three outgoing Long Sword record paths. Keep the native
; flags, delays, reach and gauge gain. Never edit the shared game data.
; r3 hunter, r4 collision, r5 source table, r6 index, r7 reach, r8 flags.
; Only records used by land actions are mapped. 0 means no replacement.
_lsMV:
.uint 0x00180C0C
.uint 0x15121216
.uint 0x1A0E1E0E
.uint 0x13220000
.uint 0x00000000
.uint 0x00000000
.uint 0x00001616
.uint 0x16162600
_lsLocalRecord:
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
_lsNative:
lis r9, _lsStyle@ha
lwz r9, _lsStyle@l(r9)
cmpwi r9, 1
bne _lsNativeOut
cmplwi r6, 31
bgt _lsNativeOut
lwz r12, 0xE30(r3)
lbz r9, 2(r12)
cmpwi r9, 7
bne _lsNativeOut
lbz r9, 0x3D(r12)
cmpwi r9, 3
beq _lsNativeOut
lbz r9, 0x3E(r12)
cmpwi r9, 4
bne _lsNativeOut
lhz r9, 0x40(r12)
cmplwi r9, 0x1E
bgt _lsNativeOut
; Same local-player check as 0285E67C, preserving all six arguments.
lis r10, 0x1020
lwz r10, -0x2464(r10)
lbz r9, 0x49(r10)
cmpwi r9, 2
beq _lsNativeLocal
lbz r9, 0x48(r10)
cmpwi r9, 3
beq _lsNativeLocal
lbz r9, 0x4B(r10)
lbz r11, 0x3C(r12)
cmpw r9, r11
bne _lsNativeOut
_lsNativeLocal:
lis r9, _lsMV@ha
addi r9, r9, _lsMV@l
add r9, r9, r6
lbz r9, 0(r9)
cmpwi r9, 0
beq _lsNativeOut
slwi r10, r6, 5
add r10, r5, r10
lis r5, _lsLocalRecord@ha
addi r5, r5, _lsLocalRecord@l
lwz r11, 0(r10)
stw r11, 0(r5)
lwz r11, 4(r10)
stw r11, 4(r5)
lwz r11, 8(r10)
stw r11, 8(r5)
lwz r11, 12(r10)
stw r11, 12(r5)
lwz r11, 16(r10)
stw r11, 16(r5)
lwz r11, 20(r10)
stw r11, 20(r5)
lwz r11, 24(r10)
stw r11, 24(r5)
lwz r11, 28(r10)
stw r11, 28(r5)
sth r9, 4(r5)
li r6, 0
_lsNativeOut:
b 0x028617D4

0x028DF978 = b _lsNative
0x028DF9BC = b _lsNative
0x028DF9E0 = b _lsNative

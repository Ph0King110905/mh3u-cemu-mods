[MH3U_AutoRestock_US_v32]
moduleMatches = 0x9D2F15E5

.origin = codecave

; The latch and the return flag are separate from the Quest Clear Shortcut.
_arState:
.uint 2
.uint 0
_arSlots:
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

; Read the GamePad held mask after the optional quest shortcut hook.
_arPad:
lis r12, _arState@ha
lwz r10, 0xC(r1)
andi. r10, r10, 0x3C
cmpwi r10, 0x34
bne _arRelease
lwz r11, _arState@l(r12)
cmpwi r11, 0
bne _arPadEnd
li r11, 1
b _arSetPad
_arRelease:
li r11, 0
_arSetPad:
stw r11, _arState@l(r12)
_arPadEnd:
addi r4, r1, 0xC
b 0x02BCBCFC

; Arm only on the active quest update. Game code still handles all outcomes.
_arQuest:
lis r12, _arState@ha
addi r12, r12, _arState@l
li r11, 1
stw r11, 4(r12)
b 0x0216C908

; Both village and port run the lobby interaction update. Consume the return
; flag once here, after quest items and rewards have been processed.
_arTown:
lis r12, _arState@ha
addi r12, r12, _arState@l
lwz r11, 4(r12)
cmpwi r11, 0
bne _arBegin
lwz r10, 0(r12)
cmpwi r10, 1
bne _arOriginalTown
li r10, 2
stw r10, 0(r12)
_arBegin:
mflr r0
stwu r1, -0x60(r1)
stw r0, 0x64(r1)
stw r3, 0x14(r1)
stmw r18, 0x28(r1)
mr r26, r11
li r10, 0
stw r10, 4(r12)
lis r30, 0x1031
lwz r30, 0x5F50(r30)
cmpwi r30, 0
beq _arExit
lbz r9, 0x3B(r30)
cmpwi r9, 0
beq _arExit
mr r3, r30
addi r4, r30, 0x38
bl 0x02199E48
cmpwi r3, 0
bne _arRanged
addi r29, r30, 0xE0
li r28, 96
b _arProfile
_arRanged:
addi r29, r30, 0x140
li r28, 128
_arProfile:
lis r31, _arSlots@ha
addi r31, r31, _arSlots@l
addi r24, r30, 0x3B
cmpwi r26, 0
bne _arReturn

mr r3, r29
mr r4, r28
bl _arValidate
cmpwi r3, 0
ble _arError
bl _arProfileIO
cmpwi r3, 1
bne _arError
li r4, 5
b _arSound

_arReturn:
bl _arProfileIO
cmpwi r3, 0
beq _arExit
blt _arError
mr r3, r30
addi r4, r30, 0x38
bl 0x0219880C
cmplwi r3, 600
beq _arCapacity
cmplwi r3, 800
beq _arCapacity
cmplwi r3, 1000
bne _arError
_arCapacity:
slwi r25, r3, 2
addi r24, r30, 0x1C0
mr r3, r29
mr r4, r28
bl _arValidate
cmpwi r3, 0
blt _arError
mr r3, r24
mr r4, r25
bl _arValidate
cmpwi r3, 0
blt _arError

; Stage both inventories. On failure discard the entire transaction.
; Stack buffers: outgoing pouch +0x10, new pouch +0x90, box +0x110.
stwu r1, -0x10C0(r1)
addi r23, r1, 0x10
addi r22, r1, 0x90
addi r21, r1, 0x110
mr r3, r23
mr r4, r29
mr r5, r28
bl _arCopy
mr r3, r21
mr r4, r24
mr r5, r25
bl _arCopy
li r20, 0
li r19, $free
li r18, 0
_arFill:
lwzx r9, r31, r20
stwx r9, r22, r20
cmpwi r9, 0
beq _arNext
srwi r6, r9, 16
clrlwi r7, r9, 16
mr r3, r23
mr r4, r28
bl _arTake
cmpwi r19, 0
bne _arNext
cmpwi r7, 0
beq _arNext
mr r3, r21
mr r4, r25
bl _arTake
cmpwi r7, 0
beq _arNext
li r18, 1
lwzx r9, r22, r20
subf r9, r7, r9
clrlwi. r8, r9, 16
bne _arPartial
li r9, 0
_arPartial:
stwx r9, r22, r20
_arNext:
addi r20, r20, 4
cmplw r20, r28
blt _arFill

; Deposit surplus only after withdrawals so newly freed slots can be reused.
li r20, 0
_arDeposit:
lwzx r9, r23, r20
cmpwi r9, 0
beq _arAdvance
srwi r6, r9, 16
clrlwi r7, r9, 16
li r8, 0
li r10, -1
_arBoxScan:
add r12, r21, r8
lhz r9, 0(r12)
cmpwi r9, 0
bne _arExisting
cmpwi r10, -1
bne _arScanNext
mr r10, r8
b _arScanNext
_arExisting:
cmplw r9, r6
bne _arScanNext
lhz r11, 2(r12)
add r11, r11, r7
cmplwi r11, 99
bgt _arSpill
sth r11, 2(r12)
b _arAdvance
_arSpill:
addi r7, r11, -99
li r11, 99
sth r11, 2(r12)
_arScanNext:
addi r8, r8, 4
cmplw r8, r25
blt _arBoxScan
cmpwi r10, -1
beq _arRollback
add r12, r21, r10
sth r6, 0(r12)
sth r7, 2(r12)
_arAdvance:
addi r20, r20, 4
cmplw r20, r28
blt _arDeposit

mr r3, r24
mr r4, r21
mr r5, r25
bl _arCopy
mr r3, r29
mr r4, r22
mr r5, r28
bl _arCopy
addi r1, r1, 0x10C0
cmpwi r18, 0
bne _arError
li r4, 6
b _arSound
_arRollback:
addi r1, r1, 0x10C0
_arError:
li r4, 2
_arSound:
addi r3, r1, 0x18
bl 0x020BFC74
_arExit:
lmw r18, 0x28(r1)
lwz r3, 0x14(r1)
lwz r0, 0x64(r1)
mtlr r0
addi r1, r1, 0x60
_arOriginalTown:
b 0x02219800

; r3 points at slots, r4 is their byte length. Return -1 for invalid,
; 0 for empty or 1 for populated. A slot is two big-endian halfwords.
_arValidate:
li r8, 0
li r9, 0
_arCheck:
lwzx r10, r3, r8
cmpwi r10, 0
beq _arValidNext
srwi r11, r10, 16
cmplwi r11, 1
blt _arInvalid
cmplwi r11, 0x7FF
bgt _arInvalid
clrlwi r11, r10, 16
cmplwi r11, 1
blt _arInvalid
cmplwi r11, 99
bgt _arInvalid
li r9, 1
_arValidNext:
addi r8, r8, 4
cmplw r8, r4
blt _arCheck
mr r3, r9
blr
_arInvalid:
li r3, -1
blr

; Withdraw up to r7 units of item r6. r7 returns the shortfall.
_arTake:
li r8, 0
_arSearch:
add r12, r3, r8
lhz r9, 0(r12)
cmplw r9, r6
bne _arSearchNext
lhz r10, 2(r12)
cmplw r10, r7
bgt _arRemainder
subf r7, r10, r7
li r9, 0
stw r9, 0(r12)
cmpwi r7, 0
beq _arTaken
_arSearchNext:
addi r8, r8, 4
cmplw r8, r4
blt _arSearch
blr
_arRemainder:
subf r10, r7, r10
sth r10, 2(r12)
li r7, 0
_arTaken:
blr

_arCopy:
li r8, 0
_arWord:
lwzx r9, r4, r8
stwx r9, r3, r8
addi r8, r8, 4
cmplw r8, r5
blt _arWord
blr

; Persist the set in the current Wii U account. The lobby supplies the name
; (r24), operation (r26, 0=register), slot bytes (r28), pouch (r29) and
; output (r31). A successful read/write returns 1, absent 0, error -1.
_arProfileIO:
mflr r0
stwu r1, -0x2500(r1)
stw r0, 0x2504(r1)
stmw r14, 0x60(r1)
addi r14, r1, 0x13F
clrrwi r14, r14, 6
addi r15, r14, 0x1700
addi r16, r14, 0x2200
addi r17, r14, 0x2300
addi r23, r28, 36
li r25, -1
bl 0x02BDBE5C
clrlwi r18, r3, 24
cmplwi r18, 1
blt _arIODone
cmplwi r18, 12
bgt _arIODone

; Use a private FSClient and command block. Do not borrow a game save handle.
mr r3, r14
li r4, -1
lis r11, 0x0293
ori r11, r11, 0x5B7C
bl _arCallFS
cmpwi r3, 0
bne _arIODone
mr r3, r15
lis r11, 0x0293
ori r11, r11, 0x5B84
bl _arCallFS

; restock_b0_<hex hunter name> or restock_g0_<hex hunter name>.
; Bank 0 and bank 1 alternate so a short write leaves a valid previous set.
lis r8, 0x7265
ori r8, r8, 0x7374
stw r8, 0(r17)
lis r8, 0x6F63
ori r8, r8, 0x6B5F
stw r8, 4(r17)
li r8, 98
cmpwi r28, 96
beq _arPathType
li r8, 103
_arPathType:
stb r8, 8(r17)
li r8, 95
stb r8, 10(r17)
lis r12, _arHex@ha
addi r12, r12, _arHex@l
addi r11, r17, 11
li r10, 0
_arPathLoop:
lbzx r9, r24, r10
cmpwi r9, 0
beq _arEndPath
srwi r8, r9, 4
clrlwi r9, r9, 28
lbzx r8, r12, r8
lbzx r9, r12, r9
stb r8, 0(r11)
stb r9, 1(r11)
addi r11, r11, 2
addi r10, r10, 1
cmpwi r10, 24
blt _arPathLoop
_arEndPath:
li r9, 0
stb r9, 0(r11)
li r19, 0
li r20, 0
li r21, 1
li r22, 0
lis r27, 0x4152
ori r27, r27, 0x3100
or r27, r27, r28

_arReadBank:
bl _arTransfer
cmpwi r3, -6
beq _arNextBank
cmpwi r3, 0
blt _arReleaseClient
cmplw r3, r23
bne _arNextBank
lwz r8, 0(r16)
cmplw r8, r27
bne _arNextBank
lwz r8, 4(r16)
cmplw r8, r19
ble _arNextBank
addi r10, r16, 8
li r9, 0
_arVerifyOwner:
lbzx r7, r24, r9
lbzx r8, r10, r9
cmplw r7, r8
bne _arNextBank
cmpwi r7, 0
beq _arVerifyRecord
addi r9, r9, 1
cmpwi r9, 24
blt _arVerifyOwner
_arVerifyRecord:
bl _arChecksum
lwzx r10, r16, r9
cmplw r10, r3
bne _arNextBank
addi r3, r16, 32
mr r4, r28
bl _arValidate
cmpwi r3, 1
bne _arNextBank
lwz r19, 4(r16)
mr r21, r20
mr r3, r31
addi r4, r16, 32
mr r5, r28
bl _arCopy
_arNextBank:
addi r20, r20, 1
cmpwi r20, 2
blt _arReadBank
cmpwi r26, 0
beq _arWriteBank
li r25, 0
cmpwi r19, 0
beq _arReleaseClient
li r25, 1
b _arReleaseClient

_arWriteBank:
addi r19, r19, 1
cmpwi r19, 0
beq _arReleaseClient
xori r20, r21, 1
li r22, 1
stw r27, 0(r16)
stw r19, 4(r16)
addi r10, r16, 8
li r9, 0
_arRecordName:
; Name bytes after the terminator must be zero.
lbzx r8, r24, r9
cmpwi r8, 0
beq _arPadName
stbx r8, r10, r9
addi r9, r9, 1
cmpwi r9, 24
blt _arRecordName
b _arRecordItems
_arPadName:
stbx r8, r10, r9
addi r9, r9, 1
cmpwi r9, 24
blt _arPadName
_arRecordItems:
addi r3, r16, 32
mr r4, r29
mr r5, r28
bl _arCopy
bl _arChecksum
stwx r3, r16, r9
bl _arTransfer
cmplw r3, r23
bne _arReleaseClient
li r25, 1
_arReleaseClient:
mr r3, r14
li r4, -1
lis r11, 0x02BD
ori r11, r11, 0xDC7C
bl _arCallFS
_arIODone:
mr r3, r25
lmw r14, 0x60(r1)
lwz r0, 0x2504(r1)
mtlr r0
addi r1, r1, 0x2500
blr

; SAVEOpenFile, FSReadFile / FSWriteFile, FSCloseFile.
_arTransfer:
mflr r0
stw r0, 0x40(r1)
addi r8, r20, 48
stb r8, 9(r17)
mr r3, r14
mr r4, r15
mr r5, r18
mr r6, r17
lis r7, 0x100B
addi r7, r7, 0xCF0
cmpwi r22, 0
beq _arOpen
addi r7, r7, 2
_arOpen:
addi r8, r1, 0x44
li r9, -1
lis r11, 0x02BD
ori r11, r11, 0xC2F0
bl _arCallFS
cmpwi r3, 0
bne _arTransferEnd
mr r3, r14
mr r4, r15
mr r5, r16
li r6, 1
mr r7, r23
lwz r8, 0x44(r1)
li r9, 0
li r10, -1
lis r11, 0x02BD
cmpwi r22, 0
bne _arWriteFile
ori r11, r11, 0xC56C
b _arFileOp
_arWriteFile:
ori r11, r11, 0xCFF8
_arFileOp:
bl _arCallFS
stw r3, 0x48(r1)
mr r3, r14
mr r4, r15
lwz r5, 0x44(r1)
li r6, -1
lis r11, 0x02BD
ori r11, r11, 0xC268
bl _arCallFS
cmpwi r3, 0
bne _arTransferFail
lwz r3, 0x48(r1)
cmpwi r3, 0
bge _arTransferEnd
_arTransferFail:
li r3, -1
_arTransferEnd:
lwz r0, 0x40(r1)
mtlr r0
blr

; Resolve the rel24 at the game's own import site after Cemu links the RPX.
_arCallFS:
lwz r12, 0(r11)
slwi r12, r12, 6
srawi r12, r12, 6
clrrwi r12, r12, 2
add r12, r12, r11
mtctr r12
bctr

; FNV-1a over the header and slot bytes. r9 points to the trailing checksum.
_arChecksum:
lis r3, 0x811C
ori r3, r3, 0x9DC5
lis r8, 0x0100
ori r8, r8, 0x0193
li r9, 0
addi r10, r23, -4
_arHash:
lbzx r11, r16, r9
xor r3, r3, r11
mullw r3, r3, r8
addi r9, r9, 1
cmplw r9, r10
blt _arHash
blr

_arHex:
.uint 0x30313233
.uint 0x34353637
.uint 0x38396162
.uint 0x63646566

0x02BCBCF8 = b _arPad
0x0216F9CC = bl _arQuest
0x0214D0F4 = bl _arTown

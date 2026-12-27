; The carrier is the same stationary drawn motion used by Foresight.
; Follow the supplied Spirit Jumping Slash travel and hit markers.
_lsJumpTiming:
.float 31.0
.float 116.0
.float 18.0
.float 0.05555555556
_lsJumpPower:
.uint 0

; Iai Spirit Slash formerly borrowed Spirit III's follow-up table,
; which offered a second Spirit Roundslash at frame 110. Keep the
; ordinary exits and remove the inherited Roundslash command.
_lsIaiSpiritFollow:
.uint 0x0000000F
.uint 0x00008016
.uint 0x0000003E
.uint 0
.uint 0

.uint 1
.uint 0x006E00A0
.uint 0x000A0000
.uint 0x00000010
.uint 0x00008016
.uint 0x0000003F
.uint 0
.uint 0
.uint 1
.uint 0x006E00A0
.uint 0x000A0000
.uint 0x00000008
.uint 0x00008016
.uint 0x00000019
.uint 0
.uint 0
.uint 1
.uint 0x006E00A0
.uint 0x000A0000
.uint 0x04000010
.uint 0x00000019
.uint 0x00000012
.uint 0
.uint 0
.uint 0
.uint 0x006E00A0
.uint 0x000A0000
.uint 0x04000011
.uint 0x00000019
.uint 0x00000011
.uint 0
.uint 0
.uint 0
.uint 0x006E00A0
.uint 0x000A0000
.uint 0x0400000A
.uint 0x00000019
.uint 0x00000004
.uint 0
.uint 0
.uint 0
.uint 0x006E00A0
.uint 0x000A0000
.uint 0xFF000000
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0


; Spirit II's native links, with Spirit III delayed from frame 44 to 48.
; The blade gets four more frames to finish its forward swing.
_lsJumpFollow:
.uint 0x0000000F
.uint 0x00008016
.uint 0x0000003E
.uint 0
.uint 0
.uint 1
.uint 0x003E0064
.uint 0x000A0000
.uint 0x00000010
.uint 0x00008016
.uint 0x0000003F
.uint 0
.uint 0
.uint 1
.uint 0x003E0064
.uint 0x000A0000
.uint 0x00000008
.uint 0x00008016
.uint 0x00000019
.uint 0
.uint 0
.uint 1
.uint 0x003E0064
.uint 0x000A0000
.uint 0x0400001C
.uint 0x10008019
.uint 0x00000009
.uint 0
.uint 0
.uint 0x00000021
.uint 0x00300064
.uint 0x000A0000
.uint 0x04000010
.uint 0x00000019
.uint 0x00000012
.uint 0
.uint 0
.uint 0
.uint 0x002C0064
.uint 0x000A0000
.uint 0x04000011
.uint 0x00000019
.uint 0x00000011
.uint 0
.uint 0
.uint 0
.uint 0x002C0064
.uint 0x000A0000
.uint 0x0400000F
.uint 0x00000019
.uint 0x00000004
.uint 0
.uint 0
.uint 0
.uint 0x002C0064
.uint 0x000A0000
.uint 0x0400001B
.uint 0x10008019
.uint 0x0000000C
.uint 0
.uint 0
.uint 0
.uint 0x002C0064
.uint 0x000A0000
.uint 0xFF000000
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0
.uint 0

_lsJump:
cmpwi r10, 0
bne _lsJumpRun
; The low-meter cut remains available. Snapshot the reserve before
; spending it so the damage can't change during hitstop.
lha r9, 0x66E(r30)
li r8, 0
cmpwi r9, 20
blt _lsJumpStore
li r8, 1
_lsJumpStore:
lis r7, _lsJumpPower@ha
stw r8, _lsJumpPower@l(r7)
li r4, 0x3E9
; Our cached outgoing pose supplies the visual blend. Starting the
; stationary carrier with native blending would freeze at frame zero
; for six ticks before the visible motion could advance.
li r5, 0
li r6, 0
; Spirit III starts only after the cut and immediate follow-through.
lis r7, _lsJumpFollow@ha
addi r7, r7, _lsJumpFollow@l
bl _lsBegin
mr r3, r31
li r4, -20
bl 0x028A473C
b _lsDone
_lsJumpRun:
bl _lsJumpDrive
lis r9, _lsJumpTiming@ha
addi r9, r9, _lsJumpTiming@l
lfs f1, 0(r9)
bl _lsAt
beq _lsJumpEnd
lis r9, _lsJumpPower@ha
lwz r4, _lsJumpPower@l(r9)
addi r4, r4, 18
bl _lsArm
bl _lsRumble
_lsJumpEnd:
lis r9, _lsJumpTiming@ha
addi r9, r9, _lsJumpTiming@l
lfs f0, 0x2A0(r31)
lfs f1, 4(r9)
fcmpu cr0, f0, f1
bge _lsIdle
b _lsDone

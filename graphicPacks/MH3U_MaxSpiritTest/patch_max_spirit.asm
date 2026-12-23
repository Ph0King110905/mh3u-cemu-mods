[MH3U_Max_Spirit_Test_US_v32]
moduleMatches = 0x9D2F15E5
.origin = codecave

; Testing aid. Once per frame for each hunter, after the stock gauge decay:
; the local hunter's Long Sword gauge is set to 100 and its colour to red (3),
; with the full stock time (1800) left on the colour. r31 hunter.
_msFull:
.float 1800.0

_msTick:
lwz r7, 0xE30(r31)
lbz r11, 2(r7)
cmpwi r11, 7
bne _msDone
mr r3, r31
bl 0x0285E67C
cmpwi r3, 0
beq _msDone
lwz r7, 0xE30(r31)
li r11, 100
sth r11, 0x66E(r7)
li r11, 3
sth r11, 0x670(r7)
lis r11, _msFull@ha
lfs f0, _msFull@l(r11)
stfs f0, 0x998(r7)
stfs f0, 0x99C(r7)
_msDone:
lwz r7, 0xE30(r31)
b 0x028936C4

0x028936C0 = b _msTick

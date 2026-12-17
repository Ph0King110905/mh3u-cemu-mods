[MH3U_FreeSmithyMaterials_v2_US_v32]
moduleMatches = 0x9D2F15E5

; Affordability: omit the missing-material flag. Keep discovery, price and capacity checks.
0x0221AE2C = nop
0x0221B798 = nop
0x0221BB9C = nop
0x0221BF50 = nop
0x0221C048 = nop

; Payment: omit only the material deductions in these smithy recipe loops.
0x0220719C = nop
0x0220722C = nop
0x022087AC = nop
0x0220C030 = nop
0x0220C0DC = nop

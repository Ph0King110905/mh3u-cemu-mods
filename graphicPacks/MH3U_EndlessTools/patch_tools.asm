[MH3U_EndlessTools_US_v32]
moduleMatches = 0x9D2F15E5

; Sharpening: skip only the removal of the item in use. Whetstone, Mini
; Whetstone and Whetfish. The sharpness gain that follows is unchanged.
; Stock instruction: bl 0x0285ECD4 (add or remove a pouch item).
0x028C0C08 = nop

; Wear and breakage of pickaxes, bug nets and harpoons (items 157 to 164).
; Return at once, so uses are not counted and the tool is never removed.
; Stock instruction: mfspr r0, lr
0x028BC038 = blr

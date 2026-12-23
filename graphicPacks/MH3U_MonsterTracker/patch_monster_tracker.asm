[MH3U_MonsterTracker_US_v32]
moduleMatches = 0x9D2F15E5

; In the map marker state calculation, substitute Autotracker (skill text ID 152)
; for the result of the Psychic skill-tree query. Keep the map's normal
; monster checks and icon rendering. Stock instruction: bl 0x028A8924.
0x02614E48 = li r3, 152

; Capture-ready flash. The icon colour routine 02615140 asks whether the local
; hunter has Capture Guru (skill text ID 192) before running the game's own
; capture test 025B8778 and flashing the icon. Answer yes at all four checks.
; Display only: skills and capture limits are unchanged.
; Stock instruction at each address: bl 0x02891004.
0x02615208 = li r3, 1
0x0261522C = li r3, 1
0x02615248 = li r3, 1
0x02615264 = li r3, 1

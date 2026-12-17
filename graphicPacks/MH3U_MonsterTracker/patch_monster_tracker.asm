[MH3U_MonsterTracker_US_v32]
moduleMatches = 0x9D2F15E5

; In the map marker state calculation, substitute Autotracker (skill text ID 152)
; for the result of the Psychic skill-tree query. Keep the map's normal
; monster checks and icon rendering. Stock instruction: bl 0x028A8924.
0x02614E48 = li r3, 152

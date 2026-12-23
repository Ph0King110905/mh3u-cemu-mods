[MH3U_Full_Map_US_v32]
moduleMatches = 0x9D2F15E5

; 0260EEA8 decides whether the hunter may see the whole local map: it asks for
; a map skill, then for the Map item (1010). One stock setting skips both
; questions and answers yes. Make that setting always count as on.
; Display only: no item is added or used, and places that never have a map keep none.
; Stock instruction: lbz r0, 0x1B9(r12)
0x0260EEDC = li r0, 1

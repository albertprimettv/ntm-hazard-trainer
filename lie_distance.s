; Neo Turf Masters: show what the selected club really does from a bad lie.
;
; While D is held, draws the lie-adjusted distance directly above the club's printed
; distance. Nothing is shown on the tee, fairway or green, or
; while the putter is selected. Assembled by build.py with vasmm68k_mot -Fbin.

PLAYER_REC   equ $107076         ; -> current player's record: +1 golfer, +3 bunker depth
LIE          equ $106fd6         ; 0 fairway 1 rough 2 deep rough 3 green 4 tee
                                 ; 5/7 OB 6 water 8 path $b bunker
CLUB         equ $106fde         ; bag index 0..$d
PUTTER       equ $d
LIES         equ 15              ; $b + bunker depth 0..3 is the last one
CLUBS        equ 13              ; bag slots before the putter

HELD         equ $10d52a         ; buttons held by the active player
BUTTON_D     equ 7
SHOT_CLOCK   equ $107084

BCD_CONVERT  equ $56826          ; d0.w -> BCD in d0
DRAW_NUMBER  equ $567c2          ; d0 = BCD, d1 = palette<<12|bank<<8, a1 = VRAM address
RELEASE      equ $598            ; actor_release_children
VRAM_ADDR    equ $3c0000         ; address word, then data word

; Text layer cells are $7000 + column*32 + row. The printed distance is at
; columns 20-22, rows 27-28, and its "Y" at column 23. This goes on row 26.
NUMBER_CELL  equ $727a           ; column 19 (4 digits, the first always blank)
UNIT_CELL    equ $72fa           ; column 23
FONT         equ $2300           ; palette 2, the outlined font of the REST readout
EMPTY        equ $00ff           ; the tile the game clears the layer with

             org $e0000

; The club selection actor runs one of the first two hooks every frame until the
; shot power is locked in, and the third when it ends.

; Replaces "tst.b SHOT_CLOCK" at $55b08 (waiting for input); returns its flags.
idle_hook:   bsr.s   update
             tst.b   SHOT_CLOCK.l
             rts

; Replaces "subi.b #$10,$3b(a6)" at $55bf6 (changing club); returns its flags.
step_hook:   bsr.s   update
             subi.b  #$10,$3b(a6)
             rts

; Replaces "jsr RELEASE" at $55c28 (club selection over).
done_hook:   movem.l d0-d7/a0-a3,-(sp)
             bsr.w   erase
             movem.l (sp)+,d0-d7/a0-a3
             jmp     RELEASE.l

update:      movem.l d0-d7/a0-a3,-(sp)
             bsr.s   draw
             movem.l (sp)+,d0-d7/a0-a3
             rts

draw:        btst    #BUTTON_D,HELD.l
             beq.w   erase
             move.w  CLUB.l,d2
             cmpi.w  #PUTTER,d2
             bcc.w   erase
             movea.l PLAYER_REC.l,a0
             moveq   #0,d0
             move.b  3(a0),d0            ; same sum as the game's penalty lookup ($5de2)
             add.w   LIE.l,d0
             cmpi.w  #LIES,d0
             bcc.w   erase
             lea     lie_rows(pc),a1
             move.b  (a1,d0.w),d0
             bmi.w   erase
             moveq   #0,d1
             move.b  1(a0),d1
             mulu.w  #ROWS*CLUBS,d1
             mulu.w  #CLUBS,d0
             add.w   d1,d0
             add.w   d2,d0
             lea     distances(pc),a1
             moveq   #0,d1
             move.b  (a1,d0.w),d1
             move.w  d1,d0
             jsr     BCD_CONVERT.l
             andi.l  #$ffff,d0
             movea.w #NUMBER_CELL,a1
             move.w  #FONT,d1
             jsr     DRAW_NUMBER.l
             move.w  #UNIT_CELL,d0
             move.w  #FONT+'y',d1
             movem.w d0-d1,VRAM_ADDR.l
             rts

erase:       move.w  #NUMBER_CELL,d0
             move.w  #EMPTY,d1
             moveq   #4,d2
.cell:       movem.w d0-d1,VRAM_ADDR.l
             addi.w  #32,d0
             dbra    d2,.cell
             rts

             include "distances.inc"

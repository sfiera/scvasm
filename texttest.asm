; Super Cassette Vision text test ROM by sfiera

#include "scv.asm"

#bankdef rom
{
    addr = CART.BEGIN
    size = 0x2000
    outp = 0
    fill = true
}

header:
    db CART.MAGIC

main:
    lxi hl, vinit
    lxi de, DISP.ADDR
    mvi c, vinit.end - vinit - 1
    block

    calt SCRCLR
    calt OBJCLR
    calt TILECLR

    ; Initialize first 4 rows to column number
    lxi hl, SCR.BEGIN
    mvi a, $00
.nextcol:
    stax [hl+]
    adi a, $11
    offi a, $0F
    jr .nextcol
    mvi a, $00
    eqi l, 4 * SCR.ROW
    jr .nextcol

    ; Initialize 16x8 text region within screen
    lxi hl, SCR.BEGIN + (5 * SCR.ROW) + (3 * SCR.COL)
    mvi a, $00
.nextch:
    stax [hl+]  ; *(hl++) = a
    adi a, $08  ; a += 0x08
    oni a, $80  ; if (!(a & 0x80))
    jr .nextch  ;   continue

    adi l, $10  ; hl += 0x0010
    aci h, $00  ;
    ani a, $07  ; a = (a & 0x07) + 1
    inr a       ;
    oni a, $08  ; if (!(a & 0x08))
    jr .nextch  ;   continue

    ; Initialize tiles to full set of text
    mvi a, $20
    lxi bc, $0000
.nexttile:
    lti a, $80
    adi a, $20
    calt TILETEXT
    inr b
    adi a, $08
    calt TILETEXT
    lti a, $80
    sui a, $20
    inr c        ; c += 2
    inr c        ;
    offi c, $F0  ; if (c & 0xF0)
    adi b, $02   ;   b += 2
    ani c, $0F   ; c &= 0x0F
    dcr b
    adi a, $08
    gti a, $BF
    jr .nexttile

    ani a, $07
    ori a, $20
    inr a
    oni a, $08
    jre .nexttile

    ; Initialize BG objects to contain text
    lxi de, OBJ.BEGIN
    lxi bc, $0005
    lxi hl, $3C4E
.nextobj:
    mov a, l
    stax [de+]
    mov a, c
    stax [de+]
    mov a, h
    stax [de+]
    mov a, b
    stax [de+]
    inr b
    adi h, $10
    gti h, $DB
    jr .nextobj
    mvi h, $3C
    adi l, $10
    gti b, $5F
    jr .nextobj

.flip:
    ; Toggle sprites
    mov a, [DISP.ADDR]
    xri a, DISP.OBJON
    mov [DISP.ADDR], a

    mvi a, 30
.loop:
    calt VBLNEXT
    dcr a
    jr .loop
    jr .flip

vinit:
    db DISP.GFXON | DISP.LORES | DISP.OBJOFF | DISP.OBJSM | DISP.TXTRG_DR
    db $03
    db $40
    db $B1
.end:

; Super Cassette Vision BIOS disassembly & comments by sfiera

#include "scv.asm"

#bankdef rom
{
    addr = 0x0000
    size = 0x1000
    outp = 0
    fill = true
}

#fn reverse_reducer(out, data) => data @ out

#fn row_pair_reducer(out, data) => {
    rev = reduce($le(data), 1, "", reverse_reducer)
    out @ (
        rev[31:28] @ rev[15:12] @ rev[27:24] @ rev[11:8] @
        rev[23:20] @ rev[7:4] @rev[19:16] @rev[3:0]
    )
}

#fn tiles(data) => reduce(data, 32, "", row_pair_reducer)

#fn pad_to(addr) => {
    $assert($ < addr)
    (-1)`(8 * (addr - $))
}

reset:
    di
    jr reset2

    #d pad_to($0004)
int0:
    jmp $fff1

    #d pad_to($0008)
intt:
    jmp $fff4

    #d pad_to($0010)
int1:
    jmp $fff7

reset2:
    lxi bc, $5b90
.x016:
    dcr c
    jr .x016
    dcr b
    jr .x016
    mvi v, $ff
    jre reset3

    #d pad_to($0020)
int2:
    jmp $fffa

int_handlers:
.int0:
    ei
    reti
.intt:
    jmp jmp083a
.int1:
    ei
    reti
.int2:
    jmp jmp0951
.ints:
    ei
    reti
.end:

    #d pad_to($0040)
ints:
    jmp $fffd

reset3:
    mvi a, $f7
    mov pc, a
    mvi a, $ff
    mov mc, a
    mov pa, a
    mov mb, a
    mvi a, $00
    lxi hl, DISP.ADDR
    stax [hl+]
    stax [hl+]
    stax [hl+]
    stax [hl]
    lxi hl, $ffe0
    stax [hl+]
    stax [hl+]
    stax [hl+]
    stax [hl]
    staw [$ffdc]
    ori pc, $ff
    lxi de, $fff1
    lxi hl, int_handlers
    mvi c, int_handlers.end - int_handlers - 1
    block
    mvi v, $ff
    mvi a, $22
    mov mk, a
    lxi sp, $ffd2
    mvi a, $38
    staw [$ffda]
    ei
    jmp main

    #d pad_to($0080)
calt:
    dw vblnext   ; VBLNEXT
    dw vblexit   ; VBLEXIT
    dw randint   ; RANDINT
    dw sl4a      ; SL4A
    dw sr4a      ; SR4A
    dw calt008a  ; CALT008A
    dw scrclr    ; SCRCLR
    dw objclr    ; OBJCLR
    dw tileclr   ; TILECLR
    dw calt0092  ; CALT0092
    dw calt0094  ; CALT0094
    dw calt0096  ; CALT0096
    dw calt0098  ; CALT0098
    dw calt009a  ; CALT009A
    dw calt009c  ; CALT009C
    dw calt009e  ; CALT009E
    dw calt00a0  ; CALT00A0
    dw calt00a2  ; CALT00A2
    dw calt00a4  ; CALT00A4
    dw calt00a6  ; CALT00A6
    dw tiletext  ; TILETEXT
    dw abshl     ; ABSHL
    dw absde     ; ABSDE
    dw neghl     ; NEGHL
    dw negde     ; NEGDE
    dw calt00b2  ; CALT00B2
    dw calt00b4  ; CALT00B4
    dw calt00b6  ; CALT00B6
    dw calt00b8  ; CALT00B8
    dw calt00ba  ; CALT00BA
    dw calt00bc  ; CALT00BC
    dw calt00be  ; CALT00BE
    dw calt00c0  ; CALT00C0
    dw calt00c2  ; CALT00C2
    dw calt00c4  ; CALT00C4
    dw calt00c6  ; CALT00C6
    dw calt00c8  ; CALT00C8

calt0094:
    ldax [hl+]
    lti a, $0a
    rets
    shal
    table
    jb

caltb:
    dw tilecopy  ; TILECOPY
    dw calt00d4  ; CALT00D4
    dw calt00d6  ; CALT00D6
    dw calt00d8  ; CALT00D8
    dw calt00da  ; CALT00DA
    dw calt00dc  ; CALT00DC
    dw calt00de  ; CALT00DE
    dw calt00e0  ; CALT00E0
    dw calt00e2  ; CALT00E2
    dw calt00e4  ; CALT00E4

abshl:
    oni h, $80
    ret

neghl:
    xri l, $ff
    xri h, $ff
    inx hl
    ret

absde:
    oni d, $80
    ret

negde:
    xri e, $ff
    xri d, $ff
    inx de
    ret

    #d pad_to($0100)
x100: db $24, $9c, $6c, $d4, $c2, $12, $d3, $ff, $47, $d1, $85, $17, $96, $d9, $21, $4c  ; $.l.....G.....!L
x110: db $be, $2b, $da, $86, $27, $2a, $df, $39, $a0, $13, $4d, $59, $09, $94, $c8, $c0  ; .+..'*.9..MY....
x120: db $8a, $cc, $90, $ed, $f8, $a9, $10, $c3, $0c, $b7, $c4, $f1, $a1, $32, $3b, $20  ; .............2;
x130: db $4a, $0b, $a4, $e9, $1c, $3e, $a3, $a5, $53, $3a, $72, $ee, $b0, $7a, $fa, $36  ; J....>..S:r..z.6
x140: db $77, $a7, $44, $08, $2c, $2d, $28, $e4, $d6, $3c, $d5, $d8, $e2, $fb, $0d, $1f  ; w.D.,-(..<......
x150: db $ba, $19, $22, $c9, $41, $b6, $8b, $ad, $78, $84, $1a, $5d, $35, $04, $43, $e7  ; ..".A...x..]5.C.
x160: db $25, $64, $ac, $15, $50, $30, $07, $52, $1e, $11, $e1, $f9, $f6, $e5, $0e, $67  ; %d..P0.R.......g
x170: db $6b, $a6, $3a, $65, $37, $5c, $9d, $e6, $fc, $69, $99, $60, $05, $cf, $d0, $1d  ; k.:e7\...i.`....
x180: db $54, $f7, $f4, $f2, $3f, $82, $cb, $75, $97, $f3, $46, $95, $40, $4b, $8c, $a8  ; T...?..u..F.@K..
x190: db $e8, $6d, $7e, $ef, $63, $03, $42, $2e, $62, $92, $dc, $8f, $1b, $61, $2f, $88  ; .m~.c.B.b....a/.
x1a0: db $33, $b8, $0f, $02, $58, $b2, $06, $db, $de, $b3, $5e, $6e, $6a, $14, $57, $c1  ; 3...X.....^nj.W.
x1b0: db $fe, $bb, $49, $55, $7b, $91, $9b, $38, $b9, $aa, $7c, $5b, $9a, $eb, $c5, $4e  ; ..IU{..8..|[...N
x1c0: db $c6, $70, $ae, $48, $3d, $76, $b4, $89, $74, $ce, $ca, $fd, $cd, $d7, $81, $71  ; .p.H=v..t......q
x1d0: db $5f, $ec, $e3, $dd, $c7, $98, $26, $29, $45, $83, $5a, $93, $51, $80, $31, $23  ; _.....&)E.Z.Q.1#
x1e0: db $bd, $b5, $16, $73, $ea, $e0, $8e, $af, $ab, $18, $bf, $4f, $bc, $7d, $a2, $87  ; ...s.......O.}..
x1f0: db $b1, $6f, $7f, $8d, $f0, $f5, $66, $79, $56, $9f, $01, $0a, $d2, $34, $9e, $00  ; .o....fyV....4..

x200:
    #d tiles($incbin("out/font-bios.img.bin"))

main:
    mov a, [CART.HEADER]
    nei a, CART.MAGIC
    jmp CART.MAIN

    lxi de, DISP.ADDR
    mvix [de], DISP.GFXOFF | DISP.LORES | DISP.OBJON | DISP.OBJLG | DISP.ATBON
    calt SCRCLR
    calt OBJCLR
    calt TILECLR
    lxi hl, x814
    lxi bc, $0002
    mviw [$ffef], $0a
.x71a:
    ldax [hl+]
    calt TILETEXT
    inr b
    ldax [hl+]
    calt TILETEXT
    inr c
    inr c
    dcr b
    offi c, $0f
    jr .x72a
    inr b
    inr b
    mvi c, $00
.x72a:
    dcrw [$ffef]
    jr .x71a
    lxi de, $3201
    mvi c, $04
.x732:
    mvi a, $02
.x734:
    stax [de]
    adi e, $04
    aci d, $00
    inr a
    eqi a, $0f
    jr .x734
    dcr c
    jr .x732
    lxi de, $3200
    mvi c, $81
.x746:
    calt RANDINT
    ani a, $fe
    stax [de+]
    inx de
    dcr c
    jr .x746
    lxi hl, $3028
    lxi bc, $0104
    calf calf082a
    lxi hl, $3038
    mvi c, $05
    calf calf082a
    mvi a, DISP.GFXOFF | DISP.LORES | DISP.OBJON | DISP.OBJLG
    mov [DISP.ADDR], a
    lxi de, $3000
    mvi c, $40
.x767:
    calt RANDINT
    ani a, $07
    stax [de+]
    calt RANDINT
    oni a, $01
    mvi a, $01
    mvi a, $ff
    stax [de+]
    inx de
    inx de
    dcr c
    jr .x767
    lxi hl, x7f4
    lxi de, TILE.BEGIN
    calt TILECOPY
.reset_bg:
    mvi b, $00
.next_bg:
    mov [BGPAL.ADDR], b
    mviw [$fff0], $32
.x787:
    calt VBLNEXT
    lxi de, OBJ.BEGIN
    mvi c, $40
.x78d:
    push de
    sui d, $02
    ldax [de]
    lxi hl, x7ea
    add l, a
    aci h, $00
    pop de
    ldax [de]
    addx [hl]
    ani a, $fe
    stax [de+]
    inx de
    inx hl
    inx hl
    ldax [de]
    addx [hl]
    ani a, $fe
    stax [de+]
    inx de
    dcr c
    jre .x78d
    lxi de, $3000
    mvi c, $40
.x7b5:
    calt RANDINT
    lti a, $0d
    jr .x7bf
    ldax [de+]
    addx [de-]
    ani a, $07
    stax [de]
.x7bf:
    inx de
    calt RANDINT
    lti a, $04
    jr .x7c9
    mvi a, $00
    subx [de]
    stax [de]
.x7c9:
    inx de
    inx de
    inx de
    dcr c
    jr .x7b5
    calt VBLNEXT
    calt VBLNEXT
    neiw [$ffd7], $ff
    jr .x7de
    mviw [$ffd7], $ff
.x7d7:
    neiw [$ffd7], $ff
    jr .x7d7
    mviw [$ffd7], $ff
.x7de:
    dcrw [$fff0]
    jre .x787
    inr b
    eqi b, $10
    jre .next_bg
    jre .reset_bg

x7ea:
    db $00, $02, $02, $02, $00, $fe, $fe, $fe, $00, $02
x7f4:
    #d tiles($incbin("out/balloon.img.bin"))
x814:
    #d "VIDEO GAME"
x81e:
    #d "TEST DISPLAY"

calf082a:
    mov a, l
    stax [de+]
    mvi a, $0f
    stax [de+]
    mov a, h
    stax [de+]
    adi h, $10
    mov a, b
    stax [de+]
    inr b
    dcr c
    jr calf082a
    ret

jmp083a:
    push va
    push bc
    mvi v, $ff
    ldaw [$ffda]
    ani a, $07
    shal
    table
    jb
    dw .x858
    dw .x86e
    dw .x87c
    dw .x88d
    dw .x89b
    dw .x8aa
    dw .x8bb
    dw .x8bb

.x858:
    mvi a, $f9
    mov tm0, a
    mvi a, $00
    mov tm1, a
    stm
    mvi a, $7d

.x863:
    mov pa, a
    inrw [$ffda]

.x867:
    pop bc
    pop va
    ei
    reti

.x86e:
    mov a, pb
    staw [$ffd6]
    oriw [$ffd6], $3f
    ori a, $c0
    staw [$ffd5]
    mvi a, $bf
    jr .x863

.x87c:
    mov a, pb
    shar
    shar
    ori a, $cf
    anaw [$ffd6]
    staw [$ffd6]
    mvi a, $df
    jre .x863

.x88d:
    mov a, pb
    calt SR4A
    ori a, $f3
    anaw [$ffd6]
    staw [$ffd3]
    mvi a, $ee
    jre .x863

.x89b:
    mov a, pb
    staw [$ffd6]
    oriw [$ffd6], $3f
    ori a, $c0
    staw [$ffd4]
    mvi a, $f7
    jre .x863

.x8aa:
    mov a, pb
    shar
    shar
    ori a, $cf
    anaw [$ffd6]
    staw [$ffd6]
    mvi a, $fb
    jre .x863

.x8bb:
    ori mk, $02
    mov a, pb
    calt SR4A
    ori a, $f3
    anaw [$ffd6]
    staw [$ffd2]
    mvi a, $ff
    mov pa, a
    aniw [$ffda], $f8
    bit 4, [$ffda]
    jre .x8fe
    ldaw [$ffd2]
    anaw [$ffd3]
    ori a, $03
    eqi a, $ff
    jr .x8e4
    mviw [$ffd7], $ff
    oriw [$ffda], $08
    jr .x8fe
.x8e4:
    bit 3, [$ffda]
    jr .x8fe
    mvi b, $0b
    ldaw [$ffd3]
.x8eb:
    mvi c, $05
.x8ed:
    shal
    skc
    jr .x8f8
    dcr b
    dcr c
    jr .x8ed
    ldaw [$ffd2]
    jr .x8eb
.x8f8:
    mov a, b
    staw [$ffd7]
    aniw [$ffda], $f7
.x8fe:
    bit 5, [$ffda]
    jre .x867
    ldaw [$ffd5]
    mov c, a
    ldaw [$ffd4]
    calf calf0922
    staw [$ffd8]
    ldaw [$ffd5]
    mov c, a
    ldaw [$ffd4]
    shcr
    shcr
    shcr
    shar
    shar
    shar
    calf calf0922
    staw [$ffd9]
    jre .x867

calf0922:
    ori a, $f8
    shcr
    ral
    shcr
    ral
    oni c, $01
    ani a, $df
    staw [$ffd6]
    oriw [$ffd6], $0f
    ani a, $0f
    table
    jr .x94a
    db $f0
    db $f0
    db $f0
    db $f7
    db $f0
    db $f0
    db $f1
    db $f8
    db $f0
    db $f5
    db $f0
    db $f6
    db $f3
    db $f4
    db $f2
    db $f0
.x94a:
    mov a, c
    anaw [$ffd6]
    xri a, $f0
    ret

jmp0951:
    push va
    mvi v, $ff
.x955:
    xri mk, $20
    offi mk, $20
    jre .x989
    offi pc, $01
    jre .x984
    di
    ani pc, $f7
    push hl
    lxi hl, $3600
    ori pc, $08
.x96f:
    skit f2
    jr .x96f
    skit f1
    nop
    calf calf0fb0
.x977:
    offi pc, $01
    jr .x977
    calf calf0fb0
    pop hl
    oriw [$ffda], $80
    jre .x955
.x984:
    pop va
    ei
    reti
.x989:
    mvi a, $bd
    mov tm0, a
    mvi a, $06
    mov tm1, a
    skit ft
    nop
    stm
    ani mk, $fd
    inrw [$ffdb]
    nop
    ldaw [$ffdc]
    inr a
    nop
    staw [$ffdc]
    oni a, $04
    jr .x984
    offi a, $02
    jr .x9c2
    oni a, $01
    jre .x984
    offi pc, $04
    jr .x9c1
    offi a, $f0
    jre .x984
    oniw [$ffdd], $f0
    jr .x9c1
    eqiw [$ffdd], $35
    jre .x984
    offiw [$ffde], $01
    jre .x984
.x9c1:
    inr a
.x9c2:
    adi a, $04
    daa
    staw [$ffdc]
    skc
    jre .x984
    ldaw [$ffdd]
    adi a, $01
    daa
    staw [$ffdd]
    gti a, $59
    jre .x984
    mviw [$ffdd], $00
    ldaw [$ffde]
    adi a, $01
    daa
    staw [$ffde]
    gti a, $59
    jre .x984
    mviw [$ffde], $00
    ldaw [$ffdf]
    adi a, $01
    daa
    lti a, $24
    mvi a, $00
    staw [$ffdf]
    jre .x984

vblnext:
    offi mk, $20
    jr vblnext
.x9f8:
    oni mk, $20
    jr .x9f8
    ret

vblexit:
    offi mk, $20
    jr vblexit
    ret

randint:
    inrw [$ffe4]
    nop
    addw [$ffe4]
    addw [$ffdd]
    add a, b
    add a, c
    add a, d
    add a, e
    add a, h
    add l, a
    mvi h, $01
    ldax [hl]
    ret

scrclr:
    lxi hl, SCR.BEGIN
    lxi de, SCR.BEGIN + 1

clr256:
    mvix [hl], $00
    mvi c, $fe
    block
    block
    ret

objclr:
    calt VBLNEXT
    lxi hl, OBJ.BEGIN
    lxi de, OBJ.BEGIN + 1
    jr clr256

calt0092:
    lxi hl, $30fb
    mvi b, $0f
.xa35:
    adi l, $07
    oni b, $08
    mvi h, $31
    push hl
    pop de
    mvix [de], $00
    inx de
    mvi c, $18
    block
    dcr b
    jr .xa35
    ret

tileclr:
    lxi hl, TILE.BEGIN
    lxi de, TILE.BEGIN + 1
    lxi bc, TILE.SIZE - 2
    mvix [hl], $00
.next:
    block
    dcr b
    jr .next
    ret

tiletext:
    push hl
    push de
    push bc
    mov l, a
    mov a, b
    shar
    mov d, a
    adi d, $20
    mov a, c
    calt SL4A
    mov e, a
    offi b, $01
    adi e, $02
    mov a, l
    push va
    suinb a, $20
    jr .xa82
    gti a, $5f
    jr .xa84
    gti a, $7f
    jr .xa82
    lti a, $c0
    jr .xa82
    sui a, $20
    jr .xa84
.xa82:
    mvi a, $00
.xa84:
    mov b, a
    mvi l, $00
    offi a, $10
    mvi l, $02
    calt SL4A
    add l, a
    mov a, b
    mvi h, $02
    calt SR4A
    shar
    add h, a
    mvi b, $03
.xa98:
    mvi c, $01
    block
    adi e, $02
    adinc l, $02
    adi h, $01
    dcr b
    jr .xa98
    pop va
    pop bc
    pop de
    pop hl
    ret

calt0096:
    push bc
    push hl
    mov a, d
    mov h, a
    mov a, e
    adi a, $1f
    mov l, a
    mvi b, $0f
.xabb:
    ldax [de]
    mov c, a
    ldax [hl]
    push bc
    mvi b, $07
.xac2:
    ral
    rcr
    dcr b
    jr .xac2
    ral
    stax [hl-]
    mov a, c
    stax [de+]
    pop bc
    dcr b
    jr .xabb
    adi e, $10
    aci d, $00
    jre jmp0b14

calt0098:
    push bc
    push hl
    mov a, d
    mov h, a
    mov a, e
    mov l, a
    mvi b, $03
.xae3:
    adi l, $1f
    mvi a, $00
    mvi c, $07
.xaea:
    rld
    sui l, $04
    dcr c
    jr .xaea
    dcr b
    jr .xae3
    jr jmp0b0e

calt009a:
    push bc
    push hl
    mov a, d
    mov h, a
    mov a, e
    mov l, a
    mvi b, $03
.xafe:
    mvi a, $00
    mvi c, $07
.xb02:
    rrd
    adi l, $04
    dcr c
    jr .xb02
    sui l, $1f
    dcr b
    jr .xafe

jmp0b0e:
    adi e, $20
    aci d, $00

jmp0b14:
    pop hl
    pop bc
    ret

calt009e:
    push bc
    push hl
    adi e, $1f
    mvi b, $07
.xb22:
    mvi h, $00
    mvi c, $03
.xb26:
    mov a, h
    mov l, a
    ldax [de]
    ani a, $88
    shar
    shar
    shar
    mov h, a
    ldax [de]
    shal
    ani a, $ee
    ora a, l
    stax [de-]
    dcr c
    jr .xb26
    dcr b
    jr .xb22
    adi e, $21
    aci d, $00
    jre jmp0b14

calt009c:
    push bc
    push hl
    mvi b, $07
.xb4c:
    mvi h, $00
    mvi c, $03
.xb50:
    mov a, h
    mov l, a
    ldax [de]
    ani a, $11
    shal
    shal
    shal
    mov h, a
    ldax [de]
    shar
    ani a, $77
    ora a, l
    stax [de+]
    dcr c
    jr .xb50
    dcr b
    jr .xb4c
    jre jmp0b14

calt00a0:
    push bc
    push hl
    mov a, d
    mov h, a
    mov a, e
    mov l, a
    mvi b, $1f
.xb74:
    mvi a, $00
    rld
    mov c, a
    ldax [hl]
    ora a, c
    stax [hl+]
    dcr b
    jr .xb74
    sui l, $04
    sbi h, $00
    mvi b, $03
.xb87:
    mvi c, $03
.xb89:
    ldax [hl]
    ex
    ldax [de]
    stax [hl+]
    ex
    stax [de+]
    dcr c
    jr .xb89
    sui l, $08
    sbi h, $00
    dcr b
    jr .xb87
    adi e, $10
    aci d, $00
    jre jmp0b14

calt00a2:
    push bc
    push hl
    mov a, d
    mov h, a
    mov a, e
    mov l, a
    mvi a, $1f
.xbab:
    mov d, a
    rrd
    ex
    ldax [hl]
    mvi b, $03
.xbb2:
    shar
    rcl
    dcr b
    jr .xbb2
    ex
    mvi b, $03
.xbbb:
    shar
    rcl
    dcr b
    jr .xbbb
    mov a, c
    stax [hl+]
    mov a, d
    dcr a
    jr .xbab
    ldax [hl-]
    mov a, h
    mov d, a
    mvi b, $07
.xbcb:
    mov a, l
    sui a, $03
    mov e, a
    mvi c, $01
.xbd1:
    ldax [hl]
    ex
    ldax [de]
    stax [hl-]
    ex
    stax [de+]
    dcr c
    jr .xbd1
    sui l, $02
    dcr b
    jr .xbcb
    sui e, $02
    jre jmp0b0e

calt00a4:
    oriw [$fff0], $01
    jr jmp0bea

calt00a6:
    aniw [$fff0], $fe

jmp0bea:
    push bc
    push hl
    lxi hl, $ffe7
    mov a, e
    staw [$ffec]
    mviw [$ffef], $01
.xbf7:
    mviw [$ffed], $01
.xbfa:
    mviw [$ffee], $01
.xbfd:
    ldaw [$ffed]
    mov b, a
    ldaw [$ffee]
    mov c, a
    mviw [$ffeb], $03
.xc06:
    calf calf0cab
    ldax [de]
    stax [hl+]
    calf calf0cba
    dcrw [$ffeb]
    jr .xc06
    sui l, $04
    bit 0, [$fff0]
    calf calf0cc4
    calf calf0cba
    mviw [$ffeb], $03
.xc1b:
    calf calf0cab
    ldax [hl+]
    stax [de]
    calf calf0cba
    dcrw [$ffeb]
    jr .xc1b
    sui l, $04
    dcrw [$ffee]
    jre .xbfd
    dcrw [$ffed]
    jre .xbfa
    ldaw [$ffec]
    adi a, $04
    staw [$ffec]
    dcrw [$ffef]
    jre .xbf7
    ldaw [$ffec]
    sui a, $08
    mov e, a
    mviw [$ffeb], $03
.xc41:
    mviw [$ffec], $03
.xc44:
    lxi hl, $ffea
    mviw [$ffed], $01
    bit 0, [$fff0]
    adi e, $04
.xc4f:
    ldax [de]
    mov c, a
    mviw [$ffee], $01
.xc54:
    mvi b, $03
.xc56:
    ldax [hl]
    bit 0, [$fff0]
    jr .xc5d
    shcl
    jr .xc5f
.xc5d:
    shcr
.xc5f:
    ral
    stax [hl-]
    dcr b
    jr .xc56
    adi l, $04
    dcrw [$ffee]
    jr .xc54
    adi e, $04
    bit 0, [$fff0]
    sui e, $08
    dcrw [$ffed]
    jre .xc4f
    bit 0, [$fff0]
    adi e, $0c
    mvi b, $01
.xc7d:
    sui e, $04
    ldax [hl-]
    ani a, $0f
    mov c, a
    ldax [hl-]
    shal
    shal
    shal
    shal
    add a, c
    stax [de]
    dcr b
    jr .xc7d
    adi e, $01
    dcrw [$ffec]
    jre .xc44
    adi e, $04
    dcrw [$ffeb]
    jre .xc41
    pop hl
    pop bc
    nei e, $00
    adi d, $01
    ret

calf0cab:
    ldaw [$ffec]
    mov e, a
    mov a, c
    shal
    shal
    shal
    add a, b
    add e, a
    ret

calf0cba:
    mov a, c
    ex
    mvi a, $03
    sub a, b
    mov c, a
    ex
    mov b, a
    ret

calf0cc4:
    mov a, b
    ex
    mvi a, $03
    sub a, c
    mov b, a
    ex
    mov c, a
    rets

calt008a:
    push bc
    mvi c, $1f
.xcd2:
    ldax [de]
    xri a, $ff
    stax [de+]
    dcr c
    jr .xcd2
    pop bc
    ret

calt00e4:
    push bc
    mvi b, $03
    calf calf0d0c
    push hl
    mov a, d
    mov h, a
    mov a, e
    sui a, $10
    mov l, a
    mvi c, $0f
    block
    mvi b, $03
.xcee:
    mvi a, $00
    mvi c, $03
.xcf2:
    rrd
    adi l, $04
    dcr c
    jr .xcf2
    sui l, $0f
    dcr b
    jr .xcee
    pop hl
    pop bc
    ret

calt00e2:
    push bc
    mvi b, $07
    calf calf0d0c
    pop bc
    ret

calf0d0c:
    mvi c, $01
    block
    ldax [hl-]
    ldax [hl-]
    ldax [hl]
    shar
    ani a, $77
    stax [de+]
    ldax [hl+]
    shal
    shal
    shal
    ani a, $88
    mov c, a
    ldax [hl+]
    shar
    ani a, $77
    ora a, c
    stax [de+]
    dcr b
    jr calf0d0c
    ret

calt00b2:
    oni h, $80
    jr .xd3c
    calt CALT00B4
    oni d, $80
    jr .xd45
    offi h, $80
    jr .xd45
.xd39:
    stc
    ret
.xd3c:
    calt CALT00B4
    offi d, $80
    jr .xd45
    offi h, $80
    jr .xd39
.xd45:
    clc
    ret

calt00b4:
    mov a, e
    add l, a
    mov a, d
    adc h, a
    ret

calt00b6:
    oni h, $80
    jr .xd5f
    calt CALT00B8
    offi d, $80
    jr .xd68
    offi h, $80
    jr .xd68
.xd5c:
    stc
    ret
.xd5f:
    calt CALT00B8
    oni d, $80
    jr .xd68
    offi h, $80
    jr .xd5c
.xd68:
    clc
    ret

calt00b8:
    mov a, e
    sub l, a
    mov a, d
    sbb h, a
    ret

calt00ba:
    calf calf0d83
    calt CALT00BC
    offi h, $80
    stc
    offiw [$ffeb], $01
    calt NEGHL
    offiw [$ffeb], $80
    calt NEGDE
    ret

calf0d83:
    mviw [$ffeb], $00
    oni d, $80
    jr .xd8e
    calt NEGDE
    mviw [$ffeb], $81
.xd8e:
    oni h, $80
    ret
    calt NEGHL
    inrw [$ffeb]
    ret

calt00bc:
    push bc
    shld [$ffe7]
    mviw [$ffe9], $00
    mviw [$ffea], $00
    clc
    mvi b, $10
.xda6:
    lxi hl, $ffea
    mvi c, $03
.xdab:
    ldax [hl]
    rar
    stax [hl-]
    dcr c
    jr .xdab
    skc
    jr .xdc0
    ldaw [$ffe9]
    add a, e
    staw [$ffe9]
    ldaw [$ffea]
    adc a, d
    staw [$ffea]
.xdc0:
    dcr b
    jr .xda6
    lhld [$ffe7]
    clc
    ldaw [$ffe9]
    oraw [$ffea]
    skz
    stc
    pop bc
    ret

calt00be:
    calf calf0d83
    calt CALT00C0
    offiw [$ffeb], $01
    calt NEGHL
    offiw [$ffeb], $80
    calt NEGDE
    ret

calt00c0:
    push bc
    shld [$ffe7]
    mviw [$ffe9], $00
    mviw [$ffea], $00
    mvi b, $0f
.xdee:
    mvi c, $03
    calf calf0e24
    ldaw [$ffe9]
    sub a, e
    mov l, a
    ldaw [$ffea]
    sbb a, d
    mov h, a
    skc
    jr .xe02
    clc
    jr .xe08
.xe02:
    shld [$ffe9]
    stc
.xe08:
    dcr b
    jr .xdee
    mvi c, $01
    calf calf0e24
    mov a, e
    ora a, d
    skz
    jr .xe17
    stc
    jr .xe1d
.xe17:
    clc
    lded [$ffe9]
.xe1d:
    lhld [$ffe7]
    pop bc
    ret

calf0e24:
    lxi hl, $ffe7
.xe27:
    ldax [hl]
    ral
    stax [hl+]
    dcr c
    jr .xe27
    ret

calt00c8:
    push bc
    jr jmp0e3b

calt00c6:
    push bc
    oni h, $80
    jr jmp0e3b
    calt NEGHL
    mvi c, $80
    jr jmp0e3d

jmp0e3b:
    mvi c, $00

jmp0e3d:
    sded [$ffeb]
    mvi b, $04
.xe43:
    lxi de, $000a
    calt CALT00C0
    push de
    dcr b
    jr .xe43
    lded [$ffeb]
    mvi a, $20
    stax [de+]
    mvi b, $04
.xe54:
    pop va
    offi c, $01
    jr .xe76
    oni a, $ff
    jr .xe6a
    oni c, $80
    jr .xe73
    dcx de
    push va
    mvi a, $2d
    stax [de+]
    pop va
    jr .xe73
.xe6a:
    mvi a, $20
    eqi b, $00
    jr .xe78
    stc
    jr .xe78
.xe73:
    ori c, $01
.xe76:
    adi a, $30
.xe78:
    stax [de+]
    dcr b
    jre .xe54
    pop bc
    mvi v, $ff
    ret

calt00c2:
    mvi c, $00
    clc
    mvi b, $08
.xe87:
    skc
    jr .xe8d
    mov a, h
    add c, a
.xe8d:
    rcr
    mov a, l
    rar
    mov l, a
    dcr b
    jr .xe87
    mov a, c
    mov h, a
    ret

calt00c4:
    mvi c, $00
    mvi b, $07
.xe9c:
    mov a, h
    ral
    mov h, a
    rcl
    mov a, l
    lta c, a
    jr .xea9
    clc
    jr .xead
.xea9:
    sub c, a
    stc
.xead:
    dcr b
    jr .xe9c
    mov a, h
    ral
    mov h, a
    mov a, c
    mov l, a
    ret

tilecopy:
    push bc
    mvi c, $1f
    block
    pop bc
    ret

calt00d4:
    push bc
    mviw [$ffeb], $07
.xec3:
    calf calf0ed7
    ldaw [$ffe9]
    staw [$ffe7]
    ldaw [$ffea]
    staw [$ffe8]
    calf calf0ed7
    calf calf0f2d
    dcrw [$ffeb]
    jr .xec3
    pop bc
    ret

calf0ed7:
    mviw [$ffe9], $00
    mviw [$ffea], $00
    ldax [hl]
    eqi a, $ff
    jr .xee7
    staw [$ffe9]
    staw [$ffea]
    inx hl
    ret
.xee7:
    calt SR4A
    mov c, a
.xee9:
    dcr c
    jr .xeec
    jr .xef1
.xeec:
    stc
    calf calf0f55
    jr .xee9
.xef1:
    ldax [hl+]
    ani a, $0f
    mov c, a
.xef5:
    dcr c
    jr .xef8
    ret
.xef8:
    clc
    calf calf0f55
    jr .xef5
    ret

calt00d8:
    push bc
    mviw [$ffeb], $07
.xf03:
    mvi a, $00
    staw [$ffe7]
    staw [$ffe8]
    staw [$ffe9]
    staw [$ffea]
    ldax [hl]
    calt SR4A
    mov c, a
.xf10:
    dcr c
    jr .xf13
    jr .xf18
.xf13:
    stc
    calf calf0f48
    jr .xf10
.xf18:
    ldax [hl+]
    ani a, $0f
    mov c, a
.xf1c:
    dcr c
    jr .xf1f
    jr .xf24
.xf1f:
    stc
    calf calf0f55
    jr .xf1c
.xf24:
    calf calf0f2d
    dcrw [$ffeb]
    jre .xf03
    pop bc
    ret

calf0f2d:
    push hl
    mviw [$ffec], $03
.xf32:
    lxi hl, $ffe7
    rld
    inx hl
    rld
    calt SL4A
    inx hl
    rld
    inx hl
    rld
    stax [de+]
    dcrw [$ffec]
    jr .xf32
    pop hl
    ret

calf0f48:
    ldaw [$ffe7]
    ral
    staw [$ffe7]
    ldaw [$ffe8]
    ral
    staw [$ffe8]
    ret

calf0f55:
    ldaw [$ffe9]
    ral
    staw [$ffe9]
    ldaw [$ffea]
    ral
    staw [$ffea]
    ret

sl4a:
    shal
    shal
    shal
    shal
    ret

sr4a:
    shar
    shar
    shar
    shar
    ret

calt00e0:
    push bc
    mviw [$ffe7], $07
.xf79:
    ldax [hl+]
    mov c, a
    mvi b, $03
.xf7d:
    mvi a, $00
    shcl
    sknc
    mvi a, $cc
    shcl
    sknc
    ori a, $33
    stax [de+]
    dcr b
    jr .xf7d
    dcrw [$ffe7]
    jr .xf79
    pop bc
    ret

calt00d6:
    push de
    calt CALT00D4
    pop de
    calt CALT00A6
    ret

calt00da:
    push de
    calt CALT00D8
    pop de
    calt CALT0096
    ret

calt00dc:
    push de
    calt CALT00D8
    pop de
    calt CALT00A6
    ret

calt00de:
    push de
    calt CALT00D8
    pop de
    calt CALT00A4
    ret

calf0fb0:
    mvi a, $28
.xfb2:
    mvix [hl], $02
.xfb4:
    skit f1
    jr .xfb4
    mvix [hl], $80
.xfb9:
    skit f1
    jr .xfb9
    mvix [hl], $35
.xfbe:
    skit f1
    jr .xfbe
    mvix [hl], $15
.xfc3:
    skit f2
    jr .xfc3
    dcr a
    offi a, $03
    jr .xfc3
    mvix [hl], $02
.xfcc:
    skit f1
    jr .xfcc
    mvix [hl], $80
.xfd1:
    skit f1
    jr .xfd1
    mvix [hl], $4f
.xfd6:
    skit f1
    jr .xfd6
    mvix [hl], $15
.xfdb:
    skit f2
    jr .xfdb
    dcr a
    nei a, $00
    jr .xfe7
    offi a, $03
    jr .xfdb
    jre .xfb2
.xfe7:
    mvix [hl], $00
.xfe9:
    oni pc, $01
    jr .xfe9
.xfed:
    skit f2
    jr .xfed
.xff0:
    skit f2
    jr .xff0
    ret

    #d pad_to($1000)

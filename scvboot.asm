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

reset:
    di
    jr x013
    db $ff

int0:
    jmp $fff1
    db $ff

intt:
    jmp $fff4
    db $ff, $ff, $ff, $ff, $ff

int1:
    jmp $fff7

x013:
    lxi bc, $5b90
x016:
    dcr c
    jr x016
    dcr b
    jr x016
    mvi v, $ff
    jre x043
    db $ff, $ff

int2:
    jmp $fffa

int_handlers:
.int0:
    ei
    reti
.intt:
    jmp x83a
.int1:
    ei
    reti
.int2:
    jmp x951
.ints:
    ei
    reti
.end:

x032:
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff

ints:
    jmp $fffd

x043:
    mvi a, $f7
    mov pc, a
    mvi a, $ff
    mov mc, a
    mov pa, a
    mov mb, a
    mvi a, $00
    lxi hl, $3400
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
    db $ff

calt:
    dw calt09f4
    dw calt09fd
    dw calt0a02
    dw calt0f62
    dw calt0f6b
    dw calt0cce
    dw calt0a1b
    dw calt0a28
    dw calt0a4a
    dw calt0a30
    dw calt00ca
    dw calt0aaf
    dw calt0ad9
    dw calt0af4
    dw calt0b46
    dw calt0b19
    dw calt0b6a
    dw calt0ba1
    dw calt0be3
    dw calt0be7
    dw calt0a59
    dw calt00e6
    dw calt00f2
    dw calt00ea
    dw calt00f6
    dw calt0d2c
    dw calt0d48
    dw calt0d4f
    dw calt0d6b
    dw calt0d72
    dw calt0d96
    dw calt0dd4
    dw calt0de0
    dw calt0e81
    dw calt0e98
    dw calt0e31
    dw calt0e2e

calt00ca:
    ldax [hl+]
    lti a, $0a
    rets
    shal
x0d0:
    table
    jb
    dw xeb6
    dw xebe
    dw xf94
    dw xefe
    dw xf9b
    dw xfa2
    dw xfa9
    dw xf74
    dw xd03
    dw xcdb
calt00e6:
    oni h, $80
    ret
calt00ea:
    xri l, $ff
    xri h, $ff
    inx hl
    ret
calt00f2:
    oni d, $80
    ret
calt00f6:
    xri e, $ff
    xri d, $ff
    inx de
    ret

    db $ff, $ff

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
    mov a, [$8000]
    nei a, "H"
    jmp $8001
    lxi de, $3400
    mvix [de], $3a
    calt $008c
    calt $008e
    calt $0090
    lxi hl, x814
    lxi bc, $0002
    mviw [$ffef], $0a
x71a:
    ldax [hl+]
    calt $00a8
    inr b
    ldax [hl+]
    calt $00a8
    inr c
    inr c
    dcr b
    offi c, $0f
    jr x72a
    inr b
    inr b
    mvi c, $00
x72a:
    dcrw [$ffef]
    jr x71a
    lxi de, $3201
    mvi c, $04
x732:
    mvi a, $02
x734:
    stax [de]
    adi e, $04
    aci d, $00
    inr a
    eqi a, $0f
    jr x734
    dcr c
    jr x732
    lxi de, $3200
    mvi c, $81
x746:
    calt $0084
    ani a, $fe
    stax [de+]
    inx de
    dcr c
    jr x746
    lxi hl, $3028
    lxi bc, $0104
    calf x82a
    lxi hl, $3038
    mvi c, $05
    calf x82a
    mvi a, $32
    mov [$3400], a
    lxi de, $3000
    mvi c, $40
x767:
    calt $0084
    ani a, $07
    stax [de+]
    calt $0084
    oni a, $01
    mvi a, $01
    mvi a, $ff
    stax [de+]
    inx de
    inx de
    dcr c
    jr x767
    lxi hl, x7f4
    lxi de, $2000
    calt $00d2
x77e:
    mvi b, $00
x780:
    mov [$3401], b
    mviw [$fff0], $32
x787:
    calt $0080
    lxi de, $3200
    mvi c, $40
x78d:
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
    jre x78d
    lxi de, $3000
    mvi c, $40
x7b5:
    calt $0084
    lti a, $0d
    jr x7bf
    ldax [de+]
    addx [de-]
    ani a, $07
    stax [de]
x7bf:
    inx de
    calt $0084
    lti a, $04
    jr x7c9
    mvi a, $00
    subx [de]
    stax [de]
x7c9:
    inx de
    inx de
    inx de
    dcr c
    jr x7b5
    calt $0080
    calt $0080
    neiw [$ffd7], $ff
    jr x7de
    mviw [$ffd7], $ff
x7d7:
    neiw [$ffd7], $ff
    jr x7d7
    mviw [$ffd7], $ff
x7de:
    dcrw [$fff0]
    jre x787
    inr b
    eqi b, $10
    jre x780
    jre x77e

x7ea:
    db $00, $02, $02, $02, $00, $fe, $fe, $fe, $00, $02
x7f4:
    #d tiles($incbin("out/balloon.img.bin"))
x814:
    #d "VIDEO GAME"
x81e:
    #d "TEST DISPLAY"

x82a:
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
    jr x82a
    ret

x83a:
    push va
    push bc
    mvi v, $ff
    ldaw [$ffda]
    ani a, $07
    shal
    table
    jb
    dw x858
    dw x86e
    dw x87c
    dw x88d
    dw x89b
    dw x8aa
    dw x8bb
    dw x8bb

x858:
    mvi a, $f9
    mov tm0, a
    mvi a, $00
    mov tm1, a
    stm
    mvi a, $7d

x863:
    mov pa, a
    inrw [$ffda]

x867:
    pop bc
    pop va
    ei
    reti

x86e:
    mov a, pb
    staw [$ffd6]
    oriw [$ffd6], $3f
    ori a, $c0
    staw [$ffd5]
    mvi a, $bf
    jr x863

x87c:
    mov a, pb
    shar
    shar
    ori a, $cf
    anaw [$ffd6]
    staw [$ffd6]
    mvi a, $df
    jre x863

x88d:
    mov a, pb
    calt $0088
    ori a, $f3
    anaw [$ffd6]
    staw [$ffd3]
    mvi a, $ee
    jre x863

x89b:
    mov a, pb
    staw [$ffd6]
    oriw [$ffd6], $3f
    ori a, $c0
    staw [$ffd4]
    mvi a, $f7
    jre x863

x8aa:
    mov a, pb
    shar
    shar
    ori a, $cf
    anaw [$ffd6]
    staw [$ffd6]
    mvi a, $fb
    jre x863

x8bb:
    ori mk, $02
    mov a, pb
    calt $0088
    ori a, $f3
    anaw [$ffd6]
    staw [$ffd2]
    mvi a, $ff
    mov pa, a
    aniw [$ffda], $f8
    bit 4, [$ffda]
    jre x8fe
    ldaw [$ffd2]
    anaw [$ffd3]
    ori a, $03
    eqi a, $ff
    jr x8e4
    mviw [$ffd7], $ff
    oriw [$ffda], $08
    jr x8fe
x8e4:
    bit 3, [$ffda]
    jr x8fe
    mvi b, $0b
    ldaw [$ffd3]
x8eb:
    mvi c, $05
x8ed:
    shal
    skc
    jr x8f8
    dcr b
    dcr c
    jr x8ed
    ldaw [$ffd2]
    jr x8eb
x8f8:
    mov a, b
    staw [$ffd7]
    aniw [$ffda], $f7
x8fe:
    bit 5, [$ffda]
    jre x867
    ldaw [$ffd5]
    mov c, a
    ldaw [$ffd4]
    calf x922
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
    calf x922
    staw [$ffd9]
    jre x867
x922:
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
    jr x94a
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
x94a:
    mov a, c
    anaw [$ffd6]
    xri a, $f0
    ret

x951:
    push va
    mvi v, $ff
x955:
    xri mk, $20
    offi mk, $20
    jre x989
    offi pc, $01
    jre x984
    di
    ani pc, $f7
    push hl
    lxi hl, $3600
    ori pc, $08
x96f:
    skit f2
    jr x96f
    skit f1
    nop
    calf $0fb0
x977:
    offi pc, $01
    jr x977
    calf $0fb0
    pop hl
    oriw [$ffda], $80
    jre x955
x984:
    pop va
    ei
    reti
x989:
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
    jr x984
    offi a, $02
    jr x9c2
    oni a, $01
    jre x984
    offi pc, $04
    jr x9c1
    offi a, $f0
    jre x984
    oniw [$ffdd], $f0
    jr x9c1
    eqiw [$ffdd], $35
    jre x984
    offiw [$ffde], $01
    jre x984
x9c1:
    inr a
x9c2:
    adi a, $04
    daa
    staw [$ffdc]
    skc
    jre x984
    ldaw [$ffdd]
    adi a, $01
    daa
    staw [$ffdd]
    gti a, $59
    jre x984
    mviw [$ffdd], $00
    ldaw [$ffde]
    adi a, $01
    daa
    staw [$ffde]
    gti a, $59
    jre x984
    mviw [$ffde], $00
    ldaw [$ffdf]
    adi a, $01
    daa
    lti a, $24
    mvi a, $00
    staw [$ffdf]
    jre x984

calt09f4:
    db $64, $db, $20, $fc, $64, $cb, $20, $fc, $08
calt09fd:
    db $64, $db, $20
xa00:
    db $fc, $08
calt0a02:
    db $20, $e4, $00, $74, $c0, $e4, $74, $c0, $dd, $60, $c2, $60, $c3, $60
xa10:
    db $c4, $60, $c5, $60, $c6, $60, $47, $6e, $01, $2b, $08
calt0a1b:
    db $34, $00, $30, $24, $01
xa20:
    db $30, $4b, $00, $6b, $fe, $31, $31, $08
calt0a28:
    db $80, $34, $00, $32, $24, $01, $32, $f1
calt0a30:
    db $34, $fb, $30, $6a, $0f, $64, $47, $07, $64, $4a, $08, $6e, $31, $48, $3e, $48
xa40:
    db $2f, $4a, $00, $22, $6b, $18, $31, $52, $ec, $08
calt0a4a:
    db $34, $00, $20, $24, $01, $20
xa50:
    db $14, $fe, $0f, $4b, $00, $31, $52, $fd, $08
calt0a59:
    db $48, $3e, $48, $2e, $48, $1e, $1f
xa60:
    db $0a, $48, $35, $1c, $64, $44, $20, $0b, $83, $1d, $64, $5a, $01, $64, $45, $02
xa70:
    db $0f, $48, $0e, $36, $20, $cc, $27, $5f, $cb, $27, $7f, $c6, $37, $c0, $c3, $66
xa80:
    db $20, $c2, $69, $00, $1a, $6f, $00, $57, $10, $6f, $02, $83, $60, $47, $0a, $6e
xa90:
    db $02, $84, $48, $35, $60, $46, $6a, $03, $6b, $01, $31, $64, $45, $02, $64, $27
xaa0:
    db $02, $64, $46, $01, $52, $f2, $48, $0f, $48, $1f, $48, $2f, $48, $3f, $08
calt0aaf:
    db $48
xab0:
    db $1e, $48, $3e, $0c, $1e, $0d, $46, $1f, $1f, $6a, $0f, $2a, $1b, $2b, $48, $1e
xac0:
    db $6a, $07, $48, $30, $48, $33, $52, $fa, $48, $30, $3f, $0b, $3c, $48, $1f, $52
xad0:
    db $ea, $64, $45, $10, $64, $54, $00, $4e, $3b
calt0ad9:
    db $48, $1e, $48, $3e, $0c, $1e, $0d
xae0:
    db $1f, $6a, $03, $64, $47, $1f, $69, $00, $6b, $07, $48, $38, $64, $67, $04, $53
xaf0:
    db $f9, $52, $f0, $da
calt0af4:
    db $48, $1e, $48, $3e, $0c, $1e, $0d, $1f, $6a, $03, $69, $00
xb00:
    db $6b, $07, $48, $39, $64, $47, $04, $53, $f9, $64, $67, $1f, $52, $f0, $64, $45
xb10:
    db $20, $64, $54, $00, $48, $3f, $48, $1f, $08
calt0b19:
    db $48, $1e, $48, $3e, $64, $45, $1f
xb20:
    db $6a, $07, $6e, $00, $6b, $03, $0e, $1f, $2a, $07, $88, $48, $35, $48, $35, $48
xb30:
    db $35, $1e, $2a, $48, $34, $07, $ee, $60, $9f, $3e, $53, $ea, $52, $e4, $64, $45
xb40:
    db $21, $64, $54, $00, $4f, $ce
calt0b46:
    db $48, $1e, $48, $3e, $6a, $07, $6e, $00, $6b, $03
xb50:
    db $0e, $1f, $2a, $07, $11, $48, $34, $48, $34, $48, $34, $1e, $2a, $48, $35, $07
xb60:
    db $77, $60, $9f, $3c, $53, $ea, $52, $e4, $4f, $aa
calt0b6a:
    db $48, $1e, $48, $3e, $0c, $1e
xb70:
    db $0d, $1f, $6a, $1f, $69, $00, $48, $38, $1b, $2b, $60, $9b, $3d, $52, $f5, $64
xb80:
    db $67, $04, $64, $76, $00, $6a, $03, $6b, $03, $2b, $10, $2a, $3d, $10, $3c, $53
xb90:
    db $f8, $64, $67, $08, $64, $76, $00, $52, $ee, $64, $45, $10, $64, $54, $00, $4f
xba0:
    db $73
calt0ba1:
    db $48, $1e, $48, $3e, $0c, $1e, $0d, $1f, $69, $1f, $1c, $48, $39, $10, $2b
xbb0:
    db $6a, $03, $48, $35, $48, $32, $52, $fa, $10, $6a, $03, $48, $35, $48, $32, $52
xbc0:
    db $fa, $0b, $3d, $0c, $51, $e5, $2f, $0e, $1c, $6a, $07, $0f, $66, $03, $1d, $6b
xbd0:
    db $01, $2b, $10, $2a, $3f, $10, $3c, $53, $f8, $64, $67, $02, $52, $ed, $64, $65
xbe0:
    db $02, $4f, $2b
calt0be3:
    db $15, $f0, $01, $c3
calt0be7:
    db $05, $f0, $fe, $48, $1e, $48, $3e, $34, $e7
xbf0: db $ff, $0d, $38, $ec, $71, $ef, $01, $71, $ed, $01, $71, $ee, $01, $28, $ed, $1a  ; ..8.q..q..q..(..
xc00: db $28, $ee, $1b, $71, $eb, $03, $7c, $ab, $2a, $3d, $7c, $ba, $30, $eb, $f7, $64  ; (..q..|.*=|.0..d
xc10: db $67, $04, $58, $f0, $7c, $c4, $7c, $ba, $71, $eb, $03, $7c, $ab, $2d, $3a, $7c  ; g.X.|.|.q..|.-:|
xc20: db $ba, $30, $eb, $f7, $64, $67, $04, $30, $ee, $4f, $d2, $30, $ed, $4f, $cb, $28  ; .0..dg.0.O.0.O.(
xc30: db $ec, $46, $04, $38, $ec, $30, $ef, $4f, $be, $28, $ec, $66, $08, $1d, $71, $eb  ; .F.8.0.O.(.f..q.
xc40: db $03, $71, $ec, $03, $34, $ea, $ff, $71, $ed, $01, $58, $f0, $64, $45, $04, $2a  ; .q..4..q..X.dE.*
xc50: db $1b, $71, $ee, $01, $6a, $03, $2b, $58, $f0, $c3, $48, $36, $c2, $48, $37, $48  ; .q..j.+X..H6.H7H
xc60: db $30, $3f, $52, $f2, $64, $47, $04, $30, $ee, $ea, $64, $45, $04, $58, $f0, $64  ; 0?R.dG.0..dE.X.d
xc70: db $65, $08, $30, $ed, $4f, $d9, $58, $f0, $64, $45, $0c, $6a, $01, $64, $65, $04  ; e.0.O.X.dE.j.de.
xc80: db $2f, $07, $0f, $1b, $2f, $48, $34, $48, $34, $48, $34, $48, $34, $60, $c3, $3a  ; /.../H4H4H4H4`.:
xc90: db $52, $eb, $64, $45, $01, $30, $ec, $4f, $ab, $64, $45, $04, $30, $eb, $4f, $a1  ; R.dE.0.O.dE.0.O.
xca0: db $48, $3f, $48, $1f, $64, $6d, $00, $64, $44, $01, $08, $28, $ec, $1d, $0b, $48  ; H?H.dm.dD..(...H
xcb0: db $34, $48, $34, $48, $34, $60, $c2, $60, $45, $08, $0b, $10, $69, $03, $60, $e2  ; 4H4H4`.`E...i.`.
xcc0: db $1b, $10, $1a, $08, $0a, $10, $69, $03, $60, $e3, $1a, $10, $1b, $18
calt0cce:
    db $48, $1e
xcd0: db $6b, $1f, $2a, $16, $ff, $3c, $53, $fa, $48, $1f, $08

xcdb:
    db $48, $1e, $6a, $03, $7d  ; k.*..<S.H..H.j.}
xce0: db $0c, $48, $3e, $0c, $1e, $0d, $66, $10, $1f, $6b, $0f, $31, $6a, $03, $69, $00  ; .H>...f..k.1j.i.
xcf0: db $6b, $03, $48, $39, $64, $47, $04, $53, $f9, $64, $67, $0f, $52, $f0, $48, $3f  ; k.H9dG.S.dg.R.H?
xd00: db $48, $1f, $08

xd03:
    db $48, $1e, $6a, $07, $7d, $0c, $48, $1f, $08, $6b, $01, $31, $2f  ; H..H.j.}.H..k.1/
xd10: db $2f, $2b, $48, $35, $07, $77, $3c, $2d, $48, $34, $48, $34, $48, $34, $07, $88  ; /+H5.w<-H4H4H4..
xd20: db $1b, $2d, $48, $35, $07, $77, $60, $9b, $3c, $52, $e1, $08
calt0d2c:
    db $64, $4e, $80, $cc
xd30:
    db $9a, $64, $4c, $80, $d0, $64, $5e, $80, $cc, $48, $2b, $08, $9a, $64, $5c, $80
xd40:
    db $c4, $64, $5e, $80, $f4, $48, $2a, $08
calt0d48:
    db $0d, $60, $47, $0c, $60, $56, $08
calt0d4f:
    db $64
xd50:
    db $4e, $80, $cc, $9c, $64, $5c, $80, $d0, $64, $5e, $80, $cc, $48, $2b, $08, $9c
xd60:
    db $64, $4c, $80, $c4, $64, $5e, $80, $f4, $48, $2a, $08
calt0d6b:
    db $0d, $60, $67, $0c, $60
xd70:
    db $76, $08
calt0d72:
    db $7d, $83, $9e, $64, $5e, $80, $48, $2b, $55, $eb, $01, $97, $55, $eb
xd80:
    db $80, $98, $08, $71, $eb, $00, $64, $4c, $80, $c4, $98, $71, $eb, $81, $64, $4e
xd90:
    db $80, $08, $97, $20, $eb, $08
calt0d96:
    db $48, $1e, $70, $3e, $e7, $ff, $71, $e9, $00, $71
xda0:
    db $ea, $00, $48, $2a, $6a, $10, $34, $ea, $ff, $6b, $03, $2b, $48, $31, $3f, $53
xdb0:
    db $fa, $48, $0a, $cc, $28, $e9, $60, $c5, $38, $e9, $28, $ea, $60, $d4, $38, $ea
xdc0:
    db $52, $e4, $70, $3f, $e7, $ff, $48, $2a, $28, $e9, $74, $98, $ea, $48, $0c, $48
xdd0:
    db $2b, $48, $1f, $08
calt0dd4:
    db $7d, $83, $a0, $55, $eb, $01, $97, $55, $eb, $80, $98, $08
calt0de0:
    db $48, $1e, $70, $3e, $e7, $ff, $71, $e9, $00, $71, $ea, $00, $6a, $0f, $6b, $03
xdf0:
    db $7e, $24, $28, $e9, $60, $e5, $1f, $28, $ea, $60, $f4, $1e, $48, $0a, $c3, $48
xe00:
    db $2a, $c6, $70, $3e, $e9, $ff, $48, $2b, $52, $e4, $6b, $01, $7e, $24, $0d, $60
xe10:
    db $9c, $48, $0c, $c3, $48, $2b, $c6, $48, $2a, $70, $2f, $e9, $ff, $70, $3f, $e7
xe20:
    db $ff, $48, $1f, $08, $34, $e7, $ff, $2b, $48, $30, $3d, $53, $fa, $08
calt0e2e:
    db $48, $1e
xe30:
    db $ca
calt0e31:
    db $48, $1e, $64, $4e, $80, $c4, $97, $6b, $80, $c2, $6b, $00, $70, $2e, $eb
xe40:
    db $ff, $6a, $04, $24, $0a, $00, $a0, $48, $2e, $52, $f8, $70, $2f, $eb, $ff, $69
xe50:
    db $20, $3c, $6a, $04, $48, $0f, $64, $5b, $01, $dc, $47, $ff, $cd, $64, $4b, $80
xe60:
    db $d2, $23, $48, $0e, $69, $2d, $3c, $48, $0f, $c9, $69, $20, $64, $7a, $00, $c8
xe70:
    db $48, $2b, $c5, $64, $1b, $01, $46, $30, $3c, $52, $4f, $d8, $48, $1f, $68, $ff
xe80:
    db $08
calt0e81:
    db $6b, $00, $48, $2a, $6a, $08, $48, $0a, $c3, $0e, $60, $43, $48, $33, $0f
xe90:
    db $48, $31, $1f, $52, $f2, $0b, $1e, $08
calt0e98:
    db $6b, $00, $6a, $07, $0e, $48, $30, $1e
xea0:
    db $48, $32, $0f, $60, $3b, $c3, $48, $2a, $c4, $60, $63, $48, $2b, $52, $ed, $0e
xeb0:
    db $48, $30, $1e, $0b, $1f, $08
xeb6:
    db $48, $1e, $6b, $1f, $31, $48, $1f, $08
xebe:
    db $48, $1e
xec0:
    db $71, $eb, $07, $7e, $d7, $28, $e9, $38, $e7, $28, $ea, $38, $e8, $7e, $d7, $7f
xed0:
    db $2d, $30, $eb, $ef, $48, $1f, $08, $71, $e9, $00, $71, $ea, $00, $2b, $77, $ff
xee0:
    db $c6, $38, $e9, $38, $ea, $32, $08, $84, $1b, $53, $c1, $c5, $48, $2b, $7f, $55
xef0:
    db $f8, $2d, $07, $0f, $1b, $53, $c1, $08, $48, $2a, $7f, $55, $f8, $08
xefe:
    db $48, $1e
xf00:
    db $71, $eb, $07, $69, $00, $38, $e7, $38, $e8, $38, $e9, $38, $ea, $2b, $84, $1b
xf10:
    db $53, $c1, $c5, $48, $2b, $7f, $48, $f8, $2d, $07, $0f, $1b, $53, $c1, $c5, $48
xf20:
    db $2b, $7f, $55, $f8, $7f, $2d, $30, $eb, $4f, $d9, $48, $1f, $08, $48, $3e, $71
xf30:
    db $ec, $03, $34, $e7, $ff, $48, $38, $32, $48, $38, $83, $32, $48, $38, $32, $48
xf40:
    db $38, $3c, $30, $ec, $ed, $48, $3f, $08, $28, $e7, $48, $30, $38, $e7, $28, $e8
xf50:
    db $48, $30, $38, $e8, $08, $28, $e9, $48, $30, $38, $e9, $28, $ea, $48, $30, $38
xf60:
    db $ea, $08
calt0f62:
    db $48, $34, $48, $34, $48, $34, $48, $34, $08
calt0f6b:
    db $48, $35, $48, $35, $48
xf70:
    db $35, $48, $35, $08
xf74:
    db $48, $1e, $71, $e7, $07, $2d, $1b, $6a, $03, $69, $00, $48
xf80:
    db $36, $48, $1a, $69, $cc, $48, $36, $48, $1a, $17, $33, $3c, $52, $ef, $30, $e7
xf90:
    db $e8, $48, $1f, $08
xf94:
    db $48, $2e, $aa, $48, $2f, $93, $08
xf9b:
    db $48, $2e, $ac, $48, $2f
xfa0:
    db $8b, $08
xfa2:
    db $48, $2e, $ac, $48, $2f, $93, $08
xfa9:
    db $48, $2e, $ac, $48, $2f, $92, $08
xfb0:
    db $69, $28, $4b, $02, $48, $02, $fd, $4b, $80, $48, $02, $fd, $4b, $35, $48, $02
xfc0:
    db $fd, $4b, $15, $48, $03, $fd, $51, $57, $03, $f9, $4b, $02, $48, $02, $fd, $4b
xfd0:
    db $80, $48, $02, $fd, $4b, $4f, $48, $02, $fd, $4b, $15, $48, $03, $fd, $51, $67
xfe0:
    db $00, $c5, $57, $03, $f6, $4f, $cb, $4b, $00, $64, $ca, $01, $fc, $48, $03, $fd
xff0:
    db $48, $03, $fd, $08
xff4:
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff

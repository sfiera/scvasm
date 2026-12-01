#subruledef pd7801_r {
    v => 0`3
    a => 1`3
    b => 2`3
    c => 3`3
    d => 4`3
    e => 5`3
    h => 6`3
    l => 7`3
}

#subruledef pd7801_r1 {
    b => 2`3
    c => 3`3
    d => 4`3
    e => 5`3
    h => 6`3
    l => 7`3
}

#subruledef pd7801_r2 {
    a => 1`3
    b => 2`3
    c => 3`3
}

#subruledef pd7801_r3 {
    v => 0`3
    b => 2`3
    c => 3`3
    d => 4`3
    e => 5`3
    h => 6`3
    l => 7`3
}

#subruledef pd7801_sr {
    pa  => 0`4
    pb  => 1`4
    pc  => 2`4
    mk  => 3`4
    mb  => 4`4
    mc  => 5`4
    tm0 => 6`4
    tm1 => 7`4
    s   => 8`4
    tmm => 9`4
}

#subruledef pd7801_sr2 {
    pa  => 0`2
    pb  => 1`2
    pc  => 2`2
    mk  => 3`2
}

#subruledef pd7801_rp {
    sp => 0`4
    bc => 1`4
    de => 2`4
    hl => 3`4
}

#subruledef pd7801_rp1 {
    va => 0`4
    bc => 1`4
    de => 2`4
    hl => 3`4
}

#subruledef pd7801_rpa {
    bc  => 1`3
    de  => 2`3
    hl  => 3`3
    de+ => 4`3
    hl+ => 5`3
    de- => 6`3
    hl- => 7`3
}

#subruledef pd7801_wa {
    {addr: i16} => {
        $assert(addr >= $FF00)
        addr[7:0]
    }
}

#subruledef pd7801_f {
    f0 => 0`4
    ft => 1`4
    f1 => 2`4
    f2 => 3`4
    fs => 4`4
}

#subruledef pd7801_jr_reladdr {
    {addr: i16} => {
        reladdr = addr - $ - 1
        $assert(reladdr <= $1f)
        $assert(reladdr >= -$20)
        reladdr`6
    }
}

#subruledef pd7801_jre_reladdr {
    {addr: i16} => {
        reladdr = addr - $ - 2
        $assert(reladdr <= $ff)
        $assert(reladdr >= -$ff)
        (reladdr >= 0 ? %0 : %1) @ reladdr`8
    }
}

#subruledef pd7801_calf_addr {
    {addr: i16} => {
        $assert(addr >= $0800)
        $assert(addr <= $0FFF)
        addr`12
    }
}

#subruledef pd7801_calt_addr {
    {addr: i16} => {
        $assert(addr[0:0] == 0)
        $assert(addr >= $0080)
        $assert(addr <= $00FE)
        (addr - $0080)[6:1]
    }
}

#subruledef pd7801_db {
    {b1: i8} => b1
    {b1: i8}, {bn: pd7801_db} => b1 @ bn
}

#subruledef pd7801_dw {
    {w1: i16} => $le(w1)
    {w1: i16}, {wn: pd7801_dw} => $le(w1) @ wn
}

#ruledef pd7801 {
    ; 8-Bit Data Transfer
    mov {reg: pd7801_r1}, a => $1 @ %1 @ reg
    mov a, {reg: pd7801_r1} => $0 @ %1 @ reg
    mov {port: pd7801_sr}, a => $4dc @ port
    mov a, {port: pd7801_sr} => $4cc @ port
    mov {reg: pd7801_r}, [{addr: i16}] => $706 @ %1 @ reg @ $le(addr)
    mov [{addr: i16}], {reg: pd7801_r} => $707 @ %1 @ reg @ $le(addr)
    mvi {reg: pd7801_r}, {value: i8} => $6 @ %1 @ reg @ value
    mviw [{reg: pd7801_wa}], {value: i8} => $71 @ reg @ value
    mvix [{reg: pd7801_rp1}], {value: i8} => $4 @ %10 @ reg`2 @ value
    staw [{addr: pd7801_wa}] => $38 @ addr
    ldaw [{addr: pd7801_wa}] => $28 @ addr
    stax [{reg: pd7801_rpa}] => $3 @ %1 @ reg
    ldax [{reg: pd7801_rpa}] => $2 @ %1 @ reg
    exx => $11
    ex => $10
    block => $31

    ; 16-Bit Data Transfer
    sbcd [{addr: i16}] => $701E @ $le(addr)
    sded [{addr: i16}] => $702E @ $le(addr)
    shld [{addr: i16}] => $703E @ $le(addr)
    sspd [{addr: i16}] => $700E @ $le(addr)
    lbcd [{addr: i16}] => $701F @ $le(addr)
    lded [{addr: i16}] => $702F @ $le(addr)
    lhld [{addr: i16}] => $703F @ $le(addr)
    lspd [{addr: i16}] => $700F @ $le(addr)
    push {reg: pd7801_rp1} => $48 @ reg @ $e
    pop {reg: pd7801_rp1} => $48 @ reg @ $f
    lxi {reg: pd7801_rp}, {value: i16} => reg @ $4 @ $le(value)
    table => $21

    ; Arithmetic
    add     a, {reg: pd7801_r}   => $60C @ %0 @ reg
    add     {reg: pd7801_r3}, a  => $604 @ %0 @ reg
    addx    [{reg: pd7801_rpa}]  => $70C @ %0 @ reg
    adc     a, {reg: pd7801_r}   => $60D @ %0 @ reg
    adc     {reg: pd7801_r3}, a  => $605 @ %0 @ reg
    adcx    [{reg: pd7801_rpa}]  => $70D @ %0 @ reg
    sub     a, {reg: pd7801_r}   => $60E @ %0 @ reg
    sub     {reg: pd7801_r3}, a  => $606 @ %0 @ reg
    subx    [{reg: pd7801_rpa}]  => $70E @ %0 @ reg
    sbb     a, {reg: pd7801_r}   => $60F @ %0 @ reg
    sbb     {reg: pd7801_r3}, a  => $607 @ %0 @ reg
    sbbx    [{reg: pd7801_rpa}]  => $70F @ %0 @ reg
    addnc   a, {reg: pd7801_r}   => $60A @ %0 @ reg  ; skip: no carry
    addnc   {reg: pd7801_r3}, a  => $602 @ %0 @ reg  ; skip: no carry
    addncx  [{reg: pd7801_rpa}]  => $70A @ %0 @ reg  ; skip: no carry
    subnb   a, {reg: pd7801_r}   => $60B @ %0 @ reg  ; skip: no borrow
    subnb   {reg: pd7801_r3}, a  => $603 @ %0 @ reg  ; skip: no borrow
    subnbx  [{reg: pd7801_rpa}]  => $70B @ %0 @ reg  ; skip: no borrow

    ; Logical
    ana     a, {reg: pd7801_r}   => $608 @ %1 @ reg
    ana     {reg: pd7801_r3}, a  => $600 @ %1 @ reg
    anax    [{reg: pd7801_rpa}]  => $708 @ %1 @ reg
    ora     a, {reg: pd7801_r}   => $609 @ %1 @ reg
    ora     {reg: pd7801_r3}, a  => $601 @ %1 @ reg
    orax    [{reg: pd7801_rpa}]  => $709 @ %1 @ reg
    xra     a, {reg: pd7801_r}   => $609 @ %0 @ reg
    xra     {reg: pd7801_r3}, a  => $601 @ %0 @ reg
    xrax    [{reg: pd7801_rpa}]  => $709 @ %0 @ reg
    gta     a, {reg: pd7801_r}   => $60A @ %1 @ reg  ; skip: no borrow
    gta     {reg: pd7801_r3}, a  => $602 @ %1 @ reg  ; skip: no borrow
    gtax    [{reg: pd7801_rpa}]  => $70A @ %1 @ reg  ; skip: no borrow
    lta     a, {reg: pd7801_r}   => $60B @ %1 @ reg  ; skip: borrow
    lta     {reg: pd7801_r3}, a  => $603 @ %1 @ reg  ; skip: borrow
    ltax    [{reg: pd7801_rpa}]  => $70B @ %1 @ reg  ; skip: borrow
    ona     a, {reg: pd7801_r}   => $60C @ %1 @ reg  ; skip: borrow
    onax    [{reg: pd7801_rpa}]  => $70C @ %1 @ reg  ; skip: no zero
    offa    a, {reg: pd7801_r}   => $60D @ %1 @ reg  ; skip: borrow
    offax   [{reg: pd7801_rpa}]  => $70D @ %1 @ reg  ; skip: zero
    nea     a, {reg: pd7801_r}   => $60E @ %1 @ reg  ; skip: no zero
    nea     {reg: pd7801_r3}, a  => $606 @ %1 @ reg  ; skip: no zero
    neax    [{reg: pd7801_rpa}]  => $70E @ %1 @ reg  ; skip: no zero
    eqa     a, {reg: pd7801_r}   => $60F @ %1 @ reg  ; skip: zero
    eqa     {reg: pd7801_r3}, a  => $607 @ %1 @ reg  ; skip: zero
    eqax    [{reg: pd7801_rpa}]  => $70F @ %1 @ reg  ; skip: zero

    ; Immediate Data Transfer (Accumulator)
    xri    a, {value: i8}  => $16 @ value
    adinc  a, {value: i8}  => $26 @ value  ; skip: no carry
    suinb  a, {value: i8}  => $36 @ value  ; skip: no borrow
    adi    a, {value: i8}  => $46 @ value
    aci    a, {value: i8}  => $56 @ value
    sui    a, {value: i8}  => $66 @ value
    sbi    a, {value: i8}  => $76 @ value
    ani    a, {value: i8}  => $07 @ value
    ori    a, {value: i8}  => $17 @ value
    gti    a, {value: i8}  => $27 @ value  ; skip: no borrow
    lti    a, {value: i8}  => $37 @ value  ; skip: borrow
    oni    a, {value: i8}  => $47 @ value  ; skip: no zero
    offi   a, {value: i8}  => $57 @ value  ; skip: zero
    nei    a, {value: i8}  => $67 @ value  ; skip: no zero
    eqi    a, {value: i8}  => $77 @ value  ; skip: zero

    ; Immediate Data Transfer (General Registers)
    xri    {reg: pd7801_r}, {value: i8}  => $641 @ %0 @ reg @ value
    adinc  {reg: pd7801_r}, {value: i8}  => $642 @ %0 @ reg @ value  ; skip: no carry
    suinb  {reg: pd7801_r}, {value: i8}  => $643 @ %0 @ reg @ value  ; skip: no borrow
    adi    {reg: pd7801_r}, {value: i8}  => $644 @ %0 @ reg @ value
    aci    {reg: pd7801_r}, {value: i8}  => $645 @ %0 @ reg @ value
    sui    {reg: pd7801_r}, {value: i8}  => $646 @ %0 @ reg @ value
    sbi    {reg: pd7801_r}, {value: i8}  => $647 @ %0 @ reg @ value
    ani    {reg: pd7801_r}, {value: i8}  => $640 @ %1 @ reg @ value
    ori    {reg: pd7801_r}, {value: i8}  => $641 @ %1 @ reg @ value
    gti    {reg: pd7801_r}, {value: i8}  => $642 @ %1 @ reg @ value  ; skip: no borrow
    lti    {reg: pd7801_r}, {value: i8}  => $643 @ %1 @ reg @ value  ; skip: borrow
    oni    {reg: pd7801_r}, {value: i8}  => $644 @ %1 @ reg @ value  ; skip: no zero
    offi   {reg: pd7801_r}, {value: i8}  => $645 @ %1 @ reg @ value  ; skip: zero
    nei    {reg: pd7801_r}, {value: i8}  => $646 @ %1 @ reg @ value  ; skip: no zero
    eqi    {reg: pd7801_r}, {value: i8}  => $647 @ %1 @ reg @ value  ; skip: zero

    ; Immediate Data Transfer (Special Register)
    xri    {port: pd7801_sr2}, {value: i8} => $649 @ %00 @ port @ value
    adinc  {port: pd7801_sr2}, {value: i8} => $64A @ %00 @ port @ value  ; skip: no carry
    suinb  {port: pd7801_sr2}, {value: i8} => $64B @ %00 @ port @ value  ; skip: no borrow
    adi    {port: pd7801_sr2}, {value: i8} => $64C @ %00 @ port @ value
    aci    {port: pd7801_sr2}, {value: i8} => $64D @ %00 @ port @ value
    sui    {port: pd7801_sr2}, {value: i8} => $64E @ %00 @ port @ value
    sbi    {port: pd7801_sr2}, {value: i8} => $64F @ %00 @ port @ value
    ani    {port: pd7801_sr2}, {value: i8} => $648 @ %10 @ port @ value
    ori    {port: pd7801_sr2}, {value: i8} => $649 @ %10 @ port @ value
    gti    {port: pd7801_sr2}, {value: i8} => $64A @ %10 @ port @ value
    lti    {port: pd7801_sr2}, {value: i8} => $64B @ %10 @ port @ value
    oni    {port: pd7801_sr2}, {value: i8} => $64C @ %10 @ port @ value  ; skip: zero
    offi   {port: pd7801_sr2}, {value: i8} => $64D @ %10 @ port @ value  ; skip: no zero
    nei    {port: pd7801_sr2}, {value: i8} => $64E @ %10 @ port @ value  ; skip: no zero
    eqi    {port: pd7801_sr2}, {value: i8} => $64F @ %10 @ port @ value  ; skip: zero

    ; Working Register
    xraw    [{reg: pd7801_wa}] => $749 @ %0 @ reg
    addncw  [{reg: pd7801_wa}] => $74A @ %0 @ reg  ; skip: no carry
    subnbw  [{reg: pd7801_wa}] => $74B @ %0 @ reg  ; skip: no borrow
    addw    [{reg: pd7801_wa}] => $74C @ %0 @ reg
    adcw    [{reg: pd7801_wa}] => $74D @ %0 @ reg
    subw    [{reg: pd7801_wa}] => $74E @ %0 @ reg
    sbbw    [{reg: pd7801_wa}] => $74F @ %0 @ reg
    anaw    [{reg: pd7801_wa}] => $748 @ %1 @ reg
    oraw    [{reg: pd7801_wa}] => $749 @ %1 @ reg
    gtaw    [{reg: pd7801_wa}] => $74A @ %1 @ reg  ; skip: no borrow
    ltaw    [{reg: pd7801_wa}] => $74B @ %1 @ reg  ; skip: borrow
    onaw    [{reg: pd7801_wa}] => $74C @ %1 @ reg  ; skip: no zero
    offaw   [{reg: pd7801_wa}] => $74D @ %1 @ reg  ; skip: zero
    neaw    [{reg: pd7801_wa}] => $74E @ %1 @ reg  ; skip: no zero
    eqaw    [{reg: pd7801_wa}] => $74F @ %1 @ reg  ; skip: zero
    aniw    [{addr: pd7801_wa}], {value: i8} => $05 @ addr @ value
    oriw    [{addr: pd7801_wa}], {value: i8} => $15 @ addr @ value
    gtiw    [{addr: pd7801_wa}], {value: i8} => $25 @ addr @ value  ; skip: no borrow
    ltiw    [{addr: pd7801_wa}], {value: i8} => $35 @ addr @ value  ; skip: borrow
    oniw    [{addr: pd7801_wa}], {value: i8} => $45 @ addr @ value  ; skip: no zero
    offiw   [{addr: pd7801_wa}], {value: i8} => $55 @ addr @ value  ; skip: zero
    neiw    [{addr: pd7801_wa}], {value: i8} => $65 @ addr @ value  ; skip: no zero
    eqiw    [{addr: pd7801_wa}], {value: i8} => $75 @ addr @ value  ; skip: zero

    ; Increment/Decrement
    inr {reg: pd7801_r2} => $4 @ %0 @ reg   ; skip: carry
    inrw [{addr: pd7801_wa}] => $20 @ addr  ; skip: carry
    dcr {reg: pd7801_r2} => $5 @ %0 @ reg   ; skip: borrow
    dcrw [{addr: pd7801_wa}] => $30 @ addr  ; skip: borrow
    inx {reg: pd7801_rp} => reg @ $2
    dcx {reg: pd7801_rp} => reg @ $3

    ; Miscellaneous
    daa => $61
    stc => $482B
    clc => $482A

    ; Rotate and Shift
    rld => $4838
    rrd => $4839
    ral => $4830
    rar => $4831
    rcl => $4832
    rcr => $4833
    shal => $4834
    shar => $4835
    shcl => $4836
    shcr => $4837

    ; Jump
    jmp {addr: i16} => $54 @ $le(addr)
    jb => $73
    jr {reladdr: pd7801_jr_reladdr} => %11 @ reladdr
    jre {reladdr: pd7801_jre_reladdr} => $4E[7:1] @ reladdr

    ; Call
    call {addr: i16} => $44 @ $le(addr)
    calb => $63
    calf {addr: pd7801_calf_addr} => %0111 @ addr
    calt {addr: pd7801_calt_addr} => %10 @ addr
    softi => $72

    ; Return
    ret => $08
    rets => $18
    reti => $62

    ; Skip
    bit {b: u3}, [{addr: pd7801_wa}] => $5 @ %1 @ b @ addr  ; skip: [addr] bit b == 1
    skc                     => $480A        ; skip: cy == 0
    sknc                    => $481A        ; skip: cy == 0
    skz                     => $480C        ; skip: z == 0
    sknz                    => $481C        ; skip: z == 0
    skit {flag: pd7801_f}   => $480 @ flag  ; skip: f == 0
    sknit {flag: pd7801_f}  => $481 @ flag  ; skip: f == 0

    ; CPU Control
    nop => $00
    ei  => $4820
    di  => $4824
    hlt => $01

    ; Serial Port Control
    sio => $09
    stm => $19

    ; Input/Output
    in {val: u8} => $4C @ val
    out {val: u8} => $4D @ val
    pex => $482D
    pen => $482C
    per => $483C

    ; Data Directives
    db {b: pd7801_db} => b
    dw {w: pd7801_dw} => w
}

#const TMM_EXT    = %00000000  ; Output timer to TO pin
#const TMM_NOEXT  = %00000011  ; Don't output timer to TO pin
#const TMM_FAST   = %00000000  ; Decrement tm0 with 82us clock
#const TMM_SLOW   = %00000100  ; Decrement tm0 with 5us clock

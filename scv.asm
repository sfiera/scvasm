#include "pd7801.asm"

VBLNEXT   = $0080  ; wait until !vblank, then wait until vblank
VBLEXIT   = $0082  ; wait until !vblank
RANDINT   = $0084
SL4A      = $0086  ; a <- (a << 4)
SR4A      = $0088  ; a <- (a >> 4)
CALT008A  = $008A
SCRCLR    = $008C  ; [$3000..$31FF] <- $00
OBJCLR    = $008E  ; [$3200..$33FF] <- $00
TILECLR   = $0090  ; [$2000..$2FFF] <- $00
CALT0092  = $0092
CALT0094  = $0094
CALT0096  = $0096
CALT0098  = $0098
CALT009A  = $009A
CALT009C  = $009C
CALT009E  = $009E
CALT00A0  = $00A0
CALT00A2  = $00A2
CALT00A4  = $00A4
CALT00A6  = $00A6
TILETEXT  = $00A8
ABSHL     = $00AA  ; hl <- |hl|
ABSDE     = $00AC  ; de <- |de|
NEGHL     = $00AE  ; hl <- -hl
NEGDE     = $00B0  ; de <- -de
CALT00B2  = $00B2
CALT00B4  = $00B4
CALT00B6  = $00B6
CALT00B8  = $00B8
CALT00BA  = $00BA
CALT00BC  = $00BC
CALT00BE  = $00BE
CALT00C0  = $00C0
CALT00C2  = $00C2
CALT00C4  = $00C4
CALT00C6  = $00C6
CALT00C8  = $00C8
TILECOPY  = $00D2  ; [de..de+32] <- [hl..hl+32]
CALT00D4  = $00D4
CALT00D6  = $00D6
CALT00D8  = $00D8
CALT00DA  = $00DA
CALT00DC  = $00DC
CALT00DE  = $00DE
CALT00E0  = $00E0
CALT00E2  = $00E2
CALT00E4  = $00E4

#fn reduce(input, chunk, initial, callback) => {
    len = $sizeof(input)
    $assert(len % chunk == 0)
    len == chunk ? {
        callback(initial, input)
    } : {
        split = (len / chunk / 2) * chunk
        $assert(split < len)
        $assert(split > 0)
        middle = reduce(input[len-1:split], chunk, initial, callback)
        final = reduce(input[split-1:0], chunk, middle, callback)
        final
    }
}

#const CART = struct {
    BEGIN   = $8000
    HEADER  = $8000  ; Must be "H" (CART.MAGIC)
    MAIN    = $8001  ; Main procedure for cartridge

    MAGIC  = "H"
}

#const TILE = struct {
    BEGIN  = $2000
    END    = $3000
    SIZE   = $1000  ; END - BEGIN

    ITEM   = 32
    COUNT  = 128  ; SIZE / ITEM
}

#const SCR = struct {
    BEGIN   = $3000
    END     = $3200
    SIZE    = $0200  ; END - BEGIN

    WIDTH   = 32
    HEIGHT  = 16
    COUNT   = 256  ; WIDTH * HEIGHT

    ROW    = 32
    COL    = 1
}

#const OBJ = struct {
    BEGIN  = $3200
    END    = $3400
    SIZE   = $0200  ; END - BEGIN

    ITEM   = 4
    COUNT  = 128  ; SIZE / ITEM

    BG = struct {
        BEGIN  = $3200
        END    = $3300
        SIZE   = $0100
    }

    FG = struct {
        BEGIN  = $3300
        END    = $3400
        SIZE   = $0100
    }
}

#const DISP = struct {
    ADDR      = $3400

    GFXON     = %00000001  ; show graphics in background
    GFXOFF    = %00000000  ; background is text-only
    LORES     = %00000010  ; display background graphics as 8x8 multi-color
    HIRES     = %00000000  ; display background graphics as 4x4 (see BGPAL.FG)
    FGON      = %00000100  ; display foreground objects (64-127)
    FGOFF     = %00000000  ; no foreground objects
    ATBON     = %00001000  ; reference to ATB (from Enri, MAME ignores)
    ATBOFF    = %00000000  ; no reference to ATB (from Enri, MAME ignores)
    OBJON     = %00010000  ; display objects
    OBJOFF    = %00000000  ; no objects
    OBJLG     = %00100000  ; objects can be up to 32x32, but single-color
    OBJSM     = %00000000  ; objects can be two-color, but only 16x16

    TXTRG     = %11000000  ; Text region mask
    TXTRG_L   = %00000000  ; Display text left of TXTRG.X
    TXTRG_R   = %01000000  ; Display text right of TXTRG.X
    TXTRG_U   = %00000000  ; Display text above TXTRG.Y
    TXTRG_D   = %10000000  ; Display text below TXTRG.Y
    TXTRG_UL  = %00000000  ; Display text above left of TXTRG.{X,Y}
    TXTRG_UR  = %01000000  ; Display text above right of TXTRG.{X,Y}
    TXTRG_DL  = %10000000  ; Display text below left of TXTRG.{X,Y}
    TXTRG_DR  = %11000000  ; Display text below right of TXTRG.{X,Y}
}

#const BGPAL = struct {
    ADDR = $3401

    BG  = %00001111  ; background color
    FG  = %11110000  ; foreground color in hi-res background mode
}

#const TXTRG = struct {
    ADDR = $3402

    X  = %00001111  ; 1/2 column count of text region (see DISP.TXTRG)
    Y  = %11110000  ; row count of text region (see DISP.TXTRG)
}

#const TXTPAL = struct {
    ADDR = $3403

    BG  = %00001111  ; background color in text region
    FG  = %11110000  ; foreground color in text region
}

#include "pd7801.asm"

CALT0080  = $0080
CALT0082  = $0082
RANDINT   = $0084
SL4A      = $0086  ; a <- (a << 4)
SR4A      = $0088  ; a <- (a >> 4)
CALT008A  = $008A
SCRCLR    = $008C  ; [$3000..$31FF] <- $00
OBJCLR    = $008E  ; [$3200..$33FF] <- $00
GFXCLR    = $0090  ; [$2000..$2FFF] <- $00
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
GFXTEXT   = $00A8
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
GFXCOPY   = $00D2  ; [de..de+32] <- [hl..hl+32]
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

#include "pd7801.asm"

CALT0080  = $0080
CALT0082  = $0082
CALT0084  = $0084
CALT0086  = $0086
CALT0088  = $0088
CALT008A  = $008A
CALT008C  = $008C
CALT008E  = $008E
CALT0090  = $0090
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
CALT00A8  = $00A8
CALT00AA  = $00AA
CALT00AC  = $00AC
CALT00AE  = $00AE
CALT00B0  = $00B0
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
CALT00D2  = $00D2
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

; Super Cassette Vision BIOS disassembly & comments by sfiera

#include "scv.asm"

#bankdef rom
{
    addr = 0x0000
    size = 0x0400
    outp = 0
    fill = true
}

#fn reverse_bits(out, data) => data @ out
#fn reverse_bytes(out, data) => out @ reduce(data, 1, "", reverse_bits)

reset:
    #d reduce($incbin("out/font-tv1.img.bin"), 8, "", reverse_bytes)

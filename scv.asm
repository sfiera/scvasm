#include "pd7801.asm"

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

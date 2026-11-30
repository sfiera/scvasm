ASM ?= customasm
ASM_FLAGS ?= --color=off --legacy=off

BIN = scv/scvboot.bin
OUT = $(BIN)

.PHONY: compare
compare: $(OUT)
	shasum -c roms.sha1

$(BIN): scv/%.bin: %.asm scv.asm pd7801.asm
	@ mkdir -p scv
	$(ASM) $(ASM_FLAGS) $< \
	    -f binary -o $@ -- \
	    -f symbols -o scv/$*.sym

.PHONY: clean
clean:
	rm -rf scv/

ASM ?= customasm
ASM_FLAGS ?= --color=off --legacy=off

BIN = out/scvboot.bin \
	  out/epochtv.bin \
	  out/texttest.bin
OUT = $(BIN)

.PHONY: compare
compare: $(OUT)
	shasum -c roms.sha1

$(BIN): out/%.bin: %.asm scv.asm pd7801.asm
	@ mkdir -p out
	$(ASM) $(ASM_FLAGS) $< \
	    -f binary -o $@ -- \
	    -f symbols -o out/$*.sym

%.1bpp: %.png
	rgbgfx -Zd1 -o $@ $<

out/%.img.bin out/%.h: %.grit %.png
	@mkdir -p $(dir $@)
	grit $*.png -ff $*.grit -ftb -fh! -o out/$*

.PHONY: clean
clean:
	rm -rf out/

out/scvboot.bin: out/balloon.img.bin
out/scvboot.bin: out/font-bios.img.bin
out/epochtv.bin: out/font-tv1.img.bin

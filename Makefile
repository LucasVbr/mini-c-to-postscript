# The order of the files is important: each one uses the previous ones
SOURCES = src/lang.ml src/parser.mli src/parser.ml src/lexer.ml src/typing.ml \
          src/instrs.ml src/gen.ml src/interf.ml src/comp.ml

all: comp

comp: $(SOURCES)
	ocamlc -I src -o $@ $(SOURCES)

src/lexer.ml: src/lexer.mll
	ocamllex -q $<

src/parser.mli: src/parser.ml

src/parser.ml: src/parser.mly
	ocamlyacc $<

test: comp
	./tests/run.sh

# Draw the examples as PDF files, in out/
examples: comp
	@mkdir -p out
	@for file in examples/*.c; do \
	  name=out/$$(basename $$file .c); \
	  ./comp $$file $$name.ps && ps2pdf $$name.ps $$name.pdf || exit 1; \
	done

clean:
	rm -rf comp out src/lexer.ml src/parser.ml src/parser.mli src/*.cm[io] tests/*.cm[io]

.PHONY: all test examples clean

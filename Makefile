# Everything that is generated goes to build/

# The order of the modules is important: each one uses the previous ones
MODULES = lang parser lexer typing instrs gen interf comp
OBJECTS = $(MODULES:%=build/%.cmo)

OCAMLC = ocamlc -I build

all: build/comp

build/comp: $(OBJECTS)
	$(OCAMLC) -o $@ $(OBJECTS)

build/%.cmo: src/%.ml
	$(OCAMLC) -c -o $@ $<

# Lexer and parser, generated from their description
build/lexer.ml: src/lexer.mll | build
	ocamllex -q -o $@ $<

build/parser.ml: src/parser.mly | build
	ocamlyacc -bbuild/parser $<

build/parser.cmo: build/parser.ml build/lang.cmo
	$(OCAMLC) -c build/parser.mli build/parser.ml

build/lexer.cmo: build/lexer.ml build/parser.cmo
	$(OCAMLC) -c build/lexer.ml

build/lang.cmo: | build
build/typing.cmo: build/lang.cmo
build/instrs.cmo: build/lang.cmo
build/gen.cmo: build/instrs.cmo
build/interf.cmo: build/lexer.cmo build/typing.cmo build/gen.cmo
build/comp.cmo: build/interf.cmo

build:
	mkdir -p $@

test: all
	./tests/run.sh

# Draw the examples as PDF files, in build/examples/
examples: all
	@mkdir -p build/examples
	@for file in examples/*.c; do \
	  name=build/examples/$$(basename $$file .c); \
	  ./build/comp $$file $$name.ps && ps2pdf $$name.ps $$name.pdf || exit 1; \
	done

# Try the functions of the compiler in the OCaml toplevel
repl: all
	ocaml -I build -init src/repl.ml

clean:
	rm -rf build

.PHONY: all test examples repl clean

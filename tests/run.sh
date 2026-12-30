#!/bin/sh
# Test the compiler: run with "make test"
cd "$(dirname "$0")/.." || exit 1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
failed=0

pass() { echo "ok      $1"; }
fail() { echo "FAILED  $1"; failed=1; }

# Run a Postscript file, then print the size of the stack: it must be empty
run() { gs -q -dBATCH -dNOPAUSE -sDEVICE=nullpage tests/prelude.ps "$1" -c '(stack: ) print count =='; }

# Typing functions
if cp tests/typing.ml "$tmp/test_typing.ml" && ocamlc -I build -o "$tmp/typing" build/lang.cmo build/typing.cmo "$tmp/test_typing.ml" && "$tmp/typing"
then pass "typing"; else fail "typing"; fi

# Programs with a known result
for file in tests/programs/*.c; do
  { cat "${file%.c}.out"; echo "stack: 0"; } > "$tmp/expected"
  if ./build/comp "$file" "$tmp/out.ps" > /dev/null && run "$tmp/out.ps" > "$tmp/result" 2>&1 \
    && diff "$tmp/expected" "$tmp/result"
  then pass "$file"; else fail "$file"; fi
done

# Examples: they must run without error
for file in examples/*.c; do
  if ./build/comp "$file" "$tmp/out.ps" > /dev/null && [ "$(run "$tmp/out.ps" 2>&1)" = "stack: 0" ]
  then pass "$file"; else fail "$file"; fi
done

# Wrong programs: they must be refused with the right message, without any output file
for file in tests/errors/*.c; do
  rm -f "$tmp/out.ps"
  if ./build/comp "$file" "$tmp/out.ps" > "$tmp/result" 2>&1; then fail "$file (accepted)"
  elif [ -e "$tmp/out.ps" ]; then fail "$file (output written)"
  elif grep -qF -- "$(cat "${file%.c}.err")" "$tmp/result"; then pass "$file"
  else fail "$file"; cat "$tmp/result"; fi
done

exit $failed

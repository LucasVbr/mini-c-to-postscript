#!/bin/sh
# Compile and run whole programs. Use "dune test", which gives the path of the compiler
compiler=$1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
failed=0

pass() { echo "ok      $1"; }
fail() { echo "FAILED  $1"; failed=1; }

# Run a Postscript file, then print the size of the stack: it must be empty
run() { gs -q -dBATCH -dNOPAUSE -sDEVICE=nullpage prelude.ps "$1" -c '(stack: ) print count =='; }

# Programs with a known result
for file in programs/*.c; do
  { cat "${file%.c}.out"; echo "stack: 0"; } > "$tmp/expected"
  if "$compiler" "$file" "$tmp/out.ps" > /dev/null && run "$tmp/out.ps" > "$tmp/result" 2>&1 \
    && diff "$tmp/expected" "$tmp/result"
  then pass "$file"; else fail "$file"; fi
done

# Examples: they must run without error
for file in ../examples/*.c; do
  if "$compiler" "$file" "$tmp/out.ps" > /dev/null && [ "$(run "$tmp/out.ps" 2>&1)" = "stack: 0" ]
  then pass "$file"; else fail "$file"; fi
done

# Wrong programs: they must be refused with the right message, without any output file
for file in errors/*.c; do
  rm -f "$tmp/out.ps"
  if "$compiler" "$file" "$tmp/out.ps" > "$tmp/result" 2>&1; then fail "$file (accepted)"
  elif [ -e "$tmp/out.ps" ]; then fail "$file (output written)"
  elif grep -qF -- "$(cat "${file%.c}.err")" "$tmp/result"; then pass "$file"
  else fail "$file"; cat "$tmp/result"; fi
done

exit $failed

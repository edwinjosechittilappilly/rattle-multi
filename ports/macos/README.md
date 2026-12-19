# Native ARM64 experiments

This directory contains an unverified scalar backend for Apple Silicon. The upstream reference frontend lowers Rattle source to MIR. The scalar backend evaluates a restricted, side-effect-free subset of that MIR and uses Apple Clang to link an ARM64 Mach-O executable. Unsupported instructions fail compilation. Standard-library I/O and `hello.rt` are not supported by this backend.

On ARM64 macOS, install Xcode Command Line Tools and the GNU tools, and set `ANTT` to a native AnTT executable. The `antt-macos-arm64` artifact from the [bootstrap run](https://github.com/edwinjosechittilappilly/rattle-multi/actions/runs/50424448305) is one such executable; make it executable after extraction.

From the repository root:

```sh
brew install bash coreutils findutils gawk gnu-sed
prefix=$(brew --prefix)
export PATH="$prefix/bin:$prefix/opt/coreutils/libexec/gnubin:$prefix/opt/findutils/libexec/gnubin:$prefix/opt/gawk/libexec/gnubin:$prefix/opt/gnu-sed/libexec/gnubin:$PATH"
export ANTT=/absolute/path/to/antt
work=$(mktemp -d)
printf '%s\n' \
  "core $PWD/ports/macos/scalar-core/lib.rt" \
  "scalar $PWD/ports/macos/scalar/main.rt" > "$work/crates"
ports/macos/compile-scalar.sh "$work/crates" "$work/scalar"
file "$work/scalar"
status=0; "$work/scalar" || status=$?
printf 'Exit status: %s\n' "$status"
test "$status" -eq 7
```

The freestanding fixture deliberately uses a minimal core crate. It does not test compatibility with upstream `core` or `std`. The Linux workflow exercises the original x86-64 backend separately.

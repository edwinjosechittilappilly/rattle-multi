#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail

if [[ $# != 2 ]]; then
    echo "Usage: $0 CRATES OUTPUT" >&2
    exit 2
fi
if [[ $(uname -s):$(uname -m) != Darwin:arm64 ]]; then
    echo 'The scalar backend requires ARM64 macOS.' >&2
    exit 1
fi

here=$(cd -- "$(dirname -- "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
WORK=$work bash "$here/../../rattle/reference/stage0/stage0.sh" --unproved --mir-only "$1"
cp "$here/Scalar.antt" "$work/src/Scalar.antt"
printf '%s\n' 'pub mod Scalar' >> "$work/src/Lib.antt"
value=$("${ANTT:-antt}" nf --whole "$work/src/Scalar.antt" status)
plain='^some ([0-9]{1,3})$'
wrapped='^some \(([0-9]{1,3})\)$'
if [[ $value =~ $plain || $value =~ $wrapped ]]; then
    status=${BASH_REMATCH[1]}
else
    echo 'Unsupported MIR: expected an evaluable scalar return.' >&2
    exit 1
fi
if (( 10#$status > 255 )); then
    echo 'Unsupported MIR: return value is outside u8.' >&2
    exit 1
fi
printf 'int main(void) { return %d; }\n' "$((10#$status))" |
    clang -arch arm64 -x c - -o "$work/scalar"
mv -- "$work/scalar" "$2"

#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
set -eu

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 /path/to/compiled/hello" >&2
    exit 2
fi
case $1 in
    /*) binary=$1 ;;
    *) binary=./$1 ;;
esac
if [ "$(uname -s):$(uname -m)" != Darwin:arm64 ]; then
    echo 'Run this acceptance check on native ARM64 macOS.' >&2
    exit 1
fi
kind=$(file -b "$binary")
case $kind in
    'Mach-O 64-bit executable arm64'*) ;;
    *) printf 'Expected a thin ARM64 Mach-O executable; got: %s\n' "$kind" >&2; exit 1 ;;
esac
if ! output=$("$binary" && printf '.'); then
    echo 'Hello executable exited unsuccessfully.' >&2
    exit 1
fi
if [ "$output" != "$(printf 'Hello from Rattle\n.')" ]; then
    echo 'Unexpected hello output.' >&2
    exit 1
fi
printf '%s\n' 'Native ARM64 hello passed.'

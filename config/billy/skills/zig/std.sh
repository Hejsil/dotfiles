#!/bin/bash
# Looks things up in the std of the Zig that is installed, so the answer is right for its version.
#
#   std.sh find <name>           where <name> is declared, with its doc comment and signature
#   std.sh deprecated            every deprecated declaration and what replaces it
#   std.sh deprecated <file>...  the deprecated declarations those files use
set -euo pipefail

std_dir=$(zig env | sed -nE 's/^ *\.?"?std_dir"?[ =:]+"([^"]*)".*/\1/p')
if [ -z "$std_dir" ]; then
    echo "cannot find the std directory in the output of 'zig env'" >&2
    exit 1
fi

# Prints one line per deprecated declaration: its name as code refers to it, whether it sits at
# the top of its file, and the comment that says what replaces it.
#   std.mem.indexOfScalar<TAB>top<TAB>Deprecated in favor of `findScalar`.
deprecated_list() {
    cd "$std_dir"
    find . -name '*.zig' | sort | while read -r file; do
        awk -v file="$file" '
            BEGIN {
                path = file
                sub(/^\.\//, "", path)
                sub(/\.zig$/, "", path)
                gsub(/\//, ".", path)
                namespace = "std." path
            }
            /^ *\/\/\/ *Deprecated/ {
                comment = $0
                sub(/^ *\/\/\/ */, "", comment)
                next
            }
            /^ *\/\/\// && comment != "" { next }
            comment != "" {
                if (match($0, /pub (inline )?(fn|const|var) [A-Za-z_][A-Za-z0-9_]*/)) {
                    name = substr($0, RSTART, RLENGTH)
                    sub(/.* /, "", name)
                    place = ($0 ~ /^pub/) ? "top" : "nested"
                    printf "%s.%s\t%s\t%s\n", namespace, name, place, comment
                }
                comment = ""
            }
        ' "$file"
    done
}

case "${1:-}" in
find)
    name=${2:?usage: std.sh find <name>}
    cd "$std_dir"
    grep -rnE "pub (inline )?(fn|const|var) $name\b" --include='*.zig' . | head -20 |
        while IFS=: read -r file line _; do
            echo "== std/${file#./}:$line"
            # The doc comment above the declaration, then the declaration up to its body.
            start=$line
            while [ "$start" -gt 1 ] && sed -n "$((start - 1))p" "$file" | grep -qE '^ *///'; do
                start=$((start - 1))
            done
            sed -n "${start},$((line - 1))p" "$file"
            awk -v from="$line" 'NR >= from { print; shown++ } NR >= from && (/[{;] *$/ || shown == 12) { exit }' "$file"
        done
    ;;
deprecated)
    shift
    if [ $# -eq 0 ]; then
        deprecated_list | awk -F'\t' '{ printf "%s: %s\n", $1, $3 }'
        exit 0
    fi
    # A top-level declaration is looked for with the last part of its namespace in front, as in
    # `mem.indexOfScalar`. One inside a type is called on a value of that type, so only its name
    # can be looked for, and a match may be a different declaration of the same name.
    deprecated_list | while IFS=$'\t' read -r full place comment; do
        name=${full##*.}
        if [ "$place" = top ]; then
            qualified=${full%.*}
            pattern="\b${qualified##*.}\.$name\b"
            note=""
        else
            pattern="\.$name\("
            note=" (a method of that name; check the type)"
        fi
        # Most names are used nowhere, and grep fails when it finds nothing.
        hits=$(grep -nHE "$pattern" "$@" 2>/dev/null || true)
        [ -z "$hits" ] && continue
        echo "$hits"
        echo "    $full is deprecated$note: $comment"
    done
    ;;
*)
    sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'
    exit 1
    ;;
esac

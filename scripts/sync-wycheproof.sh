#!/usr/bin/env bash
#
# Refresh the vendored Wycheproof tree from its upstream repository.
#
# Settings come from scripts/wycheproof.conf: the upstream URL, where the tree
# lands, and the allowlist of upstream paths that are copied. The upstream
# commit the tree was taken from is recorded in UPSTREAM_COMMIT inside it, and
# nothing is touched when upstream has not moved since. Pass --force to resync
# regardless.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF="$ROOT/scripts/wycheproof.conf"
FORCE=0

for arg in "$@"; do
    case "$arg" in
        --force) FORCE=1 ;;
        *) echo "unknown argument: $arg" >&2; exit 2 ;;
    esac
done

# Print the non-comment, non-blank lines of one [section] of the conf file.
conf_section() {
    awk -v want="[$1]" '
        /^[[:space:]]*\[.*\][[:space:]]*$/ { gsub(/[[:space:]]/, ""); in_section = ($0 == want); next }
        in_section && !/^[[:space:]]*(#|$)/ { print }
    ' "$CONF"
}

# Print the value of "key = value" within one section.
conf_value() {
    conf_section "$1" | awk -F= -v key="$2" '
        { k = $1; gsub(/[[:space:]]/, "", k) }
        k == key { sub(/^[^=]*=[[:space:]]*/, ""); sub(/[[:space:]]*$/, ""); print; exit }
    '
}

require() {
    if [ -z "$2" ]; then
        echo "$1 is not set in $CONF" >&2
        exit 1
    fi
}

UPSTREAM_URL="$(conf_value upstream url)"
VENDOR_PATH="$(conf_value vendor path)"
require "[upstream] url" "$UPSTREAM_URL"
require "[vendor] path" "$VENDOR_PATH"

VENDOR="$ROOT/$VENDOR_PATH"
COMMIT_FILE="$VENDOR/UPSTREAM_COMMIT"

upstream_head() {
    git ls-remote "$UPSTREAM_URL" HEAD | cut -f1
}

recorded_commit() {
    if [ -f "$COMMIT_FILE" ]; then cat "$COMMIT_FILE"; fi
}

copy_allowlisted() {
    local source="$1" target="$2" path
    while IFS= read -r path; do
        if [ ! -e "$source/$path" ]; then
            echo "allowlisted path missing upstream: $path" >&2
            exit 1
        fi
        mkdir -p "$target/$(dirname "$path")"
        cp -R "$source/$path" "$target/$path"
    done < <(conf_section allowlist)
}

HEAD_COMMIT="$(upstream_head)"
if [ -z "$HEAD_COMMIT" ]; then
    echo "could not resolve upstream HEAD at $UPSTREAM_URL" >&2
    exit 1
fi

CURRENT="$(recorded_commit)"
if [ "$FORCE" -eq 0 ] && [ "$CURRENT" = "$HEAD_COMMIT" ]; then
    echo "$VENDOR_PATH is up to date at $HEAD_COMMIT"
    exit 0
fi

WORK="$(mktemp -d)"
trap 'rm -rf "${WORK:?}"' EXIT

git clone --quiet --depth 1 "$UPSTREAM_URL" "$WORK/upstream"
CLONED_COMMIT="$(git -C "$WORK/upstream" rev-parse HEAD)"

rm -rf "${ROOT:?}/${VENDOR_PATH:?}"
mkdir -p "$VENDOR"
copy_allowlisted "$WORK/upstream" "$VENDOR"
printf '%s\n' "$CLONED_COMMIT" > "$COMMIT_FILE"

echo "$VENDOR_PATH updated: ${CURRENT:-none} -> $CLONED_COMMIT"

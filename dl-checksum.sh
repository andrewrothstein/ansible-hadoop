#!/usr/bin/env sh
set -e
# downloads.apache.org only carries current releases; archive.apache.org has all
MIRROR=https://archive.apache.org/dist/hadoop/common
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl_ver()
{
    local ver="$1"
    local file="hadoop-${ver}.tar.gz"
    local url="${MIRROR}/hadoop-${ver}/${file}.sha512"
    local lchecksum="${DIR}/${file}.sha512"
    local hash
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lchecksum" "$url"
    # BSD style: SHA512 (hadoop-X.Y.Z.tar.gz) = <128 hex>
    hash=$(awk -v f="($file)" '$1 == "SHA512" && $2 == f && $3 == "=" { print $4 }' "$lchecksum")
    if ! printf '%s\n' "$hash" | grep -Eqx '[0-9a-f]{128}'; then
        echo "ERROR: no valid sha512 for $file in $url (got '$hash')" >&2
        exit 1
    fi
    printf "  # %s\n" "$url"
    printf "  '%s': sha512:%s\n" "$ver" "$hash"
}

for v in "${@:-3.5.0}"; do
    dl_ver "$v"
done

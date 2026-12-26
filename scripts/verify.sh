#!/usr/bin/env bash
# Downloads the originals and compares every file with the copies in this repository.
# Exit code 0: all are the same. Needs bash, curl, git, tar, sha256sum (or shasum) and diff.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
openssl_version=3.5.10
openssl_sha256=809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03
engine_commit=5f47a15601935d2499a0ad9b4ce5159ab3f5c4ba
libprov_commit=d5d381f71c90fe0c91f861784b715b189554f1f2

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failed=0

sha256() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
same() { # what, original, copy
    # Git keeps no empty folders. OpenSSL's tarball has some, where its submodules would be.
    find "$2" -type d -empty -delete
    if diff -r "$2" "$3" > "$work/diff"; then echo "same: $1 ($(find "$3" -type f | wc -l | tr -d ' ') files)"
    else echo "DIFFERENT: $1"; head -20 "$work/diff"; failed=1; fi
}
commit() { # address, commit, folder
    git init -q "$3.git"
    git -C "$3.git" fetch -q --depth 1 "$1" "$2"
    mkdir -p "$3"
    git -C "$3.git" archive "$2" | tar -x -C "$3"
}

curl -fsSL --proto '=https' -o "$work/openssl.tar.gz" \
    "https://github.com/openssl/openssl/releases/download/openssl-$openssl_version/openssl-$openssl_version.tar.gz"
seen=$(sha256 "$work/openssl.tar.gz")
if [ "$seen" != "$openssl_sha256" ]; then echo "DIFFERENT: the OpenSSL tarball's SHA-256 is $seen"; exit 1; fi
tar -xzf "$work/openssl.tar.gz" -C "$work"
same "openssl $openssl_version" "$work/openssl-$openssl_version" "$root/openssl"

commit https://github.com/gost-engine/engine "$engine_commit" "$work/engine"
named=$(git -C "$work/engine.git" ls-tree "$engine_commit" libprov | awk '{print $3}')
if [ "$named" != "$libprov_commit" ]; then echo "DIFFERENT: the engine names libprov $named"; failed=1; fi
commit https://github.com/provider-corner/libprov "$libprov_commit" "$work/libprov"
mkdir -p "$work/engine/libprov"
cp -R "$work/libprov/." "$work/engine/libprov/"
same "gost-engine $engine_commit with libprov" "$work/engine" "$root/gost-engine"
exit "$failed"

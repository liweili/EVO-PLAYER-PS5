#!/bin/sh
# wget wrapper with an offline fast path for pinned toolchain downloads.
#
# For every wget call in the image build (Dockerfile CMake/Ninja/zlib steps and
# the install-sdk / install-pacbrew / build-dav1d helper scripts), look up a
# pre-downloaded copy in /offline-cache keyed by the URL's basename. When found
# it is copied to the requested destination; otherwise the real wget runs with
# TLS verification disabled because this host uses a TLS-intercepting proxy.
#
# Drop files into <repo>/offline-cache/ before `docker compose build`. Filenames
# must match the URL basename (see offline-cache/README.txt). The directory is
# otherwise empty in CI, so GitHub Actions keeps using the network unchanged.

set -u

REAL_WGET=/usr/bin/wget
CACHE_DIR="${EVO_OFFLINE_CACHE:-/offline-cache}"

url=""
out=""
prev=""
for arg in "$@"; do
    if [ "$prev" = "-O" ]; then
        out="$arg"
    fi
    case "$arg" in
        http://*|https://*) url="$arg" ;;
    esac
    prev="$arg"
done

if [ -n "$url" ]; then
    base=$(basename "$url")
    # GitHub source archives are named by bare tag; accept a friendly alias too.
    candidates="$base"
    case "$base" in
        1.5.1.tar.gz) candidates="$base dav1d-1.5.1.tar.gz" ;;
    esac
    for name in $candidates; do
        if [ -f "$CACHE_DIR/$name" ]; then
            dest="$out"
            [ -z "$dest" ] && dest="$base"
            echo "==> [offline-cache] using $name -> $dest" >&2
            if cp "$CACHE_DIR/$name" "$dest"; then
                exit 0
            fi
            echo "==> [offline-cache] copy failed; falling back to network" >&2
            break
        fi
    done
fi

exec "$REAL_WGET" --no-check-certificate "$@"

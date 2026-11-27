#!/bin/bash
# Fetch the upstream tarball, verify it against upstream's published sum, and
# put it where dpkg-buildpackage expects the orig tarball.
#
# THIS IS WHERE THE AUTHORITATIVE CHECK HAPPENS, because dpkg-source unpacks
# the orig before debian/rules runs and so the build never sees the tarball.
# rules verifies the extracted binary separately against
# debian/upstream/binary-sha256.
#
# Upstream's sum covers the TARBALL here - which is worth checking rather than
# assuming, because the zellij package in this estate deals with an upstream
# whose published sum covers the BINARY INSIDE the archive, and checksumming
# the wrong one makes a good download look like tampering.
set -euo pipefail

version="${1:?usage: $0 <upstream-version>}"
here="$(cd "$(dirname "$0")" && pwd)"
target="rumdl-v${version}-x86_64-unknown-linux-musl.tar.gz"
base="https://github.com/rvben/rumdl/releases/download/v${version}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

cd "$work"
echo "fetching $target and its .sha256" >&2
curl -fsSL -o "$target" "${base}/${target}"
curl -fsSL -o "${target}.sha256" "${base}/${target}.sha256"

echo "verifying against upstream's published sum" >&2
sha256sum --check --strict "${target}.sha256"

cp "${target}.sha256" "$here/upstream/checksums"
cp "$target" "$here/../../rumdl_${version}.orig.tar.gz"
echo "wrote ../rumdl_${version}.orig.tar.gz" >&2

echo "NOTE: debian/upstream/binary-sha256 is NOT updated by this script." >&2
echo "After unpacking the new orig, refresh it with:" >&2
echo "  sha256sum rumdl > debian/upstream/binary-sha256" >&2

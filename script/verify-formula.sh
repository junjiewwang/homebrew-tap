#!/bin/bash
# Verify both architecture branches of Formula/kiri-link.rb against checksums.txt.
#
# Homebrew evaluates on_arch_conditional while the formula class is loaded, so
# each architecture needs its own `brew ruby` process with SimulateSystem.

set -euo pipefail

CHECKSUMS="${1:-checksums.txt}"
FORMULA="${FORMULA:-Formula/kiri-link.rb}"
REPO="https://github.com/junjiewwang/kiri-link"

[ -f "$CHECKSUMS" ] || { echo "verify-formula: missing $CHECKSUMS" >&2; exit 1; }
[ -f "$FORMULA" ] || { echo "verify-formula: missing $FORMULA" >&2; exit 1; }

name_for() {
  local suffix=$1 name
  name=$(awk '{ print $2 }' "$CHECKSUMS" | grep "_darwin_${suffix}\.tar\.gz$" || true)
  [ -n "$name" ] || { echo "verify-formula: no darwin_${suffix} archive in $CHECKSUMS" >&2; exit 1; }
  printf '%s' "$name"
}
sha_for() {
  local name=$1 sha
  sha=$(awk -v n="$name" '$2 == n { print $1 }' "$CHECKSUMS")
  [ -n "$sha" ] || { echo "verify-formula: no SHA-256 for $name" >&2; exit 1; }
  printf '%s' "$sha"
}

ARM_NAME=$(name_for arm64)
INTEL_NAME=$(name_for amd64)
VERSION=$(printf '%s' "$ARM_NAME" | sed -E 's/^kiri-link_(.+)_darwin_arm64\.tar\.gz$/\1/')
[ "$INTEL_NAME" = "kiri-link_${VERSION}_darwin_amd64.tar.gz" ] || {
  echo "verify-formula: archive versions disagree ($ARM_NAME / $INTEL_NAME)" >&2; exit 1;
}

# The installed host binary comes from a release archive, not a source build.
grep -q 'depends_on :macos' "$FORMULA" || { echo "verify-formula: missing depends_on :macos" >&2; exit 1; }
! grep -q 'depends_on "go"' "$FORMULA" || { echo "verify-formula: go build dependency is back" >&2; exit 1; }
! grep -q 'system "go", "build"' "$FORMULA" || { echo "verify-formula: source build is back" >&2; exit 1; }

for arch in arm intel; do
  if [ "$arch" = arm ]; then name=$ARM_NAME; else name=$INTEL_NAME; fi
  want_sha=$(sha_for "$name")
  want_url="${REPO}/releases/download/v${VERSION}/${name}"

  out=$(brew ruby -e 'Homebrew::SimulateSystem.with(arch: :'"$arch"') do
  load "'"$FORMULA"'"
  puts "#{KiriLink.version}|#{KiriLink.stable.url}|#{KiriLink.stable.checksum}"
end')
  IFS='|' read -r version url sha <<< "$out"

  [ "$version" = "$VERSION" ] || { echo "verify-formula: $arch version $version != $VERSION" >&2; exit 1; }
  [ "$url" = "$want_url" ] || { echo "verify-formula: $arch url $url != $want_url" >&2; exit 1; }
  [ "$sha" = "$want_sha" ] || { echo "verify-formula: $arch sha256 $sha != $want_sha" >&2; exit 1; }
  echo "verify-formula: $arch ok (version=$version sha256=$sha)"
done

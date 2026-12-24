#!/bin/bash
# Sync Formula/kiri-link.rb to a kiri-link release's two darwin archives.
#
# Usage: bash script/update-formula.sh TAG [CHECKSUMS_FILE]
#   TAG            release tag, vX.Y.Z; the two archive names and SHA-256s come
#                  from checksums.txt published with that release.
#   CHECKSUMS_FILE defaults to ./checksums.txt (download it before calling).
#
# Idempotent: a second run on the same tag rewrites identical content.

set -euo pipefail

TAG="${1:-}"
CHECKSUMS="${2:-checksums.txt}"
FORMULA="${FORMULA:-Formula/kiri-link.rb}"
REPO="https://github.com/junjiewwang/kiri-link"

if [[ ! "$TAG" =~ ^v[0-9]+\.[0-9]+\.[0-9]+(-[A-Za-z0-9.]+)?$ ]]; then
  echo "update-formula: expected a vX.Y.Z tag, got: $TAG" >&2
  exit 1
fi
[ -f "$CHECKSUMS" ] || { echo "update-formula: missing $CHECKSUMS" >&2; exit 1; }
[ -f "$FORMULA" ] || { echo "update-formula: missing $FORMULA" >&2; exit 1; }

VERSION="${TAG#v}"
ARM_NAME="kiri-link_${VERSION}_darwin_arm64.tar.gz"
INTEL_NAME="kiri-link_${VERSION}_darwin_amd64.tar.gz"

sha_for() {
  local name=$1 sha
  sha=$(awk -v n="$name" '$2 == n { print $1 }' "$CHECKSUMS")
  case "$sha" in
    [a-f0-9][a-f0-9][a-f0-9][a-f0-9][a-f0-9][a-f0-9][a-f0-9][a-f0-9]*) ;;
    *) echo "update-formula: no SHA-256 for $name in $CHECKSUMS" >&2; exit 1 ;;
  esac
  printf '%s' "$sha"
}

ARM_SHA=$(sha_for "$ARM_NAME")
INTEL_SHA=$(sha_for "$INTEL_NAME")
ARM_URL="${REPO}/releases/download/${TAG}/${ARM_NAME}"
INTEL_URL="${REPO}/releases/download/${TAG}/${INTEL_NAME}"

# Only the two on_arch_conditional blocks are rewritten; the rest of the
# formula (install, caveats, service) is left alone.
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
awk -v arm_url="$ARM_URL" -v intel_url="$INTEL_URL" \
    -v arm_sha="$ARM_SHA" -v intel_sha="$INTEL_SHA" '
  /^  url on_arch_conditional\($/    { mode = "url"; print; next }
  /^  sha256 on_arch_conditional\($/ { mode = "sha"; print; next }
  mode != "" && /^  \)$/             { mode = ""; print; next }
  mode == "url" && /^    arm:/        { sub(/"[^"]*"/, "\"" arm_url "\""); print; next }
  mode == "url" && /^    intel:/      { sub(/"[^"]*"/, "\"" intel_url "\""); print; next }
  mode == "sha" && /^    arm:/        { sub(/"[^"]*"/, "\"" arm_sha "\""); print; next }
  mode == "sha" && /^    intel:/      { sub(/"[^"]*"/, "\"" intel_sha "\""); print; next }
  { print }
' "$FORMULA" > "$tmp"

# Fail loudly if the formula shape changed and no replacement happened.
grep -qF "$ARM_URL" "$tmp" || { echo "update-formula: arm url not written" >&2; exit 1; }
grep -qF "$INTEL_URL" "$tmp" || { echo "update-formula: intel url not written" >&2; exit 1; }
grep -qF "$ARM_SHA" "$tmp" || { echo "update-formula: arm sha256 not written" >&2; exit 1; }
grep -qF "$INTEL_SHA" "$tmp" || { echo "update-formula: intel sha256 not written" >&2; exit 1; }

if cmp -s "$tmp" "$FORMULA"; then
  echo "update-formula: already at $TAG"
else
  cat "$tmp" > "$FORMULA"
  echo "update-formula: wrote $TAG (arm=$ARM_SHA intel=$INTEL_SHA)"
fi

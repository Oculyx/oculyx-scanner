#!/usr/bin/env bash
set -euo pipefail

REPO="Oculyx/oculyx-scanner"
VERSION="${OCULYX_VERSION:-latest}"
INSTALL_DIR="${OCULYX_INSTALL_DIR:-/usr/local/bin}"

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH="$(uname -m)"
case "$OS" in
  linux|darwin) ;;
  *) echo "Unsupported OS: $OS (download Windows zips from https://github.com/$REPO/releases)" >&2; exit 1 ;;
esac
case "$ARCH" in
  x86_64|amd64) ARCH="amd64" ;;
  arm64|aarch64) ARCH="arm64" ;;
  *) echo "Unsupported architecture: $ARCH" >&2; exit 1 ;;
esac

ARCHIVE="oculyx-scanner_${OS}_${ARCH}.tar.gz"
if [ "$VERSION" = "latest" ]; then
  BASE_URL="https://github.com/${REPO}/releases/latest/download"
else
  BASE_URL="https://github.com/${REPO}/releases/download/${VERSION}"
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading ${ARCHIVE} from ${BASE_URL}..."
curl -fsSL "${BASE_URL}/${ARCHIVE}" -o "${TMP}/${ARCHIVE}"
curl -fsSL "${BASE_URL}/checksums.txt" -o "${TMP}/checksums.txt"

EXPECTED="$(grep "  ${ARCHIVE}\$" "${TMP}/checksums.txt" | awk '{print $1}')"
if [ -z "$EXPECTED" ]; then
  echo "Checksum entry not found for ${ARCHIVE}" >&2
  exit 1
fi
if command -v sha256sum >/dev/null 2>&1; then
  ACTUAL="$(sha256sum "${TMP}/${ARCHIVE}" | awk '{print $1}')"
else
  ACTUAL="$(shasum -a 256 "${TMP}/${ARCHIVE}" | awk '{print $1}')"
fi
if [ "$EXPECTED" != "$ACTUAL" ]; then
  echo "SHA-256 checksum mismatch for ${ARCHIVE}" >&2
  exit 1
fi

tar -xzf "${TMP}/${ARCHIVE}" -C "$TMP"
chmod +x "${TMP}/oculyx-scanner"

if [ -w "$INSTALL_DIR" ]; then
  mv "${TMP}/oculyx-scanner" "${INSTALL_DIR}/oculyx-scanner"
else
  mkdir -p "${HOME}/.local/bin"
  mv "${TMP}/oculyx-scanner" "${HOME}/.local/bin/oculyx-scanner"
  INSTALL_DIR="${HOME}/.local/bin"
fi

echo "Installed oculyx-scanner to ${INSTALL_DIR}/oculyx-scanner"

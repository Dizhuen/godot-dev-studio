#!/usr/bin/env bash
# Idempotent Godot 4.8-stable bootstrapper (Linux x86_64 editor + optional export templates)
set -euo pipefail

GODOT_VERSION="${GODOT_VERSION:-4.8-stable}"
INSTALL_TEMPLATES="${INSTALL_TEMPLATES:-0}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_DIR="${ROOT_DIR}/.godot-bin"
GODOT_BIN="${BIN_DIR}/Godot_v${GODOT_VERSION}_linux.x86_64"
ZIP_NAME="Godot_v${GODOT_VERSION}_linux.x86_64.zip"
BASE_URL="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}"

mkdir -p "${BIN_DIR}"

if [[ ! -x "${GODOT_BIN}" ]]; then
  echo "==> Downloading Godot ${GODOT_VERSION} (Linux x86_64)..."
  curl -fsSL -o "${BIN_DIR}/${ZIP_NAME}" "${BASE_URL}/${ZIP_NAME}"
  unzip -qo "${BIN_DIR}/${ZIP_NAME}" -d "${BIN_DIR}"
  rm -f "${BIN_DIR}/${ZIP_NAME}"
  chmod +x "${GODOT_BIN}"
fi

ln -sf "${GODOT_BIN}" "${BIN_DIR}/godot"
echo "==> Godot ready: $("${BIN_DIR}/godot" --version)"

if [[ "${INSTALL_TEMPLATES}" == "1" ]]; then
  TEMPLATES_DIR="${HOME}/.local/share/godot/export_templates/${GODOT_VERSION/-/.}"
  if [[ ! -d "${TEMPLATES_DIR}" ]] || [[ -z "$(ls -A "${TEMPLATES_DIR}" 2>/dev/null || true)" ]]; then
    TPZ_NAME="Godot_v${GODOT_VERSION}_export_templates.tpz"
    echo "==> Downloading Godot ${GODOT_VERSION} export templates..."
    curl -fsSL -o "${BIN_DIR}/${TPZ_NAME}" "${BASE_URL}/${TPZ_NAME}"
    mkdir -p "${TEMPLATES_DIR}"
    unzip -qo -j "${BIN_DIR}/${TPZ_NAME}" 'templates/*' -d "${TEMPLATES_DIR}"
    rm -f "${BIN_DIR}/${TPZ_NAME}"
    echo "==> Export templates installed to ${TEMPLATES_DIR}"
  else
    echo "==> Export templates already present in ${TEMPLATES_DIR}"
  fi
fi

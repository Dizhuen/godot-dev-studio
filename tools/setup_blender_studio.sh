#!/usr/bin/env bash
set -euo pipefail

BLENDER_STUDIO_REPO="${BLENDER_STUDIO_REPO:-https://github.com/Dizhuen/blender-dev-studio.git}"
BLENDER_STUDIO_DIR="${BLENDER_STUDIO_DIR:-$(pwd)/.blender-studio}"

if [[ -d "${BLENDER_STUDIO_DIR}/.git" ]]; then
  echo "Updating existing Blender Dev Studio in ${BLENDER_STUDIO_DIR}..."
  git -C "${BLENDER_STUDIO_DIR}" fetch --depth 1 origin main
  git -C "${BLENDER_STUDIO_DIR}" reset --hard origin/main
else
  echo "Cloning ${BLENDER_STUDIO_REPO} into ${BLENDER_STUDIO_DIR}..."
  SAVED_BIN=""
  if [[ -d "${BLENDER_STUDIO_DIR}/.blender" ]]; then
    SAVED_BIN="$(mktemp -d)"
    mv "${BLENDER_STUDIO_DIR}/.blender" "${SAVED_BIN}/.blender"
  fi
  rm -rf "${BLENDER_STUDIO_DIR}"
  git clone --depth 1 "${BLENDER_STUDIO_REPO}" "${BLENDER_STUDIO_DIR}"
  if [[ -n "${SAVED_BIN}" && -d "${SAVED_BIN}/.blender" ]]; then
    mv "${SAVED_BIN}/.blender" "${BLENDER_STUDIO_DIR}/.blender"
    rm -rf "${SAVED_BIN}"
  fi
fi

echo "Verifying Blender Dev Studio integrity..."
python3 "${BLENDER_STUDIO_DIR}/tools/check_project.py"

echo "Setting up Blender 5.3.1 inside ${BLENDER_STUDIO_DIR}..."
(
  cd "${BLENDER_STUDIO_DIR}"
  bash tools/setup_blender.sh
)

echo "Blender Dev Studio bridge is ready at ${BLENDER_STUDIO_DIR}"

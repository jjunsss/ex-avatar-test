#!/bin/bash

# SMPL-X Extra Files Download Script
# Before running, register at https://smpl-x.is.tue.mpg.de/

urle () { [[ "${1}" ]] || return 1; local LANG=C i x; for (( i = 0; i < ${#1}; i++ )); do x="${1:i:1}"; [[ "${x}" == [a-zA-Z0-9.~-] ]] && echo -n "${x}" || printf '%%%02X' "'${x}"; done; echo; }

echo "========================================"
echo "SMPL-X Extra Files Download Script"
echo "========================================"
echo ""
echo "You must register at https://smpl-x.is.tue.mpg.de/ first"
echo ""

read -p "Username (SMPL-X): " username
read -sp "Password (SMPL-X): " password
echo ""

if [ -z "$username" ] || [ -z "$password" ]; then
    echo "Error: Username and password are required."
    exit 1
fi

if ! command -v wget >/dev/null 2>&1; then
    echo "Error: wget not found. Please install it first."
    exit 1
fi
if ! command -v unzip >/dev/null 2>&1; then
    echo "Error: unzip not found. Please install it first."
    exit 1
fi

username=$(urle "$username")
password=$(urle "$password")

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="${PROJECT_ROOT:-$(cd "${SCRIPT_DIR}/.." && pwd)}"
FITTING_SMPLX="${PROJECT_ROOT}/fitting/common/utils/human_model_files/smplx"
AVATAR_SMPLX="${PROJECT_ROOT}/avatar/common/utils/human_model_files/smplx"
TEMP_DIR="${TMPDIR:-/tmp}/smplx_download"
SMPLX_EXTRACT_DIR="${TEMP_DIR}/smplx"

mkdir -p "${TEMP_DIR}" "${FITTING_SMPLX}" "${AVATAR_SMPLX}"

echo ""
echo "Downloading SMPL-X v1.1 models and extras..."
if wget --post-data "username=$username&password=$password" \
  'https://download.is.tue.mpg.de/download.php?domain=smplx&sfile=models_smplx_v1_1.zip&resume=1' \
  -O "${TEMP_DIR}/models_smplx_v1_1.zip" --no-check-certificate --continue; then
    echo "Extracting SMPL-X models..."
    unzip -o "${TEMP_DIR}/models_smplx_v1_1.zip" -d "${SMPLX_EXTRACT_DIR}"

    # Copy extra files to both locations
    echo "Copying files to fitting and avatar directories..."

    MISSING=()

    copy_to_both() {
        local src="$1"
        cp "$src" "${FITTING_SMPLX}/"
        cp "$src" "${AVATAR_SMPLX}/"
    }

    find_and_copy() {
        local pattern="$1"
        local src
        src=$(find "${SMPLX_EXTRACT_DIR}" -type f -name "$pattern" | head -n 1)
        if [ -n "$src" ]; then
            copy_to_both "$src"
            echo "✓ ${pattern} copied"
        else
            echo "Warning: ${pattern} not found"
            MISSING+=("$pattern")
        fi
    }

    # Base models
    find_and_copy "SMPLX_FEMALE.npz"
    find_and_copy "SMPLX_MALE.npz"
    find_and_copy "SMPLX_NEUTRAL.npz"

    # Required extra files
    find_and_copy "MANO_SMPLX_vertex_ids.pkl"
    find_and_copy "SMPL-X__FLAME_vertex_ids.npy"
    find_and_copy "smplx_flip_correspondences.npz"

    # UV files (directory preferred)
    UV_DIR=$(find "${SMPLX_EXTRACT_DIR}" -type d -name "smplx_uv" | head -n 1)
    if [ -n "$UV_DIR" ]; then
        mkdir -p "${FITTING_SMPLX}/smplx_uv" "${AVATAR_SMPLX}/smplx_uv"
        cp -r "${UV_DIR}/." "${FITTING_SMPLX}/smplx_uv/"
        cp -r "${UV_DIR}/." "${AVATAR_SMPLX}/smplx_uv/"
        echo "✓ smplx_uv directory copied"
    else
        UV_FILE=$(find "${SMPLX_EXTRACT_DIR}" -type f -name "smplx_uv.obj" | head -n 1)
        if [ -n "$UV_FILE" ]; then
            mkdir -p "${FITTING_SMPLX}/smplx_uv" "${AVATAR_SMPLX}/smplx_uv"
            cp "$UV_FILE" "${FITTING_SMPLX}/smplx_uv/"
            cp "$UV_FILE" "${AVATAR_SMPLX}/smplx_uv/"
            echo "✓ smplx_uv.obj copied"
        else
            echo "Warning: smplx_uv.obj not found"
            MISSING+=("smplx_uv.obj")
        fi
    fi

    if [ ${#MISSING[@]} -gt 0 ]; then
        echo ""
        echo "Missing files:"
        for item in "${MISSING[@]}"; do
            echo "  - $item"
        done
    fi
else
    echo "Error: Failed to download models_smplx_v1_1.zip"
fi

echo ""
echo "========================================"
echo "Download Complete!"
echo "========================================"
echo ""
echo "Files in fitting/smplx:"
ls -lh "${FITTING_SMPLX}/"
echo ""
echo "Files in avatar/smplx:"
ls -lh "${AVATAR_SMPLX}/"

# Cleanup
echo ""
read -p "Clean up temporary files? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf "${TEMP_DIR}"
    echo "Temporary files removed."
fi

echo ""
echo "Done!"

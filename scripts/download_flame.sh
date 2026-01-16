#!/bin/bash

# FLAME Model Download Script
# Before running, register at https://flame.is.tue.mpg.de/

urle () { [[ "${1}" ]] || return 1; local LANG=C i x; for (( i = 0; i < ${#1}; i++ )); do x="${1:i:1}"; [[ "${x}" == [a-zA-Z0-9.~-] ]] && echo -n "${x}" || printf '%%%02X' "'${x}"; done; echo; }

echo "========================================"
echo "FLAME Model Download Script"
echo "========================================"
echo ""
echo "You must register at https://flame.is.tue.mpg.de/ first"
echo ""

read -p "Username (FLAME): " username
read -sp "Password (FLAME): " password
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
FITTING_FLAME="${PROJECT_ROOT}/fitting/common/utils/human_model_files/flame"
AVATAR_FLAME="${PROJECT_ROOT}/avatar/common/utils/human_model_files/flame"
TEMP_DIR="${TMPDIR:-/tmp}/flame_download"

mkdir -p "${TEMP_DIR}" "${FITTING_FLAME}/2019" "${AVATAR_FLAME}/2019"

echo ""
echo "Downloading FLAME 2020..."
if wget --post-data "username=$username&password=$password" \
  'https://download.is.tue.mpg.de/download.php?domain=flame&sfile=FLAME2020.zip&resume=1' \
  -O "${TEMP_DIR}/FLAME2020.zip" --no-check-certificate --continue; then
    echo "Extracting FLAME 2020..."
    unzip -o "${TEMP_DIR}/FLAME2020.zip" -d "${TEMP_DIR}/FLAME2020"

    # Copy to both locations
    if [ -f "${TEMP_DIR}/FLAME2020/generic_model.pkl" ]; then
        cp "${TEMP_DIR}/FLAME2020/generic_model.pkl" "${FITTING_FLAME}/2019/"
        cp "${TEMP_DIR}/FLAME2020/generic_model.pkl" "${AVATAR_FLAME}/2019/"
        echo "✓ generic_model.pkl copied"
    else
        echo "Warning: generic_model.pkl not found in FLAME2020.zip"
    fi
else
    echo "Error: Failed to download FLAME2020.zip"
fi

echo ""
echo "Downloading FLAME 2019 (v1.0)..."
if wget --post-data "username=$username&password=$password" \
  'https://download.is.tue.mpg.de/download.php?domain=flame&resume=1&sfile=FLAME_texture_data.zip' \
  -O "${TEMP_DIR}/FLAME_texture_data.zip" --no-check-certificate --continue; then
    echo "Extracting texture data..."
    unzip -o "${TEMP_DIR}/FLAME_texture_data.zip" -d "${TEMP_DIR}/texture"
else
    echo "Error: Failed to download FLAME_texture_data.zip"
fi

echo ""
echo "Downloading FLAME models (male, female, neutral)..."
if wget --post-data "username=$username&password=$password" \
  'https://download.is.tue.mpg.de/download.php?domain=flame&sfile=FLAME_models.zip&resume=1' \
  -O "${TEMP_DIR}/FLAME_models.zip" --no-check-certificate --continue; then
    echo "Extracting FLAME models..."
    unzip -o "${TEMP_DIR}/FLAME_models.zip" -d "${TEMP_DIR}/models"

    # Copy all pkl files
    find "${TEMP_DIR}/models" -name "*.pkl" -exec cp {} "${FITTING_FLAME}/" \;
    find "${TEMP_DIR}/models" -name "*.pkl" -exec cp {} "${AVATAR_FLAME}/" \;

    # Copy texture if exists
    if [ -d "${TEMP_DIR}/texture" ]; then
        find "${TEMP_DIR}/texture" -name "*.npz" -exec cp {} "${FITTING_FLAME}/" \;
        find "${TEMP_DIR}/texture" -name "*.npz" -exec cp {} "${AVATAR_FLAME}/" \;
        find "${TEMP_DIR}/texture" -name "*.npy" -exec cp {} "${FITTING_FLAME}/" \;
        find "${TEMP_DIR}/texture" -name "*.npy" -exec cp {} "${AVATAR_FLAME}/" \;
        find "${TEMP_DIR}/texture" -name "*.pkl" -exec cp {} "${FITTING_FLAME}/" \;
        find "${TEMP_DIR}/texture" -name "*.pkl" -exec cp {} "${AVATAR_FLAME}/" \;
    fi
else
    echo "Error: Failed to download FLAME_models.zip"
fi

echo ""
echo "========================================"
echo "Download Complete!"
echo "========================================"
echo ""
echo "Files in fitting/flame:"
ls -lh "${FITTING_FLAME}/"
echo ""
echo "Files in avatar/flame:"
ls -lh "${AVATAR_FLAME}/"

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

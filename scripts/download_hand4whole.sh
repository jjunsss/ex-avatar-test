#!/bin/bash

# Hand4Whole Snapshot Download Script

echo "========================================"
echo "Hand4Whole Snapshot Download"
echo "========================================"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="${PROJECT_ROOT:-$(cd "${SCRIPT_DIR}/.." && pwd)}"
HAND4WHOLE_DIR="${PROJECT_ROOT}/fitting/tools/Hand4Whole_RELEASE/demo"

mkdir -p ${HAND4WHOLE_DIR}

echo ""
echo "Downloading snapshot_6.pth.tar from Google Drive..."
echo "File ID: 1r0LfI_ATI8NmhOj4y8eqLlEDdNQj5SCV"

# Use gdown for Google Drive download (install if needed)
if ! command -v gdown &> /dev/null; then
    echo "Installing gdown..."
    pip install -q gdown
fi

gdown --id 1r0LfI_ATI8NmhOj4y8eqLlEDdNQj5SCV -O "${HAND4WHOLE_DIR}/snapshot_6.pth.tar"

if [ $? -eq 0 ] && [ -f "${HAND4WHOLE_DIR}/snapshot_6.pth.tar" ]; then
    echo ""
    echo "✓ Download complete!"
    echo ""
    echo "File location:"
    ls -lh ${HAND4WHOLE_DIR}/snapshot_6.pth.tar
else
    echo ""
    echo "✗ Download failed!"
    echo "Please download manually from:"
    echo "https://drive.google.com/file/d/1r0LfI_ATI8NmhOj4y8eqLlEDdNQj5SCV/view?usp=sharing"
    echo ""
    echo "Save to: ${HAND4WHOLE_DIR}/snapshot_6.pth.tar"
fi

echo ""
echo "Done!"

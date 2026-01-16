#!/bin/bash
set -e

# ExAvatar Installation Script
# This script automates the installation of ExAvatar_RELEASE dependencies

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="${PROJECT_ROOT:-${SCRIPT_DIR}}"
TOOLS_DIR="${PROJECT_ROOT}/fitting/tools"
SMPLX_SOURCE="${SMPLX_SOURCE:-/workspace/data/jjunsss/human_models/PromptHMR/data/body_models/smplx}"

echo "=============================================="
echo "ExAvatar Installation Script"
echo "=============================================="

# Step 1: Create conda environment
echo ""
echo "[Step 1/8] Creating conda environment..."
cd ${PROJECT_ROOT}

# Check if environment already exists
if conda env list | grep -q "exavatar"; then
    echo "Environment 'exavatar' already exists. Updating..."
    conda env update -f environment.yml --prune || true
else
    echo "Creating new environment 'exavatar'..."
    conda env create -f environment.yml || {
        echo "Failed to create environment. Trying with flexible channel priority..."
        conda config --set channel_priority flexible
        conda env create -f environment.yml
    }
fi

echo "[Step 1/8] Done!"

# Step 2: Clone external repositories
echo ""
echo "[Step 2/8] Cloning external repositories..."
cd ${TOOLS_DIR}

# DECA
if [ ! -d "DECA" ]; then
    echo "Cloning DECA..."
    git clone https://github.com/yfeng95/DECA.git
else
    echo "DECA already exists, skipping..."
fi

# Hand4Whole
if [ ! -d "Hand4Whole_RELEASE" ]; then
    echo "Cloning Hand4Whole..."
    git clone https://github.com/mks0601/Hand4Whole_RELEASE.git
else
    echo "Hand4Whole already exists, skipping..."
fi

# MMPose
if [ ! -d "mmpose" ]; then
    echo "Cloning MMPose..."
    git clone https://github.com/open-mmlab/mmpose.git
else
    echo "MMPose already exists, skipping..."
fi

# Segment Anything
if [ ! -d "segment-anything" ]; then
    echo "Cloning Segment Anything..."
    git clone https://github.com/facebookresearch/segment-anything.git
else
    echo "Segment Anything already exists, skipping..."
fi

# Depth-Anything-V2
if [ ! -d "Depth-Anything-V2" ]; then
    echo "Cloning Depth-Anything-V2..."
    git clone https://github.com/DepthAnything/Depth-Anything-V2.git
else
    echo "Depth-Anything-V2 already exists, skipping..."
fi

# diff-gaussian-rasterization-depth
if [ ! -d "diff-gaussian-rasterization-depth" ]; then
    echo "Cloning diff-gaussian-rasterization-depth..."
    git clone https://github.com/leo-frank/diff-gaussian-rasterization-depth.git
else
    echo "diff-gaussian-rasterization-depth already exists, skipping..."
fi

echo "[Step 2/8] Done!"

# Step 3: Install packages (requires conda env activation)
echo ""
echo "[Step 3/8] Installing packages..."
echo "NOTE: Run the following commands manually after activating conda environment:"
echo ""
echo "  conda activate exavatar"
echo "  cd ${TOOLS_DIR}/mmpose && pip install -v -e ."
echo "  cd ${TOOLS_DIR}/segment-anything && pip install -e ."
echo "  cd ${TOOLS_DIR}/diff-gaussian-rasterization-depth && pip install -e ."
echo ""

# Step 4: Copy custom code
echo ""
echo "[Step 4/8] Copying custom code..."
cd ${TOOLS_DIR}
if [ -f "copy_code.py" ]; then
    echo "NOTE: Run 'python copy_code.py' after activating conda environment"
else
    echo "Warning: copy_code.py not found!"
fi

echo "[Step 4/8] Done!"

# Step 5: Download public checkpoints
echo ""
echo "[Step 5/8] Downloading public checkpoints..."

# SAM model
cd ${TOOLS_DIR}/segment-anything
if [ ! -f "sam_vit_h_4b8939.pth" ]; then
    echo "Downloading SAM model..."
    wget -q --show-progress https://dl.fbaipublicfiles.com/segment_anything/sam_vit_h_4b8939.pth
else
    echo "SAM model already exists, skipping..."
fi

# MMPose models
cd ${TOOLS_DIR}/mmpose
if [ ! -f "rtmdet_m_8xb32-100e_coco-obj365-person-235e8209.pth" ]; then
    echo "Downloading RTMDet model..."
    wget -q --show-progress https://download.openmmlab.com/mmpose/v1/projects/rtmposev1/rtmdet_m_8xb32-100e_coco-obj365-person-235e8209.pth
else
    echo "RTMDet model already exists, skipping..."
fi

if [ ! -f "dw-ll_ucoco_384.pth" ]; then
    echo "Downloading DWPose model..."
    wget -q --show-progress https://download.openmmlab.com/mmpose/v1/projects/rtmposev1/dw-ll_ucoco_384.pth
else
    echo "DWPose model already exists, skipping..."
fi

# Depth-Anything-V2 model
cd ${TOOLS_DIR}/Depth-Anything-V2
mkdir -p checkpoints
cd checkpoints
if [ ! -f "depth_anything_v2_vitl.pth" ]; then
    echo "Downloading Depth-Anything-V2 model..."
    wget -q --show-progress https://huggingface.co/depth-anything/Depth-Anything-V2-Large/resolve/main/depth_anything_v2_vitl.pth
else
    echo "Depth-Anything-V2 model already exists, skipping..."
fi

echo "[Step 5/8] Done!"

# Step 6: Setup SMPL-X files (symlink)
echo ""
echo "[Step 6/8] Setting up SMPL-X files..."

FITTING_SMPLX="${PROJECT_ROOT}/fitting/common/utils/human_model_files/smplx"
AVATAR_SMPLX="${PROJECT_ROOT}/avatar/common/utils/human_model_files/smplx"

mkdir -p ${FITTING_SMPLX}
mkdir -p ${AVATAR_SMPLX}

# Create symlinks for existing SMPL-X files
for file in SMPLX_FEMALE.npz SMPLX_MALE.npz SMPLX_NEUTRAL.npz; do
    if [ -f "${SMPLX_SOURCE}/${file}" ]; then
        if [ ! -f "${FITTING_SMPLX}/${file}" ]; then
            ln -s "${SMPLX_SOURCE}/${file}" "${FITTING_SMPLX}/${file}"
            echo "Linked ${file} to fitting/smplx/"
        fi
        if [ ! -f "${AVATAR_SMPLX}/${file}" ]; then
            ln -s "${SMPLX_SOURCE}/${file}" "${AVATAR_SMPLX}/${file}"
            echo "Linked ${file} to avatar/smplx/"
        fi
    else
        echo "Warning: ${file} not found in source!"
    fi
done

echo "[Step 6/8] Done!"

# Step 7: Setup FLAME directories
echo ""
echo "[Step 7/8] Setting up FLAME directories..."

FITTING_FLAME="${PROJECT_ROOT}/fitting/common/utils/human_model_files/flame"
AVATAR_FLAME="${PROJECT_ROOT}/avatar/common/utils/human_model_files/flame"

mkdir -p ${FITTING_FLAME}
mkdir -p ${FITTING_FLAME}/2019
mkdir -p ${AVATAR_FLAME}
mkdir -p ${AVATAR_FLAME}/2019

echo "FLAME directories created. Please download FLAME models manually:"
echo "  URL: https://flame.is.tue.mpg.de/download.php"
echo "  Place files in: ${FITTING_FLAME}/"
echo "[Step 7/8] Done!"

# Step 8: Install COLMAP
echo ""
echo "[Step 8/8] Installing COLMAP..."
if command -v colmap &> /dev/null; then
    echo "COLMAP already installed."
else
    echo "Installing COLMAP..."
    apt-get update && apt-get install -y colmap || echo "Failed to install COLMAP. Try: sudo apt-get install colmap"
fi

echo "[Step 8/8] Done!"

echo ""
echo "=============================================="
echo "Installation Summary"
echo "=============================================="
echo ""
echo "Automated steps completed:"
echo "  [x] External repositories cloned"
echo "  [x] Public checkpoints downloaded"
echo "  [x] SMPL-X files linked (basic)"
echo "  [x] FLAME directories created"
echo ""
echo "MANUAL STEPS REQUIRED:"
echo ""
echo "1. Activate conda environment and install packages:"
echo "   conda activate exavatar"
echo "   cd ${TOOLS_DIR}/mmpose && pip install -v -e ."
echo "   cd ${TOOLS_DIR}/segment-anything && pip install -e ."
echo "   cd ${TOOLS_DIR}/diff-gaussian-rasterization-depth && pip install -e ."
echo ""
echo "2. Copy custom code:"
echo "   cd ${TOOLS_DIR} && python copy_code.py"
echo ""
echo "3. Download FLAME models (requires license):"
echo "   URL: https://flame.is.tue.mpg.de/download.php"
echo "   Place in: ${FITTING_FLAME}/"
echo ""
echo "4. Download additional SMPL-X files (requires license):"
echo "   URL: https://smpl-x.is.tue.mpg.de/download.php"
echo "   Files needed: MANO_SMPLX_vertex_ids.pkl, SMPL-X__FLAME_vertex_ids.npy, smplx_flip_correspondences.npz"
echo ""
echo "5. Download DECA models:"
echo "   cd ${TOOLS_DIR}/DECA && bash fetch_data.sh"
echo ""
echo "6. Download Hand4Whole snapshot from GitHub release"
echo ""
echo "=============================================="

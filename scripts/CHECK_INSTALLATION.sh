#!/bin/bash

# ExAvatar Installation Check Script

echo "=========================================="
echo "ExAvatar 설치 상태 체크"
echo "=========================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="${PROJECT_ROOT:-$(cd "${SCRIPT_DIR}/.." && pwd)}"

# 1. Hand4Whole Check
echo "1. Hand4Whole Snapshot"
HAND4WHOLE_FILE="${PROJECT_ROOT}/fitting/tools/Hand4Whole_RELEASE/demo/snapshot_6.pth.tar"
if [ -f "$HAND4WHOLE_FILE" ]; then
    echo "   ✅ 완료: $(ls -lh $HAND4WHOLE_FILE | awk '{print $5}')"
else
    echo "   ❌ 없음: snapshot_6.pth.tar"
fi
echo ""

# 2. FLAME Models Check
echo "2. FLAME 모델 (필수 7개)"
FLAME_DIR="${PROJECT_ROOT}/fitting/common/utils/human_model_files/flame"
FLAME_FILES=(
    "FLAME_FEMALE.pkl"
    "FLAME_MALE.pkl"
    "FLAME_NEUTRAL.pkl"
    "flame_dynamic_embedding.npy"
    "flame_static_embedding.pkl"
    "FLAME_texture.npz"
    "2019/generic_model.pkl"
)

FLAME_COUNT=0
for file in "${FLAME_FILES[@]}"; do
    if [ -f "$FLAME_DIR/$file" ]; then
        echo "   ✅ $file"
        ((FLAME_COUNT++))
    else
        echo "   ❌ $file"
    fi
done
echo "   총: $FLAME_COUNT / ${#FLAME_FILES[@]}"
echo ""

# 3. SMPL-X Extra Files Check
echo "3. SMPL-X 추가 파일 (필수 3개)"
SMPLX_DIR="${PROJECT_ROOT}/fitting/common/utils/human_model_files/smplx"
SMPLX_FILES=(
    "MANO_SMPLX_vertex_ids.pkl"
    "SMPL-X__FLAME_vertex_ids.npy"
    "smplx_flip_correspondences.npz"
)

SMPLX_COUNT=0
for file in "${SMPLX_FILES[@]}"; do
    if [ -f "$SMPLX_DIR/$file" ]; then
        echo "   ✅ $file"
        ((SMPLX_COUNT++))
    else
        echo "   ❌ $file"
    fi
done
echo "   총: $SMPLX_COUNT / ${#SMPLX_FILES[@]}"
echo ""

# 4. SMPL-X Basic Files Check
echo "4. SMPL-X 기본/UV 파일 (4개)"
BASIC_FILES=(
    "SMPLX_FEMALE.npz"
    "SMPLX_MALE.npz"
    "SMPLX_NEUTRAL.npz"
    "smplx_uv/smplx_uv.obj"
)

BASIC_COUNT=0
for file in "${BASIC_FILES[@]}"; do
    if [ -L "$SMPLX_DIR/$file" ] || [ -f "$SMPLX_DIR/$file" ]; then
        echo "   ✅ $file"
        ((BASIC_COUNT++))
    else
        echo "   ❌ $file"
    fi
done
echo "   총: $BASIC_COUNT / ${#BASIC_FILES[@]}"
echo ""

# 5. Checkpoints Check
echo "5. 체크포인트 파일들"
CHECKPOINTS=(
    "fitting/tools/segment-anything/sam_vit_h_4b8939.pth"
    "fitting/tools/mmpose/rtmdet_m_8xb32-100e_coco-obj365-person-235e8209.pth"
    "fitting/tools/mmpose/dw-ll_ucoco_384.pth"
    "fitting/tools/Depth-Anything-V2/checkpoints/depth_anything_v2_vitl.pth"
)

CHECKPOINT_COUNT=0
for file in "${CHECKPOINTS[@]}"; do
    if [ -f "${PROJECT_ROOT}/$file" ]; then
        SIZE=$(ls -lh "${PROJECT_ROOT}/$file" | awk '{print $5}')
        echo "   ✅ $(basename $file) ($SIZE)"
        ((CHECKPOINT_COUNT++))
    else
        echo "   ❌ $(basename $file)"
    fi
done
echo "   총: $CHECKPOINT_COUNT / ${#CHECKPOINTS[@]}"
echo ""

# 6. Conda Environment Check
echo "6. Conda 환경"
if conda env list | grep -q "exavatar"; then
    echo "   ✅ exavatar 환경 존재"
else
    echo "   ❌ exavatar 환경 없음"
fi
echo ""

# Summary
echo "=========================================="
echo "요약"
echo "=========================================="
TOTAL=$((1 + ${#FLAME_FILES[@]} + ${#SMPLX_FILES[@]} + ${#BASIC_FILES[@]} + ${#CHECKPOINTS[@]} + 1))
COMPLETED=$((BASIC_COUNT + CHECKPOINT_COUNT))
if [ -f "$HAND4WHOLE_FILE" ]; then
    ((COMPLETED++))
fi
COMPLETED=$((COMPLETED + FLAME_COUNT + SMPLX_COUNT))
if conda env list | grep -q "exavatar"; then
    ((COMPLETED++))
fi

echo "전체 진행률: $COMPLETED / $TOTAL"
echo ""

# Missing Items
MISSING=()
if [ ! -f "$HAND4WHOLE_FILE" ]; then
    MISSING+=("Hand4Whole snapshot")
fi
if [ $FLAME_COUNT -lt ${#FLAME_FILES[@]} ]; then
    MISSING+=("FLAME 모델 (${FLAME_COUNT}/${#FLAME_FILES[@]})")
fi
if [ $SMPLX_COUNT -lt ${#SMPLX_FILES[@]} ]; then
    MISSING+=("SMPL-X 추가 파일 (${SMPLX_COUNT}/${#SMPLX_FILES[@]})")
fi
if [ $BASIC_COUNT -lt ${#BASIC_FILES[@]} ]; then
    MISSING+=("SMPL-X 기본 파일 (${BASIC_COUNT}/${#BASIC_FILES[@]})")
fi

if [ ${#MISSING[@]} -gt 0 ]; then
    echo "필요한 다운로드:"
    for item in "${MISSING[@]}"; do
        echo "  - $item"
    done
    echo ""
    echo "다운로드 방법:"
    if [[ " ${MISSING[@]} " =~ "Hand4Whole" ]]; then
        echo "  ./scripts/download_hand4whole.sh"
    fi
    if [[ " ${MISSING[@]} " =~ "FLAME" ]]; then
        echo "  ./scripts/download_flame.sh"
    fi
    if [[ " ${MISSING[@]} " =~ "SMPL-X" ]]; then
        echo "  ./scripts/download_smplx_extra.sh"
    fi
else
    echo "✅ 모든 파일이 준비되었습니다!"
fi

echo ""
echo "=========================================="

#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

LLVM_BIN="$ROOT/../llvm-install/bin"
STENCIL_OPT="$ROOT/build/bin/stencil-opt"
MLIR_OPT="$LLVM_BIN/mlir-opt"
MLIR_TRANSLATE="$LLVM_BIN/mlir-translate"
LLC="$LLVM_BIN/llc"

PB_DIR="$ROOT/third_party/polybench-c-3.2"
OUTPUT_DIR="$ROOT/build/task4"

echo "=========================================="
echo "Task 4: MLIR vs original PolyBench/C 3.2"
echo "=========================================="

# Check tools.
for tool in "$STENCIL_OPT" "$MLIR_OPT" "$MLIR_TRANSLATE" "$LLC"; do
    if [[ ! -x "$tool" ]]; then
        echo "ERROR: Tool not found: $tool"
        exit 1
    fi
done

# Check sources.
for source in \
    kernels.mlir \
    driver_polybench_compare.c \
    polybench_jacobi_wrapper.c \
    polybench_seidel_wrapper.c \
    "$PB_DIR/utilities/polybench.c" \
    "$PB_DIR/stencils/jacobi-2d-imper/jacobi-2d-imper.c" \
    "$PB_DIR/stencils/seidel-2d/seidel-2d.c"
do
    if [[ ! -f "$source" ]]; then
        echo "ERROR: Source file not found: $source"
        exit 1
    fi
done

mkdir -p "$OUTPUT_DIR"

echo
echo "[1/6] Lowering Stencil dialect..."
"$STENCIL_OPT" kernels.mlir \
    --lower-stencil \
    -o kernels_lowered.mlir

echo
echo "[2/6] Lowering to LLVM dialect..."
"$MLIR_OPT" kernels_lowered.mlir \
    --convert-linalg-to-loops \
    --expand-strided-metadata \
    --lower-affine \
    --convert-scf-to-cf \
    --convert-to-llvm \
    --reconcile-unrealized-casts \
    -o kernels_llvm.mlir

echo
echo "[3/6] Translating to LLVM IR..."
"$MLIR_TRANSLATE" --mlir-to-llvmir kernels_llvm.mlir \
    -o kernels.ll

echo
echo "[4/6] Compiling MLIR kernel..."
"$LLC" -filetype=obj kernels.ll \
    -o "$OUTPUT_DIR/kernels.o"

echo
echo "[5/6] Compiling and linking original PolyBench/C..."
clang -std=c11 -O0 -mmacosx-version-min=26.0 \
    -I"$PB_DIR/utilities" \
    driver_polybench_compare.c \
    polybench_jacobi_wrapper.c \
    polybench_seidel_wrapper.c \
    "$PB_DIR/utilities/polybench.c" \
    "$OUTPUT_DIR/kernels.o" \
    -lm \
    -o "$OUTPUT_DIR/compare_polybench"

echo
echo "[6/6] Running comparisons..."
"$OUTPUT_DIR/compare_polybench"

echo
echo "=========================================="
echo "Task 4 completed successfully!"
echo "=========================================="

#!/bin/bash
set -euo pipefail

SUBMISSION_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PART1_ROOT="$SUBMISSION_ROOT/PART1"
MLIR_BIN="${MLIR_BIN:-$SUBMISSION_ROOT/llvm-install/bin}"
INPUT="$PART1_ROOT/inputs"
OUTPUT="$PART1_ROOT/outputs"

MLIR_OPT="$MLIR_BIN/mlir-opt"
MLIR_TRANSLATE="$MLIR_BIN/mlir-translate"
LLC="$MLIR_BIN/llc"

CLANG="${CLANG:-clang}"

mkdir -p "$OUTPUT"

lower_to_llvm() {
    local NAME="$1"
    local SOURCE="$2"

    echo "=== Lowering $NAME to LLVM dialect ==="

    "$MLIR_OPT" "$SOURCE" \
        -convert-scf-to-cf \
        -o "$OUTPUT/${NAME}_cf.mlir"

    "$MLIR_OPT" "$OUTPUT/${NAME}_cf.mlir" \
        -memref-expand \
        -o "$OUTPUT/${NAME}_memref_expanded.mlir"

    "$MLIR_OPT" "$OUTPUT/${NAME}_memref_expanded.mlir" \
        -convert-arith-to-llvm \
        -o "$OUTPUT/${NAME}_arith_llvm.mlir"

    "$MLIR_OPT" "$OUTPUT/${NAME}_arith_llvm.mlir" \
        -convert-index-to-llvm \
        -o "$OUTPUT/${NAME}_index_llvm.mlir"

    "$MLIR_OPT" "$OUTPUT/${NAME}_index_llvm.mlir" \
        -finalize-memref-to-llvm \
        -o "$OUTPUT/${NAME}_memref_llvm.mlir"

    "$MLIR_OPT" "$OUTPUT/${NAME}_memref_llvm.mlir" \
        -convert-func-to-llvm \
        -o "$OUTPUT/${NAME}_func_llvm.mlir"

    "$MLIR_OPT" "$OUTPUT/${NAME}_func_llvm.mlir" \
        -convert-cf-to-llvm \
        -o "$OUTPUT/${NAME}_cf_llvm.mlir"

    "$MLIR_OPT" "$OUTPUT/${NAME}_cf_llvm.mlir" \
        -reconcile-unrealized-casts \
        -o "$OUTPUT/${NAME}_llvm.mlir"

    echo "=== Translating $NAME to LLVM IR ==="

    "$MLIR_TRANSLATE" \
        --mlir-to-llvmir "$OUTPUT/${NAME}_llvm.mlir" \
        -o "$OUTPUT/${NAME}.ll"

    echo "=== Compiling $NAME to object file ==="

    "$LLC" -filetype=obj \
        "$OUTPUT/${NAME}.ll" \
        -o "$OUTPUT/${NAME}.o"

    echo "Generated $OUTPUT/${NAME}.o"
}

# Original loop order: i, j, k
lower_to_llvm \
    "matmul_generic" \
    "$OUTPUT/matmul_generic_scf.mlir"

# Interchanged loop order: i, k, j
lower_to_llvm \
    "matmul_interchanged" \
    "$OUTPUT/matmul_interchanged_scf.mlir"

echo "=== Linking executables ==="

"$CLANG" \
    "$INPUT/test_matmul.c" \
    "$OUTPUT/matmul_generic.o" \
    -o "$OUTPUT/test_matmul"

"$CLANG" \
    "$INPUT/test_matmul.c" \
    "$OUTPUT/matmul_interchanged.o" \
    -o "$OUTPUT/test_matmul_interchanged"

echo "=== Running original implementation ==="
"$OUTPUT/test_matmul"

echo "=== Running interchanged implementation ==="
"$OUTPUT/test_matmul_interchanged"

echo "=== Task 5 completed ==="

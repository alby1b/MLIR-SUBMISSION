#!/bin/bash
set -euo pipefail

SUBMISSION_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PART1_ROOT="$SUBMISSION_ROOT/PART1"
MLIR_BIN="${MLIR_BIN:-$SUBMISSION_ROOT/llvm-install/bin}"
INPUT="$PART1_ROOT/inputs"
OUTPUT="$PART1_ROOT/outputs"

mkdir -p "$OUTPUT"

echo "=== Task 4: Loop interchange ==="

# Apply the interchange transformation
"$MLIR_BIN/mlir-opt" \
    "$INPUT/matmul_generic.mlir" \
    --pass-pipeline="builtin.module(transform-preload-library{transform-library-paths=$INPUT/interchange_transform.mlir},transform-interpreter)" \
    -o "$OUTPUT/matmul_generic_interchanged.mlir"

# Lower the interchanged Linalg operation to SCF loops
"$MLIR_BIN/mlir-opt" \
    "$OUTPUT/matmul_generic_interchanged.mlir" \
    -convert-linalg-to-loops \
    -o "$OUTPUT/matmul_interchanged_scf.mlir"

# Lower the interchanged Linalg operation to Affine loops
"$MLIR_BIN/mlir-opt" \
    "$OUTPUT/matmul_generic_interchanged.mlir" \
    -convert-linalg-to-affine-loops \
    -o "$OUTPUT/matmul_interchanged_affine.mlir"

echo "Generated:"
echo "$OUTPUT/matmul_generic_interchanged.mlir"
echo "$OUTPUT/matmul_interchanged_scf.mlir"
echo "$OUTPUT/matmul_interchanged_affine.mlir"

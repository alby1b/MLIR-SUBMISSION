#!/bin/bash
set -euo pipefail

SUBMISSION_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PART1_ROOT="$SUBMISSION_ROOT/PART1"
MLIR_BIN="${MLIR_BIN:-$SUBMISSION_ROOT/llvm-install/bin}"
INPUT="$PART1_ROOT/inputs"
OUTPUT="$PART1_ROOT/outputs"

mkdir -p "$OUTPUT"

echo "=== Task 3: Lower Linalg to loops ==="

# Convert Linalg generic to SCF loops
"$MLIR_BIN/mlir-opt" \
    "$INPUT/matmul_generic.mlir" \
    -convert-linalg-to-loops \
    -o "$OUTPUT/matmul_generic_scf.mlir"

# Convert Linalg generic to Affine loops
"$MLIR_BIN/mlir-opt" \
    "$INPUT/matmul_generic.mlir" \
    -convert-linalg-to-affine-loops \
    -o "$OUTPUT/matmul_generic_affine.mlir"

echo "Generated:"
echo "$OUTPUT/matmul_generic_scf.mlir"
echo "$OUTPUT/matmul_generic_affine.mlir"

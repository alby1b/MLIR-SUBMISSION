#!/bin/bash
set -euo pipefail

# Paths
SUBMISSION_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PART1_ROOT="$SUBMISSION_ROOT/PART1"
MLIR_BIN="${MLIR_BIN:-$SUBMISSION_ROOT/llvm-install/bin}"
INPUT="$PART1_ROOT/inputs"
OUTPUT="$PART1_ROOT/outputs"

mkdir -p "$OUTPUT"

echo "=== Task 2: Generalize named Linalg operations ==="

"$MLIR_BIN/mlir-opt" \
    "$INPUT/matmul_named.mlir" \
    -linalg-generalize-named-ops \
    -o "$OUTPUT/matmul_named_generalized.mlir"

echo "Generated:"
echo "$OUTPUT/matmul_named_generalized.mlir"

cat "$OUTPUT/matmul_named_generalized.mlir"

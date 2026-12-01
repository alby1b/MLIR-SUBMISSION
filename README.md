# MLIR Project Submission

This repository contains two assignments based on MLIR (Multi-Level Intermediate Representation) and LLVM.

## Project structure

- `final_report.pdf`: final report.
- `PART1/`: MLIR Linalg transformations and LLVM lowering.
- `PART2/`: custom Stencil dialect and PolyBench/C comparison.

## Part 1 — MLIR Linalg transformations and LLVM lowering

Part 1 explores matrix multiplication, including generalization of named Linalg operations, lowering to SCF and Affine loops, loop interchange using the Transform dialect, and lowering to LLVM IR.

See [PART1/README_PART1.md](PART1/README_PART1.md) for details and execution instructions.

## Part 2 — Custom Stencil dialect

Part 2 implements the `stencil.apply` operation for out-of-place stencil computations and `stencil.sweep` for sequential in-place stencil computations. It includes lowering to LLVM IR and comparison against PolyBench/C 3.2 Jacobi-2D and Seidel-2D.

See [PART2/README_PART2.md](PART2/README_PART2.md) for the dialect design, lowering pipeline, comparison methodology, and execution instructions.

## Requirements

The project uses LLVM/MLIR tools and Clang. The local LLVM/MLIR source tree, installation, and build directories are not included in this repository. The scripts expect the LLVM/MLIR installation under `llvm-install/bin/` at the submission root.

## Notes

- Part 1 includes Tasks 2–5; no Task 1 script is included.
- Part 2 requires a built `stencil-opt` executable.
- PolyBench/C 3.2 is included under `PART2/third_party/`.

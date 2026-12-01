# Part 2 — Custom Stencil Dialect and Lowering

## 1. Overview

This part of the project extends the original out-of-tree MLIR dialect
template with a custom Stencil dialect.

The dialect represents two-dimensional stencil computations and provides
a lowering pass that translates its operations into existing MLIR
abstractions, eventually allowing compilation to LLVM IR.

Two computational kernels are considered:

- Jacobi-2D
- Seidel-2D

The two kernels require different lowering strategies because they have
different memory-update semantics:

- Jacobi uses out-of-place updates.
- Seidel uses sequential in-place updates.

## 2. Stencil dialect

The custom dialect defines two operations:

### 2.1 `stencil.apply`

This operation applies a stencil to an input memref and writes the result
to a separate output memref.

Its attributes are:

- `offsets`: a list of two-dimensional relative offsets identifying
  the stencil neighborhood.
- `scale`: a floating-point scaling factor.

The implementation currently supports two-dimensional `f64` memrefs.

For each output element in the valid interior region, the operation:

1. Loads the input elements specified by the offsets.
2. Adds the loaded values in the order specified by the offsets.
3. Multiplies the sum by the scaling factor.
4. Stores the result in the output memref.

Only the interior of the output memref is updated. Boundary elements
remain unchanged.

The valid interior region is determined automatically from the minimum
and maximum offsets in each dimension. This ensures that stencil accesses
remain within the input boundaries.

The input and output dimensions must match. This condition is checked
at runtime by the generated code.

### 2.2 `stencil.sweep`

This operation performs an in-place stencil update on a two-dimensional
`f64` memref.

Its attributes are:

- `offsets`: a list of two-dimensional relative offsets.
- `divisor`: a non-zero floating-point divisor.

For each element in the valid interior region, the operation:

1. Loads the stencil elements in the specified offset order.
2. Computes their sum, preserving the original addition order.
3. Divides the sum by the specified divisor.
4. Stores the result directly into the input memref.

The traversal order is part of the operation semantics:

- The first index is the outer loop.
- The second index is the inner loop.

Both loops are sequential. This is necessary because an update can affect
the values read by subsequent iterations.

## 3. Lowering implementation

The lowering pass is implemented in:

`lib/Stencil/StencilLowering.cpp`

It is registered with the command-line argument:

```sh
build/bin/stencil-opt kernels.mlir --lower-stencil
```

The pass uses greedy rewrite patterns to lower both custom operations.

### 3.1 Lowering `stencil.apply`

`ApplyOpLowering` converts `stencil.apply` into `linalg.generic`.

The implementation:

- Checks that input and output are two-dimensional `f64` memrefs.
- Checks that their dimensions are compatible.
- Computes the valid interior region from the stencil offsets.
- Creates an output subview corresponding to the interior.
- Creates one input subview for each stencil offset.
- Uses identity indexing maps.
- Defines two parallel iterators.
- Generates the sum and scaling operations inside the Linalg region.

The boundary values are preserved because the generated Linalg operation
writes only to the interior output subview.

The parallel iterators are appropriate for the intended out-of-place
semantics: each iteration reads input values and writes a distinct output
element. Input and output must not alias for this parallel execution
model to be valid.

### 3.2 Lowering `stencil.sweep`

`SweepOpLowering` converts `stencil.sweep` into nested `scf.for` loops.

Unlike `stencil.apply`, this operation cannot be represented as an
ordinary parallel Linalg computation because it performs in-place
updates.

The implementation explicitly preserves:

- The lexicographic traversal order.
- The order in which stencil elements are loaded.
- The order of floating-point additions.
- The sequential dependence between iterations.

The final result is computed using floating-point division by the
specified divisor.

### 3.3 Pass registration and failure handling

The `LowerStencilPass` registers the required dialects:

- Arith
- ControlFlow
- Linalg
- MemRef
- SCF

After applying the rewrite patterns, the pass checks whether any
`stencil.apply` or `stencil.sweep` operations remain.

If an operation cannot be lowered, the pass reports an error and fails.

## 4. Computational kernels

The two kernels are defined in:

`kernels.mlir`

### 4.1 Jacobi-2D

The Jacobi kernel uses `stencil.apply` with the five-point stencil:

```text
( 0,  0)
( 0, -1)
( 0,  1)
( 1,  0)
(-1,  0)
```

The scaling factor is 0.2.

Each timestep consists of two out-of-place applications:

```text
A -> B
B -> A
```

Thus, each timestep performs two stencil applications.

### 4.2 Seidel-2D

The Seidel kernel uses `stencil.sweep` with the nine-point neighborhood:

```text
(-1, -1)  (-1,  0)  (-1,  1)
( 0, -1)  ( 0,  0)  ( 0,  1)
( 1, -1)  ( 1,  0)  ( 1,  1)
```

The divisor is 9.

Each timestep performs one sequential in-place sweep.

## 5. Lowering to LLVM

The lowering and comparison workflow is implemented in:

`scripts_part2/task4.sh`

The script performs the following steps.

1. Lowers the custom Stencil dialect using `stencil-opt --lower-stencil`.
2. Lowers Linalg, expands strided metadata, lowers Affine and SCF,
   converts control flow and other operations to LLVM dialect.
3. Translates the resulting LLVM dialect module into LLVM IR using
   `mlir-translate`.
4. Compiles the LLVM IR into an object file using `llc`.
5. Compiles and links the MLIR kernels with the original PolyBench/C
   implementations and the comparison driver.
6. Executes the comparison program.

The script uses the LLVM/MLIR installation in the parent directory:

```text
../llvm-install/bin/
```

The generated intermediate files include:

```text
kernels_lowered.mlir
kernels_llvm.mlir
kernels.ll
```

The object file and comparison executable are generated under:

```text
build/task4/
```

## 6. Comparison with PolyBench/C

The comparison uses the original Jacobi-2D and Seidel-2D implementations
from PolyBench/C 3.2.

### 6.1 Jacobi-2D

The MLIR implementation performs two stencil applications per timestep:

```text
A -> B -> A
```

The original PolyBench implementation performs one stencil application
from A to B, followed by a copy of the updated interior of B into A.

Although the number of stencil applications can be matched by comparing
10 MLIR timesteps with 20 PolyBench timesteps, the boundary-update
semantics are different.

In particular, the second MLIR application reads the boundary values
of B, whereas the PolyBench implementation copies only the interior
values and preserves the boundary values of A.

Consequently, the two implementations do not compute exactly the same
algorithm, and their numerical results are not expected to coincide.

### 6.2 Seidel-2D

The MLIR implementation performs a sequential in-place sweep with the
same lexicographic traversal and stencil neighborhood as the original
PolyBench implementation.

The comparison uses the same number of timesteps.

For the tested configuration, the maximum absolute difference was:

```text
0.000000000000e+00
```

The two implementations therefore produced identical results for
that test.

## 7. Running the comparison

From the submission root, run:

```bash
bash PART2/scripts_part2/task4.sh
```

The script requires:

- A successfully built `PART2/build/bin/stencil-opt`.
- `mlir-opt`, `mlir-translate`, and `llc` in `llvm-install/bin/`.
- Clang.
- The PolyBench/C 3.2 sources in `PART2/third_party/polybench-c-3.2/`.

The script generates intermediate MLIR and LLVM IR files in `PART2/`, and places the object file and comparison executable under `PART2/build/task4/`.

// RUN: stencil-opt %s --lower-stencil | FileCheck %s

module {
  func.func @test_sweep(
      %A: memref<?x?xf64>
  ) {
    "stencil.sweep"(%A) {
      offsets = [
        [-1, -1], [-1, 0], [-1, 1],
        [0, -1],  [0, 0],  [0, 1],
        [1, -1],  [1, 0],  [1, 1]
      ],
      divisor = 9.000000e+00 : f64
    } : (memref<?x?xf64>) -> ()
    return
  }
}

// CHECK-LABEL: func.func @test_sweep
// CHECK: scf.for
// CHECK: scf.for
// CHECK: memref.load
// CHECK: arith.addf
// CHECK: arith.divf
// CHECK: memref.store

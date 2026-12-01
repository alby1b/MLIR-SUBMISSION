// RUN: stencil-opt %s --lower-stencil | FileCheck %s

module {
  func.func @test_apply(
      %A: memref<?x?xf64>,
      %B: memref<?x?xf64>
  ) {
    "stencil.apply"(%A, %B) {
      offsets = [[0, 0], [0, -1], [0, 1], [1, 0], [-1, 0]],
      scale = 2.000000e-01 : f64
    } : (memref<?x?xf64>, memref<?x?xf64>) -> ()
    return
  }
}

// CHECK-LABEL: func.func @test_apply
// CHECK: memref.copy
// CHECK: memref.subview
// CHECK: linalg.generic
// CHECK: arith.addf
// CHECK: arith.mulf

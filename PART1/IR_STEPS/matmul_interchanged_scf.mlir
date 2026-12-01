module {
  func.func @matmul_generic(%arg0: memref<?x?xf32>, %arg1: memref<?x?xf32>, %arg2: memref<?x?xf32>) {
    %c1 = arith.constant 1 : index
    %c0 = arith.constant 0 : index
    %dim = memref.dim %arg0, %c0 : memref<?x?xf32>
    %dim_0 = memref.dim %arg0, %c1 : memref<?x?xf32>
    %dim_1 = memref.dim %arg1, %c1 : memref<?x?xf32>
    // Loop over the index i
    scf.for %arg3 = %c0 to %dim step %c1 {
      // Reduction loop over k
      scf.for %arg4 = %c0 to %dim_0 step %c1 {
	// Loop over the index j (now the innermost)
        scf.for %arg5 = %c0 to %dim_1 step %c1 {
	  //Load A[i, k]
          %0 = memref.load %arg0[%arg3, %arg4] : memref<?x?xf32>
          //Load B[k, j]
	  %1 = memref.load %arg1[%arg4, %arg5] : memref<?x?xf32>
          //Load C[i, j]
	  %2 = memref.load %arg2[%arg3, %arg5] : memref<?x?xf32>
          %3 = arith.mulf %0, %1 : f32
          %4 = arith.addf %2, %3 : f32
          memref.store %4, %arg2[%arg3, %arg5] : memref<?x?xf32>
        }
      }
    }
    return
  }
}


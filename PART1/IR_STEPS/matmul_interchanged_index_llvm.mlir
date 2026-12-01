module {
  func.func @matmul_generic(%arg0: memref<?x?xf32>, %arg1: memref<?x?xf32>, %arg2: memref<?x?xf32>) {
    %0 = llvm.mlir.constant(1 : index) : i64
    %1 = builtin.unrealized_conversion_cast %0 : i64 to index
    %2 = llvm.mlir.constant(0 : index) : i64
    %3 = builtin.unrealized_conversion_cast %2 : i64 to index
    %dim = memref.dim %arg0, %3 : memref<?x?xf32>
    %4 = builtin.unrealized_conversion_cast %dim : index to i64
    %dim_0 = memref.dim %arg0, %1 : memref<?x?xf32>
    %5 = builtin.unrealized_conversion_cast %dim_0 : index to i64
    %dim_1 = memref.dim %arg1, %1 : memref<?x?xf32>
    %6 = builtin.unrealized_conversion_cast %dim_1 : index to i64
    cf.br ^bb1(%3 : index)
  ^bb1(%7: index):  // 2 preds: ^bb0, ^bb8
    %8 = builtin.unrealized_conversion_cast %7 : index to i64
    %9 = llvm.icmp "slt" %8, %4 : i64
    cf.cond_br %9, ^bb2, ^bb9
  ^bb2:  // pred: ^bb1
    cf.br ^bb3(%3 : index)
  ^bb3(%10: index):  // 2 preds: ^bb2, ^bb7
    %11 = builtin.unrealized_conversion_cast %10 : index to i64
    %12 = llvm.icmp "slt" %11, %5 : i64
    cf.cond_br %12, ^bb4, ^bb8
  ^bb4:  // pred: ^bb3
    cf.br ^bb5(%3 : index)
  ^bb5(%13: index):  // 2 preds: ^bb4, ^bb6
    %14 = builtin.unrealized_conversion_cast %13 : index to i64
    %15 = llvm.icmp "slt" %14, %6 : i64
    cf.cond_br %15, ^bb6, ^bb7
  ^bb6:  // pred: ^bb5
    %16 = memref.load %arg0[%7, %10] : memref<?x?xf32>
    %17 = memref.load %arg1[%10, %13] : memref<?x?xf32>
    %18 = memref.load %arg2[%7, %13] : memref<?x?xf32>
    %19 = llvm.fmul %16, %17 : f32
    %20 = llvm.fadd %18, %19 : f32
    memref.store %20, %arg2[%7, %13] : memref<?x?xf32>
    %21 = llvm.add %14, %0 : i64
    %22 = builtin.unrealized_conversion_cast %21 : i64 to index
    cf.br ^bb5(%22 : index)
  ^bb7:  // pred: ^bb5
    %23 = llvm.add %11, %0 : i64
    %24 = builtin.unrealized_conversion_cast %23 : i64 to index
    cf.br ^bb3(%24 : index)
  ^bb8:  // pred: ^bb3
    %25 = llvm.add %8, %0 : i64
    %26 = builtin.unrealized_conversion_cast %25 : i64 to index
    cf.br ^bb1(%26 : index)
  ^bb9:  // pred: ^bb1
    return
  }
}


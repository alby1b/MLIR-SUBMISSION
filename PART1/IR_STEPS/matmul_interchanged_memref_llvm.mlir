module {
  func.func @matmul_generic(%arg0: memref<?x?xf32>, %arg1: memref<?x?xf32>, %arg2: memref<?x?xf32>) {
    %0 = builtin.unrealized_conversion_cast %arg2 : memref<?x?xf32> to !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)>
    %1 = builtin.unrealized_conversion_cast %arg1 : memref<?x?xf32> to !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)>
    %2 = builtin.unrealized_conversion_cast %arg0 : memref<?x?xf32> to !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)>
    %3 = llvm.mlir.constant(1 : index) : i64
    %4 = builtin.unrealized_conversion_cast %3 : i64 to index
    %5 = llvm.mlir.constant(0 : index) : i64
    %6 = builtin.unrealized_conversion_cast %5 : i64 to index
    %7 = llvm.mlir.constant(1 : index) : i64
    %8 = llvm.extractvalue %2[3] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %9 = llvm.alloca %7 x !llvm.array<2 x i64> : (i64) -> !llvm.ptr
    llvm.store %8, %9 : !llvm.array<2 x i64>, !llvm.ptr
    %10 = llvm.getelementptr %9[0, %5] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i64>
    %11 = llvm.load %10 : !llvm.ptr -> i64
    %12 = builtin.unrealized_conversion_cast %11 : i64 to index
    %13 = builtin.unrealized_conversion_cast %12 : index to i64
    %14 = llvm.mlir.constant(1 : index) : i64
    %15 = llvm.extractvalue %2[3] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %16 = llvm.alloca %14 x !llvm.array<2 x i64> : (i64) -> !llvm.ptr
    llvm.store %15, %16 : !llvm.array<2 x i64>, !llvm.ptr
    %17 = llvm.getelementptr %16[0, %3] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i64>
    %18 = llvm.load %17 : !llvm.ptr -> i64
    %19 = builtin.unrealized_conversion_cast %18 : i64 to index
    %20 = builtin.unrealized_conversion_cast %19 : index to i64
    %21 = llvm.mlir.constant(1 : index) : i64
    %22 = llvm.extractvalue %1[3] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %23 = llvm.alloca %21 x !llvm.array<2 x i64> : (i64) -> !llvm.ptr
    llvm.store %22, %23 : !llvm.array<2 x i64>, !llvm.ptr
    %24 = llvm.getelementptr %23[0, %3] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i64>
    %25 = llvm.load %24 : !llvm.ptr -> i64
    %26 = builtin.unrealized_conversion_cast %25 : i64 to index
    %27 = builtin.unrealized_conversion_cast %26 : index to i64
    cf.br ^bb1(%6 : index)
  ^bb1(%28: index):  // 2 preds: ^bb0, ^bb8
    %29 = builtin.unrealized_conversion_cast %28 : index to i64
    %30 = builtin.unrealized_conversion_cast %28 : index to i64
    %31 = llvm.icmp "slt" %30, %13 : i64
    cf.cond_br %31, ^bb2, ^bb9
  ^bb2:  // pred: ^bb1
    cf.br ^bb3(%6 : index)
  ^bb3(%32: index):  // 2 preds: ^bb2, ^bb7
    %33 = builtin.unrealized_conversion_cast %32 : index to i64
    %34 = builtin.unrealized_conversion_cast %32 : index to i64
    %35 = llvm.icmp "slt" %34, %20 : i64
    cf.cond_br %35, ^bb4, ^bb8
  ^bb4:  // pred: ^bb3
    cf.br ^bb5(%6 : index)
  ^bb5(%36: index):  // 2 preds: ^bb4, ^bb6
    %37 = builtin.unrealized_conversion_cast %36 : index to i64
    %38 = builtin.unrealized_conversion_cast %36 : index to i64
    %39 = llvm.icmp "slt" %38, %27 : i64
    cf.cond_br %39, ^bb6, ^bb7
  ^bb6:  // pred: ^bb5
    %40 = llvm.extractvalue %2[1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %41 = llvm.extractvalue %2[4, 0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %42 = llvm.mul %29, %41 overflow<nsw> : i64
    %43 = llvm.add %42, %33 overflow<nsw> : i64
    %44 = llvm.getelementptr inbounds %40[%43] : (!llvm.ptr, i64) -> !llvm.ptr, f32
    %45 = llvm.load %44 : !llvm.ptr -> f32
    %46 = llvm.extractvalue %1[1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %47 = llvm.extractvalue %1[4, 0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %48 = llvm.mul %33, %47 overflow<nsw> : i64
    %49 = llvm.add %48, %37 overflow<nsw> : i64
    %50 = llvm.getelementptr inbounds %46[%49] : (!llvm.ptr, i64) -> !llvm.ptr, f32
    %51 = llvm.load %50 : !llvm.ptr -> f32
    %52 = llvm.extractvalue %0[1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %53 = llvm.extractvalue %0[4, 0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %54 = llvm.mul %29, %53 overflow<nsw> : i64
    %55 = llvm.add %54, %37 overflow<nsw> : i64
    %56 = llvm.getelementptr inbounds %52[%55] : (!llvm.ptr, i64) -> !llvm.ptr, f32
    %57 = llvm.load %56 : !llvm.ptr -> f32
    %58 = llvm.fmul %45, %51 : f32
    %59 = llvm.fadd %57, %58 : f32
    %60 = llvm.extractvalue %0[1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %61 = llvm.extractvalue %0[4, 0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %62 = llvm.mul %29, %61 overflow<nsw> : i64
    %63 = llvm.add %62, %37 overflow<nsw> : i64
    %64 = llvm.getelementptr inbounds %60[%63] : (!llvm.ptr, i64) -> !llvm.ptr, f32
    llvm.store %59, %64 : f32, !llvm.ptr
    %65 = llvm.add %38, %3 : i64
    %66 = builtin.unrealized_conversion_cast %65 : i64 to index
    cf.br ^bb5(%66 : index)
  ^bb7:  // pred: ^bb5
    %67 = llvm.add %34, %3 : i64
    %68 = builtin.unrealized_conversion_cast %67 : i64 to index
    cf.br ^bb3(%68 : index)
  ^bb8:  // pred: ^bb3
    %69 = llvm.add %30, %3 : i64
    %70 = builtin.unrealized_conversion_cast %69 : i64 to index
    cf.br ^bb1(%70 : index)
  ^bb9:  // pred: ^bb1
    return
  }
}


module {
  llvm.func @matmul_generic(%arg0: !llvm.ptr, %arg1: !llvm.ptr, %arg2: i64, %arg3: i64, %arg4: i64, %arg5: i64, %arg6: i64, %arg7: !llvm.ptr, %arg8: !llvm.ptr, %arg9: i64, %arg10: i64, %arg11: i64, %arg12: i64, %arg13: i64, %arg14: !llvm.ptr, %arg15: !llvm.ptr, %arg16: i64, %arg17: i64, %arg18: i64, %arg19: i64, %arg20: i64) {
    %0 = llvm.mlir.poison : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)>
    %1 = llvm.insertvalue %arg14, %0[0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %2 = llvm.insertvalue %arg15, %1[1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %3 = llvm.insertvalue %arg16, %2[2] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %4 = llvm.insertvalue %arg17, %3[3, 0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %5 = llvm.insertvalue %arg19, %4[4, 0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %6 = llvm.insertvalue %arg18, %5[3, 1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %7 = llvm.insertvalue %arg20, %6[4, 1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %8 = builtin.unrealized_conversion_cast %7 : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> to memref<?x?xf32>
    %9 = llvm.mlir.poison : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)>
    %10 = llvm.insertvalue %arg7, %9[0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %11 = llvm.insertvalue %arg8, %10[1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %12 = llvm.insertvalue %arg9, %11[2] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %13 = llvm.insertvalue %arg10, %12[3, 0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %14 = llvm.insertvalue %arg12, %13[4, 0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %15 = llvm.insertvalue %arg11, %14[3, 1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %16 = llvm.insertvalue %arg13, %15[4, 1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %17 = builtin.unrealized_conversion_cast %16 : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> to memref<?x?xf32>
    %18 = llvm.mlir.poison : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)>
    %19 = llvm.insertvalue %arg0, %18[0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %20 = llvm.insertvalue %arg1, %19[1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %21 = llvm.insertvalue %arg2, %20[2] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %22 = llvm.insertvalue %arg3, %21[3, 0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %23 = llvm.insertvalue %arg5, %22[4, 0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %24 = llvm.insertvalue %arg4, %23[3, 1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %25 = llvm.insertvalue %arg6, %24[4, 1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %26 = builtin.unrealized_conversion_cast %25 : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> to memref<?x?xf32>
    %27 = builtin.unrealized_conversion_cast %8 : memref<?x?xf32> to !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)>
    %28 = builtin.unrealized_conversion_cast %17 : memref<?x?xf32> to !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)>
    %29 = builtin.unrealized_conversion_cast %26 : memref<?x?xf32> to !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)>
    %30 = llvm.mlir.constant(1 : index) : i64
    %31 = builtin.unrealized_conversion_cast %30 : i64 to index
    %32 = llvm.mlir.constant(0 : index) : i64
    %33 = builtin.unrealized_conversion_cast %32 : i64 to index
    %34 = llvm.mlir.constant(1 : index) : i64
    %35 = llvm.extractvalue %29[3] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %36 = llvm.alloca %34 x !llvm.array<2 x i64> : (i64) -> !llvm.ptr
    llvm.store %35, %36 : !llvm.array<2 x i64>, !llvm.ptr
    %37 = llvm.getelementptr %36[0, %32] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i64>
    %38 = llvm.load %37 : !llvm.ptr -> i64
    %39 = builtin.unrealized_conversion_cast %38 : i64 to index
    %40 = builtin.unrealized_conversion_cast %39 : index to i64
    %41 = llvm.mlir.constant(1 : index) : i64
    %42 = llvm.extractvalue %29[3] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %43 = llvm.alloca %41 x !llvm.array<2 x i64> : (i64) -> !llvm.ptr
    llvm.store %42, %43 : !llvm.array<2 x i64>, !llvm.ptr
    %44 = llvm.getelementptr %43[0, %30] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i64>
    %45 = llvm.load %44 : !llvm.ptr -> i64
    %46 = builtin.unrealized_conversion_cast %45 : i64 to index
    %47 = builtin.unrealized_conversion_cast %46 : index to i64
    %48 = llvm.mlir.constant(1 : index) : i64
    %49 = llvm.extractvalue %28[3] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %50 = llvm.alloca %48 x !llvm.array<2 x i64> : (i64) -> !llvm.ptr
    llvm.store %49, %50 : !llvm.array<2 x i64>, !llvm.ptr
    %51 = llvm.getelementptr %50[0, %30] : (!llvm.ptr, i64) -> !llvm.ptr, !llvm.array<2 x i64>
    %52 = llvm.load %51 : !llvm.ptr -> i64
    %53 = builtin.unrealized_conversion_cast %52 : i64 to index
    %54 = builtin.unrealized_conversion_cast %53 : index to i64
    cf.br ^bb1(%33 : index)
  ^bb1(%55: index):  // 2 preds: ^bb0, ^bb8
    %56 = builtin.unrealized_conversion_cast %55 : index to i64
    %57 = builtin.unrealized_conversion_cast %55 : index to i64
    %58 = llvm.icmp "slt" %57, %40 : i64
    cf.cond_br %58, ^bb2, ^bb9
  ^bb2:  // pred: ^bb1
    cf.br ^bb3(%33 : index)
  ^bb3(%59: index):  // 2 preds: ^bb2, ^bb7
    %60 = builtin.unrealized_conversion_cast %59 : index to i64
    %61 = builtin.unrealized_conversion_cast %59 : index to i64
    %62 = llvm.icmp "slt" %61, %47 : i64
    cf.cond_br %62, ^bb4, ^bb8
  ^bb4:  // pred: ^bb3
    cf.br ^bb5(%33 : index)
  ^bb5(%63: index):  // 2 preds: ^bb4, ^bb6
    %64 = builtin.unrealized_conversion_cast %63 : index to i64
    %65 = builtin.unrealized_conversion_cast %63 : index to i64
    %66 = llvm.icmp "slt" %65, %54 : i64
    cf.cond_br %66, ^bb6, ^bb7
  ^bb6:  // pred: ^bb5
    %67 = llvm.extractvalue %29[1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %68 = llvm.extractvalue %29[4, 0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %69 = llvm.mul %56, %68 overflow<nsw> : i64
    %70 = llvm.add %69, %60 overflow<nsw> : i64
    %71 = llvm.getelementptr inbounds %67[%70] : (!llvm.ptr, i64) -> !llvm.ptr, f32
    %72 = llvm.load %71 : !llvm.ptr -> f32
    %73 = llvm.extractvalue %28[1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %74 = llvm.extractvalue %28[4, 0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %75 = llvm.mul %60, %74 overflow<nsw> : i64
    %76 = llvm.add %75, %64 overflow<nsw> : i64
    %77 = llvm.getelementptr inbounds %73[%76] : (!llvm.ptr, i64) -> !llvm.ptr, f32
    %78 = llvm.load %77 : !llvm.ptr -> f32
    %79 = llvm.extractvalue %27[1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %80 = llvm.extractvalue %27[4, 0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %81 = llvm.mul %56, %80 overflow<nsw> : i64
    %82 = llvm.add %81, %64 overflow<nsw> : i64
    %83 = llvm.getelementptr inbounds %79[%82] : (!llvm.ptr, i64) -> !llvm.ptr, f32
    %84 = llvm.load %83 : !llvm.ptr -> f32
    %85 = llvm.fmul %72, %78 : f32
    %86 = llvm.fadd %84, %85 : f32
    %87 = llvm.extractvalue %27[1] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %88 = llvm.extractvalue %27[4, 0] : !llvm.struct<(ptr, ptr, i64, array<2 x i64>, array<2 x i64>)> 
    %89 = llvm.mul %56, %88 overflow<nsw> : i64
    %90 = llvm.add %89, %64 overflow<nsw> : i64
    %91 = llvm.getelementptr inbounds %87[%90] : (!llvm.ptr, i64) -> !llvm.ptr, f32
    llvm.store %86, %91 : f32, !llvm.ptr
    %92 = llvm.add %65, %30 : i64
    %93 = builtin.unrealized_conversion_cast %92 : i64 to index
    cf.br ^bb5(%93 : index)
  ^bb7:  // pred: ^bb5
    %94 = llvm.add %61, %30 : i64
    %95 = builtin.unrealized_conversion_cast %94 : i64 to index
    cf.br ^bb3(%95 : index)
  ^bb8:  // pred: ^bb3
    %96 = llvm.add %57, %30 : i64
    %97 = builtin.unrealized_conversion_cast %96 : i64 to index
    cf.br ^bb1(%97 : index)
  ^bb9:  // pred: ^bb1
    llvm.return
  }
}


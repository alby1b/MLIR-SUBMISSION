#ifndef STENCIL_OPS
#define STENCIL_OPS

include "StencilDialect.td"
include "mlir/Interfaces/SideEffectInterfaces.td"

def Stencil_ApplyOp : Stencil_Op<"apply", [
  MemoryEffects<[MemRead, MemWrite]>
]> {
  let summary = "Applies an out-of-place stencil.";

  let arguments = (ins
    AnyMemRef:$input,
    AnyMemRef:$output,
    ArrayAttr:$offsets,
    F64Attr:$scale
  );

  let assemblyFormat = [{
    `ins` `(` $input `:` type($input) `)`
    `outs` `(` $output `:` type($output) `)`
    `offsets` $offsets
    `scale` `(` $scale `)`
    attr-dict
  }];
}

def Stencil_SweepOp : Stencil_Op<"sweep", [
  MemoryEffects<[MemRead, MemWrite]>
]> {
  let summary = "Applies an in-place sequential stencil sweep.";

  let arguments = (ins
    AnyMemRef:$input,
    ArrayAttr:$offsets,
    F64Attr:$divisor
  );

  let assemblyFormat = [{
    $input
    `offsets` $offsets
    `divisor` `(` $divisor `)`
    `:` type($input)
    attr-dict
  }];
}

#endif

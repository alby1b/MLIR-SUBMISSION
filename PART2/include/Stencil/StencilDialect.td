#ifndef STENCIL_DIALECT
#define STENCIL_DIALECT

include "mlir/IR/OpBase.td"

def Stencil_Dialect : Dialect {
  let name = "stencil";
  let summary = "A dialect for stencil computations.";
  let description = [{
    This dialect defines operations for stencil computations,
    including out-of-place parallel applications and in-place
    sequential sweeps.
  }];
  let cppNamespace = "::mlir::stencil";
}

class Stencil_Op<string mnemonic, list<Trait> traits = []> :
        Op<Stencil_Dialect, mnemonic, traits>;

#endif

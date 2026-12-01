get_property(dialect_libs GLOBAL PROPERTY MLIR_DIALECT_LIBS)
get_property(conversion_libs GLOBAL PROPERTY MLIR_CONVERSION_LIBS)
set(LIBS
        ${dialect_libs}
        ${conversion_libs}
        MLIROptLib
        MLIRStencil
        MLIRRegisterAllDialects
        MLIRRegisterAllPasses
        )
add_llvm_executable(stencil-opt stencil-opt.cpp)

llvm_update_compile_flags(stencil-opt)
target_link_libraries(stencil-opt PRIVATE ${LIBS})

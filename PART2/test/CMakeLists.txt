if(LLVM_EXTERNAL_LIT)
    get_filename_component(
        STENCIL_LLVM_TOOLS_DIR
        "${LLVM_EXTERNAL_LIT}"
        DIRECTORY
    )
else()
    set(STENCIL_LLVM_TOOLS_DIR "${LLVM_TOOLS_BINARY_DIR}")
endif()

configure_lit_site_cfg(
    ${CMAKE_CURRENT_SOURCE_DIR}/lit.site.cfg.py.in
    ${CMAKE_CURRENT_BINARY_DIR}/lit.site.cfg.py
    MAIN_CONFIG
    ${CMAKE_CURRENT_SOURCE_DIR}/lit.cfg.py
)

set(STENCIL_OPT_TEST_DEPENDS
    stencil-opt
)

add_lit_testsuite(
    check-stencil-opt
    "Running the stencil-opt regression tests"
    ${CMAKE_CURRENT_BINARY_DIR}
    DEPENDS ${STENCIL_OPT_TEST_DEPENDS}
)

set_target_properties(check-stencil-opt PROPERTIES FOLDER "Tests")

add_lit_testsuites(
    STENCIL_OPT
    ${CMAKE_CURRENT_SOURCE_DIR}
    DEPENDS ${STENCIL_OPT_TEST_DEPENDS}
)

#define N 32
#define TSTEPS 20
#define main polybench_jacobi_original_main
#include "third_party/polybench-c-3.2/stencils/jacobi-2d-imper/jacobi-2d-imper.c"
#undef main

void polybench_jacobi_run(double *out, int n)
{
    int tsteps = TSTEPS;

    POLYBENCH_2D_ARRAY_DECL(A, DATA_TYPE, N, N, n, n);
    POLYBENCH_2D_ARRAY_DECL(B, DATA_TYPE, N, N, n, n);

    init_array(n, POLYBENCH_ARRAY(A), POLYBENCH_ARRAY(B));
    kernel_jacobi_2d_imper(
        tsteps, n, POLYBENCH_ARRAY(A), POLYBENCH_ARRAY(B));

    for (int i = 0; i < n; ++i)
        for (int j = 0; j < n; ++j)
            out[i * n + j] = (POLYBENCH_ARRAY(A))[i][j];

    POLYBENCH_FREE_ARRAY(A);
    POLYBENCH_FREE_ARRAY(B);
}

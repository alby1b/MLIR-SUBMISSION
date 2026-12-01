#define N 40
#define TSTEPS 20
#define main polybench_seidel_original_main
#include "third_party/polybench-c-3.2/stencils/seidel-2d/seidel-2d.c"
#undef main

void polybench_seidel_run(double *out, int n)
{
    int tsteps = TSTEPS;

    POLYBENCH_2D_ARRAY_DECL(A, DATA_TYPE, N, N, n, n);

    init_array(n, POLYBENCH_ARRAY(A));
    kernel_seidel_2d(tsteps, n, POLYBENCH_ARRAY(A));

    for (int i = 0; i < n; ++i)
        for (int j = 0; j < n; ++j)
            out[i * n + j] = (POLYBENCH_ARRAY(A))[i][j];

    POLYBENCH_FREE_ARRAY(A);
}

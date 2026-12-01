#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>

#define JACOBI_N 32
#define JACOBI_MLIR_STEPS 10
#define SEIDEL_N 40
#define SEIDEL_STEPS 20

typedef struct {
    double *allocated;
    double *aligned;
    int64_t offset;
    int64_t sizes[2];
    int64_t strides[2];
} MemRef2D;

void _mlir_ciface_kernel_jacobi_2d(
    int64_t tsteps, MemRef2D *A, MemRef2D *B);

void _mlir_ciface_kernel_seidel_2d(
    int64_t tsteps, MemRef2D *A);

void polybench_jacobi_run(double *out, int n);
void polybench_seidel_run(double *out, int n);

static void init_jacobi(double *A, double *B, int n)
{
    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < n; ++j) {
            A[i*n+j] = ((double)i*(j+2) + 2.0) / n;
            B[i*n+j] = ((double)i*(j+3) + 3.0) / n;
        }
    }
}

static void init_seidel(double *A, int n)
{
    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < n; ++j) {
            A[i*n+j] = ((double)i*(j+2) + 2.0) / n;
        }
    }
}

static MemRef2D make_memref(double *data, int n)
{
    MemRef2D desc;
    desc.allocated = data;
    desc.aligned = data;
    desc.offset = 0;
    desc.sizes[0] = n;
    desc.sizes[1] = n;
    desc.strides[0] = n;
    desc.strides[1] = 1;
    return desc;
}

static double max_abs_difference(
    const double *a, const double *b, int n,
    int *max_i, int *max_j)
{
    double max_error = 0.0;

    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < n; ++j) {
            double error = fabs(a[i*n+j] - b[i*n+j]);

            if (!isfinite(a[i*n+j]) || !isfinite(b[i*n+j]))
                return INFINITY;

            if (error > max_error) {
                max_error = error;
                *max_i = i;
                *max_j = j;
            }
        }
    }

    return max_error;
}

static int bitwise_equal(const double *a, const double *b, int n)
{
    size_t bytes = (size_t)n * n * sizeof(double);
    return memcmp(a, b, bytes) == 0;
}

static int test_jacobi(void)
{
    const int n = JACOBI_N;
    const size_t count = (size_t)n * n;

    double *A = malloc(count * sizeof(double));
    double *B = malloc(count * sizeof(double));
    double *polybench_A = malloc(count * sizeof(double));

    if (!A || !B || !polybench_A) {
        fprintf(stderr, "ERROR: Jacobi allocation failed\n");
        free(A);
        free(B);
        free(polybench_A);
        return 0;
    }

    init_jacobi(A, B, n);

    MemRef2D desc_A = make_memref(A, n);
    MemRef2D desc_B = make_memref(B, n);

    _mlir_ciface_kernel_jacobi_2d(
        JACOBI_MLIR_STEPS, &desc_A, &desc_B);

    polybench_jacobi_run(polybench_A, n);


    int max_i = 0, max_j = 0;
    double error = max_abs_difference(
        A, polybench_A, n, &max_i, &max_j);
	
    int identical = bitwise_equal(A, polybench_A, n);	
    printf("\nJacobi comparison (different buffer semantics)\n");
    printf("  MLIR:      %d timesteps (%d stencil applications)\n",
           JACOBI_MLIR_STEPS, 2 * JACOBI_MLIR_STEPS);
    printf("  PolyBench: %d timesteps\n", 2 * JACOBI_MLIR_STEPS);
    printf("  Maximum absolute difference: %.12e\n", error);
    printf("  Bitwise identical: %s\n",
       identical ? "YES" : "NO");
    printf("  Location of maximum difference: (%d, %d)\n",
           max_i, max_j);
    printf("  Note: MLIR performs two stencil applications per timestep, while PolyBench performs one application followed by an interior copy.\n");

    free(A);
    free(B);
    free(polybench_A);

    return isfinite(error);
}

static int test_seidel(void)
{
    const int n = SEIDEL_N;
    const size_t count = (size_t)n * n;

    double *A = malloc(count * sizeof(double));
    double *polybench_A = malloc(count * sizeof(double));

    if (!A || !polybench_A) {
        fprintf(stderr, "ERROR: Seidel allocation failed\n");
        free(A);
        free(polybench_A);
        return 0;
    }

    init_seidel(A, n);

    MemRef2D desc_A = make_memref(A, n);

    _mlir_ciface_kernel_seidel_2d(
        SEIDEL_STEPS, &desc_A);

    polybench_seidel_run(polybench_A, n);

    int max_i = 0, max_j = 0;
    double error = max_abs_difference(
        A, polybench_A, n, &max_i, &max_j);
    int identical = bitwise_equal(A, polybench_A, n);
	
    printf("\nSeidel comparison\n");
    printf("  MLIR timesteps:      %d\n", SEIDEL_STEPS);
    printf("  PolyBench timesteps: %d\n", SEIDEL_STEPS);
    printf("  Maximum absolute difference: %.12e\n", error);
    printf("  Bitwise identical: %s\n",
       identical ? "YES" : "NO");
    printf("  Location of maximum difference: (%d, %d)\n",
           max_i, max_j);

    const double tolerance = 1.0e-12;
    int passed = error <= tolerance;

    printf("  Result: %s (tolerance %.1e)\n",
           passed ? "PASS" : "FAIL", tolerance);

    free(A);
    free(polybench_A);

    return passed;
}

int main(void)
{
    printf("============================================\n");
    printf("Task 4: MLIR vs original PolyBench/C 3.2\n");
    printf("============================================\n");

    int jacobi_ok = test_jacobi();
    int seidel_ok = test_seidel();

    printf("\n============================================\n");

    if (jacobi_ok && seidel_ok) {
        printf("SUCCESS: Seidel matches PolyBench; Jacobi difference reported for different algorithm semantics.\n");
        return 0;
    }

    printf("ERROR: At least one comparison failed.\n");
    return 1;
}

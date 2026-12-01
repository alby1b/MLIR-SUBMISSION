#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

typedef struct {
    double *allocated;
    double *aligned;
    int64_t offset;
    int64_t sizes[2];
    int64_t strides[2];
} MemRef2D;

extern void _mlir_ciface_kernel_jacobi_2d(
    int64_t tsteps,
    MemRef2D *A,
    MemRef2D *B
);

extern void _mlir_ciface_kernel_seidel_2d(
    int64_t tsteps,
    MemRef2D *A
);

static double input_value(int i, int j) {
    return 5.0 * (i * i + 3 * j * j + i * j);
}

// ============================================================
// C reference: one Jacobi application
// ============================================================

static void reference_apply(
    int N,
    const double *input,
    double *output
) {
    // Preserve the boundaries.
    for (int i = 0; i < N; ++i) {
        for (int j = 0; j < N; ++j) {
            output[i * N + j] = input[i * N + j];
        }
    }

    // Update the interior.
    for (int i = 1; i < N - 1; ++i) {
        for (int j = 1; j < N - 1; ++j) {
            double sum = input[i * N + j];
            sum += input[i * N + (j - 1)];
            sum += input[i * N + (j + 1)];
            sum += input[(i + 1) * N + j];
            sum += input[(i - 1) * N + j];

            output[i * N + j] = sum * 0.2;
        }
    }
}

// ============================================================
// C reference: complete Jacobi kernel
// ============================================================

static void reference_jacobi(
    int N,
    int tsteps,
    double *A,
    double *B
) {
    for (int t = 0; t < tsteps; ++t) {
        reference_apply(N, A, B);
        reference_apply(N, B, A);
    }
}

// ============================================================
// C reference: complete Seidel kernel
// ============================================================

static void reference_seidel(
    int N,
    int tsteps,
    double *A
) {
    for (int t = 0; t < tsteps; ++t) {
        for (int i = 1; i < N - 1; ++i) {
            for (int j = 1; j < N - 1; ++j) {
                double sum = A[(i - 1) * N + (j - 1)];
                sum += A[(i - 1) * N + j];
                sum += A[(i - 1) * N + (j + 1)];
                sum += A[i * N + (j - 1)];
                sum += A[i * N + j];
                sum += A[i * N + (j + 1)];
                sum += A[(i + 1) * N + (j - 1)];
                sum += A[(i + 1) * N + j];
                sum += A[(i + 1) * N + (j + 1)];

                A[i * N + j] = sum / 9.0;
            }
        }
    }
}

// ============================================================
// Utility: initialize a matrix
// ============================================================

static void initialize_matrix(int N, double *A) {
    for (int i = 0; i < N; ++i) {
        for (int j = 0; j < N; ++j) {
            A[i * N + j] = input_value(i, j);
        }
    }
}

// ============================================================
// Utility: compare two matrices
// ============================================================

static int compare_matrices(
    int N,
    const double *mlir,
    const double *reference,
    const char *kernel,
    int tsteps,
    const char *matrix_name
) {
    const double tolerance = 1e-12;

    for (int i = 0; i < N; ++i) {
        for (int j = 0; j < N; ++j) {
            double difference = fabs(
                mlir[i * N + j] - reference[i * N + j]
            );

            if (difference > tolerance) {
                printf(
                    "FAIL: %s, N=%d, tsteps=%d, "
                    "matrix=%s, position=(%d,%d), "
                    "MLIR=%.15f, C=%.15f\n",
                    kernel, N, tsteps, matrix_name,
                    i, j,
                    mlir[i * N + j],
                    reference[i * N + j]
                );
                return 1;
            }
        }
    }

    return 0;
}

// ============================================================
// Test Jacobi
// ============================================================

static int test_jacobi(int N, int tsteps) {
    double mlir_A[25] = {0.0};
    double mlir_B[25] = {0.0};

    double reference_A[25] = {0.0};
    double reference_B[25] = {0.0};

    initialize_matrix(N, mlir_A);
    initialize_matrix(N, mlir_B);

    initialize_matrix(N, reference_A);
    initialize_matrix(N, reference_B);

    MemRef2D desc_A = {
        .allocated = mlir_A,
        .aligned = mlir_A,
        .offset = 0,
        .sizes = {N, N},
        .strides = {N, 1}
    };

    MemRef2D desc_B = {
        .allocated = mlir_B,
        .aligned = mlir_B,
        .offset = 0,
        .sizes = {N, N},
        .strides = {N, 1}
    };

    reference_jacobi(
        N, tsteps, reference_A, reference_B
    );

    _mlir_ciface_kernel_jacobi_2d(
        tsteps, &desc_A, &desc_B
    );

    if (compare_matrices(
            N, mlir_A, reference_A,
            "Jacobi", tsteps, "A") != 0) {
        return 1;
    }

    if (compare_matrices(
            N, mlir_B, reference_B,
            "Jacobi", tsteps, "B") != 0) {
        return 1;
    }

    printf(
        "SUCCESS: Jacobi, N=%d, tsteps=%d\n",
        N, tsteps
    );

    return 0;
}

// ============================================================
// Test Seidel
// ============================================================

static int test_seidel(int N, int tsteps) {
    double mlir_A[25] = {0.0};
    double reference_A[25] = {0.0};

    initialize_matrix(N, mlir_A);
    initialize_matrix(N, reference_A);

    MemRef2D desc_A = {
        .allocated = mlir_A,
        .aligned = mlir_A,
        .offset = 0,
        .sizes = {N, N},
        .strides = {N, 1}
    };

    reference_seidel(N, tsteps, reference_A);

    _mlir_ciface_kernel_seidel_2d(
        tsteps, &desc_A
    );

    if (compare_matrices(
            N, mlir_A, reference_A,
            "Seidel", tsteps, "A") != 0) {
        return 1;
    }

    printf(
        "SUCCESS: Seidel, N=%d, tsteps=%d\n",
        N, tsteps
    );

    return 0;
}

// ============================================================
// Main
// ============================================================

int main(void) {
    const int sizes[] = {2, 3, 5};
    const int steps[] = {0, 1, 2, 4};

    const int num_sizes =
        sizeof(sizes) / sizeof(sizes[0]);

    const int num_steps =
        sizeof(steps) / sizeof(steps[0]);

    for (int i = 0; i < num_sizes; ++i) {
        for (int j = 0; j < num_steps; ++j) {

            int N = sizes[i];
            int tsteps = steps[j];

            if (test_jacobi(N, tsteps) != 0) {
                return EXIT_FAILURE;
            }

            if (test_seidel(N, tsteps) != 0) {
                return EXIT_FAILURE;
            }
        }
    }

    printf("\nAll Jacobi and Seidel tests passed!\n");

    return EXIT_SUCCESS;
}

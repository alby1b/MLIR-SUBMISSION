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

extern void _mlir_ciface_test_sweep(MemRef2D *input);

static double input_value(int i, int j) {
    return 5.0 * (i * i + 3 * j * j + i * j);
}

static void reference_sweep(int N, double *A) {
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

static int test_size(int N) {
    double mlir_data[25] = {0.0};
    double reference_data[25] = {0.0};

    for (int i = 0; i < N; ++i) {
        for (int j = 0; j < N; ++j) {
            double value = input_value(i, j);
            mlir_data[i * N + j] = value;
            reference_data[i * N + j] = value;
        }
    }

    reference_sweep(N, reference_data);

    MemRef2D descriptor = {
        .allocated = mlir_data,
        .aligned = mlir_data,
        .offset = 0,
        .sizes = {N, N},
        .strides = {N, 1}
    };

    _mlir_ciface_test_sweep(&descriptor);

    const double tolerance = 1e-12;

    for (int i = 0; i < N; ++i) {
        for (int j = 0; j < N; ++j) {
            double difference = fabs(
                mlir_data[i * N + j] -
                reference_data[i * N + j]
            );

            if (difference > tolerance) {
                printf(
                    "FAIL: N=%d, position=(%d,%d), "
                    "MLIR=%f, C=%f\n",
                    N, i, j,
                    mlir_data[i * N + j],
                    reference_data[i * N + j]
                );
                return 1;
            }
        }
    }

    printf("SUCCESS: MLIR and C results match for N=%d\n", N);
    return 0;
}

int main(void) {
    const int sizes[] = {2, 3, 5};
    const int num_tests = sizeof(sizes) / sizeof(sizes[0]);

    for (int k = 0; k < num_tests; ++k) {
        if (test_size(sizes[k]) != 0) {
            return EXIT_FAILURE;
        }
    }

    printf("\nAll stencil.sweep tests passed!\n");
    return EXIT_SUCCESS;
}

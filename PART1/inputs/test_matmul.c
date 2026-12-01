#include <stdio.h>
#include <stdint.h>
#include <math.h>

void matmul_generic(
    float*, float*, int64_t, int64_t, int64_t, int64_t, int64_t,
    float*, float*, int64_t, int64_t, int64_t, int64_t, int64_t,
    float*, float*, int64_t, int64_t, int64_t, int64_t, int64_t
);

int main(void) {
    float A[2][3] = {{1, 2, 3}, {4, 5, 6}};
    float B[3][2] = {{7, 8}, {9, 10}, {11, 12}};

    float C_mlir[2][2] = {{0, 0}, {0, 0}};
    float C_ref[2][2] = {{0, 0}, {0, 0}};

    // MLIR implementation
    matmul_generic(
        &A[0][0], &A[0][0], 0, 2, 3, 3, 1,
        &B[0][0], &B[0][0], 0, 3, 2, 2, 1,
        &C_mlir[0][0], &C_mlir[0][0], 0, 2, 2, 2, 1
    );

    // C reference implementation
    for (int i = 0; i < 2; i++) {
        for (int j = 0; j < 2; j++) {
            for (int k = 0; k < 3; k++) {
                C_ref[i][j] += A[i][k] * B[k][j];
            }
        }
    }

    printf("MLIR result:\n");
    for (int i = 0; i < 2; i++) {
        for (int j = 0; j < 2; j++)
            printf("%8.1f ", C_mlir[i][j]);
        printf("\n");
    }

    printf("\nC reference result:\n");
    for (int i = 0; i < 2; i++) {
        for (int j = 0; j < 2; j++)
            printf("%8.1f ", C_ref[i][j]);
        printf("\n");
    }

    int correct = 1;
    for (int i = 0; i < 2; i++) {
        for (int j = 0; j < 2; j++) {
            if (fabsf(C_mlir[i][j] - C_ref[i][j]) > 1e-5f)
                correct = 0;
        }
    }

    if (correct)
        printf("\nSUCCESS: MLIR and C results match!\n");
    else
        printf("\nERROR: Results do not match!\n");

    return correct ? 0 : 1;
}

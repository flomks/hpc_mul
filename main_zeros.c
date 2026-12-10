//
// Created by Florian Möcks on 20.11.26.
//

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <malloc.h>
#include <immintrin.h>

#define ALIGNMENT 32

int main() {
    // x_i+1 = A * x_i

    // Loop for the MFLOP table
    int maxN = 200;

    for (int N = 1; N <= maxN; N++) {

        int paddedN = ((N + 3) / 4) * 4;

        const int vectorN = N - N % 4;
        const int remainder = N % 4;

        // set_epi64x lists lanes from highest to lowest. Active lanes have MSB 1.
        const __m256i tail_mask = _mm256_set_epi64x(
            0, remainder > 2 ? -1LL : 0,
            remainder > 1 ? -1LL : 0, remainder > 0 ? -1LL : 0);

        // dynamic matrix
        double **A;
        A = (double **) malloc(N * sizeof(double *));
        A[0] = (double *) _aligned_malloc(N * paddedN * sizeof(double), ALIGNMENT);

        for (int i = 1; i < N; i++) {
            A[i] = A[0] + i * paddedN;
        }

        // values
        for (int i = 0; i < N; i++) {
            for (int j = 0; j < N; j++) {
                A[i][j] = i * N + j + 1.0;
            }
        }

        // x matrix
        double *x = (double *) _aligned_malloc(paddedN * sizeof(double), ALIGNMENT);

        for (int i = 0; i < N; i++) {
            x[i] = i + 1;
        }

        // matrix multiplication
        double *x_result = (double *) _aligned_malloc(paddedN * sizeof(double), ALIGNMENT);

        size_t repetitions = 1;
        size_t total_repetitions = 0;
        double total_seconds = 0.0;
        int calibrated = 0;
        int measured_blocks = 0;
        double seconds;

        do {
            struct timespec startTime, stopTime, diffTime;
            clock_gettime(CLOCK_MONOTONIC, &startTime);

            for (size_t r = 0; r < repetitions; r++) {
                for (register int i = 0; i < N; i++) {
                    __m256d ri, rj, rk;
                    rk = _mm256_setzero_pd();

                    register int j = 0;
                    for (; j + 3 < N; j += 4) {
                        ri = _mm256_load_pd(&(A[i][j]));
                        rj = _mm256_load_pd(&(x[j]));
                        rk = _mm256_fmadd_pd(ri, rj, rk);
                    }
                    if (remainder != 0) {
                        // Inactive lanes are not read and become zero in the register.
                        ri = _mm256_maskload_pd(&A[i][vectorN], tail_mask);
                        rj = _mm256_maskload_pd(&x[vectorN], tail_mask);
                        rk = _mm256_fmadd_pd(ri, rj, rk);
                    }

                    double sums[4];
                    _mm256_storeu_pd(sums, rk);
                    x_result[i] = sums[0] + sums[1] + sums[2] + sums[3];
                }
                // Make the whole output observable after every timed repetition.
                __asm__ volatile("" : : "r"(x_result) : "memory");
            }

            clock_gettime(CLOCK_MONOTONIC, &stopTime);

            diffTime.tv_sec = stopTime.tv_sec - startTime.tv_sec;
            diffTime.tv_nsec = stopTime.tv_nsec - startTime.tv_nsec;
            if (diffTime.tv_nsec < 0) {
                diffTime.tv_nsec += 1000000000L;
                diffTime.tv_sec--;
            }
            seconds = diffTime.tv_sec + diffTime.tv_nsec / 1e9;
            if (!calibrated) {

                if (seconds >= 0.2) {
                    calibrated = 1;
                } else {
                    repetitions *= 2;
                }
            } else {

                // Include every multiplication from all nine measurement blocks.
                total_seconds += seconds;
                total_repetitions += repetitions;
                measured_blocks++;
            }
        } while (measured_blocks < 9);

        const double mean_time = total_seconds / (double) total_repetitions;

        const double mflops = (2.0 * N * N) / (mean_time * 1e6);
        printf("%d %f\n", N, mflops);

        _aligned_free(x_result);
        _aligned_free(x);
        _aligned_free(A[0]);
        free(A);
    }
    return 0;
}

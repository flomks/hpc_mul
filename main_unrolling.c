//
// Created by Florian Möcks on 20.11.26.
//

#include <stdio.h>
#include <stdlib.h>
#include <time.h>

int main() {
    // x_i+1 = A * x_i

    // Loop for the MFLOP table
    int maxN = 200;

    for (int N = 1; N <= maxN; N++) {

        // dynamic matrix
        double **A;

        A = (double **) malloc(N * sizeof(double *));
        A[0] = (double *) malloc(N * N * sizeof(double));

        for (int i = 1; i < N; i++) {
            A[i] = A[0] + i * N;
        }

        // values
        for (int i = 0; i < N; i++) {
            for (int j = 0; j < N; j++) {
                A[i][j] = i * N + j + 1.0;
            }
        }

        // x matrix
        double *x = (double *) malloc(N * sizeof(double));

        for (int i = 0; i < N; i++) {
            x[i] = i + 1;
        }

        // matrix multiplication
        double *x_result = (double *) malloc(N * sizeof(double));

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
                for (int i = 0; i < N; i++) {
                    x_result[i] = 0.0;

                    int j = 0;
                    for (; j + 3 < N; j += 4) {
                        x_result[i] += A[i][j] * x[j];
                        x_result[i] += A[i][j + 1] * x[j + 1];
                        x_result[i] += A[i][j + 2] * x[j + 2];
                        x_result[i] += A[i][j + 3] * x[j + 3];
                    }
                    for (; j < N; j++) {
                        x_result[i] += A[i][j] * x[j];
                    }
                }
                // Make the whole output observable after every timed repetition.
                __asm__ volatile("" : : "r"(x_result) : "memory");
            }

            clock_gettime(CLOCK_MONOTONIC, &stopTime);

            // Realisierung II aus der Vorlesung.
            diffTime.tv_sec = stopTime.tv_sec - startTime.tv_sec;
            diffTime.tv_nsec = stopTime.tv_nsec - startTime.tv_nsec;
            if (diffTime.tv_nsec < 0) {
                diffTime.tv_nsec += 1000000000L;
                diffTime.tv_sec--;
            }

            seconds = diffTime.tv_sec + diffTime.tv_nsec / 1e9;

            if (!calibrated) {
                // Preparation only: choose a block size, then keep it fixed.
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

        free(x_result);
        free(x);
        free(A[0]);
        free(A);
    }
    return 0;
}

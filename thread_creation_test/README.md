# zgemm inside an inactive OpenMP region

`rep.f90` calls 400 times `zgemm` (3000x3000 times 3000x32), either without an OpenMP region (`./rep 0`) or inside `!$omp parallel if(.false.)` (`./rep 1`), as `add_ll_matrices_times_vectors` did with one worker. `cnt.c` counts the calls of `pthread_create` (used with `LD_PRELOAD`).

    gfortran -O2 -fopenmp rep.f90 -o rep -lopenblas
    gcc -O2 -shared -fPIC cnt.c -o cnt.so -ldl
    OMP_NUM_THREADS=16 LD_PRELOAD=./cnt.so ./rep 0
    OMP_NUM_THREADS=16 LD_PRELOAD=./cnt.so ./rep 1

Otus login node, GCC 14.3.0, OpenBLAS 0.3.30 (OpenMP build):

| | time (s) | `pthread_create` calls |
|---|---:|---:|
| no region, 16 threads | 0.77 | 15 |
| inside `parallel if(.false.)`, 16 threads | 1.15 | 6015 |
| no region, 1 thread | 10.4 | 0 |
| inside `parallel if(.false.)`, 1 thread | 10.4 | 0 |

Inside the inactive region the products still run on 16 threads, but every `zgemm` call creates 15 new threads (libgomp does not reuse its threads for a parallel region nested in another one, even an inactive one).

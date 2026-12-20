# RI-RS k-point Θ(iτ): matrix products on all OpenMP threads again

Benchmark for the CP2K pull request that runs the matrix products of `add_ll_matrices_times_vectors` (`src/ri_rs/ri_rs_kp_X_ll_fft.F`) outside an OpenMP region when only one worker is used.

All runs on one node of the PC2 cluster Otus (2 x AMD EPYC 9655, 192 cores), GCC 14 / OpenMPI / OpenBLAS (OpenMP build) from the toolchain `foss-2025b`, CP2K Release build.

## 1. Na, RI-RS RPA energy, forces and stress tensor, 10x10x10 k-points (`na_rpa/`)

Na bcc (1 atom, a = 4.1 Å), basis QZ-RPA-METAL, `RUN_TYPE ENERGY_FORCE` with analytical stress tensor, 12 MPI ranks x 16 OpenMP threads (`na.sbatch`).

| | current CP2K master | this pull request |
|---|---:|---:|
| Θ(iτ) step, last progress line (s) | 700.0 | 99.7 |
| `compute_rpa_theta` (s) | 894.5 | 125.4 |
| `add_ll_matrices_times_vectors` (s) | 1061.8 | 84.2 |
| whole run (s) | 2530.6 | 1569.0 |
| total energy (Ha) | -48.254275744702 | -48.254275744704 |
| total atomic force (Ha/bohr) | 5.04024348E-08 | 5.04024999E-08 |
| 1/3 trace of the stress tensor (bar) | 4002.06809 | 4002.06768 |

Both builds from the same clean source of the current CP2K master; the second one has the change of this pull request.

## 2. Si, PBE0 with RI-RS HFX and k-points (`growl_si/`)

The benchmark of pull request cp2k/cp2k#7037 (inputs from https://github.com/cp2k/cp2k/pull/7037, unchanged): conventional Si cell (8 atoms), PBE0, GAPW, ADMM, pob-DZVP-rev2, `RI_AO_RATIO 3`, `RS_AO_RATIO 8`, 6x6x6 and 8x8x8 k-points, 4 MPI ranks x 6 OpenMP threads. The PBE wavefunction it restarts from was computed first with `inputs/Si_conv-pbe-666.inp` / `inputs/Si_conv-pbe-888.inp`. Here several OpenMP workers are used, so the pull request does not change the code path; three runs each, current CP2K master and this pull request alternating on the same node (`node666.sbatch`, `node888.sbatch`).

8x8x8:

| run | total energy (Ha) | `setup_hfx_ri_rs_kp` (s) | `hfx_ri_rs_kp_update_ks` (s) | whole run (s) |
|---|---:|---:|---:|---:|
| current CP2K master 1 | -2314.590232913946 | 16.1 | 24.2 | 36.0 |
| current CP2K master 2 | -2314.590232913946 | 14.7 | 22.7 | 34.5 |
| current CP2K master 3 | -2314.590232913946 | 14.6 | 22.6 | 34.4 |
| this pull request 1 | -2314.590232913946 | 15.1 | 23.1 | 35.2 |
| this pull request 2 | -2314.590232913946 | 14.3 | 22.4 | 35.1 |
| this pull request 3 | -2314.590232913946 | 15.7 | 23.7 | 35.4 |

6x6x6:

| run | total energy (Ha) | `setup_hfx_ri_rs_kp` (s) | `hfx_ri_rs_kp_update_ks` (s) | whole run (s) |
|---|---:|---:|---:|---:|
| current CP2K master 1 | -2314.590556452937 | 10.9 | 14.3 | 26.9 |
| current CP2K master 2 | -2314.590556452937 | 11.6 | 15.0 | 21.0 |
| current CP2K master 3 | -2314.590556452937 | 11.5 | 14.8 | 20.8 |
| this pull request 1 | -2314.590556452937 | 9.7 | 13.1 | 19.2 |
| this pull request 2 | -2314.590556452937 | 10.2 | 13.5 | 19.6 |
| this pull request 3 | -2314.590556452937 | 10.0 | 13.4 | 19.5 |

Paths of the cluster are replaced by `<run_dir>`, `<scratch>`, `<user>`, `<project>`.

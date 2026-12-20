#!/bin/bash
#SBATCH --ntasks-per-node=12
#SBATCH --cpus-per-task=16
#SBATCH --exclusive
#SBATCH --no-requeue
# Na bcc RI-RS RPA energy, forces and stress tensor, 10x10x10 k-points: build $V (master = current CP2K master, pr = this pull request)
B=<run_dir>
export CP2K_DATA_DIR=$B/source/data OMP_NUM_THREADS=16 OMP_PLACES=cores OMP_PROC_BIND=close OPENBLAS_NUM_THREADS=1 OMP_STACKSIZE=256M
source /etc/profile >/dev/null 2>&1; module load chem CP2K/2026.2-foss-2025b-cpu >/dev/null 2>&1
ulimit -s unlimited
export LD_LIBRARY_PATH=$B/runtime_$V:$LD_LIBRARY_PATH
srun -n $SLURM_NTASKS -c $SLURM_CPUS_PER_TASK --cpu-bind=cores $B/runtime_$V/cp2k.psmp -i Na.inp -o Na.out > Na.log 2>&1 < /dev/null

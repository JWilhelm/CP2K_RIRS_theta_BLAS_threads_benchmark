#!/bin/bash
#SBATCH --ntasks-per-node=4
#SBATCH --cpus-per-task=6
#SBATCH --exclusive
#SBATCH --no-requeue
# Growl1234's 8x8x8 Si PBE0 benchmark of PR cp2k/cp2k#7037: current master vs this PR, alternating, 3 repetitions, exclusive node
B=<run_dir>
source /etc/profile >/dev/null 2>&1; module load chem CP2K/2026.2-foss-2025b-cpu >/dev/null 2>&1
export CP2K_DATA_DIR=$B/source/data OMP_NUM_THREADS=6 OMP_PLACES=cores OMP_PROC_BIND=close OPENBLAS_NUM_THREADS=1 OMP_STACKSIZE=256M
ulimit -s unlimited; G=$B/growl_si
for rep in 1 2 3; do for v in master pr; do
  d=$G/node888/${v}_$rep; mkdir -p $d; cp $G/inputs/Si_conv-rirs-888.inp $G/888/pbe/Si_conv-pbe-RESTART.kp $d/; cd $d
  LD_LIBRARY_PATH=$B/runtime_$v:$LD_LIBRARY_PATH srun -n 4 -c 6 --cpu-bind=cores $B/runtime_$v/cp2k.psmp -i Si_conv-rirs-888.inp -o Si_conv-rirs-888.out > log 2>&1
  echo "$v $rep done $(date +%T)"
done; done

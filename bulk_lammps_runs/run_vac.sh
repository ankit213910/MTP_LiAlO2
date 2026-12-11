#!/bin/bash
#SBATCH -A <your_account>
#SBATCH -p <your_partition>
#SBATCH -t 01:00:00
#SBATCH -N 1
#SBATCH --ntasks-per-node=24
#SBATCH --exclusive
#SBATCH -J vac
#SBATCH -o pic_%a.out
#SBATCH -e pic_%a.err
#SBATCH --mail-user=<your_email>
#SBATCH --mail-type=END
#
# Runs LAMMPS on 4 cells (perfect, Li vacancy, Al vacancy, O vacancy) for every potential (*.mtp) in pot/,
# all at the same time, and writes the energies to energies.txt.
#
# Usage:  put the .mtp files in pot/, then   bash run_vac.sh   (not sbatch: the script submits itself)
#
# What happens:
#   1. The script finds the N potentials in pot/ and submits itself as a job array of 4*N tasks
#      (task table in pot_list.txt; an old energies.txt is renamed energies.txt.<date>).
#   2. Each task does one run in runs/<potential>/<cell>/, using lammps_files/in.mlp_<cell> stopped
#      after "unfix 1" (minimization + 20000-step NPT at 0.05 K). Screen output goes to pic_<task>.out.
#   3. Each task adds one line to energies.txt:
#        E_min = energy after minimization,  E_npt = TotEng at the end of NPT,  T_npt = final temperature
#      (eV, whole cell; NA if the run crashed).
#   Then:  column -t energies.txt   or   python get_v.py   for the vacancy formation energies.

# folder of this script (inside the job, SLURM_SUBMIT_DIR is that same folder)
HERE=${SLURM_SUBMIT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}
VAC=$HERE/lammps_files
POTDIR=$HERE/pot
cells=(perfect li_vac al_vac o_vac)

# ---------------------------------------------------------------------------------------------------------------
# 1. submission (run with bash, not inside a SLURM job)
# ---------------------------------------------------------------------------------------------------------------
if [ -z "$SLURM_ARRAY_TASK_ID" ]; then
  cd $HERE || exit 1
  shopt -s nullglob
  list=()
  for f in $POTDIR/*.mtp; do list+=("$(basename "$f")"); done
  n=${#list[@]}
  if [ $n -eq 0 ]; then
    echo "no *.mtp files in $POTDIR - nothing submitted"
    exit 1
  fi
  for p in "${list[@]}"; do
    case "$p" in *" "*) echo "potential name with a space is not supported: '$p'"; exit 1 ;; esac
  done

  # task table of this submission
  {
    echo "task potential cell"
    for ((i = 0; i < 4 * n; i++)); do echo "$i ${list[$((i / 4))]} ${cells[$((i % 4))]}"; done
  } > pot_list.txt

  # keep the energies of an earlier submission, start a new table with a header
  [ -f energies.txt ] && mv energies.txt energies.txt.$(date +%Y%m%d_%H%M%S)
  echo "potential cell E_min E_npt T_npt" > energies.txt

  echo "$n potential(s) in $POTDIR -> $((4 * n)) tasks:"
  column -t pot_list.txt
  export POTS="${list[*]}"
  sbatch --array=0-$((4 * n - 1)) --export=ALL "$HERE/run_vac.sh"
  exit $?
fi

# ---------------------------------------------------------------------------------------------------------------
# 2. one array task
# ---------------------------------------------------------------------------------------------------------------
export LAMMPS_HOME=/share/apps/lammps/lammps-29Aug2024
export LAMMPS_POTENTIALS=${LAMMPS_HOME}/potentials
export MSI2LMP_LIBRARY=${LAMMPS_HOME}/tools/msi2lmp/frc_files
export PATH=${LAMMPS_HOME}/install/bin:${PATH}
ulimit -s unlimited
echo "mpirun:     $(which mpirun)"
echo "lmp_rocky9: $(which lmp_rocky9)"

LMP=lmp_rocky9
NP=24

# which run this task does (list of potentials passed by the submission step, see pot_list.txt)
if [ -z "$POTS" ]; then
  echo "POTS is empty: submit with   bash run_vac.sh   not with sbatch"
  exit 1
fi
read -r -a pots <<< "$POTS"
i=$SLURM_ARRAY_TASK_ID
pot=${pots[$((i / 4))]}
cell=${cells[$((i % 4))]}
name=${pot%.mtp}

if [ ! -f "$POTDIR/$pot" ]; then
  echo "=== task $i: $POTDIR/$pot not found (removed after submission?)"
  flock $HERE/energies.txt -c "echo '$name $cell NA NA NA' >> $HERE/energies.txt"
  exit 1
fi

# data file of this cell
case $cell in
  perfect) data=$VAC/big_without_t_charge ;;
  li_vac)  data=$VAC/big_without_t_li_vac ;;
  al_vac)  data=$VAC/big_without_t_al_vac ;;
  o_vac)   data=$VAC/big_without_t_o_vac ;;
esac

dir=$HERE/runs/$name/$cell
mkdir -p $dir
cd $dir

# input: your in.mlp_<cell>, read_data replaced by the full path, cut after "unfix 1"
sed -e "s|^read_data.*|read_data $data|" -e '/^unfix 1/q' $VAC/in.mlp_$cell > in.lmp

# potential
echo "mtp-filename $POTDIR/$pot" >  mlip.ini
echo "select FALSE"              >> mlip.ini

echo "=== task $i   $name  $cell   start $(date)   node $(hostname)"
mpirun -np $NP $LMP -in in.lmp -log log.lammps > screen.out 2>&1
status=$?

# E_min: the third number on the line after "Energy initial, next-to-last, final"
E_min=$(grep -A1 "Energy initial, next-to-last, final" log.lammps | tail -1 | awk '{print $3}')

# E_npt, T_npt: TotEng and Temp on the last line before the first "Loop time ... 20000 steps"
# (columns found from the "Step Temp ... TotEng ..." header line, so the thermo_style order does not matter)
read -r E_npt T_npt <<< "$(awk '/^ *Step +Temp/{for(k=1;k<=NF;k++){if($k=="TotEng") c=k; if($k=="Temp") t=k}; on=1; next}
                                /^Loop time/{if(on){print last; exit}}
                                on{last=$c " " $t}' log.lammps)"

# a run that crashed before that stage has no value: write NA so the table columns stay aligned
E_min=${E_min:-NA}
E_npt=${E_npt:-NA}
T_npt=${T_npt:-NA}

echo "    exit status $status   E_min = $E_min   E_npt = $E_npt   T_npt = $T_npt K   end $(date)"
grep -m1 "ERROR" log.lammps screen.out

# add this run's line to the shared table; flock makes two tasks that finish together write one after the other
flock $HERE/energies.txt -c "echo '$name $cell $E_min $E_npt $T_npt' >> $HERE/energies.txt"

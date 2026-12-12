# bulk_lammps_runs

Computes vacancy formation energies (V_Li, V_Al, V_O) for one or more MTP potentials. Each
potential is run in LAMMPS on four 3456-atom bulk cells: perfect, Li vacancy, Al vacancy and
O vacancy. Each run is a CG minimization followed by 20000 steps of NPT at 0.05 K and 0 bar.

## Requirements

- LAMMPS built with the MLIP-2 interface (`pair_style mlip`)
- Slurm and MPI
- Python 3 (for `get_v.py`)

## Setup

Edit `run_vac.sh` for your cluster:

- the `#SBATCH` lines (account, partition, email)
- `LAMMPS_HOME` and `PATH`, which point to your LAMMPS installation
- `LMP` (the name of the LAMMPS executable) and `NP` (MPI ranks per run)

## Running

1. Copy the potentials to test into `pot/`. Every `*.mtp` file there is run, and the file
   names must not contain spaces.

   ```bash
   cp ../4_nov05_vo_high_outcar_reduced/out/pot_e10_i1000.mtp pot/
   ```

2. Submit the runs. Use `bash`, not `sbatch`: the script submits itself as a job array with
   4 tasks per potential.

   ```bash
   bash run_vac.sh
   ```

   Each run is written to `runs/<potential>/<cell>/`, and each finished task adds one line to
   `energies.txt`. If an `energies.txt` already exists, it is renamed with the date first.

3. When all tasks have finished, sort the table and compute the formation energies:

   ```bash
   bash update_energies.sh          # rebuilds energies.txt in the order get_v.py expects
   python get_v.py                  # all potentials
   python get_v.py pot_e10_i1000    # only some potentials
   ```

   `get_v.py` prints the formation energies and their errors against DFT, and also writes them
   to `vac_energies.txt`.

## Output

`energies.txt` has one line per run (energies in eV per cell; `NA` if the run crashed):

| Column | Meaning |
|---|---|
| `potential` | potential name (file name without `.mtp`) |
| `cell` | `perfect`, `li_vac`, `al_vac` or `o_vac` |
| `E_min` | energy after the minimization |
| `E_npt` | total energy at the end of the NPT run (used by `get_v.py`) |
| `T_npt` | temperature at the end of the NPT run (K) |

`runs/stage4/` contains example output from the Stage 4 potential.

Improving Defect Energetics in Machine-Learned Potentials for LiAlO₂ Through Energy Separated Training Data
=========================================================


  4_nov05_vo_high_outcar_reduced/   training set and fitted potentials (Stage 4, the final training set)
  bulk_lammps_runs/                 LAMMPS vacancy formation energy test in a 3456-atom bulk cell

Atom types (same order in MTP and LAMMPS): H, Li, Al, O


4_nov05_vo_high_outcar_reduced
------------------------------
Stage 4 is the last of four training stages, each adding data to the previous one. It has
1365 DFT configs, including 85 short-range cascade cells. Its README lists the configs
per composition and its potentials.

Compositions (128-atom Li32 Al32 O64 supercell, DFT energies in eV)
  perfect             Li32 Al32 O64
  H + perfect         H1 Li32 Al32 O64
  V_Li / V_O / V_Al   one Li / O / Al vacancy
  H + V_Li+V_Al+V_O   one H atom and one vacancy of each type (H1 Li31 Al31 O62)

Files
  train.cfg                 training set (MLIP-2 cfg format)
  06.mtp                    untrained level-6 MTP template
  mlip_startup_e1_i100      training script -> out/pot_e1_i100.mtp,   log pic_e1_i100.out
  mlip_startup_e10_i1000    training script -> out/pot_e10_i1000.mtp, log pic_e10_i1000.out
  pic.out                   training log of out/pot_ew10_reduced.mtp

Potential names (weights E = energy, F = force, S = stress)
  pot_e1_i100.mtp      E 1,  F 0.01, S 0.001, at most 100 iterations
  pot_e10_i1000.mtp    E 10, F 0.01, S 0.001, at most 1000 iterations
  pot_lvl06.mtp        level 6, default weights (E 1, F 0.01, S 0.001)
  pot_ew10_*.mtp       energy weight 10 (E 10, F 0.01, S 0.001)
  Iteration counts are main BFGS iterations after 75 pre-training iterations.


bulk_lammps_runs
----------------
Runs a potential on four bulk cells (perfect, V_Li, V_Al, V_O) and computes the vacancy
formation energies.

  lammps_files/
    big_without_t_charge      perfect cell, 3456 atoms (3x3x3 of the 128-atom cell), no H
    big_without_t_li_vac      the same cell with one Li vacancy (3455 atoms)
    big_without_t_al_vac      ... one Al vacancy
    big_without_t_o_vac       ... one O vacancy
    in.mlp_<cell>             LAMMPS input: MTP + ZBL at short range (hybrid/overlay, 0.5-1.0 A),
                              CG minimization, then 20000 steps of NPT at 0.05 K and 0 bar
  pot/                        put the .mtp files to test here
  run_vac.sh                  bash run_vac.sh: submits a Slurm job array (4 runs per potential in pot/),
                              results in runs/<potential>/<cell>/ and energies.txt
                              (E_min = after minimization, E_npt = end of NPT, T_npt, eV per cell).
                              Set the #SBATCH lines and the LAMMPS path for your cluster first.
  update_energies.sh          rebuilds energies.txt from the logs already in runs/
  get_v.py                    vacancy formation energies from E_npt, compared with DFT
  runs/stage4/                the runs of the Stage 4 potential

Formation energies (get_v.py; reference energies in eV per formula unit)
  E_f(V_Li) = E(V_Li) + E(Li2O)/2   - E(perfect) - E(O2)/4
  E_f(V_Al) = E(V_Al) + E(Al2O3)/2  - E(perfect) - 3 E(O2)/4
  E_f(V_O)  = E(V_O)  + E(O2)/4 + E(H2O)/2 - E(perfect) - E(H2)/2
  Li2O -14.2635, O2 -9.896, H2 -6.7768, Al2O3/2 -18.7, H2O -14.22
  DFT reference (Sassi et al., 2022): V_Li 2.32, V_Al 4.64, V_O 6.86 eV

Stage 4 results (runs/stage4)
  cell       E_npt (eV)     E_f (eV)   DFT (eV)
  perfect    -22942.608
  V_Li       -22935.984     1.97       2.32
  V_Al       -22926.980     4.35       4.64
  V_O        -22932.154     4.26       6.86

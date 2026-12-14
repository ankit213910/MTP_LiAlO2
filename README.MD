# Improving Defect Energetics in Machine-Learned Potentials for LiAlO₂ Through Energy Separated Training Data

| Folder | Contents |
|---|---|
| [`4_nov05_vo_high_outcar_reduced/`](4_nov05_vo_high_outcar_reduced/) | Training set and fitted potentials  |
| [`bulk_lammps_runs/`](bulk_lammps_runs/) | LAMMPS vacancy formation energy test in a 3456-atom bulk cell |

**Atom types** (order in MTP and LAMMPS): H, Li, Al, O

The [MLIP-2](https://gitlab.com/ashapeev/mlip-2) package was used to perform MTP training.


---

## 4_nov05_vo_high_outcar_reduced

Stage 4 is the last of four training stages, each adding data to the previous one. It has
1365 DFT configs, including 85 short-range cascade cells. Its
[README](4_nov05_vo_high_outcar_reduced/README.txt) lists the configs per composition and its potentials.

### Compositions

128-atom Li₃₂Al₃₂O₆₄ supercell, DFT energies in eV.

| Label | Composition |
|---|---|
| perfect | Li₃₂ Al₃₂ O₆₄ |
| H + perfect | H₁ Li₃₂ Al₃₂ O₆₄ |
| V_Li / V_O / V_Al | one Li / O / Al vacancy |
| H + V_Li+V_Al+V_O | one H atom and one vacancy of each type (H₁ Li₃₁ Al₃₁ O₆₂) |

### Files

| File | Description |
|---|---|
| `train.cfg` | Training set (MLIP-2 cfg format) |
| `06.mtp` | Untrained level-6 MTP template |
| `mlip_startup_e1_i100` | Training script → `out/pot_e1_i100.mtp`, log `pic_e1_i100.out` |
| `mlip_startup_e10_i1000` | Training script → `out/pot_e10_i1000.mtp`, log `pic_e10_i1000.out` |
| `pic.out` | Training log of `out/pot_ew10_reduced.mtp` |

### Potential names

Weights: E = energy, F = force, S = stress.

| Potential | Weights | Iterations |
|---|---|---|
| `pot_e1_i100.mtp` | E 1, F 0.01, S 0.001 | at most 100 |
| `pot_e10_i1000.mtp` | E 10, F 0.01, S 0.001 | at most 1000 |
| `pot_lvl06.mtp` | level 6, default weights (E 1, F 0.01, S 0.001) | |
| `pot_ew10_*.mtp` | energy weight 10 (E 10, F 0.01, S 0.001) | |

Iteration counts are main BFGS iterations after 75 pre-training iterations.

---

## bulk_lammps_runs

Runs a potential on four bulk cells (perfect, V_Li, V_Al, V_O) and computes the vacancy
formation energies.

| Path | Description |
|---|---|
| `lammps_files/big_without_t_charge` | Perfect cell, 3456 atoms (3×3×3 of the 128-atom cell), no H |
| `lammps_files/big_without_t_li_vac` | The same cell with one Li vacancy (3455 atoms) |
| `lammps_files/big_without_t_al_vac` | … one Al vacancy |
| `lammps_files/big_without_t_o_vac` | … one O vacancy |
| `lammps_files/in.mlp_<cell>` | LAMMPS input: MTP + ZBL at short range (hybrid/overlay, 0.5–1.0 Å), CG minimization, then 20000 steps of NPT at 0.05 K and 0 bar |
| `pot/` | Put the `.mtp` files to test here |
| `run_vac.sh` | `bash run_vac.sh`: submits a Slurm job array (4 runs per potential in `pot/`), results in `runs/<potential>/<cell>/` and `energies.txt` (E_min = after minimization, E_npt = end of NPT, T_npt, eV per cell). Set the `#SBATCH` lines and the LAMMPS path for your cluster first. |
| `update_energies.sh` | Rebuilds `energies.txt` from the logs already in `runs/` |
| `get_v.py` | Vacancy formation energies from E_npt, compared with DFT |
| `runs/stage4/` | The runs of the Stage 4 potential |

### Formation energies

`get_v.py`; reference energies in eV per formula unit.

```
E_f(V_Li) = E(V_Li) + E(Li2O)/2           - E(perfect) - E(O2)/4
E_f(V_Al) = E(V_Al) + E(Al2O3)/2          - E(perfect) - 3 E(O2)/4
E_f(V_O)  = E(V_O)  + E(O2)/4 + E(H2O)/2  - E(perfect) - E(H2)/2
```

| Reference | Li₂O | O₂ | H₂ | Al₂O₃/2 | H₂O |
|---|---|---|---|---|---|
| Energy (eV) | −14.2635 | −9.896 | −6.7768 | −18.7 | −14.22 |

DFT reference (Sassi et al., 2022): V_Li 2.32, V_Al 4.64, V_O 6.86 eV.

### Stage 4 results (`runs/stage4`)

| Cell | E_npt (eV) | E_f (eV) | DFT (eV) |
|---|---:|---:|---:|
| perfect | −22942.608 | | |
| V_Li | −22935.984 | 1.97 | 2.32 |
| V_Al | −22926.980 | 4.35 | 4.64 |
| V_O | −22932.154 | 4.26 | 6.86 |

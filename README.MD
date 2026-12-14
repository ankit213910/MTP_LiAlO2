# Improving Defect Energetics in Machine-Learned Potentials for LiAlO₂ Through Energy Separated Training Data

| Folder | Contents |
|---|---|
| [`4_nov05_vo_high_outcar_reduced/`](4_nov05_vo_high_outcar_reduced/) | Training set and fitted potentials  |

**Atom types** (order in MTP and LAMMPS): H, Li, Al, O

The [MLIP-2](https://gitlab.com/ashapeev/mlip-2) package was used to perform MTP training.


---

## 4_nov05_vo_high_outcar_reduced

Stage 4 is the last of four training stages, each adding data to the previous one. 
[README](4_nov05_vo_high_outcar_reduced/README.txt) lists the configs per composition and its potentials.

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

Iteration counts are main BFGS iterations after 75 pre-training iterations.

### Stage 4 results (`runs/stage4`)

| Cell | E_npt (eV) | E_f (eV) | DFT (eV) |
|---|---:|---:|---:|
| perfect | −22942.608 | | |
| V_Li | −22935.984 | 1.97 | 2.32 |
| V_Al | −22926.980 | 4.35 | 4.64 |
| V_O | −22932.154 | 4.26 | 6.86 |

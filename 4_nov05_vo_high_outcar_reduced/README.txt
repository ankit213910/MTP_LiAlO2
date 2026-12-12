Stage 4: high V_O + reduced short-range data
============================================

train.cfg   1365 configs = Stage 3 (1280) + new_outcar_reduced.cfg (85)
            new_outcar_reduced.cfg: 85 short-range cascade cells (H + perfect) chosen from 526
            consecutive MD snapshots so that every pair differs by a total squared displacement
            S >= 0.4 A^2. 

  composition         configs   E range (eV)
  perfect             99        -849.53 .. -848.83
  H + perfect         940       -848.44 .. -698.72   (855 + 85)
  V_Li                70        -838.00 .. -835.95
  V_O                 100       -835.61 .. -830.31
  V_Al                138       -829.05 .. -827.62
  H + V_Li+V_Al+V_O   18        -800.09 .. -797.59
  No config lies inside another composition's energy window.

Potentials
  out/pot_ew10_reduced.mtp  E 10, F 0.01, S 0.001, stopped after 700 of 1000 iterations (log: pic.out)
  out/pot_lvl06.mtp         E 1 (default weights), iteration count not recorded
  out/pot_e1_i100.mtp       E 1,  F 0.01, S 0.001, 100 iterations
  out/pot_e10_i1000.mtp     E 10, F 0.01, S 0.001, stopped after 950 of 1000 iterations

How to run the training (needs MLIP-2 "mlp" built with MPI; set the #SBATCH lines and modules first)
  sbatch mlip_startup_e10_i1000     -> out/pot_e10_i1000.mtp, log pic_e10_i1000.out
  sbatch mlip_startup_e1_i100       -> out/pot_e1_i100.mtp,   log pic_e1_i100.out
  Both can run at the same time in this folder.

Other files
  new_outcar_reduced.cfg  the 85 short-range cells added in this stage
  relaxed4.cfg            lowest-energy relaxed DFT cells: perfect -849.935, V_Li -842.794,
                          V_Al -832.592, V_O -838.787 eV
  train_energy.png        training-set energies per composition

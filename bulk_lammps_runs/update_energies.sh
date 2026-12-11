#!/bin/bash
# Rebuilds energies.txt from the LAMMPS logs that are already in runs/, without running LAMMPS.
#
#   bash update_energies.sh              rewrites energies.txt
#   bash update_energies.sh other.txt    writes the table to other.txt instead (energies.txt is not touched)
#
# For every runs/<potential>/<cell>/log.lammps it reads the same numbers as run_vac.sh:
#   E_min = final energy of the minimization (third number after "Energy initial, next-to-last, final")
#   E_npt = TotEng on the last thermo line of the 20000-step NPT run
#   T_npt = Temp on that same line
# A run that crashed, or is still running, has no finished NPT stage: its E_npt and T_npt are NA.
# Lines are ordered by potential, then perfect, li_vac, al_vac, o_vac.

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)   # the folder this script is in
OUT=${1:-energies.txt}
cd $HERE

tmp=$(mktemp $HERE/.energies_tmp.XXXXXX)
echo "potential cell E_min E_npt T_npt" > $tmp

for dir in runs/*/; do
  name=$(basename $dir)
  for cell in perfect li_vac al_vac o_vac; do
    log=runs/$name/$cell/log.lammps
    [ -f $log ] || continue

    E_min=$(grep -A1 "Energy initial, next-to-last, final" $log | tail -1 | awk '{print $3}')

    read -r E_npt T_npt <<< "$(awk '/^ *Step +Temp/{for(k=1;k<=NF;k++){if($k=="TotEng") c=k; if($k=="Temp") t=k}; on=1; next}
                                    /^Loop time/{if(on){print last; exit}}
                                    on{last=$c " " $t}' $log)"

    echo "$name $cell ${E_min:-NA} ${E_npt:-NA} ${T_npt:-NA}" >> $tmp
  done
done

# write the table; flock so a LAMMPS task that finishes at the same moment does not write into the middle of it
touch $OUT
flock $OUT -c "cat $tmp > $OUT"
rm -f $tmp

column -t $OUT

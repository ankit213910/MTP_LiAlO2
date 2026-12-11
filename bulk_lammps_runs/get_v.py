# Vacancy formation energies (VLi, VAl, VO) for every potential in energies.txt, using E_npt (4th column).
# energies.txt is assumed to be in blocks of 4 lines per potential, always in the order
#   perfect, li_vac, al_vac, o_vac      (run  bash update_energies.sh  first to get that order)
#
#   python get_v.py                               all potentials
#   python get_v.py 11_kick25_vac 16_kick50_all   only these potentials
#
# Prints, per potential: its name, the 4 E_npt energies, then the vacancy formation energies and
# errors vs DFT; the same text is written to vac_energies.txt.
# The old version (paste the four energies by hand) is old_scripts/get_v_paste.py.
import sys

Li2O = -14.2635
O2 = -9.896
H2 = -6.7768
halfAl2O3 = -18.7
H2O = -14.22

vli_dft = 2.32
val_dft = 4.64
vo_dft = 6.86

lines = [l.split() for l in open("energies.txt").readlines()[1:] if l.strip()]

# results[potential] = (perfect, li, al, o, vli, val, vo)
results = {}
for k in range(0, len(lines) - 3, 4):
    block = lines[k:k + 4]
    name = block[0][0]
    perfect, li, al, o = (float(w[3]) for w in block)   # E_npt

    vli = (li + Li2O / 2) - (perfect + O2 / 4)
    val = (al + halfAl2O3) - (perfect + O2 * 3 / 4)
    vo = (o + O2 / 4 + H2O / 2) - (perfect + H2 / 2)
    results[name] = (perfect, li, al, o, vli, val, vo)

wanted = sys.argv[1:] or list(results)
for p in wanted:
    if p not in results:
        sys.exit(f"{p} not in energies.txt; available: {' '.join(results)}")


def err(x, ref):
    return 100.0 * abs(x - ref) / ref


out = []
for p in wanted:
    perfect, li, al, o, vli, val, vo = results[p]
    out += [p,
            f"perfect {perfect:.3f}  diff",
            f"li_vac  {li:.3f} {li - perfect:7.3f}",
            f"al_vac  {al:.3f} {al - perfect:7.3f}",
            f"o_vac   {o:.3f} {o - perfect:7.3f}",
            f"VLi: {vli:.3f}, error {err(vli, vli_dft):.3f}",
            f"VAl: {val:.3f}, error {err(val, val_dft):.3f}",
            f"Vo: {vo:.3f}, error {err(vo, vo_dft):.3f}",
            ""]

text = "\n".join(out)
print(text, end="")
open("vac_energies.txt", "w").write(text)
print("written to vac_energies.txt")

"""Rebuild the original vector figure; optional dependency matplotlib==3.10.7.

Only proven bounds are plotted. No approximation to the unknown frontier is drawn.
Run from any directory: python paper/figures/make_tradeoff.py
"""
from fractions import Fraction
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

d_minus = Fraction(87, 400)
d_plus = Fraction(8, 25)
d_h = Fraction(63944565642991, 200000000000000)
c = Fraction(272091015598961, 500000000000000)
a = Fraction(227079, 250000)
b = Fraction(809343, 500000)
lower = a - b * d_minus
assert lower == Fraction(111250359, 200000000)
assert lower - c == Fraction(6034881901039, 500000000000000)
assert d_h < d_plus and lower > c

plt.rcParams.update({"font.size": 11, "font.family": "DejaVu Sans",
                     "axes.spines.top": False, "axes.spines.right": False,
                     "pdf.fonttype": 42})
fig, ax = plt.subplots(figsize=(6.5, 3.6), layout="constrained")
left, right = Fraction(21, 100), Fraction(33, 100)
ax.plot([float(left), float(right)], [float(a-b*left), float(a-b*right)],
        color="#1b5e91", lw=2, label="Universal lower bound")
ax.hlines(float(c), float(d_h), float(right), color="#b45c16", lw=2.5,
          label="Certified feasible upper")
ax.plot(float(d_minus), float(lower), "o", color="#1b5e91", ms=5)
ax.plot(float(d_plus), float(c), "o", color="#b45c16", ms=5)
ax.annotate("Lower at 0.2175: 0.556251795", (float(d_minus), float(lower)),
            xytext=(0.225, 0.582), fontsize=10,
            arrowprops={"arrowstyle": "->", "color": "#666666", "linestyle": "--"})
ax.annotate("Upper at 0.32: 0.544182032 (rounded up)", (float(d_plus), float(c)),
            xytext=(0.222, 0.507), fontsize=9.5,
            arrowprops={"arrowstyle": "->", "color": "#666666", "linestyle": "--"})
ax.set(xlim=(float(left), float(right)), ylim=(0.36, 0.60),
       xlabel="Dependence budget d", ylabel="Sensitivity per radian")
ax.set_xticks([0.2175, 0.24, 0.28, 0.32])
ax.set_xticklabels(["0.2175", "0.24", "0.28", "0.32"])
ax.grid(axis="y", color="#e0e0e0", lw=.6)
ax.legend(loc="lower left", frameon=False, fontsize=10)
fig.savefig(Path(__file__).with_name("tradeoff.pdf"), metadata={
    "Title": "Certified dependence-sensitivity bounds", "Author": "Leonardo Miranda",
    "CreationDate": None, "ModDate": None})
plt.close(fig)

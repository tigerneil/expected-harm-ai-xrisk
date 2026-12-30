#!/usr/bin/env python3
"""Generate publication-quality figures and verified numerical summaries for:
'From Probability to Expectation: Replacing p(Doom) with Expected Harm in AI
Existential Risk Assessment'.

Outputs (in ../figures/):
  - fig1_severity_gradation.{png,svg}
  - fig2_temporal_risk_curves.{png,svg}
  - fig3_axiology_sensitivity.{png,svg}
  - model_summary.json
"""

from __future__ import annotations

import json
from pathlib import Path

import matplotlib as mpl
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
import numpy as np
from matplotlib.lines import Line2D
from scipy import integrate, stats

# ---------------------------------------------------------------------------
# Paths and global publication styling
# ---------------------------------------------------------------------------
SCRIPT_DIR = Path(__file__).resolve().parent
FIG_DIR = SCRIPT_DIR.parent / "figures"
FIG_DIR.mkdir(parents=True, exist_ok=True)

mpl.rcParams.update({
    "font.family": "serif",
    "font.serif": ["Liberation Serif", "Bitstream Charter", "DejaVu Serif"],
    "mathtext.fontset": "stix",
    "font.size": 9.5,
    "axes.titlesize": 10.5,
    "axes.titleweight": "bold",
    "axes.labelsize": 9.5,
    "xtick.labelsize": 8.5,
    "ytick.labelsize": 8.5,
    "legend.fontsize": 8.0,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.linewidth": 0.8,
    "axes.edgecolor": "#333333",
    "xtick.color": "#333333",
    "ytick.color": "#333333",
    "grid.color": "#D9DEE3",
    "grid.linewidth": 0.6,
    "grid.linestyle": "-",
    "figure.facecolor": "white",
    "axes.facecolor": "white",
    "savefig.facecolor": "white",
    "svg.fonttype": "none",
})

# Colorblind-safe muted academic palette (Okabe-Ito inspired)
C_BLUE = "#1F5A8A"
C_VERM = "#C04A24"
C_TEAL = "#1B7F6E"
C_AMBER = "#C6861E"
C_PURPLE = "#6A4C93"
C_SLATE = "#5C6773"
C_LIGHT_GRAY = "#EAECEF"


def save_fig(fig: plt.Figure, stem: str) -> None:
    png_path = FIG_DIR / f"{stem}.png"
    svg_path = FIG_DIR / f"{stem}.svg"
    fig.savefig(png_path, dpi=300, bbox_inches="tight", pad_inches=0.08)
    fig.savefig(svg_path, bbox_inches="tight", pad_inches=0.08)
    plt.close(fig)


# ---------------------------------------------------------------------------
# Figure 1: Identical p(doom), Divergent Expected Harm
# ---------------------------------------------------------------------------
def build_fig1() -> dict:
    s_star = 0.90
    s = np.linspace(0.0, 1.0, 10001)
    ds = s[1] - s[0]

    # Truncated components on [0, s_star) to enforce EXACT mass 0.95 below s_star
    # and EXACT mass 0.05 on [s_star, 1.0].
    def trunc_beta_pdf(x: np.ndarray, a: float, b: float, upper: float) -> np.ndarray:
        norm = stats.beta.cdf(upper, a, b)
        out = np.where(x < upper, stats.beta.pdf(x, a, b) / norm, 0.0)
        return out

    def tail_beta_pdf(x: np.ndarray, a: float, b: float, lower: float) -> np.ndarray:
        width = 1.0 - lower
        z = (x - lower) / width
        out = np.where((x >= lower) & (x <= 1.0), stats.beta.pdf(z, a, b) / width, 0.0)
        return out

    # Common catastrophic tail above s* = 0.90 (exact probability = 0.050000)
    p_tail = 0.05
    tail_pdf = tail_beta_pdf(s, a=2.5, b=1.2, lower=s_star)

    # Profile A: Bimodal tail-concentrated (low intermediate harm)
    w_a1, w_a2 = 0.87, 0.08
    assert abs(w_a1 + w_a2 + p_tail - 1.0) < 1e-12
    pdf_a = (
        w_a1 * trunc_beta_pdf(s, a=1.3, b=38.0, upper=s_star)
        + w_a2 * trunc_beta_pdf(s, a=3.0, b=7.0, upper=s_star)
        + p_tail * tail_pdf
    )

    # Profile B: Heavy intermediate shocks and permanent lock-in (same 5% tail)
    w_b1, w_b2, w_b3 = 0.42, 0.38, 0.15
    assert abs(w_b1 + w_b2 + w_b3 + p_tail - 1.0) < 1e-12
    pdf_b = (
        w_b1 * trunc_beta_pdf(s, a=1.3, b=32.0, upper=s_star)
        + w_b2 * trunc_beta_pdf(s, a=4.5, b=6.5, upper=s_star)
        + w_b3 * trunc_beta_pdf(s, a=11.0, b=4.5, upper=s_star)
        + p_tail * tail_pdf
    )

    # Normalize tiny floating-point edge effects separately on [0, s*) and [s*, 1]
    mask_lo = s < s_star
    mask_hi = s >= s_star

    # Trapezoidal masses on subintervals (avoid boundary double-count carefully)
    idx_star = int(round(s_star / ds))
    for pdf in (pdf_a, pdf_b):
        mass_lo = integrate.trapezoid(pdf[: idx_star + 1], s[: idx_star + 1])
        mass_hi = integrate.trapezoid(pdf[idx_star:], s[idx_star:])
        pdf[:idx_star] *= 0.95 / mass_lo
        pdf[idx_star:] *= 0.05 / mass_hi
        # Cleanly compute CDF without jump artifacts

    # Exact analytical CDFs for maximum precision
    def exact_cdf(weights, params_lo, a_hi=2.5, b_hi=1.2):
        cdf = np.zeros_like(s)
        for w, (a, b) in zip(weights, params_lo):
            denom = stats.beta.cdf(s_star, a, b)
            part = np.where(s < s_star, stats.beta.cdf(s, a, b) / denom, 1.0)
            cdf += w * part
        z = np.clip((s - s_star) / (1.0 - s_star), 0.0, 1.0)
        cdf += p_tail * stats.beta.cdf(z, a_hi, b_hi)
        return cdf

    cdf_a = exact_cdf([w_a1, w_a2], [(1.3, 38.0), (3.0, 7.0)])
    cdf_b = exact_cdf([w_b1, w_b2, w_b3], [(1.3, 32.0), (4.5, 6.5), (11.0, 4.5)])

    # Recompute exact PDFs directly from analytic forms (no rescaling kink)
    pdf_a_exact = (
        w_a1 * trunc_beta_pdf(s, 1.3, 38.0, s_star)
        + w_a2 * trunc_beta_pdf(s, 3.0, 7.0, s_star)
        + p_tail * tail_pdf
    )
    pdf_b_exact = (
        w_b1 * trunc_beta_pdf(s, 1.3, 32.0, s_star)
        + w_b2 * trunc_beta_pdf(s, 4.5, 6.5, s_star)
        + w_b3 * trunc_beta_pdf(s, 11.0, 4.5, s_star)
        + p_tail * tail_pdf
    )

    R_a = 1.0 - cdf_a
    R_b = 1.0 - cdf_b

    # Direct expectation via PDF vs tail-integral identity int_0^1 R(s) ds
    e_a_pdf = integrate.trapezoid(s * pdf_a_exact, s)
    e_b_pdf = integrate.trapezoid(s * pdf_b_exact, s)
    e_a_ccdf = integrate.trapezoid(R_a, s)
    e_b_ccdf = integrate.trapezoid(R_b, s)

    # Assertions required by plan
    assert abs(R_a[idx_star] - 0.05) < 1e-6, f"R_a(0.90)={R_a[idx_star]}"
    assert abs(R_b[idx_star] - 0.05) < 1e-6, f"R_b(0.90)={R_b[idx_star]}"
    # Compare analytic expectations from truncated beta moments as ground truth
    def trunc_beta_mean(a: float, b: float, upper: float) -> float:
        num = integrate.quad(lambda x: x * stats.beta.pdf(x, a, b), 0.0, upper)[0]
        den = stats.beta.cdf(upper, a, b)
        return num / den

    tail_mean = s_star + (1.0 - s_star) * (2.5 / (2.5 + 1.2))
    e_a_true = (
        w_a1 * trunc_beta_mean(1.3, 38.0, s_star)
        + w_a2 * trunc_beta_mean(3.0, 7.0, s_star)
        + p_tail * tail_mean
    )
    e_b_true = (
        w_b1 * trunc_beta_mean(1.3, 32.0, s_star)
        + w_b2 * trunc_beta_mean(4.5, 6.5, s_star)
        + w_b3 * trunc_beta_mean(11.0, 4.5, s_star)
        + p_tail * tail_mean
    )
    assert abs(e_a_true - e_a_ccdf) < 1e-4, f"{e_a_true} vs {e_a_ccdf}"
    assert abs(e_b_true - e_b_ccdf) < 1e-4, f"{e_b_true} vs {e_b_ccdf}"
    ratio = e_b_true / e_a_true

    # Component breakdown
    p_a_mid = float(cdf_a[idx_star] - cdf_a[int(round(0.20 / ds))])
    p_b_mid = float(cdf_b[idx_star] - cdf_b[int(round(0.20 / ds))])
    p_a_lock = float(cdf_a[idx_star] - cdf_a[int(round(0.50 / ds))])
    p_b_lock = float(cdf_b[idx_star] - cdf_b[int(round(0.50 / ds))])
    tail_contrib = p_tail * tail_mean

    # ---- Plot ----
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(9.6, 3.95), dpi=300)
    plt.subplots_adjust(wspace=0.25)

    # Panel (a): Probability density (capped visually for clarity at y=4.0 with inset note? No, better show full smooth scale or break; max of w_a1*Beta(1.3,38) is ~11! Let's check with log? No, let's plot binned probability mass OR cap density with clean annotation!)
    # Actually, 10-bin or 20-bin probability mass gives PERFECT visual readability with NO clipping of near-zero mass!
    # Wait: let's check both! A continuous PDF with a ylim of [0, 3.2] cuts the left spike at 0.02, whereas a 20-bin PMF bar/step curve shows exact probability per 0.05 interval cleanly, OR continuous PDF with inset/truncation note.
    # Let's plot exact probability mass per 0.05-wide severity bin on Panel (a) (with step/bar comparison) OR smooth density on y-axis [0, 12]? Wait—if y goes to 12, intermediate bumps (0.4-0.9) look tiny (~0.8). Better: plot 10 clean severity bins (width 0.10) as grouped bars, OR inset zoom on [0.20, 1.00]!
    # Grouped bars of width 0.10? Wait: near-zero bin [0, 0.1) is ~0.85 vs intermediate bins 0.05-0.12—still big, UNLESS we use a broken/sqrt y-axis OR Panel (a) = continuous PDF on [0, 1] with a clean zoomed inset over [0.20, 1.00]!
    # YES! Continuous PDF on [0, 1] WITH a clean dashed-box zoomed inset covering s in [0.20, 1.00] is classic Nature/Science/Econometrica quality!
    ax1.axvspan(s_star, 1.0, color="#F4DCD6", alpha=0.65, zorder=0)
    ax1.plot(s, pdf_a_exact, color=C_BLUE, lw=1.9, label="Profile A: Bimodal tail-concentrated")
    ax1.fill_between(s, 0, pdf_a_exact, color=C_BLUE, alpha=0.14)
    ax1.plot(s, pdf_b_exact, color=C_VERM, lw=1.9, ls="-", label="Profile B: Heavy intermediate & lock-in")
    ax1.fill_between(s, 0, pdf_b_exact, color=C_VERM, alpha=0.14)
    ax1.axvline(s_star, color="#8B1E10", lw=1.3, ls="--", zorder=4)

    ax1.set_xlim(0, 1.0)
    ax1.set_ylim(0, 13.8)
    ax1.set_xlabel(r"Normalized Harm Severity, $s \in [0, 1]$")
    ax1.set_ylabel(r"Probability Density, $p(s)$")
    ax1.set_title("(a) Severity Distributions (Stylized)", loc="left", pad=8)
    ax1.grid(axis="y", alpha=0.65)
    ax1.legend(loc="upper center", bbox_to_anchor=(0.50, 0.99), frameon=True,
               facecolor="white", edgecolor="#D0D5DC", framealpha=0.95)

    # Zoomed inset for intermediate & catastrophic region [0.20, 1.00]
    ins = ax1.inset_axes([0.33, 0.34, 0.63, 0.44])
    m_ins = s >= 0.18
    ins.axvspan(s_star, 1.0, color="#F4DCD6", alpha=0.70, zorder=0)
    ins.plot(s[m_ins], pdf_a_exact[m_ins], color=C_BLUE, lw=1.7)
    ins.fill_between(s[m_ins], 0, pdf_a_exact[m_ins], color=C_BLUE, alpha=0.14)
    ins.plot(s[m_ins], pdf_b_exact[m_ins], color=C_VERM, lw=1.7)
    ins.fill_between(s[m_ins], 0, pdf_b_exact[m_ins], color=C_VERM, alpha=0.14)
    ins.axvline(s_star, color="#8B1E10", lw=1.1, ls="--")
    ins.set_xlim(0.20, 1.0)
    ins.set_ylim(0, 1.15)
    ins.set_xticks([0.2, 0.4, 0.6, 0.8, 0.9, 1.0])
    ins.set_xticklabels(["0.2", "0.4", "0.6", "0.8", "0.9", "1.0"], fontsize=7.2)
    ins.set_yticks([0.0, 0.5, 1.0])
    ins.tick_params(axis="y", labelsize=7.2)
    ins.set_title("Zoom: Intermediate & Tail Harm ($s \\geq 0.20$)", fontsize=7.5, pad=3, color="#222222")
    ins.spines["top"].set_visible(True)
    ins.spines["right"].set_visible(True)
    for sp in ins.spines.values():
        sp.set_edgecolor("#7A8491")
        sp.set_linewidth(0.7)
    ins.annotate(
        "Both profiles:\n$p(\\mathrm{doom}) = 5.0\\%$",
        xy=(0.945, 0.60), xytext=(0.56, 0.85),
        fontsize=6.9, color="#7A180D", ha="center",
        bbox=dict(boxstyle="round,pad=0.22", fc="white", ec="#C88B83", lw=0.7),
        arrowprops=dict(arrowstyle="->", color="#7A180D", lw=0.8),
    )

    # Severity region subtle labels clearly below x-axis title of Panel (a)
    ax1.text(0.09, -0.23, "Benign", transform=ax1.transAxes, ha="center", va="top", fontsize=7.0, color=C_SLATE)
    ax1.text(0.34, -0.23, "Shocks / Decimation", transform=ax1.transAxes, ha="center", va="top", fontsize=7.0, color=C_SLATE)
    ax1.text(0.70, -0.23, "Severe / Lock-in", transform=ax1.transAxes, ha="center", va="top", fontsize=7.0, color=C_SLATE)
    ax1.text(0.95, -0.23, "Doom\n$s \\geq 0.9$", transform=ax1.transAxes, ha="center", va="top", fontsize=7.0, color="#7A180D")

    # Panel (b): Exceedance Risk Curves (CCDF) and tail-integral area
    ax2.fill_between(s, 0, R_b, color=C_VERM, alpha=0.14, label=rf"Area B = $E[\mathrm{{Harm}}]_B = {e_b_true:.3f}$")
    ax2.fill_between(s, 0, R_a, color=C_BLUE, alpha=0.20, label=rf"Area A = $E[\mathrm{{Harm}}]_A = {e_a_true:.3f}$")
    ax2.plot(s, R_b, color=C_VERM, lw=2.0)
    ax2.plot(s, R_a, color=C_BLUE, lw=2.0)
    ax2.axvline(s_star, color="#8B1E10", lw=1.2, ls="--")
    ax2.scatter([s_star], [0.05], color="#8B1E10", s=38, zorder=5, edgecolor="white", linewidth=0.8)

    ax2.annotate(
        "Intersection at $(0.90,\\, 0.05)$\nIdentical $p(\\mathrm{doom}) = 5.0\\%$",
        xy=(s_star, 0.05), xytext=(0.54, 0.72),
        fontsize=7.6, color="#7A180D",
        bbox=dict(boxstyle="round,pad=0.25", fc="white", ec="#C88B83", lw=0.8),
        arrowprops=dict(arrowstyle="->", color="#7A180D", lw=0.9, connectionstyle="arc3,rad=-0.12"),
    )
    ax2.text(
        0.04, 0.20,
        f"Ratio: $E[S_B] / E[S_A] = {ratio:.2f}\\times$\n"
        f"Area gap = ${e_b_true - e_a_true:.3f}$",
        fontsize=7.8, color="#1F2933",
        bbox=dict(boxstyle="round,pad=0.28", fc="#F7F8FA", ec="#C5CCD6", lw=0.75),
        transform=ax2.transAxes,
    )

    ax2.set_xlim(0, 1.0)
    ax2.set_ylim(0, 1.02)
    ax2.set_xlabel(r"Harm Severity Threshold, $s$")
    ax2.set_ylabel(r"Exceedance Probability, $R(s) = \Pr(S \geq s)$")
    ax2.set_title(r"(b) Exceedance Curves & Tail Integral $E[\mathrm{Harm}] = \int_0^1 R(s)\,ds$", loc="left", pad=8)
    ax2.grid(alpha=0.65)
    ax2.legend(loc="upper right", bbox_to_anchor=(0.99, 0.99), frameon=True,
               facecolor="white", edgecolor="#D0D5DC", framealpha=0.95)

    save_fig(fig, "fig1_severity_gradation")

    return {
        "s_star": s_star,
        "p_doom_A": float(R_a[idx_star]),
        "p_doom_B": float(R_b[idx_star]),
        "E_harm_A": round(float(e_a_true), 6),
        "E_harm_B": round(float(e_b_true), 6),
        "E_harm_A_ccdf": round(float(e_a_ccdf), 6),
        "E_harm_B_ccdf": round(float(e_b_ccdf), 6),
        "ratio_B_over_A": round(float(ratio), 4),
        "diff_B_minus_A": round(float(e_b_true - e_a_true), 6),
        "tail_mean_above_090": round(float(tail_mean), 6),
        "tail_contribution_each": round(float(tail_contrib), 6),
        "prob_A_020_to_090": round(p_a_mid, 6),
        "prob_B_020_to_090": round(p_b_mid, 6),
        "prob_A_050_to_090": round(p_a_lock, 6),
        "prob_B_050_to_090": round(p_b_lock, 6),
        "weights_A": {"w1_near_zero": w_a1, "w2_moderate": w_a2, "w_tail": p_tail},
        "weights_B": {"w1_near_zero": w_b1, "w2_decimation": w_b2, "w3_lockin": w_b3, "w_tail": p_tail},
    }


# ---------------------------------------------------------------------------
# Figure 2: Temporal Risk Curves & Intervention Timing
# ---------------------------------------------------------------------------
def build_fig2() -> dict:
    t0, t1 = 2025.0, 2100.0
    span = t1 - t0
    u = np.linspace(0.0, span, 7501)  # years since 2025
    years = t0 + u
    target_R = 0.10
    target_H = -np.log(1.0 - target_R)  # 0.1053605...

    # Trajectory 1: Front-loaded acute risk (Gamma shape peaking ~2037.25)
    k1, theta1 = 4.5, 3.5  # mode = (k-1)*theta = 12.25 -> 2037.25
    raw_h1 = stats.gamma.pdf(u, a=k1, scale=theta1)
    c1 = target_H / integrate.trapezoid(raw_h1, u)
    h1 = c1 * raw_h1

    # Trajectory 2: Back-loaded / gradual accumulation (Beta density on [0, 75], peaking ~2078)
    a2, b2 = 4.2, 2.2  # mode at 3.2/4.4 * 75 = 54.55 -> 2079.55
    x_norm = np.clip(u / span, 0.0, 1.0)
    raw_h2 = stats.beta.pdf(x_norm, a=a2, b=b2) / span
    c2 = target_H / integrate.trapezoid(raw_h2, u)
    h2 = c2 * raw_h2

    H1 = integrate.cumulative_trapezoid(h1, u, initial=0.0)
    H2 = integrate.cumulative_trapezoid(h2, u, initial=0.0)
    R1 = 1.0 - np.exp(-H1)
    R2 = 1.0 - np.exp(-H2)

    assert abs(R1[-1] - target_R) < 1e-6, f"R1(2100)={R1[-1]}"
    assert abs(R2[-1] - target_R) < 1e-6, f"R2(2100)={R2[-1]}"

    # Candidate interventions
    # Int I: Rapid Governance & Eval Safeguards (lag 2 yr [2027-2047], 30% hazard reduction)
    m_int1 = np.where((years >= 2027.0) & (years <= 2047.0), 0.70, 1.0)
    # Int II: Foundational Alignment & Global Treaty Regime (lag 15 yr [2040-2100], 45% hazard reduction)
    m_int2 = np.where(years >= 2040.0, 0.55, 1.0)

    def eval_intervention(h_base: np.ndarray, mult: np.ndarray) -> dict:
        h_new = h_base * mult
        H_base = integrate.cumulative_trapezoid(h_base, u, initial=0.0)
        H_new = integrate.cumulative_trapezoid(h_new, u, initial=0.0)
        R_base_end = 1.0 - np.exp(-H_base[-1])
        R_new_end = 1.0 - np.exp(-H_new[-1])
        # Also evaluate with 2%/yr social discount rate on hazard onset
        disc = np.exp(-0.02 * u)
        # Expected discounted harm = int_0^T e^{-r u} h(u) S(u) du (unit severity = 1)
        f_base = h_base * np.exp(-H_base)
        f_new = h_new * np.exp(-H_new)
        e_disc_base = integrate.trapezoid(disc * f_base, u)
        e_disc_new = integrate.trapezoid(disc * f_new, u)
        return {
            "R_end": float(R_new_end),
            "delta_R_pp": float((R_base_end - R_new_end) * 100.0),
            "rel_reduction_pct": float((R_base_end - R_new_end) / R_base_end * 100.0),
            "delta_E_disc_2pct_pp": float((e_disc_base - e_disc_new) * 100.0),
        }

    t1_i1 = eval_intervention(h1, m_int1)
    t1_i2 = eval_intervention(h1, m_int2)
    t2_i1 = eval_intervention(h2, m_int1)
    t2_i2 = eval_intervention(h2, m_int2)

    # Confirm preference reversal!
    assert t1_i1["delta_R_pp"] > t1_i2["delta_R_pp"], "Expected Int I > Int II on Traj 1"
    assert t2_i2["delta_R_pp"] > t2_i1["delta_R_pp"], "Expected Int II > Int I on Traj 2"

    # Milestones
    idx_2050 = int(round((2050.0 - t0) / (u[1] - u[0])))
    peak1_yr = float(years[np.argmax(h1)])
    peak2_yr = float(years[np.argmax(h2)])

    # ---- Plot (3 crisp unobstructed panels) ----
    fig, (ax1, ax2, ax3) = plt.subplots(
        1, 3, figsize=(11.5, 3.85), dpi=300,
        gridspec_kw={"width_ratios": [1.18, 1.22, 0.86]}
    )
    plt.subplots_adjust(wspace=0.29)

    # Panel (a): Cumulative exceedance risk curves
    ax1.plot(years, R1 * 100, color=C_VERM, lw=2.1, label="Traj. 1: Front-loaded acute")
    ax1.plot(years, R2 * 100, color=C_BLUE, lw=2.1, label="Traj. 2: Back-loaded / gradual")
    ax1.scatter([2100], [10.0], color="#222222", s=42, zorder=5, edgecolor="white", lw=0.8)
    ax1.axvline(2050, color=C_SLATE, lw=0.9, ls=":", alpha=0.85)
    ax1.scatter([2050, 2050], [R1[idx_2050] * 100, R2[idx_2050] * 100],
                color=[C_VERM, C_BLUE], s=30, zorder=5, edgecolor="white", lw=0.7)

    ax1.annotate(
        f"2050 gap:\n{R1[idx_2050]*100:.1f}% vs. {R2[idx_2050]*100:.1f}%",
        xy=(2050, R1[idx_2050] * 100), xytext=(2055.5, 5.7),
        fontsize=7.2, color="#222222",
        bbox=dict(boxstyle="round,pad=0.24", fc="white", ec="#C5CCD6", lw=0.75),
        arrowprops=dict(arrowstyle="->", color=C_VERM, lw=0.85),
    )
    ax1.annotate(
        "",
        xy=(2050.4, R2[idx_2050] * 100 + 0.14), xytext=(2061.5, 5.55),
        arrowprops=dict(arrowstyle="->", color=C_BLUE, lw=0.85),
    )
    ax1.annotate(
        "Same endpoint:\n$R(s^*, 2100) = 10.0\\%$",
        xy=(2099.5, 10.07), xytext=(2087.0, 12.15),
        fontsize=6.9, color="#1F2933", ha="center", va="top",
        bbox=dict(boxstyle="round,pad=0.20", fc="#F7F8FA", ec="#B8C0CC", lw=0.75),
        arrowprops=dict(arrowstyle="->", color="#333333", lw=0.8),
    )
    ax1.set_xlim(2025, 2104.0)
    ax1.set_ylim(0, 12.6)
    ax1.set_xlabel("Calendar Year, $t$")
    ax1.set_ylabel(r"Cumulative Exceedance Risk, $R(s^*, t)$ (%)")
    ax1.set_title("(a) Cumulative Risk Curves to 2100", loc="left", pad=8)
    ax1.grid(alpha=0.6)
    ax1.legend(loc="upper left", fontsize=6.8, handlelength=1.4, borderpad=0.35,
               frameon=True, facecolor="white", edgecolor="#D0D5DC")

    # Panel (b): Instantaneous hazard rates + intervention windows (completely unobstructed)
    ax2.axvspan(2027, 2047, color=C_TEAL, alpha=0.14)
    ax2.axvspan(2040, 2100, color=C_AMBER, alpha=0.12)
    ax2.plot(years, h1 * 1000, color=C_VERM, lw=2.05)
    ax2.plot(years, h2 * 1000, color=C_BLUE, lw=2.05)
    ax2.text(peak1_yr, float(np.max(h1) * 1000) + 0.25, f"Peak: {peak1_yr:.0f}",
             ha="center", va="bottom", fontsize=7.0, color=C_VERM, fontweight="bold")
    ax2.text(peak2_yr, float(np.max(h2) * 1000) + 0.25, f"Peak: {peak2_yr:.0f}",
             ha="center", va="bottom", fontsize=7.0, color=C_BLUE, fontweight="bold")

    ax2.set_xlim(2025, 2100)
    ax2.set_ylim(0, 8.6)
    ax2.set_xlabel("Calendar Year, $t$")
    ax2.set_ylabel(r"Hazard Rate, $h(t)$ (per 1,000 yr$^{-1}$)")
    ax2.set_title("(b) Hazard Profiles & Action Windows", loc="left", pad=8)
    ax2.grid(axis="y", alpha=0.6)

    leg_handles = [
        Line2D([0], [0], color=C_VERM, lw=2.0, label="Traj. 1 hazard $h_1(t)$"),
        Line2D([0], [0], color=C_BLUE, lw=2.0, label="Traj. 2 hazard $h_2(t)$"),
        mpatches.Patch(facecolor=C_TEAL, alpha=0.28, edgecolor=C_TEAL, lw=0.6, label="Int. I: 2027–2047 (−30% $h$)"),
        mpatches.Patch(facecolor=C_AMBER, alpha=0.28, edgecolor=C_AMBER, lw=0.6, label="Int. II: 2040–2100 (−45% $h$)"),
    ]
    ax2.legend(handles=leg_handles, loc="upper right", fontsize=6.9, frameon=True,
               facecolor="white", edgecolor="#D0D5DC", framealpha=0.95)

    # Panel (c): Preference reversal in ΔR(s*, 2100) (pp averted)
    x = np.array([0, 1])
    bw = 0.34
    vals_i1 = [t1_i1["delta_R_pp"], t2_i1["delta_R_pp"]]
    vals_i2 = [t1_i2["delta_R_pp"], t2_i2["delta_R_pp"]]
    b1 = ax3.bar(x - bw / 2, vals_i1, width=bw, color=C_TEAL, edgecolor="white", lw=0.6,
                 label="Int. I: Rapid gov.")
    b2 = ax3.bar(x + bw / 2, vals_i2, width=bw, color=C_AMBER, edgecolor="white", lw=0.6,
                 label="Int. II: Align./treaty")
    for rect in list(b1) + list(b2):
        h = rect.get_height()
        ax3.text(rect.get_x() + rect.get_width() / 2, h + 0.11, f"{h:.2f}",
                 ha="center", va="bottom", fontsize=7.6, fontweight="bold", color="#222222")
    ax3.set_xticks(x)
    ax3.set_xticklabels(["Traj. 1\n(acute peak 2037)", "Traj. 2\n(gradual peak 2080)"], fontsize=7.8)
    ax3.set_ylim(0, 5.5)
    ax3.set_ylabel(r"Risk Averted, $\Delta R(s^*, 2100)$ (pp)")
    ax3.set_title("(c) Preference Reversal", loc="left", pad=8)
    ax3.grid(axis="y", alpha=0.6)
    ax3.legend(loc="upper left", fontsize=7.2, frameon=True, facecolor="white", edgecolor="#D0D5DC")

    save_fig(fig, "fig2_temporal_risk_curves")

    return {
        "target_R_2100": target_R,
        "R1_2035": round(float(R1[int(round(10.0 / (u[1] - u[0])))]) * 100, 3),
        "R1_2050": round(float(R1[idx_2050]) * 100, 3),
        "R1_2100": round(float(R1[-1]) * 100, 3),
        "R2_2035": round(float(R2[int(round(10.0 / (u[1] - u[0])))]) * 100, 3),
        "R2_2050": round(float(R2[idx_2050]) * 100, 3),
        "R2_2100": round(float(R2[-1]) * 100, 3),
        "peak1_year": round(peak1_yr, 2),
        "peak2_year": round(peak2_yr, 2),
        "traj1_int1": {k: round(v, 4) for k, v in t1_i1.items()},
        "traj1_int2": {k: round(v, 4) for k, v in t1_i2.items()},
        "traj2_int1": {k: round(v, 4) for k, v in t2_i1.items()},
        "traj2_int2": {k: round(v, 4) for k, v in t2_i2.items()},
    }


# ---------------------------------------------------------------------------
# Figure 3: Empirical p(doom) Spread & Axiological Sensitivity of E[Harm]
# ---------------------------------------------------------------------------
def build_fig3() -> dict:
    # Worked 4-tier x 3-horizon discrete exceedance matrix (MATCHES Appendix A)
    horizons = [2035, 2055, 2100]
    tiers = [
        "Tier 1: Severe disruption\n(≥1% pop. equiv.)",
        "Tier 2: Decimation\n(≥10% pop. equiv.)",
        "Tier 3: Permanent lock-in\n/ disempowerment",
        "Tier 4: Human extinction\n(≥99% pop. loss)",
    ]
    # R[k, m] = Pr(Harm >= s_k by horizon t_m)
    R_mat = np.array([
        [0.180, 0.360, 0.500],
        [0.060, 0.150, 0.240],
        [0.020, 0.070, 0.140],
        [0.005, 0.025, 0.050],
    ])
    # Disjoint bin probabilities at T = 2100 (P_1..P_4, plus P_0 = 0.500)
    P_bin = np.array([
        R_mat[0, 2] - R_mat[1, 2],  # 0.260
        R_mat[1, 2] - R_mat[2, 2],  # 0.100
        R_mat[2, 2] - R_mat[3, 2],  # 0.090
        R_mat[3, 2],                # 0.050
    ])
    assert abs(P_bin.sum() - 0.500) < 1e-12

    # Three explicit, monotonically non-decreasing severity vectors S_1 <= S_2 <= S_3 <= S_4
    axiologies = {
        "Near-Term Direct\nWelfare (living\ncohort, B life-eq.)": {
            "unit": "B lives-eq.",
            "S": np.array([0.20, 1.50, 2.00, 8.20]),
        },
        "Bounded Intergen.\nWelfare (fraction\nof potential, φ)": {
            "unit": "φ ∈ [0,1]",
            "S": np.array([0.02, 0.15, 0.55, 1.00]),
        },
        "Totalist Longtermist\n(10¹⁶ life-eq.\nbenchmark)": {
            "unit": "lives-eq.",
            "S": np.array([2.0e8, 1.5e9, 3.0e15, 1.0e16]),
        },
    }

    axiology_results = {}
    for name, info in axiologies.items():
        S = info["S"]
        assert np.all(np.diff(S) >= 0), f"Non-monotonic S in {name}"
        contribs = P_bin * S
        total_direct = float(contribs.sum())
        # Verify Abel summation identity: sum P_k S_k == sum (S_k - S_{k-1}) R_k
        dS = np.diff(np.concatenate([[0.0], S]))
        total_abel = float((dS * R_mat[:, 2]).sum())
        assert abs(total_direct - total_abel) <= 1e-10 * max(1.0, total_direct)
        shares = contribs / total_direct * 100.0
        clean_key = name.replace("\n", " ")
        axiology_results[clean_key] = {
            "unit": info["unit"],
            "S_vector": [float(v) for v in S],
            "dS_vector": [float(v) for v in dS],
            "bin_probs_2100": [round(float(p), 4) for p in P_bin],
            "contributions": [float(c) for c in contribs],
            "total_E_harm": float(total_direct),
            "total_abel_check": float(total_abel),
            "shares_pct": [round(float(sh), 2) for sh in shares],
        }

    # ---- Plot ----
    fig, (ax1, ax2) = plt.subplots(
        1, 2, figsize=(10.1, 4.55), dpi=300,
        gridspec_kw={"width_ratios": [1.28, 1.0]}
    )
    plt.subplots_adjust(wspace=0.28)

    # Panel (a): Empirical p(doom) spread (log scale)
    # (label, point_or_mid, lo, hi, arrow_dir, category, note)
    cat_colors = {
        "Extinction by 2100 (structured forecast)": C_BLUE,
        "\"Extremely bad\" / extinction (survey)": C_TEAL,
        "Existential cat. / disemp. (~100 yr)": C_AMBER,
        "Broad / short-horizon / ambiguous": C_PURPLE,
    }
    records = [
        ("Roman Yampolskiy (2024)", 99.9, 99.9, 99.9, "right", "Existential cat. / disemp. (~100 yr)", ">99.9% (100 yr)"),
        ("Eliezer Yudkowsky (2023)", 95.0, 95.0, 95.0, "right", "Broad / short-horizon / ambiguous", ">95% (unbounded)"),
        ("Paul Christiano (2023)", 50.0, 50.0, 50.0, None, "Broad / short-horizon / ambiguous", "50% (10–20% takeover)"),
        ("Dario Amodei (2025)", None, 10.0, 25.0, None, "Broad / short-horizon / ambiguous", "10–25% (“really badly”)"),
        ("Yoshua Bengio (2023)", 20.0, 20.0, 20.0, None, "Broad / short-horizon / ambiguous", "~20% (catastrophic)"),
        ("Geoffrey Hinton (2024)", None, 10.0, 20.0, None, "Broad / short-horizon / ambiguous", "10–20% (~30 yr)"),
        ("Toby Ord (2020/2023)", 10.0, 10.0, 10.0, None, "Existential cat. / disemp. (~100 yr)", "10% (unaligned AI, 100 yr)"),
        ("AI Authors Survey (2025)", 5.0, 5.0, 9.0, "mean", "\"Extremely bad\" / extinction (survey)", "med. 5% / mean 9%"),
        ("XPT AI Experts (2023)", 3.0, 0.25, 12.0, None, "Extinction by 2100 (structured forecast)", "med. 3% (IQR 0.25–12%)"),
        ("XPT Superforecasters (2023)", 0.38, 0.012, 1.0, "iqr_left", "Extinction by 2100 (structured forecast)", "med. 0.38% (75th: 1%)"),
        ("Yann LeCun (2024)", 0.01, 0.01, 0.01, "left", "Broad / short-horizon / ambiguous", "<0.01% (vs. asteroid)"),
    ]

    y_pos = np.arange(len(records))[::-1]
    for y, (lbl, pt, lo, hi, flag, cat, note) in zip(y_pos, records):
        col = cat_colors[cat]
        if flag == "mean":
            # Grace et al.: median circle at 5%, mean diamond at 9%
            ax1.plot([lo, hi], [y, y], color=col, lw=1.4, ls="-", alpha=0.8)
            ax1.scatter([pt], [y], color=col, s=44, zorder=4, edgecolor="white", lw=0.7)
            ax1.scatter([hi], [y], color=col, marker="D", s=34, zorder=4, edgecolor="white", lw=0.7)
        elif flag == "iqr_left":
            ax1.plot([lo, hi], [y, y], color=col, lw=2.3, alpha=0.85)
            ax1.annotate("", xy=(0.0055, y), xytext=(lo, y),
                         arrowprops=dict(arrowstyle="->", color=col, lw=1.3))
            ax1.scatter([pt], [y], color=col, s=44, zorder=4, edgecolor="white", lw=0.7)
        elif flag == "left":
            ax1.annotate("", xy=(0.0042, y), xytext=(0.016, y),
                         arrowprops=dict(arrowstyle="->", color=col, lw=1.4))
            ax1.scatter([pt], [y], color=col, s=40, zorder=4, edgecolor="white", lw=0.7)
        elif flag == "right":
            ax1.scatter([pt], [y], color=col, s=40, zorder=4, edgecolor="white", lw=0.7)
            ax1.annotate("", xy=(148.0, y), xytext=(pt, y),
                         arrowprops=dict(arrowstyle="->", color=col, lw=1.2))
        elif pt is None:
            ax1.plot([lo, hi], [y, y], color=col, lw=4.0, solid_capstyle="round", alpha=0.85, zorder=3)
            ax1.scatter([lo, hi], [y, y], color=col, s=16, zorder=4)
        else:
            if lo < hi:
                ax1.plot([lo, hi], [y, y], color=col, lw=2.4, alpha=0.75, zorder=3)
            ax1.scatter([pt], [y], color=col, s=44, zorder=4, edgecolor="white", lw=0.7)

    # Extra Christiano thin range for takeover 10-20%
    y_chr = y_pos[2]
    ax1.plot([10.0, 20.0], [y_chr, y_chr], color=C_PURPLE, lw=1.4, ls=":", alpha=0.85)
    ax1.scatter([10.0, 20.0], [y_chr, y_chr], color=C_PURPLE, marker="|", s=45, lw=1.3, zorder=4)
    ax1.text(14.1, y_chr - 0.30, "takeover", ha="center", va="top", fontsize=6.4,
             color=C_PURPLE, style="italic")

    ax1.set_xscale("log")
    ax1.set_xlim(0.0038, 170)
    ax1.set_xticks([0.01, 0.1, 1, 10, 100])
    ax1.set_xticklabels(["0.01%", "0.1%", "1%", "10%", "100%"])
    ax1.set_yticks(y_pos)
    ax1.set_yticklabels([r[0] for r in records], fontsize=8.0)
    ax1.set_xlabel("Reported Probability (log scale; arrows denote bounds)")
    ax1.set_title("(a) Heterogeneity of Published $p(\\mathrm{doom})$ Estimates", loc="left", pad=8)
    ax1.grid(axis="x", which="major", alpha=0.65)
    ax1.grid(axis="x", which="minor", alpha=0.20, ls=":")

    leg_a = [
        Line2D([0], [0], marker="o", color=C_BLUE, lw=1.8, markersize=5.5, label="Extinction by 2100 (XPT)"),
        Line2D([0], [0], marker="o", color=C_TEAL, lw=1.5, markersize=5.5, label="Survey median (“extremely bad”)"),
        Line2D([0], [0], marker="D", color=C_TEAL, lw=0.0, markersize=4.8, label="Survey mean (Grace et al., 9%)"),
        Line2D([0], [0], marker="o", color=C_AMBER, lw=1.8, markersize=5.5, label="Extinction / disemp. (~100 yr)"),
        Line2D([0], [0], marker="o", color=C_PURPLE, lw=2.2, markersize=5.5, label="Broad / ambiguous / short horizon"),
    ]
    ax1.legend(handles=leg_a, loc="upper center", bbox_to_anchor=(0.48, -0.17), ncol=2,
               fontsize=6.9, frameon=True, facecolor="white", edgecolor="#D0D5DC")

    # Panel (b): Stacked % contribution to E[Harm] across three axiologies
    ax_labels = list(axiologies.keys())
    x_b = np.arange(len(ax_labels))
    tier_colors = ["#8AB1CF", "#3E8E85", "#D49A3A", "#8B2F23"]
    tier_short = [
        "Tier 1: Disruption ($P_1=26\\%$)",
        "Tier 2: Decimation ($P_2=10\\%$)",
        "Tier 3: Lock-in ($P_3=9\\%$)",
        "Tier 4: Extinction ($P_4=5\\%$)",
    ]
    bottom = np.zeros(len(ax_labels))
    keys = list(axiology_results.keys())
    for idx_t in range(4):
        vals = np.array([axiology_results[k]["shares_pct"][idx_t] for k in keys])
        ax2.bar(x_b, vals, width=0.58, bottom=bottom, color=tier_colors[idx_t],
                edgecolor="white", lw=0.8, label=tier_short[idx_t])
        for xi, v, b in zip(x_b, vals, bottom):
            if v >= 4.0:
                tc = "white" if idx_t in (1, 3) else "#1A1A1A"
                fs = 7.6 if v >= 6.0 else 6.3
                ax2.text(xi, b + v / 2.0, f"{v:.1f}%", ha="center", va="center",
                         fontsize=fs, fontweight="bold", color=tc)
        bottom += vals

    # Annotate total E[Harm] above each bar
    totals_lbl = [
        f"$E = {axiology_results[keys[0]]['total_E_harm']:.3f}$\nB life-eq.",
        f"$E = {axiology_results[keys[1]]['total_E_harm']:.4f}$\n(φ units)",
        f"$E = 7.70\\times 10^{{14}}$\nlives-eq.",
    ]
    for xi, lbl in zip(x_b, totals_lbl):
        ax2.text(xi, 102.2, lbl, ha="center", va="bottom", fontsize=6.9, color="#222222")

    ax2.set_xticks(x_b)
    ax2.set_xticklabels(ax_labels, fontsize=7.6)
    ax2.set_ylim(0, 118)
    ax2.set_yticks([0, 20, 40, 60, 80, 100])
    ax2.set_ylabel(r"Share of Total $E[\mathrm{Harm}]$ (%)")
    ax2.set_title("(b) Axiological Sensitivity (Fixed $P$, Appendix A)", loc="left", pad=8)
    ax2.grid(axis="y", alpha=0.55)
    ax2.legend(loc="upper center", bbox_to_anchor=(0.48, -0.20), ncol=2,
               fontsize=6.9, frameon=True, facecolor="white", edgecolor="#D0D5DC")

    save_fig(fig, "fig3_axiology_sensitivity")

    # Compute incremental period probabilities for Appendix A table
    R_inc = np.column_stack([
        R_mat[:, 0],
        R_mat[:, 1] - R_mat[:, 0],
        R_mat[:, 2] - R_mat[:, 1],
    ])
    return {
        "horizons": horizons,
        "R_matrix": R_mat.tolist(),
        "R_incremental_matrix": R_inc.tolist(),
        "disjoint_bins_2100": {
            "P0_below_s1": 0.500,
            "P1_disruption": round(float(P_bin[0]), 4),
            "P2_decimation": round(float(P_bin[1]), 4),
            "P3_lockin": round(float(P_bin[2]), 4),
            "P4_extinction": round(float(P_bin[3]), 4),
        },
        "axiologies": axiology_results,
    }


def main() -> None:
    s1 = build_fig1()
    s2 = build_fig2()
    s3 = build_fig3()

    summary = {"fig1": s1, "fig2": s2, "fig3_and_appendix_A": s3}
    out_json = FIG_DIR / "model_summary.json"
    out_json.write_text(json.dumps(summary, indent=2), encoding="utf-8")
    print(json.dumps(summary, indent=2))
    print(f"\nSaved figures and summary to {FIG_DIR}")


if __name__ == "__main__":
    main()

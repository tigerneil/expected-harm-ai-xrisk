#!/usr/bin/env python3
"""Generate publication-quality Simplified Chinese figures and numerical
verification for:
《从概率到期望：在人工智能生存风险评估中以期望损害替代 p(Doom)》

Mathematical models, parameters, and assertions match scripts/generate_figures.py
identically. Outputs (in ../figures/):
  - fig1_severity_gradation_zh.{png,svg}
  - fig2_temporal_risk_curves_zh.{png,svg}
  - fig3_axiology_sensitivity_zh.{png,svg}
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
# Paths and global publication styling (CJK-safe serif stack)
# ---------------------------------------------------------------------------
SCRIPT_DIR = Path(__file__).resolve().parent
FIG_DIR = SCRIPT_DIR.parent / "figures"
FIG_DIR.mkdir(parents=True, exist_ok=True)

mpl.rcParams.update({
    "font.family": "serif",
    "font.serif": ["Noto Serif CJK SC", "Liberation Serif", "DejaVu Serif"],
    "mathtext.fontset": "stix",
    "axes.unicode_minus": False,
    "font.size": 9.5,
    "axes.titlesize": 10.2,
    "axes.titleweight": "bold",
    "axes.labelsize": 9.3,
    "xtick.labelsize": 8.4,
    "ytick.labelsize": 8.4,
    "legend.fontsize": 7.8,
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


def save_fig(fig: plt.Figure, stem: str) -> None:
    png_path = FIG_DIR / f"{stem}.png"
    svg_path = FIG_DIR / f"{stem}.svg"
    fig.savefig(png_path, dpi=300, bbox_inches="tight", pad_inches=0.09)
    fig.savefig(svg_path, bbox_inches="tight", pad_inches=0.09)
    plt.close(fig)


# ---------------------------------------------------------------------------
# Figure 1 (ZH): Identical p(doom), Divergent Expected Harm
# ---------------------------------------------------------------------------
def build_fig1_zh() -> dict:
    s_star = 0.90
    s = np.linspace(0.0, 1.0, 10001)
    ds = s[1] - s[0]

    def trunc_beta_pdf(x: np.ndarray, a: float, b: float, upper: float) -> np.ndarray:
        norm = stats.beta.cdf(upper, a, b)
        return np.where(x < upper, stats.beta.pdf(x, a, b) / norm, 0.0)

    def tail_beta_pdf(x: np.ndarray, a: float, b: float, lower: float) -> np.ndarray:
        width = 1.0 - lower
        z = (x - lower) / width
        return np.where((x >= lower) & (x <= 1.0), stats.beta.pdf(z, a, b) / width, 0.0)

    p_tail = 0.05
    tail_pdf = tail_beta_pdf(s, a=2.5, b=1.2, lower=s_star)

    w_a1, w_a2 = 0.87, 0.08
    w_b1, w_b2, w_b3 = 0.42, 0.38, 0.15
    assert abs(w_a1 + w_a2 + p_tail - 1.0) < 1e-12
    assert abs(w_b1 + w_b2 + w_b3 + p_tail - 1.0) < 1e-12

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
    idx_star = int(round(s_star / ds))

    e_a_ccdf = integrate.trapezoid(R_a, s)
    e_b_ccdf = integrate.trapezoid(R_b, s)

    assert abs(R_a[idx_star] - 0.05) < 1e-6
    assert abs(R_b[idx_star] - 0.05) < 1e-6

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
    assert abs(e_a_true - e_a_ccdf) < 1e-4
    assert abs(e_b_true - e_b_ccdf) < 1e-4
    ratio = e_b_true / e_a_true

    # ---- Plot ----
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(9.8, 4.05), dpi=300)
    plt.subplots_adjust(wspace=0.27)

    # Panel (a)
    ax1.axvspan(s_star, 1.0, color="#F4DCD6", alpha=0.65, zorder=0)
    ax1.plot(s, pdf_a_exact, color=C_BLUE, lw=1.9, label="分布 A：双峰尾部集中型")
    ax1.fill_between(s, 0, pdf_a_exact, color=C_BLUE, alpha=0.14)
    ax1.plot(s, pdf_b_exact, color=C_VERM, lw=1.9, ls="-", label="分布 B：重中间冲击与锁定型")
    ax1.fill_between(s, 0, pdf_b_exact, color=C_VERM, alpha=0.14)
    ax1.axvline(s_star, color="#8B1E10", lw=1.3, ls="--", zorder=4)

    ax1.set_xlim(0, 1.0)
    ax1.set_ylim(0, 13.8)
    ax1.set_xlabel(r"归一化损害严重程度 $s \in [0, 1]$")
    ax1.set_ylabel(r"概率密度 $p(s)$")
    ax1.set_title("(a) 严重程度概率分布（风格化示例）", loc="left", pad=8)
    ax1.grid(axis="y", alpha=0.65)
    ax1.legend(loc="upper center", bbox_to_anchor=(0.51, 0.99), frameon=True,
               facecolor="white", edgecolor="#D0D5DC", framealpha=0.95)

    # Zoomed inset
    ins = ax1.inset_axes([0.33, 0.34, 0.63, 0.43])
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
    ins.set_xticklabels(["0.2", "0.4", "0.6", "0.8", "0.9", "1.0"], fontsize=7.1)
    ins.set_yticks([0.0, 0.5, 1.0])
    ins.tick_params(axis="y", labelsize=7.1)
    ins.set_title(r"局部放大：中间与尾部损害 ($s \geq 0.20$)", fontsize=7.3, pad=3, color="#222222")
    ins.spines["top"].set_visible(True)
    ins.spines["right"].set_visible(True)
    for sp in ins.spines.values():
        sp.set_edgecolor("#7A8491")
        sp.set_linewidth(0.7)
    ins.annotate(
        "两种分布均满足：\n$p(\\mathrm{doom}) = 5.0\\%$",
        xy=(0.945, 0.60), xytext=(0.55, 0.83),
        fontsize=6.8, color="#7A180D", ha="center",
        bbox=dict(boxstyle="round,pad=0.22", fc="white", ec="#C88B83", lw=0.7),
        arrowprops=dict(arrowstyle="->", color="#7A180D", lw=0.8),
    )

    ax1.text(0.09, -0.23, "良性", transform=ax1.transAxes, ha="center", va="top", fontsize=7.2, color=C_SLATE)
    ax1.text(0.35, -0.23, "冲击 / 人口锐减", transform=ax1.transAxes, ha="center", va="top", fontsize=7.2, color=C_SLATE)
    ax1.text(0.70, -0.23, "重度 / 锁定", transform=ax1.transAxes, ha="center", va="top", fontsize=7.2, color=C_SLATE)
    ax1.text(0.95, -0.23, "末日\n$s \\geq 0.9$", transform=ax1.transAxes, ha="center", va="top", fontsize=7.2, color="#7A180D")

    # Panel (b)
    ax2.fill_between(s, 0, R_b, color=C_VERM, alpha=0.14, label=rf"面积 B = $E[\mathrm{{Harm}}]_B = {e_b_true:.3f}$")
    ax2.fill_between(s, 0, R_a, color=C_BLUE, alpha=0.20, label=rf"面积 A = $E[\mathrm{{Harm}}]_A = {e_a_true:.3f}$")
    ax2.plot(s, R_b, color=C_VERM, lw=2.0)
    ax2.plot(s, R_a, color=C_BLUE, lw=2.0)
    ax2.axvline(s_star, color="#8B1E10", lw=1.2, ls="--")
    ax2.scatter([s_star], [0.05], color="#8B1E10", s=38, zorder=5, edgecolor="white", linewidth=0.8)

    ax2.annotate(
        "交点 $(0.90,\\, 0.05)$\n相同 $p(\\mathrm{doom}) = 5.0\\%$",
        xy=(s_star, 0.05), xytext=(0.51, 0.72),
        fontsize=7.6, color="#7A180D",
        bbox=dict(boxstyle="round,pad=0.26", fc="white", ec="#C88B83", lw=0.8),
        arrowprops=dict(arrowstyle="->", color="#7A180D", lw=0.9, connectionstyle="arc3,rad=-0.12"),
    )
    ax2.text(
        0.04, 0.19,
        f"比值：$E[S_B]/E[S_A] = {ratio:.2f}\\times$\n"
        f"面积差 $= {e_b_true - e_a_true:.3f}$",
        fontsize=7.8, color="#1F2933",
        bbox=dict(boxstyle="round,pad=0.28", fc="#F7F8FA", ec="#C5CCD6", lw=0.75),
        transform=ax2.transAxes,
    )

    ax2.set_xlim(0, 1.0)
    ax2.set_ylim(0, 1.02)
    ax2.set_xlabel(r"损害严重程度阈值 $s$")
    ax2.set_ylabel(r"超越概率 $R(s) = \Pr(S \geq s)$")
    ax2.set_title(r"(b) 超越风险曲线与尾积分 $E[\mathrm{Harm}] = \int_0^1 R(s)\,ds$", loc="left", pad=8)
    ax2.grid(alpha=0.65)
    ax2.legend(loc="upper right", bbox_to_anchor=(0.99, 0.99), frameon=True,
               facecolor="white", edgecolor="#D0D5DC", framealpha=0.95)

    save_fig(fig, "fig1_severity_gradation_zh")

    return {
        "E_harm_A": round(float(e_a_true), 6),
        "E_harm_B": round(float(e_b_true), 6),
        "ratio_B_over_A": round(float(ratio), 4),
    }


# ---------------------------------------------------------------------------
# Figure 2 (ZH): Temporal Risk Curves & Intervention Timing
# ---------------------------------------------------------------------------
def build_fig2_zh() -> dict:
    t0, t1 = 2025.0, 2100.0
    span = t1 - t0
    u = np.linspace(0.0, span, 7501)
    years = t0 + u
    target_R = 0.10
    target_H = -np.log(1.0 - target_R)

    k1, theta1 = 4.5, 3.5
    raw_h1 = stats.gamma.pdf(u, a=k1, scale=theta1)
    h1 = (target_H / integrate.trapezoid(raw_h1, u)) * raw_h1

    a2, b2 = 4.2, 2.2
    x_norm = np.clip(u / span, 0.0, 1.0)
    raw_h2 = stats.beta.pdf(x_norm, a=a2, b=b2) / span
    h2 = (target_H / integrate.trapezoid(raw_h2, u)) * raw_h2

    H1 = integrate.cumulative_trapezoid(h1, u, initial=0.0)
    H2 = integrate.cumulative_trapezoid(h2, u, initial=0.0)
    R1 = 1.0 - np.exp(-H1)
    R2 = 1.0 - np.exp(-H2)
    assert abs(R1[-1] - target_R) < 1e-6
    assert abs(R2[-1] - target_R) < 1e-6

    m_int1 = np.where((years >= 2027.0) & (years <= 2047.0), 0.70, 1.0)
    m_int2 = np.where(years >= 2040.0, 0.55, 1.0)

    def eval_intervention(h_base: np.ndarray, mult: np.ndarray) -> dict:
        h_new = h_base * mult
        H_base = integrate.cumulative_trapezoid(h_base, u, initial=0.0)
        H_new = integrate.cumulative_trapezoid(h_new, u, initial=0.0)
        R_base_end = 1.0 - np.exp(-H_base[-1])
        R_new_end = 1.0 - np.exp(-H_new[-1])
        return {
            "delta_R_pp": float((R_base_end - R_new_end) * 100.0),
        }

    t1_i1 = eval_intervention(h1, m_int1)
    t1_i2 = eval_intervention(h1, m_int2)
    t2_i1 = eval_intervention(h2, m_int1)
    t2_i2 = eval_intervention(h2, m_int2)
    assert t1_i1["delta_R_pp"] > t1_i2["delta_R_pp"]
    assert t2_i2["delta_R_pp"] > t2_i1["delta_R_pp"]

    idx_2050 = int(round((2050.0 - t0) / (u[1] - u[0])))
    peak1_yr = float(years[np.argmax(h1)])
    peak2_yr = float(years[np.argmax(h2)])

    # ---- Plot ----
    fig, (ax1, ax2, ax3) = plt.subplots(
        1, 3, figsize=(11.8, 3.95), dpi=300,
        gridspec_kw={"width_ratios": [1.18, 1.24, 0.88]}
    )
    plt.subplots_adjust(wspace=0.31)

    # Panel (a)
    ax1.plot(years, R1 * 100, color=C_VERM, lw=2.1, label="轨迹 1：前置急性风险")
    ax1.plot(years, R2 * 100, color=C_BLUE, lw=2.1, label="轨迹 2：后置渐进累积")
    ax1.scatter([2100], [10.0], color="#222222", s=42, zorder=5, edgecolor="white", lw=0.8)
    ax1.axvline(2050, color=C_SLATE, lw=0.9, ls=":", alpha=0.85)
    ax1.scatter([2050, 2050], [R1[idx_2050] * 100, R2[idx_2050] * 100],
                color=[C_VERM, C_BLUE], s=30, zorder=5, edgecolor="white", lw=0.7)

    ax1.annotate(
        f"2050 年差距：\n{R1[idx_2050]*100:.1f}% vs. {R2[idx_2050]*100:.1f}%",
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
        "相同终点：\n$R(s^*, 2100) = 10.0\\%$",
        xy=(2099.5, 10.07), xytext=(2086.5, 12.15),
        fontsize=6.9, color="#1F2933", ha="center", va="top",
        bbox=dict(boxstyle="round,pad=0.20", fc="#F7F8FA", ec="#B8C0CC", lw=0.75),
        arrowprops=dict(arrowstyle="->", color="#333333", lw=0.8),
    )
    ax1.set_xlim(2025, 2104.0)
    ax1.set_ylim(0, 12.6)
    ax1.set_xlabel("年份 $t$")
    ax1.set_ylabel(r"累计超越风险 $R(s^*, t)$ (%)")
    ax1.set_title("(a) 至 2100 年累计风险曲线", loc="left", pad=8)
    ax1.grid(alpha=0.6)
    ax1.legend(loc="upper left", fontsize=6.9, handlelength=1.4, borderpad=0.36,
               frameon=True, facecolor="white", edgecolor="#D0D5DC")

    # Panel (b)
    ax2.axvspan(2027, 2047, color=C_TEAL, alpha=0.14)
    ax2.axvspan(2040, 2100, color=C_AMBER, alpha=0.12)
    ax2.plot(years, h1 * 1000, color=C_VERM, lw=2.05)
    ax2.plot(years, h2 * 1000, color=C_BLUE, lw=2.05)
    ax2.text(peak1_yr, float(np.max(h1) * 1000) + 0.25, f"峰值：{peak1_yr:.0f}",
             ha="center", va="bottom", fontsize=7.0, color=C_VERM, fontweight="bold")
    ax2.text(peak2_yr, float(np.max(h2) * 1000) + 0.25, f"峰值：{peak2_yr:.0f}",
             ha="center", va="bottom", fontsize=7.0, color=C_BLUE, fontweight="bold")

    ax2.set_xlim(2025, 2100)
    ax2.set_ylim(0, 8.6)
    ax2.set_xlabel("年份 $t$")
    ax2.set_ylabel(r"瞬时风险率 $h(t)$（每千年）")
    ax2.set_title("(b) 风险率剖面与干预窗口", loc="left", pad=8)
    ax2.grid(axis="y", alpha=0.6)

    leg_handles = [
        Line2D([0], [0], color=C_VERM, lw=2.0, label="轨迹 1 风险率 $h_1(t)$"),
        Line2D([0], [0], color=C_BLUE, lw=2.0, label="轨迹 2 风险率 $h_2(t)$"),
        mpatches.Patch(facecolor=C_TEAL, alpha=0.28, edgecolor=C_TEAL, lw=0.6, label=r"干预 I：2027–2047 ($-30\%$ $h$)"),
        mpatches.Patch(facecolor=C_AMBER, alpha=0.28, edgecolor=C_AMBER, lw=0.6, label=r"干预 II：2040–2100 ($-45\%$ $h$)"),
    ]
    ax2.legend(handles=leg_handles, loc="upper right", fontsize=6.8, frameon=True,
               facecolor="white", edgecolor="#D0D5DC", framealpha=0.95)

    # Panel (c)
    x = np.array([0, 1])
    bw = 0.34
    vals_i1 = [t1_i1["delta_R_pp"], t2_i1["delta_R_pp"]]
    vals_i2 = [t1_i2["delta_R_pp"], t2_i2["delta_R_pp"]]
    b1 = ax3.bar(x - bw / 2, vals_i1, width=bw, color=C_TEAL, edgecolor="white", lw=0.6,
                 label="干预 I：快速治理")
    b2 = ax3.bar(x + bw / 2, vals_i2, width=bw, color=C_AMBER, edgecolor="white", lw=0.6,
                 label="干预 II：基础对齐/条约")
    for rect in list(b1) + list(b2):
        h = rect.get_height()
        ax3.text(rect.get_x() + rect.get_width() / 2, h + 0.11, f"{h:.2f}",
                 ha="center", va="bottom", fontsize=7.6, fontweight="bold", color="#222222")
    ax3.set_xticks(x)
    ax3.set_xticklabels(["轨迹 1\n(2037 急性峰值)", "轨迹 2\n(2080 渐进峰值)"], fontsize=7.8)
    ax3.set_ylim(0, 5.5)
    ax3.set_ylabel(r"规避风险 $\Delta R(s^*, 2100)$（百分点）")
    ax3.set_title("(c) 干预偏好逆转", loc="left", pad=8)
    ax3.grid(axis="y", alpha=0.6)
    ax3.legend(loc="upper left", fontsize=7.0, frameon=True, facecolor="white", edgecolor="#D0D5DC")

    save_fig(fig, "fig2_temporal_risk_curves_zh")

    return {
        "t1_i1_pp": round(t1_i1["delta_R_pp"], 4),
        "t1_i2_pp": round(t1_i2["delta_R_pp"], 4),
        "t2_i1_pp": round(t2_i1["delta_R_pp"], 4),
        "t2_i2_pp": round(t2_i2["delta_R_pp"], 4),
    }


# ---------------------------------------------------------------------------
# Figure 3 (ZH): Empirical p(doom) Spread & Axiological Sensitivity of E[Harm]
# ---------------------------------------------------------------------------
def build_fig3_zh() -> dict:
    R_mat = np.array([
        [0.180, 0.360, 0.500],
        [0.060, 0.150, 0.240],
        [0.020, 0.070, 0.140],
        [0.005, 0.025, 0.050],
    ])
    P_bin = np.array([
        R_mat[0, 2] - R_mat[1, 2],
        R_mat[1, 2] - R_mat[2, 2],
        R_mat[2, 2] - R_mat[3, 2],
        R_mat[3, 2],
    ])
    assert abs(P_bin.sum() - 0.500) < 1e-12

    axiologies = {
        "近期直接福利\n（当代人口，\n十亿生命当量）": {
            "S": np.array([0.20, 1.50, 2.00, 8.20]),
        },
        "有界代际福利\n（潜力损失\n比例 $\\phi$）": {
            "S": np.array([0.02, 0.15, 0.55, 1.00]),
        },
        "总量长期主义\n（$10^{16}$ 生命\n当量基准）": {
            "S": np.array([2.0e8, 1.5e9, 3.0e15, 1.0e16]),
        },
    }

    axiology_results = {}
    for name, info in axiologies.items():
        S = info["S"]
        assert np.all(np.diff(S) >= 0)
        contribs = P_bin * S
        total_direct = float(contribs.sum())
        dS = np.diff(np.concatenate([[0.0], S]))
        total_abel = float((dS * R_mat[:, 2]).sum())
        assert abs(total_direct - total_abel) <= 1e-10 * max(1.0, total_direct)
        shares = contribs / total_direct * 100.0
        axiology_results[name] = {
            "total_E_harm": total_direct,
            "shares_pct": [round(float(sh), 2) for sh in shares],
        }

    # ---- Plot ----
    fig, (ax1, ax2) = plt.subplots(
        1, 2, figsize=(10.5, 4.75), dpi=300,
        gridspec_kw={"width_ratios": [1.26, 1.02]}
    )
    plt.subplots_adjust(wspace=0.29)

    cat_colors = {
        "xpt": C_BLUE,
        "survey": C_TEAL,
        "century": C_AMBER,
        "broad": C_PURPLE,
    }
    records = [
        ("Roman Yampolskiy (2024)", 99.9, 99.9, 99.9, "right", "century"),
        ("Eliezer Yudkowsky (2023)", 95.0, 95.0, 95.0, "right", "broad"),
        ("Paul Christiano (2023)", 50.0, 50.0, 50.0, None, "broad"),
        ("Dario Amodei (2025)", None, 10.0, 25.0, None, "broad"),
        ("Yoshua Bengio (2023)", 20.0, 20.0, 20.0, None, "broad"),
        ("Geoffrey Hinton (2024)", None, 10.0, 20.0, None, "broad"),
        ("Toby Ord (2020/2023)", 10.0, 10.0, 10.0, None, "century"),
        ("AI 作者调查 (2025)", 5.0, 5.0, 9.0, "mean", "survey"),
        ("XPT AI 专家 (2023)", 3.0, 0.25, 12.0, None, "xpt"),
        ("XPT 超级预测者 (2023)", 0.38, 0.012, 1.0, "iqr_left", "xpt"),
        ("Yann LeCun (2024)", 0.01, 0.01, 0.01, "left", "broad"),
    ]

    y_pos = np.arange(len(records))[::-1]
    for y, (lbl, pt, lo, hi, flag, cat) in zip(y_pos, records):
        col = cat_colors[cat]
        if flag == "mean":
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

    y_chr = y_pos[2]
    ax1.plot([10.0, 20.0], [y_chr, y_chr], color=C_PURPLE, lw=1.4, ls=":", alpha=0.85)
    ax1.scatter([10.0, 20.0], [y_chr, y_chr], color=C_PURPLE, marker="|", s=45, lw=1.3, zorder=4)
    ax1.text(14.1, y_chr - 0.30, "接管风险", ha="center", va="top", fontsize=6.4, color=C_PURPLE)

    ax1.set_xscale("log")
    ax1.set_xlim(0.0038, 170)
    ax1.set_xticks([0.01, 0.1, 1, 10, 100])
    ax1.set_xticklabels(["0.01%", "0.1%", "1%", "10%", "100%"])
    ax1.set_yticks(y_pos)
    ax1.set_yticklabels([r[0] for r in records], fontsize=8.0)
    ax1.set_xlabel("报告概率（对数刻度；箭头表示上下界）")
    ax1.set_title("(a) 公开 $p(\\mathrm{doom})$ 估计的异质性", loc="left", pad=8)
    ax1.grid(axis="x", which="major", alpha=0.65)
    ax1.grid(axis="x", which="minor", alpha=0.20, ls=":")

    leg_a = [
        Line2D([0], [0], marker="o", color=C_BLUE, lw=1.8, markersize=5.5, label="2100 年前灭绝 (XPT)"),
        Line2D([0], [0], marker="o", color=C_TEAL, lw=1.5, markersize=5.5, label="调查中位数（“极坏”）"),
        Line2D([0], [0], marker="D", color=C_TEAL, lw=0.0, markersize=4.8, label="调查均值 (Grace 等, 9%)"),
        Line2D([0], [0], marker="o", color=C_AMBER, lw=1.8, markersize=5.5, label="灭绝/失权（约 100 年）"),
        Line2D([0], [0], marker="o", color=C_PURPLE, lw=2.2, markersize=5.5, label="宽泛/模糊/短期口径"),
    ]
    ax1.legend(handles=leg_a, loc="upper center", bbox_to_anchor=(0.48, -0.17), ncol=2,
               fontsize=6.9, frameon=True, facecolor="white", edgecolor="#D0D5DC")

    # Panel (b)
    ax_labels = list(axiologies.keys())
    x_b = np.arange(len(ax_labels))
    tier_colors = ["#8AB1CF", "#3E8E85", "#D49A3A", "#8B2F23"]
    tier_short = [
        r"等级 1：严重冲击 ($P_1=26\%$)",
        r"等级 2：人口锐减 ($P_2=10\%$)",
        r"等级 3：永久锁定 ($P_3=9\%$)",
        r"等级 4：人类灭绝 ($P_4=5\%$)",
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

    totals_lbl = [
        f"$E = {axiology_results[keys[0]]['total_E_harm']:.3f}$\n十亿生命当量",
        f"$E = {axiology_results[keys[1]]['total_E_harm']:.4f}$\n（$\\phi$ 单位）",
        "$E = 7.70\\times 10^{14}$\n生命当量",
    ]
    for xi, lbl in zip(x_b, totals_lbl):
        ax2.text(xi, 102.2, lbl, ha="center", va="bottom", fontsize=6.9, color="#222222")

    ax2.set_xticks(x_b)
    ax2.set_xticklabels(ax_labels, fontsize=7.6)
    ax2.set_ylim(0, 118)
    ax2.set_yticks([0, 20, 40, 60, 80, 100])
    ax2.set_ylabel(r"占总 $E[\mathrm{Harm}]$ 份额 (%)")
    ax2.set_title("(b) 价值论敏感性（固定 $P$，见附录 A）", loc="left", pad=8)
    ax2.grid(axis="y", alpha=0.55)
    ax2.legend(loc="upper center", bbox_to_anchor=(0.48, -0.22), ncol=2,
               fontsize=6.9, frameon=True, facecolor="white", edgecolor="#D0D5DC")

    save_fig(fig, "fig3_axiology_sensitivity_zh")

    return {
        "totals": [round(axiology_results[k]["total_E_harm"], 4) for k in keys],
        "shares": [axiology_results[k]["shares_pct"] for k in keys],
    }


def main() -> None:
    s1 = build_fig1_zh()
    s2 = build_fig2_zh()
    s3 = build_fig3_zh()

    # Cross-check against existing English figures/model_summary.json
    summary_path = FIG_DIR / "model_summary.json"
    if summary_path.exists():
        ref = json.loads(summary_path.read_text(encoding="utf-8"))
        assert abs(s1["E_harm_A"] - ref["fig1"]["E_harm_A"]) < 1e-6
        assert abs(s1["E_harm_B"] - ref["fig1"]["E_harm_B"]) < 1e-6
        assert abs(s2["t1_i1_pp"] - ref["fig2"]["traj1_int1"]["delta_R_pp"]) < 1e-4
        assert abs(s2["t1_i2_pp"] - ref["fig2"]["traj1_int2"]["delta_R_pp"]) < 1e-4
        assert abs(s2["t2_i1_pp"] - ref["fig2"]["traj2_int1"]["delta_R_pp"]) < 1e-4
        assert abs(s2["t2_i2_pp"] - ref["fig2"]["traj2_int2"]["delta_R_pp"]) < 1e-4
        print("CROSS-CHECK AGAINST model_summary.json: EXACT MATCH!")

    print(json.dumps({"fig1_zh": s1, "fig2_zh": s2, "fig3_zh": s3}, ensure_ascii=False, indent=2))
    print(f"Saved Chinese figures to {FIG_DIR}")


if __name__ == "__main__":
    main()

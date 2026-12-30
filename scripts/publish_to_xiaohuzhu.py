#!/usr/bin/env python3
"""
WordPress.com publisher for the bilingual Expected Harm AI Existential Risk report
on xiaohuzhu.xyz (Site ID: 155616057).

Usage:
  # Preview generated Gutenberg HTML locally without touching WordPress
  python3 scripts/publish_to_xiaohuzhu.py --output-html /tmp/wp_preview.html

  # Publish live (requires WP_APP_PASSWORD in environment; WP_USERNAME defaults to 'agibat')
  python3 scripts/publish_to_xiaohuzhu.py --publish

  # Save as private draft instead
  python3 scripts/publish_to_xiaohuzhu.py --draft
"""

from __future__ import annotations

import argparse
import html
import mimetypes
import os
import pathlib
import re
import sys
import xmlrpc.client

SITE_ID = 155616057
XMLRPC_URL = "https://xiaohuzhu.xyz/xmlrpc.php"
DEFAULT_USERNAME = "agibat"

REPO_URL = "https://github.com/tigerneil/expected-harm-ai-xrisk"
LEAN_URL = f"{REPO_URL}/tree/main/lean"
PDF_EN_URL = f"{REPO_URL}/blob/main/paper.pdf"
PDF_ZH_URL = f"{REPO_URL}/blob/main/paper_zh.pdf"

POST_TITLE = (
    "From Probability to Expectation: Replacing p(Doom) with Expected Harm "
    "in AI Existential Risk | 从概率到期望：以期望损害替代 p(Doom) 及 Lean 4 形式化验证"
)
POST_SLUG = "from-probability-to-expectation-expected-harm-ai-xrisk"
POST_EXCERPT = (
    "A bilingual research report and Lean 4 + Mathlib formalization (121 theorems, 29 lemmas, "
    "0 sorry) showing how scalar p(doom) hides a 20× blind spot (181/9), reverses policy "
    "rankings across hazard timing, breaks under fat tails (Weitzman's Dismal Theorem), "
    "and is replaced by expected harm E[Harm], the exceedance surface R(s, t), coherent CVaR, "
    "and an exact-rational CLI auditor. 中英文研究报告：揭示标量 p(doom) 的二十倍盲区与时间偏好逆转，"
    "给出完整 Lean 4 形式化证明及精确有理数审计工具。"
)
CATEGORIES = ["AGI", "AI Safety", "Alignment"]
TAGS = [
    "AI Safety",
    "Existential Risk",
    "p(doom)",
    "Expected Harm",
    "Lean 4",
    "Formal Verification",
    "Decision Theory",
    "CVaR",
    "Weitzman",
]

ROOT = pathlib.Path(__file__).resolve().parent.parent
FIG_DIR = ROOT / "figures"

FIGURES = [
    ("IMG_FIG1_EN", FIG_DIR / "fig1_severity_gradation.png", "expected-harm-2026-fig1-en.png"),
    ("IMG_FIG2_EN", FIG_DIR / "fig2_temporal_risk_curves.png", "expected-harm-2026-fig2-en.png"),
    ("IMG_FIG3_EN", FIG_DIR / "fig3_axiology_sensitivity.png", "expected-harm-2026-fig3-en.png"),
    ("IMG_FIG1_ZH", FIG_DIR / "fig1_severity_gradation_zh.png", "expected-harm-2026-fig1-zh.png"),
    ("IMG_FIG2_ZH", FIG_DIR / "fig2_temporal_risk_curves_zh.png", "expected-harm-2026-fig2-zh.png"),
    ("IMG_FIG3_ZH", FIG_DIR / "fig3_axiology_sensitivity_zh.png", "expected-harm-2026-fig3-zh.png"),
]

LEAN_SNIPPET_1 = """theorem prop1_twentyfold_blindspot :
    let q : ℝ := 5 / 100
    let sStar : ℝ := 90 / 100
    let lo := q * sStar
    let hi := (1 - q) * sStar + q
    lo = 45 / 1000 ∧ hi = 905 / 1000 ∧ hi / lo = 181 / 9 ∧ 20 < hi / lo := by
  norm_num"""

LEAN_SNIPPET_2 = """theorem fig1_continuous_beta_mixture_divergence :
    let μTail := rescaledBetaMeasure (9 / 10) 1 (5 / 2) (6 / 5)
    let μA :=
      ENNReal.ofReal (87 / 100) • rescaledBetaMeasure 0 (9 / 10) (13 / 10) 38 +
      ENNReal.ofReal (8 / 100) • rescaledBetaMeasure 0 (9 / 10) 3 7 +
      ENNReal.ofReal (5 / 100) • μTail
    let μB :=
      ENNReal.ofReal (42 / 100) • rescaledBetaMeasure 0 (9 / 10) (13 / 10) 32 +
      ENNReal.ofReal (38 / 100) • rescaledBetaMeasure 0 (9 / 10) (9 / 2) (13 / 2) +
      ENNReal.ofReal (15 / 100) • rescaledBetaMeasure 0 (9 / 10) 11 (9 / 2) +
      ENNReal.ofReal (5 / 100) • μTail
    IsProbabilityMeasure μA ∧ IsProbabilityMeasure μB ∧
    pDoom μA id (9 / 10) = 1 / 20 ∧
    pDoom μB id (9 / 10) = 1 / 20 ∧
    3 * expectedHarm μA id < expectedHarm μB id := by"""

LEAN_SNIPPET_3 = """theorem weitzman_bayesian_dismal {a b γ : ℝ} (ha : 0 < a) (hb : 0 < b) (hγ : 0 < γ) :
    IsProbabilityMeasure (lomaxMeasure a b) ∧
    (∫⁻ L, ENNReal.ofReal (Real.exp (γ * L)) ∂(lomaxMeasure a b) = ⊤) ∧
    ¬ Integrable (fun L => Real.exp (γ * L)) (lomaxMeasure a b) := by"""

ARCH_DIAGRAM_EN = """ExpectedHarm/Core.lean            (Discrete/Measure E[Harm], Baselines, CRRA, Bayes)
  ├── ThresholdPathology.lean     (Proposition 1 sharp bounds, 181/9 > 20 blind spot)
  ├── Generalization.lean         (Proposition 2 step recovery, longtermist limit)
  ├── RiskCurves.lean             (R(s, t), FOSD, tail integral, Abel, hazards)
  │     ├── DecisionTheory.lean   (Mixtures, equimarginal, Pareto, Martin-Pindyck)
  │     └── ParametricModels.lean (Beta/Gamma moments & modes, Fig. 1-2 proofs)
  └── TailRisk.lean               (Coherent CVaR_α, VaR counterexample, Weitzman)

ExpectedHarm/Protocol.lean        (Exact-Q 4×3 matrix, discrete CVaR, Appendix A)
  └── Main.lean                   (expected-harm-cli: JSON/CSV exact-rational auditor)

ExpectedHarm.lean                 (Umbrella library root re-exporting all 8 modules)"""

ARCH_DIAGRAM_ZH = """ExpectedHarm/Core.lean            (离散/测度 E[Harm]、基准平移、CRRA、贝叶斯条件化)
  ├── ThresholdPathology.lean     (命题 1 锐界、Dirac 构造、181/9 > 20 盲区)
  ├── Generalization.lean         (命题 2 阶跃还原、长期主义极限与中间灾难主导)
  ├── RiskCurves.lean             (R(s, t)、FOSD、尾积分、Abel 求和、风险率与逆转)
  │     ├── DecisionTheory.lean   (二阶混合、等边际分配、跨价值论支配、非可分性)
  │     └── ParametricModels.lean (Beta/Gamma 均值与众数、图 1–2 连续定理)
  └── TailRisk.lean               (一致性 CVaR_α、VaR 反例、Weitzman 忧郁定理)

ExpectedHarm/Protocol.lean        (精确有理数 4×3 矩阵校验、离散 CVaR、附录 A)
  └── Main.lean                   (expected-harm-cli：JSON/CSV 审计命令行工具)

ExpectedHarm.lean                 (伞形根模块，统一导出全部 8 个库模块)"""

CLI_OUTPUT = """Matrix monotonicity valid: true
Headline scalar p(doom) = R(s_4, 2100) = 1/20 (5.0%)
Disjoint 2100 bins: P0=1/2, P1=13/50, P2=1/10, P3=9/100, P4=1/20 (sum=1)

  Bounded Intergen. Welfare (phi):
    S = [1/50, 3/20, 11/20, 1]
    E[Harm] direct = 1197/10000 (0.1197)
    E[Harm] Abel   = 1197/10000 (EXACT MATCH)
    CVaR_0.90      = 31/40 (0.7750)
    CVaR_0.95      = 1
    Tier shares    = [T1: 4.34%, T2: 12.53%, T3: 41.35%, T4: 41.77%]

  Scalar p(doom): alpha=0, beta=1/100, gamma=0  ==>  beta > alpha = gamma
  Bounded Intergen. Welfare: alpha=3/400, beta=1/100, gamma=11/1000  ==>  gamma > beta > alpha

3. Proposition 1 Blind-Spot Bounds (q = 0.0500, s* = 0.90):
  Lower bound: 9/200 (0.045)
  Upper bound: 181/200 (0.905)
  Ratio hi/lo: 181/9 (20.11x)"""


def code_block(text: str) -> str:
    return (
        '<!-- wp:code -->\n'
        f'<pre class="wp-block-code"><code>{html.escape(text)}</code></pre>\n'
        '<!-- /wp:code -->\n'
    )


def img_block(placeholder: str, alt: str, caption: str) -> str:
    return (
        '<!-- wp:image {"sizeSlug":"large"} -->\n'
        f'<figure class="wp-block-image size-large">'
        f'<img src="{{{{{placeholder}}}}}" alt="{html.escape(alt)}" />'
        f'<figcaption class="wp-element-caption">{caption}</figcaption>'
        f'</figure>\n'
        '<!-- /wp:image -->\n'
    )


def p_block(inner_html: str) -> str:
    return (
        '<!-- wp:paragraph -->\n'
        f'<p class="wp-block-paragraph">{inner_html}</p>\n'
        '<!-- /wp:paragraph -->\n'
    )


def h_block(level: int, text: str, elem_id: str | None = None) -> str:
    id_attr = f' id="{elem_id}"' if elem_id else ""
    meta = f' {{"level":{level}}}' if level != 2 else ""
    return (
        f'<!-- wp:heading{meta} -->\n'
        f'<h{level} class="wp-block-heading"{id_attr}>{text}</h{level}>\n'
        f'<!-- /wp:heading -->\n'
    )


def sep_block(wide: bool = False) -> str:
    cls = "wp-block-separator has-alpha-channel-opacity" + (" is-style-wide" if wide else "")
    extra = ' {"className":"is-style-wide"}' if wide else ""
    return (
        f'<!-- wp:separator{extra} -->\n'
        f'<hr class="{cls}" />\n'
        f'<!-- /wp:separator -->\n'
    )


def quote_block(inner_html: str) -> str:
    return (
        '<!-- wp:quote -->\n'
        '<blockquote class="wp-block-quote is-layout-flow wp-block-quote-is-layout-flow">\n'
        f'<p class="wp-block-paragraph">{inner_html}</p>\n'
        '</blockquote>\n'
        '<!-- /wp:quote -->\n'
    )


def list_block(items: list[str], ordered: bool = False) -> str:
    tag = "ol" if ordered else "ul"
    meta = ' {"ordered":true}' if ordered else ""
    lis = "".join(f"<li>{item}</li>" for item in items)
    return (
        f'<!-- wp:list{meta} -->\n'
        f'<{tag} class="wp-block-list">{lis}</{tag}>\n'
        f'<!-- /wp:list -->\n'
    )


def table_block(headers: list[str], rows: list[list[str]]) -> str:
    thead = "".join(f"<th>{h}</th>" for h in headers)
    tbody = "".join(
        "<tr>" + "".join(f"<td>{cell}</td>" for cell in row) + "</tr>"
        for row in rows
    )
    return (
        '<!-- wp:table {"className":"alignwide is-style-stripes"} -->\n'
        '<figure class="wp-block-table alignwide is-style-stripes">'
        f"<table><thead><tr>{thead}</tr></thead><tbody>{tbody}</tbody></table>"
        "</figure>\n"
        '<!-- /wp:table -->\n'
    )


def build_post_html() -> str:
    parts: list[str] = []

    # Top metadata banner matching Post 1090 house style
    parts.append(
        quote_block(
            '<strong>Report ID:</strong> <code>TR-EH-2026-12</code> · '
            '<strong>Date:</strong> December 2026 · '
            '<strong>Verification:</strong> Lean 4 (<code>v4.37.1</code>) + Mathlib (121 theorems, 29 lemmas, 0 <code>sorry</code>)<br />'
            '<strong>Resources:</strong> '
            f'<a href="{REPO_URL}" target="_blank" rel="noreferrer noopener"><strong>GitHub Repository ↗</strong></a> · '
            f'<a href="{LEAN_URL}" target="_blank" rel="noreferrer noopener"><strong>Lean 4 Formalization ↗</strong></a> · '
            f'<a href="{PDF_EN_URL}" target="_blank" rel="noreferrer noopener">English PDF ↗</a> · '
            f'<a href="{PDF_ZH_URL}" target="_blank" rel="noreferrer noopener">中文版 PDF ↗</a><br />'
            '<strong>Quick Jump:</strong> '
            '<a href="#english-edition"><strong>English Edition ↓</strong></a> · '
            '<a href="#chinese-edition"><strong>中文完整版 ↓</strong></a> · '
            '<a href="#references"><strong>Primary References (19) ↓</strong></a>'
        )
    )
    parts.append(sep_block(wide=True))

    # =========================================================================
    # PART I · ENGLISH EDITION
    # =========================================================================
    parts.append(h_block(2, "Part I · English Edition", "english-edition"))
    parts.append(
        p_block(
            '<em>Contents: <a href="#en-tldr">TL;DR</a> · '
            '<a href="#en-1">1. Why p(doom) Spreads</a> · '
            '<a href="#en-2">2. Three Pathologies</a> · '
            '<a href="#en-3">3. Expected Harm &amp; R(s, t)</a> · '
            '<a href="#en-4">4. Axiology &amp; Fat Tails</a> · '
            '<a href="#en-5">5. Lean 4 Formalization</a> · '
            '<a href="#en-6">6. CLI Auditor &amp; Takeaways</a> · '
            '<a href="#references">References</a> · '
            '<a href="#chinese-edition">跳转中文版 ↓</a></em>'
        )
    )

    parts.append(h_block(3, "Executive TL;DR", "en-tldr"))
    parts.append(
        list_block(
            [
                "<strong>Scalar <em>p</em>(doom) hides four implicit degrees of freedom.</strong> Published estimates span from &lt;0.01% to &gt;99.9% largely because speakers silently vary outcome scope, causal pathway, conditioning on transformative AI (TAI), and time horizon.",
                "<strong>Proposition 1 (20× Blind Spot).</strong> Fixing <em>p</em>(doom) = <em>q</em> at cutoff <em>s</em>* leaves expected harm <em>E</em>[<em>S</em>] trapped only within [<em>q·s</em>*, (1 − <em>q</em>)<em>s</em>* + <em>q</em>]. At the survey median <em>q</em> = 0.05 and <em>s</em>* = 0.90, <em>E</em>[<em>S</em>] spans <strong>[0.045, 0.905]</strong>—an exact ratio of <strong>181/9 ≈ 20.11×</strong>.",
                "<strong>Timing flips policy rankings.</strong> Two trajectories calibrated to the exact same endpoint <em>R</em>(<em>s</em>*, 2100) = 10.0% reverse the preference between rapid governance (2027–2047, −30% hazard) and foundational alignment/treaties (2040–2100, −45% hazard): 2.35 vs. 2.06 pp on a front-loaded Gamma peak (2037), flipping to 0.08 vs. 4.34 pp on a back-loaded Beta peak (2080).",
                "<strong>Expected harm strictly generalizes <em>p</em>(doom) and pairs naturally with coherent CVaR.</strong> Moving to the bivariate exceedance surface <em>R</em>(<em>s</em>, <em>t</em>) unifies Casper risk curves with Kaplan–Garrick consequence curves, recovers both near-term and longtermist limits (Proposition 2), and avoids quantile subadditivity failure.",
                "<strong>Fully machine-verified.</strong> Every theorem, parametric model (Figures 1–2), coherent CVaR axiom, Weitzman Dismal Theorem proof (Pareto, Bayesian Gamma–Exponential / Lomax, and capped floor), and Appendix A rational ledger is verified in <strong>Lean 4 (<code>v4.37.1</code>) + Mathlib</strong>: <strong>3,689 lines, 121 theorems + 29 lemmas, zero <code>sorry</code>, zero custom axioms</strong>.",
            ],
            ordered=True,
        )
    )
    parts.append(sep_block())

    # Section 1 EN
    parts.append(h_block(2, "1. The Number Everyone Quotes and Nobody Defines", "en-1"))
    parts.append(
        p_block(
            "Every conference panel, legislative hearing, and podcast about frontier AI eventually arrives at the same ritual question: "
            "<em>“What’s your p(doom)?”</em> Born in online rationality circles around 2009 and catapulted into mainstream policy debates as frontier models accelerated, "
            "the shorthand creates the illusion that researchers, executives, and forecasters are measuring the same physical event. In reality, published figures span more than four orders of magnitude (Table 1)."
        )
    )
    parts.append(
        table_block(
            ["Source / Speaker", "Reported Figure", "Stated Outcome Definition &amp; Horizon"],
            [
                ["Yann LeCun (2024)", "&lt; 0.01%", "AI doom “less likely than an asteroid strike” (implicit horizon)"],
                ["XPT Superforecasters (2022)", "0.38% med.", "AI-caused human extinction by 2100 (75th pct.: 1%)"],
                ["XPT AI Experts (2022)", "3.0% med.", "AI-caused human extinction by 2100 (IQR: 0.25%–12%)"],
                ["AI Authors Survey (Grace et al., 2025)", "5% med. (9.0% mean)", "“Extremely bad” HLMI outcome (<em>N</em> = 2,778 researchers)"],
                ["Toby Ord (2020/2023)", "10%", "Existential catastrophe from unaligned AI this century"],
                ["Hinton / Bengio / Amodei (2023–2025)", "10%–25%", "Loss of control (~30 yr), catastrophic misuse/misalignment, or “really, really badly”"],
                ["Paul Christiano (2023)", "~50% (10%–20% takeover)", "Irreversible loss of future within ~10 yr of powerful AI"],
                ["Eliezer Yudkowsky (2023)", "&gt; 95%", "Human extinction from unaligned superintelligence"],
                ["Roman Yampolskiy (2024)", "&gt; 99.9%", "Catastrophic failure over the next 100 years"],
            ],
        )
    )
    parts.append(
        p_block(
            "Much of this apparent disagreement is <strong>metric contamination</strong>. Scalar <em>p</em>(doom) silently folds together <strong>four hidden degrees of freedom</strong> (Table 2), allowing two researchers with <em>identical</em> beliefs about the physical world to report numbers separated by an order of magnitude."
        )
    )
    parts.append(
        table_block(
            ["Hidden Dimension", "Common Variant A", "Common Variant B", "Effect on Reported Number"],
            [
                ["<strong>1. Outcome Scope</strong>", "Strict human extinction (≥99% mortality)", "Permanent disempowerment, lock-in, or “really badly”", "Broadening scope inflates probability (often 2×–5×) and conflates unlike harms."],
                ["<strong>2. Causal Pathway</strong>", "Autonomous misaligned power-seeking AI", "Any AI-accelerated catastrophe (bio/cyber misuse, war, drift)", "Multi-pathway totals exceed single-pathway odds and obscure targeted remedies."],
                ["<strong>3. Conditioning Event</strong>", "Unconditional (includes no AGI built)", "Conditional on building AGI/HLMI or TAI", "By Bayes’ rule: <em>P</em>(doom) = <em>P</em>(TAI) · <em>P</em>(doom | TAI)."],
                ["<strong>4. Horizon &amp; Policy</strong>", "10–30 yr window, endogenous regulation", "100+ yr / unbounded window, frozen policy", "Longer horizons accumulate hazard; regulatory expectations flip estimates."],
            ],
        )
    )
    parts.append(sep_block())

    # Section 2 EN
    parts.append(h_block(2, "2. Three Structural Pathologies of p(doom)", "en-2"))
    parts.append(h_block(3, "2.1 Binary Collapse and the Twentyfold Blind Spot"))
    parts.append(
        p_block(
            "A threshold metric <em>M</em><sub><em>s</em>*</sub>(<em>P</em>) = <em>P</em>(<em>S</em> ≥ <em>s</em>*) draws a single cliff edge <em>s</em>* across a continuum of futures—collapsing acute recoverable shocks, global decimation, permanent authoritarian lock-in, gradual disempowerment, and full extinction into one bit."
        )
    )
    parts.append(
        code_block(
            "Proposition 1 (Equivalence Pathology of Threshold Metrics):\n"
            "For any distribution P on normalized severity S ∈ [0, 1] with q = P(S ≥ s*),\n"
            "    q · s*  ≤  E_P[S]  ≤  (1 − q) · s* + q\n"
            "with strict inequality on the right whenever q < 1."
        )
    )
    parts.append(
        p_block(
            "At the AI researchers’ survey median <strong><em>q</em> = 0.05</strong> and cutoff <strong><em>s</em>* = 0.90</strong>, the lower bound is <strong>0.045</strong> (<code>9/200</code>) and the upper bound is <strong>0.905</strong> (<code>181/200</code>)—an exact blind-spot ratio of <strong><code>181/9</code> ≈ 20.11×</strong>. Even among smooth distributions sharing the exact same catastrophic tail above 0.90, Figure 1 shows Profile B (heavy intermediate decimation and lock-in) carrying <strong>3.22×</strong> the expected harm of Profile A (<em>E</em><sub><em>B</em></sub> = 0.326 vs. <em>E</em><sub><em>A</em></sub> = 0.101)."
        )
    )
    parts.append(
        img_block(
            "IMG_FIG1_EN",
            "Stylized severity distributions and exceedance risk curves showing identical p(doom) = 5.0% yet 3.22x divergence in expected harm",
            "<strong>Figure 1.</strong> Profile A (bimodal tail-concentrated) and Profile B (heavy intermediate shocks and lock-in) share the exact same catastrophic tail above <em>s</em>* = 0.90 and identical <em>p</em>(doom) = 5.0%, yet the area under their exceedance curves differs by <strong>3.22×</strong> (<em>E</em><sub><em>A</em></sub> = 0.101 vs. <em>E</em><sub><em>B</em></sub> = 0.326). Our Lean 4 library proves both Proposition 1’s exact bounds and a continuous affine-rescaled Beta-mixture analog where 3·<em>E</em>[Harm<sub><em>A</em></sub>] &lt; <em>E</em>[Harm<sub><em>B</em></sub>].",
        )
    )

    parts.append(h_block(3, "2.2 Temporal Silence and Policy Preference Reversal"))
    parts.append(
        p_block(
            "A cumulative probability by 2100 says nothing about <em>when</em> hazard arrives—yet policy tools have sharply different activation lags and durability. Incident reporting and compute evaluations deploy in 1–3 years; foundational alignment guarantees and enforceable treaties can take 10–20 years. Figure 2 calibrates two hazard curves to the exact same endpoint <strong><em>R</em>(<em>s</em>*, 2100) = 10.0%</strong>:"
        )
    )
    parts.append(
        list_block(
            [
                "<strong>Trajectory 1 (front-loaded acute risk):</strong> Gamma-shaped hazard peaking in <strong>2037.25</strong> (8.93% cumulative risk by 2050).",
                "<strong>Trajectory 2 (back-loaded gradual accumulation):</strong> Beta-shaped hazard peaking in <strong>2079.55</strong> (only 0.48% cumulative risk by 2050).",
                "<strong>Complete ranking reversal:</strong> Comparing Intervention I (rapid governance, 2027–2047, −30% hazard) vs. Intervention II (alignment &amp; treaty regime, 2040–2100, −45% hazard), Intervention I wins on Trajectory 1 (<strong>2.35 pp</strong> vs. <strong>2.06 pp</strong>), while Intervention II dominates on Trajectory 2 (<strong>4.34 pp</strong> vs. <strong>0.08 pp</strong>).",
            ]
        )
    )
    parts.append(
        img_block(
            "IMG_FIG2_EN",
            "Temporal risk curves, hazard profiles, and intervention preference reversal at identical endpoint R(s*, 2100) = 10%",
            "<strong>Figure 2.</strong> Identical century-end <em>p</em>(doom) = 10.0% masks dramatically different mid-century trajectories and flips the optimal policy portfolio between near-term governance and long-horizon alignment.",
        )
    )

    parts.append(h_block(3, "2.3 Quantile Incoherence (VaR vs. CVaR)"))
    parts.append(
        p_block(
            "Even replacing an arbitrary threshold with a quantile such as Value-at-Risk (VaR<sub><em>α</em></sub>) breaks <strong>subadditivity</strong>: splitting risk across distinct failure modes can make it appear smaller. In our Lean-verified 3-state counterexample—<em>P</em> = (92%, 4%, 4%), triggers <em>S</em><sub>1</sub> = (0, 1, 0) and <em>S</em><sub>2</sub> = (0, 0, 1), at <em>α</em> = 0.95—<strong>VaR<sub>0.95</sub>(<em>S</em><sub>1</sub>) = 0, VaR<sub>0.95</sub>(<em>S</em><sub>2</sub>) = 0, yet VaR<sub>0.95</sub>(<em>S</em><sub>1</sub> + <em>S</em><sub>2</sub>) = 1</strong> (0 + 0 &lt; 1). By contrast, coherent <strong>CVaR<sub>0.95</sub></strong> (Expected Shortfall) gives 4/5, 4/5, and 1 ≤ 4/5 + 4/5."
        )
    )
    parts.append(sep_block())

    # Section 3 EN
    parts.append(h_block(2, "3. Expected Harm &amp; the Bivariate Exceedance Surface R(s, t)", "en-3"))
    parts.append(
        p_block(
            "Rather than a bare probability, we formalize risk as a structured triple: an outcome space, a probability measure resolved across time and causal pathways, and an explicit severity function <em>S</em>(<em>ω</em>) = <em>V</em><sub>0</sub> − <em>V</em>(<em>ω</em>) relative to a transparent reference baseline <em>V</em><sub>0</sub>:"
        )
    )
    parts.append(
        code_block(
            "Discrete:          E[Harm] = ∑_i S_i · P_i\n"
            "Measure-theoretic: E[Harm] = ∫_Ω S(ω) dμ(ω) = ∫ x dF_S(x)\n"
            "Gross downside:    S⁺(ω) = max(0, V_0 − V(ω)),   guaranteeing  E[S] ≤ E[S⁺]"
        )
    )
    parts.append(
        p_block(
            "Separating <strong>gross downside harm</strong> <em>S</em><sup>+</sup> prevents uncertain utopian upside (“existential hope”) from cancelling catastrophic downside on paper. Moreover, shifting the baseline <em>V</em><sub>0</sub> ↦ <em>V</em><sub>0</sub> + Δ shifts <em>E</em>[Harm] additively by Δ, so constant baseline shifts cancel identically in every policy comparison Δ<em>E</em>[Harm] and net welfare calculation Δ<em>W</em> = (<em>E</em><sub>0</sub> − <em>E</em>) − <em>C</em> − Δ<em>B</em>."
        )
    )
    parts.append(
        p_block(
            "To unite Stephen Casper’s time-indexed threshold curves with classical Kaplan–Garrick consequence-exceedance curves from nuclear safety, we define the <strong>bivariate exceedance surface</strong> <em>R</em>(<em>s</em>, <em>t</em>) = Pr(max<sub><em>u</em>≤<em>t</em></sub> <em>H</em>(<em>u</em>) ≥ <em>s</em>). Slicing at fixed threshold <em>s</em>* yields Casper’s curve; slicing at fixed horizon <em>T</em> yields the Kaplan–Garrick curve. Expected harm emerges directly via the <strong>tail-integral identity</strong> and its exact discrete <strong>Abel summation</strong> analog:"
        )
    )
    parts.append(
        code_block(
            "Continuous:  E[Harm_T] = ∫_{s > 0} R(s, T) ds\n"
            "Discrete:    ∑_{k=1..K} S_k · (R_k − R_{k+1})  =  ∑_{k=1..K} (S_k − S_{k−1}) · R_k"
        )
    )
    parts.append(
        p_block(
            "<strong>Proposition 2 (Generalization &amp; Limiting Regimes).</strong> Under this surface, <em>E</em>[Harm] strictly generalizes <em>p</em>(doom): "
            "(1) inserting the implicit step-function axiology <em>S</em>(<em>s</em>) = <strong>1</strong><sub><em>s</em>≥<em>s</em>*</sub> recovers <em>p</em>(doom) exactly—exposing its zero weight below <em>s</em>* and flat weight 1 above it; "
            "(2) in a three-regime partition with ratio <em>ρ</em> = (<em>P</em><sub>int</sub><em>S</em><sub>int</sub>)/(<em>P</em><sub>ext</sub><em>S</em><sub>ext</sub>), total harm factors as <em>P</em><sub>ext</sub><em>S</em><sub>ext</sub>(1 + <em>ρ</em>), so whenever <em>S</em><sub>ext</sub>/<em>S</em><sub>int</sub> ≥ 10<sup>6</sup> and <em>P</em><sub>ext</sub>/<em>P</em><sub>int</sub> ≥ 10<sup>−2</sup>, we get <em>ρ</em> ≤ 10<sup>−4</sup> and extinction accounts for at least <strong>10000/10001 (&gt;99.99%)</strong> of expected harm; "
            "(3) whenever <em>ρ</em> ≥ 1, intermediate non-extinction harms account for at least <strong>half</strong> of total expected harm."
        )
    )
    parts.append(sep_block())

    # Section 4 EN
    parts.append(h_block(2, "4. Auditable Moral Disagreement &amp; Fat-Tail Economics", "en-4"))
    parts.append(
        p_block(
            "Expected harm does not remove subjectivity—it moves hidden value judgments into explicit, auditable parameters. In <strong>Appendix A</strong>, we fix one illustrative 4×3 cumulative exceedance matrix (headline <em>p</em>(doom) = <em>R</em>(<em>s</em><sub>4</sub>, 2100) = 5%; disjoint 2100 bins <em>P</em><sub>0</sub> = 50%, <em>P</em><sub>1</sub> = 26% disruption, <em>P</em><sub>2</sub> = 10% decimation, <em>P</em><sub>3</sub> = 9% permanent lock-in, <em>P</em><sub>4</sub> = 5% extinction) and test three equal-cost policies: <strong>α</strong> (−5 pp Tier 2 decimation), <strong>β</strong> (−1 pp Tier 4 extinction), and <strong>γ</strong> (−2 pp Tier 3 lock-in)."
        )
    )
    parts.append(
        img_block(
            "IMG_FIG3_EN",
            "Empirical spread of published p(doom) estimates and axiological sensitivity decomposition of expected harm",
            "<strong>Figure 3.</strong> (a) Published <em>p</em>(doom) estimates span four orders of magnitude across incompatible definitions and horizons. (b) Holding the exact same probability matrix fixed, switching axiologies shifts Tier 3 (lock-in) from 22.7% to 41.4% and Tier 4 (extinction) from 41.8% to 64.9% of total <em>E</em>[Harm].",
        )
    )
    parts.append(
        table_block(
            ["Metric / Axiology", "Severity Vector <code>S</code>", "Exact <code>E[Harm]</code>", "<code>CVaR_0.90</code>", "<code>CVaR_0.95</code>", "Equal-Cost Ranking (Δ<em>E</em>[Harm])"],
            [
                ["<strong>Scalar <em>p</em>(doom)</strong>", "<code>[0, 0, 0, 1]</code>", "<code>1/20</code> (0.05)", "—", "—", "<code>β (1/100) &gt; α (0) = γ (0)</code>"],
                ["<strong>Near-Term Direct</strong> (B lives-eq.)", "<code>[1/5, 3/2, 2, 41/5]</code>", "<code>99/125</code> (0.7920)", "<code>51/10</code> (5.10)", "<code>41/5</code> (8.20)", "<code>β (41/500) &gt; α (3/40) &gt; γ (1/25)</code>"],
                ["<strong>Bounded Intergen.</strong> (<em>φ</em>)", "<code>[1/50, 3/20, 11/20, 1]</code>", "<code>1197/10000</code> (0.1197)", "<code>31/40</code> (0.775)", "<code>1</code>", "<code>γ (11/1000) &gt; β (1/100) &gt; α (3/400)</code>"],
                ["<strong>Totalist Longtermist</strong> (lives-eq.)", "<code>[2e8, 1.5e9, 3e15, 1e16]</code>", "<code>770,000,202,000,000</code>", "<code>6.5×10<sup>15</sup></code>", "<code>10<sup>16</sup></code>", "<code>β (10<sup>14</sup>) &gt; γ (6×10<sup>13</sup>) &gt; α (7.5×10<sup>7</sup>)</code>"],
            ],
        )
    )
    parts.append(
        p_block(
            "Scalar <em>p</em>(doom) assigns <strong>zero</strong> credit to both bio/cyber resilience (α) and democratic anti-lock-in checks (γ). Under Bounded Intergenerational Welfare, anti-lock-in checks (γ) outrank extinction-only safeguards (β). Meanwhile, when a policy lowers exceedance risk at <em>every</em> tier without higher cost, our <strong>cross-axiological Pareto dominance</strong> theorem guarantees it wins under every monotone axiology simultaneously."
        )
    )
    parts.append(h_block(3, "Weitzman’s Dismal Theorem (2009) and Fat Tails"))
    parts.append(
        p_block(
            "What happens when loss distributions themselves have fat tails? Our <code>TailRisk.lean</code> module proves the full contrast: under thin-tailed Gaussian log-loss <em>L</em> ~ <em>N</em>(<em>μ</em>, <em>v</em>), expected exponential marginal utility and CRRA welfare loss are finite with closed-form expressions. Under <strong>Bayesian parameter uncertainty</strong>—putting a Gamma prior <em>λ</em> ~ Gamma(<em>a</em>, <em>b</em>) on an exponential hazard rate—marginalizing out <em>λ</em> yields the exact <strong>Lomax (Pareto Type II)</strong> survival tail (<em>b</em>/(<em>b</em> + <em>x</em>))<sup><em>a</em></sup>. For <em>any</em> power-law tail <em>μ</em>([<em>x</em>, ∞)) ≥ <em>c·x</em><sup>−<em>r</em></sup> (<em>c</em>, <em>r</em> &gt; 0), <strong>E[exp(<em>γL</em>)] = +∞</strong> for every <em>γ</em> &gt; 0, CRRA loss is non-integrable for every <em>η</em> &gt; 1, and even a consumption floor <em>ε</em> &gt; 0 gives a lower bound <em>c·ε</em><sup>−<em>η</em></sup>(−ln <em>ε</em>)<sup>−<em>r</em></sup> diverging to +∞ as <em>ε</em> → 0<sup>+</sup>. Practical governance therefore needs explicit bounded axiologies (or declared floors/VSL conventions) paired with coherent CVaR<sub><em>α</em></sub>."
        )
    )
    parts.append(sep_block())

    # Section 5 EN
    parts.append(h_block(2, "5. Machine-Verifying the Entire Framework in Lean 4 + Mathlib", "en-5"))
    parts.append(
        p_block(
            "To eliminate hidden regularity assumptions and floating-point drift, we formalized the complete framework in <strong>Lean 4 (<code>v4.37.1</code>) + Mathlib (<code>v4.37.1</code>)</strong>: "
            "<strong>3,689 lines</strong> across <strong>10 <code>.lean</code> files</strong>, comprising <strong>121 theorems + 29 supporting lemmas (150 verified statements)</strong>, "
            "with <strong>0 <code>sorry</code>, 0 <code>admit</code>, and 0 custom axioms</strong> (strictly <code>[propext, Classical.choice, Quot.sound]</code>)."
        )
    )
    parts.append(code_block(ARCH_DIAGRAM_EN))
    parts.append(
        table_block(
            ["Module", "Key Formalized Results", "Thms / Lemmas"],
            [
                ["<code>ExpectedHarm/Core.lean</code>", "Lebesgue–Stieltjes form, gross vs. net harm, baseline invariance, CRRA loss, Bayes conditioning", "11 / 15"],
                ["<code>ExpectedHarm/ThresholdPathology.lean</code>", "Proposition 1 sharp bounds, Dirac witnesses, <code>181/9 &gt; 20</code> blind spot", "10 / 0"],
                ["<code>ExpectedHarm/Generalization.lean</code>", "Step-axiology recovery, quantitative longtermist limit (<em>ρ</em> ≤ 10<sup>−4</sup>), intermediate dominance", "9 / 0"],
                ["<code>ExpectedHarm/RiskCurves.lean</code>", "Exceedance surface <em>R</em>(<em>s</em>, <em>t</em>), FOSD, tail integral, Abel summation, hazards, temporal reversal", "21 / 0"],
                ["<code>ExpectedHarm/DecisionTheory.lean</code>", "Pathway additivity, epistemic mixtures, equimarginal rule, Pareto dominance, Martin–Pindyck", "10 / 0"],
                ["<code>ExpectedHarm/ParametricModels.lean</code>", "Exact Beta/Gamma means &amp; global modes, continuous Fig. 1 divergence, Fig. 2 hazard reversal", "17 / 9"],
                ["<code>ExpectedHarm/TailRisk.lean</code>", "Rockafellar–Uryasev CVaR<sub><em>α</em></sub> axioms, VaR counterexample, Weitzman (Pareto, Lomax, floor)", "24 / 5"],
                ["<code>ExpectedHarm/Protocol.lean</code>", "Exact-ℚ 4×3 validator, direct = Abel proof, discrete CVaR<sub><em>α</em></sub>, Appendix A rankings", "19 / 0"],
            ],
        )
    )
    parts.append(p_block("<strong>Selected verbatim theorem signatures from the repository:</strong>"))
    parts.append(code_block(LEAN_SNIPPET_1))
    parts.append(code_block(LEAN_SNIPPET_2))
    parts.append(code_block(LEAN_SNIPPET_3))
    parts.append(sep_block())

    # Section 6 EN
    parts.append(h_block(2, "6. Exact-Rational CLI Auditor &amp; Practical Takeaways", "en-6"))
    parts.append(
        p_block(
            "Because <code>ExpectedHarm/Protocol.lean</code> avoids heavy measure-theoretic imports, the companion executable <code>expected-harm-cli</code> compiles into a fast exact-rational (<code>ℚ</code>) auditor supporting built-in Appendix A replay, JSON payloads (decimals, scientific notation, and <code>\"p/q\"</code> fractions), and CSV matrices:"
        )
    )
    parts.append(
        code_block(
            "git clone https://github.com/tigerneil/expected-harm-ai-xrisk.git\n"
            "cd expected-harm-ai-xrisk/lean\n"
            "lake build\n"
            "lake exe expected-harm-cli\n"
            "lake exe expected-harm-cli --json examples/appendix_a.json\n"
            "cat examples/appendix_a.csv | lake exe expected-harm-cli --csv"
        )
    )
    parts.append(code_block(CLI_OUTPUT))
    parts.append(
        p_block(
            "Invalid matrices (entries outside [0, 1], horizon or tier monotonicity violations, or non-monotone axiologies) fail loudly with exit code <code>1</code> and exact cell diagnostics on <code>stderr</code>."
        )
    )
    parts.append(
        list_block(
            [
                "<strong>For researchers &amp; forecasters:</strong> Replace bare percentages with at least a discrete exceedance matrix <em>R</em>(<em>s</em><sub><em>k</em></sub>, <em>t</em><sub><em>m</em></sub>) specifying tier definitions, horizons, pathways, and TAI conditioning.",
                "<strong>For survey designers:</strong> Elicit multi-threshold risk curves rather than a single “doom” question so Abel-verified <em>E</em>[Harm], CVaR<sub><em>α</em></sub>, and axiological sensitivity checks become standard.",
                "<strong>For policymakers &amp; funders:</strong> Prioritize net expected harm averted per benefit-adjusted dollar (Δ<em>W</em>), look for cross-axiological Pareto-dominant safeguards, and explicitly state any severity cap or consumption floor when reasoning about fat tails.",
            ],
            ordered=True,
        )
    )
    parts.append(sep_block(wide=True))

    # =========================================================================
    # PART II · 中文完整版
    # =========================================================================
    parts.append(h_block(2, "第二部分 · 中文完整版", "chinese-edition"))
    parts.append(
        p_block(
            '<em>目录：<a href="#zh-tldr">核心速览</a> · '
            '<a href="#zh-1">一、为何 p(doom) 离散四个数量级</a> · '
            '<a href="#zh-2">二、三重结构性病态</a> · '
            '<a href="#zh-3">三、期望损害与超越曲面 R(s, t)</a> · '
            '<a href="#zh-4">四、价值论与肥尾经济学</a> · '
            '<a href="#zh-5">五、Lean 4 形式化验证</a> · '
            '<a href="#zh-6">六、CLI 审计工具与建议</a> · '
            '<a href="#references">参考文献</a> · '
            '<a href="#english-edition">↑ 返回英文版</a></em>'
        )
    )

    parts.append(h_block(3, "核心速览（TL;DR）", "zh-tldr"))
    parts.append(
        list_block(
            [
                "<strong>标量 <em>p</em>(doom) 隐藏了四项自由度。</strong>公开估计值横跨不足 0.01% 至超过 99.9%，很大程度上源自发言者在结果范围、因果路径、是否以变革性 AI（TAI）为条件以及时间跨度上的隐含口径差异。",
                "<strong>命题 1（二十倍盲区）。</strong>固定阈值 <em>s</em>* 处的 <em>p</em>(doom) = <em>q</em> 时，期望损害 <em>E</em>[<em>S</em>] 仅被约束于 [<em>q·s</em>*, (1 − <em>q</em>)<em>s</em>* + <em>q</em>]。在调查中位数 <em>q</em> = 0.05、<em>s</em>* = 0.90 下，<em>E</em>[<em>S</em>] 横跨 <strong>[0.045, 0.905]</strong>，精确跨度比达 <strong>181/9 ≈ 20.11×</strong>。",
                "<strong>发生时点会彻底翻转政策排序。</strong>两条精准校准至相同终点 <em>R</em>(<em>s</em>*, 2100) = 10.0% 的风险剖面，会使快速治理（2027–2047，−30%）与基础对齐/条约（2040–2100，−45%）的优劣完全逆转：前置 Gamma 峰（2037）下为 2.35 vs. 2.06 pp，后置 Beta 峰（2080）下变为 0.08 vs. 4.34 pp。",
                "<strong>期望损害严格推广 <em>p</em>(doom)，并与一致性 CVaR 天然兼容。</strong>二元超越曲面 <em>R</em>(<em>s</em>, <em>t</em>) 统一了 Casper 时间风险曲线与 Kaplan–Garrick 后果超越曲线，将近期福利与长期主义尾部极限统一为特例（命题 2），并规避分位数次可加性失效。",
                "<strong>完整机器验证。</strong>全部核心定理、连续参数模型（图 1–2）、CVaR 一致性公理、Weitzman 忧郁定理（Pareto、贝叶斯 Gamma–Exponential / Lomax 及消费下界）与附录 A 精确有理数核算均已在 <strong>Lean 4（<code>v4.37.1</code>）+ Mathlib</strong> 中验证通过：<strong>3,689 行、121 条定理 + 29 条引理、零 <code>sorry</code>、零自定义公理</strong>。",
            ],
            ordered=True,
        )
    )
    parts.append(sep_block())

    # Section 1 ZH
    parts.append(h_block(2, "一、人人都在引用、却无人统一的那个数字", "zh-1"))
    parts.append(
        p_block(
            "几乎每一场关于前沿 AI 的论坛、听证会或播客访谈，最终都会绕回同一个仪式性问题：<em>“你的 p(doom)（末日概率）是多少？”</em>"
            "这个约于 2009 年起源于在线理性主义社群的简称，在前沿模型加速后进入主流视野，却制造出一种错觉——仿佛各方都在测量同一个物理事件。事实上，已发表数字横跨超过四个数量级（表 1）。"
        )
    )
    parts.append(
        table_block(
            ["来源 / 发言者", "报告数值", "实际陈述的口径与时间跨度"],
            [
                ["Yann LeCun (2024)", "&lt; 0.01%", "AI 末日“比小行星撞击概率更低”（未限定时间）"],
                ["XPT 超级预测者 (2022)", "中位数 0.38%", "2100 年前由 AI 导致的人类灭绝（P75：1%）"],
                ["XPT AI 专家 (2022)", "中位数 3.0%", "2100 年前由 AI 导致的人类灭绝（IQR：0.25%–12%）"],
                ["AI 作者调查 (Grace et al., 2025)", "中位数 5%（均值 9.0%）", "HLMI 带来“极坏”长期后果（<em>N</em> = 2,778 名研究者）"],
                ["Toby Ord (2020/2023)", "10%", "本世纪内未对齐 AI 引发生存性灾难"],
                ["Hinton / Bengio / Amodei (2023–2025)", "10%–25%", "约 30 年失控、综合灾难风险，或“事态极其糟糕”"],
                ["Paul Christiano (2023)", "约 50%（接管 10%–20%）", "强 AI 出现后约 10 年内未来潜力不可逆丧失"],
                ["Eliezer Yudkowsky (2023)", "&gt; 95%", "未对齐超级智能导致人类灭绝"],
                ["Roman Yampolskiy (2024)", "&gt; 99.9%", "未来 100 年内发生灾难性失效"],
            ],
        )
    )
    parts.append(
        p_block(
            "这其中相当大部分的“分歧”其实源于<strong>指标污染</strong>。标量 <em>p</em>(doom) 悄然折叠了<strong>四项隐含自由度</strong>（表 2），使得两位对物理世界持有<em>完全相同</em>信念的研究者，也可能给出相差一个数量级的数字。"
        )
    )
    parts.append(
        table_block(
            ["隐含维度", "常见变体 A", "常见变体 B", "对报告数值的影响"],
            [
                ["<strong>1. 结果范围</strong>", "严格人类灭绝（死亡率 ≥99%）", "永久失权、价值锁定或“事态极其糟糕”", "扩大范围推高概率（常达 2×–5×），混杂异质损失。"],
                ["<strong>2. 因果路径</strong>", "自主未对齐追权型 AI", "任何 AI 加速灾难（生物/网络滥用、战争、漂移）", "多路径加总高于单一路径，掩盖针对性干预。"],
                ["<strong>3. 条件化事件</strong>", "非条件概率（含未建成 AGI）", "以实现 AGI/HLMI 或 TAI 为条件", "由贝叶斯法则：<em>P</em>(doom) = <em>P</em>(TAI) · <em>P</em>(doom | TAI)。"],
                ["<strong>4. 跨度与政策</strong>", "10–30 年窗口，含内生监管", "百年 / 无界跨度，冻结当前政策", "长跨度累积风险率；监管预期内生翻转估计值。"],
            ],
        )
    )
    parts.append(sep_block())

    # Section 2 ZH
    parts.append(h_block(2, "二、p(doom) 的三重结构性病态", "zh-2"))
    parts.append(h_block(3, "2.1 二元坍缩与二十倍盲区"))
    parts.append(
        p_block(
            "阈值指标 <em>M</em><sub><em>s</em>*</sub>(<em>P</em>) = <em>P</em>(<em>S</em> ≥ <em>s</em>*) 在连续的不利未来光谱上强行切下一条悬崖线，把可恢复冲击、人口锐减、永久极权锁定、渐进失权与人类彻底灭绝压缩成一个二元比特。"
        )
    )
    parts.append(
        code_block(
            "命题 1（阈值指标的等价性病态）：\n"
            "对归一化损害 S ∈ [0, 1] 上满足 q = P(S ≥ s*) 的任意概率分布 P，\n"
            "    q · s*  ≤  E_P[S]  ≤  (1 − q) · s* + q\n"
            "（当 q < 1 时，右端为严格不等式。）"
        )
    )
    parts.append(
        p_block(
            "在调查中位数 <strong><em>q</em> = 0.05</strong> 与高灾难阈值 <strong><em>s</em>* = 0.90</strong> 处，下界为 <strong>0.045</strong>（<code>9/200</code>），上界为 <strong>0.905</strong>（<code>181/200</code>），跨度比精确等于 <strong><code>181/9</code> ≈ 20.11×</strong>。即便在 0.90 以上共享完全相同灾难尾部的平滑分布中（图 1），分布 B（重度中间冲击与锁定）的期望损害仍是分布 A 的 <strong>3.22 倍</strong>（<em>E</em><sub><em>B</em></sub> = 0.326 对 <em>E</em><sub><em>A</em></sub> = 0.101）。"
        )
    )
    parts.append(
        img_block(
            "IMG_FIG1_ZH",
            "风格化严重程度分布与超越风险曲线：p(doom) 同为 5.0%，期望损害相差 3.22 倍",
            "<strong>图 1.</strong> 分布 A（双峰尾部集中）与分布 B（重度中间冲击与锁定）在 <em>s</em>* = 0.90 以上拥有完全相同的尾部与 <em>p</em>(doom) = 5.0%，但超越曲线下面积相差 <strong>3.22 倍</strong>（<em>E</em><sub><em>A</em></sub> = 0.101 对 <em>E</em><sub><em>B</em></sub> = 0.326）。我们的 Lean 4 库同时证明了命题 1 精确锐界以及满足 3·<em>E</em>[Harm<sub><em>A</em></sub>] &lt; <em>E</em>[Harm<sub><em>B</em></sub>] 的连续仿射缩放 Beta 混合模型。",
        )
    )

    parts.append(h_block(3, "2.2 时间沉默与政策偏好逆转"))
    parts.append(
        p_block(
            "2100 年前的累计概率对风险<strong>何时</strong>到来只字未提，而不同治理手段的部署滞后期差异巨大：事件报告与算力评估 1–3 年可上线，基础对齐与国际条约往往需 10–20 年。图 2 将两条风险剖面校准至完全相同的终点 <strong><em>R</em>(<em>s</em>*, 2100) = 10.0%</strong>："
        )
    )
    parts.append(
        list_block(
            [
                "<strong>轨迹 1（前置急性风险）：</strong>Gamma 风险率在 <strong>2037.25 年</strong>达峰（2050 年累计风险已达 8.93%）。",
                "<strong>轨迹 2（后置渐进累积）：</strong>Beta 风险率在 <strong>2079.55 年</strong>达峰（2050 年累计风险仅 0.48%）。",
                "<strong>偏好完全逆转：</strong>比较干预 I（快速治理，2027–2047，−30% 风险率）与干预 II（基础对齐与全球条约，2040–2100，−45% 风险率）：轨迹 1 下干预 I 胜出（<strong>2.35 pp</strong> vs. <strong>2.06 pp</strong>）；轨迹 2 下干预 II 反超（<strong>4.34 pp</strong> vs. <strong>0.08 pp</strong>）。",
            ]
        )
    )
    parts.append(
        img_block(
            "IMG_FIG2_ZH",
            "相同世纪末终点 R(s*, 2100) = 10% 下的时间风险曲线、风险率剖面与干预偏好逆转",
            "<strong>图 2.</strong> 相同的世纪末 <em>p</em>(doom) = 10.0% 掩盖了迥异的中期风险轨迹，并导致最优干预组合彻底翻转。",
        )
    )

    parts.append(h_block(3, "2.3 分位数的次可加性失效（VaR 与 CVaR）"))
    parts.append(
        p_block(
            "即便退一步采用风险价值（VaR<sub><em>α</em></sub>）等分位数指标，也会违背<strong>次可加性</strong>。在 Lean 4 验证的三状态反例中——概率 <em>P</em> = (92%, 4%, 4%)，触发器 <em>S</em><sub>1</sub> = (0, 1, 0)、<em>S</em><sub>2</sub> = (0, 0, 1)，置信度 <em>α</em> = 0.95——<strong>VaR<sub>0.95</sub>(<em>S</em><sub>1</sub>) = 0、VaR<sub>0.95</sub>(<em>S</em><sub>2</sub>) = 0，但之和 VaR<sub>0.95</sub>(<em>S</em><sub>1</sub> + <em>S</em><sub>2</sub>) = 1</strong>（0 + 0 &lt; 1）；而一致性 <strong>CVaR<sub>0.95</sub></strong> 分别给出 4/5、4/5 与 1 ≤ 4/5 + 4/5。"
        )
    )
    parts.append(sep_block())

    # Section 3 ZH
    parts.append(h_block(2, "三、期望损害与二元超越曲面 R(s, t)", "zh-3"))
    parts.append(
        p_block(
            "我们将评估对象升级为结构化三元组：结果空间、按时间与因果路径分解的概率测度，以及相对于透明参考基准 <em>V</em><sub>0</sub> 显式定义的严重程度函数 <em>S</em>(<em>ω</em>) = <em>V</em><sub>0</sub> − <em>V</em>(<em>ω</em>)："
        )
    )
    parts.append(
        code_block(
            "离散形式：  E[Harm] = ∑_i S_i · P_i\n"
            "测度论形式：E[Harm] = ∫_Ω S(ω) dμ(ω) = ∫ x dF_S(x)\n"
            "毛下行损害：S⁺(ω) = max(0, V_0 − V(ω))，恒满足 E[S] ≤ E[S⁺]"
        )
    )
    parts.append(
        p_block(
            "单独报告<strong>毛下行期望损害</strong> <em>S</em><sup>+</sup> 可防止充满不确定性的乌托邦上行收益（“存在性希望”）在账面上抵消灾难性下行风险。同时，参考基准平移 <em>V</em><sub>0</sub> ↦ <em>V</em><sub>0</sub> + Δ 会在一切政策差值 Δ<em>E</em>[Harm] 与净福利 Δ<em>W</em> = (<em>E</em><sub>0</sub> − <em>E</em>) − <em>C</em> − Δ<em>B</em> 中精确抵消。"
        )
    )
    parts.append(
        p_block(
            "借助<strong>二元超越曲面</strong> <em>R</em>(<em>s</em>, <em>t</em>) = Pr(max<sub><em>u</em>≤<em>t</em></sub> <em>H</em>(<em>u</em>) ≥ <em>s</em>)，固定阈值 <em>s</em>* 得到 Casper 时间风险曲线，固定期限 <em>T</em> 得到 Kaplan–Garrick 后果超越曲线。期望损害由连续<strong>尾积分恒等式</strong>与离散 <strong>Abel 求和</strong>直接导出："
        )
    )
    parts.append(
        code_block(
            "连续形式：E[Harm_T] = ∫_{s > 0} R(s, T) ds\n"
            "离散形式：∑_{k=1..K} S_k · (R_k − R_{k+1})  =  ∑_{k=1..K} (S_k − S_{k−1}) · R_k"
        )
    )
    parts.append(
        p_block(
            "<strong>命题 2（推广性与极限形态）。</strong>"
            "（1）代入隐含阶跃价值函数 <em>S</em>(<em>s</em>) = <strong>1</strong><sub><em>s</em>≥<em>s</em>*</sub> 即精确还原 <em>p</em>(doom)，揭示其将 <em>s</em>* 以下全部损失记为 0、以上记为 1 的隐含假设；"
            "（2）在三区间划分下记 <em>ρ</em> = (<em>P</em><sub>int</sub><em>S</em><sub>int</sub>)/(<em>P</em><sub>ext</sub><em>S</em><sub>ext</sub>)，总损害分解为 <em>P</em><sub>ext</sub><em>S</em><sub>ext</sub>(1 + <em>ρ</em>)，当 <em>S</em><sub>ext</sub>/<em>S</em><sub>int</sub> ≥ 10<sup>6</sup> 且 <em>P</em><sub>ext</sub>/<em>P</em><sub>int</sub> ≥ 10<sup>−2</sup> 时必有 <em>ρ</em> ≤ 10<sup>−4</sup>，灭绝贡献占比至少 <strong>10000/10001（&gt;99.99%）</strong>；"
            "（3）只要 <em>ρ</em> ≥ 1，非灭绝级中间灾难即贡献至少<strong>一半</strong>的总期望损害。"
        )
    )
    parts.append(sep_block())

    # Section 4 ZH
    parts.append(h_block(2, "四、可审计的价值论分歧与肥尾经济学", "zh-4"))
    parts.append(
        p_block(
            "转向 <em>E</em>[Harm] 并不会消除主观性，而是将隐蔽的价值判断转化为可审计的参数。在<strong>附录 A</strong> 中，我们固定同一张 4×3 累积超越矩阵（<em>p</em>(doom) = 5%；互斥分箱 <em>P</em><sub>0</sub> = 50%、严重扰动 <em>P</em><sub>1</sub> = 26%、人口锐减 <em>P</em><sub>2</sub> = 10%、永久锁定 <em>P</em><sub>3</sub> = 9%、灭绝 <em>P</em><sub>4</sub> = 5%），并对比三项等成本政策：<strong>α</strong>（第 2 等级降 5 pp）、<strong>β</strong>（第 4 等级灭绝降 1 pp）与 <strong>γ</strong>（第 3 等级锁定降 2 pp）。"
        )
    )
    parts.append(
        img_block(
            "IMG_FIG3_ZH",
            "已发表 p(doom) 估计值的离散度与固定概率矩阵下期望损害的价值论敏感性分解",
            "<strong>图 3.</strong> (a) 已发表 <em>p</em>(doom) 估计值横跨四个数量级。(b) 固定完全相同的概率矩阵，更换价值论使第 3 等级（锁定）贡献占比从 22.7% 移至 41.4%，第 4 等级（灭绝）从 41.8% 移至 64.9%。",
        )
    )
    parts.append(
        table_block(
            ["指标 / 价值论", "严重度向量 <code>S</code>", "精确 <code>E[Harm]</code>", "<code>CVaR_0.90</code>", "<code>CVaR_0.95</code>", "等成本政策排序（Δ<em>E</em>[Harm]）"],
            [
                ["<strong>标量 <em>p</em>(doom)</strong>", "<code>[0, 0, 0, 1]</code>", "<code>1/20</code> (0.05)", "—", "—", "<code>β (1/100) &gt; α (0) = γ (0)</code>"],
                ["<strong>近期直接福利</strong>（十亿生命当量）", "<code>[1/5, 3/2, 2, 41/5]</code>", "<code>99/125</code> (0.7920)", "<code>51/10</code> (5.10)", "<code>41/5</code> (8.20)", "<code>β (41/500) &gt; α (3/40) &gt; γ (1/25)</code>"],
                ["<strong>有界代际福利</strong>（<em>φ</em>）", "<code>[1/50, 3/20, 11/20, 1]</code>", "<code>1197/10000</code> (0.1197)", "<code>31/40</code> (0.775)", "<code>1</code>", "<code>γ (11/1000) &gt; β (1/100) &gt; α (3/400)</code>"],
                ["<strong>总量长期主义</strong>（生命当量）", "<code>[2e8, 1.5e9, 3e15, 1e16]</code>", "<code>770,000,202,000,000</code>", "<code>6.5×10<sup>15</sup></code>", "<code>10<sup>16</sup></code>", "<code>β (10<sup>14</sup>) &gt; γ (6×10<sup>13</sup>) &gt; α (7.5×10<sup>7</sup>)</code>"],
            ],
        )
    )
    parts.append(
        p_block(
            "标量 <em>p</em>(doom) 对韧性政策（α）与反锁定政策（γ）<strong>完全失明</strong>（得分同为 0）；而在有界代际福利下，反锁定（γ）反而超过仅针对灭绝的保障（β）。若某项措施在每一等级上都压低超越概率且成本不更高，<strong>跨价值论帕累托支配</strong>定理保证它在一切单调价值论下同时占优。"
        )
    )
    parts.append(h_block(3, "Weitzman 忧郁定理（2009）与肥尾边界"))
    parts.append(
        p_block(
            "我们在 <code>TailRisk.lean</code> 中完整形式化了薄尾与肥尾的鲜明对比：高斯对数损失 <em>L</em> ~ <em>N</em>(<em>μ</em>, <em>v</em>) 下指数边际效用与 CRRA 损失均有有限闭式期望；而当对指数风险率赋予 <strong>Gamma 先验</strong> <em>λ</em> ~ Gamma(<em>a</em>, <em>b</em>) 时，积分消去 <em>λ</em> 即自然产生 <strong>Lomax（Pareto II 型）</strong> 幂律生存尾部 (<em>b</em>/(<em>b</em> + <em>x</em>))<sup><em>a</em></sup>。对于任意幂律尾部 <em>μ</em>([<em>x</em>, ∞)) ≥ <em>c·x</em><sup>−<em>r</em></sup>（<em>c</em>, <em>r</em> &gt; 0），所有 <em>γ</em> &gt; 0 都满足 <strong>E[exp(<em>γL</em>)] = +∞</strong>，所有 <em>η</em> &gt; 1 的 CRRA 损失不可积；即便引入有限消费下界 <em>ε</em> &gt; 0，其下界 <em>c·ε</em><sup>−<em>η</em></sup>(−ln <em>ε</em>)<sup>−<em>r</em></sup> 仍在 <em>ε</em> → 0<sup>+</sup> 时发散至 +∞。因此务实的 AI 治理必须显式采用有界价值论（或公开截断/生命统计价值口径），并结合一致性 CVaR<sub><em>α</em></sub>。"
        )
    )
    parts.append(sep_block())

    # Section 5 ZH
    parts.append(h_block(2, "五、Lean 4 + Mathlib 完整形式化验证", "zh-5"))
    parts.append(
        p_block(
            "为杜绝隐式正则性假设与浮点误差，我们在 <strong>Lean 4（<code>v4.37.1</code>）+ Mathlib（<code>v4.37.1</code>）</strong> 中形式化了全部数学框架："
            "共 <strong>10 个 <code>.lean</code> 文件、3,689 行代码、121 条定理 + 29 条辅助引理（150 条已验证命题）</strong>，"
            "<strong><code>0</code> 处 <code>sorry</code>、<code>0</code> 处 <code>admit</code>、<code>0</code> 条自定义公理</strong>（仅依赖标准公理 <code>[propext, Classical.choice, Quot.sound]</code>）。"
        )
    )
    parts.append(code_block(ARCH_DIAGRAM_ZH))
    parts.append(
        table_block(
            ["模块", "核心形式化结果", "定理 / 引理"],
            [
                ["<code>ExpectedHarm/Core.lean</code>", "Lebesgue–Stieltjes 形式、毛/净损害、基准不变性、CRRA 损失、贝叶斯条件化", "11 / 15"],
                ["<code>ExpectedHarm/ThresholdPathology.lean</code>", "命题 1 锐界、Dirac 极值构造、<code>181/9 &gt; 20</code> 盲区", "10 / 0"],
                ["<code>ExpectedHarm/Generalization.lean</code>", "阶跃价值论还原、量化长期主义极限（<em>ρ</em> ≤ 10<sup>−4</sup>）、中间灾难主导", "9 / 0"],
                ["<code>ExpectedHarm/RiskCurves.lean</code>", "超越曲面 <em>R</em>(<em>s</em>, <em>t</em>)、一阶随机占优、尾积分、Abel 求和、时间偏好逆转", "21 / 0"],
                ["<code>ExpectedHarm/DecisionTheory.lean</code>", "路径可加性、二阶混合、等边际分配、跨价值论支配、Martin–Pindyck 非可分性", "10 / 0"],
                ["<code>ExpectedHarm/ParametricModels.lean</code>", "Beta/Gamma 精确均值与全局众数、图 1 混合发散、图 2 风险率逆转", "17 / 9"],
                ["<code>ExpectedHarm/TailRisk.lean</code>", "Rockafellar–Uryasev CVaR<sub><em>α</em></sub> 公理、VaR 反例、Weitzman 定理（Pareto/Lomax/截断）", "24 / 5"],
                ["<code>ExpectedHarm/Protocol.lean</code>", "精确 ℚ 四级三期校验、直接=Abel 等价、离散 CVaR<sub><em>α</em></sub>、附录 A 核算与排序", "19 / 0"],
            ],
        )
    )
    parts.append(p_block("<strong>仓库原始 Lean 4 定理签名摘录（详见上文英文部分或 GitHub 源码）：</strong>"))
    parts.append(code_block(LEAN_SNIPPET_1))
    parts.append(code_block(LEAN_SNIPPET_2))
    parts.append(code_block(LEAN_SNIPPET_3))
    parts.append(sep_block())

    # Section 6 ZH
    parts.append(h_block(2, "六、精确有理数 CLI 审计工具与实践建议", "zh-6"))
    parts.append(
        p_block(
            "<code>ExpectedHarm/Protocol.lean</code> 刻意不引入重型测度论依赖，因此配套工具 <code>expected-harm-cli</code> 可快速编译为轻量级精确有理数（<code>ℚ</code>）审计器，支持内置附录 A 回放、JSON（兼容小数、科学计数法与 <code>\"p/q\"</code> 分数字符串）和 CSV 矩阵输入："
        )
    )
    parts.append(
        code_block(
            "git clone https://github.com/tigerneil/expected-harm-ai-xrisk.git\n"
            "cd expected-harm-ai-xrisk/lean\n"
            "lake build\n"
            "lake exe expected-harm-cli\n"
            "lake exe expected-harm-cli --json examples/appendix_a.json\n"
            "cat examples/appendix_a.csv | lake exe expected-harm-cli --csv"
        )
    )
    parts.append(code_block(CLI_OUTPUT))
    parts.append(
        p_block(
            "若输入矩阵越出 [0, 1]、违反时间或等级单调性，或价值论向量非单调，CLI 会以退出码 <code>1</code> 失败退出，并在 <code>stderr</code> 逐条输出精确违规位置。"
        )
    )
    parts.append(
        list_block(
            [
                "<strong>给研究者与预测者：</strong>不再只报裸百分比，至少报告按结果等级、时间跨度、因果路径与 TAI 条件化拆解的离散超越矩阵 <em>R</em>(<em>s</em><sub><em>k</em></sub>, <em>t</em><sub><em>m</em></sub>)。",
                "<strong>给调查设计者：</strong>将单一“末日题”升级为多阈值风险曲线矩阵，使 Abel 校验的 <em>E</em>[Harm]、一致性 CVaR<sub><em>α</em></sub> 与多价值论敏感性审计成为标配。",
                "<strong>给政策制定者与资助方：</strong>按每单位经收益调整成本所避免的净期望损害（Δ<em>W</em>）排序，优先资助跨价值论帕累托支配的保障措施，并透明声明肥尾截断或消费下界假设。",
            ],
            ordered=True,
        )
    )
    parts.append(sep_block(wide=True))

    # =========================================================================
    # SHARED PRIMARY REFERENCES
    # =========================================================================
    parts.append(h_block(2, "Primary References | 主要参考文献", "references"))
    refs = [
        "Artzner, P., Delbaen, F., Eber, J.-M., &amp; Heath, D. (1999). Coherent measures of risk. <em>Mathematical Finance</em>, 9(3), 203–228.",
        "Bostrom, N. (2013). Existential risk prevention as global priority. <em>Global Policy</em>, 4(1), 15–31.",
        "Carlsmith, J. (2022). Is power-seeking AI an existential risk? <code>arXiv:2206.13353</code>.",
        "Casper, S. (2024–2026). Public commentary on limitations of raw <em>p</em>(doom) and harm-threshold risk curves (incl. <em>Doom Debates</em>, June 10, 2026).",
        "Danish, I. A. (2026). P(doom): What it means and every major AI researcher’s estimate. <em>Time of Superintelligence</em> (Oct 28, 2026).",
        "Grace, K., Stewart, H., Sandkühler, J. F., et al. (2025). Thousands of AI authors on the future of AI. <em>JAIR</em>, 84:9 (<code>arXiv:2401.02843</code>).",
        "Jones, C. I. (2024). The AI dilemma: Growth versus existential risk. <em>AER: Insights</em>, 6(4), 575–590.",
        "Jones, C. I. (2025). How much should we spend to reduce A.I.’s existential risk? NBER Working Paper No. 33602.",
        "Kaplan, S., &amp; Garrick, B. J. (1981). On the quantitative definition of risk. <em>Risk Analysis</em>, 1(1), 11–27.",
        "Karger, E., Rosenberg, J., Jacobs, Z., Hickman, M., et al. (2023). <em>Forecasting existential risks: Evidence from a long-run forecasting tournament</em>. Forecasting Research Institute.",
        "Kemp, L., Xu, C., Depledge, J., et al. (2022). Climate Endgame: Exploring catastrophic climate change scenarios. <em>PNAS</em>, 119(34), e2108146119.",
        "Kulveit, J., Douglas, R., Ammann, N., et al. (2025). Position: Humanity faces existential risk from gradual disempowerment. <em>ICML 2025</em>, PMLR 267 (<code>arXiv:2501.16946</code>).",
        "Martin, I. W. R., &amp; Pindyck, R. S. (2015). Averting catastrophes: The strange economics of Scylla and Charybdis. <em>AER</em>, 105(10), 2947–2985.",
        "Narayanan, A., &amp; Kapoor, S. (2026 [orig. 2024]). AI existential risk probabilities are (still) too unreliable to inform policy. <em>AI as Normal Technology</em>.",
        "Ord, T. (2020). <em>The Precipice: Existential Risk and the Future of Humanity</em>. Bloomsbury Publishing.",
        "Rockafellar, R. T., &amp; Uryasev, S. (2000). Optimization of conditional value-at-risk. <em>Journal of Risk</em>, 2(3), 21–41.",
        "Thorstad, D. (2023). High risk, low reward: A challenge to the astronomical value of existential risk mitigation. <em>Philosophy &amp; Public Affairs</em>, 51(4), 373–412.",
        "Trammell, P., &amp; Aschenbrenner, L. (2026 [orig. 2024]). <em>Existential risk and growth</em>. GPI &amp; Stanford Digital Economy Lab Working Paper.",
        "Weitzman, M. L. (2009). On modeling and interpreting the economics of catastrophic climate change. <em>Review of Economics and Statistics</em>, 91(1), 1–19.",
    ]
    parts.append(list_block(refs, ordered=True))
    parts.append(
        p_block(
            f'<em>Full bibliography (42 entries): <a href="{REPO_URL}/blob/main/references.bib" target="_blank" rel="noreferrer noopener">references.bib</a> · '
            f'Repository: <a href="{REPO_URL}" target="_blank" rel="noreferrer noopener">github.com/tigerneil/expected-harm-ai-xrisk</a> · '
            '<a href="#english-edition">↑ Back to top</a></em>'
        )
    )

    return "\n".join(parts)


def validate_html(html_body: str, require_resolved_imgs: bool) -> None:
    if require_resolved_imgs:
        leftover = re.findall(r"\{\{IMG_[A-Z0-9_]+\}\}", html_body)
        if leftover:
            raise ValueError(f"Unresolved image placeholders: {leftover}")
    if "$$" in html_body or "$p(" in html_body:
        raise ValueError("Found raw LaTeX delimiter ('$$' or '$p(') in WordPress HTML.")
    for marker in ('id="english-edition"', 'id="chinese-edition"', 'id="references"'):
        if marker not in html_body:
            raise ValueError(f"Missing required section marker: {marker}")


def publish_via_xmlrpc(username: str, app_password: str, post_status: str) -> tuple[int, str]:
    server = xmlrpc.client.ServerProxy(XMLRPC_URL)
    html_body = build_post_html()

    thumbnail_id = None
    total = len(FIGURES)
    for idx, (placeholder, local_path, remote_name) in enumerate(FIGURES, start=1):
        if not local_path.exists():
            raise FileNotFoundError(f"Missing figure file: {local_path}")
        print(f"[{idx}/{total + 1}] Uploading {local_path.name} -> {remote_name}...")
        media_data = {
            "name": remote_name,
            "type": mimetypes.guess_type(str(local_path))[0] or "image/png",
            "bits": xmlrpc.client.Binary(local_path.read_bytes()),
            "overwrite": True,
        }
        res = server.wp.uploadFile(1, username, app_password, media_data)
        img_url = res.get("url")
        if not img_url:
            raise RuntimeError(f"Upload failed for {local_path.name}: no URL returned")
        html_body = html_body.replace(f"{{{{{placeholder}}}}}", img_url)
        if placeholder == "IMG_FIG1_EN":
            thumbnail_id = res.get("id")
        print(f"    uploaded: {img_url} (id={res.get('id')})")

    validate_html(html_body, require_resolved_imgs=True)

    print(f"[{total + 1}/{total + 1}] Creating WordPress post (status={post_status})...")
    content_struct = {
        "post_type": "post",
        "post_status": post_status,
        "post_title": POST_TITLE,
        "post_name": POST_SLUG,
        "post_excerpt": POST_EXCERPT,
        "post_content": html_body,
        "terms_names": {
            "category": CATEGORIES,
            "post_tag": TAGS,
        },
    }
    if thumbnail_id:
        content_struct["post_thumbnail"] = thumbnail_id

    post_id = server.wp.newPost(1, username, app_password, content_struct)
    info = server.wp.getPost(1, username, app_password, post_id, ["link", "status"])
    return int(post_id), info.get("link", f"https://xiaohuzhu.xyz/?p={post_id}")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Publish bilingual Expected Harm report to xiaohuzhu.xyz"
    )
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--publish", action="store_true", help="Publish live immediately (default)")
    group.add_argument("--draft", action="store_true", help="Save as draft on xiaohuzhu.xyz")
    parser.add_argument(
        "--output-html",
        type=pathlib.Path,
        default=None,
        help="Write generated Gutenberg HTML to PATH and exit (dry run)",
    )
    args = parser.parse_args()

    if args.output_html is not None:
        html_body = build_post_html()
        validate_html(html_body, require_resolved_imgs=False)
        args.output_html.write_text(html_body, encoding="utf-8")
        print(f"Wrote preview HTML ({len(html_body)} bytes) to {args.output_html}")
        return 0

    status = "draft" if args.draft else "publish"
    username = os.environ.get("WP_USERNAME", DEFAULT_USERNAME).strip() or DEFAULT_USERNAME
    app_pw = os.environ.get("WP_APP_PASSWORD", "").strip()
    if not app_pw:
        print("ERROR: WP_APP_PASSWORD environment variable is not set.", file=sys.stderr)
        return 2

    post_id, url = publish_via_xmlrpc(username, app_pw, status)
    print(f"POST_ID={post_id}")
    print(f"POST_URL={url}")
    print(f"STATUS={status}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

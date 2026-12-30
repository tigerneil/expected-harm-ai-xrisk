# From Probability to Expectation: Replacing $p(\text{Doom})$ with Expected Harm in AI Existential Risk Assessment

*从概率到期望：在人工智能生存风险评估中以期望损害替代 $p(\text{Doom})$（中英文研究论文 · 风格化模型与图表 · Lean 4 + Mathlib 形式化验证 · 精确有理数 CLI 审计工具）*

> **Bilingual Research Report on `xiaohuzhu.xyz`:** [From Probability to Expectation — Bilingual Research Report](https://xiaohuzhu.xyz/2026/12/30/from-probability-to-expectation-expected-harm-ai-xrisk/)

![Stylized severity distributions and exceedance risk curves showing identical p(doom) = 5.0% yet 3.22x divergence in expected harm](figures/fig1_severity_gradation.png)

## Overview

Scalar $p(\text{doom})$ collapses heterogeneous catastrophic futures into a binary indicator, stays silent on timing, and mixes incompatible definitions across speakers—hiding a **more than twentyfold** blind spot ($181/9 \approx 20.11\times$) at the survey median $q = 0.05, s^* = 0.90$. This repository provides:

1. **Bilingual Research Paper:** Full working paper formalizing expected harm $E[\text{Harm}]$, the bivariate exceedance surface $R(s, t)$, decision-theoretic allocation, fat-tail robustness, and the Appendix A survey-to-expectation protocol.
   - English: [`paper.md`](paper.md) · [`paper.pdf`](paper.pdf) · [`paper.tex`](paper.tex) · [`paper.typ`](paper.typ) · [`references.bib`](references.bib)
   - Simplified Chinese: [`paper_zh.md`](paper_zh.md) · [`paper_zh.pdf`](paper_zh.pdf) · [`paper_zh.tex`](paper_zh.tex) · [`paper_zh.typ`](paper_zh.typ)
2. **Bilingual Research Blog Posts:**
   - English: [`blog_en.md`](blog_en.md)
   - Simplified Chinese: [`blog_zh.md`](blog_zh.md)
   - WordPress publisher: [`scripts/publish_to_xiaohuzhu.py`](scripts/publish_to_xiaohuzhu.py)
3. **Complete Lean 4 (`v4.37.1`) + Mathlib (`v4.37.1`) Formalization:** [`lean/`](lean/README.md)
   - **10 `.lean` files, 3,689 lines**
   - **121 theorems + 29 supporting lemmas** (**150 verified statements**)
   - **0 `sorry`, 0 `admit`, 0 custom axioms** (strictly `[propext, Classical.choice, Quot.sound]`)
   - Covers Proposition 1 & 2, discrete/measure-theoretic $E[\text{Harm}]$, $R(s, t)$, tail-integral identity, Abel summation, competing background hazards, temporal preference reversal, equimarginal allocation, cross-axiological Pareto dominance, Martin–Pindyck non-separability, continuous Beta/Gamma models (Figures 1–2), coherent Rockafellar–Uryasev $\text{CVaR}_\alpha$, $\text{VaR}$ non-subadditivity counterexample, Weitzman's Dismal Theorem (Pareto, Bayesian Gamma–Exponential / Lomax, consumption floor), and Appendix A exact-rational verification.
4. **Exact-Rational CLI Auditor (`expected-harm-cli`):** Built from [`lean/Main.lean`](lean/Main.lean) and [`lean/ExpectedHarm/Protocol.lean`](lean/ExpectedHarm/Protocol.lean) with JSON/CSV auditing, monotonicity validation, `CVaR_0.90`/`CVaR_0.95`, and tie-aware policy rankings.

## Lean 4 Quickstart

```bash
cd lean

# Build all 8 library modules + expected-harm-cli executable
lake build

# Run the built-in verified Appendix A ledger
lake exe expected-harm-cli

# Audit JSON or CSV fixtures (also accepts '-' or omitted path for stdin)
lake exe expected-harm-cli --json examples/appendix_a.json
cat examples/appendix_a.csv | lake exe expected-harm-cli --csv
lake exe expected-harm-cli --help
```

See [`lean/README.md`](lean/README.md) for the full module-to-paper theorem map and axiom verification commands.

## Regenerating Figures

```bash
python3 scripts/generate_figures.py
python3 scripts/generate_figures_zh.py
```

Outputs are written to `figures/` (`fig{1,2,3}_*.{png,svg}`, `fig{1,2,3}_*_zh.{png,svg}`, and `model_summary.json`).

## Repository Structure

```text
.
├── paper.{md,pdf,tex,typ}          # English working paper
├── paper_zh.{md,pdf,tex,typ}       # Simplified Chinese working paper
├── references.bib                  # Shared bibliography
├── blog_en.md / blog_zh.md         # Bilingual research blog posts
├── figures/                        # Publication figures (EN & ZH PNG/SVG) + model_summary.json
├── scripts/                        # Figure generators & WordPress publisher
└── lean/                           # Lean 4 + Mathlib formalization & expected-harm-cli
    ├── ExpectedHarm.lean
    ├── ExpectedHarm/*.lean         # 8 verified library modules
    ├── Main.lean                   # Exact-rational JSON/CSV CLI auditor
    ├── examples/appendix_a.{json,csv}
    ├── lakefile.toml / lake-manifest.json / lean-toolchain
    └── README.md
```

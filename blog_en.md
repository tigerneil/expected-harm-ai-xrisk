# Stop Asking for $p(\text{doom})$: A Machine-Verified Framework for Expected Harm in AI Existential Risk

*How a single viral percentage hides a twentyfold blind spot, reverses policy rankings, and breaks under fat tails—and how we replaced it with expected harm, coherent tail risk, and 3,689 lines of Lean 4 proofs.*

*December 28, 2026 · Research Overview & Formalization Notes*

---

Every conference panel, legislative hearing, and podcast about frontier AI eventually arrives at the same ritual question: *"What's your $p(\text{doom})$?"*

It is a catchy shorthand—born in online rationality circles around 2009 and catapulted into mainstream policy debates as frontier models accelerated. The trouble is that when researchers, executives, and forecasters answer it, they are not measuring the same physical event. Take a look at the published spread we compiled in our working paper:

| Source / Speaker | Reported Figure | What They Actually Said |
| :--- | :---: | :--- |
| Yann LeCun (2024) | $< 0.01\%$ | AI doom "less likely than an asteroid strike" (implicit horizon) |
| XPT Superforecasters (2022) | $0.38\%$ med. | AI-caused human extinction by 2100 (75th pct.: $1\%$) |
| XPT AI Experts (2022) | $3.0\%$ med. | AI-caused human extinction by 2100 (IQR: $0.25\%\text{–}12\%$) |
| AI Authors Survey (Grace et al., 2025) | $5\%$ med. ($9.0\%$ mean) | "Extremely bad" HLMI outcome ($N = 2{,}778$ researchers) |
| Toby Ord (2020/2023) | $10\%$ | Existential catastrophe from unaligned AI this century |
| Hinton / Bengio / Amodei (2023–2025) | $10\%\text{–}25\%$ | Loss of control ($\sim 30$ yr), catastrophic misuse/misalignment, or "really, really badly" |
| Paul Christiano (2023) | $\sim 50\%$ ($10\%\text{–}20\%$ takeover) | Irreversible loss of future within $\sim 10$ yr of powerful AI |
| Eliezer Yudkowsky (2023) | $> 95\%$ | Human extinction from unaligned superintelligence |
| Roman Yampolskiy (2024) | $> 99.9\%$ | Catastrophic failure over the next 100 years |

Four orders of magnitude separate the low end from the high end—and much of that apparent disagreement is **metric contamination**. Scalar $p(\text{doom})$ silently folds together **four hidden degrees of freedom**:

1. **Outcome scope:** Strict human extinction ($\ge 99\%$ mortality) versus permanent disempowerment, value lock-in, or "things go really badly."
2. **Causal pathway:** Autonomous rogue AI versus *any* AI-accelerated catastrophe (bio/cyber misuse, war, systemic drift).
3. **Conditioning event:** Unconditional probability versus conditional on building transformative AI (TAI). By Bayes' rule, $P(\text{doom}) = P(\text{TAI}) \cdot P(\text{doom} \mid \text{TAI})$; conflating the two creates phantom disagreement.
4. **Time horizon and policy baseline:** A 10–30 year window with endogenous regulation versus a century-long or unbounded window under frozen policy.

Two researchers who hold *identical* beliefs about the world can quote numbers separated by an order of magnitude simply because they made different implicit choices on those four axes. Worse, even if everyone agreed on the exact definition, a scalar threshold probability still fails as a decision metric.

In this project, we did three things end-to-end:

- Wrote a bilingual research paper (English & Simplified Chinese) formalizing **expected harm**, $E[\text{Harm}]$, and its underlying **bivariate exceedance surface**, $R(s, t)$.
- Built reproducible stylized models and publication figures illustrating where $p(\text{doom})$ breaks down.
- Formalized the **entire mathematical framework** in **Lean 4 (`v4.37.1`) + Mathlib (`v4.37.1`)**—121 theorems and 29 supporting lemmas with zero `sorry`s—and shipped an exact-rational CLI auditor (`expected-harm-cli`) for real survey matrices.

---

## 1. Three Structural Pathologies of $p(\text{doom})$

### Pathology 1: Binary Collapse and the Twentyfold Blind Spot

A threshold metric $M_{s^*}(P) = P(S \ge s^*)$ draws a single cliff edge $s^*$ across a continuum of futures—treating manageable disruption, global decimation, permanent authoritarian lock-in, gradual disempowerment, and full extinction as a binary yes/no bit.

**Proposition 1 (Equivalence Pathology).** For any probability distribution $P$ over normalized harm severity $S \in [0, 1]$ with fixed threshold probability $q = P(S \ge s^*)$, expected harm $E_P[S]$ is trapped only inside the interval:

$$
q s^* \le E_P[S] \le (1 - q) s^* + q
$$

with strict inequality on the right whenever $q < 1$ (since $S < s^*$ strictly on the sub-threshold complement).

Plug in the AI researchers' survey median ($q = 0.05$) and a high catastrophe cutoff ($s^* = 0.90$):

- **Lower bound:** $0.05 \times 0.90 = 0.045$ ($9/200$) — 95% of futures go completely smoothly, and the 5% catastrophe lands right at the cutoff.
- **Upper bound:** $0.95 \times 0.90 + 0.05 = 0.905$ ($181/200$) — 95% of futures suffer *just short* of doom, and 5% hit total loss.
- **Blind-spot ratio:** $181/9 \approx 20.11\times$.

Two futures with the exact same $p(\text{doom}) = 5\%$ can differ in expected harm by **more than twentyfold**. Even with smooth, realistic distributions sharing the exact same catastrophic tail above $0.90$, Figure 1 shows Profile B (heavy intermediate decimation and lock-in) carrying **$3.22\times$** the expected harm of Profile A ($E_B = 0.326$ vs. $E_A = 0.101$).

![Stylized severity distributions and exceedance risk curves showing identical p(doom) = 5.0% yet 3.22x divergence in expected harm](figures/fig1_severity_gradation.png)

*Figure 1. Profile A (bimodal tail-concentrated) and Profile B (heavy intermediate shocks and lock-in) share the exact same catastrophic tail above $s^* = 0.90$ and identical $p(\text{doom}) = 5.0\%$, yet the area under their exceedance curves differs by $3.22\times$ ($E_A = 0.101$ vs. $E_B = 0.326$). (In our Lean 4 formalization, we prove both the exact general bounds in Proposition 1 and a continuous affine-rescaled Beta-mixture analog where $3 E[\text{Harm}_A] < E[\text{Harm}_B]$.)*

### Pathology 2: Temporal Silence and Policy Preference Reversal

Knowing that cumulative risk by 2100 is $10\%$ tells you nothing about *when* the hazard arrives—and intervention tools have wildly different deployment lags and lifespans. Incident reporting and compute-threshold evaluations can be deployed in 1–3 years; foundational alignment guarantees and enforceable global treaties can take 10–20 years.

Figure 2 compares two hazard curves calibrated to the **exact same** endpoint $R(s^*, 2100) = 10.0\%$:

- **Trajectory 1 (front-loaded acute risk):** Gamma-shaped hazard peaking in **$2037.25$** (reaching $8.93\%$ cumulative risk by 2050).
- **Trajectory 2 (back-loaded gradual accumulation):** Beta-shaped hazard peaking in **$2079.55$** (only $0.48\%$ cumulative risk by 2050).

Now compare two competing interventions: **Intervention I** (rapid governance, 2027–2047, $-30\%$ hazard) and **Intervention II** (foundational alignment & treaty regime, 2040–2100, $-45\%$ hazard):

- On **Trajectory 1**, Intervention I wins: **$2.35$ pp** averted vs. **$2.06$ pp** for Intervention II.
- On **Trajectory 2**, the ranking **completely reverses**: Intervention II crushes Intervention I at **$4.34$ pp** vs. **$0.08$ pp**.

Scalar $p(\text{doom})$ cannot distinguish these two worlds at all.

![Temporal risk curves, hazard profiles, and intervention preference reversal at identical endpoint R(s*, 2100) = 10%](figures/fig2_temporal_risk_curves.png)

*Figure 2. Identical century-end $p(\text{doom}) = 10.0\%$ masks dramatically different mid-century trajectories and flips the optimal policy portfolio.*

### Pathology 3: Quantile Incoherence ($\text{VaR}$ vs. $\text{CVaR}$)

Even when teams replace a single arbitrary cutoff with a quantile like Value-at-Risk ($\text{VaR}_\alpha$), quantiles violate **subadditivity**—meaning splitting a risk across two failure modes can make it look *less* dangerous than it is.

Consider a simple 3-state world with probabilities $P = (92\%, 4\%, 4\%)$ and two distinct catastrophic triggers $S_1 = (0, 1, 0)$ and $S_2 = (0, 0, 1)$ at confidence level $\alpha = 0.95$:

- **$\text{VaR}_{0.95}$ fails subadditivity:** $\text{VaR}_{0.95}(S_1) = 0$, $\text{VaR}_{0.95}(S_2) = 0$, yet $\text{VaR}_{0.95}(S_1 + S_2) = 1$ ($0 + 0 < 1$).
- **$\text{CVaR}_{0.95}$ (Expected Shortfall) stays coherent:** $\text{CVaR}_{0.95}(S_1) = 4/5$, $\text{CVaR}_{0.95}(S_2) = 4/5$, and $\text{CVaR}_{0.95}(S_1 + S_2) = 1 \le 4/5 + 4/5$.

Both the general Rockafellar–Uryasev coherence axioms for $\text{CVaR}_\alpha$ and this exact counterexample are machine-checked in Lean 4.

---

## 2. Replacing the Scalar: Expected Harm and the Exceedance Surface $R(s, t)$

Instead of a bare event probability, we represent risk as a structured triple—an outcome space, a probability measure resolved over time and pathways, and an explicit severity function $S(\omega) = V_0 - V(\omega)$ measured against a transparent baseline $V_0$:

$$
E[\text{Harm}] = \sum_i S_i P_i \quad \text{(discrete)}, \qquad E[\text{Harm}] = \int_{\Omega} S(\omega)\,d\mu(\omega) \quad \text{(measure-theoretic)}.
$$

Two subtle design choices matter immediately in practice:

- **Gross downside vs. net expected value.** Decomposing $S = S^+ - G^+$ where $S^+ = \max(0, V_0 - V)$ guarantees $E[S] \le E[S^+]$. Reporting gross downside harm separately ensures uncertain utopian upside ("existential hope") never cancels out catastrophic downside on paper.
- **Baseline-shift invariance.** Shifting $V_0 \mapsto V_0 + \Delta$ shifts $E[\text{Harm}]$ by $\Delta$, but cancels identically in every policy comparison $\Delta E[\text{Harm}](\mu_1, \mu_2)$ and net welfare calculation $\Delta W = (E_0 - E) - C - \Delta B$.

To connect Casper's time-indexed threshold curves with classical Kaplan–Garrick consequence-exceedance curves from nuclear safety, we define the **bivariate exceedance surface**:

$$
R(s, t) = \Pr\!\left(\max_{u \le t} H(u) \ge s\right).
$$

Slicing at fixed threshold $s^*$ yields Casper's temporal curve $t \mapsto R(s^*, t)$; slicing at fixed horizon $T$ yields the Kaplan–Garrick curve $s \mapsto R(s, T)$. The expected harm at horizon $T$ falls straight out via the continuous **tail-integral identity** (and its exact discrete **Abel summation** counterpart):

$$
E[\text{Harm}_T] = \int_0^\infty R(s, T)\,ds \quad \Longleftrightarrow \quad \sum_{k=1}^K S_k (R_k - R_{k+1}) = \sum_{k=1}^K (S_k - S_{k-1}) R_k.
$$

Under this surface, **Proposition 2** proves that $E[\text{Harm}]$ strictly generalizes $p(\text{doom})$:

1. **Exact recovery:** Plugging in the implicit step-function axiology $S(s) = \mathbf{1}_{s \ge s^*}$ yields $E[\mathbf{1}_{S \ge s^*}] = p(\text{doom})$—exposing $p(\text{doom})$ as an axiology that assigns *zero* weight to everything below $s^*$ and flat weight $1$ to everything above it.
2. **Longtermist limit:** In a three-regime partition $\{I_0, I_{\text{int}}, I_{\text{ext}}\}$ with $\rho = (P_{\text{int}} S_{\text{int}}) / (P_{\text{ext}} S_{\text{ext}})$, total harm factors as $P_{\text{ext}} S_{\text{ext}} (1 + \rho)$. Whenever $S_{\text{ext}}/S_{\text{int}} \ge 10^6$ and $P_{\text{ext}}/P_{\text{int}} \ge 10^{-2}$, we have $\rho \le 10^{-4}$ and extinction accounts for at least **$10000/10001$ ($> 99.99\%$)** of $E[\text{Harm}]$.
3. **Intermediate-harm dominance:** Whenever $\rho \ge 1$, non-extinction catastrophes account for at least **half** of total expected harm—something binary $p(\text{doom})$ completely erases.

---

## 3. Making Moral Disagreement Auditable—and Surviving Fat Tails

Switching to $E[\text{Harm}]$ does *not* make risk assessment value-free. That is a feature, not a bug: it drags implicit value judgments out into explicit, auditable parameters.

In **Appendix A**, we fix a single illustrative $4 \times 3$ cumulative exceedance matrix $R(s_k, t_m)$ (with headline $p(\text{doom}) = R(s_4, 2100) = 5\%$ and disjoint 2100 bin probabilities $P_0 = 50\%$, $P_1 = 26\%$ disruption, $P_2 = 10\%$ decimation, $P_3 = 9\%$ permanent lock-in, $P_4 = 5\%$ extinction) and evaluate it under three competing, monotonically non-decreasing axiologies:

![Empirical spread of published p(doom) estimates and axiological sensitivity decomposition of expected harm](figures/fig3_axiology_sensitivity.png)

*Figure 3. (a) Published $p(\text{doom})$ estimates span more than four orders of magnitude across incompatible definitions and horizons. (b) Holding the exact same probability matrix fixed, changing the axiology shifts Tier 3 (lock-in) from $22.7\%$ to $41.4\%$ and Tier 4 (extinction) from $41.8\%$ to $64.9\%$ of total $E[\text{Harm}]$.*

Evaluating the exact same matrix—plus three equal-cost policies ($\alpha$: $-5$ pp Tier 2 decimation; $\beta$: $-1$ pp Tier 4 extinction; $\gamma$: $-2$ pp Tier 3 lock-in)—yields sharp, fully exact rational outputs:

| Metric / Axiology | Severity Vector `S` | Exact `E[Harm]` | `CVaR_0.90` | `CVaR_0.95` | Equal-Cost Policy Ranking ($\Delta E[\text{Harm}]$) |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Scalar $p(\text{doom})$** | `[0, 0, 0, 1]` | `1/20` (`0.05`) | — | — | `β (1/100) > α (0) = γ (0)` |
| **Near-Term Direct Welfare** (B lives-eq.) | `[1/5, 3/2, 2, 41/5]` | `99/125` (`0.7920`) | `51/10` (`5.10`) | `41/5` (`8.20`) | `β (41/500) > α (3/40) > γ (1/25)` |
| **Bounded Intergen. Welfare** ($\phi$) | `[1/50, 3/20, 11/20, 1]` | `1197/10000` (`0.1197`) | `31/40` (`0.775`) | `1` | `γ (11/1000) > β (1/100) > α (3/400)` |
| **Totalist Longtermist** (lives-eq.) | `[2e8, 1.5e9, 3e15, 1e16]` | `770,000,202,000,000` | `6.5 × 10^15` | `10^16` | `β (10^14) > γ (6×10^13) > α (7.5×10^7)` |

Notice two things. First, scalar $p(\text{doom})$ is **completely blind** to both bio/cyber resilience ($\alpha$) and democratic anti-lock-in checks ($\gamma$): both score exactly `0`. Second, under **Bounded Intergenerational Welfare**, anti-lock-in checks ($\gamma$) actually **beat** extinction-only safeguards ($\beta$), while under **Near-Term Direct Welfare** bio/cyber resilience ($\alpha$) beats anti-lock-in ($\gamma$). And when a policy lowers exceedance probability across *every* tier without higher cost, our **cross-axiological Pareto dominance** theorem guarantees it wins under *every* monotone axiology simultaneously.

### Why Fat Tails Break Naive Expectations (Weitzman's Dismal Theorem)

What if the loss distribution itself is fat-tailed? In our new `TailRisk.lean` module, we also formalized **Weitzman's Dismal Theorem (2009)** to show where unbounded expected-value calculations blow up:

- Under **thin-tailed Gaussian log-loss** $L \sim \mathcal{N}(\mu, v)$, the exponential stochastic discount factor $\exp(\eta L)$ and CRRA welfare loss are integrable with closed-form finite expectations.
- Under **Bayesian parameter uncertainty**—putting a Gamma prior $\lambda \sim \text{Gamma}(a, b)$ on an exponential hazard rate—integrating out $\lambda$ yields the exact **Lomax (Pareto Type II)** power-law survival tail $(b / (b + x))^a$.
- Under *any* power-law tail $\mu([x, \infty)) \ge c x^{-r}$ ($c, r > 0$, including every `paretoMeasure` and Lomax mixture), $\mathbb{E}[\exp(\gamma L)] = +\infty$ for every $\gamma > 0$, and expected CRRA welfare loss fails to be integrable for every $\eta > 1$.
- Even capping marginal utility at a finite consumption floor $\varepsilon > 0$ only yields a lower bound $c \varepsilon^{-\eta} (-\ln \varepsilon)^{-r}$ that **diverges to $+\infty$ as $\varepsilon \to 0^+$**.

That formal contrast clarifies why practical AI governance needs **bounded axiologies** (or explicit floors/VSL conventions disclosed as policy parameters) paired with **coherent tail metrics** like $\text{CVaR}_\alpha$—rather than pretending infinity can be ignored or collapsing everything back into $p(\text{doom})$.

---

## 4. Machine-Verifying the Entire Framework in Lean 4 + Mathlib

Mathematical arguments in AI risk often rely on hand-waved approximations or unstated regularity conditions. To eliminate every hidden assumption, we formalized the full framework in **Lean 4 (`v4.37.1`) + Mathlib (`v4.37.1`)**:

- **3,689 lines** of Lean across **10 `.lean` files** (8 library modules + umbrella root + CLI executable).
- **121 theorems + 29 supporting lemmas** (**150 verified statements**).
- **`0` `sorry`, `0` `admit`, `0` custom axioms.** Every audited theorem depends strictly on `[propext, Classical.choice, Quot.sound]`.

```mermaid
flowchart TD
  Core["Core.lean (Discrete/Measure E[Harm], Baselines, CRRA, Bayes)"]
  TP["ThresholdPathology.lean (Proposition 1, 20x Blind Spot)"]
  Gen["Generalization.lean (Proposition 2, Longtermist Limit)"]
  RC["RiskCurves.lean (R(s,t), Tail Integral, Abel, Hazards)"]
  DT["DecisionTheory.lean (Mixtures, Equimarginal, Martin-Pindyck)"]
  PM["ParametricModels.lean (Beta/Gamma Moments, Modes, Fig. 1-2)"]
  TR["TailRisk.lean (Coherent CVaR_a, VaR, Weitzman Dismal Theorem)"]
  Proto["Protocol.lean (Exact-Q 4x3 Matrix, Discrete CVaR, Appendix A)"]
  CLI["Main.lean (expected-harm-cli: JSON/CSV Auditor)"]
  Root["ExpectedHarm.lean (Umbrella Library Root)"]

  Core --> TP
  Core --> Gen
  Core --> RC
  Core --> DT
  RC --> DT
  Core --> PM
  RC --> PM
  Core --> TR
  Proto --> CLI
  TP --> Root
  Gen --> Root
  DT --> Root
  PM --> Root
  TR --> Root
  Proto --> Root
```

| Module | Key Formalized Results | Theorems / Lemmas |
| :--- | :--- | :---: |
| `ExpectedHarm/Core.lean` | Lebesgue–Stieltjes form, gross vs. net harm, baseline invariance, CRRA loss, Bayes conditioning | 11 / 15 |
| `ExpectedHarm/ThresholdPathology.lean` | Proposition 1 sharp bounds, Dirac attainment/limit witnesses, $181/9 > 20$ blind spot | 10 / 0 |
| `ExpectedHarm/Generalization.lean` | Step-axiology recovery of $p(\text{doom})$, quantitative longtermist limit ($\rho \le 10^{-4}$), intermediate dominance | 9 / 0 |
| `ExpectedHarm/RiskCurves.lean` | Exceedance surface $R(s, t)$, FOSD, tail-integral identity, Abel summation, hazards & competing risks, temporal reversal | 21 / 0 |
| `ExpectedHarm/DecisionTheory.lean` | Pathway additivity, epistemic mixtures, equimarginal allocation, cross-axiological dominance, Martin–Pindyck non-separability | 10 / 0 |
| `ExpectedHarm/ParametricModels.lean` | Exact Beta/Gamma means & global modes, continuous Figure 1 divergence, calibrated Figure 2 hazard reversal | 17 / 9 |
| `ExpectedHarm/TailRisk.lean` | Full Rockafellar–Uryasev `CVaR_α` coherence axioms, VaR counterexample, Weitzman Dismal Theorem (Pareto, Lomax, floor) | 24 / 5 |
| `ExpectedHarm/Protocol.lean` | Exact-`ℚ` `4×3` validator, direct = Abel proof, discrete `CVaR_α`, all Appendix A totals & policy rankings | 19 / 0 |

Here are three verbatim excerpts from the verified codebase—no floating-point tolerances, no hand-waving:

**1. The exact twentyfold blind spot (`ExpectedHarm/ThresholdPathology.lean`):**

```lean
theorem prop1_twentyfold_blindspot :
    let q : ℝ := 5 / 100
    let sStar : ℝ := 90 / 100
    let lo := q * sStar
    let hi := (1 - q) * sStar + q
    lo = 45 / 1000 ∧ hi = 905 / 1000 ∧ hi / lo = 181 / 9 ∧ 20 < hi / lo := by
  norm_num
```

**2. Continuous Beta-mixture divergence at identical `p(doom)` (`ExpectedHarm/ParametricModels.lean`):**

```lean
theorem fig1_continuous_beta_mixture_divergence :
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
    3 * expectedHarm μA id < expectedHarm μB id := by
```

**3. Bayesian Gamma–Exponential mixture inducing Weitzman's Dismal Theorem (`ExpectedHarm/TailRisk.lean`):**

```lean
theorem weitzman_bayesian_dismal {a b γ : ℝ} (ha : 0 < a) (hb : 0 < b) (hγ : 0 < γ) :
    IsProbabilityMeasure (lomaxMeasure a b) ∧
    (∫⁻ L, ENNReal.ofReal (Real.exp (γ * L)) ∂(lomaxMeasure a b) = ⊤) ∧
    ¬ Integrable (fun L => Real.exp (γ * L)) (lomaxMeasure a b) := by
```

---

## 5. Hands-On: Auditing Survey Matrices with Exact Rational Arithmetic

Because `ExpectedHarm/Protocol.lean` stays free of heavy measure-theoretic imports, the companion executable `expected-harm-cli` compiles cleanly into a fast, exact-rational (`ℚ`) auditor supporting built-in Appendix A replay, JSON payloads (decimals, scientific notation, and `"p/q"` fraction strings), and CSV matrices:

```bash
export PATH="$HOME/.elan/bin:$PATH"
cd lean

# Build library + CLI
lake build

# Run built-in verified Appendix A ledger
lake exe expected-harm-cli

# Audit JSON or CSV fixtures (also accepts '-' or omitted path for stdin)
lake exe expected-harm-cli --json examples/appendix_a.json
cat examples/appendix_a.csv | lake exe expected-harm-cli --csv
```

Running it produces exact rational checks with zero floating-point drift (excerpt):

```text
Matrix monotonicity valid: true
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
  Ratio hi/lo: 181/9 (20.11x)
```

And if a submitted matrix violates `[0, 1]` bounds, temporal monotonicity, or severity monotonicity—or an axiology fails $0 \le S_1 \le S_2 \le S_3 \le S_4$—the CLI exits with code `1` and prints every exact cell violation to `stderr`.

---

## 6. Three Takeaways for AI Safety, Surveys, and Governance

1. **For researchers and forecasters:** Stop reporting bare percentages. Always report at least a discrete exceedance matrix $R(s_k, t_m)$ separated by outcome tier, time horizon, causal pathway, and whether the estimate is conditional on TAI.
2. **For survey designers:** Ask for multi-threshold risk curves rather than a single "doom" question. Even a $4 \times 3$ matrix unlocks exact Abel-checked $E[\text{Harm}]$, coherent $\text{CVaR}_\alpha$, and sensitivity audits across competing moral frameworks.
3. **For policymakers and funders:** Optimize net expected harm averted per benefit-adjusted dollar ($\Delta W$) and check for cross-axiological Pareto dominance—funding interventions that lower risk across *all* tiers regardless of philosophical disputes, while explicitly declaring any severity cap or consumption floor when reasoning about fat tails.

$p(\text{doom})$ can remain an informal conversational shorthand. But the moment real budgets, treaties, or research portfolios depend on the numbers, we owe the problem the same analytical rigor—and machine-checked clarity—that serious risk science expects everywhere else.

---

### Project Resources

- **Research Papers:** `paper.md` / `paper.pdf` (English), `paper_zh.md` / `paper_zh.pdf` (Simplified Chinese), `references.bib`
- **Reproducible Figures & Model Outputs:** `scripts/generate_figures.py`, `figures/fig{1,2,3}_*.{png,svg}`, `figures/fig{1,2,3}_*_zh.{png,svg}`, `figures/model_summary.json`
- **Lean 4 + Mathlib Formalization:** `lean/ExpectedHarm.lean`, `lean/ExpectedHarm/*.lean` (8 modules), `lean/README.md`
- **Exact-Rational Auditor CLI & Fixtures:** `lean/Main.lean`, `lean/examples/appendix_a.json`, `lean/examples/appendix_a.csv`

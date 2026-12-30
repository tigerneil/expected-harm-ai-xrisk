# From Probability to Expectation: Replacing $p(\text{Doom})$ with Expected Harm in AI Existential Risk Assessment

*Working Paper · December 28, 2026*

---

## Abstract

The informal metric $p(\text{doom})$—the subjective probability of existential catastrophe from advanced artificial intelligence—has become a pervasive shorthand in technical AI safety, philanthropy, media coverage, and policy debates. While useful as a conversational focal point, a single scalar probability is definitionally ambiguous, collapses heterogeneous catastrophic trajectories into an approximately binary event, remains silent on timing, and maps poorly onto resource allocation. This paper proposes replacing—or at minimum systematically supplementing—$p(\text{doom})$ with an expectation of harm, $E[\text{Harm}]$, which integrates a probability distribution over possible outcomes weighted by an explicit severity or disvalue function. We formalize discrete, continuous, and measure-theoretic versions of $E[\text{Harm}]$, unite time-indexed threshold risk curves with classical consequence-exceedance curves through a bivariate exceedance surface $R(s, t)$, and prove that $E[\text{Harm}]$ strictly generalizes $p(\text{doom})$ while recovering both near-term welfare benchmarks and longtermist tail-dominance results as special cases. Stylized numerical illustrations demonstrate how identical $p(\text{doom})$ figures can conceal more than threefold differences in expected harm and induce complete preference reversals across mitigation portfolios with different deployment lags. Addressing measurement challenges, deep structural uncertainty, and normative contestability, we argue that shifting discourse toward $E[\text{Harm}]$ and underlying risk curves does not eliminate subjectivity—it converts implicit, unexamined assumptions into auditable parameters aligned with standard risk-assessment practices in nuclear safety, climate economics, and biosecurity.

**Keywords:** AI existential risk; $p(\text{doom})$; expected harm; probabilistic risk assessment; risk curves; decision theory; AI governance; longtermism

---

## 1. Introduction

### 1.1 The Prevalence and Spread of $p(\text{doom})$ Estimates

Over the past several years, public and scholarly debates regarding advanced artificial intelligence have increasingly centered on a single summary statistic: $p(\text{doom})$, the subjective probability that AI development leads to human extinction or comparably permanent, severe disempowerment (Roose, 2023; Danish, 2026). Originating as an informal shorthand in online rationality and AI safety communities around 2009, the term entered mainstream discourse following rapid advances in frontier foundation models, high-profile warnings from Turing Award laureates and laboratory executives, and international governance summits (Roose, 2023; Bengio et al., 2025, 2026). In journalistic profiles, legislative hearings, and technical workshops alike, researchers and executives are routinely asked to state their "number"—as though a single percentage could summarize both scientific belief and policy urgency.

Empirical elicitations reveal both widespread non-zero concern and extraordinary dispersion. In the largest survey of published AI researchers to date, Grace et al. (2025; first posted 2024, $N = 2{,}778$, 15% response rate) found that respondents assigned a median probability of 5% (mean 9.0%, down from 14% in the 2022 wave) to "extremely bad" long-run outcomes of high-level machine intelligence (HLMI), such as human extinction. Across four differently framed items asking specifically about human extinction or permanent, severe disempowerment, medians were 5% or 10%, and between 37.8% and 51.4% of respondents assigned at least a 10% probability (with roughly one in ten assigning 25% or more). Notably, substantial concern persisted even among optimists: while 68.3% judged good outcomes from superhuman AI more likely than bad, 48% of those net optimists still assigned at least a 5% probability to extremely bad outcomes (Grace et al., 2025).

Structured forecasting tournaments produce markedly lower yet still widely dispersed figures. In the Existential Risk Persuasion Tournament (XPT) conducted by the Forecasting Research Institute in 2022 with 169 domain experts and superforecasters (Karger et al., 2023), the median AI domain expert estimated a 3.0% chance of AI-caused human extinction by 2100 (interquartile range: 0.25%–12%), whereas the median superforecaster estimated 0.38% (75th percentile: 1.0%, 25th percentile near zero)—a gap exceeding two orders of magnitude between the upper quartile of domain experts and the lower quartile of general forecasters (Narayanan & Kapoor, 2026). Individual public statements span an even wider chasm, ranging from under 0.01% to above 99.9% (Table 1; Danish, 2026).

**Table 1.** *Selected empirical survey aggregates and public $p(\text{doom})$ estimates, illustrating dispersion across speakers, event definitions, and time horizons.*

| Source / Speaker | Role / Sample | Reported Value | Stated Outcome Definition & Horizon | Source Basis |
| :--- | :--- | :---: | :--- | :--- |
| Yann LeCun (2024) | Turing Award laureate; Meta / AMI Labs | $<0.01\%$ | AI doom "less likely than an asteroid strike" (unbounded/implicit) | Public statement (via Danish, 2026) |
| XPT Superforecasters (2022) | Structured forecasting tournament | 0.38% med. (75th: 1%) | AI-caused human extinction by 2100 | Karger et al. (2023); Narayanan & Kapoor (2026) |
| XPT AI Experts (2022) | Structured forecasting tournament | 3.0% med. (IQR: 0.25%–12%) | AI-caused human extinction by 2100 | Karger et al. (2023); Narayanan & Kapoor (2026) |
| AI Authors Survey (2023) | $N = 2{,}778$ published AI researchers | 5% med. (mean 9.0%) | "Extremely bad" HLMI outcome (e.g., extinction); 5–10% med. on framed items | Grace et al. (2025) |
| Toby Ord (2020/2023) | Philosopher, Oxford University | 10% | Existential catastrophe from unaligned AI this century (~100 yr) | Ord (2020); Ord (2024) |
| Geoffrey Hinton (2024) | Nobel laureate; Univ. of Toronto | 10%–20% | Extinction or loss of control within ~30 years | Public interview (via Danish, 2026) |
| Yoshua Bengio (2023) | Turing Award laureate; Mila / LawZero | ~20% | Catastrophic outcome (combining HLMI & misuse/misalignment odds) | Public interview (via Danish, 2026) |
| Dario Amodei (2025) | CEO, Anthropic | 10%–25% | Things go "really, really badly" (broader than extinction) | Public interview (via Danish, 2026) |
| Paul Christiano (2023) | Former OpenAI alignment lead | ~50% (10%–20% takeover) | Irreversible loss of future within ~10 yr of powerful AI; 10–20% takeover | Public post/interview (via Danish, 2026) |
| Eliezer Yudkowsky (2023) | Founder, MIRI | $>95\%$ | Human extinction from unaligned superintelligence | Public statements (via Danish, 2026) |
| Roman Yampolskiy (2024) | Computer scientist, Univ. of Louisville | $>99.9\%$ | Catastrophic failure / doom over the next 100 years | Public statement (via Danish, 2026) |

*Note:* Entries compiled from peer-reviewed surveys, forecasting reports, and secondary compilations of dated public statements (Danish, 2026). As Section 2.3 analyzes, the values in column 3 are not measurements of a common event and should not be averaged or directly ranked without normalizing their definitions and horizons.

### 1.2 Emerging Critiques and the Case for Expected Harm

This vast dispersion—and the rhetorical prominence of raw probabilities—has provoked sharp methodological criticism from both inside and outside the AI safety community. Critics including Stephen Casper have noted in public statements and interviews that raw $p(\text{doom})$ figures lack a strong empirical or evidentiary foundation, that the referent of "doom" is poorly specified, that estimates shift dramatically with the chosen time horizon, and that a single probability offers minimal guidance for prioritizing concrete technical or governance interventions because it omits *when* and *how* harms materialize (Casper, 2024–2026; see also King, 2024; Roose, 2023). Narayanan and Kapoor (2026) similarly argue that existential risk probabilities suffer from both an absent historical reference class (blocking inductive calibration) and the lack of a validated causal theory (blocking deductive derivation), risking "pseudo-quantification" when treated by policymakers as objective measurements. In parallel, scholars of intelligence analysis and national security decision-making emphasize that communicating bare event probabilities without distinguishing analytic confidence, evidentiary basis, and disagreement ranges misleads decision-makers (Friedman & Zeckhauser, 2012, 2018).

As a pragmatic alternative to raw $p(\text{doom})$, Casper has advocated reporting *risk curves* indexed to explicit harm thresholds and dates—for example, estimating the cumulative probability that AI-triggered events kill more than 90% of the human population by successive future years (Casper, 2024–2026). This recommendation echoes a half-century tradition in probabilistic risk assessment (PRA), where engineers and safety regulators abandoned single failure probabilities in favor of consequence-exceedance curves (Farmer, 1967; USNRC, 1975; Kaplan & Garrick, 1981).

Yet risk curves, while vastly more informative than scalar thresholds, stop one step short of a decision-theoretic summary metric when policymakers must allocate finite budgets, research talent, or regulatory stringency across competing interventions. This paper proposes completing that bridge by replacing—or systematically supplementing—$p(\text{doom})$ with an *expectation of harm*, $E[\text{Harm}]$, formed by integrating a probability distribution over graded outcomes weighted by an explicit severity or disvalue function. Crucially, this shift does not introduce foreign decision-theoretic machinery into AI safety. Much of the existing philosophical and economic literature on existential risk—from Bostrom (2013) and Ord (2020) to Jones (2024, 2025) and Growiec and Prettner (2026)—already relies on expected-value reasoning to explain why modest probabilities of extreme loss can justify large mitigation investments. Replacing $p(\text{doom})$ with $E[\text{Harm}]$ makes that underlying logic explicit, mathematically coherent, and comparable across risks and interventions.

### 1.3 Contributions and Paper Structure

This paper makes four contributions. First, it provides a systematic taxonomy and formal diagnosis of the structural pathologies of $p(\text{doom})$ (Section 2), establishing an equivalence pathology for threshold metrics and disentangling four hidden degrees of freedom that contaminate comparisons across speakers. Second, it formalizes $E[\text{Harm}]$ across discrete, continuous, mixed, and dynamic settings (Section 3), unifying Casper's time-indexed threshold curves with Kaplan–Garrick consequence-exceedance curves via a bivariate exceedance surface $R(s, t)$, proving a generalization and longtermist-limit proposition, and embedding second-order epistemic uncertainty and multi-risk portfolio allocation. Third, it illustrates the operational advantages of $E[\text{Harm}]$ using two reproducible stylized models—demonstrating a $3.22\times$ divergence in expected harm at identical $p(\text{doom}) = 5\%$ and a complete ranking reversal between near-term governance and long-horizon alignment at identical $p(\text{doom}) = 10\%$—and benchmarks AI risk metrics against nuclear, climate, and pandemic risk science (Section 4). Fourth, it candidly examines normative subjectivity, fat-tailed structural uncertainty, and elicitation design (Section 5), positions the proposal relative to longtermism, macroeconomics, and frontier governance (Section 6), and provides a worked operational protocol translating a discrete 4-tier $\times$ 3-horizon survey matrix into $E[\text{Harm}]$ under competing axiologies (Appendix A).

---

## 2. Limitations of $p(\text{Doom})$

Although "probability of doom" functions as an accessible shorthand in informal conversation, its mathematical form—a single scalar $\Pr(E) \in [0, 1]$ attached to an ambiguously defined indicator event $E$—induces three interlocking analytical failures: binary collapse of severity, temporal silence, and cross-speaker non-comparability.

### 2.1 Binary Collapse and Outcome Gradation

Treating catastrophe as an approximately binary event forces an analyst to draw a single dividing line $s^*$ across a richly structured continuum of adverse futures. Yet plausible downside trajectories from advanced AI differ profoundly in scale, reversibility, and moral character:

1. **Acute, recoverable global shocks and decimation.** AI-enabled cyberattacks on critical infrastructure, engineered biological outbreaks, or escalated conventional and nuclear conflicts could inflict catastrophic near-term casualties—for instance, the 10% ("decimation") or 25% global population loss heuristics proposed by Kemp et al. (2022)—without extinguishing humanity or permanently arresting civilization.
2. **Protracted stagnation and institutional lock-in.** Rather than causing sudden mortality, advanced AI could entrench totalitarian surveillance, severe economic concentration, or permanent ideological homogeneity, producing a mediocre or low-value human trajectory persisting indefinitely (Bostrom, 2002, 2013; MacAskill, 2022).
3. **Gradual disempowerment.** Humans could survive biologically while progressively losing practical influence over economic, cultural, and political systems through incremental competitive delegation to autonomous systems—an outcome requiring neither sudden capability jumps nor overtly malicious intent (Kulveit et al., 2025).
4. **Human extinction and irreversible collapse.** Full annihilation of *Homo sapiens* or an unrecoverable collapse of the biosphere eliminates all subsequent human experience and potential.
5. **Negative-value outcomes (suffering risks).** Some philosophical frameworks distinguish trajectories worse than non-existence—for example, scenarios involving extreme, persistent suffering of biological or digital moral patients—from mere forfeiture of positive potential (Bostrom, 2013).

A binary threshold probability cannot distinguish among these states above *or* below the cutoff. This defect can be stated formally.

**Proposition 1 (Equivalence Pathology of Threshold Metrics).** *Let $\mathcal{P}$ be the space of probability distributions over normalized harm severity $S \in [0, 1]$ (with $S = 0$ representing no harm relative to baseline and $S = 1$ representing maximal harm), and let $M_{s^*}(P) = P(S \ge s^*)$ denote a threshold metric for fixed cutoff $s^* \in (0, 1)$. Then for any fixed value $q = M_{s^*}(P) \in (0, 1)$, the expected harm $E_P[S]$ over the equivalence class $\{P \in \mathcal{P} : P(S \ge s^*) = q\}$ spans the entire open-closed range*

$$
q s^* \le E_P[S] \le (1 - q) s^* + q \quad \text{(strictly below the upper bound if } P \text{ has no point mass at } s^*\text{)}.
$$

*Proof.* The lower bound is attained by placing mass $1 - q$ at $S = 0$ and mass $q$ at $S = s^*$, yielding $E[S] = q s^*$. Approaching the upper bound from below, place mass $1 - q$ at $S = s^* - \varepsilon$ for arbitrarily small $\varepsilon > 0$ and mass $q$ at $S = 1$, yielding $E[S] = (1 - q)(s^* - \varepsilon) + q \to s^* + q(1 - s^*)$. $\square$

The magnitude of this blind spot is striking. At the survey-median value $q = p(\text{doom}) = 0.05$ and a high threshold $s^* = 0.90$, Proposition 1 implies that $E_P[S]$ can lie anywhere between $0.045$ and $0.905$—a **twentyfold range**—depending solely on how probability mass is distributed below and above the threshold. Even if an analyst restricts attention exclusively to the 95% "non-doom" regime, a future with near-zero intermediate harm and a future burdened by high odds of severe decimation or partial lock-in receive identical $p(\text{doom})$ scores. Conversely, above $s^*$, an event destroying 90% of value and an event representing complete extinction (or worse) are scored identically. As Kaplan and Garrick (1981) warned in nuclear risk analysis, collapsing an entire consequence distribution into a single indicator number systematically discards the shape of risk that distinguishes manageable crises from civilizational dead ends.

### 2.2 Temporal Silence and Prioritization Failure

Second, $p(\text{doom})$ is structurally silent on *timing*. Two experts who agree that cumulative existential risk by 2100 equals 10% may hold radically incompatible beliefs about the underlying hazard profile: one may anticipate a sharp surge in risk during the 2030s driven by rapid agentic deployment and competitive racing (Hendrycks et al., 2023), while another may anticipate negligible acute risk before 2050 followed by slow, compounding institutional erosion toward 2080 (Kulveit et al., 2025).

Ignoring the timing of risk breaks resource allocation for four distinct reasons:

1. **Intervention lead times and durability.** Policy instruments differ sharply in activation lag $\delta_a$ and persistence. Incident-reporting mandates, compute-threshold evaluations, and deployment kill-switches can be fielded within 1–3 years, whereas foundational interpretability guarantees, formally verified architectures, and enforceable international arms-control treaties may require 10–20 years to mature. When risk is front-loaded, a slow-maturing optimal safeguard arrives too late; when risk is back-loaded, a temporary near-term patch expires before the hazard peaks.
2. **Cumulative versus per-period risk distortion.** Thorstad (2023) demonstrates that framing existential risk as a *cumulative* probability over long horizons conflates modest per-period hazards with high cumulative failure probabilities and obscures the *per-century* or *annual* hazard reductions that feasible contemporary policies can actually achieve. An intervention that cuts annual hazard rate $h(t)$ by 20% over a single decade yields very different absolute cumulative reductions depending on both baseline $h(t)$ and the survival trajectory over subsequent centuries.
3. **Competing background hazards.** Risk reductions from addressing AI-specific failure modes interact multiplicatively with unaltered background risks (such as nuclear escalation, engineered pandemics, or natural catastrophes). Because an existential catastrophe can occur at most once, saving humanity from AI risk in year $t$ preserves only the survival probability against non-AI risks over $[t, \infty)$ (Thorstad, 2023; Jones, 2025).
4. **Endogenous wealth, learning, and "time of perils" dynamics.** Macroeconomic analyses of existential risk show that optimal mitigation timing depends on whether economic growth outpaces risk accumulation (Trammell & Aschenbrenner, 2026) and on the option value of delaying irreversible deployments while scientific knowledge accumulates (Jones, 2024). A timeless scalar $p(\text{doom})$ erases all state-dependence of the decision problem.

### 2.3 Definitional, Conditional, and Horizon Ambiguity

Third, because $p(\text{doom})$ lacks a standardized specification protocol, different speakers routinely answer fundamentally different questions while using the same symbol. This variation spans at least four hidden degrees of freedom (summarized in Table 2).

**Table 2.** *Four hidden degrees of freedom concealed by scalar $p(\text{doom})$ statements.*

| Hidden Dimension | Common Variant A | Common Variant B | Analytical Effect on Reported Number |
| :--- | :--- | :--- | :--- |
| **1. Outcome Scope** | Strict human extinction ($\ge 99\%$–$100\%$ mortality) | Permanent disempowerment, lock-in, or "things go really badly" | Broadening scope strictly increases probability (often $2\times$–$5\times$) and mixes unlike severities. |
| **2. Causal Pathway** | Autonomous misaligned power-seeking AI ("rogue AI") | Any AI-accelerated catastrophe (bio/cyber misuse, war, systemic drift) | Multi-pathway aggregates exceed single-pathway estimates; obscures targeted remedies. |
| **3. Conditioning Event** | Unconditional (includes probability AGI/ASI is never built) | Conditional on achieving AGI/HLMI or transformative AI (TAI) | By Bayes' rule, $P(\text{doom}) = P(\text{TAI}) \cdot P(\text{doom} \mid \text{TAI})$; conflating them creates spurious disagreement. |
| **4. Time Horizon & Policy** | Near-term fixed window (10–30 yr), status-quo or *expected* intervention | Century / unbounded horizon (100 yr+), fixed current policy | Longer horizons accumulate hazard; assumptions about future regulatory response flip estimates endogenously. |

Empirical evidence directly reflects these confounds. In Carlsmith's (2022) explicit decomposition of existential risk from misaligned power-seeking AI by 2070, multiplying distinct conditional premises yields roughly 5% (later updated upward by the author), making explicit which link in the causal chain drives disagreement. By contrast, public statements compiled in Table 1 routinely omit whether the quoted value is conditional on AGI arriving, whether it covers human extinction or broader catastrophic disruption, whether it assumes baseline governance or endogenous society-wide adaptation, and over which calendar interval it runs. Two speakers quoting "20%"—one meaning 20% unconditional probability of human extinction by 2100, the other meaning 20% conditional probability of severe irreversible loss within a decade of building transformative AI—are not in agreement. Conversely, two researchers holding identical beliefs about the physical world can report values separated by an order of magnitude simply because one conditions on AGI and adopts a century horizon while the other does not (Grace et al., 2025; Danish, 2026).

---

## 3. Formalizing Expectation of Harm

Replacing $p(\text{doom})$ with an expectation of harm requires moving from an unspecified scalar event probability to a structured triple: an outcome space, a probability measure (ideally resolved over time and causal pathways), and an explicit severity or disvalue function defined relative to a transparent baseline.

### 3.1 Discrete, Continuous, and Measure-Theoretic Formulations

Let outcomes (world states or civilizational trajectories) be indexed by $i \in \mathcal{I}$, each occurring with probability $P_i \ge 0$ ($\sum_i P_i = 1$) and carrying an associated severity or disvalue $S_i$ measured relative to a specified reference baseline $V_0$:

$$
S_i = V_0 - V_i.
$$

Under this convention, $S_i > 0$ denotes net harm (loss relative to baseline), $S_i = 0$ denotes neutrality, and $S_i < 0$ allows representation of net upside benefits when evaluating full transformative-AI distributions (Cotton-Barratt & Ord, 2015). For the discrete outcome space, the expectation of harm is:

$$
E[\text{Harm}] = \sum_{i \in \mathcal{I}} S_i \, P_i. \tag{1}
$$

Equivalently, when harm severity is represented as a continuous random variable $S$ with probability density function $p(s)$ over support $\mathcal{S} \subseteq \mathbb{R}$,

$$
E[\text{Harm}] = \int_{\mathcal{S}} s \, p(s) \, ds. \tag{2}
$$

Because realistic AI risk distributions combine continuous variation across intermediate harms (economic shocks, mortality tolls, partial erosion of autonomy) with discrete atoms (point masses at $s = 0$ for benign/contained outcomes and at $s = S_{\max}$ for human extinction), the mathematically cleanest unifying representation is the Lebesgue–Stieltjes integral with respect to the cumulative distribution function $F(s) = \Pr(S \le s)$:

$$
E[\text{Harm}] = \int_{\mathcal{S}} s \, dF(s) = \sum_{j \in \mathcal{A}} s_j \, \Delta F(s_j) + \int_{\mathcal{S} \setminus \mathcal{A}} s \, f_{\text{ac}}(s) \, ds, \tag{3}
$$

where $\mathcal{A}$ indexes any discrete point-mass outcomes with jumps $\Delta F(s_j) = F(s_j) - F(s_j^-)$, and $f_{\text{ac}}(s)$ is the absolutely continuous density component. Note that when restricting attention strictly to *downside* harm—$S^+ = \max(0, V_0 - V)$—Equation (3) measures expected gross harm (semideviation-like downside risk), whereas retaining negative values yields the full net negative expected value $-E[V - V_0]$. Distinguishing gross downside harm from net expected value prevents severe catastrophic losses from being silently offset in summary reporting against uncertain utopian upside ("existential hope"; Cotton-Barratt & Ord, 2015), while still allowing both sides of the distribution to enter policy cost–benefit analysis symmetrically (Jones, 2024; Growiec & Prettner, 2026).

Specifying the reference baseline $V_0$ is itself analytically consequential. At least three baselines appear in the literature:

- **Status-quo continuation ($V_0^{\text{SQ}}$):** continuation of current population, living standards, and institutional quality without major shocks or gains.
- **Counterfactual non-AI trajectory ($V_0^{\neg \text{AI}}$):** expected trajectory of humanity given technological progress *other* than frontier AI (including baseline nuclear, pandemic, and climate risks).
- **Full long-term potential ($V_0^{\text{pot}}$):** the value of an optimally flourished civilization (e.g., Bostrom, 2013; Ord, 2020), under which even modest stagnation registers as large foregone value.

Because changing $V_0$ shifts $E[\text{Harm}]$ additively by $\Delta V_0$ (for fixed $V_i$), every published expected-harm figure should explicitly declare its baseline. Crucially, *differences* between policy options $a$ and $a'$—$\Delta E[\text{Harm}](a, a') = E[V(a) - V(a')]$—are invariant to constant shifts in $V_0$, preserving decision rankings.

### 3.2 Severity Units and Axiological Recovery

The severity function $S: \Omega \to \mathbb{R}$ translates physical and institutional outcomes into decision-relevant units. Four canonical unit families span the empirical and philosophical literature:

1. **Direct fatalities ($S^{\text{mort}}$):** number of premature deaths (or fraction of global population killed), providing direct comparability with natural disasters, armed conflicts, and historical pandemics.
2. **Health-adjusted welfare and monetary valuation ($S^{\text{QALY}}, S^{\text{VSL}}$):** quality-adjusted life-years (QALYs) lost, or monetized damages using standard Value of a Statistical Life (VSL) benchmarks (e.g., U.S. regulatory figures on the order of \$10 million per statistical life; Jones, 2025) combined with GDP/capital losses.
3. **Fraction of long-term potential foregone ($S^{\phi} \in [0, 1]$):** dimensionless loss fraction $\phi(\omega) = (V_0^{\text{pot}} - V(\omega)) / V_0^{\text{pot}}$, enabling unit-free comparison between extinction ($\phi = 1$), permanent suboptimal lock-in ($0 < \phi < 1$), and recoverable shocks ($\phi \ll 1$; Cotton-Barratt & Ord, 2015).
4. **Concave / risk-averse welfare loss ($S^{u}$):** utility loss under constant relative risk aversion (CRRA), $u(c) = c^{1-\eta}/(1-\eta)$ with $\eta > 1$, or catastrophe-averse weighting that penalizes correlated mass losses more steeply than equivalent sums of independent individual losses (Martin & Pindyck, 2015; Weitzman, 2009).

A central virtue of this formalism is that it neither forces nor precludes longtermism; rather, it nests both binary threshold metrics and standard longtermist conclusions as limiting cases.

**Proposition 2 (Generalization and Limiting Behavior).** *Consider a severity function $S: [0, 1] \to [0, \infty)$ over normalized harm $s$, with outcomes partitioned into negligible harm ($s \approx 0$), intermediate non-existential harms $\mathcal{I}_{\text{int}}$ carrying aggregate probability $P_{\text{int}}$ and conditional mean severity $\bar{S}_{\text{int}}$, and near-total existential loss $\mathcal{I}_{\text{ext}}$ carrying probability $P_{\text{ext}}$ and severity $S_{\text{ext}}$. Then:*

1. **Recovery of $p(\text{doom})$:** *If $S(s) = \mathbb{I}(s \ge s^*)$, then $E[\text{Harm}] = \Pr(S \ge s^*) = p(\text{doom})$.*
2. **Longtermist tail dominance:** *Decompose $E[\text{Harm}] = P_{\text{ext}} S_{\text{ext}} + P_{\text{int}} \bar{S}_{\text{int}}$. Whenever $P_{\text{ext}} S_{\text{ext}} / (P_{\text{int}} \bar{S}_{\text{int}}) \gg 1$—for instance, when totalist aggregation over future generations implies $S_{\text{ext}} / \bar{S}_{\text{int}} \gtrsim 10^6$ while $P_{\text{ext}} / P_{\text{int}} \gtrsim 10^{-2}$—expected harm converges asymptotically to $P_{\text{ext}} S_{\text{ext}}$, recovering the canonical longtermist result (Bostrom, 2013; Ord, 2020) that even small probabilities of total loss dominate expectation.*
3. **Intermediate-harm dominance:** *Conversely, whenever $P_{\text{int}} \bar{S}_{\text{int}} \gtrsim P_{\text{ext}} S_{\text{ext}}$—as under near-term mortality baselines, high time-discount rates, or elevated probabilities of severe lock-in and decimation—$E[\text{Harm}]$ automatically weights intermediate outcomes proportionally without altering the mathematical definition of risk.*

*Proof.* Statement (1) holds by definition of the expectation of an indicator random variable. Statements (2) and (3) follow immediately from the law of total expectation applied to the disjoint partition $\{\mathcal{I}_0, \mathcal{I}_{\text{int}}, \mathcal{I}_{\text{ext}}\}$ with $S \approx 0$ on $\mathcal{I}_0$: $E[\text{Harm}] = P_{\text{ext}} S_{\text{ext}}(1 + \rho)$ where $\rho = (P_{\text{int}} \bar{S}_{\text{int}}) / (P_{\text{ext}} S_{\text{ext}})$. As $\rho \to 0$, $E[\text{Harm}] / (P_{\text{ext}} S_{\text{ext}}) \to 1$; when $\rho \ge 1$, intermediate harms account for at least half of expected harm. $\square$

Proposition 2 highlights why adopting $E[\text{Harm}]$ resolves a persistent source of cross-camp talking past one another. $p(\text{doom})$ implicitly embeds the step-function axiology $S(s) = \mathbb{I}(s \ge s^*)$, which assigns zero marginal weight to saving millions of lives below $s^*$ and zero marginal weight to reducing harm above $s^*$. By making $S$ an explicit argument, $E[\text{Harm}]$ allows near-termists, governance pragmatists, economists, and longtermists to share identical probabilistic risk representations while disagreeing transparently about $S$.

### 3.3 Risk Curves, Exceedance Surfaces, and Dynamic Integration

Two distinct traditions use the phrase "risk curve." In classical engineering PRA (Farmer, 1967; USNRC, 1975; Kaplan & Garrick, 1981), an $F\text{--}N$ or *consequence-exceedance curve* plots, for a fixed horizon $T$, the probability (or annual frequency) of suffering harm of *at least* magnitude $s$: $s \mapsto R(s, T)$. In AI safety commentary, Casper (2024–2026) proposes a *time-indexed threshold risk curve* plotting, for a fixed severity threshold $s_k$ (e.g., $>90\%$ human mortality), the cumulative probability that harm exceeds $s_k$ by successive calendar dates $t$: $t \mapsto R(s_k, t)$.

These two curves are orthogonal cross-sections of a single **bivariate exceedance surface** defined over severity and time:

$$
R(s, t) = \Pr\!\left(\max_{0 \le u \le t} H(u) \ge s\right) = \Pr(\tau_s \le t), \tag{4}
$$

where $H(u) \ge 0$ is cumulative (or peak-irreversible) AI-triggered harm realized by time $u$, and $\tau_s = \inf\{u \ge 0 : H(u) \ge s\}$ is the first-passage time across severity threshold $s$. By construction, $R(s, t)$ is monotonically non-increasing in $s$ and monotonically non-decreasing in $t$, with boundary condition $R(0, t) = 1$.

For any non-negative severity random variable at fixed horizon $T$, the **tail-integral identity** (Darth Vader / Fubini–Tonelli theorem) directly converts the severity exceedance curve into expected harm:

$$
E[\text{Harm}(T)] = \int_0^{\infty} R(s, T) \, ds, \tag{5}
$$

and for a finite discrete set of ordered thresholds $0 = s_0 < s_1 < \dots < s_K$ with associated severity values $0 = S_0 \le S_1 \le \dots \le S_K$, Abel summation (summation by parts) yields the exact discrete counterpart:

$$
E[\text{Harm}(T)] = \sum_{k=1}^{K} \left(S_k - S_{k-1}\right) R(s_k, T) = \sum_{k=1}^{K} S_k \, \big[R(s_k, T) - R(s_{k+1}, T)\big], \tag{6}
$$

with $R(s_{K+1}, T) \equiv 0$. Equation (6) is immediately operational: survey designers can elicit threshold exceedance probabilities $R(s_k, T)$ directly—exactly as Casper recommends—and analysts can subsequently integrate them into $E[\text{Harm}(T)]$ for any monotonically non-decreasing severity schedule $\{S_k\}$.

Incorporating temporal dynamics yields the instantaneous **hazard rate** at threshold $s$,

$$
h_s(t) = -\frac{\partial}{\partial t} \ln\big(1 - R(s, t)\big) = \frac{f_{\tau_s}(t)}{1 - R(s, t)}, \tag{7}
$$

so that $R(s, t) = 1 - \exp\!\left(-\int_0^t h_s(u)\,du\right)$. For time-sensitive policy valuation over horizon $[0, T]$, incorporating a pure/social discount factor $e^{-rt}$ (set $r = 0$ for strict time-neutrality) and an independent competing background-hazard survival probability $Q_{\text{bg}}(t) = \exp\!\left(-\int_0^t h_{\text{bg}}(u)\,du\right)$ gives the **time-weighted expected harm**:

$$
E_r[\text{Harm}] = \int_0^{\infty} \int_0^{T} e^{-rt} \, Q_{\text{bg}}(t) \, \frac{\partial R(s, t)}{\partial t} \, dt \, ds. \tag{8}
$$

Note how Equation (8) integrates three structural elements absent from $p(\text{doom})$: (i) graded severity (outer integral over $s$), (ii) explicit temporal profile of onset risk (inner integral over $\partial R / \partial t$), and (iii) competing background risks ($Q_{\text{bg}}(t)$; Thorstad, 2023; Jones, 2025).

Three further extensions strengthen operational rigor:

- **Causal pathway decomposition.** When total AI harm arises from $M$ mutually exclusive primary failure modes (or additive non-overlapping pathways such as misalignment takeover, biosecurity misuse, cyber-infrastructure collapse, and gradual disempowerment; Hendrycks et al., 2023), linearity of expectation yields $E[\text{Harm}] = \sum_{m=1}^{M} E[\text{Harm}_m]$ (for overlapping hazards, inclusion–exclusion or competing-risks hazard summation $h_{\text{tot}}(t) = \sum_m h_m(t)$ prevents double counting).
- **Second-order epistemic uncertainty.** Following Kaplan and Garrick's (1981) "level-2" definition of risk—a *family* of risk curves expressing incomplete knowledge—let $\theta$ parameterize structural model uncertainty (e.g., alignment difficulty, takeoff speed, governance effectiveness) with epistemic distribution $\pi(\theta)$. The predictive expectation is the hierarchical integral $\mathbb{E}_\pi\!\left[\int s \, dF_\theta(s)\right]$, which is mathematically identical to integrating over the Bayesian predictive mixture—*provided* one reports epistemic dispersion (e.g., 10th–90th percentile credible bands on $R(s, t)$ and $E[\text{Harm}_\theta]$) alongside the mean so that high-variance ignorance is never disguised as narrow precision.
- **Tail-dispersion summaries.** Because expected value alone equates a 100% chance of loss 1 with a 1% chance of loss 100 (Kaplan & Garrick, 1981), reporting Conditional Value at Risk ($\text{CVaR}_\alpha = \frac{1}{1-\alpha}\int_\alpha^1 F^{-1}(p)\,dp$) alongside $E[\text{Harm}]$ and the underlying exceedance curve preserves sensitivity to extreme tail shape when risk aversion or ambiguity aversion is normatively warranted.

### 3.4 Decision-Theoretic Resource Allocation

In standard subjective expected utility theory (von Neumann & Morgenstern, 1944; Savage, 1954), the objective of risk governance is not to minimize $p(\text{doom})$ in isolation, but to select a portfolio of interventions $a \in \mathcal{A}$ maximizing net expected welfare relative to status quo $a_0$:

$$
\Delta W(a) = \underbrace{\big(E[\text{Harm} \mid a_0] - E[\text{Harm} \mid a]\big)}_{\Delta E[\text{Harm}](a)} - C(a) - \Delta B(a), \tag{9}
$$

where $C(a)$ denotes direct economic, institutional, and liberty costs of intervention $a$, and $\Delta B(a)$ captures any foregone positive benefits (e.g., delayed medical or productivity gains from restricting AI deployment; Jones, 2024). Differentiating Equation (9) with respect to continuous spending $x_j$ on intervention $j$ yields the familiar equimarginal allocation rule: at an interior optimum, every funded risk-reduction measure should equalize its marginal expected harm averted per unit cost (adjusted for marginal foregone benefits),

$$
\frac{-\partial E[\text{Harm}]/\partial x_j}{1 + \partial B/\partial x_j} = \lambda \quad \forall j \text{ with } x_j > 0.
$$

Importantly, when society faces *multiple* interdependent catastrophic hazards—say AI risk, engineered pandemics, nuclear conflict, and extreme climate change—Martin and Pindyck (2015) demonstrate that naive standalone cost–benefit rules break down because averting one hazard alters the marginal value of averting others ("benefits add, but costs multiply" in multiplicative-loss CRRA models). Because $E[\text{Harm}]$ operates directly in additive welfare or utility-loss units inside a joint competing-risks framework, it accommodates such portfolio interdependence seamlessly, whereas comparing separate scalar probabilities ($p(\text{doom}_{\text{AI}})$ vs. $p(\text{nuclear})$ vs. $p(\text{bio})$) cannot even formulate the correct trade-off.

---

## 4. Advantages

### 4.1 Outcome Gradation

The first practical advantage of $E[\text{Harm}]$ is restoring visibility to intermediate catastrophes and non-extinction lock-in trajectories. Figure 1 illustrates this mathematically using two stylized continuous severity distributions over normalized harm $s \in [0, 1]$ (where $s^* = 0.90$ represents the binary "doom" threshold, and both profiles are constructed analytically so that $R_A(0.90) = R_B(0.90) = 0.050000$—an identical $p(\text{doom}) = 5.0\%$ matching the AI researcher survey median of Grace et al., 2025).

![Identical p(doom) vs. divergent expected harm](figures/fig1_severity_gradation.png)

**Figure 1.** *Stylized illustration of severity-gradation blindness in binary threshold metrics. (a) Two normalized harm density profiles—Profile A (bimodal tail-concentrated: 87% near-zero beta component, 8% moderate shock component, 5% catastrophic tail on $[0.90, 1.0]$) and Profile B (heavy intermediate and lock-in profile: 42% near-zero, 38% decimation/shock component, 15% severe lock-in component, and the identical 5% catastrophic tail). Inset zooms into $s \ge 0.20$. (b) Corresponding exceedance risk curves $R(s) = \Pr(S \ge s)$ intersecting exactly at $(0.90, 0.05)$. Shaded areas equal expected harm via the tail-integral identity (Equation 5): $E[\text{Harm}]_A = 0.101$ versus $E[\text{Harm}]_B = 0.326$, a $3.22\times$ divergence completely invisible to $p(\text{doom})$. Model is an analytical illustration, not an empirical forecast.*

In Figure 1, the common catastrophic tail above $s^* = 0.90$ has conditional mean $0.968$ and contributes exactly $0.0484$ to expected harm under both profiles. Below $s^*$, however, the two risk landscapes differ fundamentally: Profile A assigns only $5.9\%$ probability to $[0.20, 0.90)$ and $0.7\%$ to $[0.50, 0.90)$, whereas Profile B assigns $50.6\%$ probability to $[0.20, 0.90)$ and $24.4\%$ to $[0.50, 0.90)$ (reflecting elevated risks of severe regional/global disruption, economic collapse, or persistent authoritarian lock-in). Integrating the exceedance curves via Equation (5) yields exact expected harms of $E[\text{Harm}]_A = 0.1012$ and $E[\text{Harm}]_B = 0.3259$—an absolute gap of $0.2247$ and a **$3.22\times$ ratio**. Under $p(\text{doom})$, a society facing Profile B appears no more endangered than one facing Profile A, misallocating both disaster-resilience spending and governance attention directed at preventing intermediate catastrophes or gradual disempowerment.

### 4.2 Temporal Resolution and Dynamic Prioritization

The second advantage is making risk *timing* explicit, enabling rational allocation between fast-deploying governance tools and slow-maturing foundational research. Figure 2 illustrates this using two stylized cumulative exceedance curves $R(s^*, t)$ over $t \in [2025, 2100]$ calibrated to reach the **exact same** end-of-century cumulative probability $R(s^*, 2100) = 10.0\%$ (matching Ord's 2020 point estimate for unaligned AI this century).

![Temporal risk curves, hazard profiles, and intervention preference reversal](figures/fig2_temporal_risk_curves.png)

**Figure 2.** *Stylized illustration of temporal silence and intervention preference reversal at fixed cumulative $p(\text{doom}) = 10.0\%$. (a) Cumulative exceedance curves $R(s^*, t)$ for Trajectory 1 (front-loaded acute hazard, Gamma shape peaking in 2037) and Trajectory 2 (back-loaded gradual accumulation, Beta shape peaking in 2080), diverging sharply by 2050 ($8.9\%$ vs. $0.5\%$) before converging identically to $10.0\%$ in 2100. (b) Underlying instantaneous hazard rates $h_1(t), h_2(t)$ (per 1,000 $\text{yr}^{-1}$) overlaid with active windows of Intervention I (rapid governance/evaluation safeguards, active 2027–2047, $-30\%$ hazard) and Intervention II (foundational alignment/global treaty regime, active 2040–2100, $-45\%$ hazard). (c) Resulting absolute cumulative risk averted $\Delta R(s^*, 2100)$ in percentage points (pp): Intervention I dominates on Trajectory 1 ($2.35$ vs. $2.06$ pp), whereas Intervention II dominates overwhelmingly on Trajectory 2 ($4.34$ vs. $0.08$ pp). Model is an analytical illustration, not an empirical forecast.*

Three results emerge from Figure 2. First, identical $p(\text{doom})$ masks an **eighteenfold mid-century gap**: by 2050, cumulative risk reaches $8.93\%$ on Trajectory 1 versus just $0.48\%$ on Trajectory 2 (and $2.41\%$ vs. $0.01\%$ by 2035). Second, evaluating two stylized interventions produces a **complete preference reversal**:

- On **Trajectory 1** (front-loaded acute risk, peaking in 2037), Intervention I (rapid governance, lag 2 yr, $-30\%$ hazard over 2027–2047) reduces cumulative risk to $7.65\%$ (**$2.35$ pp averted**, $23.5\%$ relative cut), outperforming Intervention II (foundational alignment/treaty, lag 15 yr, $-45\%$ hazard over 2040–2100), which reduces risk to $7.94\%$ (**$2.06$ pp averted**, $20.6\%$ relative cut). Adding a modest $2\%/\text{yr}$ social discount rate widens Intervention I's advantage sharply ($1.83$ vs. $1.35$ pp discounted risk averted).
- On **Trajectory 2** (back-loaded gradual accumulation, peaking in 2080), Intervention I expires long before the bulk of the hazard arrives, averting only **$0.08$ pp** ($0.8\%$ relative; $0.06$ pp discounted at $2\%$), whereas Intervention II averts **$4.34$ pp** ($43.4\%$ relative; $1.69$ pp discounted at $2\%$)—more than **$54\times$** greater undiscounted impact.

Third, Figure 2 clarifies when *portfolio diversification* dominates winner-take-all bets: an analyst placing substantial epistemic credence on *both* trajectories cannot justify either exclusively near-term fixes or exclusively 15-year foundational projects from $R(s^*, 2100) = 10\%$ alone; optimal allocation requires weighting each intervention's expected hazard integral across the mixture of temporal profiles.

### 4.3 Decision Relevance and Economic Transparency

A third advantage of $E[\text{Harm}]$ is seamless alignment with macroeconomic cost–benefit analysis and public-sector regulatory standards. When commentators cite a bare "$p(\text{doom}) = 5\%$" or "$10\%$", policymakers frequently oscillate between dismissal (treating low probabilities as unlikely distractions) and paralysis (treating existential language as unquantifiable alarmism). Expressing risk in expectation terms translates abstract tail probabilities directly into familiar willingness-to-pay (WTP) benchmarks.

Recent formal economic analyses illustrate this logic starkly—even *without* invoking astronomical future-population weights. Jones (2025) observes that U.S. federal regulatory agencies routinely value a statistical life at roughly \$10 million; avoiding even a $1\%$ mortality risk therefore implies a back-of-the-envelope willingness to pay of roughly \$100,000 per person—exceeding 100% of annual per capita GDP. Distributed across a two-decade arrival window, annual investments on the order of 5% of GDP can be justified depending on mitigation effectiveness. In a full dynamic growth-and-mortality calibration (compared against COVID-19 mortality benchmarks), Jones (2025) finds that for most scenarios and parameter combinations considered, spending **at least 1% of GDP annually** to mitigate AI existential risk is justified *purely on the welfare of the currently living generation*, placing zero weight on unborn generations. Introducing even modest altruism toward future generations—setting the effective future population equal to one current generation ($N_F = 1$) at twice the remaining life value of an average living adult ($V_F = 2 V_{t+1}$)—raises optimal mitigation spending in one benchmark calibration from 15.8% to 29.5% of GDP (Jones, 2025).

Complementary models reinforce this transparency. Jones (2024) frames transformative AI as an explicit trade-off between faster growth/medical breakthroughs and irreversible existential loss, demonstrating that optimal adoption slows when catastrophic tail risk is non-negligible and learning is possible. Trammell and Aschenbrenner (2026) examine whether rising wealth enables greater mitigation spending over time ("time of perils" dynamics), and Growiec and Prettner (2026) integrate economic-growth scenarios directly with existential risk parameters. Framing risk as $E[\text{Harm}]$ removes the mystique surrounding these results: society does *not* invest in safety because catastrophe is probable ($>50\%$); it invests because expected loss—probability multiplied by stakes—is large relative to marginal mitigation cost. Conversely, as Jones (2025) notes, when both risk *and* mitigation effectiveness are sufficiently low, $E[\text{Harm}]$ transparently signals *against* heavy expenditure—preventing indiscriminate spending justified purely by dramatic rhetoric.

### 4.4 Communication and Interoperability Across High-Hazard Domains

Fourth, moving from $p(\text{doom})$ to $E[\text{Harm}]$ harmonizes AI risk assessment with the analytical vocabulary used across mature high-hazard domains (Table 3). Neither nuclear regulators, climate economists, nor public health epidemiologists compress an entire threat landscape into an unconditional "probability of global disaster."

**Table 3.** *Cross-domain comparison of quantitative catastrophic risk frameworks.*

| Domain | Primary Metric(s) | Severity Unit(s) | Temporal Representation | Handling of Deep Tail Uncertainty | Key References |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Nuclear Power Safety (PRA)** | $F\text{--}N$ / Farmer exceedance curves; Core Damage Frequency; expected fatalities | Curies released; fatalities ($N$); economic cost | Annual frequency ($/ \text{reactor-yr}$); cumulative plant life | Level-2 family of risk curves; Bayesian updating; safety margins | Farmer (1967); USNRC (1975); Kaplan & Garrick (1981) |
| **Climate Economics (IAMs)** | Social Cost of Carbon (SCC); expected discounted damage | % GDP loss; welfare-equiv. consumption; mortality | Century-scale trajectories ($2020\text{--}2200+$) with discount rate $r$ | Structural fat-tail analysis ("Dismal Theorem"); extreme scenarios ($\ge 10\%\text{--}25\%$ pop.) | Weitzman (2009); Nordhaus (2017); Kemp et al. (2022); Barrage & Nordhaus (2024) |
| **Pandemic & Biosecurity** | Return period; exceedance curve; expected annual deaths / QALYs | Deaths; QALYs/DALYs; economic output lost | Annual emergence rate $\lambda$; lifetime exceedance $P_{\text{life}}$ | Extreme-value tail fitting; multi-model order-of-magnitude bounds | Millett & Snyder-Beattie (2017); Marani et al. (2021) |
| **AI Risk Assessment (Legacy)** | Scalar $p(\text{doom})$ | Implicit binary indicator ("doom" vs. non-doom) | Usually omitted or unspecified | Rarely reported; conflates epistemic spread with point belief | Roose (2023); Danish (2026) |
| **AI Risk Assessment (Proposed)** | $E[\text{Harm}]$, bivariate $R(s, t)$, $\text{CVaR}_\alpha$, pathway sum | Lives/QALYs, VSL/GDP, potential loss $\phi$, CRRA utility | Explicit horizons $t_m$ & hazard rates $h_s(t)$; lag-aware $\Delta E$ | Epistemic bands $\pi(\theta)$; axiology sensitivity tables; analytic confidence | This paper (integrating Casper, 2024–2026; Kaplan & Garrick, 1981; Jones, 2025) |

The cross-domain analogies are instructive. In nuclear engineering, Farmer (1967) and the *Reactor Safety Study* (USNRC, 1975) established siting and reliability standards using probability-versus-consequence limit lines precisely because a reactor with a $10^{-5}$ chance of a minor leak is not equivalent to one with a $10^{-5}$ chance of mass casualties. In climate policy, Integrated Assessment Models (IAMs) express marginal harm as the Social Cost of Carbon—expected discounted damages per ton of $\text{CO}_2$ (Nordhaus, 2017; Barrage & Nordhaus, 2024)—while fat-tail theorists (Weitzman, 2009) and catastrophic-scenario researchers (Kemp et al., 2022) debate the shape of extreme damage tails within that same expectation-based architecture. In epidemiology, Marani et al. (2021) estimate heavy-tailed pandemic recurrence intervals (e.g., a 523-year mean recurrence time for unconstrained extreme epidemics, translating to a 17% lifetime probability over 100 years, or 44% under tripled emergence rates), while Millett and Snyder-Beattie (2017) evaluate biosecurity interventions in expected cost per QALY saved (ranging from roughly \$0.12–\$1,600 when future generations are included down to \$110,000–\$16 million per life-year in conservative near-term discounted models). Adopting $E[\text{Harm}]$ and $R(s, t)$ allows AI governance to enter this shared institutional language directly rather than remaining an idiosyncratic outlier.

---

## 5. Challenges and Subjectivity

Transitioning from $p(\text{doom})$ to $E[\text{Harm}]$ improves structural precision, *not* epistemic omniscience. Three major challenges—normative contestability, deep structural uncertainty, and elicitation difficulty—must be confronted directly to ensure the proposed metric is used responsibly.

### 5.1 Normative Contestability in the Severity Function $S$

Unlike a bare probability of a physical event (such as $>90\%$ human mortality), the severity function $S$ encodes explicit value judgments that science alone cannot settle. Four normative axes dominate disagreement:

- **Population ethics and future generations.** Total utilitarianism sums welfare across all possible future lives, implying that foreclosing centuries or millennia of flourishing generates vast losses (Parfit, 1984; Bostrom, 2013; Greaves & MacAskill, 2021). Person-affecting, average, or strongly discounted views assign substantially smaller weight to unborn lives.
- **Social time discounting.** Choosing $r = 0\%$ versus $r = 2\%$ or $5\%$ radically alters the relative weight of harm occurring in 2035 versus 2095 (Nordhaus, 2017; Millett & Snyder-Beattie, 2017).
- **Disvalue of lock-in versus extinction.** Analysts disagree sharply about how to score a permanently authoritarian or stagnant future relative to extinction, and how much probability to assign to positive recovery versus irreversible cultural or political fixation (MacAskill, 2022; Kulveit et al., 2025).
- **Moral patienthood and non-human/suffering harms.** Whether future digital minds or non-human animals enter $S$, and whether negative-value suffering states carry asymmetric disvalue relative to foregone positive lives, creates severe axiological divergence.

Critics might object that introducing $S$ multiplies opportunities for motivated reasoning. Yet this objection rests on a false comparison: $p(\text{doom})$ does *not* avoid value judgments—it merely hides them inside an unstated binary threshold and informal rhetoric about "doom." Figure 3 demonstrates the constructive alternative: keeping the **empirical probability matrix fixed** (matching Appendix A, where $R(s_4, 2100) = 5.0\%$) while evaluating $E[\text{Harm}]$ under three transparent axiologies reveals exactly *which* disagreement drives policy divergence.

![Empirical p(doom) heterogeneity and axiological sensitivity of E[Harm]](figures/fig3_axiology_sensitivity.png)

**Figure 3.** *(a) Empirical heterogeneity of published $p(\text{doom})$ estimates on a logarithmic probability scale, grouped by stated definition and time horizon (arrows denote upper/lower bounds; vertical dotted bar on Christiano indicates separate 10%–20% takeover estimate; Grace et al., 2025 plots median 5% circle and mean 9% diamond). (b) Stylized axiological decomposition of total $E[\text{Harm}]$ computed on the **exact same** 4-tier discrete probability distribution from Appendix A ($P_1 = 26\%$ severe disruption, $P_2 = 10\%$ decimation, $P_3 = 9\%$ permanent lock-in/disempowerment, $P_4 = 5\%$ extinction; 50% below Tier 1). Near-term direct welfare (living cohort only, $E = 0.792$ billion life-eq.) spreads weight across all four tiers ($6.6\%, 18.9\%, 22.7\%, 51.8\%$); bounded intergenerational welfare ($\phi$ units, $E = 0.1197$) assigns near-equal weight to lock-in ($41.4\%$) and extinction ($41.8\%$); totalist longtermism ($10^{16}$ life-eq. benchmark, $E = 7.70 \times 10^{14}$ lives-eq.) reduces recoverable shocks to $<0.001\%$ while preserving a $35.1\%$ share for lock-in and $64.9\%$ for extinction. Panel (a) displays verified empirical/public sources; Panel (b) is an illustrative worked calculation.*

Figure 3(b) yields a striking diagnostic insight. Even when holding probabilities completely constant, moving from a near-term living-cohort metric to a bounded intergenerational metric elevates permanent lock-in from $22.7\%$ to $41.4\%$ of total expected harm—nearly matching full extinction ($41.8\%$). Moving further to a conservative totalist benchmark ($10^{16}$ lives-eq., ignoring space colonization; Bostrom, 2013) collapses recoverable shocks (Tiers 1–2) to virtually zero ($<0.001\%$) while still attributing $35.1\%$ of expected harm to permanent lock-in (when valued at $30\%$ of potential) and $64.9\%$ to extinction. (If lock-in were instead scored at $10\%$ of potential, extinction would exceed $85\%$, whereas recoverable shocks would remain negligible.) Rather than masking this debate inside a single undefined word ("doom"), $E[\text{Harm}]$ separates *factual probability beliefs* from *normative severity weights* so stakeholders can audit each component independently.

### 5.2 Deep Epistemic Uncertainty, Fat Tails, and Pascalian Sensitivity

A second, deeper limitation is epistemic. No shift in mathematical notation creates empirical data where none exists. As Narayanan and Kapoor (2026) emphasize, forecasting unprecedented technological catastrophes lacks both a robust historical reference class and a consensual mechanistic theory. Calibration feedback loops are absent: humanity cannot observe ten trials of transformative AI deployment to calibrate its Brier score before deciding how to govern the first. Under these conditions, expert probability estimates reflect reference-class choices, theoretical priors, and institutional assumptions—and *expected harm* inherits every bit of that subjectivity. It is a **subjective decision-theoretic summary statistic**, not a physical measurement.

Moreover, combining extreme severity functions with fat-tailed structural uncertainty generates two well-known technical hazards:

1. **Non-convergent or "Dismal Theorem" tails.** In climate economics, Weitzman (2009) showed that Bayesian learning over unknown structural parameters induces fat-tailed posterior-predictive distributions; paired with unbounded marginal utility losses, formal expected utility can diverge toward infinity, overwhelming discounting and leaving optimal decisions hyper-sensitive to arbitrary upper truncation points.
2. **Pascalian fanaticism and epistemic fragility.** Tarsney (2023) demonstrates that when expected-value maximization operates over astronomical stakes, minuscule differences in uncalibratable tail probabilities—say $10^{-6}$ versus $10^{-7}$—can overwhelm large, well-evidenced near-term interventions. Policymakers rightly distrust frameworks whose prescriptions pivot entirely on untestable decimals (Narayanan & Kapoor, 2026).

Three safeguards mitigate—though never abolish—these pathologies:

- **Never report bare $E[\text{Harm}]$ alone.** Always pair point expectations with the underlying risk curve $R(s, t)$, epistemic sensitivity ranges across competing structural models $\theta$, and disaggregation showing what fraction of $E[\text{Harm}]$ derives from empirical near-term hazards versus speculative extreme tails (e.g., Figure 3b).
- **Attach explicit analytic confidence ratings.** Following Friedman and Zeckhauser (2018), separate the *magnitude* of an expectation estimate from three dimensions of confidence: (i) reliability of the available evidence base, (ii) range of reasonable expert opinion, and (iii) expected responsiveness to new empirical evidence (such as frontier model evaluations and incident reports; Bengio et al., 2026).
- **Check decision robustness across bounded axiologies.** Policies that rank highly under *both* near-term mortality/VSL weighting *and* longtermist potential weighting (e.g., preventing dangerous bio-misuse, independent third-party evaluation, compute governance, or strengthening institutional resilience) exhibit cross-axiological robustness and avoid relying on Pascalian tail sensitivity.

### 5.3 Practical Operationalization: From Scalar Surveys to Multi-Threshold Elicitation

A frequent practical objection is cognitive burden: asking busy AI researchers or policymakers to specify a continuous bivariate surface $R(s, t)$ invites survey fatigue and incoherent answers. Casper's (2024–2026) proposal of reporting risk curves for a small set of concrete harm thresholds offers the right pragmatic compromise.

Instead of asking a single ambiguous question (*"What is your $p(\text{doom})$?"*), future expert surveys—building on the methodological foundation of Grace et al. (2025) and Karger et al. (2023)—should separate **descriptive probability elicitation** from **normative severity weighting** using a compact grid of concrete, measurable physical thresholds and fixed calendar horizons (Table 4).

**Table 4.** *Prototype multi-threshold, multi-horizon elicitation matrix for AI risk surveys (separating descriptive forecasts from normative weighting).*

| Harm Tier & Operational Threshold (Physical / Institutional Anchor) | By 2035 | By 2055 | By 2100 | Analytic Confidence (E / R / U) |
| :--- | :---: | :---: | :---: | :---: |
| **Tier 1 — Severe Global Disruption:** AI-triggered event(s) causing $\ge 1\%$ global mortality equiv. ($\sim 80\text{M}$ deaths) or $\ge 10\%$ global GDP loss, recoverable | $[\,\cdot\,]\%$ | $[\,\cdot\,]\%$ | $[\,\cdot\,]\%$ | [L/M/H] |
| **Tier 2 — Global Catastrophe / Decimation:** $\ge 10\%$ global population loss equiv. ($\sim 800\text{M}$ deaths; Kemp et al., 2022) or multi-year collapse of core infrastructure | $[\,\cdot\,]\%$ | $[\,\cdot\,]\%$ | $[\,\cdot\,]\%$ | [L/M/H] |
| **Tier 3 — Permanent Lock-in / Disempowerment:** Humans survive, but AI enables irreversible loss of collective human agency or severe value lock-in lasting centuries | $[\,\cdot\,]\%$ | $[\,\cdot\,]\%$ | $[\,\cdot\,]\%$ | [L/M/H] |
| **Tier 4 — Human Extinction / Near-Total Loss:** $\ge 99\%$ human population loss or permanent end of Earth-originating civilization | $[\,\cdot\,]\%$ | $[\,\cdot\,]\%$ | $[\,\cdot\,]\%$ | [L/M/H] |

*Required metadata per survey form:* (i) Conditional vs. unconditional framing (with separate item for $P(\text{TAI by } t)$); (ii) Policy baseline (current trajectory vs. expected governance adaptation); (iii) Primary pathway breakdown (optional shares: misuse / misalignment / systemic gradual / conflict escalation); (iv) Analytic confidence triad: **E** = evidentiary reliability, **R** = range of reasonable disagreement (80% interval), **U** = update responsiveness to near-term tests (Friedman & Zeckhauser, 2018).

Note three design features of Table 4. First, respondents never need to agree on moral philosophy or discount rates: they answer strictly descriptive probability questions anchored to observable thresholds (with a monotonicity check ensuring $R(s_k, t_m) \ge R(s_{k+1}, t_m)$ and $R(s_k, t_m) \le R(s_k, t_{m+1})$). Second, requiring an explicit separate item for $P(\text{TAI by } t)$ allows analysts to convert cleanly between conditional and unconditional beliefs. Third, adding a single qualitative confidence triad captures deep uncertainty without pretending respondents possess calibrated second-order densities. Appendix A works through the exact computation of $E[\text{Harm}]$ from a filled-in Table 4 response.

---

## 6. Relation to Existing Work

### 6.1 Longtermist Moral Philosophy and Existential Risk Theory

The shift proposed here is deliberately evolutionary rather than revolutionary: it refines presentation and operationalization rather than departing from the expected-value foundation already embedded in existential risk theory. Bostrom (2002) introduced the canonical definition of existential risk as any threat that would annihilate Earth-originating intelligent life or permanently and drastically curtail its potential, and Bostrom (2013) explicitly evaluated existential risk mitigation in expected-value terms, arguing that under conservative non-spacefaring benchmarks ($>10^{16}$ future lives), even tiny reductions in risk carry enormous expected value. Bostrom (2014) further synthesized strategic pathways through which superintelligent systems could pose extinction or lock-in hazards. Cotton-Barratt and Ord (2015) went further, critiquing binary definitions of existential risk and explicitly proposing an expectation-based definition grounded in expected fraction of potential lost—directly paralleling Equation (1) and Section 3.2's $\phi$-unit formulation—alongside the symmetric upside concept of "existential hope."

Ord (2020) operationalized this agenda in *The Precipice*, estimating roughly a 1-in-6 total existential risk this century (dominated by anthropogenic hazards, with unaligned AI at 1-in-10) while noting that humanity allocates less than $0.001\%$ of gross world product to targeted existential risk reduction—a disparity Ord revisits in light of post-2020 developments (Ord, 2024). MacAskill (2022) and Greaves and MacAskill (2021) similarly ground longtermist prioritization in expected value across uncertain future trajectories, including value lock-in. At the same time, critical scholarship—most notably Thorstad (2023) on cumulative versus period risk, background risks, and population dynamics, and Tarsney (2023) on epistemic decay over deep time—demonstrates precisely *why* collapsing these calculations into a single headline $p(\text{doom})$ obscures the empirical and structural assumptions that actually govern expected cost-effectiveness.

### 6.2 Formal Economics of Transformative AI and Global Catastrophes

Mainstream welfare economics has long formulated catastrophic risk inside expected-utility and expected-damage frameworks rather than threshold probabilities. Early existential risk cost–benefit analysis by Matheny (2007) explicitly calculated expected value per dollar spent reducing extinction risk, extending standard public-health cost-effectiveness metrics. Weitzman (2009) revolutionized climate risk economics by demonstrating how structural parameter uncertainty fattens damage tails inside expected-utility integrals, while Martin and Pindyck (2015) solved the multi-catastrophe portfolio problem showing that optimal aversion decisions depend jointly on arrival rates, fractional losses, risk aversion, and policy interdependence.

More recently, economists studying transformative AI have imported this apparatus directly. Jones (2024) models the trade-off between AI-driven growth and catastrophic risk in a dynamic Ramsey–style welfare framework; Jones (2025) calculates optimal annual GDP shares for AI existential risk mitigation using standard U.S. VSL benchmarks and competing-risks discounting; Trammell and Aschenbrenner (2026) formalize growth-versus-safety dynamics in a "time of perils"; and Growiec and Prettner (2026) explicitly title their macroeconomic analysis *"The Economics of $p(\text{doom})$"*, yet operationalize risk inside expected-utility scenarios rather than treating $p(\text{doom})$ as an isolated decision criterion. Our proposal bridges this rigorous economic literature back to everyday AI safety discourse, replacing an imprecise scalar proxy with the quantity ($E[\text{Harm}]$) those models already optimize.

### 6.3 Frontier AI Governance, Evaluations, and Risk Science

Finally, this paper synthesizes emerging practice in frontier AI governance and evaluation science. Structured threat decomposition (Carlsmith, 2022; Hendrycks et al., 2023) and gradual-disempowerment analyses (Kulveit et al., 2025) broaden the risk taxonomy beyond abrupt rogue-AI extinction to multi-pathway, slow-onset trajectories that $p(\text{doom})$ poorly captures. International scientific syntheses—most notably the *International AI Safety Report* series (Bengio et al., 2025, 2026)—deliberately avoid reporting a consensus scalar $p(\text{doom})$, organizing evidence instead around distinct risk categories (malicious use, malfunctioning, systemic risks), capability trajectories, and safeguard effectiveness. Likewise, prospective risk analysis frameworks borrowed from aviation, finance, and nuclear engineering—including Event Tree / Bow-Tie causal mapping and Kaplan–Garrick risk triplets $\langle \text{scenario}, \text{likelihood}, \text{consequence} \rangle$ (Kaplan & Garrick, 1981)—explicitly link observable deployment hazards and failure probabilities to conditional severities. Pairing Casper's (2024–2026) threshold risk curves with explicit severity weighting connects qualitative governance practice, empirical safety evaluations, and formal decision theory inside a single coherent reporting standard.

---

## 7. Conclusion

As conversational shorthand, $p(\text{doom})$ succeeded in focusing global attention on the possibility that advanced artificial intelligence could inflict irreversible civilizational harm. As an analytical metric, however, it is too coarse to bear the weight increasingly placed upon it. By collapsing graded outcomes into an ambiguous binary cutoff, remaining silent on the timing of risk, and leaving conditioning events and horizons unspecified, raw $p(\text{doom})$ obscures the very distinctions that govern sound policy prioritization and cross-domain comparability.

Replacing—or systematically supplementing—$p(\text{doom})$ with an expectation of harm, $E[\text{Harm}]$, built atop an explicit bivariate exceedance surface $R(s, t)$, preserves the core insight that small probabilities of immense loss warrant serious mitigation while correcting its principal analytical pathologies. It gives appropriate weight to intermediate shocks and permanent lock-in, distinguishes front-loaded acute hazards from gradual compounding risks, maps directly onto cost–benefit and multi-risk portfolio rules, and aligns AI safety with established practice in nuclear, climate, and pandemic risk science. Crucially, this shift does not eliminate subjectivity or resolve deep epistemic uncertainty; instead, it forces implicit priors and value judgments into the open, where they can be debated, stress-tested, and updated as evidence accumulates.

We close with three concrete recommendations:

1. **For expert survey designers and forecasters:** Retire standalone "$p(\text{doom})$" prompts in favor of multi-threshold, multi-horizon exceedance matrices (Table 4) paired with explicit conditioning items ($P(\text{TAI})$), policy-baseline declarations, and analytic confidence ratings. Where legacy comparability is desired, extract $p(\text{doom})$ as one clearly defined corner cell (e.g., $R(\text{extinction}, 2100)$) rather than the headline summary.
2. **For AI safety researchers and economists:** Report pathway-decomposed risk curves alongside $E[\text{Harm}]$ evaluated across at least two distinct baselines/axiologies (e.g., a near-term VSL/mortality benchmark and a bounded or longtermist potential-loss benchmark) plus a tail-dispersion measure ($\text{CVaR}_\alpha$), testing whether proposed interventions are robust across normative disagreement.
3. **For policymakers and standards bodies:** Decline to anchor regulatory thresholds or budgets on bare, undefined $p(\text{doom})$ quotations. Instead, require frontier-risk assessments to specify concrete harm scenarios, conditional failure likelihoods, expected severity distributions, timing windows, and evidentiary confidence—mirroring the mature prospective risk-assessment standards that govern other high-stakes technologies.

---

## Appendix A: Worked Operational Protocol — Deriving $E[\text{Harm}]$ from a Discrete Risk-Curve Survey Response

To illustrate how Table 4 translates into exact, auditable expected-harm calculations, consider a hypothetical analyst whose elicited cumulative exceedance matrix $R(s_k, t_m) = \Pr(\text{Harm by } t_m \ge s_k)$ is given in Table A1 (note that the bottom-right corner cell reproduces the familiar headline $p(\text{doom}) = R(s_4, 2100) = 5.0\%$). This example is strictly illustrative and matches Figure 3(b).

**Table A1.** *Illustrative elicited cumulative exceedance matrix $R(s_k, t_m)$, incremental period probabilities $\Delta_t R$, and disjoint 2100 outcome-bin probabilities $P_k$.*

| Harm Tier ($k$) | Cumulative $R(s_k, 2035)$ | Cumulative $R(s_k, 2055)$ | Cumulative $R(s_k, 2100)$ | Period $\Delta$: 2025–2035 | Period $\Delta$: 2035–2055 | Period $\Delta$: 2055–2100 | Disjoint Bin $P_k$ (at 2100) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Tier 1:** Severe disruption ($\ge 1\%$ pop. eq.) | $0.180$ | $0.360$ | $0.500$ | $0.180$ | $0.180$ | $0.140$ | $P_1 = 0.260$ |
| **Tier 2:** Decimation ($\ge 10\%$ pop. eq.) | $0.060$ | $0.150$ | $0.240$ | $0.060$ | $0.090$ | $0.090$ | $P_2 = 0.100$ |
| **Tier 3:** Permanent lock-in / disemp. | $0.020$ | $0.070$ | $0.140$ | $0.020$ | $0.050$ | $0.070$ | $P_3 = 0.090$ |
| **Tier 4:** Human extinction ($\ge 99\%$ loss) | $0.005$ | $0.025$ | $0.050$ | $0.005$ | $0.020$ | $0.025$ | $P_4 = 0.050$ |

*Note:* Disjoint 2100 bin probabilities reflect the highest harm tier crossed by 2100: $P_k = R(s_k, 2100) - R(s_{k+1}, 2100)$ with $R(s_5, 2100) \equiv 0$. Remaining probability below Tier 1 is $P_0 = 1 - R(s_1, 2100) = 0.500$, verifying $\sum_{k=0}^4 P_k = 1.000$. All cumulative rows satisfy temporal monotonicity and all columns satisfy severity monotonicity.

### Step 1: Exact Quadrature via Direct Sum and Abel Summation

For any monotonically non-decreasing severity vector $0 = S_0 \le S_1 \le S_2 \le S_3 \le S_4$, Equation (6) evaluates $E[\text{Harm}(2100)]$ equivalently either over disjoint bins or over exceedance probabilities weighted by marginal severity increments $\Delta S_k = S_k - S_{k-1}$:

$$
E[\text{Harm}(2100)] = \sum_{k=1}^{4} P_k S_k = \sum_{k=1}^{4} \Delta S_k \, R(s_k, 2100).
$$

Table A2 evaluates this exact same probability matrix across the three explicit axiologies displayed in Figure 3(b).

**Table A2.** *Expected harm decomposition at $T = 2100$ across three explicit severity functions (fixed probability matrix from Table A1).*

| Axiology (Units) | Severity Vector $[S_1, S_2, S_3, S_4]$ | Increments $[\Delta S_1, \Delta S_2, \Delta S_3, \Delta S_4]$ | Tier Contributions $[P_1 S_1,\, P_2 S_2,\, P_3 S_3,\, P_4 S_4]$ | Total $E[\text{Harm}]$ (Abel Check) | Share of Total (%) $[T_1, T_2, T_3, T_4]$ |
| :--- | :--- | :--- | :--- | :---: | :--- |
| **1. Near-Term Direct Welfare** (B lives-eq., living cohort) | $[0.20,\; 1.50,\; 2.00,\; 8.20]$ | $[0.20,\; 1.30,\; 0.50,\; 6.20]$ | $[0.052,\; 0.150,\; 0.180,\; 0.410]$ | **0.792** (0.792) | [6.57, 18.94, 22.73, 51.77] |
| **2. Bounded Intergen. Welfare** (fraction of potential, $\phi$) | $[0.02,\; 0.15,\; 0.55,\; 1.00]$ | $[0.02,\; 0.13,\; 0.40,\; 0.45]$ | $[0.0052,\; 0.0150,\; 0.0495,\; 0.0500]$ | **0.1197** (0.1197) | [4.34, 12.53, 41.35, 41.77] |
| **3. Totalist Longtermist** (lives-eq., $10^{16}$ benchmark) | $[2{\times}10^8,\; 1.5{\times}10^9,\; 3{\times}10^{15},\; 10^{16}]$ | $[2{\times}10^8,\; 1.3{\times}10^9,\; 2.9999985{\times}10^{15},\; 7{\times}10^{15}]$ | $[5.2{\times}10^7,\; 1.5{\times}10^8,\; 2.7{\times}10^{14},\; 5.0{\times}10^{14}]$ | **$7.70{\times}10^{14}$** ($7.70{\times}10^{14}$) | [0.00, 0.00, 35.06, 64.94] |

*Verification note:* Under Axiology 1, Abel summation yields $0.20(0.500) + 1.30(0.240) + 0.50(0.140) + 6.20(0.050) = 0.100 + 0.312 + 0.070 + 0.310 = 0.792$ B lives-eq., matching the direct sum identically. Under Axiology 2, $0.02(0.500) + 0.13(0.240) + 0.40(0.140) + 0.45(0.050) = 0.0100 + 0.0312 + 0.0560 + 0.0225 = 0.1197\ \phi$. Under Axiology 3, exact sum equals $770{,}000{,}202{,}000{,}000$ lives-eq. (note percentages rounded to two decimal places may differ from 100.00% by $\pm 0.01\%$).

### Step 2: Auditing Equal-Cost Mitigation Prioritization

Finally, suppose a decision-maker must choose among three equal-cost interventions shifting probability mass entirely to $P_0$ (benign outcome) by 2100:

- **Policy $\alpha$ (Bio/Cyber Resilience):** reduces Tier 2 decimation by $5.0$ pp ($-0.05$ from $P_2$ to $P_0$).
- **Policy $\beta$ (Extreme Loss-of-Control Safeguards):** reduces Tier 4 extinction by $1.0$ pp ($-0.01$ from $P_4$ to $P_0$).
- **Policy $\gamma$ (Democratic Governance & Anti-Lock-in Checks):** reduces Tier 3 permanent lock-in by $2.0$ pp ($-0.02$ from $P_3$ to $P_0$).

Applying $\Delta E[\text{Harm}] = |\Delta P_k| \cdot S_k$ yields completely explicit, auditable rankings:

- **Axiology 1 (Near-Term Direct Welfare, B lives-eq.):** $\alpha = 0.0750$, $\beta = 0.0820$, $\gamma = 0.0400 \implies \mathbf{\beta \succ \alpha \succ \gamma}$.
- **Axiology 2 (Bounded Intergenerational Welfare, $\phi$):** $\alpha = 0.0075$, $\beta = 0.0100$, $\gamma = 0.0110 \implies \mathbf{\gamma \succ \beta \succ \alpha}$.
- **Axiology 3 (Totalist Longtermist, lives-eq.):** $\alpha = 7.50 \times 10^7$, $\beta = 1.00 \times 10^{14}$, $\gamma = 6.00 \times 10^{13} \implies \mathbf{\beta \succ \gamma \succ \alpha}$.

Notice how a single scalar "$p(\text{doom}) = 5\%$" would be completely blind to Policy $\alpha$ and Policy $\gamma$ whenever they fall below the cutoff, and could never explain why bounded intergenerationalists prioritize $\gamma$ over $\beta$ while near-termists and totalists both rank $\beta$ first yet sharply disagree on $\alpha$ versus $\gamma$. The $E[\text{Harm}]$ framework transforms an opaque slogan into a transparent decision table where factual disagreements ($R(s_k, t_m)$) and normative disagreements ($S_k$) can be examined cleanly on their own merits.

---

## References

- Barrage, L., & Nordhaus, W. D. (2024). Policies, projections, and the social cost of carbon: Results from the DICE-2023 model. *Proceedings of the National Academy of Sciences*, 121(13), e2312030121. https://doi.org/10.1073/pnas.2312030121
- Bengio, Y., et al. (2025). *International AI Safety Report*. arXiv:2501.17805. https://arxiv.org/abs/2501.17805
- Bengio, Y., Clare, S., Prunkl, C., Andriushchenko, M., Bucknall, B., Murray, M., et al. (2026). *International AI Safety Report 2026*. arXiv:2602.21012. https://arxiv.org/abs/2602.21012
- Bostrom, N. (2002). Existential risks: Analyzing human extinction scenarios and related hazards. *Journal of Evolution and Technology*, 9(1). https://nickbostrom.com/papers/existential-risks/
- Bostrom, N. (2013). Existential risk prevention as global priority. *Global Policy*, 4(1), 15–31.
- Bostrom, N. (2014). *Superintelligence: Paths, Dangers, Strategies*. Oxford University Press.
- Carlsmith, J. (2022). Is power-seeking AI an existential risk? arXiv:2206.13353. https://arxiv.org/abs/2206.13353
- Casper, S. (2024–2026). Public commentary and interviews on limitations of raw $p(\text{doom})$, harm-threshold risk curves, and AI governance (including *Doom Debates* interview, June 10, 2026, https://lironshapira.substack.com/p/ai-alignment-research-could-get-us; see also prospective risk analysis discussion in *The Singapore Consensus on Global AI Safety Research Priorities*, 2025).
- Cotton-Barratt, O., & Ord, T. (2015). *Existential risk and existential hope: Definitions*. Future of Humanity Institute Technical Report 1.2015, University of Oxford. https://ora.ox.ac.uk/objects/uuid:e14d5677-b98b-427b-a02c-d681351713c9
- Danish, I. A. (2026). P(doom): What it means and every major AI researcher's estimate. *Time of Superintelligence* (October 28, 2026). https://timeofsuperintelligence.com/p-doom/
- Farmer, F. R. (1967). Siting criteria—A new approach. In *Proceedings of a Symposium on the Containment and Siting of Nuclear Power Plants* (pp. 303–329). Vienna: International Atomic Energy Agency.
- Friedman, J. A., & Zeckhauser, R. (2012). Assessing uncertainty in intelligence. *Intelligence and National Security*, 27(6), 824–847. https://doi.org/10.1080/02684527.2012.708275
- Friedman, J. A., & Zeckhauser, R. (2018). Analytic confidence and political decision-making: Theoretical principles and experimental evidence from national security professionals. *Political Psychology*, 39(5), 1069–1087. https://doi.org/10.1111/pops.12465
- Grace, K., Stewart, H., Sandkühler, J. F., Thomas, S., Weinstein-Raun, B., Brauner, J., & Korzekwa, R. C. (2025). Thousands of AI authors on the future of AI. *Journal of Artificial Intelligence Research*, 84:9 (first posted 2024 as arXiv:2401.02843). https://doi.org/10.1613/jair.1.19087
- Greaves, H., & MacAskill, W. (2021). *The case for strong longtermism*. Global Priorities Institute Working Paper No. 5-2021, University of Oxford.
- Growiec, J., & Prettner, K. (2026). The economics of $p(\text{doom})$: Scenarios of existential risk and economic growth in the age of transformative AI. *Economic Modelling*, 163, 107718 (also arXiv:2503.07341). https://doi.org/10.1016/j.econmod.2026.107718
- Hendrycks, D., Mazeika, M., & Woodside, T. (2023). An overview of catastrophic AI risks. arXiv:2306.12001. https://arxiv.org/abs/2306.12001
- Jones, C. I. (2024). The AI dilemma: Growth versus existential risk. *American Economic Review: Insights*, 6(4), 575–590. https://doi.org/10.1257/aeri.20230570
- Jones, C. I. (2025). *How much should we spend to reduce A.I.'s existential risk?* NBER Working Paper No. 33602. https://doi.org/10.3386/w33602
- Kaplan, S., & Garrick, B. J. (1981). On the quantitative definition of risk. *Risk Analysis*, 1(1), 11–27.
- Karger, E., Rosenberg, J., Jacobs, Z., Hickman, M., et al. (2023). *Forecasting existential risks: Evidence from a long-run forecasting tournament*. Forecasting Research Institute. https://forecastingresearch.org/research/existential-risk-persuasion-tournament
- Kemp, L., Xu, C., Depledge, J., Ebi, K. L., Gibbins, G., Kohler, T. A., Rockström, J., Scheffer, M., Schellnhuber, H. J., Steffen, W., & Lenton, T. M. (2022). Climate Endgame: Exploring catastrophic climate change scenarios. *Proceedings of the National Academy of Sciences*, 119(34), e2108146119. https://doi.org/10.1073/pnas.2108146119
- King, I. (2024). Stop talking about $p(\text{doom})$. *LessWrong* (January 1, 2024).
- Kulveit, J., Douglas, R., Ammann, N., Turan, D., Krueger, D., & Duvenaud, D. (2025). Position: Humanity faces existential risk from gradual disempowerment. *Proceedings of the 42nd International Conference on Machine Learning (ICML)*, PMLR 267 (also arXiv:2501.16946). https://proceedings.mlr.press/v267/kulveit25a.html
- MacAskill, W. (2022). *What We Owe the Future*. Basic Books.
- Marani, M., Katul, G. G., Pan, W. K., & Parolari, A. J. (2021). Intensity and frequency of extreme novel epidemics. *Proceedings of the National Academy of Sciences*, 118(35), e2105482118. https://doi.org/10.1073/pnas.2105482118
- Martin, I. W. R., & Pindyck, R. S. (2015). Averting catastrophes: The strange economics of Scylla and Charybdis. *American Economic Review*, 105(10), 2947–2985. https://doi.org/10.1257/aer.20140806
- Matheny, J. G. (2007). Reducing the risk of human extinction. *Risk Analysis*, 27(5), 1335–1344.
- Millett, P., & Snyder-Beattie, A. (2017). Existential risk and cost-effective biosecurity. *Health Security*, 15(4), 373–383.
- Narayanan, A., & Kapoor, S. (2026 [orig. 2024]). AI existential risk probabilities are (still) too unreliable to inform policy. *AI as Normal Technology* (September 28, 2026). https://www.normaltech.ai/p/p-doom
- Nordhaus, W. D. (2017). Revisiting the social cost of carbon. *Proceedings of the National Academy of Sciences*, 114(7), 1518–1523. https://doi.org/10.1073/pnas.1609244114
- Ord, T. (2020). *The Precipice: Existential Risk and the Future of Humanity*. Bloomsbury Publishing.
- Ord, T. (2024). *The Precipice revisited*. Talk and essay delivered at EA Global: Bay Area, February 4, 2024 (published July 12, 2024). https://www.tobyord.com/writing/the-precipice-revisited
- Parfit, D. (1984). *Reasons and Persons*. Oxford University Press.
- Roose, K. (2023). Silicon Valley confronts a grim new A.I. metric. *The New York Times* (December 6, 2023).
- Savage, L. J. (1954). *The Foundations of Statistics*. John Wiley & Sons.
- Tarsney, C. (2023). The epistemic challenge to longtermism. *Synthese*, 201(6), 1–37.
- Thorstad, D. (2023). High risk, low reward: A challenge to the astronomical value of existential risk mitigation. *Philosophy & Public Affairs*, 51(4), 373–412.
- Trammell, P., & Aschenbrenner, L. (2026 [orig. 2024]). *Existential risk and growth*. Global Priorities Institute and Stanford Digital Economy Lab Working Paper. https://philiptrammell.com/static/Existential_Risk_and_Growth.pdf
- U.S. Nuclear Regulatory Commission (USNRC). (1975). *Reactor Safety Study: An Assessment of Accident Risks in U.S. Commercial Nuclear Power Plants* (WASH-1400 / NUREG-75/014). Washington, DC.
- von Neumann, J., & Morgenstern, O. (1944). *Theory of Games and Economic Behavior*. Princeton University Press.
- Weitzman, M. L. (2009). On modeling and interpreting the economics of catastrophic climate change. *Review of Economics and Statistics*, 91(1), 1–19.

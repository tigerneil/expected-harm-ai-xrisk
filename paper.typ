// From Probability to Expectation: Replacing p(Doom) with Expected Harm
// in AI Existential Risk Assessment — Publication-grade Typst manuscript

#set document(
  title: "From Probability to Expectation: Replacing p(Doom) with Expected Harm in AI Existential Risk Assessment",
  author: "Working Paper / Preprint Draft",
)

#set page(
  paper: "us-letter",
  margin: (top: 0.92in, bottom: 0.90in, left: 0.88in, right: 0.88in),
  header: context {
    if counter(page).get().first() > 1 [
      #set text(size: 8.2pt, fill: rgb("#5C6773"), style: "italic")
      From Probability to Expectation: Replacing $p("Doom")$ with Expected Harm
      #h(1fr)
      #set text(style: "normal")
      #counter(page).display()
      #v(-4pt)
      #line(length: 100%, stroke: 0.45pt + rgb("#CBD2D9"))
    ]
  },
  footer: context {
    if counter(page).get().first() == 1 [
      #line(length: 100%, stroke: 0.45pt + rgb("#CBD2D9"))
      #v(2pt)
      #set text(size: 8pt, fill: rgb("#5C6773"))
      Working Paper / Preprint Draft #h(1fr) December 28, 2026
    ]
  },
)

#set text(
  font: ("Libertinus Serif", "New Computer Modern", "Liberation Serif"),
  size: 10pt,
  fill: rgb("#1A202C"),
  lang: "en",
)

#set par(
  justify: true,
  leading: 0.62em,
  spacing: 0.90em,
)

#set heading(numbering: "1.1")
#show heading.where(level: 1): it => block(above: 1.45em, below: 0.60em, [
  #set text(size: 12.2pt, weight: "bold", fill: rgb("#12304A"))
  #it
])
#show heading.where(level: 2): it => block(above: 1.15em, below: 0.45em, [
  #set text(size: 10.6pt, weight: "bold", fill: rgb("#1F4E75"))
  #it
])

#set math.equation(numbering: "(1)")
#show link: set text(fill: rgb("#1F5A8A"))
#show ref: set text(fill: rgb("#1F5A8A"))

#let propbox(title, body) = block(
  width: 100%,
  inset: (left: 11pt, right: 10pt, top: 8pt, bottom: 8pt),
  stroke: (left: 2.2pt + rgb("#1F5A8A")),
  fill: rgb("#F6F8FA"),
  breakable: false,
  above: 0.9em,
  below: 0.8em,
)[
  #text(weight: "bold", fill: rgb("#12304A"))[#title.] #h(0.25em) #body
]

#let proofblock(body) = block(
  width: 100%,
  inset: (left: 4pt, right: 2pt, top: 2pt, bottom: 4pt),
  above: 0.3em,
  below: 0.9em,
)[
  _Proof._ #body #h(1fr) $square$
]

#show figure.where(kind: table): set figure.caption(position: top)
#show figure.caption: it => block(
  width: 96%,
  above: 0.45em,
  below: 0.45em,
  text(size: 8.4pt, fill: rgb("#2D3748"))[
    #text(weight: "bold")[#it.supplement #context it.counter.display(it.numbering)#it.separator]#it.body
  ],
)

// ---------------- Title Block ----------------
#align(center)[
  #v(0.2em)
  #text(size: 16.5pt, weight: "bold", fill: rgb("#102A43"))[
    From Probability to Expectation: Replacing $p("Doom")$ with \
    Expected Harm in AI Existential Risk Assessment
  ]
  #v(0.55em)
  #text(size: 9.8pt, fill: rgb("#4A5568"))[Working Paper / Preprint Draft #h(0.7em) · #h(0.7em) December 28, 2026]
  #v(0.8em)
]

#block(
  width: 96%,
  inset: (x: 14pt, y: 11pt),
  fill: rgb("#F7F9FB"),
  stroke: (top: 0.9pt + rgb("#1F5A8A"), bottom: 0.9pt + rgb("#1F5A8A")),
)[
  #align(center)[#text(size: 9.5pt, weight: "bold", fill: rgb("#12304A"))[Abstract]]
  #v(0.2em)
  #set text(size: 9.0pt)
  #set par(justify: true, leading: 0.56em)
  The informal metric $p("doom")$---the subjective probability of existential catastrophe from advanced artificial intelligence---has become a pervasive shorthand in technical AI safety, philanthropy, media coverage, and policy debates. While useful as a conversational focal point, a single scalar probability is definitionally ambiguous, collapses heterogeneous catastrophic trajectories into an approximately binary event, remains silent on timing, and maps poorly onto resource allocation. This paper proposes replacing---or at minimum systematically supplementing---$p("doom")$ with an expectation of harm, $E["Harm"]$, which integrates a probability distribution over possible outcomes weighted by an explicit severity or disvalue function. We formalize discrete, continuous, and measure-theoretic versions of $E["Harm"]$, unite time-indexed threshold risk curves with classical consequence-exceedance curves through a bivariate exceedance surface $R(s, t)$, and prove that $E["Harm"]$ strictly generalizes $p("doom")$ while recovering both near-term welfare benchmarks and longtermist tail-dominance results as special cases. Stylized numerical illustrations demonstrate how identical $p("doom")$ figures can conceal more than threefold differences in expected harm and induce complete preference reversals across mitigation portfolios with different deployment lags. Addressing measurement challenges, deep structural uncertainty, and normative contestability, we argue that shifting discourse toward $E["Harm"]$ and underlying risk curves does not eliminate subjectivity---it converts implicit, unexamined assumptions into auditable parameters aligned with standard risk-assessment practices in nuclear safety, climate economics, and biosecurity.

  #v(0.35em)
  *Keywords:* AI existential risk; $p("doom")$; expected harm; probabilistic risk assessment; risk curves; decision theory; AI governance; longtermism
]

#v(0.4em)

= Introduction

== The Prevalence and Spread of $p("doom")$ Estimates

Over the past several years, public and scholarly debates regarding advanced artificial intelligence have increasingly centered on a single summary statistic: $p("doom")$, the subjective probability that AI development leads to human extinction or comparably permanent, severe disempowerment @roose2023pdoom @danish2026pdoom. Originating as an informal shorthand in online rationality and AI safety communities around 2009, the term entered mainstream discourse following rapid advances in frontier foundation models, high-profile warnings from Turing Award laureates and laboratory executives, and international governance summits @roose2023pdoom @bengio2025iasr @bengio2026iasr. In journalistic profiles, legislative hearings, and technical workshops alike, researchers and executives are routinely asked to state their "number"---as though a single percentage could summarize both scientific belief and policy urgency.

Empirical elicitations reveal both widespread non-zero concern and extraordinary dispersion. In the largest survey of published AI researchers to date, #cite(<grace2025thousands>, form: "prose") (first posted 2024, $N = 2,778$, 15% response rate) found that respondents assigned a median probability of 5% (mean 9.0%, down from 14% in the 2022 wave) to "extremely bad" long-run outcomes of high-level machine intelligence (HLMI), such as human extinction. Across four differently framed items asking specifically about human extinction or permanent, severe disempowerment, medians were 5% or 10%, and between 37.8% and 51.4% of respondents assigned at least a 10% probability (with roughly one in ten assigning 25% or more). Notably, substantial concern persisted even among optimists: while 68.3% judged good outcomes from superhuman AI more likely than bad, 48% of those net optimists still assigned at least a 5% probability to extremely bad outcomes @grace2025thousands.

Structured forecasting tournaments produce markedly lower yet still widely dispersed figures. In the Existential Risk Persuasion Tournament (XPT) conducted by the Forecasting Research Institute in 2022 with 169 domain experts and superforecasters @karger2023xpt, the median AI domain expert estimated a 3.0% chance of AI-caused human extinction by 2100 (interquartile range: 0.25%--12%), whereas the median superforecaster estimated 0.38% (75th percentile: 1.0%, 25th percentile near zero)---a gap exceeding two orders of magnitude between the upper quartile of domain experts and the lower quartile of general forecasters @narayanan2026unreliable. Individual public statements span an even wider chasm, ranging from under 0.01% to above 99.9% (@tab-estimates; #cite(<danish2026pdoom>, form: "prose")).

#figure(
  kind: table,
  caption: [Selected empirical survey aggregates and public $p("doom")$ estimates, illustrating dispersion across speakers, event definitions, and time horizons.],
  table(
    columns: (1.35fr, 1.15fr, 0.95fr, 1.85fr, 1.1fr),
    stroke: none,
    inset: (x: 4.5pt, y: 4pt),
    align: (left, left, center, left, left),
    table.hline(stroke: 1.0pt + rgb("#12304A")),
    table.header(
      [*Source / Speaker*], [*Role / Sample*], [*Reported Value*], [*Stated Definition & Horizon*], [*Source Basis*]
    ),
    table.hline(stroke: 0.6pt + rgb("#12304A")),
    [Yann LeCun (2024)], [Turing laureate; Meta / AMI Labs], [$<0.01\%$], ["Less likely than an asteroid strike" (unbounded)], [Public statement @danish2026pdoom],
    [XPT Superforecasters (2022)], [Forecasting tournament], [0.38% med. (75th: 1%)], [AI-caused human extinction by 2100], [@karger2023xpt; @narayanan2026unreliable],
    [XPT AI Experts (2022)], [Forecasting tournament], [3.0% med. (IQR: 0.25--12%)], [AI-caused human extinction by 2100], [@karger2023xpt; @narayanan2026unreliable],
    [AI Authors Survey (2023)], [$N=2,778$ published AI researchers], [5% med. (mean 9.0%)], ["Extremely bad" HLMI outcome; 5--10% med. framed], [@grace2025thousands],
    [Toby Ord (2020/2023)], [Philosopher, Oxford Univ.], [10%], [Existential catastrophe, unaligned AI (\~100 yr)], [@ord2020precipice; @ord2024revisited],
    [Geoffrey Hinton (2024)], [Nobel laureate; Univ. of Toronto], [10%--20%], [Extinction or loss of control within \~30 yr], [Interview @danish2026pdoom],
    [Yoshua Bengio (2023)], [Turing laureate; Mila / LawZero], [\~20%], [Catastrophic outcome (HLMI & misuse/misalign.)], [Interview @danish2026pdoom],
    [Dario Amodei (2025)], [CEO, Anthropic], [10%--25%], [Things go "really, really badly" (broad)], [Interview @danish2026pdoom],
    [Paul Christiano (2023)], [Former OpenAI alignment lead], [\~50% (10--20% takeover)], [Irreversible loss within \~10 yr of powerful AI], [Public post @danish2026pdoom],
    [Eliezer Yudkowsky (2023)], [Founder, MIRI], [$>95\%$], [Human extinction from unaligned superintelligence], [Statements @danish2026pdoom],
    [Roman Yampolskiy (2024)], [Univ. of Louisville], [$>99.9\%$], [Catastrophic failure / doom over 100 yr], [Statement @danish2026pdoom],
    table.hline(stroke: 1.0pt + rgb("#12304A")),
  ),
) <tab-estimates>
#v(-0.4em)
#text(size: 7.6pt, fill: rgb("#4A5568"))[_Note:_ Entries compiled from peer-reviewed surveys, forecasting reports, and secondary compilations of dated public statements @danish2026pdoom. As Section 2.3 analyzes, these values do not measure a common event and should not be averaged or directly ranked without normalizing definitions and horizons.]

== Emerging Critiques and the Case for Expected Harm

This vast dispersion---and the rhetorical prominence of raw probabilities---has provoked sharp methodological criticism from both inside and outside the AI safety community. Critics including Stephen Casper have noted in public statements and interviews that raw $p("doom")$ figures lack a strong empirical or evidentiary foundation, that the referent of "doom" is poorly specified, that estimates shift dramatically with the chosen time horizon, and that a single probability offers minimal guidance for prioritizing concrete technical or governance interventions because it omits _when_ and _how_ harms materialize @casper2026commentary @king2024stop @roose2023pdoom. #cite(<narayanan2026unreliable>, form: "prose") similarly argue that existential risk probabilities suffer from both an absent historical reference class (blocking inductive calibration) and the lack of a validated causal theory (blocking deductive derivation), risking "pseudo-quantification" when treated by policymakers as objective measurements. In parallel, scholars of intelligence analysis and national security decision-making emphasize that communicating bare event probabilities without distinguishing analytic confidence, evidentiary basis, and disagreement ranges misleads decision-makers @friedman2012assessing @friedman2018confidence.

As a pragmatic alternative to raw $p("doom")$, Casper has advocated reporting _risk curves_ indexed to explicit harm thresholds and dates---for example, estimating the cumulative probability that AI-triggered events kill more than 90% of the human population by successive future years @casper2026commentary. This recommendation echoes a half-century tradition in probabilistic risk assessment (PRA), where engineers and safety regulators abandoned single failure probabilities in favor of consequence-exceedance curves @farmer1967siting @usnrc1975wash1400 @kaplan1981quantitative.

Yet risk curves, while vastly more informative than scalar thresholds, stop one step short of a decision-theoretic summary metric when policymakers must allocate finite budgets, research talent, or regulatory stringency across competing interventions. This paper proposes completing that bridge by replacing---or systematically supplementing---$p("doom")$ with an _expectation of harm_, $E["Harm"]$, formed by integrating a probability distribution over graded outcomes weighted by an explicit severity or disvalue function. Crucially, this shift does not introduce foreign decision-theoretic machinery into AI safety. Much of the existing philosophical and economic literature on existential risk---from #cite(<bostrom2013priority>, form: "prose") and #cite(<ord2020precipice>, form: "prose") to #cite(<jones2024dilemma>, form: "prose"), #cite(<jones2025spend>, form: "prose"), and #cite(<growiec2026economics>, form: "prose")---already relies on expected-value reasoning to explain why modest probabilities of extreme loss can justify large mitigation investments. Replacing $p("doom")$ with $E["Harm"]$ makes that underlying logic explicit, mathematically coherent, and comparable across risks and interventions.

== Contributions and Paper Structure

This paper makes four contributions. First, it provides a systematic taxonomy and formal diagnosis of the structural pathologies of $p("doom")$ (Section 2), establishing an equivalence pathology for threshold metrics and disentangling four hidden degrees of freedom that contaminate comparisons across speakers. Second, it formalizes $E["Harm"]$ across discrete, continuous, mixed, and dynamic settings (Section 3), unifying Casper's time-indexed threshold curves with Kaplan--Garrick consequence-exceedance curves via a bivariate exceedance surface $R(s, t)$, proving a generalization and longtermist-limit proposition, and embedding second-order epistemic uncertainty and multi-risk portfolio allocation. Third, it illustrates the operational advantages of $E["Harm"]$ using two reproducible stylized models---demonstrating a $3.22 times$ divergence in expected harm at identical $p("doom") = 5\%$ and a complete ranking reversal between near-term governance and long-horizon alignment at identical $p("doom") = 10\%$---and benchmarks AI risk metrics against nuclear, climate, and pandemic risk science (Section 4). Fourth, it candidly examines normative subjectivity, fat-tailed structural uncertainty, and elicitation design (Section 5), positions the proposal relative to longtermism, macroeconomics, and frontier governance (Section 6), and provides a worked operational protocol translating a discrete $4 times 3$ survey matrix into $E["Harm"]$ under competing axiologies (Appendix A).

= Limitations of $p("Doom")$

Although "probability of doom" functions as an accessible shorthand in informal conversation, its mathematical form---a single scalar $Pr(E) in [0, 1]$ attached to an ambiguously defined indicator event $E$---induces three interlocking analytical failures: binary collapse of severity, temporal silence, and cross-speaker non-comparability.

== Binary Collapse and Outcome Gradation

Treating catastrophe as an approximately binary event forces an analyst to draw a single dividing line $s^*$ across a richly structured continuum of adverse futures. Yet plausible downside trajectories from advanced AI differ profoundly in scale, reversibility, and moral character:

+ *Acute, recoverable global shocks and decimation.* AI-enabled cyberattacks on critical infrastructure, engineered biological outbreaks, or escalated conventional and nuclear conflicts could inflict catastrophic near-term casualties---for instance, the 10% ("decimation") or 25% global population loss heuristics proposed by #cite(<kemp2022endgame>, form: "prose")---without extinguishing humanity or permanently arresting civilization.
+ *Protracted stagnation and institutional lock-in.* Rather than causing sudden mortality, advanced AI could entrench totalitarian surveillance, severe economic concentration, or permanent ideological homogeneity, producing a mediocre or low-value human trajectory persisting indefinitely @bostrom2002existential @bostrom2013priority @macaskill2022whatweowe.
+ *Gradual disempowerment.* Humans could survive biologically while progressively losing practical influence over economic, cultural, and political systems through incremental competitive delegation to autonomous systems---an outcome requiring neither sudden capability jumps nor overtly malicious intent @kulveit2025gradual.
+ *Human extinction and irreversible collapse.* Full annihilation of _Homo sapiens_ or an unrecoverable collapse of the biosphere eliminates all subsequent human experience and potential.
+ *Negative-value outcomes (suffering risks).* Some philosophical frameworks distinguish trajectories worse than non-existence---for example, scenarios involving extreme, persistent suffering of biological or digital moral patients---from mere forfeiture of positive potential @bostrom2013priority.

A binary threshold probability cannot distinguish among these states above _or_ below the cutoff. This defect can be stated formally.

#propbox("Proposition 1 (Equivalence Pathology of Threshold Metrics)")[
  Let $cal(P)$ be the space of probability distributions over normalized harm severity $S in [0, 1]$ (with $S = 0$ representing no harm relative to baseline and $S = 1$ representing maximal harm), and let $M_(s^*)(P) = P(S gt.eq s^*)$ denote a threshold metric for fixed cutoff $s^* in (0, 1)$. Then for any fixed value $q = M_(s^*)(P) in (0, 1)$, the expected harm $E_P [S]$ over the equivalence class ${P in cal(P) : P(S gt.eq s^*) = q}$ spans
  $ q s^* lt.eq E_P [S] lt.eq (1 - q) s^* + q, $ <eq-prop1>
  strictly below the upper bound if $P$ has no point mass at $s^*$.
]

#proofblock[
  The lower bound is attained by placing mass $1 - q$ at $S = 0$ and mass $q$ at $S = s^*$, yielding $E[S] = q s^*$. Approaching the upper bound from below, place mass $1 - q$ at $S = s^* - epsilon$ for arbitrarily small $epsilon > 0$ and mass $q$ at $S = 1$, yielding $E[S] = (1 - q)(s^* - epsilon) + q arrow.r s^* + q(1 - s^*)$.
]

The magnitude of this blind spot is striking. At the survey-median value $q = p("doom") = 0.05$ and a high threshold $s^* = 0.90$, Proposition 1 implies that $E_P [S]$ can lie anywhere between $0.045$ and $0.905$---a *twentyfold range*---depending solely on how probability mass is distributed below and above the threshold. Even if an analyst restricts attention exclusively to the 95% "non-doom" regime, a future with near-zero intermediate harm and a future burdened by high odds of severe decimation or partial lock-in receive identical $p("doom")$ scores. Conversely, above $s^*$, an event destroying 90% of value and an event representing complete extinction (or worse) are scored identically. As #cite(<kaplan1981quantitative>, form: "prose") warned in nuclear risk analysis, collapsing an entire consequence distribution into a single indicator number systematically discards the shape of risk that distinguishes manageable crises from civilizational dead ends.

== Temporal Silence and Prioritization Failure

Second, $p("doom")$ is structurally silent on _timing_. Two experts who agree that cumulative existential risk by 2100 equals 10% may hold radically incompatible beliefs about the underlying hazard profile: one may anticipate a sharp surge in risk during the 2030s driven by rapid agentic deployment and competitive racing @hendrycks2023overview, while another may anticipate negligible acute risk before 2050 followed by slow, compounding institutional erosion toward 2080 @kulveit2025gradual.

Ignoring the timing of risk breaks resource allocation for four distinct reasons:

+ *Intervention lead times and durability.* Policy instruments differ sharply in activation lag $delta_a$ and persistence. Incident-reporting mandates, compute-threshold evaluations, and deployment kill-switches can be fielded within 1--3 years, whereas foundational interpretability guarantees, formally verified architectures, and enforceable international arms-control treaties may require 10--20 years to mature. When risk is front-loaded, a slow-maturing optimal safeguard arrives too late; when risk is back-loaded, a temporary near-term patch expires before the hazard peaks.
+ *Cumulative versus per-period risk distortion.* #cite(<thorstad2023highrisk>, form: "prose") demonstrates that framing existential risk as a _cumulative_ probability over long horizons conflates modest per-period hazards with high cumulative failure probabilities and obscures the _per-century_ or _annual_ hazard reductions that feasible contemporary policies can actually achieve.
+ *Competing background hazards.* Risk reductions from addressing AI-specific failure modes interact multiplicatively with unaltered background risks (such as nuclear escalation, engineered pandemics, or natural catastrophes). Because an existential catastrophe can occur at most once, saving humanity from AI risk in year $t$ preserves only the survival probability against non-AI risks over $[t, infinity)$ @thorstad2023highrisk @jones2025spend.
+ *Endogenous wealth, learning, and "time of perils" dynamics.* Macroeconomic analyses show that optimal mitigation timing depends on whether economic growth outpaces risk accumulation @trammell2026growth and on the option value of delaying irreversible deployments while scientific knowledge accumulates @jones2024dilemma. A timeless scalar $p("doom")$ erases all state-dependence of the decision problem.

== Definitional, Conditional, and Horizon Ambiguity

Third, because $p("doom")$ lacks a standardized specification protocol, different speakers routinely answer fundamentally different questions while using the same symbol. This variation spans at least four hidden degrees of freedom (@tab-freedoms).

#figure(
  kind: table,
  caption: [Four hidden degrees of freedom concealed by scalar $p("doom")$ statements.],
  table(
    columns: (1.2fr, 1.55fr, 1.6fr, 2.05fr),
    stroke: none,
    inset: (x: 4.5pt, y: 4.5pt),
    align: (left, left, left, left),
    table.hline(stroke: 1.0pt + rgb("#12304A")),
    table.header([*Hidden Dimension*], [*Common Variant A*], [*Common Variant B*], [*Analytical Effect on Number*]),
    table.hline(stroke: 0.6pt + rgb("#12304A")),
    [1. Outcome Scope], [Strict human extinction ($gt.eq 99\%$--$100\%$ mortality)], [Permanent disempowerment, lock-in, or "things go really badly"], [Broadening scope strictly increases probability (often $2 times$--$5 times$) and mixes unlike severities.],
    [2. Causal Pathway], [Autonomous misaligned power-seeking AI ("rogue AI")], [Any AI-accelerated catastrophe (bio/cyber misuse, war, systemic drift)], [Multi-pathway aggregates exceed single-pathway estimates; obscures targeted remedies.],
    [3. Conditioning Event], [Unconditional (includes odds AGI/ASI is never built)], [Conditional on achieving AGI/HLMI or transformative AI (TAI)], [By Bayes' rule, $P("doom") = P("TAI") dot P("doom" bar.v "TAI")$; conflating them creates spurious disagreement.],
    [4. Horizon & Policy], [Near-term window (10--30 yr), status-quo or _expected_ intervention], [Century / unbounded horizon (100 yr+), fixed current policy], [Longer horizons accumulate hazard; assumptions about future regulatory response flip estimates endogenously.],
    table.hline(stroke: 1.0pt + rgb("#12304A")),
  ),
) <tab-freedoms>

Empirical evidence directly reflects these confounds. In #cite(<carlsmith2022powerseeking>, form: "prose")’s explicit decomposition of existential risk from misaligned power-seeking AI by 2070, multiplying distinct conditional premises yields roughly 5% (later updated upward by the author), making explicit which link in the causal chain drives disagreement. By contrast, public statements compiled in @tab-estimates routinely omit whether the quoted value is conditional on AGI arriving, whether it covers human extinction or broader catastrophic disruption, whether it assumes baseline governance or endogenous adaptation, and over which calendar interval it runs. Two speakers quoting "20%"---one unconditional extinction by 2100, the other conditional severe loss within a decade of building transformative AI---are not in agreement @grace2025thousands @danish2026pdoom.

= Formalizing Expectation of Harm

Replacing $p("doom")$ with an expectation of harm requires moving from an unspecified scalar event probability to a structured triple: an outcome space, a probability measure (ideally resolved over time and causal pathways), and an explicit severity or disvalue function defined relative to a transparent baseline.

== Discrete, Continuous, and Measure-Theoretic Formulations

Let outcomes (world states or civilizational trajectories) be indexed by $i in cal(I)$, each occurring with probability $P_i gt.eq 0$ ($sum_i P_i = 1$) and carrying an associated severity or disvalue $S_i$ measured relative to a specified reference baseline $V_0$: $S_i = V_0 - V_i$. Under this convention, $S_i > 0$ denotes net harm, $S_i = 0$ neutrality, and $S_i < 0$ net upside benefit when evaluating full transformative-AI distributions @cottonbarratt2015definitions. For the discrete outcome space, the expectation of harm is:
$ E["Harm"] = sum_(i in cal(I)) S_i P_i. $ <eq-discrete>
Equivalently, for a continuous severity random variable $S$ with probability density function $p(s)$ over support $cal(S) subset.eq bb(R)$,
$ E["Harm"] = integral_(cal(S)) s p(s) d s. $ <eq-continuous>
Because realistic AI risk distributions combine continuous variation across intermediate harms with discrete atoms (point masses at $s = 0$ for benign outcomes and at $s = S_("max")$ for human extinction), the cleanest unifying representation is the Lebesgue--Stieltjes integral with respect to the cumulative distribution function $F(s) = Pr(S lt.eq s)$:
$ E["Harm"] = integral_(cal(S)) s d F(s) = sum_(j in cal(A)) s_j Delta F(s_j) + integral_(cal(S) without cal(A)) s f_("ac")(s) d s, $ <eq-ls>
where $cal(A)$ indexes any discrete point-mass outcomes with jumps $Delta F(s_j) = F(s_j) - F(s_j^-)$, and $f_("ac")(s)$ is the absolutely continuous density component. Restricting attention strictly to _downside_ harm---$S^+ = max(0, V_0 - V)$---measures expected gross harm, whereas retaining negative values yields full net negative expected value $-E[V - V_0]$. Separating gross downside harm from net expected value prevents severe losses from being silently offset against uncertain utopian upside ("existential hope"; #cite(<cottonbarratt2015definitions>, form: "prose")), while permitting symmetric cost--benefit analysis @jones2024dilemma @growiec2026economics.

Specifying the reference baseline $V_0$ is analytically consequential. Three baselines recur in the literature: (i) _status-quo continuation_ ($V_0^("SQ")$), (ii) _counterfactual non-AI trajectory_ ($V_0^(not "AI")$), and (iii) _full long-term potential_ ($V_0^("pot")$) @bostrom2013priority @ord2020precipice. Because shifting $V_0$ shifts $E["Harm"]$ additively by $Delta V_0$, every published figure should declare its baseline; crucially, policy _differences_ $Delta E["Harm"](a, a') = E[V(a) - V(a')]$ are invariant to constant shifts in $V_0$.

== Severity Units and Axiological Recovery

The severity function $S: Omega arrow.r bb(R)$ translates physical and institutional outcomes into decision-relevant units. Four canonical unit families span the empirical and philosophical literature: (1) _direct fatalities_ ($S^("mort")$); (2) _health-adjusted welfare and monetary valuation_ ($S^("QALY"), S^("VSL")$), anchored to regulatory Value of a Statistical Life benchmarks (e.g., around \$10 million per U.S. statistical life; #cite(<jones2025spend>, form: "prose")); (3) _fraction of long-term potential foregone_ ($S^phi in [0, 1]$), defined as $phi(omega) = (V_0^("pot") - V(omega)) / V_0^("pot")$ @cottonbarratt2015definitions; and (4) _concave / risk-averse welfare loss_ ($S^u$), such as CRRA utility $u(c) = c^(1 - eta) / (1 - eta)$ with $eta > 1$ @weitzman2009modeling @martin2015scylla.

#propbox("Proposition 2 (Generalization and Limiting Behavior)")[
  Consider a severity function $S: [0, 1] arrow.r [0, infinity)$ over normalized harm $s$, with outcomes partitioned into negligible harm ($s approx 0$), intermediate non-existential harms $cal(I)_("int")$ carrying probability $P_("int")$ and conditional mean severity $overline(S)_("int")$, and near-total existential loss $cal(I)_("ext")$ carrying probability $P_("ext")$ and severity $S_("ext")$. Then:
  + *Recovery of $p("doom")$:* If $S(s) = bb(I)(s gt.eq s^*)$, then $E["Harm"] = Pr(S gt.eq s^*) = p("doom")$.
  + *Longtermist tail dominance:* Whenever $P_("ext") S_("ext") / (P_("int") overline(S)_("int")) >> 1$---e.g., when totalist aggregation implies $S_("ext") / overline(S)_("int") gt.approx 10^6$ while $P_("ext") / P_("int") gt.approx 10^(-2)$---expected harm converges asymptotically to $P_("ext") S_("ext")$, recovering the canonical longtermist result @bostrom2013priority @ord2020precipice.
  + *Intermediate-harm dominance:* Whenever $P_("int") overline(S)_("int") gt.approx P_("ext") S_("ext")$---as under near-term mortality baselines, high discount rates, or elevated probabilities of severe lock-in and decimation---$E["Harm"]$ automatically weights intermediate outcomes proportionally without altering the definition of risk.
]

#proofblock[
  Statement (1) holds by definition of the expectation of an indicator random variable. Statements (2) and (3) follow from the law of total expectation over ${cal(I)_0, cal(I)_("int"), cal(I)_("ext")}$ with $S approx 0$ on $cal(I)_0$: $E["Harm"] = P_("ext") S_("ext") (1 + rho)$ where $rho = (P_("int") overline(S)_("int")) / (P_("ext") S_("ext"))$. As $rho arrow.r 0$, $E["Harm"] / (P_("ext") S_("ext")) arrow.r 1$; when $rho gt.eq 1$, intermediate harms account for at least half of expected harm.
]

Proposition 2 clarifies why $E["Harm"]$ resolves persistent cross-camp misunderstanding: scalar $p("doom")$ implicitly embeds the step-function axiology $S(s) = bb(I)(s gt.eq s^*)$, whereas making $S$ explicit allows near-termists, governance pragmatists, economists, and longtermists to share identical probabilistic risk representations while disagreeing transparently about $S$.

== Risk Curves, Exceedance Surfaces, and Dynamic Integration

Classical engineering PRA defines an $F$--$N$ or _consequence-exceedance curve_ $s mapsto R(s, T)$ at fixed horizon $T$ @farmer1967siting @usnrc1975wash1400 @kaplan1981quantitative, while #cite(<casper2026commentary>, form: "prose") advocates a _time-indexed threshold risk curve_ $t mapsto R(s_k, t)$ at fixed harm threshold $s_k$. These are orthogonal cross-sections of a single *bivariate exceedance surface*:
$ R(s, t) = Pr(max_(0 lt.eq u lt.eq t) H(u) gt.eq s) = Pr(tau_s lt.eq t), $ <eq-surface>
where $H(u) gt.eq 0$ is cumulative (or peak-irreversible) AI-triggered harm realized by time $u$, and $tau_s = inf{u gt.eq 0 : H(u) gt.eq s}$ is the first-passage time across threshold $s$. For any non-negative severity random variable at fixed horizon $T$, the *tail-integral identity* converts the exceedance curve directly into expected harm:
$ E["Harm"(T)] = integral_0^infinity R(s, T) d s, $ <eq-tail>
and for ordered thresholds $0 = s_0 < s_1 < dots.c < s_K$ with non-decreasing severities $0 = S_0 lt.eq S_1 lt.eq dots.c lt.eq S_K$, Abel summation yields the exact discrete counterpart:
$ E["Harm"(T)] = sum_(k=1)^K (S_k - S_(k-1)) R(s_k, T) = sum_(k=1)^K S_k [R(s_k, T) - R(s_(k+1), T)], $ <eq-abel>
with $R(s_(K+1), T) equiv 0$. Incorporating temporal dynamics yields the instantaneous *hazard rate*
$ h_(s)(t) = -(partial)/(partial t) ln(1 - R(s, t)) = (f_(tau_s)(t)) / (1 - R(s, t)), $ <eq-hazard>
so that $R(s, t) = 1 - exp(-integral_0^t h_(s)(u) d u)$. Adding a discount factor $e^(-r t)$ ($r = 0$ for time-neutrality) and an independent competing background-hazard survival probability $Q_("bg")(t) = exp(-integral_0^t h_("bg")(u) d u)$ yields *time-weighted expected harm*:
$ E_r ["Harm"] = integral_0^infinity integral_0^T e^(-r t) Q_("bg")(t) (partial R(s, t)) / (partial t) d t d s. $ <eq-dynamic>

Three extensions complete the formalization: (i) _causal pathway decomposition_ $E["Harm"] = sum_(m=1)^M E["Harm"_m]$ across mutually exclusive primary pathways (or competing-risks hazard summation $h_("tot")(t) = sum_m h_(m)(t)$ for overlapping hazards; #cite(<hendrycks2023overview>, form: "prose")); (ii) _second-order epistemic uncertainty_, following #cite(<kaplan1981quantitative>, form: "prose")’s level-2 risk family $bb(E)_pi [integral s d F_(theta)(s)]$, pairing point expectations with credible bands across structural models $theta$; and (iii) _tail-dispersion summaries_ such as Conditional Value at Risk, $"CVaR"_alpha = (1)/(1 - alpha) integral_alpha^1 F^(-1)(p) d p$.

== Decision-Theoretic Resource Allocation

In subjective expected utility theory @vnm1944theory @savage1954foundations, risk governance selects a portfolio $a in cal(A)$ maximizing net expected welfare relative to status quo $a_0$:
$ Delta W(a) = (E["Harm" bar.v a_0] - E["Harm" bar.v a]) - C(a) - Delta B(a), $ <eq-welfare>
where $C(a)$ denotes direct economic, institutional, and liberty costs and $Delta B(a)$ captures foregone positive benefits @jones2024dilemma. At an interior optimum over continuous expenditures $x_j$, marginal expected harm averted per benefit-adjusted dollar equalizes across funded measures:
$ (- (partial E["Harm"]) / (partial x_j)) / (1 + (partial B) / (partial x_j)) = lambda quad forall j "with" x_j > 0. $ Crucially, under multiple interdependent catastrophes---AI, biosecurity, nuclear conflict, extreme climate change---#cite(<martin2015scylla>, form: "prose") prove that standalone cost--benefit tests fail because averting one catastrophe alters the marginal value of averting others ("benefits add, but costs multiply" under CRRA losses). Operating directly in additive welfare or utility-loss units accommodates such interdependence natively.

= Advantages

== Outcome Gradation

The first practical advantage of $E["Harm"]$ is restoring visibility to intermediate catastrophes and non-extinction lock-in trajectories. @fig-gradation illustrates this with two stylized continuous severity distributions over $s in [0, 1]$ with doom threshold $s^* = 0.90$, both constructed analytically so that $R_(A)(0.90) = R_(B)(0.90) = 0.050000$---identical $p("doom") = 5.0\%$ matching #cite(<grace2025thousands>, form: "prose").

#figure(
  image("figures/fig1_severity_gradation.png", width: 100%),
  caption: [Stylized illustration of severity-gradation blindness in binary threshold metrics. *(a)* Profile A (bimodal tail-concentrated: 87% near-zero, 8% moderate shock, 5% tail on $[0.90, 1.0]$) versus Profile B (heavy intermediate and lock-in: 42% near-zero, 38% decimation/shock, 15% severe lock-in, identical 5% tail). Inset zooms into $s gt.eq 0.20$. *(b)* Exceedance risk curves $R(s) = Pr(S gt.eq s)$ intersecting at $(0.90, 0.05)$. Shaded areas equal expected harm via @eq-tail: $E["Harm"]_A = 0.101$ vs. $E["Harm"]_B = 0.326$, a $3.22 times$ divergence invisible to $p("doom")$. Analytical illustration, not an empirical forecast.],
) <fig-gradation>

The common catastrophic tail above $s^* = 0.90$ has conditional mean $0.968$ and contributes exactly $0.0484$ to expected harm under both profiles. Below $s^*$, however, Profile A assigns only 5.9% probability to $[0.20, 0.90)$ and 0.7% to $[0.50, 0.90)$, whereas Profile B assigns 50.6% to $[0.20, 0.90)$ and 24.4% to $[0.50, 0.90)$. Integrating via @eq-tail yields $E["Harm"]_A = 0.1012$ and $E["Harm"]_B = 0.3259$---an absolute gap of $0.2247$ and a *$3.22 times$ ratio*.

== Temporal Resolution and Dynamic Prioritization

The second advantage is making risk _timing_ explicit. @fig-temporal compares two stylized cumulative exceedance curves $R(s^*, t)$ over $t in [2025, 2100]$ calibrated to reach the *exact same* endpoint $R(s^*, 2100) = 10.0\%$ (matching #cite(<ord2020precipice>, form: "prose")’s century estimate for unaligned AI).

#figure(
  image("figures/fig2_temporal_risk_curves.png", width: 100%),
  caption: [Stylized illustration of temporal silence and intervention preference reversal at fixed cumulative $p("doom") = 10.0\%$. *(a)* Cumulative exceedance curves $R(s^*, t)$ for Trajectory 1 (front-loaded acute hazard, Gamma peak 2037) and Trajectory 2 (back-loaded gradual accumulation, Beta peak 2080), diverging sharply by 2050 ($8.9\%$ vs. $0.5\%$) before converging identically to $10.0\%$ in 2100. *(b)* Instantaneous hazard rates $h_1(t), h_2(t)$ (per $1,000 "yr"^(-1)$) overlaid with windows of Intervention I (rapid governance/eval safeguards, 2027--2047, $-30\%$ hazard) and Intervention II (foundational alignment/global treaty, 2040--2100, $-45\%$ hazard). *(c)* Cumulative risk averted $Delta R(s^*, 2100)$ in percentage points (pp): Intervention I dominates on Trajectory 1 ($2.35$ vs. $2.06$ pp); Intervention II dominates on Trajectory 2 ($4.34$ vs. $0.08$ pp). Analytical illustration, not an empirical forecast.],
) <fig-temporal>

Identical $p("doom") = 10.0\%$ masks an *eighteenfold mid-century gap*: by 2050, cumulative risk reaches $8.93\%$ on Trajectory 1 versus $0.48\%$ on Trajectory 2 ($2.41\%$ vs. $0.01\%$ by 2035). On Trajectory 1, Intervention I lowers cumulative risk to $7.65\%$ (*$2.35$ pp averted*, $23.5\%$ relative), beating Intervention II ($7.94\%$, *$2.06$ pp averted*, $20.6\%$ relative); adding a 2% per year discount rate widens the advantage ($1.83$ vs. $1.35$ pp discounted). On Trajectory 2, Intervention I expires before the hazard peaks, averting only *$0.08$ pp* ($0.8\%$ relative; $0.06$ pp discounted at $2\%$), whereas Intervention II averts *$4.34$ pp* ($43.4\%$ relative; $1.69$ pp discounted at $2\%$)---over *$54 times$* greater undiscounted impact. Rational allocation under epistemic uncertainty across both profiles therefore diversifies across lags rather than betting exclusively on either horizon.

== Decision Relevance and Economic Transparency

A third advantage of $E["Harm"]$ is alignment with macroeconomic cost--benefit analysis. #cite(<jones2025spend>, form: "prose") notes that U.S. regulatory agencies routinely value a statistical life around \$10 million; avoiding even a $1\%$ mortality risk implies a willingness to pay of roughly \$100,000 per person---exceeding 100% of annual per capita GDP---so that over a two-decade arrival window, annual investments around 5% of GDP can be justified depending on effectiveness. In a full dynamic calibration, #cite(<jones2025spend>, form: "prose") finds that for most scenarios considered, spending *at least 1% of GDP annually* to mitigate AI existential risk is justified _purely on the welfare of the currently living generation_. Introducing modest intergenerational altruism ($N_F = 1$ effective future generation at $V_F = 2 V_(t+1)$) raises optimal spending in one calibrated case from 15.8% to 29.5% of GDP @jones2025spend. Complementary analyses by #cite(<jones2024dilemma>, form: "prose"), #cite(<trammell2026growth>, form: "prose"), and #cite(<growiec2026economics>, form: "prose") reinforce that society invests in safety because probability times stakes is large relative to marginal cost---and conversely signals _against_ heavy spending whenever both risk and mitigation effectiveness are low @jones2025spend.

== Communication and Interoperability Across High-Hazard Domains

Fourth, $E["Harm"]$ harmonizes AI risk assessment with the analytical vocabulary used across mature high-hazard domains (@tab-domains).

#figure(
  kind: table,
  caption: [Cross-domain comparison of quantitative catastrophic risk frameworks.],
  table(
    columns: (1.05fr, 1.25fr, 1.0fr, 1.1fr, 1.15fr, 1.0fr),
    stroke: none,
    inset: (x: 4pt, y: 4.2pt),
    align: (left, left, left, left, left, left),
    table.hline(stroke: 1.0pt + rgb("#12304A")),
    table.header([*Domain*], [*Primary Metric(s)*], [*Severity Unit(s)*], [*Temporal Structure*], [*Tail Uncertainty*], [*Key Refs.*]),
    table.hline(stroke: 0.6pt + rgb("#12304A")),
    [Nuclear Safety (PRA)], [$F$--$N$ / Farmer curves; CDF; expected deaths], [Curies; deaths ($N$); cost], [Annual freq. (/reactor-yr); plant life], [Level-2 curve family; Bayesian updates], [@farmer1967siting; @usnrc1975wash1400; @kaplan1981quantitative],
    [Climate Economics (IAMs)], [Social Cost of Carbon; expected damage], [% GDP; welfare-eq.; deaths], [Century paths ($2020$--$2200+$), rate $r$], [Fat-tail analysis; $gt.eq 10$--$25\%$ pop. scenarios], [@weitzman2009modeling; @nordhaus2017revisiting; @kemp2022endgame; @barrage2024dice],
    [Pandemic & Biosecurity], [Return period; exceedance; expected QALYs], [Deaths; QALYs; GDP lost], [Annual rate $lambda$; lifetime $P_("life")$], [Extreme-value tails; multi-model bounds], [@millett2017biosecurity; @marani2021epidemics],
    [AI Risk (Legacy)], [Scalar $p("doom")$], [Implicit binary cutoff], [Usually omitted], [Rarely reported], [@roose2023pdoom; @danish2026pdoom],
    [AI Risk (Proposed)], [$E["Harm"]$, $R(s,t)$, $"CVaR"_alpha$, pathway sum], [Lives/QALYs, VSL/GDP, $phi$, CRRA], [Horizons $t_m$; hazards $h_(s)(t)$; lags], [Epistemic bands $pi(theta)$; axiology tables], [This paper; @casper2026commentary],
    table.hline(stroke: 1.0pt + rgb("#12304A")),
  ),
) <tab-domains>

In nuclear engineering, #cite(<farmer1967siting>, form: "prose") and #cite(<usnrc1975wash1400>, form: "prose") established limit lines relating accident frequency to consequence. In climate policy, IAMs price marginal damages via the Social Cost of Carbon @nordhaus2017revisiting @barrage2024dice while fat-tail theorists @weitzman2009modeling and catastrophic-scenario studies @kemp2022endgame examine extreme tails inside that same architecture. In epidemiology, #cite(<marani2021epidemics>, form: "prose") estimate a 523-year mean recurrence time for unconstrained extreme epidemics (17% lifetime probability over 100 years, or 44% under tripled emergence rates), while #cite(<millett2017biosecurity>, form: "prose") assess biosecurity in expected cost per QALY saved (from roughly \$0.12--\$1,600 including future generations to \$110,000--\$16 million per life-year in conservative near-term discounted models). Adopting $E["Harm"]$ and $R(s, t)$ brings AI governance into this shared scientific standard.

= Challenges and Subjectivity

== Normative Contestability in the Severity Function $S$

Unlike a physical event probability, $S$ encodes explicit value judgments across four axes: (i) _population ethics and future generations_ @parfit1984reasons @bostrom2013priority @greaves2021strong; (ii) _social time discounting_ ($r = 0\%$ vs. $2\%$--$5\%$; #cite(<nordhaus2017revisiting>, form: "prose"); #cite(<millett2017biosecurity>, form: "prose")); (iii) _disvalue of lock-in versus extinction_ @macaskill2022whatweowe @kulveit2025gradual; and (iv) _moral patienthood and suffering states_. Crucially, $p("doom")$ does not avoid these value judgments---it buries them inside an unstated binary cutoff. @fig-axiology holds the *empirical probability matrix fixed* (matching Appendix A, where $R(s_4, 2100) = 5.0\%$) while varying $S$ explicitly.

#figure(
  image("figures/fig3_axiology_sensitivity.png", width: 100%),
  caption: [*(a)* Empirical heterogeneity of published $p("doom")$ estimates on a log scale, grouped by stated definition and horizon (arrows denote bounds; dotted interval on Christiano marks separate 10--20% takeover estimate; #cite(<grace2025thousands>, form: "prose") plots median 5% circle and mean 9% diamond). *(b)* Stylized axiological decomposition of total $E["Harm"]$ on the *exact same* 4-tier discrete distribution from Appendix A ($P_1=26\%$ disruption, $P_2=10\%$ decimation, $P_3=9\%$ lock-in, $P_4=5\%$ extinction; 50% below Tier 1). Near-term direct welfare ($E = 0.792$ B life-eq.) spreads weight across all tiers (6.6%, 18.9%, 22.7%, 51.8%); bounded intergenerational welfare ($E = 0.1197 phi$) assigns near-equal weight to lock-in (41.4%) and extinction (41.8%); totalist longtermism ($10^(16)$ life-eq. benchmark, $E = 7.70 times 10^(14)$ lives-eq.) shrinks recoverable shocks to $<0.001\%$ while keeping 35.1% on lock-in and 64.9% on extinction. Panel (a) shows verified empirical/public sources; Panel (b) is an illustrative worked calculation.],
) <fig-axiology>

Even holding probabilities constant, moving from a living-cohort metric to a bounded intergenerational metric elevates permanent lock-in from 22.7% to 41.4% of total expected harm---virtually tying extinction (41.8%). Moving further to a conservative totalist benchmark ($10^(16)$ lives-eq., ignoring space colonization; #cite(<bostrom2013priority>, form: "prose")) collapses recoverable shocks (Tiers 1--2) below $0.001\%$ while keeping 35.1% on permanent lock-in (when valued at 30% of potential) and 64.9% on extinction. Valuing lock-in at 10% instead pushes extinction above 85% while leaving recoverable shocks negligible.

== Deep Epistemic Uncertainty, Fat Tails, and Pascalian Sensitivity

No shift in notation creates empirical data where none exists. As #cite(<narayanan2026unreliable>, form: "prose") emphasize, forecasting unprecedented technological catastrophes lacks both a robust historical reference class and a consensual causal theory; calibration feedback loops are absent. Consequently, $E["Harm"]$ remains a *subjective decision-theoretic summary statistic*, not a physical measurement. Extreme severity functions also interact dangerously with fat-tailed uncertainty: #cite(<weitzman2009modeling>, form: "prose")’s "Dismal Theorem" demonstrates how structural parameter uncertainty induces fat-tailed predictive distributions that can cause expected-utility divergence, while #cite(<tarsney2023epistemic>, form: "prose") warns of "Pascalian fanaticism," where uncalibratable decimals ($10^(-6)$ vs. $10^(-7)$) overwhelm well-evidenced near-term interventions.

Three safeguards mitigate these hazards: (1) _never report bare $E["Harm"]$ alone_---pair expectations with underlying risk curves $R(s, t)$, epistemic credible bands across models $theta$, and tier decompositions; (2) _attach explicit analytic confidence ratings_ separating evidentiary reliability, disagreement range, and responsiveness to new evidence @friedman2018confidence @bengio2026iasr; and (3) _test cross-axiological robustness_, prioritizing policies that score well under both near-term VSL and longtermist benchmarks.

== Practical Operationalization: From Scalar Surveys to Multi-Threshold Elicitation

To balance rigor against cognitive burden, future expert surveys---building on #cite(<grace2025thousands>, form: "prose") and #cite(<karger2023xpt>, form: "prose")---should implement #cite(<casper2026commentary>, form: "prose")’s threshold risk-curve proposal through a compact multi-threshold, multi-horizon matrix (@tab-survey).

#figure(
  kind: table,
  caption: [Prototype multi-threshold, multi-horizon elicitation matrix separating descriptive forecasts from normative weighting.],
  table(
    columns: (3.15fr, 0.72fr, 0.72fr, 0.72fr, 0.95fr),
    stroke: none,
    inset: (x: 4.5pt, y: 4.5pt),
    align: (left, center, center, center, center),
    table.hline(stroke: 1.0pt + rgb("#12304A")),
    table.header([*Harm Tier & Operational Threshold (Physical / Institutional Anchor)*], [*By 2035*], [*By 2055*], [*By 2100*], [*Confidence (E/R/U)*]),
    table.hline(stroke: 0.6pt + rgb("#12304A")),
    [*Tier 1 --- Severe Global Disruption:* AI-triggered event(s) causing $gt.eq 1\%$ global mortality eq. (\~80M deaths) or $gt.eq 10\%$ GDP loss, recoverable], [[ $dot$ ]%], [[ $dot$ ]%], [[ $dot$ ]%], [[L/M/H]],
    [*Tier 2 --- Global Catastrophe / Decimation:* $gt.eq 10\%$ global population loss eq. (\~800M deaths; #cite(<kemp2022endgame>, form: "prose")) or multi-year core infrastructure collapse], [[ $dot$ ]%], [[ $dot$ ]%], [[ $dot$ ]%], [[L/M/H]],
    [*Tier 3 --- Permanent Lock-in / Disempowerment:* Humans survive, but AI enables irreversible loss of collective agency or value lock-in lasting centuries], [[ $dot$ ]%], [[ $dot$ ]%], [[ $dot$ ]%], [[L/M/H]],
    [*Tier 4 --- Human Extinction / Near-Total Loss:* $gt.eq 99\%$ population loss or permanent end of Earth-originating civilization], [[ $dot$ ]%], [[ $dot$ ]%], [[ $dot$ ]%], [[L/M/H]],
    table.hline(stroke: 1.0pt + rgb("#12304A")),
  ),
) <tab-survey>
#v(-0.4em)
#text(size: 7.6pt, fill: rgb("#4A5568"))[_Required metadata:_ (i) Conditional vs. unconditional framing (separate item for $P("TAI by " t)$); (ii) Policy baseline (current trajectory vs. expected governance adaptation); (iii) Optional pathway shares (misuse, misalignment, gradual systemic, conflict escalation); (iv) Analytic confidence triad: *E* = evidentiary reliability, *R* = range of reasonable disagreement (80% interval), *U* = update responsiveness to near-term tests @friedman2018confidence.]

@tab-survey enforces monotonicity ($R(s_k, t_m) gt.eq R(s_(k+1), t_m)$ and $R(s_k, t_m) lt.eq R(s_k, t_(m+1))$), separates descriptive beliefs from moral philosophy, enables Bayes-rule conversion between conditional and unconditional estimates, and preserves qualitative epistemic-confidence reporting.

= Relation to Existing Work

== Longtermist Moral Philosophy and Existential Risk Theory

Our proposal is deliberately evolutionary: it refines presentation and operationalization rather than departing from the expected-value foundation already embedded in existential risk theory. #cite(<bostrom2002existential>, form: "prose") defined existential risk to cover both extinction and permanent, drastic curtailment of humanity's potential, and #cite(<bostrom2013priority>, form: "prose") evaluated mitigation explicitly in expected-value terms using conservative non-spacefaring benchmarks ($>10^(16)$ future lives); #cite(<bostrom2014superintelligence>, form: "prose") further synthesized strategic pathways through which superintelligent systems could pose extinction or lock-in hazards. #cite(<cottonbarratt2015definitions>, form: "prose") critiqued binary definitions directly and proposed an expectation-based formulation in expected fraction of potential lost---paralleling @eq-discrete and $phi$-units---alongside "existential hope." #cite(<ord2020precipice>, form: "prose") estimated roughly a 1-in-6 total existential risk this century (1-in-10 for unaligned AI) against $<0.001\%$ of gross world product spent on targeted mitigation (revisited in #cite(<ord2024revisited>, form: "prose")), while #cite(<macaskill2022whatweowe>, form: "prose") and #cite(<greaves2021strong>, form: "prose") anchor longtermism in expected value including lock-in. Conversely, critiques by #cite(<thorstad2023highrisk>, form: "prose") and #cite(<tarsney2023epistemic>, form: "prose") show precisely why bare $p("doom")$ obscures the structural assumptions that drive real cost-effectiveness.

== Formal Economics of Transformative AI and Global Catastrophes

Welfare economics has long modeled catastrophic risk via expected utility and expected damages: #cite(<matheny2007reducing>, form: "prose") calculated expected value per dollar reducing extinction risk; #cite(<weitzman2009modeling>, form: "prose") characterized fat-tailed structural uncertainty; and #cite(<martin2015scylla>, form: "prose") solved multi-catastrophe portfolio interdependence. In transformative-AI economics, #cite(<jones2024dilemma>, form: "prose") weighs growth against catastrophic loss, #cite(<jones2025spend>, form: "prose") calibrates optimal GDP mitigation shares via standard VSL benchmarks, #cite(<trammell2026growth>, form: "prose") model "time of perils" dynamics, and #cite(<growiec2026economics>, form: "prose") evaluate welfare across dynamic scenarios despite invoking "$p("doom")$" in their title. Shifting AI safety discourse to $E["Harm"]$ aligns common terminology with the quantity these formal models already optimize.

== Frontier AI Governance, Evaluations, and Risk Science

Finally, this paper synthesizes structured threat decomposition @carlsmith2022powerseeking @hendrycks2023overview, gradual-disempowerment frameworks @kulveit2025gradual, and international consensus syntheses. Notably, the _International AI Safety Report_ series @bengio2025iasr @bengio2026iasr deliberately avoids reporting a consensus $p("doom")$, organizing evidence instead around risk pathways, capability trends, and safeguard efficacy. Combining #cite(<casper2026commentary>, form: "prose")’s threshold risk curves with #cite(<kaplan1981quantitative>, form: "prose")’s risk triplets $chevron.l "scenario", "likelihood", "consequence" chevron.r$ links empirical safety evaluations, governance policy, and decision theory inside one coherent reporting standard.

= Conclusion

As conversational shorthand, $p("doom")$ succeeded in focusing global attention on the possibility that advanced artificial intelligence could inflict irreversible civilizational harm. As an analytical metric, however, it is too coarse to bear the weight increasingly placed upon it. By collapsing graded outcomes into an ambiguous binary cutoff, remaining silent on timing, and leaving conditioning events and horizons unspecified, raw $p("doom")$ obscures the distinctions that govern sound prioritization and cross-domain comparability.

Replacing---or systematically supplementing---$p("doom")$ with an expectation of harm, $E["Harm"]$, built atop an explicit bivariate exceedance surface $R(s, t)$, preserves the core insight that small probabilities of immense loss matter while improving precision for analysis and policy. Subjectivity and deep uncertainty remain, but move from hidden rhetorical defaults into explicit, auditable parameters. Three concrete steps follow: (1) *Survey designers and forecasters* should transition to multi-threshold, multi-horizon exceedance matrices (@tab-survey) paired with $P("TAI")$, policy-baseline declarations, and analytic confidence ratings; (2) *Researchers and economists* should report pathway-decomposed risk curves alongside $E["Harm"]$ across at least two explicit axiologies plus $"CVaR"_alpha$; and (3) *Policymakers and standards bodies* should require concrete harm scenarios, conditional likelihoods, severity distributions, timing windows, and confidence disclosures rather than anchoring regulations or budgets on bare, undefined $p("doom")$ quotations.

// ---------------- Appendix A ----------------
#set heading(numbering: none)
= Appendix A: Worked Operational Protocol --- Deriving $E["Harm"]$ from a Discrete Risk-Curve Survey Response <app-worked>

Consider an illustrative analyst whose elicited cumulative exceedance matrix $R(s_k, t_m) = Pr("Harm by " t_m gt.eq s_k)$ fills out @tab-survey, yielding @tab-app-matrix (whose bottom-right cell reproduces $p("doom") = R(s_4, 2100) = 5.0\%$). This example matches @fig-axiology (b) exactly.

#figure(
  kind: table,
  caption: [Illustrative elicited cumulative exceedance matrix $R(s_k, t_m)$, incremental period probabilities $Delta_t R$, and disjoint 2100 outcome-bin probabilities $P_k$.],
  {
    set text(size: 7.7pt)
    table(
      columns: (2.05fr, 0.80fr, 0.80fr, 0.80fr, 0.70fr, 0.70fr, 0.74fr, 0.88fr),
      stroke: none,
      inset: (x: 3.8pt, y: 4.0pt),
      align: (left, center, center, center, center, center, center, center),
      table.hline(stroke: 1.0pt + rgb("#12304A")),
      table.header([*Harm Tier ($k$)*], [*$R(s_k,)$*\ *2035*], [*$R(s_k,)$*\ *2055*], [*$R(s_k,)$*\ *2100*], [*$Delta$*\ *25--35*], [*$Delta$*\ *35--55*], [*$Delta$*\ *55--00*], [*Bin $P_k$*\ *(2100)*]),
    table.hline(stroke: 0.6pt + rgb("#12304A")),
    [Tier 1: Severe disruption ($gt.eq 1\%$ pop.)], [0.180], [0.360], [0.500], [0.180], [0.180], [0.140], [$P_1 = 0.260$],
    [Tier 2: Decimation ($gt.eq 10\%$ pop.)], [0.060], [0.150], [0.240], [0.060], [0.090], [0.090], [$P_2 = 0.100$],
    [Tier 3: Permanent lock-in / disemp.], [0.020], [0.070], [0.140], [0.020], [0.050], [0.070], [$P_3 = 0.090$],
      [Tier 4: Extinction ($gt.eq 99\%$ loss)], [0.005], [0.025], [0.050], [0.005], [0.020], [0.025], [$P_4 = 0.050$],
      table.hline(stroke: 1.0pt + rgb("#12304A")),
    )
  },
) <tab-app-matrix>
#v(-0.4em)
#text(size: 7.5pt, fill: rgb("#4A5568"))[_Note:_ $P_k = R(s_k, 2100) - R(s_(k+1), 2100)$ with $R(s_5, 2100) equiv 0$, and $P_0 = 1 - R(s_1, 2100) = 0.500$, verifying $sum_(k=0)^4 P_k = 1.000$.]

Applying @eq-abel across three monotonically non-decreasing severity vectors $0 = S_0 lt.eq S_1 lt.eq S_2 lt.eq S_3 lt.eq S_4$ yields @tab-app-axiology, confirming identical totals via both direct bin summation $sum_k P_k S_k$ and Abel summation $sum_k Delta S_k R(s_k, 2100)$.

#figure(
  kind: table,
  caption: [Expected harm decomposition at $T = 2100$ across three explicit severity functions (fixed matrix from @tab-app-matrix).],
  {
    set text(size: 7.5pt)
    table(
      columns: (1.28fr, 1.16fr, 1.16fr, 1.24fr, 0.84fr, 1.00fr),
      stroke: none,
      inset: (x: 4.0pt, y: 4.2pt),
      align: (left, center, center, center, center, center),
      table.hline(stroke: 1.0pt + rgb("#12304A")),
      table.header([*Axiology (Units)*], [*$[S_1, S_2,$*\ *$S_3, S_4]$*], [*$[Delta S_1, Delta S_2,$*\ *$Delta S_3, Delta S_4]$*], [*$[P_1 S_1, P_2 S_2,$*\ *$P_3 S_3, P_4 S_4]$*], [*$E["Harm"]$*], [*Shares (%)*\ *$[T_1..T_4]$*]),
      table.hline(stroke: 0.6pt + rgb("#12304A")),
      [1. Near-Term Direct\ (B lives-eq.)], [[0.20, 1.50,\ 2.00, 8.20]], [[0.20, 1.30,\ 0.50, 6.20]], [[0.052, 0.150,\ 0.180, 0.410]], [*0.792*], [[6.57, 18.94,\ 22.73, 51.77]],
      [2. Bounded Intergen.\ ($phi$ units)], [[0.02, 0.15,\ 0.55, 1.00]], [[0.02, 0.13,\ 0.40, 0.45]], [[0.0052, 0.0150,\ 0.0495, 0.0500]], [*0.1197*], [[4.34, 12.53,\ 41.35, 41.77]],
      [3. Totalist Longtermist\ (lives-eq.)], [[$2 times 10^8$, $1.5 times 10^9$,\ $3 times 10^(15)$, $10^(16)$]], [[$2 times 10^8$, $1.3 times 10^9$,\ $3.00 times 10^(15)$, $7 times 10^(15)$]], [[$5.2 times 10^7$, $1.5 times 10^8$,\ $2.7 times 10^(14)$, $5.0 times 10^(14)$]], [*$7.70 times 10^(14)$*], [[0.00, 0.00,\ 35.06, 64.94]],
      table.hline(stroke: 1.0pt + rgb("#12304A")),
    )
  },
) <tab-app-axiology>
#v(-0.4em)
#text(size: 7.5pt, fill: rgb("#4A5568"))[_Note:_ Abel summation check matches direct sums identically in every row. Exact Axiology 3 total is $770,000,202,000,000$ lives-eq. with $Delta S_3 = 2,999,998,500,000,000$. Rounded shares may differ from 100.00% by $plus.minus 0.01\%$.]

Finally, comparing three equal-cost interventions shifting probability mass to $P_0$ by 2100---Policy $alpha$ (bio/cyber resilience: $-5.0$ pp on $P_2$), Policy $beta$ (extreme loss-of-control safeguards: $-1.0$ pp on $P_4$), and Policy $gamma$ (democratic anti-lock-in checks: $-2.0$ pp on $P_3$)---yields exact rankings via $Delta E["Harm"] = |Delta P_k| S_k$:

- *Axiology 1 (B lives-eq.):* $alpha = 0.0750$, $beta = 0.0820$, $gamma = 0.0400 ==> beta succ alpha succ gamma$.
- *Axiology 2 ($phi$ units):* $alpha = 0.0075$, $beta = 0.0100$, $gamma = 0.0110 ==> gamma succ beta succ alpha$.
- *Axiology 3 (lives-eq.):* $alpha = 7.50 times 10^7$, $beta = 1.00 times 10^(14)$, $gamma = 6.00 times 10^(13) ==> beta succ gamma succ alpha$.

Under scalar $p("doom") = 5\%$, Policies $alpha$ and $gamma$ are completely invisible, and the source of disagreement among Axiologies 1, 2, and 3 remains hidden; under $E["Harm"]$, every factual belief and normative weight sits openly in the ledger.

#v(0.5em)
#set text(size: 7.9pt)
#set par(leading: 0.45em, spacing: 0.40em)
#bibliography("references.bib", title: "References", style: "apa")

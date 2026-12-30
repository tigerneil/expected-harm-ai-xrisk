import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Measure.Real
import Mathlib.Probability.CDF
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

/-!
# Core Definitions: Outcome Spaces, Baselines, Severity Units, and Conditioning

Formalizes Sections 2.3 (Table 2), 3.1 (Eqs. 1–3), and 3.2 of *"From Probability
to Expectation: Replacing p(Doom) with Expected Harm in AI Existential Risk
Assessment"*.
-/

open MeasureTheory ProbabilityTheory BigOperators

namespace ExpectedHarm

/-! ## 1. Discrete Probability Distributions and Expected Harm (Eq. 1) -/

/-- A discrete probability distribution over a finite outcome type `ι`. -/
structure DiscreteDist (ι : Type*) [Fintype ι] where
  /-- Probability mass assigned to each outcome. -/
  prob : ι → ℝ
  /-- Non-negativity of probabilities. -/
  prob_nonneg : ∀ i, 0 ≤ prob i
  /-- Normalization to unit total probability mass. -/
  prob_sum_one : ∑ i, prob i = 1

namespace DiscreteDist

variable {ι : Type*} [Fintype ι]

lemma prob_le_one (P : DiscreteDist ι) (i : ι) : P.prob i ≤ 1 := by
  have hle : P.prob i ≤ ∑ j : ι, P.prob j :=
    Finset.single_le_sum (fun j _ => P.prob_nonneg j) (Finset.mem_univ i)
  linarith [P.prob_sum_one]

/-- Discrete expected harm `E[Harm] = ∑_i S_i · P_i` (Eq. 1). -/
def expectedHarm (P : DiscreteDist ι) (S : ι → ℝ) : ℝ :=
  ∑ i, S i * P.prob i

/-- Discrete threshold probability `p(doom) = ∑_{i : S_i ≥ s*} P_i`. -/
noncomputable def pDoom (P : DiscreteDist ι) (S : ι → ℝ) (sStar : ℝ) : ℝ :=
  by
    classical
    exact ∑ i ∈ Finset.univ.filter (fun i => sStar ≤ S i), P.prob i

lemma pDoom_eq_sum_ite (P : DiscreteDist ι) (S : ι → ℝ) (sStar : ℝ) :
    P.pDoom S sStar = ∑ i, (if sStar ≤ S i then P.prob i else 0) := by
  classical
  simp [pDoom, Finset.sum_filter]

lemma pDoom_nonneg (P : DiscreteDist ι) (S : ι → ℝ) (sStar : ℝ) :
    0 ≤ P.pDoom S sStar := by
  classical
  rw [pDoom_eq_sum_ite]
  exact Finset.sum_nonneg fun i _ => by split_ifs <;> [exact P.prob_nonneg i; exact le_rfl]

lemma pDoom_le_one (P : DiscreteDist ι) (S : ι → ℝ) (sStar : ℝ) :
    P.pDoom S sStar ≤ 1 := by
  classical
  rw [pDoom_eq_sum_ite, ← P.prob_sum_one]
  exact Finset.sum_le_sum fun i _ => by split_ifs <;> [exact le_rfl; exact P.prob_nonneg i]

lemma expectedHarm_const (P : DiscreteDist ι) (c : ℝ) :
    P.expectedHarm (fun _ => c) = c := by
  simp [expectedHarm, ← Finset.mul_sum, P.prob_sum_one]

lemma expectedHarm_add (P : DiscreteDist ι) (S₁ S₂ : ι → ℝ) :
    P.expectedHarm (fun i => S₁ i + S₂ i) = P.expectedHarm S₁ + P.expectedHarm S₂ := by
  simp [expectedHarm, add_mul, Finset.sum_add_distrib]

lemma expectedHarm_sub (P : DiscreteDist ι) (S₁ S₂ : ι → ℝ) :
    P.expectedHarm (fun i => S₁ i - S₂ i) = P.expectedHarm S₁ - P.expectedHarm S₂ := by
  simp [expectedHarm, sub_mul, Finset.sum_sub_distrib]

lemma expectedHarm_smul (P : DiscreteDist ι) (c : ℝ) (S : ι → ℝ) :
    P.expectedHarm (fun i => c * S i) = c * P.expectedHarm S := by
  simp [expectedHarm, Finset.mul_sum, mul_assoc]

lemma expectedHarm_mono (P : DiscreteDist ι) {S₁ S₂ : ι → ℝ} (h : ∀ i, S₁ i ≤ S₂ i) :
    P.expectedHarm S₁ ≤ P.expectedHarm S₂ :=
  Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_right (h i) (P.prob_nonneg i)

lemma expectedHarm_nonneg (P : DiscreteDist ι) {S : ι → ℝ} (h : ∀ i, 0 ≤ S i) :
    0 ≤ P.expectedHarm S :=
  Finset.sum_nonneg fun i _ => mul_nonneg (h i) (P.prob_nonneg i)

end DiscreteDist

/-! ## 2. Measure-Theoretic Expected Harm, Gross Harm, and Baselines (Eqs. 2–3) -/

section MeasureTheoretic

variable {Ω : Type*} [MeasurableSpace Ω]

/-- Net severity relative to reference baseline `V₀`: `S(ω) = V₀ - V(ω)`.
Positive values represent net harm; negative values represent net upside benefit. -/
def severity (V₀ : ℝ) (V : Ω → ℝ) (ω : Ω) : ℝ := V₀ - V ω

/-- Gross downside harm relative to `V₀`: `S⁺(ω) = max(0, V₀ - V(ω))`. -/
def grossHarm (V₀ : ℝ) (V : Ω → ℝ) (ω : Ω) : ℝ := max 0 (V₀ - V ω)

/-- Upside gain relative to `V₀`: `G⁺(ω) = max(0, V(ω) - V₀)`. -/
def upsideGain (V₀ : ℝ) (V : Ω → ℝ) (ω : Ω) : ℝ := max 0 (V ω - V₀)

/-- General measure-theoretic expected harm `E[Harm] = ∫ ω, S ω ∂μ` (Eq. 3). -/
noncomputable def expectedHarm (μ : Measure Ω) (S : Ω → ℝ) : ℝ :=
  ∫ ω, S ω ∂μ

/-- Scalar threshold probability `p(doom) = μ.real {ω | s* ≤ S ω}`. -/
noncomputable def pDoom (μ : Measure Ω) (S : Ω → ℝ) (sStar : ℝ) : ℝ :=
  μ.real {ω | sStar ≤ S ω}

omit [MeasurableSpace Ω] in
lemma severity_eq_gross_sub_upside (V₀ : ℝ) (V : Ω → ℝ) (ω : Ω) :
    severity V₀ V ω = grossHarm V₀ V ω - upsideGain V₀ V ω := by
  simp only [severity, grossHarm, upsideGain]
  rcases le_total (V ω) V₀ with h | h
  · rw [max_eq_right (sub_nonneg.mpr h), max_eq_left (sub_nonpos.mpr h), sub_zero]
  · rw [max_eq_left (sub_nonpos.mpr h), max_eq_right (sub_nonneg.mpr h)]; ring

omit [MeasurableSpace Ω] in
lemma grossHarm_nonneg (V₀ : ℝ) (V : Ω → ℝ) (ω : Ω) : 0 ≤ grossHarm V₀ V ω :=
  le_max_left _ _

omit [MeasurableSpace Ω] in
lemma upsideGain_nonneg (V₀ : ℝ) (V : Ω → ℝ) (ω : Ω) : 0 ≤ upsideGain V₀ V ω :=
  le_max_left _ _

lemma pDoom_nonneg (μ : Measure Ω) (S : Ω → ℝ) (sStar : ℝ) : 0 ≤ pDoom μ S sStar :=
  measureReal_nonneg

lemma pDoom_le_one (μ : Measure Ω) [IsProbabilityMeasure μ] (S : Ω → ℝ) (sStar : ℝ) :
    pDoom μ S sStar ≤ 1 := by
  have h := measureReal_mono (μ := μ) (Set.subset_univ {ω | sStar ≤ S ω})
  exact le_trans h (by simp)

/-- Pushforward Lebesgue–Stieltjes representation of expected harm in terms of
the cumulative distribution function `F = cdf (μ.map S)` (Eq. 3). -/
theorem expectedHarm_eq_stieltjes_cdf (μ : Measure Ω) [IsProbabilityMeasure μ]
    (S : Ω → ℝ) (hS : AEMeasurable S μ) :
    expectedHarm μ S = ∫ x, x ∂(ProbabilityTheory.cdf (μ.map S)).measure := by
  rw [ProbabilityTheory.measure_cdf]
  unfold expectedHarm
  exact (integral_map hS aestronglyMeasurable_id).symm

/-- Gross downside expected harm is always non-negative. -/
theorem expectedHarm_gross_nonneg (μ : Measure Ω) (V₀ : ℝ) (V : Ω → ℝ) :
    0 ≤ expectedHarm μ (grossHarm V₀ V) :=
  integral_nonneg (grossHarm_nonneg V₀ V)

/-- Net negative expected value equals gross downside harm minus expected upside
("existential hope"). -/
theorem expectedHarm_net_eq_gross_sub_upside (μ : Measure Ω) [IsProbabilityMeasure μ]
    (V₀ : ℝ) (V : Ω → ℝ) (hV : Integrable V μ) :
    expectedHarm μ (severity V₀ V) =
      expectedHarm μ (grossHarm V₀ V) - expectedHarm μ (upsideGain V₀ V) := by
  have hsev : Integrable (severity V₀ V) μ := (integrable_const V₀).sub hV
  have hgross : Integrable (grossHarm V₀ V) μ := (integrable_const 0).sup hsev
  have hup : Integrable (upsideGain V₀ V) μ := (integrable_const 0).sup (hV.sub (integrable_const V₀))
  unfold expectedHarm
  have heq : severity V₀ V = fun ω => grossHarm V₀ V ω - upsideGain V₀ V ω :=
    funext (severity_eq_gross_sub_upside V₀ V)
  rw [heq, integral_sub hgross hup]

/-- Gross downside expected harm always dominates net expected harm, ensuring
uncertain utopian upside never masks catastrophic downside risk. -/
theorem expectedHarm_gross_ge_net (μ : Measure Ω) [IsProbabilityMeasure μ]
    (V₀ : ℝ) (V : Ω → ℝ) (hV : Integrable V μ) :
    expectedHarm μ (severity V₀ V) ≤ expectedHarm μ (grossHarm V₀ V) := by
  rw [expectedHarm_net_eq_gross_sub_upside μ V₀ V hV]
  have hup : 0 ≤ expectedHarm μ (upsideGain V₀ V) := integral_nonneg (upsideGain_nonneg V₀ V)
  linarith

/-- Shifting the reference baseline `V₀ ↦ V₀ + Δ` shifts expected harm additively by `Δ`. -/
theorem expectedHarm_baseline_shift (μ : Measure Ω) [IsProbabilityMeasure μ]
    (V₀ Δ : ℝ) (V : Ω → ℝ) (hV : Integrable V μ) :
    expectedHarm μ (severity (V₀ + Δ) V) = expectedHarm μ (severity V₀ V) + Δ := by
  have hsev : Integrable (severity V₀ V) μ := (integrable_const V₀).sub hV
  unfold expectedHarm
  have heq : severity (V₀ + Δ) V = fun ω => severity V₀ V ω + Δ := by
    ext ω; simp [severity]; ring
  rw [heq, integral_add hsev (integrable_const Δ), integral_const]
  simp

/-- Policy comparisons `ΔE[Harm](μ₁, μ₂)` are strictly invariant to constant
shifts in the reference baseline `V₀`. -/
theorem policyDiff_baseline_invariant (μ₁ μ₂ : Measure Ω)
    [IsProbabilityMeasure μ₁] [IsProbabilityMeasure μ₂]
    (V₀ Δ : ℝ) (V : Ω → ℝ) (hV₁ : Integrable V μ₁) (hV₂ : Integrable V μ₂) :
    expectedHarm μ₁ (severity (V₀ + Δ) V) - expectedHarm μ₂ (severity (V₀ + Δ) V) =
      expectedHarm μ₁ (severity V₀ V) - expectedHarm μ₂ (severity V₀ V) := by
  rw [expectedHarm_baseline_shift μ₁ V₀ Δ V hV₁, expectedHarm_baseline_shift μ₂ V₀ Δ V hV₂]
  ring

/-! ## 3. Canonical Severity Unit Families (Section 3.2) -/

/-- Fraction of full long-term potential foregone: `φ(ω) = (V_pot - V(ω)) / V_pot`. -/
noncomputable def potentialLossFraction (Vpot : ℝ) (V : Ω → ℝ) (ω : Ω) : ℝ :=
  (Vpot - V ω) / Vpot

omit [MeasurableSpace Ω] in
theorem potentialLossFraction_bounds {Vpot : ℝ} (hVpot : 0 < Vpot)
    (V : Ω → ℝ) (ω : Ω) (h0 : 0 ≤ V ω) (hle : V ω ≤ Vpot) :
    0 ≤ potentialLossFraction Vpot V ω ∧ potentialLossFraction Vpot V ω ≤ 1 := by
  unfold potentialLossFraction
  constructor
  · exact div_nonneg (sub_nonneg.mpr hle) hVpot.le
  · exact (div_le_one hVpot).mpr (by linarith)

/-- CRRA utility function `u(c) = c^(1 - η) / (1 - η)` (Section 3.2). -/
noncomputable def crraUtility (η c : ℝ) : ℝ :=
  c ^ (1 - η) / (1 - η)

/-- CRRA welfare loss relative to baseline consumption `c₀`. -/
noncomputable def crraLoss (η c₀ c : ℝ) : ℝ :=
  crraUtility η c₀ - crraUtility η c

/-- For `η > 1`, CRRA utility is strictly increasing in positive consumption,
so CRRA welfare loss is strictly decreasing in consumption (worse shocks hurt more). -/
theorem crraLoss_strictAnti {η c₀ c₁ c₂ : ℝ} (hη : 1 < η)
    (hc₁ : 0 < c₁) (hlt : c₁ < c₂) :
    crraLoss η c₀ c₂ < crraLoss η c₀ c₁ := by
  unfold crraLoss crraUtility
  have hneg : 1 - η < 0 := by linarith
  have hpow : c₂ ^ (1 - η) < c₁ ^ (1 - η) :=
    Real.rpow_lt_rpow_of_neg hc₁ hlt hneg
  have hdiv : c₁ ^ (1 - η) / (1 - η) < c₂ ^ (1 - η) / (1 - η) :=
    div_lt_div_of_neg_of_lt hneg hpow
  linarith

/-! ## 4. Hidden Degrees of Freedom of Scalar `p(doom)` (Section 2.3, Table 2) -/

/-- Broadening the outcome scope (`E₁ ⊆ E₂`) weakly increases `p(doom)`. -/
theorem pdoom_scope_mono (μ : Measure Ω) [IsFiniteMeasure μ]
    {E₁ E₂ : Set Ω} (hsub : E₁ ⊆ E₂) :
    μ.real E₁ ≤ μ.real E₂ :=
  measureReal_mono hsub

/-- Conditional probability `P(D | TAI) = μ.real (D ∩ TAI) / μ.real TAI`. -/
noncomputable def condProb (μ : Measure Ω) (D TAI : Set Ω) : ℝ :=
  μ.real (D ∩ TAI) / μ.real TAI

/-- Exact Bayes factorization (Table 2, Dimension 3): when doom requires TAI
(`D ⊆ TAI`), unconditional `p(doom)` equals `P(TAI) · P(doom | TAI)`. -/
theorem pdoom_bayes_factorization (μ : Measure Ω) [IsProbabilityMeasure μ]
    {D TAI : Set Ω} (hsub : D ⊆ TAI) (hTAI : 0 < μ.real TAI) :
    μ.real D = μ.real TAI * condProb μ D TAI := by
  unfold condProb
  have hinter : D ∩ TAI = D := Set.inter_eq_left.mpr hsub
  rw [hinter, mul_div_cancel₀ _ hTAI.ne']

/-- Conflating conditional and unconditional `p(doom)` creates strict divergence
whenever `0 < P(doom)` and `P(TAI) < 1`. -/
theorem pdoom_uncond_lt_cond (μ : Measure Ω) [IsProbabilityMeasure μ]
    {D TAI : Set Ω} (hsub : D ⊆ TAI)
    (hD : 0 < μ.real D) (hTAI_lt : μ.real TAI < 1) :
    μ.real D < condProb μ D TAI := by
  have hTAI_pos : 0 < μ.real TAI := lt_of_lt_of_le hD (measureReal_mono hsub)
  have hfac := pdoom_bayes_factorization μ hsub hTAI_pos
  have hcond_pos : 0 < condProb μ D TAI := by
    unfold condProb
    rw [Set.inter_eq_left.mpr hsub]
    exact div_pos hD hTAI_pos
  calc μ.real D = μ.real TAI * condProb μ D TAI := hfac
    _ < 1 * condProb μ D TAI := mul_lt_mul_of_pos_right hTAI_lt hcond_pos
    _ = condProb μ D TAI := one_mul _

end MeasureTheoretic

end ExpectedHarm

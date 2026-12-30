import ExpectedHarm.Core
import ExpectedHarm.RiskCurves
import Mathlib.Probability.Distributions.Beta
import Mathlib.Probability.Distributions.Gamma
import Mathlib.Analysis.SpecialFunctions.Gamma.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/-!
# Continuous Beta and Gamma Parametric Models (Figures 1 & 2)

Formalizes continuous Beta severity distributions and mixtures (Figure 1),
continuous Gamma and Beta hazard profiles and global modes (Figure 2), and
a calibrated continuous-time hazard preference-reversal theorem.
-/

open MeasureTheory ProbabilityTheory Real Set

namespace ExpectedHarm

/-! ## 1. Beta Distribution First Moment & Affine Rescaling (Figure 1) -/

/-- Beta function recurrence: `B(α + 1, β) = (α / (α + β)) · B(α, β)`. -/
theorem beta_add_one_left {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) :
    beta (α + 1) β = (α / (α + β)) * beta α β := by
  unfold beta
  rw [Real.Gamma_add_one hα.ne', add_right_comm, Real.Gamma_add_one (add_pos hα hβ).ne']
  have hG : Real.Gamma (α + β) ≠ 0 := (Real.Gamma_pos_of_pos (add_pos hα hβ)).ne'
  have hsum : α + β ≠ 0 := (add_pos hα hβ).ne'
  field_simp [hG, hsum]

/-- Non-negativity of the real Beta PDF for positive shape parameters. -/
lemma betaPDFReal_nonneg {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) (x : ℝ) :
    0 ≤ betaPDFReal α β x := by
  by_cases h : 0 < x ∧ x < 1
  · exact (betaPDFReal_pos h.1 h.2 hα hβ).le
  · simp [betaPDFReal, h]

/-- The real Beta PDF integrates to `1` over `ℝ`. -/
theorem integral_betaPDFReal_eq_one {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) :
    ∫ x, betaPDFReal α β x = 1 := by
  rw [integral_eq_lintegral_of_nonneg_ae
    (ae_of_all _ (betaPDFReal_nonneg hα hβ))
    (measurable_betaPDFReal α β).aestronglyMeasurable]
  change (∫⁻ x, betaPDF α β x).toReal = 1
  rw [lintegral_betaPDF_eq_one hα hβ, ENNReal.toReal_one]

/-- Pointwise moment-shift identity for the Beta density:
`betaPDFReal α β x * x = (α / (α + β)) * betaPDFReal (α + 1) β x`. -/
theorem betaPDFReal_mul_id {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) (x : ℝ) :
    betaPDFReal α β x * x = (α / (α + β)) * betaPDFReal (α + 1) β x := by
  unfold betaPDFReal
  by_cases h : 0 < x ∧ x < 1
  · simp only [h, and_self, ↓reduceIte]
    rw [beta_add_one_left hα hβ]
    have hxpow : x ^ (α + 1 - 1) = x ^ (α - 1) * x := by
      have : α + 1 - 1 = (α - 1) + 1 := by ring
      rw [this, Real.rpow_add_one h.1.ne']
    rw [hxpow]
    have hbp : beta α β ≠ 0 := (beta_pos hα hβ).ne'
    have hαne : α ≠ 0 := hα.ne'
    have hsum : α + β ≠ 0 := (add_pos hα hβ).ne'
    field_simp [hbp, hαne, hsum]
  · simp [h]

/-- A `betaMeasure α β` assigns full probability mass to the open unit interval `(0, 1)`. -/
lemma beta_ae_mem_Ioo {α β : ℝ} (_hα : 0 < α) (_hβ : 0 < β) :
    ∀ᵐ x ∂(betaMeasure α β), x ∈ Set.Ioo 0 1 := by
  rw [ae_iff]
  have hcompl : {x : ℝ | x ∉ Set.Ioo 0 1} = (Set.Ioo 0 1)ᶜ := rfl
  rw [hcompl, betaMeasure, withDensity_apply _ measurableSet_Ioo.compl]
  refine setLIntegral_eq_zero measurableSet_Ioo.compl fun x hx => ?_
  have hcases : x ≤ 0 ∨ 1 ≤ x := by
    by_contra hnot
    push Not at hnot
    exact hx hnot
  rcases hcases with hx0 | hx1
  · exact betaPDF_eq_zero_of_nonpos hx0
  · exact betaPDF_eq_zero_of_one_le hx1

lemma betaMeasure_compl_Ioo {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) :
    betaMeasure α β (Set.Ioo 0 1)ᶜ = 0 := by
  have h := beta_ae_mem_Ioo hα hβ
  rw [ae_iff] at h
  exact h

lemma betaMeasure_Ioo_eq_one {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) :
    betaMeasure α β (Set.Ioo 0 1) = 1 := by
  have : IsProbabilityMeasure (betaMeasure α β) := isProbabilityMeasureBeta hα hβ
  have hsum : betaMeasure α β (Set.Ioo 0 1) + betaMeasure α β (Set.Ioo 0 1)ᶜ = 1 := by
    rw [measure_add_measure_compl measurableSet_Ioo, measure_univ]
  rw [betaMeasure_compl_Ioo hα hβ, add_zero] at hsum
  exact hsum

/-- The identity random variable is integrable under `betaMeasure α β`. -/
lemma beta_integrable_id {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) :
    Integrable id (betaMeasure α β) := by
  have : IsProbabilityMeasure (betaMeasure α β) := isProbabilityMeasureBeta hα hβ
  refine (integrable_const (1 : ℝ)).mono' aestronglyMeasurable_id ?_
  filter_upwards [beta_ae_mem_Ioo hα hβ] with x ⟨hx0, hx1⟩
  rw [id, Real.norm_eq_abs, abs_of_pos hx0]
  exact hx1.le

/-- Exact expected value of `Beta(α, β)`: `E[X] = α / (α + β)`. -/
theorem beta_mean_eq {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) :
    expectedHarm (betaMeasure α β) id = α / (α + β) := by
  unfold expectedHarm betaMeasure betaPDF
  rw [integral_withDensity_eq_integral_toReal_smul
    (measurable_betaPDFReal α β).ennreal_ofReal
    (ae_of_all _ fun _ => ENNReal.ofReal_lt_top)]
  have hsimp : (fun x : ℝ => (ENNReal.ofReal (betaPDFReal α β x)).toReal • id x) =
      fun x => (α / (α + β)) * betaPDFReal (α + 1) β x := by
    ext x
    simp only [smul_eq_mul, id, ENNReal.toReal_ofReal (betaPDFReal_nonneg hα hβ x)]
    exact betaPDFReal_mul_id hα hβ x
  rw [hsimp, integral_const_mul, integral_betaPDFReal_eq_one (by linarith) hβ, mul_one]

/-- Exact truncated first-moment identity for the Beta density on `(-∞, u)`:
`∫_{x < u} x · betaPDFReal α β x = (α / (α + β)) · ∫_{x < u} betaPDFReal (α + 1) β x`. -/
theorem truncated_beta_first_moment {α β : ℝ} (hα : 0 < α) (hβ : 0 < β) (u : ℝ) :
    ∫ x in Set.Iio u, x * betaPDFReal α β x =
      (α / (α + β)) * ∫ x in Set.Iio u, betaPDFReal (α + 1) β x := by
  have heq : (fun x : ℝ => x * betaPDFReal α β x) =
      fun x => (α / (α + β)) * betaPDFReal (α + 1) β x := by
    ext x
    rw [mul_comm, betaPDFReal_mul_id hα hβ x]
  rw [heq, integral_const_mul]

/-- Affine-rescaled Beta distribution supported on `(a, b)`. -/
noncomputable def rescaledBetaMeasure (a b α β : ℝ) : Measure ℝ :=
  (betaMeasure α β).map (fun z => a + (b - a) * z)

lemma isProbabilityMeasure_rescaledBeta {a b α β : ℝ} (hα : 0 < α) (hβ : 0 < β) :
    IsProbabilityMeasure (rescaledBetaMeasure a b α β) := by
  have : IsProbabilityMeasure (betaMeasure α β) := isProbabilityMeasureBeta hα hβ
  refine ⟨?_⟩
  rw [rescaledBetaMeasure, Measure.map_apply (by fun_prop) MeasurableSet.univ,
    Set.preimage_univ, measure_univ]

lemma rescaledBeta_integrable_id {a b α β : ℝ} (hα : 0 < α) (hβ : 0 < β) :
    Integrable id (rescaledBetaMeasure a b α β) := by
  have : IsProbabilityMeasure (betaMeasure α β) := isProbabilityMeasureBeta hα hβ
  rw [rescaledBetaMeasure, integrable_map_measure aestronglyMeasurable_id (by fun_prop)]
  exact (integrable_const a).add ((beta_integrable_id hα hβ).const_mul (b - a))

/-- Exact mean of an affine-rescaled Beta distribution on `(a, b)`. -/
theorem rescaledBeta_mean {a b α β : ℝ} (hα : 0 < α) (hβ : 0 < β) :
    expectedHarm (rescaledBetaMeasure a b α β) id = a + (b - a) * (α / (α + β)) := by
  have : IsProbabilityMeasure (betaMeasure α β) := isProbabilityMeasureBeta hα hβ
  unfold expectedHarm rescaledBetaMeasure
  rw [integral_map (by fun_prop) aestronglyMeasurable_id]
  simp only [id_eq]
  have hid : Integrable (fun x : ℝ => x) (betaMeasure α β) := beta_integrable_id hα hβ
  rw [integral_add (integrable_const a) (hid.const_mul (b - a)),
    integral_const, integral_const_mul]
  have hmean : ∫ z, z ∂(betaMeasure α β) = α / (α + β) := beta_mean_eq hα hβ
  simp [hmean]

lemma rescaledBeta_measure_Ici_zero {a b α β sStar : ℝ}
    (hab : a < b) (hα : 0 < α) (hβ : 0 < β) (hb : b ≤ sStar) :
    rescaledBetaMeasure a b α β (Set.Ici sStar) = 0 := by
  rw [rescaledBetaMeasure, Measure.map_apply (by fun_prop) measurableSet_Ici]
  refine measure_mono_null ?_ (betaMeasure_compl_Ioo hα hβ)
  intro z hz ⟨hz0, hz1⟩
  have hmem : sStar ≤ a + (b - a) * z := hz
  have hlt : a + (b - a) * z < b := by nlinarith
  linarith

lemma rescaledBeta_measure_Ici_one {a b α β sStar : ℝ}
    (hab : a < b) (hα : 0 < α) (hβ : 0 < β) (ha : sStar ≤ a) :
    rescaledBetaMeasure a b α β (Set.Ici sStar) = 1 := by
  have : IsProbabilityMeasure (rescaledBetaMeasure a b α β) :=
    isProbabilityMeasure_rescaledBeta hα hβ
  rw [rescaledBetaMeasure, Measure.map_apply (by fun_prop) measurableSet_Ici]
  refine le_antisymm ?_ ?_
  · calc betaMeasure α β ((fun z => a + (b - a) * z) ⁻¹' Set.Ici sStar)
        ≤ betaMeasure α β Set.univ := measure_mono (Set.subset_univ _)
      _ = 1 := by
        have := isProbabilityMeasureBeta hα hβ
        exact measure_univ
  · rw [← betaMeasure_Ioo_eq_one hα hβ]
    refine measure_mono fun z ⟨hz0, _⟩ => ?_
    change sStar ≤ a + (b - a) * z
    nlinarith

/-- Exact analytical tail mean from Figure 1: for `S | S ≥ 0.90` following a rescaled
`Beta(2.5, 1.2)` on `[0.90, 1.00]`, `E[S | S ≥ 0.90] = 179 / 185 ≈ 0.967568`. -/
theorem fig1_tail_mean :
    expectedHarm (rescaledBetaMeasure (9 / 10) 1 (5 / 2) (6 / 5)) id = 179 / 185 := by
  rw [rescaledBeta_mean (by norm_num) (by norm_num)]
  norm_num

/-- **Continuous Figure 1 Divergence Theorem:** Two continuous Beta-mixture severity
distributions on `[0, 1]` share the exact same catastrophic tail component above
`s* = 0.90` and identical `p(doom) = 1 / 20`, yet `E[Harm_B] > 3 · E[Harm_A]`. -/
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
  intro μTail μA μB
  have hA1 : IsProbabilityMeasure (rescaledBetaMeasure 0 (9 / 10) (13 / 10) 38) :=
    isProbabilityMeasure_rescaledBeta (by norm_num) (by norm_num)
  have hA2 : IsProbabilityMeasure (rescaledBetaMeasure 0 (9 / 10) 3 7) :=
    isProbabilityMeasure_rescaledBeta (by norm_num) (by norm_num)
  have hT : IsProbabilityMeasure μTail :=
    isProbabilityMeasure_rescaledBeta (by norm_num) (by norm_num)
  have hB1 : IsProbabilityMeasure (rescaledBetaMeasure 0 (9 / 10) (13 / 10) 32) :=
    isProbabilityMeasure_rescaledBeta (by norm_num) (by norm_num)
  have hB2 : IsProbabilityMeasure (rescaledBetaMeasure 0 (9 / 10) (9 / 2) (13 / 2)) :=
    isProbabilityMeasure_rescaledBeta (by norm_num) (by norm_num)
  have hB3 : IsProbabilityMeasure (rescaledBetaMeasure 0 (9 / 10) 11 (9 / 2)) :=
    isProbabilityMeasure_rescaledBeta (by norm_num) (by norm_num)
  have hprobA : IsProbabilityMeasure μA := by
    refine ⟨?_⟩
    simp only [μA, add_apply, smul_apply, smul_eq_mul, measure_univ, mul_one]
    rw [← ENNReal.ofReal_add (by norm_num) (by norm_num),
        ← ENNReal.ofReal_add (by norm_num) (by norm_num)]
    norm_num
  have hprobB : IsProbabilityMeasure μB := by
    refine ⟨?_⟩
    simp only [μB, add_apply, smul_apply, smul_eq_mul, measure_univ, mul_one]
    rw [← ENNReal.ofReal_add (by norm_num) (by norm_num),
        ← ENNReal.ofReal_add (by norm_num) (by norm_num),
        ← ENNReal.ofReal_add (by norm_num) (by norm_num)]
    norm_num
  have hset : {ω : ℝ | (9 / 10 : ℝ) ≤ id ω} = Set.Ici (9 / 10) := rfl
  have hpA : pDoom μA id (9 / 10) = 1 / 20 := by
    rw [pDoom, hset, measureReal_def]
    simp only [μA, add_apply, smul_apply, smul_eq_mul]
    rw [rescaledBeta_measure_Ici_zero (by norm_num) (by norm_num) (by norm_num) le_rfl,
        rescaledBeta_measure_Ici_zero (by norm_num) (by norm_num) (by norm_num) le_rfl,
        rescaledBeta_measure_Ici_one (by norm_num) (by norm_num) (by norm_num) le_rfl]
    simp only [mul_zero, zero_add, mul_one, ENNReal.toReal_ofReal (by norm_num : (0 : ℝ) ≤ 5 / 100)]
    norm_num
  have hpB : pDoom μB id (9 / 10) = 1 / 20 := by
    rw [pDoom, hset, measureReal_def]
    simp only [μB, add_apply, smul_apply, smul_eq_mul]
    rw [rescaledBeta_measure_Ici_zero (by norm_num) (by norm_num) (by norm_num) le_rfl,
        rescaledBeta_measure_Ici_zero (by norm_num) (by norm_num) (by norm_num) le_rfl,
        rescaledBeta_measure_Ici_zero (by norm_num) (by norm_num) (by norm_num) le_rfl,
        rescaledBeta_measure_Ici_one (by norm_num) (by norm_num) (by norm_num) le_rfl]
    simp only [mul_zero, zero_add, mul_one, ENNReal.toReal_ofReal (by norm_num : (0 : ℝ) ≤ 5 / 100)]
    norm_num
  have hiA1 : Integrable id (ENNReal.ofReal (87 / 100) • rescaledBetaMeasure 0 (9 / 10) (13 / 10) 38) :=
    (rescaledBeta_integrable_id (by norm_num) (by norm_num)).smul_measure ENNReal.ofReal_ne_top
  have hiA2 : Integrable id (ENNReal.ofReal (8 / 100) • rescaledBetaMeasure 0 (9 / 10) 3 7) :=
    (rescaledBeta_integrable_id (by norm_num) (by norm_num)).smul_measure ENNReal.ofReal_ne_top
  have hiT : Integrable id (ENNReal.ofReal (5 / 100) • μTail) :=
    (rescaledBeta_integrable_id (by norm_num) (by norm_num)).smul_measure ENNReal.ofReal_ne_top
  have heA : expectedHarm μA id =
      (87 / 100) * (0 + (9 / 10 - 0) * ((13 / 10) / (13 / 10 + 38))) +
      (8 / 100) * (0 + (9 / 10 - 0) * (3 / (3 + 7))) +
      (5 / 100) * (9 / 10 + (1 - 9 / 10) * ((5 / 2) / (5 / 2 + 6 / 5))) := by
    unfold expectedHarm
    change ∫ x, id x ∂(
      (ENNReal.ofReal (87 / 100) • rescaledBetaMeasure 0 (9 / 10) (13 / 10) 38 +
       ENNReal.ofReal (8 / 100) • rescaledBetaMeasure 0 (9 / 10) 3 7) +
      ENNReal.ofReal (5 / 100) • μTail) = _
    rw [integral_add_measure (hiA1.add_measure hiA2) hiT,
        integral_add_measure hiA1 hiA2,
        integral_smul_measure, integral_smul_measure, integral_smul_measure]
    simp only [smul_eq_mul,
      ENNReal.toReal_ofReal (by norm_num : (0 : ℝ) ≤ 87 / 100),
      ENNReal.toReal_ofReal (by norm_num : (0 : ℝ) ≤ 8 / 100),
      ENNReal.toReal_ofReal (by norm_num : (0 : ℝ) ≤ 5 / 100)]
    rw [show ∫ x, id x ∂rescaledBetaMeasure 0 (9 / 10) (13 / 10) 38 =
          expectedHarm (rescaledBetaMeasure 0 (9 / 10) (13 / 10) 38) id from rfl,
        show ∫ x, id x ∂rescaledBetaMeasure 0 (9 / 10) 3 7 =
          expectedHarm (rescaledBetaMeasure 0 (9 / 10) 3 7) id from rfl,
        show ∫ x, id x ∂μTail = expectedHarm μTail id from rfl,
        rescaledBeta_mean (by norm_num) (by norm_num),
        rescaledBeta_mean (by norm_num) (by norm_num),
        rescaledBeta_mean (by norm_num) (by norm_num)]
  have hiB1 : Integrable id (ENNReal.ofReal (42 / 100) • rescaledBetaMeasure 0 (9 / 10) (13 / 10) 32) :=
    (rescaledBeta_integrable_id (by norm_num) (by norm_num)).smul_measure ENNReal.ofReal_ne_top
  have hiB2 : Integrable id (ENNReal.ofReal (38 / 100) • rescaledBetaMeasure 0 (9 / 10) (9 / 2) (13 / 2)) :=
    (rescaledBeta_integrable_id (by norm_num) (by norm_num)).smul_measure ENNReal.ofReal_ne_top
  have hiB3 : Integrable id (ENNReal.ofReal (15 / 100) • rescaledBetaMeasure 0 (9 / 10) 11 (9 / 2)) :=
    (rescaledBeta_integrable_id (by norm_num) (by norm_num)).smul_measure ENNReal.ofReal_ne_top
  have heB : expectedHarm μB id =
      (42 / 100) * (0 + (9 / 10 - 0) * ((13 / 10) / (13 / 10 + 32))) +
      (38 / 100) * (0 + (9 / 10 - 0) * ((9 / 2) / (9 / 2 + 13 / 2))) +
      (15 / 100) * (0 + (9 / 10 - 0) * (11 / (11 + 9 / 2))) +
      (5 / 100) * (9 / 10 + (1 - 9 / 10) * ((5 / 2) / (5 / 2 + 6 / 5))) := by
    unfold expectedHarm
    change ∫ x, id x ∂(
      ((ENNReal.ofReal (42 / 100) • rescaledBetaMeasure 0 (9 / 10) (13 / 10) 32 +
        ENNReal.ofReal (38 / 100) • rescaledBetaMeasure 0 (9 / 10) (9 / 2) (13 / 2)) +
       ENNReal.ofReal (15 / 100) • rescaledBetaMeasure 0 (9 / 10) 11 (9 / 2)) +
      ENNReal.ofReal (5 / 100) • μTail) = _
    rw [integral_add_measure ((hiB1.add_measure hiB2).add_measure hiB3) hiT,
        integral_add_measure (hiB1.add_measure hiB2) hiB3,
        integral_add_measure hiB1 hiB2,
        integral_smul_measure, integral_smul_measure,
        integral_smul_measure, integral_smul_measure]
    simp only [smul_eq_mul,
      ENNReal.toReal_ofReal (by norm_num : (0 : ℝ) ≤ 42 / 100),
      ENNReal.toReal_ofReal (by norm_num : (0 : ℝ) ≤ 38 / 100),
      ENNReal.toReal_ofReal (by norm_num : (0 : ℝ) ≤ 15 / 100),
      ENNReal.toReal_ofReal (by norm_num : (0 : ℝ) ≤ 5 / 100)]
    rw [show ∫ x, id x ∂rescaledBetaMeasure 0 (9 / 10) (13 / 10) 32 =
          expectedHarm (rescaledBetaMeasure 0 (9 / 10) (13 / 10) 32) id from rfl,
        show ∫ x, id x ∂rescaledBetaMeasure 0 (9 / 10) (9 / 2) (13 / 2) =
          expectedHarm (rescaledBetaMeasure 0 (9 / 10) (9 / 2) (13 / 2)) id from rfl,
        show ∫ x, id x ∂rescaledBetaMeasure 0 (9 / 10) 11 (9 / 2) =
          expectedHarm (rescaledBetaMeasure 0 (9 / 10) 11 (9 / 2)) id from rfl,
        show ∫ x, id x ∂μTail = expectedHarm μTail id from rfl,
        rescaledBeta_mean (by norm_num) (by norm_num),
        rescaledBeta_mean (by norm_num) (by norm_num),
        rescaledBeta_mean (by norm_num) (by norm_num),
        rescaledBeta_mean (by norm_num) (by norm_num)]
  refine ⟨hprobA, hprobB, hpA, hpB, ?_⟩
  rw [heA, heB]
  norm_num

/-! ## 2. Gamma Distribution Mean & Global Modes for Gamma and Beta (Figure 2) -/

/-- The real Gamma PDF integrates to `1` over `ℝ`. -/
theorem integral_gammaPDFReal_eq_one {a r : ℝ} (ha : 0 < a) (hr : 0 < r) :
    ∫ x, gammaPDFReal a r x = 1 := by
  rw [integral_eq_lintegral_of_nonneg_ae
    (ae_of_all _ (gammaPDFReal_nonneg ha hr))
    (measurable_gammaPDFReal a r).aestronglyMeasurable]
  change (∫⁻ x, gammaPDF a r x).toReal = 1
  rw [lintegral_gammaPDF_eq_one ha hr, ENNReal.toReal_one]

/-- Pointwise moment-shift identity for the Gamma density:
`gammaPDFReal a r x * x = (a / r) * gammaPDFReal (a + 1) r x`. -/
theorem gammaPDFReal_mul_id {a r : ℝ} (ha : 0 < a) (hr : 0 < r) (x : ℝ) :
    gammaPDFReal a r x * x = (a / r) * gammaPDFReal (a + 1) r x := by
  unfold gammaPDFReal
  by_cases hx : 0 ≤ x
  · simp only [hx, ↓reduceIte]
    rcases hx.eq_or_lt with rfl | hpos
    · simp [Real.zero_rpow ha.ne']
    · rw [Real.Gamma_add_one ha.ne', Real.rpow_add_one hr.ne' a]
      have hxpow : x ^ (a + 1 - 1) = x ^ (a - 1) * x := by
        have : a + 1 - 1 = (a - 1) + 1 := by ring
        rw [this, Real.rpow_add_one hpos.ne']
      rw [hxpow]
      have hG : Real.Gamma a ≠ 0 := (Real.Gamma_pos_of_pos ha).ne'
      have ha_ne : a ≠ 0 := ha.ne'
      have hr_ne : r ≠ 0 := hr.ne'
      field_simp [hG, ha_ne, hr_ne]
  · simp [hx]

/-- Exact mean of `Gamma(shape = a, rate = r)`: `E[X] = a / r`. -/
theorem gamma_mean_eq {a r : ℝ} (ha : 0 < a) (hr : 0 < r) :
    expectedHarm (gammaMeasure a r) id = a / r := by
  unfold expectedHarm gammaMeasure gammaPDF
  rw [integral_withDensity_eq_integral_toReal_smul
    (measurable_gammaPDFReal a r).ennreal_ofReal
    (ae_of_all _ fun _ => ENNReal.ofReal_lt_top)]
  have hsimp : (fun x : ℝ => (ENNReal.ofReal (gammaPDFReal a r x)).toReal • id x) =
      fun x => (a / r) * gammaPDFReal (a + 1) r x := by
    ext x
    simp only [smul_eq_mul, id, ENNReal.toReal_ofReal (gammaPDFReal_nonneg ha hr x)]
    exact gammaPDFReal_mul_id ha hr x
  rw [hsimp, integral_const_mul, integral_gammaPDFReal_eq_one (by linarith) hr, mul_one]

/-- Global mode of the Gamma PDF (`a > 1, r > 0`): uniquely maximized at `u* = (a - 1) / r`. -/
theorem gammaPDFReal_mode {a r : ℝ} (ha : 1 < a) (hr : 0 < r) {u : ℝ} (hu : 0 < u) :
    gammaPDFReal a r u ≤ gammaPDFReal a r ((a - 1) / r) := by
  have ha1 : 0 < a - 1 := by linarith
  have huStar : 0 < (a - 1) / r := div_pos ha1 hr
  unfold gammaPDFReal
  simp only [hu.le, huStar.le, ↓reduceIte]
  have hc_nn : 0 ≤ r ^ a / Real.Gamma a := by positivity
  rw [mul_assoc, mul_assoc]
  refine mul_le_mul_of_nonneg_left ?_ hc_nn
  set uStar := (a - 1) / r
  have hlog : Real.log (u / uStar) ≤ u / uStar - 1 :=
    Real.log_le_sub_one_of_pos (div_pos hu huStar)
  have hexp_le : (u / uStar) ^ (a - 1) * Real.exp (-(r * (u - uStar))) ≤ 1 := by
    rw [Real.rpow_def_of_pos (div_pos hu huStar), ← Real.exp_add, Real.exp_le_one_iff]
    have hmul := mul_le_mul_of_nonneg_right hlog ha1.le
    have hcancel : (u / uStar - 1) * (a - 1) = r * (u - uStar) := by
      simp only [uStar]
      field_simp [hr.ne', ha1.ne']
    linarith
  have hpos_rhs : 0 < uStar ^ (a - 1) * Real.exp (-(r * uStar)) := by positivity
  have hrewrite :
      (u ^ (a - 1) * Real.exp (-(r * u))) / (uStar ^ (a - 1) * Real.exp (-(r * uStar))) =
      (u / uStar) ^ (a - 1) * Real.exp (-(r * (u - uStar))) := by
    rw [Real.div_rpow hu.le huStar.le]
    have hexp : Real.exp (-(r * u)) / Real.exp (-(r * uStar)) = Real.exp (-(r * (u - uStar))) := by
      rw [← Real.exp_sub]; congr 1; ring
    rw [← hexp]; ring
  rw [← div_le_one hpos_rhs, hrewrite]
  exact hexp_le

/-- Global mode of the Beta PDF (`α > 1, β > 1`): maximized at `x* = (α - 1) / (α + β - 2)`. -/
theorem betaPDFReal_mode {α β : ℝ} (hα : 1 < α) (hβ : 1 < β)
    {x : ℝ} (hx0 : 0 < x) (hx1 : x < 1) :
    betaPDFReal α β x ≤ betaPDFReal α β ((α - 1) / (α + β - 2)) := by
  set p := α - 1
  set q := β - 1
  have hp : 0 < p := by linarith
  have hq : 0 < q := by linarith
  set xStar := p / (p + q)
  have hxStar_eq : (α - 1) / (α + β - 2) = xStar := by simp [p, q, xStar]; ring_nf
  have hxS0 : 0 < xStar := div_pos hp (add_pos hp hq)
  have hxS1 : xStar < 1 := (div_lt_one (add_pos hp hq)).mpr (by linarith)
  have h1x : 0 < 1 - x := by linarith
  have h1xS : 0 < 1 - xStar := by linarith
  rw [hxStar_eq]
  unfold betaPDFReal
  simp only [hx0, hx1, hxS0, hxS1, and_self, ↓reduceIte]
  rw [mul_assoc, mul_assoc]
  refine mul_le_mul_of_nonneg_left ?_ (one_div_pos.mpr (beta_pos (by linarith) (by linarith))).le
  have hlog1 : Real.log (x / xStar) ≤ x / xStar - 1 :=
    Real.log_le_sub_one_of_pos (div_pos hx0 hxS0)
  have hlog2 : Real.log ((1 - x) / (1 - xStar)) ≤ (1 - x) / (1 - xStar) - 1 :=
    Real.log_le_sub_one_of_pos (div_pos h1x h1xS)
  have h1xS_val : 1 - xStar = q / (p + q) := by
    simp only [xStar]
    field_simp [(add_pos hp hq).ne']
    ring
  have hexp_le : (x / xStar) ^ p * ((1 - x) / (1 - xStar)) ^ q ≤ 1 := by
    rw [Real.rpow_def_of_pos (div_pos hx0 hxS0),
        Real.rpow_def_of_pos (div_pos h1x h1xS),
        ← Real.exp_add, Real.exp_le_one_iff]
    have h1 := mul_le_mul_of_nonneg_right hlog1 hp.le
    have h2 := mul_le_mul_of_nonneg_right hlog2 hq.le
    have hzero : (x / xStar - 1) * p + ((1 - x) / (1 - xStar) - 1) * q = 0 := by
      rw [h1xS_val]
      simp only [xStar]
      field_simp [(add_pos hp hq).ne', hp.ne', hq.ne']
      ring
    linarith
  have hpos_rhs : 0 < xStar ^ p * (1 - xStar) ^ q := by positivity
  have hrewrite : (x ^ p * (1 - x) ^ q) / (xStar ^ p * (1 - xStar) ^ q) =
      (x / xStar) ^ p * ((1 - x) / (1 - xStar)) ^ q := by
    rw [Real.div_rpow hx0.le hxS0.le, Real.div_rpow h1x.le h1xS.le]
    ring
  rw [← div_le_one hpos_rhs, hrewrite]
  exact hexp_le

/-- Exact hazard peak modes matching Figure 2 of the paper:
Trajectory 1 (`Gamma(4.5, rate = 1/3.5)`) peaks at `49/4 = 12.25` yr (year `2037.25`),
Trajectory 2 (`Beta(4.2, 2.2)` on `[0, 75]`) peaks at `600/11 ≈ 54.55` yr (year `2079.55`). -/
theorem fig2_modes :
    (∀ u > 0, gammaPDFReal (9 / 2) (2 / 7) u ≤ gammaPDFReal (9 / 2) (2 / 7) (49 / 4)) ∧
    (2025 : ℝ) + 49 / 4 = 203725 / 100 ∧
    (∀ x, 0 < x → x < 1 →
      betaPDFReal (21 / 5) (11 / 5) x ≤ betaPDFReal (21 / 5) (11 / 5) (8 / 11)) ∧
    (75 : ℝ) * (8 / 11) = 600 / 11 := by
  refine ⟨fun u hu => ?_, by norm_num, fun x hx0 hx1 => ?_, by norm_num⟩
  · have hm := gammaPDFReal_mode (a := 9 / 2) (r := 2 / 7) (by norm_num) (by norm_num) hu
    norm_num at hm ⊢
    exact hm
  · have hm := betaPDFReal_mode (α := 21 / 5) (β := 11 / 5) (by norm_num) (by norm_num) hx0 hx1
    norm_num at hm ⊢
    exact hm

/-! ## 3. Calibrated Continuous-Time Hazard Reversal (Figure 2) -/

/-- Calibrate any non-negative hazard shape `φ` on `[0, T]` to hit target endpoint
exceedance probability `R_T ∈ [0, 1)` exactly. -/
noncomputable def calibratedHazard (φ : ℝ → ℝ) (T R_T u : ℝ) : ℝ :=
  (-Real.log (1 - R_T) / ∫ v in (0 : ℝ)..T, φ v) * φ u

/-- A calibrated hazard reproduces the exact target endpoint probability `R_T`. -/
theorem hazardExceedance_calibratedHazard {φ : ℝ → ℝ} {T R_T : ℝ}
    (hI : 0 < ∫ v in (0 : ℝ)..T, φ v) (hR1 : R_T < 1) :
    hazardExceedance (calibratedHazard φ T R_T) T = R_T := by
  unfold hazardExceedance cumHazard calibratedHazard
  rw [intervalIntegral.integral_const_mul, div_mul_cancel₀ _ hI.ne',
    neg_neg, Real.exp_log (sub_pos.mpr hR1)]
  ring

/-- Endpoint risk after applying a fractional hazard reduction `frac` over window `[a, b]`. -/
noncomputable def windowInterventionRisk (h : ℝ → ℝ) (T a b frac : ℝ) : ℝ :=
  1 - Real.exp (-(cumHazard h T - frac * ∫ u in a..b, h u))

/-- Endpoint risk averted by a fractional hazard reduction `frac` over window `[a, b]`. -/
noncomputable def windowRiskAverted (h : ℝ → ℝ) (T a b frac : ℝ) : ℝ :=
  hazardExceedance h T - windowInterventionRisk h T a b frac

/-- General continuous-time intervention preference reversal theorem: two continuous
hazard curves sharing the same endpoint `R(T)` reverse the ranking of two window
interventions whenever each intervention cuts more cumulative hazard on its matched
trajectory. -/
theorem continuous_intervention_preference_reversal
    {h₁ h₂ : ℝ → ℝ} {T a₁ b₁ a₂ b₂ α β : ℝ}
    (hEq : cumHazard h₁ T = cumHazard h₂ T)
    (h1 : β * (∫ u in a₂..b₂, h₁ u) < α * (∫ u in a₁..b₁, h₁ u))
    (h2 : α * (∫ u in a₁..b₁, h₂ u) < β * (∫ u in a₂..b₂, h₂ u)) :
    hazardExceedance h₁ T = hazardExceedance h₂ T ∧
    windowRiskAverted h₁ T a₂ b₂ β < windowRiskAverted h₁ T a₁ b₁ α ∧
    windowRiskAverted h₂ T a₁ b₁ α < windowRiskAverted h₂ T a₂ b₂ β := by
  refine ⟨?_, ?_, ?_⟩
  · simp [hazardExceedance, hEq]
  · unfold windowRiskAverted windowInterventionRisk
    have hlt : -(cumHazard h₁ T - β * ∫ u in a₂..b₂, h₁ u) <
        -(cumHazard h₁ T - α * ∫ u in a₁..b₁, h₁ u) := by linarith
    have hexp := Real.exp_lt_exp.mpr hlt
    linarith
  · unfold windowRiskAverted windowInterventionRisk
    have hlt : -(cumHazard h₂ T - α * ∫ u in a₁..b₁, h₂ u) <
        -(cumHazard h₂ T - β * ∫ u in a₂..b₂, h₂ u) := by linarith
    have hexp := Real.exp_lt_exp.mpr hlt
    linarith

private lemma hasDerivAt_comp_pow_succ {f : ℝ → ℝ} {f' u : ℝ} (hf : HasDerivAt f f' u) :
    ∀ n : ℕ, HasDerivAt (fun x => f x ^ (n + 1)) (((n + 1 : ℕ) : ℝ) * f u ^ n * f') u
  | 0 => by simpa using hf
  | n + 1 => by
    have ih := hasDerivAt_comp_pow_succ hf n
    have hmul : HasDerivAt (fun x => f x ^ (n + 1) * f x)
        ((((n + 1 : ℕ) : ℝ) * f u ^ n * f') * f u + f u ^ (n + 1) * f') u :=
      ih.mul hf
    have hderiv :
        (((n + 1 : ℕ) : ℝ) * f u ^ n * f') * f u + f u ^ (n + 1) * f' =
          (((n + 2 : ℕ) : ℝ) * f u ^ (n + 1) * f') := by
      push_cast; ring
    have hfun : (fun x => f x ^ (n + 1) * f x) = fun x => f x ^ (n + 2) := by
      ext x; ring
    rw [hfun, hderiv] at hmul
    exact hmul

/-- Concrete continuous polynomial-Beta hazard instantiation over `[0, 75]` (`2025–2100`),
calibrated to exact endpoint `R(75) = 1/10` with the exact paper intervention windows
`[2, 22]` (`2027–2047`, `α = 30%`) and `[15, 75]` (`2040–2100`, `β = 45%`):
`φ₁(u) = (u/75)(1 - u/75)^9` (`Beta(2, 10)` front-loaded) vs.
`φ₂(u) = (u/75)^3(1 - u/75)` (`Beta(4, 2)` back-loaded). -/
theorem fig2_continuous_beta_hazard_reversal :
    let φ₁ : ℝ → ℝ := fun u => (u / 75) * (1 - u / 75) ^ 9
    let φ₂ : ℝ → ℝ := fun u => (u / 75) ^ 3 * (1 - u / 75)
    let h₁ := calibratedHazard φ₁ 75 (1 / 10)
    let h₂ := calibratedHazard φ₂ 75 (1 / 10)
    hazardExceedance h₁ 75 = 1 / 10 ∧
    hazardExceedance h₂ 75 = 1 / 10 ∧
    windowRiskAverted h₁ 75 15 75 (9 / 20) < windowRiskAverted h₁ 75 2 22 (3 / 10) ∧
    windowRiskAverted h₂ 75 2 22 (3 / 10) < windowRiskAverted h₂ 75 15 75 (9 / 20) := by
  intro φ₁ φ₂ h₁ h₂
  let F₁ : ℝ → ℝ := fun u => -(75 / 110 : ℝ) * (1 - u / 75) ^ 10 * (1 + 10 * (u / 75))
  let F₂ : ℝ → ℝ := fun u => (75 / 20 : ℝ) * (5 * (u / 75) ^ 4 - 4 * (u / 75) ^ 5)
  have hF₁_deriv : ∀ u : ℝ, HasDerivAt F₁ (φ₁ u) u := by
    intro u
    have hu : HasDerivAt (fun x : ℝ => x / 75) (1 / 75) u := by
      simpa using (hasDerivAt_id u).div_const (75 : ℝ)
    have h1mu : HasDerivAt (fun x : ℝ => 1 - x / 75) (-(1 / 75)) u := hu.const_sub 1
    have hpow := hasDerivAt_comp_pow_succ h1mu 9
    have hlin : HasDerivAt (fun x : ℝ => 1 + 10 * (x / 75)) (10 * (1 / 75)) u :=
      (hu.const_mul 10).const_add 1
    have hprod : HasDerivAt F₁
        ((-(75 / 110 : ℝ) * (((9 + 1 : ℕ) : ℝ) * (1 - u / 75) ^ 9 * -(1 / 75))) * (1 + 10 * (u / 75)) +
          -(75 / 110 : ℝ) * (1 - u / 75) ^ (9 + 1) * (10 * (1 / 75))) u :=
      (hpow.const_mul (-(75 / 110 : ℝ))).mul hlin
    exact hprod.congr_deriv (by simp only [φ₁]; push_cast; ring)
  have hF₂_deriv : ∀ u : ℝ, HasDerivAt F₂ (φ₂ u) u := by
    intro u
    have hu : HasDerivAt (fun x : ℝ => x / 75) (1 / 75) u := by
      simpa using (hasDerivAt_id u).div_const (75 : ℝ)
    have h4 := hasDerivAt_comp_pow_succ hu 3
    have h5 := hasDerivAt_comp_pow_succ hu 4
    have hcomb : HasDerivAt F₂
        ((75 / 20 : ℝ) *
          (5 * (((3 + 1 : ℕ) : ℝ) * (u / 75) ^ 3 * (1 / 75)) -
           4 * (((4 + 1 : ℕ) : ℝ) * (u / 75) ^ 4 * (1 / 75)))) u :=
      ((h4.const_mul 5).sub (h5.const_mul 4)).const_mul (75 / 20 : ℝ)
    exact hcomb.congr_deriv (by simp only [φ₂]; push_cast; ring)
  have hI₁ : ∀ a b : ℝ, ∫ u in a..b, φ₁ u = F₁ b - F₁ a := fun a b =>
    intervalIntegral.integral_eq_sub_of_hasDerivAt (fun u _ => hF₁_deriv u)
      ((by fun_prop : Continuous φ₁).intervalIntegrable a b)
  have hI₂ : ∀ a b : ℝ, ∫ u in a..b, φ₂ u = F₂ b - F₂ a := fun a b =>
    intervalIntegral.integral_eq_sub_of_hasDerivAt (fun u _ => hF₂_deriv u)
      ((by fun_prop : Continuous φ₂).intervalIntegrable a b)
  have htot₁_pos : 0 < ∫ u in (0 : ℝ)..75, φ₁ u := by
    rw [hI₁]; simp only [F₁]; norm_num
  have htot₂_pos : 0 < ∫ u in (0 : ℝ)..75, φ₂ u := by
    rw [hI₂]; simp only [F₂]; norm_num
  have hR₁ : hazardExceedance h₁ 75 = 1 / 10 :=
    hazardExceedance_calibratedHazard htot₁_pos (by norm_num)
  have hR₂ : hazardExceedance h₂ 75 = 1 / 10 :=
    hazardExceedance_calibratedHazard htot₂_pos (by norm_num)
  have hlog_pos : 0 < -Real.log (1 - (1 / 10 : ℝ)) := by
    have : Real.log (1 - (1 / 10 : ℝ)) < 0 := Real.log_neg (by norm_num) (by norm_num)
    linarith
  have hc₁_pos : 0 < -Real.log (1 - (1 / 10 : ℝ)) / ∫ v in (0 : ℝ)..75, φ₁ v :=
    div_pos hlog_pos htot₁_pos
  have hc₂_pos : 0 < -Real.log (1 - (1 / 10 : ℝ)) / ∫ v in (0 : ℝ)..75, φ₂ v :=
    div_pos hlog_pos htot₂_pos
  have hcumEq : cumHazard h₁ 75 = cumHazard h₂ 75 := by
    unfold cumHazard h₁ h₂ calibratedHazard
    rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
        div_mul_cancel₀ _ htot₁_pos.ne', div_mul_cancel₀ _ htot₂_pos.ne']
  have hwin₁ : (9 / 20 : ℝ) * (∫ u in (15 : ℝ)..75, h₁ u) <
      (3 / 10 : ℝ) * (∫ u in (2 : ℝ)..22, h₁ u) := by
    simp only [h₁, calibratedHazard, intervalIntegral.integral_const_mul]
    have hq : (9 / 20 : ℝ) * (∫ u in (15 : ℝ)..75, φ₁ u) <
        (3 / 10 : ℝ) * (∫ u in (2 : ℝ)..22, φ₁ u) := by
      rw [hI₁, hI₁]; simp only [F₁]; norm_num
    nlinarith
  have hwin₂ : (3 / 10 : ℝ) * (∫ u in (2 : ℝ)..22, h₂ u) <
      (9 / 20 : ℝ) * (∫ u in (15 : ℝ)..75, h₂ u) := by
    simp only [h₂, calibratedHazard, intervalIntegral.integral_const_mul]
    have hq : (3 / 10 : ℝ) * (∫ u in (2 : ℝ)..22, φ₂ u) <
        (9 / 20 : ℝ) * (∫ u in (15 : ℝ)..75, φ₂ u) := by
      rw [hI₂, hI₂]; simp only [F₂]; norm_num
    nlinarith
  have hrev := continuous_intervention_preference_reversal hcumEq hwin₁ hwin₂
  exact ⟨hR₁, hR₂, hrev.2.1, hrev.2.2⟩

end ExpectedHarm

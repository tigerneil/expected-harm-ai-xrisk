import ExpectedHarm.Core
import Mathlib.Probability.Distributions.Pareto
import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.Probability.Distributions.Gamma
import Mathlib.Probability.Distributions.Exponential
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Gamma.Basic
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/-!
# Coherent Tail Risk (`CVaR_α`) and Weitzman's Dismal Theorem

Formalizes:
1. Rockafellar–Uryasev `CVaR_α`, conservatism over `E[Harm]`, all coherent
   risk-measure axioms (monotonicity, translation equivariance, positive
   homogeneity, subadditivity, convexity), monotonicity in `α`, and a discrete
   counterexample demonstrating VaR non-subadditivity vs. `CVaR` coherence.
2. Weitzman's Dismal Theorem (2009): finite Gaussian benchmark, divergence of
   exponential marginal utility / CRRA loss under power-law tails (including
   `paretoMeasure`), the Bayesian Gamma–Exponential mixture producing a Lomax
   power-law tail, and divergence of the capped consumption-floor bound as
   `ε → 0⁺`.
-/

open MeasureTheory ProbabilityTheory Real Filter Topology BigOperators

namespace ExpectedHarm

/-! ## 1. Coherent Conditional Value-at-Risk (`CVaR_α`) -/

section CVaR

variable {Ω : Type*} [MeasurableSpace Ω]

/-- Rockafellar–Uryasev variational objective: `F_α(z) = z + (1 - α)⁻¹ E[(S - z)⁺]`. -/
noncomputable def ruObjective (μ : Measure Ω) (S : Ω → ℝ) (α z : ℝ) : ℝ :=
  z + (1 - α)⁻¹ * ∫ ω, max (S ω - z) 0 ∂μ

/-- Conditional Value-at-Risk (`CVaR_α` / Expected Shortfall) via Rockafellar–Uryasev:
`CVaR_α(S) = inf_{z ∈ ℝ} (z + (1 - α)⁻¹ E[(S - z)⁺])`. -/
noncomputable def cvar (μ : Measure Ω) (S : Ω → ℝ) (α : ℝ) : ℝ :=
  sInf (Set.range (ruObjective μ S α))

lemma integrable_max_sub_zero (μ : Measure Ω) [IsProbabilityMeasure μ]
    {S : Ω → ℝ} (hS : Integrable S μ) (z : ℝ) :
    Integrable (fun ω => max (S ω - z) 0) μ :=
  (hS.sub (integrable_const z)).sup (integrable_const 0)

/-- Every Rockafellar–Uryasev objective value dominates `E[Harm]` for `0 ≤ α < 1`. -/
theorem expectedHarm_le_ruObjective (μ : Measure Ω) [IsProbabilityMeasure μ]
    {S : Ω → ℝ} (hS : Integrable S μ) {α : ℝ} (hα0 : 0 ≤ α) (hα1 : α < 1) (z : ℝ) :
    expectedHarm μ S ≤ ruObjective μ S α z := by
  have h1α_pos : 0 < 1 - α := by linarith
  have hinv_ge_one : 1 ≤ (1 - α)⁻¹ := by
    rw [le_inv_comm₀ (by norm_num : (0 : ℝ) < 1) h1α_pos]
    linarith
  have hinv_nn : 0 ≤ (1 - α)⁻¹ := le_trans (by norm_num) hinv_ge_one
  have hpos_int : Integrable (fun ω => max (S ω - z) 0) μ :=
    integrable_max_sub_zero μ hS z
  have hexcess_nn : 0 ≤ ∫ ω, max (S ω - z) 0 ∂μ :=
    integral_nonneg fun _ => le_max_right _ _
  have hdiff_le : expectedHarm μ S - z ≤ ∫ ω, max (S ω - z) 0 ∂μ := by
    have hlin : ∫ ω, (S ω - z) ∂μ = expectedHarm μ S - z := by
      rw [integral_sub hS (integrable_const z), integral_const]
      simp [expectedHarm]
    rw [← hlin]
    exact integral_mono (hS.sub (integrable_const z)) hpos_int fun ω => le_max_left _ _
  unfold ruObjective
  rcases le_or_gt z (expectedHarm μ S) with hle | hgt
  · have hmul : 1 * ∫ ω, max (S ω - z) 0 ∂μ ≤ (1 - α)⁻¹ * ∫ ω, max (S ω - z) 0 ∂μ :=
      mul_le_mul_of_nonneg_right hinv_ge_one hexcess_nn
    linarith
  · have hmul : 0 ≤ (1 - α)⁻¹ * ∫ ω, max (S ω - z) 0 ∂μ :=
      mul_nonneg hinv_nn hexcess_nn
    linarith

lemma ruObjective_bddBelow (μ : Measure Ω) [IsProbabilityMeasure μ]
    {S : Ω → ℝ} (hS : Integrable S μ) {α : ℝ} (hα0 : 0 ≤ α) (hα1 : α < 1) :
    BddBelow (Set.range (ruObjective μ S α)) :=
  ⟨expectedHarm μ S, by rintro _ ⟨z, rfl⟩; exact expectedHarm_le_ruObjective μ hS hα0 hα1 z⟩

/-- Conservatism: `E[Harm] ≤ CVaR_α(S)` for every `α ∈ [0, 1)`. -/
theorem expectedHarm_le_cvar (μ : Measure Ω) [IsProbabilityMeasure μ]
    {S : Ω → ℝ} (hS : Integrable S μ) {α : ℝ} (hα0 : 0 ≤ α) (hα1 : α < 1) :
    expectedHarm μ S ≤ cvar μ S α :=
  le_csInf (Set.range_nonempty _) (by rintro _ ⟨z, rfl⟩; exact expectedHarm_le_ruObjective μ hS hα0 hα1 z)

/-- Upper bound by any almost-sure ceiling `M`. -/
theorem cvar_le_const (μ : Measure Ω) [IsProbabilityMeasure μ]
    {S : Ω → ℝ} (hS : Integrable S μ) {α M : ℝ} (hα0 : 0 ≤ α) (hα1 : α < 1)
    (hbdd : S ≤ᵐ[μ] fun _ => M) :
    cvar μ S α ≤ M := by
  have hle := csInf_le (ruObjective_bddBelow μ hS hα0 hα1) ⟨M, rfl⟩
  have hzero : ∫ ω, max (S ω - M) 0 ∂μ = 0 := by
    refine integral_eq_zero_of_ae ?_
    filter_upwards [hbdd] with ω hω
    exact max_eq_right (sub_nonpos.mpr hω)
  unfold cvar
  simpa [ruObjective, hzero] using hle

/-- Constant normalization: `CVaR_α(c) = c`. -/
theorem cvar_const (μ : Measure Ω) [IsProbabilityMeasure μ]
    (c : ℝ) {α : ℝ} (hα0 : 0 ≤ α) (hα1 : α < 1) :
    cvar μ (fun _ => c) α = c := by
  refine le_antisymm
    (cvar_le_const μ (integrable_const c) hα0 hα1 (ae_of_all _ fun _ => le_rfl)) ?_
  have h := expectedHarm_le_cvar μ (integrable_const c) hα0 hα1
  simpa [expectedHarm] using h

/-- At `α = 0`, `CVaR_0` collapses exactly to `E[Harm]` for non-negative harm. -/
theorem cvar_zero_eq_expectedHarm (μ : Measure Ω) [IsProbabilityMeasure μ]
    {S : Ω → ℝ} (hS : Integrable S μ) (hnn : 0 ≤ᵐ[μ] S) :
    cvar μ S 0 = expectedHarm μ S := by
  refine le_antisymm ?_ (expectedHarm_le_cvar μ hS le_rfl (by norm_num))
  have hle : cvar μ S 0 ≤ ruObjective μ S 0 0 :=
    csInf_le (ruObjective_bddBelow μ hS le_rfl (by norm_num)) ⟨0, rfl⟩
  have hru : ruObjective μ S 0 0 = expectedHarm μ S := by
    unfold ruObjective expectedHarm
    simp only [sub_zero, inv_one, one_mul, zero_add]
    refine integral_congr_ae ?_
    filter_upwards [hnn] with ω hω
    exact max_eq_left hω
  linarith

/-- Monotonicity: `S₁ ≤ᵐ S₂` implies `CVaR_α(S₁) ≤ CVaR_α(S₂)`. -/
theorem cvar_mono (μ : Measure Ω) [IsProbabilityMeasure μ]
    {S₁ S₂ : Ω → ℝ} (h₁ : Integrable S₁ μ) (h₂ : Integrable S₂ μ)
    {α : ℝ} (hα0 : 0 ≤ α) (hα1 : α < 1) (hle : S₁ ≤ᵐ[μ] S₂) :
    cvar μ S₁ α ≤ cvar μ S₂ α := by
  have hinv_nn : 0 ≤ (1 - α)⁻¹ := inv_nonneg.mpr (by linarith)
  refine le_csInf (Set.range_nonempty _) ?_
  rintro _ ⟨z, rfl⟩
  refine le_trans (csInf_le (ruObjective_bddBelow μ h₁ hα0 hα1) ⟨z, rfl⟩) ?_
  unfold ruObjective
  have hint : ∫ ω, max (S₁ ω - z) 0 ∂μ ≤ ∫ ω, max (S₂ ω - z) 0 ∂μ := by
    refine integral_mono_ae (integrable_max_sub_zero μ h₁ z) (integrable_max_sub_zero μ h₂ z) ?_
    filter_upwards [hle] with ω hω
    exact max_le_max_right 0 (by linarith)
  have hmul := mul_le_mul_of_nonneg_left hint hinv_nn
  linarith

/-- Monotonicity in confidence level: `α₁ ≤ α₂` implies `CVaR_{α₁}(S) ≤ CVaR_{α₂}(S)`. -/
theorem cvar_mono_alpha (μ : Measure Ω) [IsProbabilityMeasure μ]
    {S : Ω → ℝ} (hS : Integrable S μ)
    {α₁ α₂ : ℝ} (hα₁ : 0 ≤ α₁) (hle : α₁ ≤ α₂) (hα₂ : α₂ < 1) :
    cvar μ S α₁ ≤ cvar μ S α₂ := by
  have hα₁_lt : α₁ < 1 := lt_of_le_of_lt hle hα₂
  have hinv_le : (1 - α₁)⁻¹ ≤ (1 - α₂)⁻¹ := by
    rw [inv_le_inv₀ (by linarith : 0 < 1 - α₁) (by linarith : 0 < 1 - α₂)]
    linarith
  refine le_csInf (Set.range_nonempty _) ?_
  rintro _ ⟨z, rfl⟩
  refine le_trans (csInf_le (ruObjective_bddBelow μ hS hα₁ hα₁_lt) ⟨z, rfl⟩) ?_
  unfold ruObjective
  have hexcess_nn : 0 ≤ ∫ ω, max (S ω - z) 0 ∂μ := integral_nonneg fun _ => le_max_right _ _
  have hmul := mul_le_mul_of_nonneg_right hinv_le hexcess_nn
  linarith

/-- Translation equivariance: `CVaR_α(S + c) = CVaR_α(S) + c`. -/
theorem cvar_add_const (μ : Measure Ω) [IsProbabilityMeasure μ]
    {S : Ω → ℝ} (hS : Integrable S μ) (c : ℝ) {α : ℝ} (hα0 : 0 ≤ α) (hα1 : α < 1) :
    cvar μ (fun ω => S ω + c) α = cvar μ S α + c := by
  have hSc : Integrable (fun ω => S ω + c) μ := hS.add (integrable_const c)
  have hshift : ∀ z : ℝ, ruObjective μ (fun ω => S ω + c) α (z + c) = ruObjective μ S α z + c := by
    intro z
    unfold ruObjective
    have heq : (fun ω => max (S ω + c - (z + c)) 0) = fun ω => max (S ω - z) 0 := by
      ext ω; congr 1; ring
    rw [heq]; ring
  refine le_antisymm ?_ ?_
  · have hsub : cvar μ (fun ω => S ω + c) α - c ≤ cvar μ S α := by
      refine le_csInf (Set.range_nonempty _) ?_
      rintro _ ⟨z, rfl⟩
      have h1 : cvar μ (fun ω => S ω + c) α ≤ ruObjective μ (fun ω => S ω + c) α (z + c) :=
        csInf_le (ruObjective_bddBelow μ hSc hα0 hα1) ⟨z + c, rfl⟩
      rw [hshift z] at h1
      linarith
    linarith
  · refine le_csInf (Set.range_nonempty _) ?_
    rintro _ ⟨z, rfl⟩
    have h1 : cvar μ S α ≤ ruObjective μ S α (z - c) :=
      csInf_le (ruObjective_bddBelow μ hS hα0 hα1) ⟨z - c, rfl⟩
    have hs := hshift (z - c)
    rw [sub_add_cancel] at hs
    rw [hs]
    linarith

/-- Positive homogeneity: `CVaR_α(c · S) = c · CVaR_α(S)` for all `c ≥ 0`. -/
theorem cvar_pos_homog (μ : Measure Ω) [IsProbabilityMeasure μ]
    {S : Ω → ℝ} (hS : Integrable S μ) {c : ℝ} (hc : 0 ≤ c)
    {α : ℝ} (hα0 : 0 ≤ α) (hα1 : α < 1) :
    cvar μ (fun ω => c * S ω) α = c * cvar μ S α := by
  rcases hc.eq_or_lt with rfl | hpos
  · simpa using cvar_const μ 0 hα0 hα1
  · have hcS : Integrable (fun ω => c * S ω) μ := hS.const_mul c
    have hscale : ∀ z : ℝ, ruObjective μ (fun ω => c * S ω) α (c * z) =
        c * ruObjective μ S α z := by
      intro z
      unfold ruObjective
      have heq : (fun ω => max (c * S ω - c * z) 0) = fun ω => c * max (S ω - z) 0 := by
        ext ω
        rw [← mul_sub, mul_max_of_nonneg _ _ hpos.le, mul_zero]
      rw [heq, integral_const_mul]
      ring
    refine le_antisymm ?_ ?_
    · have hdiv : cvar μ (fun ω => c * S ω) α / c ≤ cvar μ S α := by
        refine le_csInf (Set.range_nonempty _) ?_
        rintro _ ⟨z, rfl⟩
        have h1 : cvar μ (fun ω => c * S ω) α ≤ ruObjective μ (fun ω => c * S ω) α (c * z) :=
          csInf_le (ruObjective_bddBelow μ hcS hα0 hα1) ⟨c * z, rfl⟩
        rw [hscale z] at h1
        exact (div_le_iff₀ hpos).mpr (by linarith)
      have := (div_le_iff₀ hpos).mp hdiv
      linarith
    · refine le_csInf (Set.range_nonempty _) ?_
      rintro _ ⟨z, rfl⟩
      have h1 : cvar μ S α ≤ ruObjective μ S α (z / c) :=
        csInf_le (ruObjective_bddBelow μ hS hα0 hα1) ⟨z / c, rfl⟩
      have hs := hscale (z / c)
      rw [mul_div_cancel₀ _ hpos.ne'] at hs
      rw [hs]
      exact mul_le_mul_of_nonneg_left h1 hpos.le

/-- Subadditivity: `CVaR_α(S₁ + S₂) ≤ CVaR_α(S₁) + CVaR_α(S₂)`. -/
theorem cvar_subadd (μ : Measure Ω) [IsProbabilityMeasure μ]
    {S₁ S₂ : Ω → ℝ} (h₁ : Integrable S₁ μ) (h₂ : Integrable S₂ μ)
    {α : ℝ} (hα0 : 0 ≤ α) (hα1 : α < 1) :
    cvar μ (fun ω => S₁ ω + S₂ ω) α ≤ cvar μ S₁ α + cvar μ S₂ α := by
  have h12 : Integrable (fun ω => S₁ ω + S₂ ω) μ := h₁.add h₂
  have hinv_nn : 0 ≤ (1 - α)⁻¹ := inv_nonneg.mpr (by linarith)
  have hpair : ∀ z₁ z₂ : ℝ, cvar μ (fun ω => S₁ ω + S₂ ω) α ≤
      ruObjective μ S₁ α z₁ + ruObjective μ S₂ α z₂ := by
    intro z₁ z₂
    refine le_trans (csInf_le (ruObjective_bddBelow μ h12 hα0 hα1) ⟨z₁ + z₂, rfl⟩) ?_
    unfold ruObjective
    have hpt : ∀ ω, max (S₁ ω + S₂ ω - (z₁ + z₂)) 0 ≤
        max (S₁ ω - z₁) 0 + max (S₂ ω - z₂) 0 := by
      intro ω
      refine max_le ?_ (add_nonneg (le_max_right _ _) (le_max_right _ _))
      linarith [le_max_left (S₁ ω - z₁) 0, le_max_left (S₂ ω - z₂) 0]
    have hint : ∫ ω, max (S₁ ω + S₂ ω - (z₁ + z₂)) 0 ∂μ ≤
        (∫ ω, max (S₁ ω - z₁) 0 ∂μ) + ∫ ω, max (S₂ ω - z₂) 0 ∂μ := by
      rw [← integral_add (integrable_max_sub_zero μ h₁ z₁) (integrable_max_sub_zero μ h₂ z₂)]
      exact integral_mono (integrable_max_sub_zero μ h12 (z₁ + z₂))
        ((integrable_max_sub_zero μ h₁ z₁).add (integrable_max_sub_zero μ h₂ z₂)) hpt
    have hmul := mul_le_mul_of_nonneg_left hint hinv_nn
    linarith
  have hstep1 : ∀ z₂ : ℝ, cvar μ (fun ω => S₁ ω + S₂ ω) α - ruObjective μ S₂ α z₂ ≤
      cvar μ S₁ α := by
    intro z₂
    refine le_csInf (Set.range_nonempty _) ?_
    rintro _ ⟨z₁, rfl⟩
    linarith [hpair z₁ z₂]
  have hstep2 : cvar μ (fun ω => S₁ ω + S₂ ω) α - cvar μ S₁ α ≤ cvar μ S₂ α := by
    refine le_csInf (Set.range_nonempty _) ?_
    rintro _ ⟨z₂, rfl⟩
    linarith [hstep1 z₂]
  linarith

/-- Convexity: `CVaR_α(t S₁ + (1 - t) S₂) ≤ t CVaR_α(S₁) + (1 - t) CVaR_α(S₂)`
for `t ∈ [0, 1]`. -/
theorem cvar_convex (μ : Measure Ω) [IsProbabilityMeasure μ]
    {S₁ S₂ : Ω → ℝ} (h₁ : Integrable S₁ μ) (h₂ : Integrable S₂ μ)
    {t α : ℝ} (ht0 : 0 ≤ t) (ht1 : t ≤ 1) (hα0 : 0 ≤ α) (hα1 : α < 1) :
    cvar μ (fun ω => t * S₁ ω + (1 - t) * S₂ ω) α ≤
      t * cvar μ S₁ α + (1 - t) * cvar μ S₂ α := by
  calc cvar μ (fun ω => t * S₁ ω + (1 - t) * S₂ ω) α
      ≤ cvar μ (fun ω => t * S₁ ω) α + cvar μ (fun ω => (1 - t) * S₂ ω) α :=
        cvar_subadd μ (h₁.const_mul t) (h₂.const_mul (1 - t)) hα0 hα1
    _ = t * cvar μ S₁ α + (1 - t) * cvar μ S₂ α := by
        rw [cvar_pos_homog μ h₁ ht0 hα0 hα1, cvar_pos_homog μ h₂ (by linarith) hα0 hα1]

end CVaR

/-! ## 2. Discrete VaR Non-Subadditivity vs. `CVaR` Coherence -/

/-- Discrete Value-at-Risk: `VaR_α(S) = inf {z | P(S ≤ z) ≥ α}`. -/
noncomputable def discreteVaR {ι : Type*} [Fintype ι]
    (P : DiscreteDist ι) (S : ι → ℝ) (α : ℝ) : ℝ := by
  classical
  exact sInf {z : ℝ | α ≤ ∑ i ∈ Finset.univ.filter (fun i => S i ≤ z), P.prob i}

/-- Discrete Rockafellar–Uryasev `CVaR_α` over finite probability spaces. -/
noncomputable def discreteCvar {ι : Type*} [Fintype ι]
    (P : DiscreteDist ι) (S : ι → ℝ) (α : ℝ) : ℝ :=
  sInf (Set.range fun z => z + (1 - α)⁻¹ * P.expectedHarm (fun i => max (S i - z) 0))

private lemma discrete_ru_lb {ι : Type*} [Fintype ι]
    (P : DiscreteDist ι) (S : ι → ℝ) {α : ℝ} (hα0 : 0 ≤ α) (hα1 : α < 1) :
    BddBelow (Set.range fun z => z + (1 - α)⁻¹ * P.expectedHarm (fun i => max (S i - z) 0)) := by
  refine ⟨P.expectedHarm S, ?_⟩
  rintro _ ⟨z, rfl⟩
  have h1α : 0 < 1 - α := by linarith
  have hinv_ge : 1 ≤ (1 - α)⁻¹ := by
    rw [le_inv_comm₀ (by norm_num : (0 : ℝ) < 1) h1α]; linarith
  have hex_nn : 0 ≤ P.expectedHarm (fun i => max (S i - z) 0) :=
    P.expectedHarm_nonneg fun _ => le_max_right _ _
  have hdiff : P.expectedHarm S - z ≤ P.expectedHarm (fun i => max (S i - z) 0) := by
    calc P.expectedHarm S - z = P.expectedHarm (fun i => S i - z) := by
          rw [P.expectedHarm_sub, P.expectedHarm_const]
      _ ≤ P.expectedHarm (fun i => max (S i - z) 0) :=
          P.expectedHarm_mono fun _ => le_max_left _ _
  rcases le_or_gt z (P.expectedHarm S) with hle | hgt
  · nlinarith
  · nlinarith

/-- Concrete 3-state counterexample contrasting VaR and CVaR at `α = 0.95`:
Two independent-like catastrophic triggers each occur with probability `4%`
(leaving `92%` benign). `VaR_{0.95}` assigns `0` to each trigger individually
but `1` to their sum (violating subadditivity), while `CVaR_{0.95}` assigns `4/5`
to each trigger and `1` to their sum (respecting subadditivity: `1 ≤ 4/5 + 4/5`). -/
theorem var_violates_subadditivity_while_cvar_coherent :
    let P : DiscreteDist (Fin 3) := {
      prob := ![92 / 100, 4 / 100, 4 / 100]
      prob_nonneg := fun i => by fin_cases i <;> norm_num
      prob_sum_one := by simp [Fin.sum_univ_three]; norm_num }
    let S₁ : Fin 3 → ℝ := ![0, 1, 0]
    let S₂ : Fin 3 → ℝ := ![0, 0, 1]
    let α : ℝ := 95 / 100
    discreteVaR P S₁ α = 0 ∧
    discreteVaR P S₂ α = 0 ∧
    discreteVaR P (fun i => S₁ i + S₂ i) α = 1 ∧
    discreteVaR P S₁ α + discreteVaR P S₂ α < discreteVaR P (fun i => S₁ i + S₂ i) α ∧
    discreteCvar P S₁ α = 4 / 5 ∧
    discreteCvar P S₂ α = 4 / 5 ∧
    discreteCvar P (fun i => S₁ i + S₂ i) α = 1 ∧
    discreteCvar P (fun i => S₁ i + S₂ i) α ≤ discreteCvar P S₁ α + discreteCvar P S₂ α := by
  intro P S₁ S₂ α
  have hcdf : ∀ (S : Fin 3 → ℝ) (z : ℝ),
      ∑ i ∈ Finset.univ.filter (fun i => S i ≤ z), P.prob i =
      ∑ i : Fin 3, if S i ≤ z then P.prob i else 0 := fun S z => by
    classical rw [Finset.sum_filter]
  have hvar1 : discreteVaR P S₁ α = 0 := by
    have hmem : (0 : ℝ) ∈ {z : ℝ | α ≤ ∑ i ∈ Finset.univ.filter (fun i => S₁ i ≤ z), P.prob i} := by
      show α ≤ _; rw [hcdf, Fin.sum_univ_three]
      simp only [P, S₁, α, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
      norm_num
    have hlb : ∀ z ∈ {z : ℝ | α ≤ ∑ i ∈ Finset.univ.filter (fun i => S₁ i ≤ z), P.prob i}, (0 : ℝ) ≤ z := by
      intro z hz
      by_contra hlt; push Not at hlt
      change α ≤ _ at hz; rw [hcdf, Fin.sum_univ_three] at hz
      have h1 : ¬ (0 : ℝ) ≤ z := not_le.mpr hlt
      have h2 : ¬ (1 : ℝ) ≤ z := by linarith
      simp only [S₁, α, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val, h1, h2, ↓reduceIte] at hz
      norm_num at hz
    exact le_antisymm (csInf_le ⟨0, hlb⟩ hmem) (le_csInf ⟨0, hmem⟩ hlb)
  have hvar2 : discreteVaR P S₂ α = 0 := by
    have hmem : (0 : ℝ) ∈ {z : ℝ | α ≤ ∑ i ∈ Finset.univ.filter (fun i => S₂ i ≤ z), P.prob i} := by
      show α ≤ _; rw [hcdf, Fin.sum_univ_three]
      simp only [P, S₂, α, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
      norm_num
    have hlb : ∀ z ∈ {z : ℝ | α ≤ ∑ i ∈ Finset.univ.filter (fun i => S₂ i ≤ z), P.prob i}, (0 : ℝ) ≤ z := by
      intro z hz
      by_contra hlt; push Not at hlt
      change α ≤ _ at hz; rw [hcdf, Fin.sum_univ_three] at hz
      have h1 : ¬ (0 : ℝ) ≤ z := not_le.mpr hlt
      have h2 : ¬ (1 : ℝ) ≤ z := by linarith
      simp only [S₂, α, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val, h1, h2, ↓reduceIte] at hz
      norm_num at hz
    exact le_antisymm (csInf_le ⟨0, hlb⟩ hmem) (le_csInf ⟨0, hmem⟩ hlb)
  have hvar12 : discreteVaR P (fun i => S₁ i + S₂ i) α = 1 := by
    have hmem : (1 : ℝ) ∈ {z : ℝ | α ≤ ∑ i ∈ Finset.univ.filter (fun i => S₁ i + S₂ i ≤ z), P.prob i} := by
      show α ≤ _; rw [hcdf, Fin.sum_univ_three]
      simp only [P, S₁, S₂, α, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
      norm_num
    have hlb : ∀ z ∈ {z : ℝ | α ≤ ∑ i ∈ Finset.univ.filter (fun i => S₁ i + S₂ i ≤ z), P.prob i}, (1 : ℝ) ≤ z := by
      intro z hz
      by_contra hlt; push Not at hlt
      change α ≤ _ at hz; rw [hcdf, Fin.sum_univ_three] at hz
      have h1 : ¬ (1 : ℝ) ≤ z := not_le.mpr hlt
      have h0 : (if (0 : ℝ) ≤ z then (92 / 100 : ℝ) else 0) ≤ 92 / 100 := by
        split_ifs <;> norm_num
      simp only [P, S₁, S₂, α, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val,
        zero_add, add_zero, h1, ↓reduceIte] at hz
      linarith
    exact le_antisymm (csInf_le ⟨1, hlb⟩ hmem) (le_csInf ⟨1, hmem⟩ hlb)
  have hcvar1 : discreteCvar P S₁ α = 4 / 5 := by
    refine le_antisymm ?_ ?_
    · have h := csInf_le (discrete_ru_lb P S₁ (by norm_num : (0 : ℝ) ≤ α) (by norm_num : α < 1)) ⟨0, rfl⟩
      unfold discreteCvar
      simp only [DiscreteDist.expectedHarm, Fin.sum_univ_three, P, S₁, α,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val] at h ⊢
      norm_num at h ⊢
      exact h
    · refine le_csInf (Set.range_nonempty _) ?_
      rintro _ ⟨z, rfl⟩
      simp only [DiscreteDist.expectedHarm, Fin.sum_univ_three, P, S₁, α,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
      have hm0 : 0 - z ≤ max (0 - z) 0 := le_max_left _ _
      have hm0' : 0 ≤ max (0 - z) 0 := le_max_right _ _
      have hm1 : 1 - z ≤ max (1 - z) 0 := le_max_left _ _
      have hm1' : 0 ≤ max (1 - z) 0 := le_max_right _ _
      linarith
  have hcvar2 : discreteCvar P S₂ α = 4 / 5 := by
    refine le_antisymm ?_ ?_
    · have h := csInf_le (discrete_ru_lb P S₂ (by norm_num : (0 : ℝ) ≤ α) (by norm_num : α < 1)) ⟨0, rfl⟩
      unfold discreteCvar
      simp only [DiscreteDist.expectedHarm, Fin.sum_univ_three, P, S₂, α,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val] at h ⊢
      norm_num at h ⊢
      exact h
    · refine le_csInf (Set.range_nonempty _) ?_
      rintro _ ⟨z, rfl⟩
      simp only [DiscreteDist.expectedHarm, Fin.sum_univ_three, P, S₂, α,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
      have hm0 : 0 - z ≤ max (0 - z) 0 := le_max_left _ _
      have hm0' : 0 ≤ max (0 - z) 0 := le_max_right _ _
      have hm1 : 1 - z ≤ max (1 - z) 0 := le_max_left _ _
      have hm1' : 0 ≤ max (1 - z) 0 := le_max_right _ _
      linarith
  have hcvar12 : discreteCvar P (fun i => S₁ i + S₂ i) α = 1 := by
    refine le_antisymm ?_ ?_
    · have h := csInf_le (discrete_ru_lb P (fun i => S₁ i + S₂ i)
        (by norm_num : (0 : ℝ) ≤ α) (by norm_num : α < 1)) ⟨1, rfl⟩
      unfold discreteCvar
      simp only [DiscreteDist.expectedHarm, Fin.sum_univ_three, P, S₁, S₂, α,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val] at h ⊢
      norm_num at h ⊢
      exact h
    · refine le_csInf (Set.range_nonempty _) ?_
      rintro _ ⟨z, rfl⟩
      simp only [DiscreteDist.expectedHarm, Fin.sum_univ_three, P, S₁, S₂, α,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val, zero_add, add_zero]
      have hm0' : 0 ≤ max (0 - z) 0 := le_max_right _ _
      have hm1 : 1 - z ≤ max (1 - z) 0 := le_max_left _ _
      have hm1' : 0 ≤ max (1 - z) 0 := le_max_right _ _
      linarith
  refine ⟨hvar1, hvar2, hvar12, by linarith, hcvar1, hcvar2, hcvar12, by rw [hcvar1, hcvar2, hcvar12]; norm_num⟩

/-! ## 3. Weitzman's Dismal Theorem (2009) -/

/-- For multiplicative log-loss `c = exp(-L)` relative to baseline `c₀ = 1`,
CRRA welfare loss is affine in the exponential stochastic discount factor `exp((η - 1) L)`. -/
theorem crraLoss_exp_neg {η : ℝ} (hη : η ≠ 1) (L : ℝ) :
    crraLoss η 1 (Real.exp (-L)) = (Real.exp ((η - 1) * L) - 1) / (η - 1) := by
  unfold crraLoss crraUtility
  rw [Real.one_rpow, ← Real.exp_mul]
  have hexp : -L * (1 - η) = (η - 1) * L := by ring
  rw [hexp]
  have h1 : 1 - η ≠ 0 := sub_ne_zero.mpr hη.symm
  have h2 : η - 1 ≠ 0 := sub_ne_zero.mpr hη
  field_simp [h1, h2]
  ring

/-- **Thin-tail benchmark (Gaussian log-loss):** Under `L ~ N(μ, v)`, the exponential
stochastic discount factor `exp(η L)` is integrable with finite closed-form expectation. -/
theorem weitzman_gaussian_finite_sdf (μ : ℝ) (v : NNReal) (η : ℝ) :
    Integrable (fun L => Real.exp (η * L)) (gaussianReal μ v) ∧
    ∫ L, Real.exp (η * L) ∂(gaussianReal μ v) =
      Real.exp (μ * η + (v : ℝ) * η ^ 2 / 2) := by
  refine ⟨integrable_exp_mul_gaussianReal η, ?_⟩
  have h := congr_fun (mgf_id_gaussianReal (μ := μ) (v := v)) η
  simpa [mgf] using h

/-- Under Gaussian log-loss `L ~ N(μ, v)` and `η > 1`, expected CRRA welfare loss is finite. -/
theorem weitzman_gaussian_finite_crraLoss (μ : ℝ) (v : NNReal) {η : ℝ} (hη : 1 < η) :
    Integrable (fun L => crraLoss η 1 (Real.exp (-L))) (gaussianReal μ v) ∧
    ∫ L, crraLoss η 1 (Real.exp (-L)) ∂(gaussianReal μ v) =
      (Real.exp (μ * (η - 1) + (v : ℝ) * (η - 1) ^ 2 / 2) - 1) / (η - 1) := by
  have heq : (fun L => crraLoss η 1 (Real.exp (-L))) =
      fun L => (Real.exp ((η - 1) * L) - 1) / (η - 1) :=
    funext (crraLoss_exp_neg hη.ne')
  have hbase := weitzman_gaussian_finite_sdf μ v (η - 1)
  rw [heq]
  have hint : Integrable (fun L => (Real.exp ((η - 1) * L) - 1) / (η - 1))
      (gaussianReal μ v) :=
    (hbase.1.sub (integrable_const 1)).div_const (η - 1)
  refine ⟨hint, ?_⟩
  rw [integral_div, integral_sub hbase.1 (integrable_const 1), hbase.2, integral_const]
  simp

/-- Elementary growth bound: `exp(γ x) · c x^(-r)` is unbounded above as `x → ∞`
for any `γ, c, r > 0`. -/
lemma exp_mul_rpow_unbounded {γ c r x₀ : ℝ}
    (hγ : 0 < γ) (hc : 0 < c) (_hr : 0 < r) (hx₀ : 1 ≤ x₀) (M : ℝ) :
    ∃ x, x₀ ≤ x ∧ M ≤ Real.exp (γ * x) * (c * x ^ (-r)) := by
  let n : ℕ := Nat.ceil r + 1
  have hn_gt : r + 1 ≤ (n : ℝ) := by
    have h1 : r ≤ (Nat.ceil r : ℝ) := Nat.le_ceil r
    push_cast [n]
    linarith
  let K : ℝ := c * (γ ^ n / (n.factorial : ℝ))
  have hK : 0 < K := by positivity
  let x : ℝ := max x₀ (max M 1 / K)
  have hx_ge : x₀ ≤ x := le_max_left _ _
  have hx1 : 1 ≤ x := le_trans hx₀ hx_ge
  have hx0 : 0 < x := by linarith
  have hKx : M ≤ K * x := by
    have h1 : max M 1 / K ≤ x := le_max_right _ _
    have h2 : max M 1 ≤ K * x := by
      calc max M 1 = K * (max M 1 / K) := by field_simp [hK.ne']
        _ ≤ K * x := mul_le_mul_of_nonneg_left h1 hK.le
    exact le_trans (le_max_left M 1) h2
  refine ⟨x, hx_ge, ?_⟩
  have hexp : (γ * x) ^ n / (n.factorial : ℝ) ≤ Real.exp (γ * x) :=
    Real.pow_div_factorial_le_exp (γ * x) (by positivity) n
  have hxpow : x ≤ x ^ (n : ℝ) * x ^ (-r) := by
    rw [← Real.rpow_add hx0]
    calc x = x ^ (1 : ℝ) := (Real.rpow_one x).symm
      _ ≤ x ^ ((n : ℝ) + (-r)) := Real.rpow_le_rpow_of_exponent_le hx1 (by linarith)
  have hstep : K * x ≤ (γ * x) ^ n / (n.factorial : ℝ) * (c * x ^ (-r)) := by
    have hxn : (x : ℝ) ^ n = x ^ (n : ℝ) := (Real.rpow_natCast x n).symm
    have hmul : K * x ≤ K * (x ^ (n : ℝ) * x ^ (-r)) :=
      mul_le_mul_of_nonneg_left hxpow hK.le
    have hrew : K * (x ^ (n : ℝ) * x ^ (-r)) =
        (γ * x) ^ n / (n.factorial : ℝ) * (c * x ^ (-r)) := by
      simp only [K, mul_pow, hxn]
      ring
    linarith
  have hmono : (γ * x) ^ n / (n.factorial : ℝ) * (c * x ^ (-r)) ≤
      Real.exp (γ * x) * (c * x ^ (-r)) :=
    mul_le_mul_of_nonneg_right hexp (by positivity)
  linarith

/-- **Weitzman's Dismal Theorem (General Power-Law Tail):** For any measure `μ`
with a polynomial upper tail `μ([x, ∞)) ≥ c · x^(-r)` (`c, r > 0`) and any `γ > 0`,
the exponential stochastic discount factor `E[exp(γ L)]` diverges to `+∞`. -/
theorem weitzman_dismal_power_tail (μ : Measure ℝ) {γ c r x₀ : ℝ}
    (hγ : 0 < γ) (hc : 0 < c) (hr : 0 < r) (hx₀ : 1 ≤ x₀)
    (htail : ∀ x, x₀ ≤ x → ENNReal.ofReal (c * x ^ (-r)) ≤ μ (Set.Ici x)) :
    (∫⁻ L, ENNReal.ofReal (Real.exp (γ * L)) ∂μ = ⊤) ∧
    ¬ Integrable (fun L => Real.exp (γ * L)) μ := by
  have htop : ∫⁻ L, ENNReal.ofReal (Real.exp (γ * L)) ∂μ = ⊤ := by
    refine ENNReal.eq_top_of_forall_nnreal_le fun M => ?_
    obtain ⟨x, hx, hM⟩ := exp_mul_rpow_unbounded hγ hc hr hx₀ (M : ℝ)
    calc (M : ENNReal) = ENNReal.ofReal (M : ℝ) := by simp
      _ ≤ ENNReal.ofReal (Real.exp (γ * x) * (c * x ^ (-r))) := ENNReal.ofReal_le_ofReal hM
      _ = ENNReal.ofReal (Real.exp (γ * x)) * ENNReal.ofReal (c * x ^ (-r)) :=
          ENNReal.ofReal_mul (Real.exp_pos _).le
      _ ≤ ENNReal.ofReal (Real.exp (γ * x)) * μ (Set.Ici x) :=
          mul_le_mul_of_nonneg_left (htail x hx) zero_le
      _ = ∫⁻ _ in Set.Ici x, ENNReal.ofReal (Real.exp (γ * x)) ∂μ :=
          (setLIntegral_const _ _).symm
      _ ≤ ∫⁻ L in Set.Ici x, ENNReal.ofReal (Real.exp (γ * L)) ∂μ := by
          refine setLIntegral_mono' measurableSet_Ici fun L hL => ?_
          exact ENNReal.ofReal_le_ofReal (Real.exp_le_exp.mpr (by nlinarith [show x ≤ L from hL]))
      _ ≤ ∫⁻ L, ENNReal.ofReal (Real.exp (γ * L)) ∂μ := setLIntegral_le_lintegral _ _
  refine ⟨htop, ?_⟩
  intro hInt
  have hfin : ∫⁻ L, ‖Real.exp (γ * L)‖ₑ ∂μ < ⊤ := hInt.hasFiniteIntegral
  have heq : (fun L : ℝ => ‖Real.exp (γ * L)‖ₑ) =
      fun L => ENNReal.ofReal (Real.exp (γ * L)) := by
    ext L
    rw [Real.eNorm_eq_ofReal (Real.exp_pos _).le]
  rw [heq, htop] at hfin
  exact lt_irrefl ⊤ hfin

/-- Under any power-law tail and CRRA curvature `η > 1`, expected CRRA welfare loss
fails to be integrable (diverges to `+∞`). -/
theorem weitzman_dismal_crraLoss_not_integrable (μ : Measure ℝ) [IsProbabilityMeasure μ]
    {η c r x₀ : ℝ} (hη : 1 < η) (hc : 0 < c) (hr : 0 < r) (hx₀ : 1 ≤ x₀)
    (htail : ∀ x, x₀ ≤ x → ENNReal.ofReal (c * x ^ (-r)) ≤ μ (Set.Ici x)) :
    ¬ Integrable (fun L => crraLoss η 1 (Real.exp (-L))) μ := by
  intro hInt
  have h1 : Integrable (fun L => (η - 1) * crraLoss η 1 (Real.exp (-L)) + 1) μ :=
    (hInt.const_mul (η - 1)).add (integrable_const 1)
  have heq : (fun L => (η - 1) * crraLoss η 1 (Real.exp (-L)) + 1) =
      fun L => Real.exp ((η - 1) * L) := by
    ext L
    rw [crraLoss_exp_neg hη.ne']
    have hne : η - 1 ≠ 0 := by linarith
    field_simp [hne]
    ring
  rw [heq] at h1
  exact (weitzman_dismal_power_tail μ (by linarith) hc hr hx₀ htail).2 h1

/-- Exact upper tail survival function of Mathlib's `paretoMeasure t r`:
`paretoMeasure t r [x, ∞) = (t / x)^r` for `x ≥ t > 0`. -/
theorem paretoMeasure_Ici {t r x : ℝ} (ht : 0 < t) (hr : 0 < r) (hx : t ≤ x) :
    paretoMeasure t r (Set.Ici x) = ENNReal.ofReal ((t / x) ^ r) := by
  have hxpos : 0 < x := lt_of_lt_of_le ht hx
  rw [paretoMeasure, withDensity_apply _ measurableSet_Ici]
  have hcongr : ∫⁻ y in Set.Ici x, paretoPDF t r y =
      ∫⁻ y in Set.Ici x, ENNReal.ofReal (r * t ^ r * y ^ (-(r + 1))) :=
    setLIntegral_congr_fun measurableSet_Ici fun y hy => paretoPDF_of_le (le_trans hx hy)
  rw [hcongr]
  have hreal : ∫ y in Set.Ici x, r * t ^ r * y ^ (-(r + 1)) = (t / x) ^ r := by
    rw [integral_Ici_eq_integral_Ioi, integral_const_mul,
        integral_Ioi_rpow_of_lt (by linarith) hxpos]
    have hexp : -(r + 1) + 1 = -r := by ring
    rw [hexp, Real.div_rpow ht.le hxpos.le, Real.rpow_neg hxpos.le]
    have hrne : r ≠ 0 := hr.ne'
    field_simp [hrne]
  rw [← hreal]
  symm
  refine ofReal_integral_eq_lintegral_ofReal ?_ ?_
  · have hi : IntegrableOn (fun y : ℝ => y ^ (-(r + 1))) (Set.Ioi x) volume :=
      integrableOn_Ioi_rpow_of_lt (by linarith) hxpos
    change Integrable _ (volume.restrict (Set.Ici x))
    rw [← Measure.restrict_congr_set Ioi_ae_eq_Ici]
    exact hi.const_mul (r * t ^ r)
  · refine ae_restrict_of_forall_mem measurableSet_Ici fun y hy => ?_
    have hypos : 0 < y := lt_of_lt_of_le hxpos hy
    positivity

/-- **Weitzman's Dismal Theorem for Pareto Tails:** For *every* shape parameter `r > 0`
(even with finite mean and variance) and *every* `γ > 0`, `E[exp(γ L)] = +∞`. -/
theorem weitzman_dismal_pareto {t r γ : ℝ} (ht : 0 < t) (hr : 0 < r) (hγ : 0 < γ) :
    (∫⁻ L, ENNReal.ofReal (Real.exp (γ * L)) ∂(paretoMeasure t r) = ⊤) ∧
    ¬ Integrable (fun L => Real.exp (γ * L)) (paretoMeasure t r) := by
  refine weitzman_dismal_power_tail (paretoMeasure t r) hγ (Real.rpow_pos_of_pos ht r) hr
    (le_max_right t 1) fun x hx => ?_
  have htx : t ≤ x := le_trans (le_max_left t 1) hx
  have hxpos : 0 < x := lt_of_lt_of_le ht htx
  rw [paretoMeasure_Ici ht hr htx, Real.div_rpow ht.le hxpos.le, Real.rpow_neg hxpos.le]
  exact le_of_eq (by rw [div_eq_mul_inv])

theorem weitzman_dismal_pareto_crra {t r η : ℝ} (ht : 0 < t) (hr : 0 < r) (hη : 1 < η) :
    ¬ Integrable (fun L => crraLoss η 1 (Real.exp (-L))) (paretoMeasure t r) := by
  have : IsProbabilityMeasure (paretoMeasure t r) := isProbabilityMeasure_paretoMeasure ht hr
  refine weitzman_dismal_crraLoss_not_integrable (paretoMeasure t r) hη
    (Real.rpow_pos_of_pos ht r) hr (le_max_right t 1) fun x hx => ?_
  have htx : t ≤ x := le_trans (le_max_left t 1) hx
  have hxpos : 0 < x := lt_of_lt_of_le ht htx
  rw [paretoMeasure_Ici ht hr htx, Real.div_rpow ht.le hxpos.le, Real.rpow_neg hxpos.le]
  exact le_of_eq (by rw [div_eq_mul_inv])

/-! ## 4. Bayesian Parameter Uncertainty: Gamma–Exponential Mixture → Lomax Power Tail -/

/-- Integrating an exponential survival kernel `exp(-λ x)` against a Gamma prior
`λ ~ Gamma(shape = a, rate = b)` yields the exact Lomax (Pareto Type II) power-law
survival function `(b / (b + x))^a` — the Bayesian mechanism behind Weitzman's
structural fat tails. -/
theorem gamma_exponential_mixture_survival {a b x : ℝ} (ha : 0 < a) (hb : 0 < b) (hx : 0 ≤ x) :
    ∫ l, Real.exp (-(l * x)) ∂(gammaMeasure a b) = (b / (b + x)) ^ a := by
  unfold gammaMeasure gammaPDF
  rw [integral_withDensity_eq_integral_toReal_smul
    (measurable_gammaPDFReal a b).ennreal_ofReal
    (ae_of_all _ fun _ => ENNReal.ofReal_lt_top)]
  have hsimp : (fun l : ℝ => (ENNReal.ofReal (gammaPDFReal a b l)).toReal • Real.exp (-(l * x))) =
      fun l => gammaPDFReal a b l * Real.exp (-(l * x)) := by
    ext l
    simp only [smul_eq_mul, ENNReal.toReal_ofReal (gammaPDFReal_nonneg ha hb l)]
  rw [hsimp]
  have hsplit : ∫ l, gammaPDFReal a b l * Real.exp (-(l * x)) =
      ∫ l in Set.Ioi 0, (b ^ a / Real.Gamma a) * (l ^ (a - 1) * Real.exp (-((b + x) * l))) := by
    rw [← integral_add_compl measurableSet_Ioi]
    · have hzero : ∫ l in (Set.Ioi 0)ᶜ, gammaPDFReal a b l * Real.exp (-(l * x)) = 0 := by
        rw [setIntegral_congr_ae measurableSet_Ioi.compl (g := fun _ => (0 : ℝ))]
        · simp
        · have hne0 : ∀ᵐ l : ℝ, l ≠ 0 := by
            rw [ae_iff]; simp
          filter_upwards [hne0] with l hl hmem
          have hlt : l < 0 := lt_of_le_of_ne (not_lt.mp hmem) hl
          simp [gammaPDFReal, not_le.mpr hlt]
      rw [hzero, add_zero]
      refine setIntegral_congr_fun measurableSet_Ioi fun l hl => ?_
      have hl0 : 0 ≤ l := (Set.mem_Ioi.mp hl).le
      simp only [gammaPDFReal, hl0, ↓reduceIte]
      rw [mul_assoc, mul_assoc, ← Real.exp_add]
      congr 2; congr 1; ring
    · have h1 : Integrable (fun l => gammaPDFReal a b l) volume := by
        refine integrable_of_integral_eq_one ?_
        rw [integral_eq_lintegral_of_nonneg_ae
          (ae_of_all _ (gammaPDFReal_nonneg ha hb))
          (measurable_gammaPDFReal a b).aestronglyMeasurable]
        change (∫⁻ l, gammaPDF a b l).toReal = 1
        rw [lintegral_gammaPDF_eq_one ha hb, ENNReal.toReal_one]
      refine h1.mono' (by fun_prop) (ae_of_all _ fun l => ?_)
      rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (gammaPDFReal_nonneg ha hb l),
          abs_of_pos (Real.exp_pos _)]
      by_cases hl : 0 ≤ l
      · have hexp_le : Real.exp (-(l * x)) ≤ 1 := by
          rw [Real.exp_le_one_iff]; nlinarith
        exact le_trans (mul_le_mul_of_nonneg_left hexp_le (gammaPDFReal_nonneg ha hb l)) (by ring_nf; rfl)
      · simp [gammaPDFReal, hl]
  rw [hsplit, integral_const_mul, Real.integral_rpow_mul_exp_neg_mul_Ioi ha (by linarith)]
  have hG : Real.Gamma a ≠ 0 := (Real.Gamma_pos_of_pos ha).ne'
  rw [Real.div_rpow hb.le (by linarith : 0 ≤ b + x),
      Real.div_rpow zero_le_one (by linarith : 0 ≤ b + x), Real.one_rpow]
  field_simp [hG]

/-- Lomax (Pareto Type II) density produced by the Gamma–Exponential mixture. -/
noncomputable def lomaxPDFReal (a b x : ℝ) : ℝ :=
  if 0 ≤ x then a * b ^ a * (b + x) ^ (-(a + 1)) else 0

/-- Lomax probability measure on `[0, ∞)`. -/
noncomputable def lomaxMeasure (a b : ℝ) : Measure ℝ :=
  volume.withDensity (fun x => ENNReal.ofReal (lomaxPDFReal a b x))

lemma lomaxMeasure_Ici {a b x : ℝ} (ha : 0 < a) (hb : 0 < b) (hx : 0 ≤ x) :
    lomaxMeasure a b (Set.Ici x) = ENNReal.ofReal ((b / (b + x)) ^ a) := by
  have hbx : 0 < b + x := by linarith
  rw [lomaxMeasure, withDensity_apply _ measurableSet_Ici]
  have hcongr : ∫⁻ y in Set.Ici x, ENNReal.ofReal (lomaxPDFReal a b y) =
      ∫⁻ y in Set.Ici x, ENNReal.ofReal (a * b ^ a * (b + y) ^ (-(a + 1))) :=
    setLIntegral_congr_fun measurableSet_Ici fun y hy => by
      simp [lomaxPDFReal, le_trans hx hy]
  rw [hcongr]
  have hreal : ∫ y in Set.Ici x, a * b ^ a * (b + y) ^ (-(a + 1)) = (b / (b + x)) ^ a := by
    rw [integral_Ici_eq_integral_Ioi, integral_const_mul]
    have hshift : ∫ y in Set.Ioi x, (b + y) ^ (-(a + 1)) =
        ∫ u in Set.Ioi (b + x), u ^ (-(a + 1)) := by
      have h := MeasureTheory.integral_add_left_eq_self (μ := volume)
        (f := Set.indicator (Set.Ioi (b + x)) (fun u : ℝ => u ^ (-(a + 1)))) b
      rw [← integral_indicator measurableSet_Ioi, ← integral_indicator measurableSet_Ioi]
      convert h using 2
      ext y
      by_cases hy : x < y
      · have hby : b + x < b + y := by linarith
        simp [Set.mem_Ioi, hy, hby]
      · have hby : ¬ b + x < b + y := by linarith
        simp [Set.mem_Ioi, hy, hby]
    rw [hshift, integral_Ioi_rpow_of_lt (by linarith) hbx]
    have hexp : -(a + 1) + 1 = -a := by ring
    rw [hexp, Real.div_rpow hb.le hbx.le, Real.rpow_neg hbx.le]
    field_simp [ha.ne']
  have hint_on : IntegrableOn (fun y : ℝ => a * b ^ a * (b + y) ^ (-(a + 1))) (Set.Ici x) volume := by
    change Integrable _ (volume.restrict (Set.Ici x))
    rw [← Measure.restrict_congr_set Ioi_ae_eq_Ici]
    have hshift : IntegrableOn (fun y : ℝ => (b + y) ^ (-(a + 1))) (Set.Ioi x) volume := by
      have h1 : IntegrableOn (fun u : ℝ => u ^ (-(a + 1))) (Set.Ioi (b + x)) volume :=
        integrableOn_Ioi_rpow_of_lt (by linarith) hbx
      rw [← integrable_indicator_iff measurableSet_Ioi] at h1 ⊢
      have hcomp := h1.comp_add_left b
      refine hcomp.congr (ae_of_all _ fun y => ?_)
      by_cases hy : x < y
      · have hby : b + x < b + y := by linarith
        simp [Set.mem_Ioi, hy, hby]
      · have hby : ¬ b + x < b + y := by linarith
        simp [Set.mem_Ioi, hy, hby]
    exact hshift.const_mul (a * b ^ a)
  rw [← hreal]
  symm
  refine ofReal_integral_eq_lintegral_ofReal hint_on ?_
  refine ae_restrict_of_forall_mem measurableSet_Ici fun y hy => ?_
  have hby : 0 < b + y := by linarith [show x ≤ y from hy]
  positivity

lemma isProbabilityMeasure_lomaxMeasure {a b : ℝ} (ha : 0 < a) (hb : 0 < b) :
    IsProbabilityMeasure (lomaxMeasure a b) := by
  refine ⟨?_⟩
  have hcompl : lomaxMeasure a b (Set.Ici 0)ᶜ = 0 := by
    rw [lomaxMeasure, withDensity_apply _ measurableSet_Ici.compl]
    refine setLIntegral_eq_zero measurableSet_Ici.compl fun y hy => ?_
    have hlt : ¬ 0 ≤ y := hy
    simp [lomaxPDFReal, hlt]
  rw [← measure_add_measure_compl measurableSet_Ici, hcompl, add_zero,
      lomaxMeasure_Ici ha hb le_rfl, add_zero, div_self hb.ne', Real.one_rpow, ENNReal.ofReal_one]

/-- **Bayesian Dismal Corollary:** Mixing an exponential loss model over *any* Gamma prior
`Gamma(a, b)` produces a Lomax power-law tail for which `E[exp(γ L)] = +∞` for all `γ > 0`. -/
theorem weitzman_bayesian_dismal {a b γ : ℝ} (ha : 0 < a) (hb : 0 < b) (hγ : 0 < γ) :
    IsProbabilityMeasure (lomaxMeasure a b) ∧
    (∫⁻ L, ENNReal.ofReal (Real.exp (γ * L)) ∂(lomaxMeasure a b) = ⊤) ∧
    ¬ Integrable (fun L => Real.exp (γ * L)) (lomaxMeasure a b) := by
  refine ⟨isProbabilityMeasure_lomaxMeasure ha hb, ?_⟩
  refine weitzman_dismal_power_tail (lomaxMeasure a b) hγ
    (Real.rpow_pos_of_pos (div_pos hb (by norm_num : (0 : ℝ) < 2)) a) ha
    (le_max_right b 1) fun x hx => ?_
  have hbx : b ≤ x := le_trans (le_max_left b 1) hx
  have hx1 : 1 ≤ x := le_trans (le_max_right b 1) hx
  have hxpos : 0 < x := by linarith
  rw [lomaxMeasure_Ici ha hb hxpos.le]
  refine ENNReal.ofReal_le_ofReal ?_
  have hle : b / (2 * x) ≤ b / (b + x) := by
    refine div_le_div_of_nonneg_left hb.le (by linarith) (by linarith)
  have hpow : (b / (2 * x)) ^ a ≤ (b / (b + x)) ^ a :=
    Real.rpow_le_rpow (by positivity) hle ha.le
  have heq : (b / 2) ^ a * x ^ (-a) = (b / (2 * x)) ^ a := by
    rw [Real.rpow_neg hxpos.le, ← div_eq_mul_inv,
        ← Real.div_rpow (by positivity) hxpos.le, div_div]
  linarith

/-! ## 5. Capped Consumption-Floor / VSL Cutoff Sensitivity -/

/-- Under a power-law tail, capping marginal utility at consumption floor `ε > 0`
yields a lower bound `c · ε^(-η) · (-ln ε)^(-r)` on expected capped utility. -/
theorem weitzman_capped_floor_lower_bound (μ : Measure ℝ) [IsProbabilityMeasure μ]
    {c r x₀ η ε : ℝ} (hc : 0 < c) (_hr : 0 < r) (hx₀ : 1 ≤ x₀) (hη : 0 < η)
    (hε0 : 0 < ε) (hε_small : ε ≤ Real.exp (-x₀))
    (htail : ∀ x, x₀ ≤ x → ENNReal.ofReal (c * x ^ (-r)) ≤ μ (Set.Ici x)) :
    c * ε ^ (-η) * (-Real.log ε) ^ (-r) ≤
      ∫ L, min (Real.exp (η * L)) (ε ^ (-η)) ∂μ := by
  set x := -Real.log ε
  have hx_ge : x₀ ≤ x := by
    have hlog : Real.log ε ≤ -x₀ := by
      calc Real.log ε ≤ Real.log (Real.exp (-x₀)) := Real.log_le_log hε0 hε_small
        _ = -x₀ := Real.log_exp _
    linarith
  have hcap_eq : ε ^ (-η) = Real.exp (η * x) := by
    rw [Real.rpow_def_of_pos hε0]
    congr 1; ring
  have hInt_cap : Integrable (fun L => min (Real.exp (η * L)) (ε ^ (-η))) μ := by
    refine (integrable_const (ε ^ (-η))).mono' (by fun_prop) (ae_of_all _ fun L => ?_)
    have hnn : 0 ≤ min (Real.exp (η * L)) (ε ^ (-η)) :=
      le_min (Real.exp_pos _).le (Real.rpow_pos_of_pos hε0 (-η)).le
    rw [Real.norm_eq_abs, abs_of_nonneg hnn]
    exact min_le_right _ _
  have hInd_le : (Set.Ici x).indicator (fun _ => ε ^ (-η)) ≤
      fun L => min (Real.exp (η * L)) (ε ^ (-η)) := by
    intro L
    by_cases hL : x ≤ L
    · rw [Set.indicator_of_mem (Set.mem_Ici.mpr hL)]
      refine le_min ?_ le_rfl
      rw [hcap_eq]
      exact Real.exp_le_exp.mpr (by nlinarith)
    · rw [Set.indicator_of_notMem (by simpa [Set.mem_Ici] using hL)]
      exact le_min (Real.exp_pos _).le (Real.rpow_pos_of_pos hε0 (-η)).le
  have hmono : μ.real (Set.Ici x) * ε ^ (-η) ≤
      ∫ L, min (Real.exp (η * L)) (ε ^ (-η)) ∂μ := by
    have h := integral_mono ((integrable_const (ε ^ (-η))).indicator measurableSet_Ici)
      hInt_cap hInd_le
    rwa [integral_indicator_const _ measurableSet_Ici, smul_eq_mul] at h
  have hprob_lb : c * x ^ (-r) ≤ μ.real (Set.Ici x) := by
    have h := htail x hx_ge
    have hto := ENNReal.toReal_mono (measure_ne_top μ _) h
    have hxpos : 0 < x := by linarith
    rwa [ENNReal.toReal_ofReal (by positivity), ← measureReal_def] at hto
  have hmul : c * x ^ (-r) * ε ^ (-η) ≤ μ.real (Set.Ici x) * ε ^ (-η) :=
    mul_le_mul_of_nonneg_right hprob_lb (Real.rpow_pos_of_pos hε0 (-η)).le
  linarith

/-- The capped consumption-floor lower bound diverges to `+∞` as the floor `ε → 0⁺`,
showing that finite cutoffs still dominate policy valuations under power-law tails. -/
theorem weitzman_capped_floor_diverges {c r η : ℝ}
    (hc : 0 < c) (_hr : 0 < r) (hη : 0 < η) :
    Tendsto (fun ε : ℝ => c * ε ^ (-η) * (-Real.log ε) ^ (-r))
      (nhdsWithin 0 (Set.Ioi 0)) atTop := by
  let n : ℕ := Nat.ceil r + 1
  have hn_gt : r + 1 ≤ (n : ℝ) := by
    have h1 : r ≤ (Nat.ceil r : ℝ) := Nat.le_ceil r
    push_cast [n]; linarith
  let K : ℝ := c * (η ^ n / (n.factorial : ℝ))
  have hK : 0 < K := by positivity
  have hnegLog : Tendsto (fun ε : ℝ => -Real.log ε) (nhdsWithin 0 (Set.Ioi 0)) atTop :=
    tendsto_neg_atBot_atTop.comp Real.tendsto_log_nhdsGT_zero
  refine Filter.tendsto_atTop.mpr fun M => ?_
  have hev : ∀ᶠ ε in nhdsWithin 0 (Set.Ioi 0), max 1 (M / K) ≤ -Real.log ε :=
    hnegLog.eventually (Filter.eventually_ge_atTop (max 1 (M / K)))
  filter_upwards [hev, self_mem_nhdsWithin] with ε hlog hε0
  have hεpos : 0 < ε := hε0
  set u := -Real.log ε
  have hu1 : 1 ≤ u := le_trans (le_max_left _ _) hlog
  have hu0 : 0 < u := by linarith
  have hMu : M ≤ K * u := by
    have h1 : M / K ≤ u := le_trans (le_max_right _ _) hlog
    calc M = K * (M / K) := by field_simp [hK.ne']
      _ ≤ K * u := mul_le_mul_of_nonneg_left h1 hK.le
  have hcap : ε ^ (-η) = Real.exp (η * u) := by
    rw [Real.rpow_def_of_pos hεpos]; congr 1; ring
  have hexp : (η * u) ^ n / (n.factorial : ℝ) ≤ Real.exp (η * u) :=
    Real.pow_div_factorial_le_exp (η * u) (by positivity) n
  have hupow : u ≤ u ^ (n : ℝ) * u ^ (-r) := by
    rw [← Real.rpow_add hu0]
    calc u = u ^ (1 : ℝ) := (Real.rpow_one u).symm
      _ ≤ u ^ ((n : ℝ) + (-r)) := Real.rpow_le_rpow_of_exponent_le hu1 (by linarith)
  have hstep : K * u ≤ (η * u) ^ n / (n.factorial : ℝ) * (c * u ^ (-r)) := by
    have hun : u ^ n = u ^ (n : ℝ) := (Real.rpow_natCast u n).symm
    have hmul : K * u ≤ K * (u ^ (n : ℝ) * u ^ (-r)) :=
      mul_le_mul_of_nonneg_left hupow hK.le
    have hrew : K * (u ^ (n : ℝ) * u ^ (-r)) =
        (η * u) ^ n / (n.factorial : ℝ) * (c * u ^ (-r)) := by
      simp only [K, mul_pow, hun]; ring
    linarith
  have hmono : (η * u) ^ n / (n.factorial : ℝ) * (c * u ^ (-r)) ≤
      Real.exp (η * u) * (c * u ^ (-r)) :=
    mul_le_mul_of_nonneg_right hexp (by positivity)
  rw [hcap]
  linarith

end ExpectedHarm

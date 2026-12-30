import ExpectedHarm.Core
import Mathlib.MeasureTheory.Integral.Layercake
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

/-!
# Risk Curves, Bivariate Exceedance Surface, Tail Integral, Abel Summation, and Hazards

Formalizes Section 3.3 (Eqs. 4–8) and the Section 4.2 temporal preference reversal
theorem (Figure 2).
-/

open MeasureTheory BigOperators

namespace ExpectedHarm

/-! ## 1. Bivariate Exceedance Surface `R(s, t)` (Eq. 4) -/

section ExceedanceSurface

variable {Ω : Type*} [MeasurableSpace Ω]

/-- Non-negative cumulative (or peak-irreversible) harm process `H.M t ω = max_{u ≤ t} H(u)`. -/
structure HarmProcess (Ω : Type*) [MeasurableSpace Ω] where
  /-- Cumulative or peak-irreversible harm realized by time `t`. -/
  M : ℝ → Ω → ℝ
  /-- Non-negativity of realized harm. -/
  nonneg : ∀ t ω, 0 ≤ M t ω
  /-- Monotonicity in time (irreversible peak harm cannot decrease). -/
  mono_time : ∀ ⦃t₁ t₂ : ℝ⦄, t₁ ≤ t₂ → ∀ ω, M t₁ ω ≤ M t₂ ω
  /-- Measurability at every time slice `t`. -/
  measurable_at : ∀ t, Measurable (M t)

/-- Bivariate exceedance surface `R(s, t) = Pr(max_{u ≤ t} H(u) ≥ s)` (Eq. 4). -/
noncomputable def exceedanceSurface (μ : Measure Ω) (H : HarmProcess Ω) (s t : ℝ) : ℝ :=
  μ.real {ω | s ≤ H.M t ω}

/-- Fixed-horizon Kaplan–Garrick / F–N consequence-exceedance cross-section `s ↦ R(s, T)`. -/
noncomputable def kaplanGarrickCurve (μ : Measure Ω) (H : HarmProcess Ω) (T : ℝ) : ℝ → ℝ :=
  fun s => exceedanceSurface μ H s T

/-- Fixed-threshold Casper time-indexed risk curve cross-section `t ↦ R(s*, t)`. -/
noncomputable def casperRiskCurve (μ : Measure Ω) (H : HarmProcess Ω) (sStar : ℝ) : ℝ → ℝ :=
  fun t => exceedanceSurface μ H sStar t

theorem exceedanceSurface_antitone_severity (μ : Measure Ω) [IsProbabilityMeasure μ]
    (H : HarmProcess Ω) {s₁ s₂ : ℝ} (hs : s₁ ≤ s₂) (t : ℝ) :
    exceedanceSurface μ H s₂ t ≤ exceedanceSurface μ H s₁ t :=
  measureReal_mono fun _ hω => le_trans hs hω

theorem exceedanceSurface_monotone_time (μ : Measure Ω) [IsProbabilityMeasure μ]
    (H : HarmProcess Ω) (s : ℝ) {t₁ t₂ : ℝ} (ht : t₁ ≤ t₂) :
    exceedanceSurface μ H s t₁ ≤ exceedanceSurface μ H s t₂ :=
  measureReal_mono fun ω hω => le_trans hω (H.mono_time ht ω)

theorem exceedanceSurface_bounds (μ : Measure Ω) [IsProbabilityMeasure μ]
    (H : HarmProcess Ω) (s t : ℝ) :
    0 ≤ exceedanceSurface μ H s t ∧ exceedanceSurface μ H s t ≤ 1 :=
  ⟨measureReal_nonneg,
    le_trans (measureReal_mono (Set.subset_univ {ω | s ≤ H.M t ω})) (by simp)⟩

theorem exceedanceSurface_zero_severity (μ : Measure Ω) [IsProbabilityMeasure μ]
    (H : HarmProcess Ω) (t : ℝ) :
    exceedanceSurface μ H 0 t = 1 := by
  have huniv : {ω | (0 : ℝ) ≤ H.M t ω} = Set.univ := by
    ext ω; simp [H.nonneg t ω]
  simp [exceedanceSurface, huniv]

end ExceedanceSurface

/-! ## 2. Continuous Tail-Integral Identity & FOSD (Eq. 5) -/

section TailIntegral

variable {Ω : Type*} [MeasurableSpace Ω]

/-- Continuous tail-integral identity (Eq. 5): for any integrable non-negative
severity random variable `S`, `E[Harm] = ∫_{s > 0} R(s) ds`. -/
theorem tail_integral_identity (μ : Measure Ω) [IsProbabilityMeasure μ]
    (S : Ω → ℝ) (hInt : Integrable S μ) (hnn : 0 ≤ᵐ[μ] S) :
    expectedHarm μ S = ∫ s in Set.Ioi 0, pDoom μ S s := by
  exact hInt.integral_eq_integral_meas_le hnn

/-- Bounded tail-integral identity on `(0, M]`: `E[Harm] = ∫_{(0, M]} R(s) ds`. -/
theorem tail_integral_identity_bounded (μ : Measure Ω) [IsProbabilityMeasure μ]
    (S : Ω → ℝ) {M : ℝ} (hInt : Integrable S μ) (hnn : 0 ≤ᵐ[μ] S)
    (hbdd : S ≤ᵐ[μ] (fun _ => M)) :
    expectedHarm μ S = ∫ s in Set.Ioc 0 M, pDoom μ S s := by
  exact hInt.integral_eq_integral_Ioc_meas_le hnn hbdd

/-- First-order stochastic dominance: if `R₁(s) ≤ R₂(s)` for all `s > 0`, then
`E[Harm₁] ≤ E[Harm₂]`. -/
theorem expectedHarm_mono_of_fosd {Ω₁ Ω₂ : Type*} [MeasurableSpace Ω₁] [MeasurableSpace Ω₂]
    (μ₁ : Measure Ω₁) (μ₂ : Measure Ω₂)
    [IsProbabilityMeasure μ₁] [IsProbabilityMeasure μ₂]
    (S₁ : Ω₁ → ℝ) (S₂ : Ω₂ → ℝ)
    (hInt₁ : Integrable S₁ μ₁) (hInt₂ : Integrable S₂ μ₂)
    (hnn₁ : 0 ≤ᵐ[μ₁] S₁) (hnn₂ : 0 ≤ᵐ[μ₂] S₂)
    (hfosd : ∀ s > 0, pDoom μ₁ S₁ s ≤ pDoom μ₂ S₂ s) :
    expectedHarm μ₁ S₁ ≤ expectedHarm μ₂ S₂ := by
  rw [tail_integral_identity μ₁ S₁ hInt₁ hnn₁, tail_integral_identity μ₂ S₂ hInt₂ hnn₂]
  have hfin₁ : ∫⁻ s in Set.Ioi 0, μ₁ {ω | s ≤ S₁ ω} < ⊤ := by
    rw [← MeasureTheory.lintegral_eq_lintegral_meas_le μ₁ hnn₁ hInt₁.aemeasurable]
    exact hInt₁.lintegral_lt_top
  have hfin₂ : ∫⁻ s in Set.Ioi 0, μ₂ {ω | s ≤ S₂ ω} < ⊤ := by
    rw [← MeasureTheory.lintegral_eq_lintegral_meas_le μ₂ hnn₂ hInt₂.aemeasurable]
    exact hInt₂.lintegral_lt_top
  have hmeas₁ : Measurable (fun s : ℝ => pDoom μ₁ S₁ s) :=
    Measurable.ennreal_toReal (Antitone.measurable fun _ _ hst =>
      measure_mono fun _ hω => le_trans hst hω)
  have hmeas₂ : Measurable (fun s : ℝ => pDoom μ₂ S₂ s) :=
    Measurable.ennreal_toReal (Antitone.measurable fun _ _ hst =>
      measure_mono fun _ hω => le_trans hst hω)
  have hIntR₁ : IntegrableOn (fun s => pDoom μ₁ S₁ s) (Set.Ioi 0) volume := by
    refine ⟨hmeas₁.aestronglyMeasurable, ?_⟩
    rw [hasFiniteIntegral_iff_ofReal (Filter.Eventually.of_forall fun s => pDoom_nonneg μ₁ S₁ s)]
    refine lt_of_le_of_lt (lintegral_mono fun s => ?_) hfin₁
    exact ENNReal.ofReal_toReal_le
  have hIntR₂ : IntegrableOn (fun s => pDoom μ₂ S₂ s) (Set.Ioi 0) volume := by
    refine ⟨hmeas₂.aestronglyMeasurable, ?_⟩
    rw [hasFiniteIntegral_iff_ofReal (Filter.Eventually.of_forall fun s => pDoom_nonneg μ₂ S₂ s)]
    refine lt_of_le_of_lt (lintegral_mono fun s => ?_) hfin₂
    exact ENNReal.ofReal_toReal_le
  refine setIntegral_mono_on hIntR₁ hIntR₂ measurableSet_Ioi fun s hs => ?_
  exact hfosd s hs

end TailIntegral

/-! ## 3. Exact Discrete Abel Summation Identity (Eq. 6) -/

/-- Exact Abel summation (summation by parts) for discrete threshold exceedance
curves: given `S 0 = 0` and `R (K + 1) = 0`,
`∑_{k=1}^K (S_k - S_{k-1}) R_k = ∑_{k=1}^K S_k (R_k - R_{k+1})`. -/
theorem abel_summation_expectedHarm (K : ℕ)
    (S : Fin (K + 1) → ℝ) (hS0 : S 0 = 0)
    (R : Fin (K + 2) → ℝ) (hRlast : R (Fin.last (K + 1)) = 0) :
    ∑ k : Fin K, (S k.succ - S k.castSucc) * R k.succ.castSucc =
    ∑ k : Fin K, S k.succ * (R k.succ.castSucc - R k.succ.succ) := by
  have hlhs : ∑ k : Fin K, (S k.succ - S k.castSucc) * R k.succ.castSucc =
      (∑ k : Fin K, S k.succ * R k.succ.castSucc) -
      (∑ k : Fin K, S k.castSucc * R k.succ.castSucc) := by
    simp [sub_mul, Finset.sum_sub_distrib]
  have hrhs : ∑ k : Fin K, S k.succ * (R k.succ.castSucc - R k.succ.succ) =
      (∑ k : Fin K, S k.succ * R k.succ.castSucc) -
      (∑ k : Fin K, S k.succ * R k.succ.succ) := by
    simp [mul_sub, Finset.sum_sub_distrib]
  rw [hlhs, hrhs]
  suffices hshift : ∑ k : Fin K, S k.castSucc * R k.succ.castSucc =
      ∑ k : Fin K, S k.succ * R k.succ.succ by
    rw [hshift]
  have hL : ∑ k : Fin (K + 1), S k * R k.succ =
      ∑ k : Fin K, S k.castSucc * R k.succ.castSucc := by
    rw [Fin.sum_univ_castSucc]
    simp [Fin.succ_last, hRlast]
  have hR : ∑ k : Fin (K + 1), S k * R k.succ =
      ∑ k : Fin K, S k.succ * R k.succ.succ := by
    rw [Fin.sum_univ_succ]
    simp [hS0]
  rw [← hL, ← hR]

/-- Disjoint bin probabilities derived from an antitone exceedance vector are non-negative. -/
theorem discrete_bins_nonneg {K : ℕ} (R : Fin (K + 2) → ℝ)
    (hanti : Antitone R) (k : Fin K) :
    0 ≤ R k.succ.castSucc - R k.succ.succ := by
  refine sub_nonneg.mpr (hanti ?_)
  exact Fin.le_def.mpr (Nat.le_succ _)

/-- Disjoint bin probabilities `(1 - R₁) + ∑_{k=1}^K (R_k - R_{k+1}) = 1`
when `R_{K+1} = 0`. -/
theorem discrete_bins_sum_one (K : ℕ) (R : Fin (K + 2) → ℝ)
    (hRlast : R (Fin.last (K + 1)) = 0) :
    (1 - R ⟨1, by omega⟩) + ∑ k : Fin K, (R k.succ.castSucc - R k.succ.succ) = 1 := by
  let f : ℕ → ℝ := fun i => if h : i < K + 2 then R ⟨i, h⟩ else 0
  have htele : ∀ m : ℕ, ∑ i ∈ Finset.range m, (f (i + 1) - f (i + 2)) = f 1 - f (m + 1) := by
    intro m
    induction m with
    | zero => simp
    | succ m ihm =>
      rw [Finset.sum_range_succ, ihm]; ring
  have hconv : ∀ k : Fin K,
      R k.succ.castSucc - R k.succ.succ = f (k.val + 1) - f (k.val + 2) := by
    intro k
    have h1 : k.val + 1 < K + 2 := by omega
    have h2 : k.val + 2 < K + 2 := by omega
    simp only [f, h1, h2, ↓reduceDIte]
    rfl
  rw [Finset.sum_congr rfl fun k _ => hconv k,
      Fin.sum_univ_eq_sum_range (fun i => f (i + 1) - f (i + 2)),
      htele K]
  have hf1 : f 1 = R ⟨1, by omega⟩ := by simp [f]
  have hflast : f (K + 1) = R (Fin.last (K + 1)) := by
    simp [f, Fin.last]
  rw [hf1, hflast, hRlast]
  ring

/-! ## 4. Instantaneous Hazard Rate, Survival Function, & Background Risk (Eqs. 7–8) -/

/-- Cumulative hazard `H(t) = ∫_0^t h(u) du`. -/
noncomputable def cumHazard (h : ℝ → ℝ) (t : ℝ) : ℝ :=
  ∫ u in (0 : ℝ)..t, h u

/-- Exceedance probability generated by hazard rate `h`: `R(t) = 1 - exp(-∫_0^t h(u) du)`. -/
noncomputable def hazardExceedance (h : ℝ → ℝ) (t : ℝ) : ℝ :=
  1 - Real.exp (-cumHazard h t)

theorem hazardExceedance_zero (h : ℝ → ℝ) : hazardExceedance h 0 = 0 := by
  simp [hazardExceedance, cumHazard]

theorem hazardExceedance_bounds {h : ℝ → ℝ}
    (hnn : ∀ u, 0 ≤ h u) {t : ℝ} (ht : 0 ≤ t) :
    0 ≤ hazardExceedance h t ∧ hazardExceedance h t < 1 := by
  have hHnn : 0 ≤ cumHazard h t :=
    intervalIntegral.integral_nonneg ht fun u _ => hnn u
  constructor
  · unfold hazardExceedance
    have hexp_le : Real.exp (-cumHazard h t) ≤ 1 := by
      rw [Real.exp_le_one_iff]; linarith
    linarith
  · unfold hazardExceedance
    have hexp_pos : 0 < Real.exp (-cumHazard h t) := Real.exp_pos _
    linarith

theorem hazardExceedance_mono {h : ℝ → ℝ} (hcont : Continuous h)
    (hnn : ∀ u, 0 ≤ h u) {t₁ t₂ : ℝ} (ht : t₁ ≤ t₂) :
    hazardExceedance h t₁ ≤ hazardExceedance h t₂ := by
  have hadd : cumHazard h t₁ + ∫ u in t₁..t₂, h u = cumHazard h t₂ :=
    intervalIntegral.integral_add_adjacent_intervals
      (hcont.intervalIntegrable 0 t₁) (hcont.intervalIntegrable t₁ t₂)
  have hinc : 0 ≤ ∫ u in t₁..t₂, h u :=
    intervalIntegral.integral_nonneg ht fun u _ => hnn u
  have hHle : cumHazard h t₁ ≤ cumHazard h t₂ := by linarith
  unfold hazardExceedance
  have hexp : Real.exp (-cumHazard h t₂) ≤ Real.exp (-cumHazard h t₁) :=
    Real.exp_le_exp.mpr (by linarith)
  linarith

/-- Derivative of cumulative exceedance curve: `R'(t) = h(t) · exp(-H(t))`. -/
theorem hasDerivAt_hazardExceedance {h : ℝ → ℝ} (hcont : Continuous h) (t : ℝ) :
    HasDerivAt (hazardExceedance h) (h t * Real.exp (-cumHazard h t)) t := by
  have hH : HasDerivAt (cumHazard h) (h t) t :=
    intervalIntegral.integral_hasDerivAt_right
      (hcont.intervalIntegrable 0 t)
      (hcont.stronglyMeasurableAtFilter volume (nhds t))
      hcont.continuousAt
  have hneg : HasDerivAt (fun x => -cumHazard h x) (-h t) t := hH.neg
  have hexp : HasDerivAt (fun x => Real.exp (-cumHazard h x))
      (Real.exp (-cumHazard h t) * (-h t)) t :=
    Real.hasDerivAt_exp _ |>.comp t hneg
  have hsub : HasDerivAt (fun x => 1 - Real.exp (-cumHazard h x))
      (-(Real.exp (-cumHazard h t) * (-h t))) t := hexp.const_sub 1
  unfold hazardExceedance
  convert hsub using 1
  ring

/-- Exact hazard-rate identity (Eq. 7): `-d/dt ln(1 - R(t)) = h(t)`. -/
theorem hasDerivAt_neg_log_survival {h : ℝ → ℝ} (hcont : Continuous h) (t : ℝ) :
    HasDerivAt (fun x => -Real.log (1 - hazardExceedance h x)) (h t) t := by
  have heq : (fun x => -Real.log (1 - hazardExceedance h x)) = cumHazard h := by
    ext x
    simp [hazardExceedance, Real.log_exp]
  rw [heq]
  exact intervalIntegral.integral_hasDerivAt_right
    (hcont.intervalIntegrable 0 t)
    (hcont.stronglyMeasurableAtFilter volume (nhds t))
    hcont.continuousAt

/-- Pointwise hazard reduction weakly reduces cumulative exceedance risk. -/
theorem hazardExceedance_mono_of_hazard_le {h₁ h₂ : ℝ → ℝ}
    (hc₁ : Continuous h₁) (hc₂ : Continuous h₂) {t : ℝ} (ht : 0 ≤ t)
    (hle : ∀ u ∈ Set.Icc 0 t, h₁ u ≤ h₂ u) :
    hazardExceedance h₁ t ≤ hazardExceedance h₂ t := by
  have hHle : cumHazard h₁ t ≤ cumHazard h₂ t :=
    intervalIntegral.integral_mono_on ht
      (hc₁.intervalIntegrable 0 t) (hc₂.intervalIntegrable 0 t) hle
  unfold hazardExceedance
  have hexp : Real.exp (-cumHazard h₂ t) ≤ Real.exp (-cumHazard h₁ t) :=
    Real.exp_le_exp.mpr (by linarith)
  linarith

/-- Competing background risk identity: multiplicative survival equals additive
total hazard `h_AI + h_bg`. -/
theorem competing_background_survival {hAI hBg : ℝ → ℝ}
    (hcAI : Continuous hAI) (hcBg : Continuous hBg) (t : ℝ) :
    1 - (1 - hazardExceedance hAI t) * Real.exp (-cumHazard hBg t) =
      hazardExceedance (fun u => hAI u + hBg u) t := by
  have hadd : cumHazard (fun u => hAI u + hBg u) t = cumHazard hAI t + cumHazard hBg t := by
    unfold cumHazard
    exact intervalIntegral.integral_add
      (hcAI.intervalIntegrable 0 t) (hcBg.intervalIntegrable 0 t)
  simp only [hazardExceedance, hadd]
  rw [sub_sub_cancel, ← Real.exp_add]
  congr 2
  ring

/-- Time-weighted expected-harm onset integrand `e^{-rt} Q_bg(t) R'(t)` (Eq. 8). -/
noncomputable def timeWeightedOnset (r : ℝ) (hAI hBg : ℝ → ℝ) (t : ℝ) : ℝ :=
  Real.exp (-r * t) * Real.exp (-cumHazard hBg t) * (hAI t * Real.exp (-cumHazard hAI t))

/-- Higher competing background hazard weakly reduces the value of averting AI
risk onset at time `t` (Eq. 8; Section 2.2 point 3). -/
theorem timeWeightedOnset_anti_bg (r : ℝ) (hAI : ℝ → ℝ) {hBg₁ hBg₂ : ℝ → ℝ}
    (hc₁ : Continuous hBg₁) (hc₂ : Continuous hBg₂) {t : ℝ} (ht : 0 ≤ t)
    (hAInn : 0 ≤ hAI t) (hle : ∀ u ∈ Set.Icc 0 t, hBg₁ u ≤ hBg₂ u) :
    timeWeightedOnset r hAI hBg₂ t ≤ timeWeightedOnset r hAI hBg₁ t := by
  have hHle : cumHazard hBg₁ t ≤ cumHazard hBg₂ t :=
    intervalIntegral.integral_mono_on ht
      (hc₁.intervalIntegrable 0 t) (hc₂.intervalIntegrable 0 t) hle
  have hexp_le : Real.exp (-cumHazard hBg₂ t) ≤ Real.exp (-cumHazard hBg₁ t) :=
    Real.exp_le_exp.mpr (by linarith)
  unfold timeWeightedOnset
  have hpos_r : 0 ≤ Real.exp (-r * t) := (Real.exp_pos _).le
  have hpos_ai : 0 ≤ hAI t * Real.exp (-cumHazard hAI t) :=
    mul_nonneg hAInn (Real.exp_pos _).le
  exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hexp_le hpos_r) hpos_ai

/-! ## 5. Temporal Preference Reversal Theorem (Section 4.2, Figure 2) -/

/-- Two-epoch cumulative hazard profile `(H_near, H_far)`. -/
structure TwoEpochProfile where
  hNear : ℝ
  hFar : ℝ
  hNear_nonneg : 0 ≤ hNear
  hFar_nonneg : 0 ≤ hFar

namespace TwoEpochProfile

noncomputable def endpointRisk (P : TwoEpochProfile) : ℝ :=
  1 - Real.exp (-(P.hNear + P.hFar))

/-- Risk averted by Intervention I (cuts near-term hazard by fraction `α`). -/
noncomputable def riskAvertedNear (P : TwoEpochProfile) (α : ℝ) : ℝ :=
  P.endpointRisk - (1 - Real.exp (-((1 - α) * P.hNear + P.hFar)))

/-- Risk averted by Intervention II (cuts long-term hazard by fraction `β`). -/
noncomputable def riskAvertedFar (P : TwoEpochProfile) (β : ℝ) : ℝ :=
  P.endpointRisk - (1 - Real.exp (-(P.hNear + (1 - β) * P.hFar)))

/-- **Temporal Preference Reversal Theorem (Section 4.2 / Figure 2):**
Two profiles `(H₁, H₂)` and `(H₂, H₁)` share the *exact same* scalar `p(doom)`
at the horizon endpoint, yet if `β H₂ < α H₁` and `α H₂ < β H₁`, Intervention I
strictly dominates on Trajectory 1 while Intervention II strictly dominates on
Trajectory 2. -/
theorem temporal_preference_reversal {H₁ H₂ α β : ℝ}
    (hH₁ : 0 ≤ H₁) (hH₂ : 0 ≤ H₂)
    (hcond1 : β * H₂ < α * H₁) (hcond2 : α * H₂ < β * H₁) :
    let traj1 : TwoEpochProfile := ⟨H₁, H₂, hH₁, hH₂⟩
    let traj2 : TwoEpochProfile := ⟨H₂, H₁, hH₂, hH₁⟩
    traj1.endpointRisk = traj2.endpointRisk ∧
    traj1.riskAvertedFar β < traj1.riskAvertedNear α ∧
    traj2.riskAvertedNear α < traj2.riskAvertedFar β := by
  intro traj1 traj2
  refine ⟨?_, ?_, ?_⟩
  · simp [endpointRisk, traj1, traj2, add_comm]
  · simp only [riskAvertedNear, riskAvertedFar, traj1]
    have hlt : -((1 - α) * H₁ + H₂) > -(H₁ + (1 - β) * H₂) := by linarith
    have hexp := Real.exp_lt_exp.mpr hlt
    linarith
  · simp only [riskAvertedNear, riskAvertedFar, traj2]
    have hlt : -(H₂ + (1 - β) * H₁) > -((1 - α) * H₂ + H₁) := by linarith
    have hexp := Real.exp_lt_exp.mpr hlt
    linarith

/-- Concrete instantiation matching paper parameters `α = 0.30, β = 0.45`,
front/back-loaded hazards `H₁ = 0.09, H₂ = 0.015`. -/
theorem temporal_preference_reversal_example :
    let traj1 : TwoEpochProfile := ⟨9 / 100, 15 / 1000, by norm_num, by norm_num⟩
    let traj2 : TwoEpochProfile := ⟨15 / 1000, 9 / 100, by norm_num, by norm_num⟩
    traj1.endpointRisk = traj2.endpointRisk ∧
    traj1.riskAvertedFar (45 / 100) < traj1.riskAvertedNear (30 / 100) ∧
    traj2.riskAvertedNear (30 / 100) < traj2.riskAvertedFar (45 / 100) := by
  exact temporal_preference_reversal (by norm_num) (by norm_num) (by norm_num) (by norm_num)

end TwoEpochProfile

end ExpectedHarm

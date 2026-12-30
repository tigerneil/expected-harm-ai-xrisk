import ExpectedHarm.Core
import Mathlib.Topology.Order.Basic
import Mathlib.Analysis.Normed.Group.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Proposition 1: Equivalence Pathology of Threshold Metrics

Formalizes Proposition 1 and the 20× blind-spot corollary from Section 2.1,
plus a stylized identical-`p(doom)` Profile A vs. Profile B example mirroring
Section 4.1 / Figure 1.
-/

open MeasureTheory Filter Topology

namespace ExpectedHarm

section Proposition1

variable {Ω : Type*} [MeasurableSpace Ω]

/-- Lower bound of Proposition 1: `q · s* ≤ E_P[S]` for any distribution on `[0, 1]`
with `q = P(S ≥ s*)`. -/
theorem prop1_lower_bound (μ : Measure Ω) [IsProbabilityMeasure μ]
    (S : Ω → ℝ) (sStar : ℝ)
    (hInt : Integrable S μ)
    (hBounds : ∀ᵐ ω ∂μ, 0 ≤ S ω ∧ S ω ≤ 1)
    (hMeas : MeasurableSet {ω | sStar ≤ S ω}) :
    pDoom μ S sStar * sStar ≤ expectedHarm μ S := by
  let A : Set Ω := {ω | sStar ≤ S ω}
  have hpoint : (fun ω => A.indicator (fun _ => sStar) ω) ≤ᵐ[μ] S := by
    filter_upwards [hBounds] with ω ⟨h0, _⟩
    by_cases hω : ω ∈ A
    · simp only [Set.indicator_of_mem hω]; exact hω
    · simp only [Set.indicator_of_notMem hω]; exact h0
  have hindInt : Integrable (A.indicator (fun _ => sStar)) μ :=
    (integrable_const sStar).indicator hMeas
  have hle := integral_mono_ae hindInt hInt hpoint
  have hval : ∫ ω, A.indicator (fun _ => sStar) ω ∂μ = μ.real A * sStar := by
    rw [integral_indicator_const sStar hMeas, smul_eq_mul]
  rw [hval] at hle
  simpa [pDoom, expectedHarm, A] using hle

/-- Upper bound of Proposition 1: `E_P[S] ≤ (1 - q) · s* + q` for any distribution
on `[0, 1]` with `q = P(S ≥ s*)`. -/
theorem prop1_upper_bound (μ : Measure Ω) [IsProbabilityMeasure μ]
    (S : Ω → ℝ) (sStar : ℝ)
    (hInt : Integrable S μ)
    (hBounds : ∀ᵐ ω ∂μ, 0 ≤ S ω ∧ S ω ≤ 1)
    (hMeas : MeasurableSet {ω | sStar ≤ S ω}) :
    expectedHarm μ S ≤ (1 - pDoom μ S sStar) * sStar + pDoom μ S sStar := by
  let A : Set Ω := {ω | sStar ≤ S ω}
  let g : Ω → ℝ := fun ω => A.indicator (fun _ => (1 : ℝ)) ω + Aᶜ.indicator (fun _ => sStar) ω
  have hpoint : S ≤ᵐ[μ] g := by
    filter_upwards [hBounds] with ω ⟨_, h1⟩
    by_cases hω : ω ∈ A
    · have hnot : ω ∉ Aᶜ := not_not.mpr hω
      simp only [g, Set.indicator_of_mem hω, Set.indicator_of_notMem hnot, add_zero]
      exact h1
    · have hmem : ω ∈ Aᶜ := hω
      simp only [g, Set.indicator_of_notMem hω, Set.indicator_of_mem hmem, zero_add]
      exact le_of_not_ge hω
  have hgInt : Integrable g μ :=
    ((integrable_const (1 : ℝ)).indicator hMeas).add
      ((integrable_const sStar).indicator hMeas.compl)
  have hle := integral_mono_ae hInt hgInt hpoint
  have hgVal : ∫ ω, g ω ∂μ = μ.real A + (1 - μ.real A) * sStar := by
    change ∫ ω, (A.indicator (fun _ => (1 : ℝ)) ω + Aᶜ.indicator (fun _ => sStar) ω) ∂μ = _
    rw [integral_add ((integrable_const (1 : ℝ)).indicator hMeas)
          ((integrable_const sStar).indicator hMeas.compl),
        integral_indicator_const (1 : ℝ) hMeas,
        integral_indicator_const sStar hMeas.compl,
        smul_eq_mul, mul_one, smul_eq_mul,
        measureReal_compl hMeas, probReal_univ]
  rw [hgVal] at hle
  unfold pDoom expectedHarm
  linarith

/-- Strict upper bound of Proposition 1: whenever `q < 1`, the complement `{S < s*}`
has positive measure and `S < s*` strictly on it, yielding `E_P[S] < (1 - q) · s* + q`. -/
theorem prop1_strict_upper_bound (μ : Measure Ω) [IsProbabilityMeasure μ]
    (S : Ω → ℝ) (sStar : ℝ)
    (hInt : Integrable S μ)
    (hBounds : ∀ᵐ ω ∂μ, 0 ≤ S ω ∧ S ω ≤ 1)
    (hMeas : MeasurableSet {ω | sStar ≤ S ω})
    (hq_lt : pDoom μ S sStar < 1) :
    expectedHarm μ S < (1 - pDoom μ S sStar) * sStar + pDoom μ S sStar := by
  let A : Set Ω := {ω | sStar ≤ S ω}
  have hAc_meas : MeasurableSet Aᶜ := hMeas.compl
  have hAc_pos : 0 < μ.real Aᶜ := by
    rw [measureReal_compl hMeas, probReal_univ]
    exact sub_pos.mpr hq_lt
  have hAc_ne : μ Aᶜ ≠ 0 := by
    intro h0
    have : μ.real Aᶜ = 0 := by simp [measureReal_def, h0]
    linarith
  have hsplit : ∫ ω, S ω ∂μ = (∫ ω in A, S ω ∂μ) + ∫ ω in Aᶜ, S ω ∂μ :=
    (integral_add_compl hMeas hInt).symm
  have hA_le : ∫ ω in A, S ω ∂μ ≤ μ.real A := by
    have h1 := setIntegral_mono_ae_restrict (s := A) hInt.integrableOn
      ((integrable_const (1 : ℝ)).integrableOn)
      (ae_restrict_of_ae (hBounds.mono fun _ h => h.2))
    simpa [setIntegral_const, smul_eq_mul] using h1
  have hAc_lt : ∫ ω in Aᶜ, S ω ∂μ < μ.real Aᶜ * sStar := by
    have hdiff_int : IntegrableOn (fun ω => sStar - S ω) Aᶜ μ :=
      (integrable_const sStar).integrableOn.sub hInt.integrableOn
    have hdiff_nn : 0 ≤ᵐ[μ.restrict Aᶜ] (fun ω => sStar - S ω) := by
      filter_upwards [ae_restrict_mem hAc_meas] with ω hω
      exact sub_nonneg.mpr (le_of_not_ge hω)
    have hsup : Function.support (fun ω => sStar - S ω) ∩ Aᶜ = Aᶜ := by
      ext ω
      simp only [Set.mem_inter_iff, Function.mem_support, ne_eq, sub_eq_zero,
        Set.mem_compl_iff, Set.mem_ofPred_eq, A]
      constructor
      · exact fun h => h.2
      · intro h; exact ⟨fun heq => h (by linarith), h⟩
    have hpos : 0 < ∫ ω in Aᶜ, (sStar - S ω) ∂μ := by
      rw [setIntegral_pos_iff_support_of_nonneg_ae hdiff_nn hdiff_int, hsup]
      exact pos_iff_ne_zero.mpr hAc_ne
    rw [integral_sub (integrable_const sStar).integrableOn hInt.integrableOn,
        setIntegral_const, smul_eq_mul] at hpos
    linarith
  have hAc_real : μ.real Aᶜ = 1 - μ.real A := by
    rw [measureReal_compl hMeas, probReal_univ]
  unfold expectedHarm pDoom at *
  rw [hsplit]
  rw [hAc_real] at hAc_lt
  linarith

/-- Full two-sided equivalence-class bounds from Proposition 1 (Eq. 1 in Section 2.1). -/
theorem prop1_bounds (μ : Measure Ω) [IsProbabilityMeasure μ]
    (S : Ω → ℝ) (sStar : ℝ)
    (hInt : Integrable S μ)
    (hBounds : ∀ᵐ ω ∂μ, 0 ≤ S ω ∧ S ω ≤ 1)
    (hMeas : MeasurableSet {ω | sStar ≤ S ω}) :
    pDoom μ S sStar * sStar ≤ expectedHarm μ S ∧
    expectedHarm μ S ≤ (1 - pDoom μ S sStar) * sStar + pDoom μ S sStar :=
  ⟨prop1_lower_bound μ S sStar hInt hBounds hMeas,
   prop1_upper_bound μ S sStar hInt hBounds hMeas⟩

/-! ## Sharpness Witnesses (Discrete and Measure-Theoretic) -/

/-- Two-point discrete distribution placing mass `1 - q` at outcome 0 and mass `q` at outcome 1. -/
def twoPointDist (q : ℝ) (hq0 : 0 ≤ q) (hq1 : q ≤ 1) : DiscreteDist (Fin 2) where
  prob := ![1 - q, q]
  prob_nonneg i := by fin_cases i <;> simp <;> linarith
  prob_sum_one := by simp [Fin.sum_univ_two]

/-- Sharpness of lower bound: `(1 - q) δ_0 + q δ_{s*}` attains `p(doom) = q` and
`E[S] = q · s*` exactly. -/
theorem prop1_lower_attained {q sStar : ℝ} (hq0 : 0 ≤ q) (hq1 : q ≤ 1)
    (hs0 : 0 < sStar) :
    let P := twoPointDist q hq0 hq1
    let S : Fin 2 → ℝ := ![0, sStar]
    P.pDoom S sStar = q ∧ P.expectedHarm S = q * sStar := by
  intro P S
  constructor
  · rw [DiscreteDist.pDoom_eq_sum_ite, Fin.sum_univ_two]
    simp [P, S, twoPointDist, not_le.mpr hs0]
  · simp [DiscreteDist.expectedHarm, P, S, twoPointDist, Fin.sum_univ_two, mul_comm]

/-- Measure-theoretic Dirac mixture attaining the exact lower bound of Proposition 1 on `ℝ`. -/
theorem prop1_lower_attained_measure {q sStar : ℝ} (hq0 : 0 ≤ q) (hq1 : q ≤ 1)
    (hs0 : 0 < sStar) :
    let μ : Measure ℝ :=
      ENNReal.ofReal (1 - q) • Measure.dirac 0 + ENNReal.ofReal q • Measure.dirac sStar
    IsProbabilityMeasure μ ∧ pDoom μ id sStar = q ∧ expectedHarm μ id = q * sStar := by
  intro μ
  have h1q : 0 ≤ 1 - q := by linarith
  have hprob : IsProbabilityMeasure μ := by
    refine ⟨?_⟩
    simp [μ, ← ENNReal.ofReal_add h1q hq0]
  have hp : pDoom μ id sStar = q := by
    have hm : MeasurableSet (Set.Ici sStar) := measurableSet_Ici
    have hset : {ω : ℝ | sStar ≤ id ω} = Set.Ici sStar := rfl
    rw [pDoom, hset, measureReal_def]
    change ((ENNReal.ofReal (1 - q) • Measure.dirac (0 : ℝ) +
      ENNReal.ofReal q • Measure.dirac sStar) (Set.Ici sStar)).toReal = q
    rw [add_apply, smul_apply, smul_apply,
      Measure.dirac_apply' (0 : ℝ) hm, Measure.dirac_apply' sStar hm]
    simp [not_le.mpr hs0, ENNReal.toReal_ofReal hq0]
  have he : expectedHarm μ id = q * sStar := by
    have hi0 : Integrable id (ENNReal.ofReal (1 - q) • Measure.dirac (0 : ℝ)) :=
      (integrable_dirac (a := (0 : ℝ)) (by simp)).smul_measure ENNReal.ofReal_ne_top
    have hi1 : Integrable id (ENNReal.ofReal q • Measure.dirac sStar) :=
      (integrable_dirac (a := sStar) (by simp)).smul_measure ENNReal.ofReal_ne_top
    unfold expectedHarm
    change ∫ ω : ℝ, id ω ∂(ENNReal.ofReal (1 - q) • Measure.dirac (0 : ℝ) +
      ENNReal.ofReal q • Measure.dirac sStar) = q * sStar
    rw [integral_add_measure hi0 hi1, integral_smul_measure, integral_smul_measure]
    simp [integral_dirac, ENNReal.toReal_ofReal hq0]
  exact ⟨hprob, hp, he⟩

/-- Sharpness of upper bound: for every `0 < ε < s*`, `(1 - q) δ_{s* - ε} + q δ_1` has
exact `p(doom) = q` and expected harm `(1 - q)(s* - ε) + q`, approaching the upper
bound as `ε → 0⁺`. -/
theorem prop1_upper_witness {q sStar ε : ℝ} (hq0 : 0 ≤ q) (hq1 : q ≤ 1)
    (hs1 : sStar < 1) (hε0 : 0 < ε) :
    let P := twoPointDist q hq0 hq1
    let S : Fin 2 → ℝ := ![sStar - ε, 1]
    P.pDoom S sStar = q ∧ P.expectedHarm S = (1 - q) * (sStar - ε) + q := by
  intro P S
  have hlt : ¬ sStar ≤ sStar - ε := by linarith
  have hle1 : sStar ≤ 1 := hs1.le
  constructor
  · rw [DiscreteDist.pDoom_eq_sum_ite, Fin.sum_univ_two]
    simp [P, S, twoPointDist, hlt, hle1]
  · simp [DiscreteDist.expectedHarm, P, S, twoPointDist, Fin.sum_univ_two]
    ring

theorem prop1_upper_approached (q sStar : ℝ) :
    Tendsto (fun ε : ℝ => (1 - q) * (sStar - ε) + q)
      (nhdsWithin 0 (Set.Ioi 0))
      (nhds ((1 - q) * sStar + q)) := by
  have hsub : Tendsto (fun ε : ℝ => sStar - ε) (nhds 0) (nhds (sStar - 0)) :=
    tendsto_const_nhds.sub tendsto_id
  have hmul : Tendsto (fun ε : ℝ => (1 - q) * (sStar - ε) + q)
      (nhds 0) (nhds ((1 - q) * (sStar - 0) + q)) :=
    (hsub.const_mul (1 - q)).add tendsto_const_nhds
  rw [sub_zero] at hmul
  exact hmul.mono_left nhdsWithin_le_nhds

/-! ## Paper Corollaries: 20× Blind Spot & Stylized Profile A vs. B -/

/-- At survey median `q = 0.05` and threshold `s* = 0.90`, Proposition 1 yields
`E[S] ∈ [0.045, 0.905]`, an exact ratio `181/9 > 20` (Section 2.1). -/
theorem prop1_twentyfold_blindspot :
    let q : ℝ := 5 / 100
    let sStar : ℝ := 90 / 100
    let lo := q * sStar
    let hi := (1 - q) * sStar + q
    lo = 45 / 1000 ∧ hi = 905 / 1000 ∧ hi / lo = 181 / 9 ∧ 20 < hi / lo := by
  norm_num

/-- Discrete stylized illustration analogous to Figure 1: Profile A (87% benign,
8% moderate, 5% doom) and Profile B (42% benign, 38% decimation, 15% lock-in,
5% doom) have identical `p(doom) = 0.05` at `s* = 0.90`, yet `E[B] / E[A] > 3`. -/
theorem discrete_gradation_blindness :
    let S : Fin 4 → ℝ := ![2 / 100, 35 / 100, 72 / 100, 968 / 1000]
    let pA : DiscreteDist (Fin 4) := {
      prob := ![87 / 100, 8 / 100, 0, 5 / 100]
      prob_nonneg := fun i => by fin_cases i <;> norm_num
      prob_sum_one := by simp [Fin.sum_univ_four]; norm_num }
    let pB : DiscreteDist (Fin 4) := {
      prob := ![42 / 100, 38 / 100, 15 / 100, 5 / 100]
      prob_nonneg := fun i => by fin_cases i <;> norm_num
      prob_sum_one := by simp [Fin.sum_univ_four]; norm_num }
    pA.pDoom S (90 / 100) = 5 / 100 ∧
    pB.pDoom S (90 / 100) = 5 / 100 ∧
    3 * pA.expectedHarm S < pB.expectedHarm S := by
  intro S pA pB
  refine ⟨?_, ?_, ?_⟩
  · rw [DiscreteDist.pDoom_eq_sum_ite, Fin.sum_univ_four]
    simp only [pA, S, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
    norm_num
  · rw [DiscreteDist.pDoom_eq_sum_ite, Fin.sum_univ_four]
    simp only [pB, S, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
    norm_num
  · simp only [DiscreteDist.expectedHarm, Fin.sum_univ_four, pA, pB, S,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
    norm_num

end Proposition1

end ExpectedHarm

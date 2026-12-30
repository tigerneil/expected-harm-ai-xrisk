import ExpectedHarm.Core
import Mathlib.Topology.Order.Basic
import Mathlib.Topology.Algebra.Ring.Real
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-!
# Proposition 2: Generalization and Limiting Behavior

Formalizes Proposition 2 from Section 3.2:
1. Exact recovery of `p(doom)` under the step-function axiology `S(s) = 1_{s ≥ s*}`.
2. Longtermist tail dominance as `ρ = (P_int · S_int) / (P_ext · S_ext) → 0`
   (including the quantitative `10^6` / `10^-2` bound from the paper).
3. Intermediate-harm dominance whenever `P_int · S_int ≥ P_ext · S_ext`.
-/

open MeasureTheory Filter Topology

namespace ExpectedHarm

/-! ## 1. Step-Function Recovery of `p(doom)` -/

/-- Step-function axiology implicitly embedded in scalar `p(doom)`. -/
noncomputable def stepAxiology (sStar x : ℝ) : ℝ :=
  if sStar ≤ x then 1 else 0

section Recovery

variable {Ω : Type*} [MeasurableSpace Ω]

/-- Measure-theoretic recovery: `E[1_{X ≥ s*}] = p(doom)`. -/
theorem prop2_recovers_pdoom (μ : Measure Ω) [IsProbabilityMeasure μ]
    (X : Ω → ℝ) (sStar : ℝ) (hMeas : MeasurableSet {ω | sStar ≤ X ω}) :
    expectedHarm μ (fun ω => stepAxiology sStar (X ω)) = pDoom μ X sStar := by
  let A : Set Ω := {ω | sStar ≤ X ω}
  have heq : (fun ω => stepAxiology sStar (X ω)) = A.indicator (fun _ => (1 : ℝ)) := by
    ext ω; simp [stepAxiology, A, Set.indicator]
  unfold expectedHarm pDoom
  rw [heq, integral_indicator_const (1 : ℝ) hMeas, smul_eq_mul, mul_one]

/-- Discrete recovery: `∑_i 1_{X_i ≥ s*} P_i = p(doom)`. -/
theorem prop2_discrete_recovers_pdoom {ι : Type*} [Fintype ι]
    (P : DiscreteDist ι) (X : ι → ℝ) (sStar : ℝ) :
    P.expectedHarm (fun i => stepAxiology sStar (X i)) = P.pDoom X sStar := by
  rw [DiscreteDist.pDoom_eq_sum_ite]
  simp only [DiscreteDist.expectedHarm, stepAxiology]
  refine Finset.sum_congr rfl fun i _ => ?_
  split_ifs <;> ring

/-- Step-function blindness: modifying severity strictly below `s*` leaves `p(doom)`
unchanged while strictly changing expected harm. -/
theorem step_axiology_blind_below_threshold :
    let P : DiscreteDist (Fin 2) := {
      prob := ![95 / 100, 5 / 100]
      prob_nonneg := fun i => by fin_cases i <;> norm_num
      prob_sum_one := by simp [Fin.sum_univ_two]; norm_num }
    let S₁ : Fin 2 → ℝ := ![0, 1]
    let S₂ : Fin 2 → ℝ := ![1 / 2, 1]
    P.pDoom S₁ (9 / 10) = P.pDoom S₂ (9 / 10) ∧
    P.expectedHarm S₁ < P.expectedHarm S₂ := by
  intro P S₁ S₂
  constructor
  · rw [DiscreteDist.pDoom_eq_sum_ite, DiscreteDist.pDoom_eq_sum_ite,
      Fin.sum_univ_two, Fin.sum_univ_two]
    simp only [P, S₁, S₂, Matrix.cons_val_zero, Matrix.cons_val_one]
    norm_num
  · simp only [DiscreteDist.expectedHarm, Fin.sum_univ_two, P, S₁, S₂,
      Matrix.cons_val_zero, Matrix.cons_val_one]
    norm_num

end Recovery

/-! ## 2. Three-Regime Partition, Longtermist Limit, & Intermediate Dominance -/

/-- Three-regime outcome partition `{I₀, I_int, I_ext}` with `S ≈ 0` on `I₀`. -/
structure ThreeRegimeModel where
  p0 : ℝ
  pInt : ℝ
  pExt : ℝ
  sInt : ℝ
  sExt : ℝ
  hp0 : 0 ≤ p0
  hpInt : 0 ≤ pInt
  hpExt : 0 ≤ pExt
  hsum : p0 + pInt + pExt = 1
  hsInt : 0 ≤ sInt
  hsExt : 0 < sExt

namespace ThreeRegimeModel

/-- Total expected harm `E = P_int · S_int + P_ext · S_ext` (with `S₀ = 0`). -/
def totalExpectedHarm (M : ThreeRegimeModel) : ℝ :=
  M.pInt * M.sInt + M.pExt * M.sExt

/-- Ratio of intermediate to existential expected harm: `ρ = (P_int · S_int) / (P_ext · S_ext)`. -/
noncomputable def rho (M : ThreeRegimeModel) : ℝ :=
  (M.pInt * M.sInt) / (M.pExt * M.sExt)

/-- Exact factorization: `E[Harm] = P_ext · S_ext · (1 + ρ)` whenever `P_ext > 0`. -/
theorem prop2_factorization (M : ThreeRegimeModel) (hpExt : 0 < M.pExt) :
    M.totalExpectedHarm = M.pExt * M.sExt * (1 + M.rho) := by
  have hden : M.pExt * M.sExt ≠ 0 := (mul_pos hpExt M.hsExt).ne'
  unfold totalExpectedHarm rho
  rw [mul_add, mul_one, mul_div_cancel₀ _ hden, add_comm]

/-- Normalized ratio `E[Harm] / (P_ext · S_ext) = 1 + ρ`. -/
theorem prop2_ratio_eq (M : ThreeRegimeModel) (hpExt : 0 < M.pExt) :
    M.totalExpectedHarm / (M.pExt * M.sExt) = 1 + M.rho := by
  have hden : M.pExt * M.sExt ≠ 0 := (mul_pos hpExt M.hsExt).ne'
  rw [M.prop2_factorization hpExt, mul_div_cancel_left₀ _ hden]

/-- Longtermist tail-dominance limit: for any sequence of models with `P_ext > 0`
and `ρ_n → 0`, `E_n / (P_ext,n · S_ext,n) → 1`. -/
theorem prop2_longtermist_limit (M : ℕ → ThreeRegimeModel)
    (hpExt : ∀ n, 0 < (M n).pExt)
    (hρ : Tendsto (fun n => (M n).rho) atTop (nhds 0)) :
    Tendsto (fun n => (M n).totalExpectedHarm / ((M n).pExt * (M n).sExt))
      atTop (nhds 1) := by
  have heq : (fun n => (M n).totalExpectedHarm / ((M n).pExt * (M n).sExt)) =
      fun n => 1 + (M n).rho :=
    funext fun n => (M n).prop2_ratio_eq (hpExt n)
  rw [heq]
  simpa using tendsto_const_nhds.add hρ

/-- Quantitative longtermist tail dominance (Proposition 2, Part 2):
if `S_ext / S_int ≥ 10^6` and `P_ext / P_int ≥ 10^-2`, then `ρ ≤ 10^-4` and
existential loss contributes at least `10000 / 10001` (`> 99.99%`) of `E[Harm]`. -/
theorem prop2_longtermist_quantitative (M : ThreeRegimeModel)
    (hpInt : 0 < M.pInt) (hpExt : 0 < M.pExt) (hsInt : 0 < M.sInt)
    (hSratio : (10 : ℝ) ^ (6 : ℕ) ≤ M.sExt / M.sInt)
    (hPratio : (10 : ℝ) ^ (-2 : ℤ) ≤ M.pExt / M.pInt) :
    M.rho ≤ (10 : ℝ) ^ (-4 : ℤ) ∧
    (10000 : ℝ) / 10001 ≤ (M.pExt * M.sExt) / M.totalExpectedHarm := by
  have hprod : (10 : ℝ) ^ (4 : ℕ) ≤ (M.pExt * M.sExt) / (M.pInt * M.sInt) := by
    have h1 : (10 : ℝ) ^ (-2 : ℤ) * (10 : ℝ) ^ (6 : ℕ) ≤
        (M.pExt / M.pInt) * (M.sExt / M.sInt) :=
      mul_le_mul hPratio hSratio (by norm_num) (div_pos hpExt hpInt).le
    have hlhs : (10 : ℝ) ^ (-2 : ℤ) * (10 : ℝ) ^ (6 : ℕ) = (10 : ℝ) ^ (4 : ℕ) := by norm_num
    have hrhs : (M.pExt / M.pInt) * (M.sExt / M.sInt) =
        (M.pExt * M.sExt) / (M.pInt * M.sInt) := by ring
    linarith
  have hρ : M.rho ≤ (10 : ℝ) ^ (-4 : ℤ) := by
    unfold rho
    have hpos_num : 0 < M.pInt * M.sInt := mul_pos hpInt hsInt
    have hpos_den : 0 < M.pExt * M.sExt := mul_pos hpExt M.hsExt
    have hmul : (10 : ℝ) ^ (4 : ℕ) * (M.pInt * M.sInt) ≤ M.pExt * M.sExt :=
      (le_div_iff₀ hpos_num).mp hprod
    rw [div_le_iff₀ hpos_den]
    linarith [show (10 : ℝ) ^ (-4 : ℤ) * (M.pExt * M.sExt) ≥ M.pInt * M.sInt by
      have : (10 : ℝ) ^ (-4 : ℤ) = 1 / (10 : ℝ) ^ (4 : ℕ) := by norm_num
      rw [this]; field_simp; linarith]
  refine ⟨hρ, ?_⟩
  have htot_pos : 0 < M.totalExpectedHarm :=
    add_pos (mul_pos hpInt hsInt) (mul_pos hpExt M.hsExt)
  rw [div_le_div_iff₀ (by norm_num : (0 : ℝ) < 10001) htot_pos]
  rw [M.prop2_factorization hpExt]
  have hpos_ext : 0 < M.pExt * M.sExt := mul_pos hpExt M.hsExt
  have h10 : (10 : ℝ) ^ (-4 : ℤ) = 1 / 10000 := by norm_num
  rw [h10] at hρ
  nlinarith

/-- Intermediate-harm dominance (Proposition 2, Part 3): whenever
`P_int · S_int ≥ P_ext · S_ext` (equivalently `ρ ≥ 1`), intermediate harms account
for at least half of total expected harm. -/
theorem prop2_intermediate_dominance (M : ThreeRegimeModel)
    (hdom : M.pExt * M.sExt ≤ M.pInt * M.sInt) :
    M.totalExpectedHarm / 2 ≤ M.pInt * M.sInt := by
  unfold totalExpectedHarm
  linarith

theorem prop2_intermediate_dominance_of_rho (M : ThreeRegimeModel) (hpExt : 0 < M.pExt)
    (hρ : 1 ≤ M.rho) :
    M.totalExpectedHarm / 2 ≤ M.pInt * M.sInt := by
  have hden : 0 < M.pExt * M.sExt := mul_pos hpExt M.hsExt
  have hdom : M.pExt * M.sExt ≤ M.pInt * M.sInt := by
    unfold rho at hρ
    rwa [le_div_iff₀ hden, one_mul] at hρ
  exact M.prop2_intermediate_dominance hdom

end ThreeRegimeModel

end ExpectedHarm

import ExpectedHarm.Core
import ExpectedHarm.RiskCurves
import Mathlib.Analysis.Calculus.LocalExtr.Basic
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-!
# Decision-Theoretic Resource Allocation & Multi-Risk Extensions

Formalizes Section 3.3 extensions (pathway additivity, competing-risks hazard
summation, Kaplan–Garrick level-2 epistemic mixture), Section 3.4 (Eq. 9,
equimarginal allocation rule, Martin–Pindyck multi-catastrophe non-separability),
and Section 5.2 (cross-axiological Pareto dominance).
-/

open MeasureTheory BigOperators

namespace ExpectedHarm

/-! ## 1. Causal Pathway Additivity & Competing-Risks Survival (Section 3.3) -/

/-- Linearity across mutually exclusive/additive causal pathways:
`E[∑_m S_m] = ∑_m E[S_m]`. -/
theorem expectedHarm_pathway_additivity {Ω : Type*} [MeasurableSpace Ω]
    (μ : Measure Ω) {M : ℕ} (S : Fin M → Ω → ℝ)
    (hInt : ∀ m, Integrable (S m) μ) :
    expectedHarm μ (fun ω => ∑ m : Fin M, S m ω) = ∑ m : Fin M, expectedHarm μ (S m) := by
  unfold expectedHarm
  suffices ∀ s : Finset (Fin M),
      Integrable (fun ω => ∑ m ∈ s, S m ω) μ ∧
      ∫ ω, (∑ m ∈ s, S m ω) ∂μ = ∑ m ∈ s, ∫ ω, S m ω ∂μ from (this Finset.univ).2
  intro s
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | insert a s ha ih =>
    have hsum_eq : (fun ω => ∑ m ∈ insert a s, S m ω) =
        fun ω => S a ω + ∑ m ∈ s, S m ω := by
      ext ω; exact Finset.sum_insert ha
    rw [hsum_eq, Finset.sum_insert ha]
    exact ⟨(hInt a).add ih.1, by rw [integral_add (hInt a) ih.1, ih.2]⟩

/-- Independent competing-risks multi-pathway survival equals the exponential
of the negative sum of cumulative hazards. -/
theorem competing_risks_prod_exp {M : ℕ} (H : Fin M → ℝ) :
    ∏ m : Fin M, Real.exp (-H m) = Real.exp (-∑ m : Fin M, H m) := by
  rw [← Real.exp_sum, Finset.sum_neg_distrib]

/-! ## 2. Second-Order Epistemic Uncertainty / Level-2 Mixture (Section 3.3) -/

/-- Kaplan–Garrick level-2 Bayesian predictive mixture over a finite structural
model family `Θ` with epistemic prior `π`. -/
def predictiveMixture {Θ ι : Type*} [Fintype Θ] [Fintype ι]
    (π : DiscreteDist Θ) (P : Θ → DiscreteDist ι) : DiscreteDist ι where
  prob i := ∑ θ : Θ, π.prob θ * (P θ).prob i
  prob_nonneg i :=
    Finset.sum_nonneg fun θ _ => mul_nonneg (π.prob_nonneg θ) ((P θ).prob_nonneg i)
  prob_sum_one := by
    rw [Finset.sum_comm]
    simp_rw [← Finset.mul_sum, (P _).prob_sum_one, mul_one]
    exact π.prob_sum_one

/-- Law of iterated expectations for the level-2 epistemic mixture:
`E_{mixture}[S] = ∑_θ π(θ) · E_{P_θ}[S]`. -/
theorem epistemic_mixture_expectedHarm {Θ ι : Type*} [Fintype Θ] [Fintype ι]
    (π : DiscreteDist Θ) (P : Θ → DiscreteDist ι) (S : ι → ℝ) :
    (predictiveMixture π P).expectedHarm S =
      ∑ θ : Θ, π.prob θ * (P θ).expectedHarm S := by
  unfold DiscreteDist.expectedHarm predictiveMixture
  simp_rw [Finset.mul_sum]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun θ _ => ?_
  refine Finset.sum_congr rfl fun i _ => ?_
  ring

/-- Epistemic credible-band enclosure: if every structural model `θ` yields
expected harm in `[L, U]`, the predictive mixture lies in `[L, U]`. -/
theorem epistemic_mixture_bounds {Θ ι : Type*} [Fintype Θ] [Fintype ι]
    (π : DiscreteDist Θ) (P : Θ → DiscreteDist ι) (S : ι → ℝ) {L U : ℝ}
    (hL : ∀ θ, L ≤ (P θ).expectedHarm S) (hU : ∀ θ, (P θ).expectedHarm S ≤ U) :
    L ≤ (predictiveMixture π P).expectedHarm S ∧
    (predictiveMixture π P).expectedHarm S ≤ U := by
  rw [epistemic_mixture_expectedHarm]
  constructor
  · calc L = ∑ θ : Θ, π.prob θ * L := by rw [← Finset.sum_mul, π.prob_sum_one, one_mul]
      _ ≤ ∑ θ : Θ, π.prob θ * (P θ).expectedHarm S :=
        Finset.sum_le_sum fun θ _ => mul_le_mul_of_nonneg_left (hL θ) (π.prob_nonneg θ)
  · calc ∑ θ : Θ, π.prob θ * (P θ).expectedHarm S
        ≤ ∑ θ : Θ, π.prob θ * U :=
          Finset.sum_le_sum fun θ _ => mul_le_mul_of_nonneg_left (hU θ) (π.prob_nonneg θ)
      _ = U := by rw [← Finset.sum_mul, π.prob_sum_one, one_mul]

/-! ## 3. Net Expected Welfare & Equimarginal Optimality (Eq. 9) -/

/-- Net expected welfare relative to status quo `a₀`:
`ΔW(a) = (E₀ - E) - C - ΔB` (Eq. 9). -/
def netWelfare (E₀ E C ΔB : ℝ) : ℝ := (E₀ - E) - C - ΔB

/-- Constant shifts in the reference baseline cancel out of net expected welfare. -/
theorem netWelfare_baseline_invariant (E₀ E Δ C ΔB : ℝ) :
    netWelfare (E₀ + Δ) (E + Δ) C ΔB = netWelfare E₀ E C ΔB := by
  unfold netWelfare; ring

/-- Unconstrained interior first-order condition along coordinate `j`:
at a local maximizer of `W(x) = (E₀ - E(x)) - x - B(x)`, marginal harm averted
equals marginal direct plus foregone-benefit cost: `-E'(x*) = 1 + B'(x*)`. -/
theorem equimarginal_unconstrained {E B : ℝ → ℝ} {E₀ xStar E' B' : ℝ}
    (hmax : IsLocalMax (fun x => netWelfare E₀ (E x) x (B x)) xStar)
    (hE : HasDerivAt E E' xStar) (hB : HasDerivAt B B' xStar) :
    -E' = 1 + B' := by
  have hW : HasDerivAt (fun x => netWelfare E₀ (E x) x (B x)) ((-E') - 1 - B') xStar := by
    unfold netWelfare
    have h1 : HasDerivAt (fun x => E₀ - E x) (-E') xStar := hE.const_sub E₀
    exact (h1.sub (hasDerivAt_id xStar)).sub hB
  have h0 : (-E') - 1 - B' = 0 := hmax.hasDerivAt_eq_zero hW
  linarith

/-- Budget-constrained equimarginal allocation rule (Section 3.4):
if `(x_i*, x_j*)` maximizes `W = (E₀ - E_i(x_i) - E_j(x_j)) - (x_i + x_j) - (B_i(x_i) + B_j(x_j))`
along the constant-budget line `x_i + x_j = const`, then marginal net harm averted
equalizes across funded measures: `-E_i' - B_i' = -E_j' - B_j'`. -/
theorem equimarginal_budget_constrained {E₁ E₂ B₁ B₂ : ℝ → ℝ}
    {E₀ Budget x₁ x₂ E₁' E₂' B₁' B₂' : ℝ}
    (hmax : IsLocalMax
      (fun t => netWelfare E₀ (E₁ (x₁ + t) + E₂ (x₂ - t)) Budget (B₁ (x₁ + t) + B₂ (x₂ - t))) 0)
    (hE₁ : HasDerivAt E₁ E₁' x₁) (hE₂ : HasDerivAt E₂ E₂' x₂)
    (hB₁ : HasDerivAt B₁ B₁' x₁) (hB₂ : HasDerivAt B₂ B₂' x₂) :
    -E₁' - B₁' = -E₂' - B₂' := by
  have hd_add : HasDerivAt (fun t : ℝ => x₁ + t) 1 0 := by
    simpa using (hasDerivAt_id (0 : ℝ)).const_add x₁
  have hd_sub : HasDerivAt (fun t : ℝ => x₂ - t) (-1) 0 := by
    simpa using (hasDerivAt_id (0 : ℝ)).const_sub x₂
  have hE1t : HasDerivAt (fun t => E₁ (x₁ + t)) E₁' 0 := by
    have hc := HasDerivAt.comp (h₂ := E₁) (h := fun t : ℝ => x₁ + t) 0 (by rwa [add_zero]) hd_add
    simpa only [Function.comp_def, mul_one] using hc
  have hE2t : HasDerivAt (fun t => E₂ (x₂ - t)) (-E₂') 0 := by
    have hc := HasDerivAt.comp (h₂ := E₂) (h := fun t : ℝ => x₂ - t) 0 (by rwa [sub_zero]) hd_sub
    simpa only [Function.comp_def, mul_neg, mul_one] using hc
  have hB1t : HasDerivAt (fun t => B₁ (x₁ + t)) B₁' 0 := by
    have hc := HasDerivAt.comp (h₂ := B₁) (h := fun t : ℝ => x₁ + t) 0 (by rwa [add_zero]) hd_add
    simpa only [Function.comp_def, mul_one] using hc
  have hB2t : HasDerivAt (fun t => B₂ (x₂ - t)) (-B₂') 0 := by
    have hc := HasDerivAt.comp (h₂ := B₂) (h := fun t : ℝ => x₂ - t) 0 (by rwa [sub_zero]) hd_sub
    simpa only [Function.comp_def, mul_neg, mul_one] using hc
  have hW : HasDerivAt
      (fun t => netWelfare E₀ (E₁ (x₁ + t) + E₂ (x₂ - t)) Budget (B₁ (x₁ + t) + B₂ (x₂ - t)))
      (-(E₁' + (-E₂')) - 0 - (B₁' + (-B₂'))) 0 := by
    unfold netWelfare
    have h1 := (hE1t.add hE2t).const_sub E₀
    have h2 := h1.sub (hasDerivAt_const (0 : ℝ) Budget)
    exact h2.sub (hB1t.add hB2t)
  have h0 := hmax.hasDerivAt_eq_zero hW
  linarith

/-- Benefit-adjusted equimarginal ratio rule (unnumbered display after Eq. 9):
when reallocating along the constant benefit-adjusted cost frontier
`C_eff(x₁, x₂) = (x₁ + B₁(x₁)) + (x₂ + B₂(x₂)) = const` via step sizes scaled by
`(1 + B₂')` and `-(1 + B₁')`, at an interior optimum the marginal expected harm
averted per benefit-adjusted dollar equalizes:
`(-E₁') / (1 + B₁') = (-E₂') / (1 + B₂')`. -/
theorem equimarginal_ratio_rule {E₁ E₂ : ℝ → ℝ}
    {E₀ x₁ x₂ E₁' E₂' B₁' B₂' : ℝ}
    (h1 : 0 < 1 + B₁') (h2 : 0 < 1 + B₂')
    (hmax : IsLocalMax
      (fun t => E₀ - (E₁ (x₁ + t / (1 + B₁')) + E₂ (x₂ - t / (1 + B₂')))) 0)
    (hE₁ : HasDerivAt E₁ E₁' x₁) (hE₂ : HasDerivAt E₂ E₂' x₂) :
    (-E₁') / (1 + B₁') = (-E₂') / (1 + B₂') := by
  have hd₁ : HasDerivAt (fun t : ℝ => x₁ + t / (1 + B₁')) (1 / (1 + B₁')) 0 := by
    simpa using ((hasDerivAt_id (0 : ℝ)).div_const (1 + B₁')).const_add x₁
  have hd₂ : HasDerivAt (fun t : ℝ => x₂ - t / (1 + B₂')) (-(1 / (1 + B₂'))) 0 := by
    simpa using ((hasDerivAt_id (0 : ℝ)).div_const (1 + B₂')).const_sub x₂
  have hE1t : HasDerivAt (fun t => E₁ (x₁ + t / (1 + B₁'))) (E₁' * (1 / (1 + B₁'))) 0 := by
    have hc := HasDerivAt.comp (h₂ := E₁) (h := fun t : ℝ => x₁ + t / (1 + B₁'))
      0 (by rwa [zero_div, add_zero]) hd₁
    simpa only [Function.comp_def] using hc
  have hE2t : HasDerivAt (fun t => E₂ (x₂ - t / (1 + B₂'))) (E₂' * (-(1 / (1 + B₂')))) 0 := by
    have hc := HasDerivAt.comp (h₂ := E₂) (h := fun t : ℝ => x₂ - t / (1 + B₂'))
      0 (by rwa [zero_div, sub_zero]) hd₂
    simpa only [Function.comp_def] using hc
  have hW : HasDerivAt
      (fun t => E₀ - (E₁ (x₁ + t / (1 + B₁')) + E₂ (x₂ - t / (1 + B₂'))))
      (-(E₁' * (1 / (1 + B₁')) + E₂' * (-(1 / (1 + B₂'))))) 0 :=
    (hE1t.add hE2t).const_sub E₀
  have h0 := hmax.hasDerivAt_eq_zero hW
  have hne1 : 1 + B₁' ≠ 0 := h1.ne'
  have hne2 : 1 + B₂' ≠ 0 := h2.ne'
  field_simp [hne1, hne2] at h0 ⊢
  linarith

/-! ## 4. Cross-Axiological Pareto Dominance (Section 5.2) -/

/-- If policy `a` achieves weakly lower exceedance probability than policy `b` at
every harm tier `k` and weakly lower total cost `C + ΔB`, then policy `a` yields
weakly higher net expected welfare simultaneously under *every* monotonically
non-decreasing severity schedule `S` (`S 0 = 0`, `S` monotone). -/
theorem cross_axiological_dominance {K : ℕ}
    (E₀ : ℝ) (R_a R_b : Fin (K + 2) → ℝ) (C_a ΔB_a C_b ΔB_b : ℝ)
    (hR : ∀ k : Fin K, R_a k.succ.castSucc ≤ R_b k.succ.castSucc)
    (hC : C_a + ΔB_a ≤ C_b + ΔB_b)
    (S : Fin (K + 1) → ℝ) (hSmono : Monotone S) :
    let E_a := ∑ k : Fin K, (S k.succ - S k.castSucc) * R_a k.succ.castSucc
    let E_b := ∑ k : Fin K, (S k.succ - S k.castSucc) * R_b k.succ.castSucc
    netWelfare E₀ E_b C_b ΔB_b ≤ netWelfare E₀ E_a C_a ΔB_a := by
  intro E_a E_b
  have hEle : E_a ≤ E_b := by
    refine Finset.sum_le_sum fun k _ => ?_
    have hdS : 0 ≤ S k.succ - S k.castSucc :=
      sub_nonneg.mpr (hSmono (Fin.le_def.mpr (Nat.le_succ _)))
    exact mul_le_mul_of_nonneg_left (hR k) hdS
  unfold netWelfare
  linarith

/-! ## 5. Martin–Pindyck Multi-Catastrophe Non-Separability (Section 3.4) -/

/-- **Martin–Pindyck Non-Separability Theorem:** Under CRRA utility `u(c) = c^(1-η)/(1-η)`
with `η > 1` and two multiplicative-loss catastrophes leaving fractions `1 - L₁, 1 - L₂ ∈ (0, 1)`,
the utility gain from averting catastrophe 1 is *strictly larger* when catastrophe 2
is unaverted ("benefits add, costs multiply"). -/
theorem martin_pindyck_nonseparability {η L₁ L₂ : ℝ}
    (hη : 1 < η) (hL₁_pos : 0 < L₁) (hL₁_lt : L₁ < 1)
    (hL₂_pos : 0 < L₂) (hL₂_lt : L₂ < 1) :
    (crraUtility η 1 - crraUtility η (1 - L₁)) <
    (crraUtility η (1 - L₂) - crraUtility η ((1 - L₁) * (1 - L₂))) := by
  unfold crraUtility
  have hneg : 1 - η < 0 := by linarith
  have h1L₁_pos : 0 < 1 - L₁ := by linarith
  have h1L₂_pos : 0 < 1 - L₂ := by linarith
  have h1L₂_lt1 : 1 - L₂ < 1 := by linarith
  have hmul_pow : ((1 - L₁) * (1 - L₂)) ^ (1 - η) =
      (1 - L₁) ^ (1 - η) * (1 - L₂) ^ (1 - η) :=
    Real.mul_rpow h1L₁_pos.le h1L₂_pos.le
  have h1_pow : (1 : ℝ) ^ (1 - η) = 1 := Real.one_rpow _
  have hpow1_gt1 : 1 < (1 - L₁) ^ (1 - η) := by
    have := Real.rpow_lt_rpow_of_neg h1L₁_pos (by linarith : 1 - L₁ < 1) hneg
    simpa [h1_pow] using this
  have hpow2_gt1 : 1 < (1 - L₂) ^ (1 - η) := by
    have := Real.rpow_lt_rpow_of_neg h1L₂_pos h1L₂_lt1 hneg
    simpa [h1_pow] using this
  rw [hmul_pow, h1_pow]
  have hpos_prod : 0 < ((1 - L₁) ^ (1 - η) - 1) * ((1 - L₂) ^ (1 - η) - 1) :=
    mul_pos (sub_pos.mpr hpow1_gt1) (sub_pos.mpr hpow2_gt1)
  have hdiff : ((1 - L₂) ^ (1 - η) - (1 - L₁) ^ (1 - η) * (1 - L₂) ^ (1 - η)) / (1 - η) -
      (1 - (1 - L₁) ^ (1 - η)) / (1 - η) =
      (((1 - L₁) ^ (1 - η) - 1) * ((1 - L₂) ^ (1 - η) - 1)) / (η - 1) := by
    have hne1 : 1 - η ≠ 0 := hneg.ne
    have hne2 : η - 1 ≠ 0 := by linarith
    field_simp [hne1, hne2]
    ring
  have hpos_rhs : 0 < (((1 - L₁) ^ (1 - η) - 1) * ((1 - L₂) ^ (1 - η) - 1)) / (η - 1) :=
    div_pos hpos_prod (by linarith)
  rw [← sub_div, ← sub_div]
  linarith [hdiff, hpos_rhs]

end ExpectedHarm

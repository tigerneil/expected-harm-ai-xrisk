import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Computable Survey Protocol and Verified Appendix A Ledger

This lightweight module (intentionally free of measure-theoretic imports so it
links quickly into the `expected-harm-cli` binary) formalizes the discrete
4-tier × 3-horizon exceedance matrix from Table 4 and verifies every number,
Abel-summation identity, and policy ranking in Appendix A (Tables A1–A2).

All probabilities and severity values use exact rational arithmetic (`ℚ`).
-/

namespace ExpectedHarm.Protocol

/-- A 4-tier × 3-horizon cumulative exceedance matrix `R(s_k, t_m)`
corresponding to Table 4 (tiers 1..4 × horizons 2035, 2055, 2100). -/
structure SurveyMatrix4x3 where
  /-- Tier 1 (severe disruption, ≥1% pop. eq.) exceedance probabilities. -/
  t1_2035 : ℚ
  t1_2055 : ℚ
  t1_2100 : ℚ
  /-- Tier 2 (decimation, ≥10% pop. eq.) exceedance probabilities. -/
  t2_2035 : ℚ
  t2_2055 : ℚ
  t2_2100 : ℚ
  /-- Tier 3 (permanent lock-in / disempowerment) exceedance probabilities. -/
  t3_2035 : ℚ
  t3_2055 : ℚ
  t3_2100 : ℚ
  /-- Tier 4 (human extinction, ≥99% loss) exceedance probabilities. -/
  t4_2035 : ℚ
  t4_2055 : ℚ
  t4_2100 : ℚ
  deriving Repr

/-- Extract the 4-element cumulative exceedance vector at `T = 2100`. -/
def SurveyMatrix4x3.r2100 (M : SurveyMatrix4x3) : Fin 4 → ℚ
  | 0 => M.t1_2100
  | 1 => M.t2_2100
  | 2 => M.t3_2100
  | 3 => M.t4_2100

/-- Extract the scalar headline `p(doom) = R(s_4, 2100)` corner cell. -/
def SurveyMatrix4x3.pDoom2100 (M : SurveyMatrix4x3) : ℚ := M.t4_2100

/-- Check that every entry lies in `[0, 1]`. -/
def SurveyMatrix4x3.inUnitInterval (M : SurveyMatrix4x3) : Prop :=
  (0 ≤ M.t1_2035 ∧ M.t1_2035 ≤ 1) ∧ (0 ≤ M.t1_2055 ∧ M.t1_2055 ≤ 1) ∧ (0 ≤ M.t1_2100 ∧ M.t1_2100 ≤ 1) ∧
  (0 ≤ M.t2_2035 ∧ M.t2_2035 ≤ 1) ∧ (0 ≤ M.t2_2055 ∧ M.t2_2055 ≤ 1) ∧ (0 ≤ M.t2_2100 ∧ M.t2_2100 ≤ 1) ∧
  (0 ≤ M.t3_2035 ∧ M.t3_2035 ≤ 1) ∧ (0 ≤ M.t3_2055 ∧ M.t3_2055 ≤ 1) ∧ (0 ≤ M.t3_2100 ∧ M.t3_2100 ≤ 1) ∧
  (0 ≤ M.t4_2035 ∧ M.t4_2035 ≤ 1) ∧ (0 ≤ M.t4_2055 ∧ M.t4_2055 ≤ 1) ∧ (0 ≤ M.t4_2100 ∧ M.t4_2100 ≤ 1)

/-- Temporal monotonicity across horizons: `R(s_k, 2035) ≤ R(s_k, 2055) ≤ R(s_k, 2100)`. -/
def SurveyMatrix4x3.temporalMonotone (M : SurveyMatrix4x3) : Prop :=
  (M.t1_2035 ≤ M.t1_2055 ∧ M.t1_2055 ≤ M.t1_2100) ∧
  (M.t2_2035 ≤ M.t2_2055 ∧ M.t2_2055 ≤ M.t2_2100) ∧
  (M.t3_2035 ≤ M.t3_2055 ∧ M.t3_2055 ≤ M.t3_2100) ∧
  (M.t4_2035 ≤ M.t4_2055 ∧ M.t4_2055 ≤ M.t4_2100)

/-- Severity monotonicity across tiers: `R(s_1, t_m) ≥ R(s_2, t_m) ≥ R(s_3, t_m) ≥ R(s_4, t_m)`. -/
def SurveyMatrix4x3.severityMonotone (M : SurveyMatrix4x3) : Prop :=
  (M.t4_2035 ≤ M.t3_2035 ∧ M.t3_2035 ≤ M.t2_2035 ∧ M.t2_2035 ≤ M.t1_2035) ∧
  (M.t4_2055 ≤ M.t3_2055 ∧ M.t3_2055 ≤ M.t2_2055 ∧ M.t2_2055 ≤ M.t1_2055) ∧
  (M.t4_2100 ≤ M.t3_2100 ∧ M.t3_2100 ≤ M.t2_2100 ∧ M.t2_2100 ≤ M.t1_2100)

/-- Boolean validator for runtime CLI checks. -/
def SurveyMatrix4x3.isValid (M : SurveyMatrix4x3) : Bool :=
  let b := fun q : ℚ => decide (0 ≤ q ∧ q ≤ 1)
  let row := fun a c d : ℚ => b a && b c && b d && decide (a ≤ c ∧ c ≤ d)
  let col := fun a c d e : ℚ => decide (e ≤ d ∧ d ≤ c ∧ c ≤ a)
  row M.t1_2035 M.t1_2055 M.t1_2100 &&
  row M.t2_2035 M.t2_2055 M.t2_2100 &&
  row M.t3_2035 M.t3_2055 M.t3_2100 &&
  row M.t4_2035 M.t4_2055 M.t4_2100 &&
  col M.t1_2035 M.t2_2035 M.t3_2035 M.t4_2035 &&
  col M.t1_2055 M.t2_2055 M.t3_2055 M.t4_2055 &&
  col M.t1_2100 M.t2_2100 M.t3_2100 M.t4_2100

/-- Disjoint outcome-bin probabilities `(P_0, P_1, P_2, P_3, P_4)` at `T = 2100`. -/
structure DisjointBins where
  p0 : ℚ
  p1 : ℚ
  p2 : ℚ
  p3 : ℚ
  p4 : ℚ
  deriving Repr, DecidableEq

/-- Compute the disjoint 2100 bins from the cumulative exceedance matrix. -/
def disjointBins2100 (M : SurveyMatrix4x3) : DisjointBins :=
  { p0 := 1 - M.t1_2100
    p1 := M.t1_2100 - M.t2_2100
    p2 := M.t2_2100 - M.t3_2100
    p3 := M.t3_2100 - M.t4_2100
    p4 := M.t4_2100 }

/-- Incremental period probabilities `(Δ_25-35, Δ_35-55, Δ_55-00)` for a row. -/
def periodIncrements (r35 r55 r00 : ℚ) : ℚ × ℚ × ℚ :=
  (r35, r55 - r35, r00 - r55)

/-- A 4-tier severity schedule `(S_1, S_2, S_3, S_4)` with implicit `S_0 = 0`. -/
structure Axiology where
  name : String
  unit : String
  s1 : ℚ
  s2 : ℚ
  s3 : ℚ
  s4 : ℚ
  deriving Repr

/-- Monotonicity predicate `0 ≤ S_1 ≤ S_2 ≤ S_3 ≤ S_4`. -/
def Axiology.isMonotone (S : Axiology) : Prop :=
  0 ≤ S.s1 ∧ S.s1 ≤ S.s2 ∧ S.s2 ≤ S.s3 ∧ S.s3 ≤ S.s4

/-- Marginal severity increments `(ΔS_1, ΔS_2, ΔS_3, ΔS_4)`. -/
def Axiology.increments (S : Axiology) : ℚ × ℚ × ℚ × ℚ :=
  (S.s1, S.s2 - S.s1, S.s3 - S.s2, S.s4 - S.s3)

/-- Per-tier contributions `(P_1 S_1, P_2 S_2, P_3 S_3, P_4 S_4)`. -/
def tierContributions (M : SurveyMatrix4x3) (S : Axiology) : ℚ × ℚ × ℚ × ℚ :=
  let b := disjointBins2100 M
  (b.p1 * S.s1, b.p2 * S.s2, b.p3 * S.s3, b.p4 * S.s4)

/-- Expected harm at `T = 2100` via direct disjoint-bin summation `∑ P_k S_k`. -/
def expectedHarmDirect (M : SurveyMatrix4x3) (S : Axiology) : ℚ :=
  let b := disjointBins2100 M
  b.p1 * S.s1 + b.p2 * S.s2 + b.p3 * S.s3 + b.p4 * S.s4

/-- Expected harm at `T = 2100` via Abel summation `∑ ΔS_k R(s_k, 2100)`. -/
def expectedHarmAbel (M : SurveyMatrix4x3) (S : Axiology) : ℚ :=
  S.s1 * M.t1_2100 +
  (S.s2 - S.s1) * M.t2_2100 +
  (S.s3 - S.s2) * M.t3_2100 +
  (S.s4 - S.s3) * M.t4_2100

/-- General algebraic theorem: disjoint-bin probabilities always sum to 1. -/
theorem disjointBins_sum_one (M : SurveyMatrix4x3) :
    let b := disjointBins2100 M
    b.p0 + b.p1 + b.p2 + b.p3 + b.p4 = 1 := by
  simp only [disjointBins2100]
  ring

/-- General theorem: direct bin summation and Abel summation agree identically
for every 4×3 matrix and every severity vector over `ℚ`. -/
theorem expectedHarmDirect_eq_expectedHarmAbel (M : SurveyMatrix4x3) (S : Axiology) :
    expectedHarmDirect M S = expectedHarmAbel M S := by
  simp only [expectedHarmDirect, expectedHarmAbel, disjointBins2100]
  ring

/-- A policy shifting probability mass `(Δp1, Δp2, Δp3, Δp4)` out of tiers 1–4
into the benign bin `P_0`. -/
structure PolicyShift where
  name : String
  dp1 : ℚ
  dp2 : ℚ
  dp3 : ℚ
  dp4 : ℚ
  deriving Repr

/-- Expected harm averted `ΔE[Harm] = ∑ Δp_k · S_k` by a policy shifting mass to `P_0`. -/
def policyDeltaE (pol : PolicyShift) (S : Axiology) : ℚ :=
  pol.dp1 * S.s1 + pol.dp2 * S.s2 + pol.dp3 * S.s3 + pol.dp4 * S.s4

/-- Headline `p(doom)` step-function axiology `[0, 0, 0, 1]`. -/
def pDoomAxiology : Axiology :=
  { name := "Scalar p(doom)", unit := "prob.", s1 := 0, s2 := 0, s3 := 0, s4 := 1 }

/-! ## Appendix A Worked Example (Exact Match to Tables A1–A2 and Figure 3b) -/

/-- Illustrative elicited matrix from Table A1 of the paper. -/
def appendixAMatrix : SurveyMatrix4x3 :=
  { t1_2035 := 18 / 100, t1_2055 := 36 / 100, t1_2100 := 50 / 100
    t2_2035 :=  6 / 100, t2_2055 := 15 / 100, t2_2100 := 24 / 100
    t3_2035 :=  2 / 100, t3_2055 :=  7 / 100, t3_2100 := 14 / 100
    t4_2035 :=  5 / 1000, t4_2055 := 25 / 1000, t4_2100 := 50 / 1000 }

/-- Axiology 1: Near-Term Direct Welfare (living cohort, billion life-eq.). -/
def axiologyNearTerm : Axiology :=
  { name := "Near-Term Direct Welfare"
    unit := "B lives-eq."
    s1 := 20 / 100, s2 := 150 / 100, s3 := 200 / 100, s4 := 820 / 100 }

/-- Axiology 2: Bounded Intergenerational Welfare (fraction of potential `φ`). -/
def axiologyBounded : Axiology :=
  { name := "Bounded Intergen. Welfare"
    unit := "phi"
    s1 := 2 / 100, s2 := 15 / 100, s3 := 55 / 100, s4 := 1 }

/-- Axiology 3: Totalist Longtermist (`10^16` life-eq. benchmark). -/
def axiologyTotalist : Axiology :=
  { name := "Totalist Longtermist"
    unit := "lives-eq."
    s1 := 200000000
    s2 := 1500000000
    s3 := 3000000000000000
    s4 := 10000000000000000 }

/-- Policy α (Bio/Cyber Resilience): reduces Tier 2 decimation by 5.0 pp. -/
def policyAlpha : PolicyShift :=
  { name := "Policy alpha (Bio/Cyber Resilience)", dp1 := 0, dp2 := 5 / 100, dp3 := 0, dp4 := 0 }

/-- Policy β (Extreme Loss-of-Control Safeguards): reduces Tier 4 extinction by 1.0 pp. -/
def policyBeta : PolicyShift :=
  { name := "Policy beta (Extreme Loss-of-Control)", dp1 := 0, dp2 := 0, dp3 := 0, dp4 := 1 / 100 }

/-- Policy γ (Democratic Anti-Lock-in Checks): reduces Tier 3 lock-in by 2.0 pp. -/
def policyGamma : PolicyShift :=
  { name := "Policy gamma (Anti-Lock-in Checks)", dp1 := 0, dp2 := 0, dp3 := 2 / 100, dp4 := 0 }

theorem appendixA_valid :
    appendixAMatrix.inUnitInterval ∧
    appendixAMatrix.temporalMonotone ∧
    appendixAMatrix.severityMonotone := by
  simp only [appendixAMatrix, SurveyMatrix4x3.inUnitInterval,
    SurveyMatrix4x3.temporalMonotone, SurveyMatrix4x3.severityMonotone]
  norm_num

theorem appendixA_axiologies_monotone :
    axiologyNearTerm.isMonotone ∧
    axiologyBounded.isMonotone ∧
    axiologyTotalist.isMonotone := by
  simp only [axiologyNearTerm, axiologyBounded, axiologyTotalist, Axiology.isMonotone]
  norm_num

theorem appendixA_pdoom : appendixAMatrix.pDoom2100 = 1 / 20 := by
  simp only [appendixAMatrix, SurveyMatrix4x3.pDoom2100]
  norm_num

theorem appendixA_bins :
    disjointBins2100 appendixAMatrix =
      { p0 := 1 / 2, p1 := 26 / 100, p2 := 1 / 10, p3 := 9 / 100, p4 := 5 / 100 } := by
  simp only [disjointBins2100, appendixAMatrix]
  norm_num

theorem appendixA_axiology1_total :
    expectedHarmDirect appendixAMatrix axiologyNearTerm = 792 / 1000 ∧
    expectedHarmAbel appendixAMatrix axiologyNearTerm = 792 / 1000 := by
  simp only [expectedHarmDirect, expectedHarmAbel, disjointBins2100,
    appendixAMatrix, axiologyNearTerm]
  norm_num

theorem appendixA_axiology2_total :
    expectedHarmDirect appendixAMatrix axiologyBounded = 1197 / 10000 ∧
    expectedHarmAbel appendixAMatrix axiologyBounded = 1197 / 10000 := by
  simp only [expectedHarmDirect, expectedHarmAbel, disjointBins2100,
    appendixAMatrix, axiologyBounded]
  norm_num

theorem appendixA_axiology3_total :
    expectedHarmDirect appendixAMatrix axiologyTotalist = 770000202000000 ∧
    expectedHarmAbel appendixAMatrix axiologyTotalist = 770000202000000 := by
  simp only [expectedHarmDirect, expectedHarmAbel, disjointBins2100,
    appendixAMatrix, axiologyTotalist]
  norm_num

theorem appendixA_policy_ranking_1 :
    policyDeltaE policyBeta axiologyNearTerm > policyDeltaE policyAlpha axiologyNearTerm ∧
    policyDeltaE policyAlpha axiologyNearTerm > policyDeltaE policyGamma axiologyNearTerm ∧
    policyDeltaE policyBeta axiologyNearTerm = 82 / 1000 ∧
    policyDeltaE policyAlpha axiologyNearTerm = 75 / 1000 ∧
    policyDeltaE policyGamma axiologyNearTerm = 40 / 1000 := by
  simp only [policyDeltaE, policyAlpha, policyBeta, policyGamma, axiologyNearTerm]
  norm_num

theorem appendixA_policy_ranking_2 :
    policyDeltaE policyGamma axiologyBounded > policyDeltaE policyBeta axiologyBounded ∧
    policyDeltaE policyBeta axiologyBounded > policyDeltaE policyAlpha axiologyBounded ∧
    policyDeltaE policyGamma axiologyBounded = 11 / 1000 ∧
    policyDeltaE policyBeta axiologyBounded = 10 / 1000 ∧
    policyDeltaE policyAlpha axiologyBounded = 75 / 10000 := by
  simp only [policyDeltaE, policyAlpha, policyBeta, policyGamma, axiologyBounded]
  norm_num

theorem appendixA_policy_ranking_3 :
    policyDeltaE policyBeta axiologyTotalist > policyDeltaE policyGamma axiologyTotalist ∧
    policyDeltaE policyGamma axiologyTotalist > policyDeltaE policyAlpha axiologyTotalist ∧
    policyDeltaE policyBeta axiologyTotalist = 100000000000000 ∧
    policyDeltaE policyGamma axiologyTotalist = 60000000000000 ∧
    policyDeltaE policyAlpha axiologyTotalist = 75000000 := by
  simp only [policyDeltaE, policyAlpha, policyBeta, policyGamma, axiologyTotalist]
  norm_num

/-- Under scalar `p(doom)`, Policies α and γ are completely invisible. -/
theorem appendixA_pdoom_blind_to_alpha_gamma :
    policyDeltaE policyAlpha pDoomAxiology = 0 ∧
    policyDeltaE policyGamma pDoomAxiology = 0 ∧
    policyDeltaE policyBeta pDoomAxiology = 1 / 100 := by
  simp only [policyDeltaE, policyAlpha, policyBeta, policyGamma, pDoomAxiology]
  norm_num

/-! ## Validation Diagnostics, Non-Negativity, and Computable Discrete `CVaR_α` -/

/-- Boolean monotonicity check `0 ≤ S₁ ≤ S₂ ≤ S₃ ≤ S₄` for runtime CLI validation. -/
def Axiology.isMonotoneBool (S : Axiology) : Bool :=
  decide (0 ≤ S.s1 ∧ S.s1 ≤ S.s2 ∧ S.s2 ≤ S.s3 ∧ S.s3 ≤ S.s4)

/-- Human-readable validation diagnostics for a 4×3 exceedance matrix.
Returns an empty list iff every entry lies in `[0, 1]`, rows are non-decreasing
in horizon, and columns are non-increasing in severity tier. -/
def SurveyMatrix4x3.validationErrors (M : SurveyMatrix4x3) : List String :=
  let checkUnit (lbl : String) (q : ℚ) : List String :=
    if decide (0 ≤ q ∧ q ≤ 1) then []
    else [s!"{lbl} = {q} is outside [0, 1]"]
  let checkRow (lbl : String) (a b c : ℚ) : List String :=
    (if decide (a ≤ b) then [] else [s!"{lbl}: 2035 ({a}) > 2055 ({b})"]) ++
    (if decide (b ≤ c) then [] else [s!"{lbl}: 2055 ({b}) > 2100 ({c})"])
  let checkCol (lbl : String) (t1 t2 t3 t4 : ℚ) : List String :=
    (if decide (t2 ≤ t1) then [] else [s!"{lbl}: Tier 2 ({t2}) > Tier 1 ({t1})"]) ++
    (if decide (t3 ≤ t2) then [] else [s!"{lbl}: Tier 3 ({t3}) > Tier 2 ({t2})"]) ++
    (if decide (t4 ≤ t3) then [] else [s!"{lbl}: Tier 4 ({t4}) > Tier 3 ({t3})"])
  checkUnit "R(s1, 2035)" M.t1_2035 ++ checkUnit "R(s1, 2055)" M.t1_2055 ++ checkUnit "R(s1, 2100)" M.t1_2100 ++
  checkUnit "R(s2, 2035)" M.t2_2035 ++ checkUnit "R(s2, 2055)" M.t2_2055 ++ checkUnit "R(s2, 2100)" M.t2_2100 ++
  checkUnit "R(s3, 2035)" M.t3_2035 ++ checkUnit "R(s3, 2055)" M.t3_2055 ++ checkUnit "R(s3, 2100)" M.t3_2100 ++
  checkUnit "R(s4, 2035)" M.t4_2035 ++ checkUnit "R(s4, 2055)" M.t4_2055 ++ checkUnit "R(s4, 2100)" M.t4_2100 ++
  checkRow "Tier 1" M.t1_2035 M.t1_2055 M.t1_2100 ++
  checkRow "Tier 2" M.t2_2035 M.t2_2055 M.t2_2100 ++
  checkRow "Tier 3" M.t3_2035 M.t3_2055 M.t3_2100 ++
  checkRow "Tier 4" M.t4_2035 M.t4_2055 M.t4_2100 ++
  checkCol "2035" M.t1_2035 M.t2_2035 M.t3_2035 M.t4_2035 ++
  checkCol "2055" M.t1_2055 M.t2_2055 M.t3_2055 M.t4_2055 ++
  checkCol "2100" M.t1_2100 M.t2_2100 M.t3_2100 M.t4_2100

/-- Every disjoint 2100 bin probability is non-negative for a valid matrix. -/
theorem disjointBins_nonneg (M : SurveyMatrix4x3)
    (hu : M.inUnitInterval) (hs : M.severityMonotone) :
    let b := disjointBins2100 M
    0 ≤ b.p0 ∧ 0 ≤ b.p1 ∧ 0 ≤ b.p2 ∧ 0 ≤ b.p3 ∧ 0 ≤ b.p4 := by
  simp only [disjointBins2100, SurveyMatrix4x3.inUnitInterval,
    SurveyMatrix4x3.severityMonotone] at *
  refine ⟨by linarith, by linarith, by linarith, by linarith, by linarith⟩

/-- Expected harm at `T = 2100` is non-negative for any valid matrix and monotone axiology. -/
theorem expectedHarmDirect_nonneg (M : SurveyMatrix4x3) (S : Axiology)
    (hu : M.inUnitInterval) (hs : M.severityMonotone) (hS : S.isMonotone) :
    0 ≤ expectedHarmDirect M S := by
  have ⟨_, hp1, hp2, hp3, hp4⟩ := disjointBins_nonneg M hu hs
  simp only [Axiology.isMonotone] at hS
  simp only [expectedHarmDirect]
  have hs1 : 0 ≤ S.s1 := hS.1
  have hs2 : 0 ≤ S.s2 := le_trans hs1 hS.2.1
  have hs3 : 0 ≤ S.s3 := le_trans hs2 hS.2.2.1
  have hs4 : 0 ≤ S.s4 := le_trans hs3 hS.2.2.2
  have h1 : 0 ≤ (disjointBins2100 M).p1 * S.s1 := mul_nonneg hp1 hs1
  have h2 : 0 ≤ (disjointBins2100 M).p2 * S.s2 := mul_nonneg hp2 hs2
  have h3 : 0 ≤ (disjointBins2100 M).p3 * S.s3 := mul_nonneg hp3 hs3
  have h4 : 0 ≤ (disjointBins2100 M).p4 * S.s4 := mul_nonneg hp4 hs4
  linarith

/-- Exact-rational Rockafellar–Uryasev objective for the 2100 discrete bin distribution:
`F_α(z) = z + (1 - α)⁻¹ · E[(S - z)⁺]`. -/
def ruObjectiveQ (M : SurveyMatrix4x3) (S : Axiology) (α z : ℚ) : ℚ :=
  let b := disjointBins2100 M
  let excess :=
    b.p0 * max (0 - z) 0 +
    b.p1 * max (S.s1 - z) 0 +
    b.p2 * max (S.s2 - z) 0 +
    b.p3 * max (S.s3 - z) 0 +
    b.p4 * max (S.s4 - z) 0
  z + (1 - α)⁻¹ * excess

/-- Computable exact-rational discrete `CVaR_α` over the 5 support breakpoints
`{0, S₁, S₂, S₃, S₄}`. -/
def cvarDiscreteQ (M : SurveyMatrix4x3) (S : Axiology) (α : ℚ) : ℚ :=
  min (ruObjectiveQ M S α 0)
    (min (ruObjectiveQ M S α S.s1)
      (min (ruObjectiveQ M S α S.s2)
        (min (ruObjectiveQ M S α S.s3) (ruObjectiveQ M S α S.s4))))

/-- Conservatism of every Rockafellar–Uryasev objective value relative to `E[Harm]`. -/
theorem expectedHarmDirect_le_ruObjectiveQ (M : SurveyMatrix4x3) (S : Axiology)
    {α : ℚ} (z : ℚ)
    (hu : M.inUnitInterval) (hs : M.severityMonotone)
    (hα0 : 0 ≤ α) (hα1 : α < 1) :
    expectedHarmDirect M S ≤ ruObjectiveQ M S α z := by
  have ⟨hp0, hp1, hp2, hp3, hp4⟩ := disjointBins_nonneg M hu hs
  have hsum : (disjointBins2100 M).p0 + (disjointBins2100 M).p1 +
      (disjointBins2100 M).p2 + (disjointBins2100 M).p3 + (disjointBins2100 M).p4 = 1 :=
    disjointBins_sum_one M
  have h1α_pos : 0 < 1 - α := by linarith
  have hinv_ge_one : 1 ≤ (1 - α)⁻¹ := by
    rw [le_inv_comm₀ (by norm_num : (0 : ℚ) < 1) h1α_pos]
    linarith
  have hinv_nonneg : 0 ≤ (1 - α)⁻¹ := le_trans (by norm_num) hinv_ge_one
  set b := disjointBins2100 M
  set excess : ℚ :=
    b.p0 * max (0 - z) 0 +
    b.p1 * max (S.s1 - z) 0 +
    b.p2 * max (S.s2 - z) 0 +
    b.p3 * max (S.s3 - z) 0 +
    b.p4 * max (S.s4 - z) 0
  have hexcess_nonneg : 0 ≤ excess := by
    have h0 : 0 ≤ b.p0 * max (0 - z) 0 := mul_nonneg hp0 (le_max_right _ _)
    have h1 : 0 ≤ b.p1 * max (S.s1 - z) 0 := mul_nonneg hp1 (le_max_right _ _)
    have h2 : 0 ≤ b.p2 * max (S.s2 - z) 0 := mul_nonneg hp2 (le_max_right _ _)
    have h3 : 0 ≤ b.p3 * max (S.s3 - z) 0 := mul_nonneg hp3 (le_max_right _ _)
    have h4 : 0 ≤ b.p4 * max (S.s4 - z) 0 := mul_nonneg hp4 (le_max_right _ _)
    linarith
  have hE_sub_le : expectedHarmDirect M S - z ≤ excess := by
    have h0 : b.p0 * (0 - z) ≤ b.p0 * max (0 - z) 0 :=
      mul_le_mul_of_nonneg_left (le_max_left _ _) hp0
    have h1 : b.p1 * (S.s1 - z) ≤ b.p1 * max (S.s1 - z) 0 :=
      mul_le_mul_of_nonneg_left (le_max_left _ _) hp1
    have h2 : b.p2 * (S.s2 - z) ≤ b.p2 * max (S.s2 - z) 0 :=
      mul_le_mul_of_nonneg_left (le_max_left _ _) hp2
    have h3 : b.p3 * (S.s3 - z) ≤ b.p3 * max (S.s3 - z) 0 :=
      mul_le_mul_of_nonneg_left (le_max_left _ _) hp3
    have h4 : b.p4 * (S.s4 - z) ≤ b.p4 * max (S.s4 - z) 0 :=
      mul_le_mul_of_nonneg_left (le_max_left _ _) hp4
    have hlin : b.p0 * (0 - z) + b.p1 * (S.s1 - z) + b.p2 * (S.s2 - z) +
        b.p3 * (S.s3 - z) + b.p4 * (S.s4 - z) = expectedHarmDirect M S - z := by
      unfold expectedHarmDirect
      have hmulz : (b.p0 + b.p1 + b.p2 + b.p3 + b.p4) * z = z := by rw [hsum, one_mul]
      linarith
    linarith
  unfold ruObjectiveQ
  change expectedHarmDirect M S ≤ z + (1 - α)⁻¹ * excess
  rcases le_or_gt z (expectedHarmDirect M S) with hle | hgt
  · have hmul : 1 * excess ≤ (1 - α)⁻¹ * excess :=
      mul_le_mul_of_nonneg_right hinv_ge_one hexcess_nonneg
    linarith
  · have hmul : 0 ≤ (1 - α)⁻¹ * excess := mul_nonneg hinv_nonneg hexcess_nonneg
    linarith

/-- Discrete `CVaR_α` always dominates `E[Harm]` for `0 ≤ α < 1`. -/
theorem expectedHarmDirect_le_cvarDiscreteQ (M : SurveyMatrix4x3) (S : Axiology)
    {α : ℚ} (hu : M.inUnitInterval) (hs : M.severityMonotone)
    (hα0 : 0 ≤ α) (hα1 : α < 1) :
    expectedHarmDirect M S ≤ cvarDiscreteQ M S α := by
  unfold cvarDiscreteQ
  refine le_min ?_ (le_min ?_ (le_min ?_ (le_min ?_ ?_)))
  · exact expectedHarmDirect_le_ruObjectiveQ M S 0 hu hs hα0 hα1
  · exact expectedHarmDirect_le_ruObjectiveQ M S S.s1 hu hs hα0 hα1
  · exact expectedHarmDirect_le_ruObjectiveQ M S S.s2 hu hs hα0 hα1
  · exact expectedHarmDirect_le_ruObjectiveQ M S S.s3 hu hs hα0 hα1
  · exact expectedHarmDirect_le_ruObjectiveQ M S S.s4 hu hs hα0 hα1

/-- Verified Appendix A `CVaR_{0.90}` values across all three axiologies. -/
theorem appendixA_cvar90 :
    cvarDiscreteQ appendixAMatrix axiologyNearTerm (9 / 10) = 51 / 10 ∧
    cvarDiscreteQ appendixAMatrix axiologyBounded (9 / 10) = 31 / 40 ∧
    cvarDiscreteQ appendixAMatrix axiologyTotalist (9 / 10) = 6500000000000000 := by
  simp only [cvarDiscreteQ, ruObjectiveQ, disjointBins2100,
    appendixAMatrix, axiologyNearTerm, axiologyBounded, axiologyTotalist]
  norm_num

/-- Verified Appendix A `CVaR_{0.95}` values across all three axiologies. -/
theorem appendixA_cvar95 :
    cvarDiscreteQ appendixAMatrix axiologyNearTerm (19 / 20) = 41 / 5 ∧
    cvarDiscreteQ appendixAMatrix axiologyBounded (19 / 20) = 1 ∧
    cvarDiscreteQ appendixAMatrix axiologyTotalist (19 / 20) = 10000000000000000 := by
  simp only [cvarDiscreteQ, ruObjectiveQ, disjointBins2100,
    appendixAMatrix, axiologyNearTerm, axiologyBounded, axiologyTotalist]
  norm_num

end ExpectedHarm.Protocol

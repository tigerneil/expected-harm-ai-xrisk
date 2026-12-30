# ExpectedHarm — Lean 4 + Mathlib Formalization

Formal verification of the mathematical framework in *"From Probability to Expectation: Replacing p(Doom) with Expected Harm in AI Existential Risk Assessment"* using **Lean 4 (`v4.37.1`)** and **Mathlib (`v4.37.1`)**.

All theorems are proved with **zero `sorry`**, **zero `admit`**, and **zero custom axioms** (only standard Lean axioms `propext`, `Classical.choice`, `Quot.sound`, or empty axiom sets for exact rational `Protocol` facts).

## Structure

| File | Paper Section / Content | Key Definitions & Theorems |
| :--- | :--- | :--- |
| `ExpectedHarm/Core.lean` | §§2.3 (Table 2), 3.1 (Eqs. 1–3), 3.2 | `DiscreteDist`, `expectedHarm_eq_stieltjes_cdf`, `expectedHarm_gross_ge_net`, `expectedHarm_baseline_shift`, `policyDiff_baseline_invariant`, `potentialLossFraction_bounds`, `crraLoss_strictAnti`, `pdoom_scope_mono`, `pdoom_bayes_factorization`, `pdoom_uncond_lt_cond` |
| `ExpectedHarm/ThresholdPathology.lean` | §2.1 (Proposition 1), §4.1 (Fig. 1) | `prop1_lower_bound`, `prop1_upper_bound`, `prop1_strict_upper_bound`, `prop1_bounds`, `prop1_lower_attained`, `prop1_lower_attained_measure`, `prop1_upper_witness`, `prop1_upper_approached`, `prop1_twentyfold_blindspot`, `discrete_gradation_blindness` |
| `ExpectedHarm/Generalization.lean` | §3.2 (Proposition 2) | `stepAxiology`, `prop2_recovers_pdoom`, `prop2_discrete_recovers_pdoom`, `step_axiology_blind_below_threshold`, `ThreeRegimeModel`, `prop2_factorization`, `prop2_longtermist_limit`, `prop2_longtermist_quantitative`, `prop2_intermediate_dominance` |
| `ExpectedHarm/RiskCurves.lean` | §3.3 (Eqs. 4–8), §4.2 (Fig. 2) | `HarmProcess`, `exceedanceSurface`, `kaplanGarrickCurve`, `casperRiskCurve`, `exceedanceSurface_antitone_severity`, `exceedanceSurface_monotone_time`, `tail_integral_identity`, `tail_integral_identity_bounded`, `expectedHarm_mono_of_fosd`, `abel_summation_expectedHarm`, `discrete_bins_sum_one`, `hasDerivAt_hazardExceedance`, `hasDerivAt_neg_log_survival`, `competing_background_survival`, `timeWeightedOnset_anti_bg`, `TwoEpochProfile.temporal_preference_reversal`, `temporal_preference_reversal_example` |
| `ExpectedHarm/DecisionTheory.lean` | §3.3 extensions, §3.4 (Eq. 9), §5.2 | `expectedHarm_pathway_additivity`, `competing_risks_prod_exp`, `predictiveMixture`, `epistemic_mixture_expectedHarm`, `epistemic_mixture_bounds`, `netWelfare_baseline_invariant`, `equimarginal_unconstrained`, `equimarginal_budget_constrained`, `equimarginal_ratio_rule`, `cross_axiological_dominance`, `martin_pindyck_nonseparability` |
| `ExpectedHarm/Protocol.lean` | §5.3 (Table 4), Appendix A (Tables A1–A2), Discrete `CVaR` | `SurveyMatrix4x3`, `SurveyMatrix4x3.validationErrors`, `Axiology.isMonotoneBool`, `disjointBins2100`, `disjointBins_nonneg`, `disjointBins_sum_one`, `expectedHarmDirect_nonneg`, `expectedHarmDirect_eq_expectedHarmAbel`, `ruObjectiveQ`, `cvarDiscreteQ`, `expectedHarmDirect_le_ruObjectiveQ`, `expectedHarmDirect_le_cvarDiscreteQ`, `appendixA_valid`, `appendixA_pdoom`, `appendixA_bins`, `appendixA_axiology1_total`, `appendixA_axiology2_total`, `appendixA_axiology3_total`, `appendixA_cvar90`, `appendixA_cvar95`, `appendixA_policy_ranking_1`, `appendixA_policy_ranking_2`, `appendixA_policy_ranking_3`, `appendixA_pdoom_blind_to_alpha_gamma` |
| `ExpectedHarm/ParametricModels.lean` | Continuous Beta & Gamma models (§4.1 Fig. 1, §4.2 Fig. 2) | `beta_add_one_left`, `betaPDFReal_mul_id`, `beta_mean_eq`, `truncated_beta_first_moment`, `rescaledBetaMeasure`, `rescaledBeta_mean`, `fig1_tail_mean`, `fig1_continuous_beta_mixture_divergence`, `gammaPDFReal_mul_id`, `gamma_mean_eq`, `gammaPDFReal_mode`, `betaPDFReal_mode`, `fig2_modes`, `calibratedHazard`, `hazardExceedance_calibratedHazard`, `continuous_intervention_preference_reversal`, `fig2_continuous_beta_hazard_reversal` |
| `ExpectedHarm/TailRisk.lean` | Coherent `CVaR_α` & Weitzman's Dismal Theorem | `ruObjective`, `cvar`, `expectedHarm_le_cvar`, `cvar_le_const`, `cvar_const`, `cvar_zero_eq_expectedHarm`, `cvar_mono`, `cvar_mono_alpha`, `cvar_add_const`, `cvar_pos_homog`, `cvar_subadd`, `cvar_convex`, `discreteVaR`, `discreteCvar`, `var_violates_subadditivity_while_cvar_coherent`, `crraLoss_exp_neg`, `weitzman_gaussian_finite_sdf`, `weitzman_gaussian_finite_crraLoss`, `weitzman_dismal_power_tail`, `weitzman_dismal_crraLoss_not_integrable`, `paretoMeasure_Ici`, `weitzman_dismal_pareto`, `weitzman_dismal_pareto_crra`, `gamma_exponential_mixture_survival`, `lomaxMeasure`, `weitzman_bayesian_dismal`, `weitzman_capped_floor_lower_bound`, `weitzman_capped_floor_diverges` |
| `ExpectedHarm.lean` | Umbrella root module | Re-exports all eight submodules |
| `Main.lean` | Executable CLI (`expected-harm-cli`) | Lightweight exact-rational auditor supporting `--demo`, `--json [PATH \| -]`, `--csv [PATH \| -]`, and `--help` with validation diagnostics, `CVaR_0.90`/`CVaR_0.95`, and tie-aware policy rankings (`=` for ties) |
| `examples/appendix_a.{json,csv}` | Sample fixtures | Exact Appendix A Tables A1–A2 payloads for CLI verification |

## Build, Run, and Verify

```bash
export PATH="$HOME/.elan/bin:$PATH"

# Build the entire library and CLI executable
lake build

# Run the built-in verified Appendix A ledger
lake exe expected-harm-cli

# Audit JSON or CSV fixtures (also accepts '-' or omitted path for stdin)
lake exe expected-harm-cli --json examples/appendix_a.json
cat examples/appendix_a.csv | lake exe expected-harm-cli --csv
lake exe expected-harm-cli --help

# Confirm zero sorry / admit / custom axioms
rg -n '\b(sorry|admit|axiom)\b' ExpectedHarm.lean Main.lean ExpectedHarm/
```

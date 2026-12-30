import ExpectedHarm.Protocol
import Lean.Data.Json

open ExpectedHarm.Protocol
open Lean

/-! ## Formatting Helpers -/

private def fmtFixed (q : ℚ) (decimals : Nat) : String :=
  let scale : Int := (10 ^ decimals : Nat)
  let num : Int := q.num * scale
  let den : Int := q.den
  let neg := num < 0
  let absNum := num.natAbs
  let scaled : Nat := (absNum + den.natAbs / 2) / den.natAbs
  let intPart := scaled / (10 ^ decimals)
  let fracPart := scaled % (10 ^ decimals)
  let sign := if neg && scaled != 0 then "-" else ""
  if decimals == 0 then
    s!"{sign}{intPart}"
  else
    let fracStr := toString fracPart
    let pad := String.ofList (List.replicate (decimals - fracStr.length) '0')
    s!"{sign}{intPart}.{pad}{fracStr}"

private def fmtPct (q : ℚ) (decimals : Nat := 2) : String :=
  s!"{fmtFixed (q * 100) decimals}%"

private def fmtCompact (q : ℚ) : String :=
  if q.den == 1 then toString q.num else s!"{q} ({fmtFixed q 4})"

/-! ## Tie-Aware Policy Ranking -/

private def joinRanked : List (Nat × String × ℚ) → String
  | [] => "(none)"
  | [(_, name, _)] => name
  | (_, name1, val1) :: rest@((_, _, val2) :: _) =>
    let op := if val1 == val2 then " = " else " > "
    name1 ++ op ++ joinRanked rest

private def formatRanking (entries : List (String × ℚ)) : String :=
  let indexed : List (Nat × String × ℚ) :=
    entries.zipIdx.map fun ((name, val), idx) => (idx, name, val)
  let sorted := indexed.toArray.qsort (fun a b =>
    if a.2.2 != b.2.2 then a.2.2 > b.2.2 else a.1 < b.1) |>.toList
  joinRanked sorted

/-! ## Exact-Rational Parsing (JSON Numbers, Fraction Strings, Scientific Notation) -/

private def jsonNumToRat (n : JsonNumber) : ℚ :=
  (n.mantissa : ℚ) / ((10 : ℚ) ^ n.exponent)

private def parseNonFracRat (raw : String) : Except String ℚ := do
  let s := raw.trimAscii.toString
  let s := if s.startsWith "+" then (s.drop 1).toString else s
  if s.isEmpty then
    throw "empty numeric token"
  match Json.parse s with
  | .ok (.num n) => return jsonNumToRat n
  | .ok _ => throw s!"expected numeric literal, got '{raw}'"
  | .error e => throw s!"invalid numeric literal '{raw}': {e}"

private def parseRatString (raw : String) : Except String ℚ := do
  let s := raw.trimAscii.toString
  let s := if s.startsWith "+" then (s.drop 1).toString else s
  if s.isEmpty then
    throw "empty rational token"
  let parts := s.splitOn "/"
  match parts with
  | [single] => parseNonFracRat single
  | [numStr, denStr] =>
    let num ← parseNonFracRat numStr
    let den ← parseNonFracRat denStr
    if den == 0 then
      throw s!"zero denominator in rational '{raw}'"
    return num / den
  | _ => throw s!"invalid rational fraction '{raw}'"

private def parseJsonRat (j : Json) : Except String ℚ :=
  match j with
  | .num n => return jsonNumToRat n
  | .str s => parseRatString s
  | _ => throw s!"expected JSON number or rational string, got {j.compress}"

/-! ## Audit Configuration & Parsers -/

structure AuditConfig where
  title : String
  matrix : SurveyMatrix4x3
  axiologies : List Axiology
  policies : List PolicyShift
  sStar : ℚ

private def demoConfig : AuditConfig :=
  { title := "Verified Appendix A Survey-to-E[Harm] Ledger"
    matrix := appendixAMatrix
    axiologies := [axiologyNearTerm, axiologyBounded, axiologyTotalist]
    policies := [policyAlpha, policyBeta, policyGamma]
    sStar := 9 / 10 }

private def mkMatrixFromRows (r1 r2 r3 r4 : ℚ × ℚ × ℚ) : SurveyMatrix4x3 :=
  { t1_2035 := r1.1, t1_2055 := r1.2.1, t1_2100 := r1.2.2
    t2_2035 := r2.1, t2_2055 := r2.2.1, t2_2100 := r2.2.2
    t3_2035 := r3.1, t3_2055 := r3.2.1, t3_2100 := r3.2.2
    t4_2035 := r4.1, t4_2055 := r4.2.1, t4_2100 := r4.2.2 }

private def parseCsvRow (rowIdx : Nat) (line : String) : Except String (ℚ × ℚ × ℚ) := do
  let rawCells := line.splitOn "," |>.map (fun c => c.trimAscii.toString)
  let cells ← match rawCells with
    | [c1, c2, c3] => pure (c1, c2, c3)
    | [_, c1, c2, c3] => pure (c1, c2, c3)
    | _ => throw s!"CSV row {rowIdx} must have 3 numeric cells (or label + 3 numeric cells), got {rawCells.length}"
  let v1 ← parseRatString cells.1
  let v2 ← parseRatString cells.2.1
  let v3 ← parseRatString cells.2.2
  return (v1, v2, v3)

private def parseCsvMatrix (content : String) : Except String SurveyMatrix4x3 := do
  let lines := content.splitOn "\n"
    |>.map (fun l => l.trimAscii.toString)
    |>.filter (fun l => !l.isEmpty && !l.startsWith "#")
  let dataLines ← match lines with
    | [l1, l2, l3, l4] => pure [l1, l2, l3, l4]
    | h :: rest =>
      if rest.length == 4 then
        match parseCsvRow 0 h with
        | .ok (v1, v2, v3) =>
          if decide (0 ≤ v1 ∧ v1 ≤ 1 ∧ 0 ≤ v2 ∧ v2 ≤ 1 ∧ 0 ≤ v3 ∧ v3 ≤ 1) then
            throw "CSV has 5 probability rows; expected 4 tier rows (optionally preceded by a header)"
          else
            pure rest
        | .error _ => pure rest
      else
        throw s!"CSV must have 4 data rows (optionally preceded by a header row), got {lines.length} non-empty rows"
    | _ => throw s!"CSV must have 4 data rows (optionally preceded by a header row), got {lines.length} non-empty rows"
  match dataLines with
  | [l1, l2, l3, l4] =>
    let r1 ← parseCsvRow 1 l1
    let r2 ← parseCsvRow 2 l2
    let r3 ← parseCsvRow 3 l3
    let r4 ← parseCsvRow 4 l4
    return mkMatrixFromRows r1 r2 r3 r4
  | _ => throw "internal error: expected 4 CSV data rows"

private def parseJsonRow (rowIdx : Nat) (j : Json) : Except String (ℚ × ℚ × ℚ) := do
  let arr ← j.getArr?
  if arr.size != 3 then
    throw s!"matrix row {rowIdx} must contain 3 entries [2035, 2055, 2100], got {arr.size}"
  let v1 ← parseJsonRat arr[0]!
  let v2 ← parseJsonRat arr[1]!
  let v3 ← parseJsonRat arr[2]!
  return (v1, v2, v3)

private def parseJsonAxiology (idx : Nat) (j : Json) : Except String Axiology := do
  let name ← (j.getObjVal? "name").bind Json.getStr?
  let unit ← match j.getObjVal? "unit" with
    | .ok u => u.getStr?
    | .error _ => pure "units"
  let sArr ← (j.getObjVal? "S").bind Json.getArr?
  if sArr.size != 4 then
    throw s!"axiology #{idx + 1} ('{name}') field 'S' must have 4 entries, got {sArr.size}"
  let s1 ← parseJsonRat sArr[0]!
  let s2 ← parseJsonRat sArr[1]!
  let s3 ← parseJsonRat sArr[2]!
  let s4 ← parseJsonRat sArr[3]!
  return { name, unit, s1, s2, s3, s4 }

private def parseJsonPolicy (idx : Nat) (j : Json) : Except String PolicyShift := do
  let name ← (j.getObjVal? "name").bind Json.getStr?
  let dpArr ← (j.getObjVal? "dp").bind Json.getArr?
  if dpArr.size != 4 then
    throw s!"policy #{idx + 1} ('{name}') field 'dp' must have 4 entries, got {dpArr.size}"
  let dp1 ← parseJsonRat dpArr[0]!
  let dp2 ← parseJsonRat dpArr[1]!
  let dp3 ← parseJsonRat dpArr[2]!
  let dp4 ← parseJsonRat dpArr[3]!
  return { name, dp1, dp2, dp3, dp4 }

private def parseJsonAudit (content : String) : Except String AuditConfig := do
  let root ← Json.parse content
  let title ← match root.getObjVal? "title" with
    | .ok t => t.getStr?
    | .error _ => pure "Custom JSON Survey Audit"
  let matArr ← (root.getObjVal? "matrix").bind Json.getArr?
  if matArr.size != 4 then
    throw s!"field 'matrix' must be a 4×3 array (4 tier rows), got {matArr.size} rows"
  let r1 ← parseJsonRow 1 matArr[0]!
  let r2 ← parseJsonRow 2 matArr[1]!
  let r3 ← parseJsonRow 3 matArr[2]!
  let r4 ← parseJsonRow 4 matArr[3]!
  let matrix := mkMatrixFromRows r1 r2 r3 r4
  let axiologies ← match root.getObjVal? "axiologies" with
    | .error _ => pure [axiologyNearTerm, axiologyBounded, axiologyTotalist]
    | .ok j => do
      let arr ← j.getArr?
      let mut acc : List Axiology := []
      for h : i in [0:arr.size] do
        let ax ← parseJsonAxiology i arr[i]
        acc := acc ++ [ax]
      pure acc
  let policies ← match root.getObjVal? "policies" with
    | .error _ => pure [policyAlpha, policyBeta, policyGamma]
    | .ok j => do
      let arr ← j.getArr?
      let mut acc : List PolicyShift := []
      for h : i in [0:arr.size] do
        let pol ← parseJsonPolicy i arr[i]
        acc := acc ++ [pol]
      pure acc
  let sStar ← match root.getObjVal? "s_star" with
    | .error _ => pure (9 / 10 : ℚ)
    | .ok j => parseJsonRat j
  return { title, matrix, axiologies, policies, sStar }

/-! ## Report Rendering -/

private def reportAxiology (M : SurveyMatrix4x3) (S : Axiology) : IO Unit := do
  let eDir := expectedHarmDirect M S
  let eAbl := expectedHarmAbel M S
  let c90 := cvarDiscreteQ M S (9 / 10)
  let c95 := cvarDiscreteQ M S (19 / 20)
  let (c1, c2, c3, c4) := tierContributions M S
  let eqCheck := if eDir == eAbl then "EXACT MATCH" else "MISMATCH"
  let sh := fun c : ℚ => if eDir == 0 then "0.00%" else fmtPct (c / eDir) 2
  IO.println s!"  {S.name} ({S.unit}):"
  IO.println s!"    S = [{S.s1}, {S.s2}, {S.s3}, {S.s4}]"
  IO.println s!"    E[Harm] direct = {fmtCompact eDir}"
  IO.println s!"    E[Harm] Abel   = {eAbl} ({eqCheck})"
  IO.println s!"    CVaR_0.90      = {fmtCompact c90}"
  IO.println s!"    CVaR_0.95      = {fmtCompact c95}"
  IO.println s!"    Tier shares    = [T1: {sh c1}, T2: {sh c2}, T3: {sh c3}, T4: {sh c4}]"

private def reportRanking (policies : List PolicyShift) (S : Axiology) : IO Unit := do
  let entries : List (String × ℚ) := policies.map fun p => (p.name, policyDeltaE p S)
  let details := String.intercalate ", " (entries.map fun (n, v) => s!"{n}={v}")
  IO.println s!"  {S.name}: {details}  ==>  {formatRanking entries}"

private def reportPeriodIncrements (M : SurveyMatrix4x3) : IO Unit := do
  let row := fun lbl a b c =>
    let (d1, d2, d3) := periodIncrements a b c
    IO.println s!"    {lbl}: 2025-35={d1}, 2035-55={d2}, 2055-00={d3}"
  IO.println "  Incremental period probabilities:"
  row "Tier 1" M.t1_2035 M.t1_2055 M.t1_2100
  row "Tier 2" M.t2_2035 M.t2_2055 M.t2_2100
  row "Tier 3" M.t3_2035 M.t3_2055 M.t3_2100
  row "Tier 4" M.t4_2035 M.t4_2055 M.t4_2100

private def runAudit (cfg : AuditConfig) : IO UInt32 := do
  let mut errs : List String := cfg.matrix.validationErrors
  for S in cfg.axiologies do
    if !S.isMonotoneBool then
      errs := errs ++ [s!"Axiology '{S.name}' is not monotone (requires 0 <= S1 <= S2 <= S3 <= S4): [{S.s1}, {S.s2}, {S.s3}, {S.s4}]"]
  if !decide (0 < cfg.sStar ∧ cfg.sStar ≤ 1) then
    errs := errs ++ [s!"Threshold s_star = {cfg.sStar} must lie in (0, 1]"]
  if !errs.isEmpty then
    IO.eprintln "VALIDATION FAILED:"
    for e in errs do
      IO.eprintln s!"  - {e}"
    return 1
  let M := cfg.matrix
  IO.println "====================================================================="
  IO.println s!"ExpectedHarm Lean 4 CLI — {cfg.title}"
  IO.println "====================================================================="
  IO.println s!"Matrix monotonicity valid: {M.isValid}"
  IO.println s!"Headline scalar p(doom) = R(s_4, 2100) = {M.pDoom2100} ({fmtPct M.pDoom2100 1})"
  let b := disjointBins2100 M
  let bSum := b.p0 + b.p1 + b.p2 + b.p3 + b.p4
  IO.println s!"Disjoint 2100 bins: P0={b.p0}, P1={b.p1}, P2={b.p2}, P3={b.p3}, P4={b.p4} (sum={bSum})"
  reportPeriodIncrements M
  IO.println ""
  IO.println "1. Expected Harm & Tail-Risk Decomposition (Direct vs. Abel Check):"
  for S in cfg.axiologies do
    reportAxiology M S
  if !cfg.policies.isEmpty then
    IO.println ""
    IO.println "2. Equal-Cost Policy Rankings (Delta E[Harm]):"
    reportRanking cfg.policies pDoomAxiology
    for S in cfg.axiologies do
      reportRanking cfg.policies S
  IO.println ""
  let q := M.pDoom2100
  let sStar := cfg.sStar
  let lo := q * sStar
  let hi := (1 - q) * sStar + q
  IO.println s!"3. Proposition 1 Blind-Spot Bounds (q = {fmtFixed q 4}, s* = {fmtFixed sStar 2}):"
  IO.println s!"  Lower bound: {lo} ({fmtFixed lo 3})"
  IO.println s!"  Upper bound: {hi} ({fmtFixed hi 3})"
  if lo == 0 then
    IO.println "  Ratio hi/lo: +inf (lo = 0)"
  else
    IO.println s!"  Ratio hi/lo: {hi / lo} ({fmtFixed (hi / lo) 2}x)"
  IO.println "====================================================================="
  return 0

/-! ## I/O Helpers & CLI Entrypoint -/

private partial def readAllStdinLoop (stdin : IO.FS.Stream) (acc : List String) : IO String := do
  let line ← stdin.getLine
  if line.isEmpty then
    return String.join acc.reverse
  else
    readAllStdinLoop stdin (line :: acc)

private def readAllStdin : IO String := do
  let stdin ← IO.getStdin
  readAllStdinLoop stdin []

private def printUsage : IO Unit := do
  IO.println "Usage: expected-harm-cli [MODE]"
  IO.println ""
  IO.println "Modes:"
  IO.println "  (no args) | --demo     Run built-in verified Appendix A ledger"
  IO.println "  --json [PATH | -]      Audit JSON payload from PATH or stdin ('-')"
  IO.println "  --csv  [PATH | -]      Audit 4x3 exceedance matrix CSV from PATH or stdin ('-')"
  IO.println "  --help | -h            Show this help message"
  IO.println ""
  IO.println "JSON schema (numbers may be decimals, scientific notation, or \"p/q\" strings):"
  IO.println "  {\"title\": \"...\", \"s_star\": 0.9, \"matrix\": [[r1_35,r1_55,r1_00], ...4 rows],"
  IO.println "   \"axiologies\": [{\"name\": \"...\", \"unit\": \"...\", \"S\": [s1,s2,s3,s4]}],"
  IO.println "   \"policies\":   [{\"name\": \"...\", \"dp\": [d1,d2,d3,d4]}]}"

private def readInput (optPath : Option String) : IO String :=
  match optPath with
  | none | some "-" => readAllStdin
  | some path => IO.FS.readFile path

def main (args : List String) : IO UInt32 := do
  match args with
  | [] | ["--demo"] =>
    runAudit demoConfig
  | ["--help"] | ["-h"] =>
    printUsage
    return 0
  | ["--csv"] =>
    let raw ← readInput none
    match parseCsvMatrix raw with
    | .ok M => runAudit { demoConfig with title := "Custom CSV Survey Audit (Appendix A Axiologies/Policies)", matrix := M }
    | .error e => IO.eprintln s!"CSV parse error: {e}"; return 1
  | ["--csv", path] =>
    let raw ← readInput (some path)
    match parseCsvMatrix raw with
    | .ok M => runAudit { demoConfig with title := s!"Custom CSV Survey Audit ({path})", matrix := M }
    | .error e => IO.eprintln s!"CSV parse error: {e}"; return 1
  | ["--json"] =>
    let raw ← readInput none
    match parseJsonAudit raw with
    | .ok cfg => runAudit cfg
    | .error e => IO.eprintln s!"JSON parse error: {e}"; return 1
  | ["--json", path] =>
    let raw ← readInput (some path)
    match parseJsonAudit raw with
    | .ok cfg => runAudit cfg
    | .error e => IO.eprintln s!"JSON parse error: {e}"; return 1
  | _ =>
    IO.eprintln s!"Unknown arguments: {String.intercalate " " args}"
    printUsage
    return 1

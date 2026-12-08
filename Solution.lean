/-
  Solution skeleton — Erdős 462 under the now-unconditional RH.

  STATUS: SCAFFOLD ONLY. Exactly one lemma below (`mass_of_count`) is
  Lean-checked (see README §5 for the check). Everything else is a
  sorry-marked TODO with its literature source. Nothing here is presented
  as proved that is not proved.

  HOW THE RH IMPORT IS USED (exactly, no faking):
  - The RH import is the theorem `riemannHypothesis : RiemannHypothesis`
    from `lsernau/grh-lean`, `grh-compact/src/Main.lean`
    (`theorem riemannHypothesis : RiemannHypothesis := New.zeta_zeros_on_line New.grh`,
    Mathlib's `RiemannHypothesis` in
    `Mathlib/NumberTheory/LSeries/RiemannZeta.lean:185`, ζ zeros on the line).
    It is NOT imported here: this directory has no dependency on grh-lean
    (nothing is vendored, no `require` entry points at it), so the final
    theorem below takes `(hRH : RiemannHypothesis)` as an EXPLICIT HYPOTHESIS.
    Replacing that hypothesis by the proved `riemannHypothesis` term is a
    one-line change once the dependency is added on a machine that can build
    it — it must NOT be claimed as done here.
  - The import is used at exactly one place: `chirre_hagen_of_rh`, the
    implication RH → Chirre–Hagen Theorem 3 (the Selberg mean-square bound).
    That implication is the content of Chirre–Hagen §§2–4 (explicit formula
    for ψ, Saffari–Vaughan averaging, Perron/Plancherel passage ψ → θ) and
    is NOT formalized anywhere yet — it is the main remaining gap (GAP 1).
  - From `SelbergBound` onward, the deduction to the 462 bound is ALREADY
    Lean-verified by Henriksson (Zenodo 24422158, v3; see HENRIKSSON.md).
    It is therefore stated here as a TODO to VENDOR / RE-DERIVE, not to
    redo from scratch (GAP 2). Do not duplicate his 25 modules.

  FRAMING: formalization race, not a new theorem. The conditional result was
  claimed 4× in Nov 2026 (Mori, lixiang90, Henriksson, Martins); Henriksson
  refereed VERIFIED by erdosproblemaday. No novelty as a result is claimed.
-/
module

public import Mathlib

namespace Erdos462GRH

open Filter
open scoped BigOperators

/-! ## 0. The analytic input: Chirre–Hagen Theorem 3, as a hypothesis -/

/-- The Selberg integral of `θ`, `Jθ(Y, d) = ∫₁^Y (θ((1+d)v) − θ(v) − dv)² dv`,
    using Mathlib's `Chebyshev.theta` (EXISTS:
    `Mathlib/NumberTheory/Chebyshev.lean:80`). -/
noncomputable def Jtheta (Y d : ℝ) : ℝ :=
  ∫ v in (1 : ℝ)..Y, (Chebyshev.theta ((1 + d) * v) - Chebyshev.theta v - d * v) ^ 2

/-- Chirre–Hagen Theorem 3 (Res. Number Theory 12 (2026), art. 82):
    under RH, for `Y ≥ 10¹³` and `δ ∈ (0, 10⁻¹³]`,
    `Jθ(Y, δ) ≤ 2.5571 · δ · log²(2.0001/δ) · Y²`.
    Stated here exactly as Henriksson states it (`SelbergBound`,
    `Problem.lean:57-60`; constant `25571/10000 = 2.5571`, `20001/10000 = 2.0001`).
    The erdosproblemaday referee checked this against the published theorem
    quantifier by quantifier and reports an exact match. -/
def SelbergBound : Prop :=
  ∀ Y d : ℝ, 10 ^ 13 ≤ Y → 0 < d → d ≤ 1 / 10 ^ 13 →
    Jtheta Y d ≤ (25571 / 10000 : ℝ) * d * Y ^ 2 * Real.log ((20001 / 10000 : ℝ) / d) ^ 2

/-- GAP 1 (the main gap): RH → Chirre–Hagen Theorem 3. TODO, sorry-marked.
    Literature: Chirre–Hagen, §§2–4. The proof route is:
    (a) Theorem 2: `Jψ(X, δ) ≤ 2.2258 · δ · log²(2.0001/δ) · X²`, via the
        explicit formula for ψ, the zero-sum bounds of Lemma 2.2, the
        `ζ'/ζ` mean-square Lemma 2.3, and Saffari–Vaughan averaging (§3);
    (b) the ψ → θ passage (§4): the prime-power difference, controlled by
        Perron's formula (4.2) + Plancherel, giving the 2.2258 → 2.5571
        constant. The analytic inputs Mathlib LACKS for this step: the
        explicit formula for ψ in terms of ζ-zeros (MISSING), Perron's
        formula (MISSING), the mean-value theorem for Dirichlet series
        (MISSING), and the Saffari–Vaughan averaging identity (MISSING).
        See README §6 for the full EXISTS/MISSING table.
    Note the RH import discharges only the zero-location input to (a)/(b)
    (every non-trivial ζ-zero has Re = 1/2, via `riemannHypothesis`); the
    explicit-formula machinery itself still has to be built. -/
theorem chirre_hagen_of_rh (hRH : RiemannHypothesis) : SelbergBound := by
  sorry

/-! ## 1. The assembly: SelbergBound → balanced semiprime count + mass -/

/-- The explicit Henriksson bounds (his `ExplicitBounds`, `PrimePowers.lean:435`):
    for every real `x ≥ 9.6·10³⁷`, the open interval `(x, x + 384√x (log x)²)`
    contains at least `(14/3)√x` balanced products `pq` (with
    `√x/2 < q < √x < p < 3√x`), of total least-factor weight at least `14/9`.
    Here stated abstractly over a finite set `S` of such products, so the
    statement does not depend on Henriksson's `interiorProducts` definition. -/
def ExplicitBounds : Prop :=
  ∀ x : ℝ, 96 * 10 ^ 36 ≤ x →
    ∃ S : Finset ℕ,
      (∀ n ∈ S, x < (n : ℝ) ∧ (n : ℝ) < x + 384 * Real.sqrt x * (Real.log x) ^ 2 ∧
        ∃ p q : ℕ, p.Prime ∧ q.Prime ∧ n = p * q ∧
          Real.sqrt x / 2 < q ∧ (q : ℝ) < Real.sqrt x ∧ Real.sqrt x < p ∧
          (p : ℝ) < 3 * Real.sqrt x) ∧
      (14 / 3) * Real.sqrt x ≤ (S.card : ℝ) ∧
      14 / 9 ≤ ∑ n ∈ S, (n.minFac : ℝ) / n

/-- GAP 2: SelbergBound → ExplicitBounds. TODO, sorry-marked.
    DO NOT REDO: this is exactly Henriksson's Lean-verified deduction
    (`explicit_bounds_of_selberg`, `PrimePowers.lean:442`, via
    `twoScale_of_selberg` → `strict_count_of_twoScale` +
    `interior_mass_of_twoScale`, `FromSelberg.lean`). His project
    (Zenodo 24422158, v3, Lean 4.33.1, Mathlib rev
    `0df444a360eaa60ab8c11dca51a86af692955474`) built clean on the referee's
    machine (3,193 jobs, no errors or warnings) and passed a fresh-kernel
    replay of 54,397 declarations depending only on `propext`,
    `Classical.choice`, `Quot.sound`. The remaining work here is to VENDOR
    his modules (or re-derive the same chain) under this project's namespace
    and toolchain (v4.35.0-rc2 — his pin is v4.33.1, so a port step is needed),
    not to re-prove the analysis. See HENRIKSSON.md for the module map and
    the two referee caveats (Lemma 3.1 proportion; Siebert hypothesis). -/
theorem explicit_bounds_of_selberg (hS : SelbergBound) : ExplicitBounds := by
  sorry

/-! ## 2. LEAN-CHECKED: the abstract count-to-mass step -/

/-- FIRST CERTIFIABLE LEMMA (Lean-checked 2026-12-08 on this cell, see README §5).
    The assembly step that turns a semiprime count into the `14/9` mass bound:
    if every `n ∈ S` carries weight `(n.minFac)/n ≥ 1/(3√x)` and
    `|S| ≥ (14/3)√x`, then the total weight over `S` is at least `14/9`.
    This is the abstract form of the step Henriksson proves as
    `interior_mass_of_twoScale` (`FromSelberg.lean:539`); it is the only
    lemma in this file with a real proof. Its two inputs are discharged
    inside Henriksson's development by `balanced_weight`
    (`Weights.lean:40`, `1/(3√x) ≤ weight n` for balanced `n`, from
    `minFac_pair` + `weight_pair`) and `strict_count_of_twoScale`.
    Proof: `∑ ≥ |S| · 1/(3√x) ≥ (14/3)√x · 1/(3√x) = 14/9`. -/
theorem mass_of_count {x : ℝ} (hx : 0 < x) {S : Finset ℕ}
    (hcard : (14 / 3) * Real.sqrt x ≤ (S.card : ℝ))
    (hweight : ∀ n ∈ S, 1 / (3 * Real.sqrt x) ≤ (n.minFac : ℝ) / n) :
    14 / 9 ≤ ∑ n ∈ S, (n.minFac : ℝ) / n := by
  have hsqrt : 0 < Real.sqrt x := Real.sqrt_pos.mpr hx
  have hne : Real.sqrt x ≠ 0 := hsqrt.ne'
  calc 14 / 9 = (14 / 3) * Real.sqrt x * (1 / (3 * Real.sqrt x)) := by
        field_simp
        ring
    _ ≤ (S.card : ℝ) * (1 / (3 * Real.sqrt x)) :=
        mul_le_mul_of_nonneg_right hcard (by positivity)
    _ = ∑ _n ∈ S, (1 / (3 * Real.sqrt x)) := by
        simp [Finset.sum_const, nsmul_eq_mul]
    _ ≤ ∑ n ∈ S, (n.minFac : ℝ) / n := Finset.sum_le_sum hweight

/-! ## 3. Chaining to the Erdős statement (conditional on the TODOs above) -/

/-- The composite sum at `C = 384` is at least `14/9` for `x ≥ 9.6·10³⁷`,
    from `ExplicitBounds`: every `n ∈ S` is composite (`p*q` with `p, q`
    prime, via `Nat.not_prime_mul`), lies in the closed window, and
    contributes its weight; all other composite terms are nonnegative.
    TODO, sorry-marked: the subset-sum step is routine (`Finset.sum_le_sum_
    of_subset_of_nonneg`, as in Henriksson's `composite_sum_384`,
    `Statement.lean:58`), but is left as a TODO until GAP 2 is vendored,
    so that no step is claimed before its input exists. -/
theorem composite_sum_384_of_bounds (h : ExplicitBounds) (x : ℝ)
    (hx : 96 * 10 ^ 36 ≤ x) :
    14 / 9 ≤ ∑ n ∈ (Finset.Icc ⌈x⌉₊ ⌊x + 384 * Real.sqrt x * (Real.log x) ^ 2⌋₊).filter
        (fun n => 2 ≤ n ∧ ¬ n.Prime), (n.minFac : ℝ) / n := by
  sorry

/-- The composite reading of Erdős 462, from the Selberg bound. Proved
    modulo GAP 2 (the `sorry` inside `explicit_bounds_of_selberg` and
    `composite_sum_384_of_bounds`); the chaining itself is real. -/
theorem erdos_462_composites_of_selberg (hS : SelbergBound) :
    ∃ C c : ℝ, 0 < C ∧ 0 < c ∧ ∀ᶠ x : ℝ in atTop,
      c ≤ ∑ n ∈ (Finset.Icc ⌈x⌉₊ ⌊x + C * Real.sqrt x * (Real.log x) ^ 2⌋₊).filter
          (fun n => 2 ≤ n ∧ ¬ n.Prime), (n.minFac : ℝ) / n := by
  refine ⟨384, 14 / 9, by norm_num, by norm_num,
    Filter.eventually_atTop.2 ⟨96 * 10 ^ 36, fun x hx => ?_⟩⟩
  exact composite_sum_384_of_bounds (explicit_bounds_of_selberg hS) x hx

/-- The printed reading follows from the composite reading: every omitted
    prime term `(n.minFac)/n` is nonnegative. Proved modulo the same TODOs. -/
theorem erdos_462_of_selberg (hS : SelbergBound) :
    ∃ C c : ℝ, 0 < C ∧ 0 < c ∧ ∀ᶠ x : ℕ in atTop,
      c ≤ ∑ n ∈ Finset.Icc x ⌊(x : ℝ) + C * Real.sqrt x * (Real.log x) ^ 2⌋₊,
        (n.minFac : ℝ) / n := by
  obtain ⟨C, c, hC, hc, hwindow⟩ := erdos_462_composites_of_selberg hS
  refine ⟨C, c, hC, hc, ?_⟩
  filter_upwards [hwindow] with x hx
  -- TODO: transport the real-`x` eventual statement to natural `x` and drop
  -- the compositeness filter (nonnegative terms only). Routine once GAP 2
  -- is vendored; left sorry-marked so the chain is not overstated.
  sorry

/-- TOP OF THE CHAIN (conditional on GAP 1 + GAP 2, both sorry-marked above).
    Under RH, Erdős 462 holds as printed. The hypothesis `(hRH :
    RiemannHypothesis)` is EXPLICIT: it is the statement the grh-lean
    archive proves (`riemannHypothesis`, `grh-compact/src/Main.lean`), but
    this project does not depend on that archive, so nothing here claims RH
    as proved. Once a `grh-lean` dependency is added (on a machine that can
    build it), `erdos_462_unconditional` becomes
    `erdos_462_of_selberg (chirre_hagen_of_rh riemannHypothesis)` with the
    hypothesis discharged — and only then is the entry unconditional. -/
theorem erdos_462_unconditional (hRH : RiemannHypothesis) :
    ∃ C c : ℝ, 0 < C ∧ 0 < c ∧ ∀ᶠ x : ℕ in atTop,
      c ≤ ∑ n ∈ Finset.Icc x ⌊(x : ℝ) + C * Real.sqrt x * (Real.log x) ^ 2⌋₊,
        (n.minFac : ℝ) / n :=
  erdos_462_of_selberg (chirre_hagen_of_rh hRH)

end Erdos462GRH

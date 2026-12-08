/-
  Challenge — Erdős 462 (least prime factors in short intervals).

  UNCONDITIONAL statement (the form in formal-conjectures, `Erdos462.erdos_462`,
  merged 2 September 2026; research open there). This file states the problem
  only. It proves nothing: `erdos_462` is a sorry-marked TODO, and the composite
  variant `erdos_462_composites` likewise. Nothing in this directory claims the
  result as proved.

  FRAMING (honest, read first): this is a FORMALIZATION race, not a new
  theorem. The RH-conditional mathematical result was claimed four times in
  November 2026 (Mori, lixiang90, Henriksson, Martins) and refereed VERIFIED
  for Henriksson by erdosproblemaday. The remaining value is a completed,
  sorry-free Lean formalization — and Henriksson already Lean-verified the
  computational half (see HENRIKSSON.md / README.md). Do not claim novelty as
  a mathematical result anywhere in this scaffold.
-/
module

public import Mathlib

@[expose] public section

namespace Erdos462GRH

open Filter
open scoped BigOperators

/-- Least prime factor, as a real number divided by `n`: the summand of #462. -/
noncomputable def weight (n : ℕ) : ℝ := (n.minFac : ℝ) / n

/-- Erdős 462 as printed (Erdős–Graham 1980, p. 92), in the formal-conjectures
    form: the sum runs over ALL integers in the window, primes included.
    `∃ C c, 0 < C ∧ 0 < c ∧ ∀ᶠ x : ℕ in atTop, c ≤ ∑ ...`.
    This is the literal reading; see README §1 for why the composite reading
    is the mathematically substantive one (a prime in the window contributes 1
    on its own, and RH puts a prime in every such window classically). -/
def Erdos462 : Prop :=
  ∃ C c : ℝ, 0 < C ∧ 0 < c ∧ ∀ᶠ x : ℕ in atTop,
    c ≤ ∑ n ∈ Finset.Icc x ⌊(x : ℝ) + C * Real.sqrt x * (Real.log x) ^ 2⌋₊,
      (n.minFac : ℝ) / n

/-- The composite-only reading (Zhang arXiv:2608.24930; Henriksson/Martins):
    the sum is restricted to composite `n`. This is the reading consistent
    with the Erdős–Graham asymptotic `∑_{n<x, n composite} p(n)/n ~ c√x/(log x)²`
    that motivates the question. Every balanced semiprime `pq` counted in
    Henriksson's Theorem 1.1 is composite, so the composite statement is the
    one his count proves; the printed statement follows from it since every
    omitted prime term is nonnegative. -/
def Erdos462Composites : Prop :=
  ∃ C c : ℝ, 0 < C ∧ 0 < c ∧ ∀ᶠ x : ℝ in atTop,
    c ≤ ∑ n ∈ (Finset.Icc ⌈x⌉₊ ⌊x + C * Real.sqrt x * (Real.log x) ^ 2⌋₊).filter
        (fun n => 2 ≤ n ∧ ¬ n.Prime), (n.minFac : ℝ) / n

/-- TODO (not proved): Erdős 462 as printed. The intended proof is
    `Solution.erdos_462_unconditional` (RH import → Chirre–Hagen → Henriksson
    assembly → this statement). -/
theorem erdos_462 : Erdos462 := by
  sorry

/-- TODO (not proved): Erdős 462, composite reading, with the explicit
    Henriksson constants `C = 384`, `c = 14/9`, from `x ≥ 9.6·10³⁷`. -/
theorem erdos_462_composites : Erdos462Composites := by
  sorry

end Erdos462GRH

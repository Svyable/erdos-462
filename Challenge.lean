import Mathlib

namespace Erdos462GRH

open Filter
open scoped BigOperators

noncomputable def weight (n : ℕ) : ℝ := (n.minFac : ℝ) / n

def Erdos462 : Prop :=
  ∃ C c : ℝ, 0 < C ∧ 0 < c ∧ ∀ᶠ x : ℕ in atTop,
    c ≤ ∑ n ∈ Finset.Icc x ⌊(x : ℝ) + C * Real.sqrt x * (Real.log x) ^ 2⌋₊,
      (n.minFac : ℝ) / n

def Erdos462Composites : Prop :=
  ∃ C c : ℝ, 0 < C ∧ 0 < c ∧ ∀ᶠ x : ℝ in atTop,
    c ≤ ∑ n ∈ (Finset.Icc ⌈x⌉₊ ⌊x + C * Real.sqrt x * (Real.log x) ^ 2⌋₊).filter
        (fun n => 2 ≤ n ∧ ¬ n.Prime), (n.minFac : ℝ) / n

end Erdos462GRH

import Balanced

namespace Erdos462GRH
open scoped BigOperators

example : weight 0 = 0 := by norm_num [weight]
example : weight 1 = 1 := by norm_num [weight, Nat.minFac]
example : weight 2 = 1 := prime_weight (by decide)
example : weight (3 * 2) = (1 / 3 : ℝ) :=
  semiprime_weight (by decide) (by decide) (by decide)
example : weight (3 * 3) = (1 / 3 : ℝ) :=
  semiprime_weight (by decide) (by decide) (by decide)
example : 1 ≤ ∑ n ∈ Finset.Icc 5 5, weight n :=
  mass_ge_one_of_prime_mem (p := 5) (by decide) (by decide)
example : (∑ n ∈ (∅ : Finset ℕ), weight n) = 0 := by simp
example : (2 : ℕ) ∉ compositeWindow 2 0 := by
  intro h
  change (2 : ℕ) ∈ (Finset.Icc ⌈(2 : ℝ)⌉₊ ⌊2 + 0 * Real.sqrt 2 * (Real.log 2) ^ 2⌋₊).filter (fun n => 2 ≤ n ∧ ¬ n.Prime) at h
  exact (Finset.mem_filter.mp h).2.2 (by decide)
example : (4 : ℕ) ∈ compositeWindow 4 0 := by
  unfold compositeWindow
  apply Finset.mem_filter.mpr
  refine ⟨?_, by decide, by decide⟩
  norm_num [compositeWindow]
end Erdos462GRH

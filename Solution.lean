import Challenge

namespace Erdos462GRH

open Filter
open scoped BigOperators

/-- No analytic or number-theoretic assumption is needed for positivity. -/
theorem weight_nonneg (n : ℕ) : 0 ≤ weight n := by
  unfold weight
  positivity

/-- Finite mass is monotone, including windows containing zero. -/
theorem mass_mono {S T : Finset ℕ} (h : S ⊆ T) :
    (∑ n ∈ S, weight n) ≤ ∑ n ∈ T, weight n := by
  exact Finset.sum_le_sum_of_subset_of_nonneg h (fun n _ _ => weight_nonneg n)

/-- A prime in the literal window provides one unit of mass. -/
theorem prime_weight {p : ℕ} (hp : p.Prime) : weight p = 1 := by
  unfold weight
  rw [hp.minFac_eq]
  exact div_self (by exact_mod_cast hp.ne_zero)

theorem mass_ge_one_of_prime_mem {S : Finset ℕ} {p : ℕ}
    (hp : p.Prime) (hm : p ∈ S) : 1 ≤ ∑ n ∈ S, weight n := by
  have h := mass_mono (Finset.singleton_subset_iff.mpr hm)
  simpa [prime_weight hp] using h

/-- The original finite assembly step, now isolated from analytic gaps. -/
theorem mass_of_count {x : ℝ} (hx : 0 < x) {S : Finset ℕ}
    (hcard : (14 / 3) * Real.sqrt x ≤ (S.card : ℝ))
    (hweight : ∀ n ∈ S, 1 / (3 * Real.sqrt x) ≤ weight n) :
    14 / 9 ≤ ∑ n ∈ S, weight n := by
  have hsqrt : 0 < Real.sqrt x := Real.sqrt_pos.mpr hx
  have hne : Real.sqrt x ≠ 0 := hsqrt.ne'
  calc 14 / 9 = (14 / 3) * Real.sqrt x * (1 / (3 * Real.sqrt x)) := by
        field_simp
        ring
    _ ≤ (S.card : ℝ) * (1 / (3 * Real.sqrt x)) :=
        mul_le_mul_of_nonneg_right hcard (by positivity)
    _ = ∑ _n ∈ S, (1 / (3 * Real.sqrt x)) := by
        simp [Finset.sum_const, nsmul_eq_mul]
    _ ≤ ∑ n ∈ S, weight n := Finset.sum_le_sum hweight

/-- Exact transport from the real composite window to the natural literal
window. This proves a logical reduction, not either conjecture. -/
theorem erdos_462_of_composites (h : Erdos462Composites) : Erdos462 := by
  obtain ⟨C, c, hC, hc, he⟩ := h
  obtain ⟨X, hX⟩ := eventually_atTop.mp he
  refine ⟨C, c, hC, hc, eventually_atTop.mpr ⟨⌈max X 0⌉₊, ?_⟩⟩
  intro x hx
  have hx' : X ≤ (x : ℝ) := le_trans (le_max_left _ _) (Nat.ceil_le.mp hx)
  have hm := hX (x : ℝ) hx'
  have hs : ((Finset.Icc x ⌊(x : ℝ) + C * Real.sqrt x * (Real.log x) ^ 2⌋₊).filter
      (fun n => 2 ≤ n ∧ ¬ n.Prime)) ⊆
      Finset.Icc x ⌊(x : ℝ) + C * Real.sqrt x * (Real.log x) ^ 2⌋₊ :=
    Finset.filter_subset _ _
  exact le_trans (by simpa using hm) (by simpa [weight] using mass_mono hs)

/-- A second route for the literal reading: eventual prime supply. -/
def PrimeWindowSupply : Prop :=
  ∃ C : ℝ, 0 < C ∧ ∀ᶠ x : ℕ in atTop,
    ∃ p ∈ Finset.Icc x ⌊(x : ℝ) + C * Real.sqrt x * (Real.log x) ^ 2⌋₊, p.Prime

theorem erdos_462_of_prime_supply (h : PrimeWindowSupply) : Erdos462 := by
  obtain ⟨C, hC, he⟩ := h
  refine ⟨C, 1, hC, by norm_num, ?_⟩
  filter_upwards [he] with x hx
  obtain ⟨p, hp, hprime⟩ := hx
  simpa [weight] using mass_ge_one_of_prime_mem hprime hp

end Erdos462GRH

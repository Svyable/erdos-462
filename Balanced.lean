import Solution

namespace Erdos462GRH
open Filter
open scoped BigOperators

theorem semiprime_minFac {p q : ℕ} (hp : p.Prime) (hq : q.Prime) (hqp : q ≤ p) :
    (p * q).minFac = q := by
  apply le_antisymm
  · exact Nat.minFac_le_of_dvd hq.two_le (dvd_mul_left q p)
  · apply (Nat.le_minFac.mpr ?_).resolve_left
    · have hp2 := hp.two_le
      have hq2 := hq.two_le
      nlinarith
    intro r hr hd
    rcases hr.dvd_mul.mp hd with hd | hd
    · rw [(Nat.prime_dvd_prime_iff_eq hr hp).mp hd]
      exact hqp
    · rw [(Nat.prime_dvd_prime_iff_eq hr hq).mp hd]

theorem semiprime_weight {p q : ℕ} (hp : p.Prime) (hq : q.Prime) (hqp : q ≤ p) :
    weight (p * q) = 1 / (p : ℝ) := by
  unfold weight
  rw [semiprime_minFac hp hq hqp, Nat.cast_mul]
  have hp0 : (p : ℝ) ≠ 0 := by exact_mod_cast hp.ne_zero
  have hq0 : (q : ℝ) ≠ 0 := by exact_mod_cast hq.ne_zero
  field_simp

noncomputable def compositeWindow (x C : ℝ) : Finset ℕ :=
  (Finset.Icc ⌈x⌉₊ ⌊x + C * Real.sqrt x * (Real.log x) ^ 2⌋₊).filter
    (fun n => 2 ≤ n ∧ ¬ n.Prime)

/-- Exact count-only frontier: distinct balanced semiprimes, not a multiset of pairs. -/
def BalancedCountSupply : Prop :=
  ∀ᶠ x : ℝ in atTop, ∃ S : Finset ℕ,
    (∀ n ∈ S, x < (n : ℝ) ∧ (n : ℝ) < x + 384 * Real.sqrt x * (Real.log x) ^ 2 ∧
      ∃ p q : ℕ, p.Prime ∧ q.Prime ∧ n = p * q ∧ q ≤ p ∧
        (p : ℝ) ≤ 3 * Real.sqrt x) ∧
    (14 / 3) * Real.sqrt x ≤ (S.card : ℝ)

/-- No analytic assumptions enter the finite conversion of distinct products to mass. -/
theorem composite_mass_of_balanced_count {x : ℝ} (hx : 0 < x) {S : Finset ℕ}
    (hS : ∀ n ∈ S, x < (n : ℝ) ∧ (n : ℝ) < x + 384 * Real.sqrt x * (Real.log x) ^ 2 ∧
      ∃ p q : ℕ, p.Prime ∧ q.Prime ∧ n = p * q ∧ q ≤ p ∧
        (p : ℝ) ≤ 3 * Real.sqrt x)
    (hc : (14 / 3) * Real.sqrt x ≤ (S.card : ℝ)) :
    14 / 9 ≤ ∑ n ∈ compositeWindow x 384, weight n := by
  have hsubset : S ⊆ compositeWindow x 384 := by
    intro n hn
    obtain ⟨hl, hu, p, q, hp, hq, rfl, hqp, hb⟩ := hS n hn
    have hp2 := hp.two_le
    have hq2 := hq.two_le
    have hn2 : 2 ≤ p * q := by nlinarith
    exact Finset.mem_filter.mpr ⟨Finset.mem_Icc.mpr
      ⟨Nat.ceil_le.mpr hl.le, (Nat.le_floor_iff' (by omega)).mpr hu.le⟩,
      hn2, Nat.not_prime_mul hp.ne_one hq.ne_one⟩
  apply le_trans (mass_of_count hx hc ?_) (mass_mono hsubset)
  intro n hn
  obtain ⟨_, _, p, q, hp, hq, rfl, hqp, hb⟩ := hS n hn
  rw [semiprime_weight hp hq hqp]
  exact one_div_le_one_div_of_le (by exact_mod_cast hp.pos) hb

theorem erdos_462_composites_of_balanced_count (h : BalancedCountSupply) :
    Erdos462Composites := by
  refine ⟨384, 14 / 9, by norm_num, by norm_num, ?_⟩
  filter_upwards [h, eventually_gt_atTop (0 : ℝ)] with x hx hx0
  obtain ⟨S, hS, hc⟩ := hx
  simpa [compositeWindow, weight] using composite_mass_of_balanced_count hx0 hS hc

theorem erdos_462_of_balanced_count (h : BalancedCountSupply) : Erdos462 :=
  erdos_462_of_composites (erdos_462_composites_of_balanced_count h)

end Erdos462GRH

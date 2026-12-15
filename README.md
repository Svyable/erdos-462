# Erdős 462 — finite reductions, not a solved conjecture

**Submission status: DRAFT / NOT READY.** The exact two conjecture propositions
are preserved in `Challenge.lean`. They are not theorem declarations with proof
holes. The previous conditional scaffold is available at
[the original commit](https://github.com/Svyable/erdos-462/tree/eb313f0de52c5a8c2bfe01f7647032b7e8b8f4b3);
its literature and archive claims are historical notes, not independently
validated in this pass. No RH proof is imported or asserted.

## First-principles proof map

* `Solution.lean`: nonnegative weights, finite mass monotonicity, prime weight
  one, a prime witness bound, count-to-mass, exact real-to-natural composite
  transport, and the alternative prime-window-supply reduction.
* `Balanced.lean`: least factor of a product of two ordered primes, exact
  reciprocal weight, distinct-product count-to-composite-mass, and both
  conjecture reductions from the count supply.
* `BalancedCountSupply` is the explicit upstream frontier: eventually at
  least (14/3)√x distinct balanced semiprimes in the window of length
  384√x(log x)^2 with larger factor at most 3√x. The assembly gives 14/9.
  It does not assume the mass bound as an input.
* `PrimeWindowSupply` is an independent, sufficient route for the literal
  reading, not a theorem about the existence of primes in those windows.

The arrows are implications in the direction of the original statements:
BalancedCountSupply → Erdos462Composites → Erdos462 and
PrimeWindowSupply → Erdos462. No proof status crosses the arrows backwards.
No RH, Selberg, or imported archive hypothesis is used in the bridge proofs.
An unconditional implication does not prove its antecedent.

## QA and Palomar gates

Run `lake build Challenge Solution Balanced`, `lake env lean Tests.lean`,
and `lake env lean Audit.lean | tee audit.log` followed by
`python3 scripts/audit.py audit.log` (use shell pipefail). The pinned
toolchain and Mathlib revision are unchanged. CI performs these checks on
push/PR, rejects proof escapes, exercises arithmetic and boundary cases,
and fails unless all twelve named declarations are audited with only
propext, Classical.choice, and Quot.sound. It uploads the audit trace.

Before any registry submission: establish the actual supply theorem, verify
the exact upstream statement/definition mapping, audit exact-head transitive
axioms and replay independently (Comparator where applicable), confirm
provenance, licenses and endorsement requirements, and retain the verified
public commit SHA. The draft metadata is not a registration claim.

Prior-art and analytic obligations from the earlier scaffold remain available
at the original commit and in HENRIKSSON.md. No new external literature
search was performed; no novelty is claimed.

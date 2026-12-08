# Henriksson's Lean project — inspection record (Burner 3GR-P462, 2026-12-08)

Source inspected firsthand: downloaded `Erdos-462-Lean-project-3.zip`
(md5 `5d2e2c0c205e0ac0b6c3d80efb51ac81`) from Zenodo record **24422158**,
v3 (published 21 Nov 2026; first version 06:27 UTC, third 15:59 UTC).
Also on Hexagon as `2611.00808`. An earlier Zenodo record **24414763**
("Balanced semiprimes…", v2) is the same work at an earlier version;
24422158 v3 is current. The zip was unpacked to `/tmp/462/henriksson`
(35 files, 3,526 lines of Lean incl. audit/replay scripts).

## 1. What the paper proves (maths, refereed)

Adam Henriksson, "A solution to the composite form of Erdős problem 462
under the Riemann hypothesis", Zenodo 24422158 v3.

- **Theorem 1.1 (explicit):** for every real `x ≥ 9.6·10³⁷`, the open interval
  `(x, x + 384√x (log x)²)` contains at least `(14/3)√x` distinct products
  of two primes of size comparable to `√x`; these alone contribute at
  least `14/9` to `∑ p(n)/n` (`p(n)` = least prime factor).
- **Theorem 1.2:** for every fixed `C > 0`, the composite sum in a window
  of length `C√x (log x)²` is bounded above unconditionally
  (`≤ 20 + 2595840·C`) and bounded away from zero under RH; plus the
  wider-window Appendix A result (`C = 98304`, from `x ≥ 10⁴²`, count
  `≥ 1024√x`, weight `≥ 1024/3`, via Cully-Hugill–Dudek).
- **Referee verdict** (erdosproblemaday, "four answers… two refereed"):
  **VERIFIED** (filed as partial + conditional on RH). "We checked that
  page line by line… recomputed every constant… found nothing wrong."
  Two small points: Lemma 3.1 states proportion `1/2500` where its proof
  gives `1/320` (proof is stronger, harmless); Siebert's 1976 paper is
  paywalled and could not be read by the referee — see §4 below.
- **One input:** Chirre–Hagen Theorem 3 (see §3). The paper is one page of
  deduction from it ("Theorem 1.1 needs one input").

## 2. What the Lean project verifies (exactly)

Toolchain: Lean **v4.33.1** (NOT v4.35.0-rc2 — a port step is needed),
Mathlib rev `0df444a360eaa60ab8c11dca51a86af692955474`. 25 project modules
(`Erdos462/*.lean`, namespace `Erdos462RH`), `Erdos462.lean` root.

**Zero `sorry` / `admit` in proof code** (grep over the extracted zip:
the only matches are the words "axiom" in `Audit.lean`/`ReplayProofs.lean`,
which are the audit scripts themselves, plus prose). Every headline
theorem depends only on the three standard axioms (`propext`,
`Classical.choice`, `Quot.sound`), checked by `Audit.lean`
(`audit462` on ~120 named declarations) and by `ReplayProofs.lean`
(fresh-kernel replay).

**Referee's build:** "The Lean proof built on our machine (Lean 4.33.1,
pinned Mathlib release, 3,193 jobs, no errors or warnings). The author's
replay script… re-checked 54,397 declarations in a fresh environment.
Lean's leanchecker re-checked the 25 project modules, and every headline
theorem depends only on the three standard axioms."

**What is verified, declaration by declaration** (`Erdos462/Statement.lean`,
the paper-facing file):

| Lean declaration | Maths | Analytic input (hypothesis) |
|---|---|---|
| `theorem_1_1` | Thm 1.1: count `(14/3)√x` + weight `≥ 14/9`, `x ≥ 9.6·10³⁷` | Chirre–Hagen Thm 3 (`SelbergBound`) |
| `composite_sum_384` | composite sum `≥ 14/9` at `C = 384` | Chirre–Hagen Thm 3 |
| `cully_dudek_wide_interval` | Appendix A wide interval | Cully-Hugill–Dudek Thm 1 |
| `erdos_462_composites` / `erdos_462_as_printed` | ∃ `C, c > 0`, sum `≥ c` eventually | either mean-square estimate |
| `theorem_1_2_lower` (`PrimeAsymptotic.lean:66`) | Thm 1.2 lower, every fixed `C` | Cully-Hugill–Dudek Thm 1 + Siebert + PNT |
| `theorem_1_2_upper` (`UpperAsymptotic.lean:129`) | Thm 1.2 upper `20 + 2595840C` | Siebert + Chebyshev upper bound (Mathlib) |
| `fixed_length_supply` (`FixedLower.lean`) | Lemma 3.1, individual scale | finite sieve bound + two prime counts |
| `explicit_bounds_of_psi` / `target_of_rh_psi` (`PrimePowers.lean:431-445`) | Thm 1.1 via the `Jψ` route | `RiemannHypothesis → PsiAtFactors` (hypothesis, NOT proved) |

**The deduction chain inside the project** (so a future burner knows what
to vendor, not re-prove):

- `Problem.lean`: defs (`width`, `window`, `weight`, `Composite`,
  `Balanced`, `SelbergBound`, `Jtheta`, `Catalog` = the formal-conjectures
  statement). `SelbergBound` is the Chirre–Hagen conclusion as a `Prop`.
- `FromSelberg.lean` (36 theorems): `delta N = 512(log N)²/N`,
  `delta_range`, `simplified_selberg`, `twoScale_of_selberg`
  (`SelbergBound → TwoScaleBound`: the `Jθ` bound at the two scales
  `Y ∈ {2N, 2N/3}`), `overlap_of_selberg` (good-starts measure `≥ 7N/24`),
  `strict_count_of_selberg`, `composite_mass_of_selberg`,
  `balanced_of_selberg`, `composite_of_selberg`, `catalog_of_selberg`.
- `Moments.lean` / `PrimeWindows.lean` / `Geometry.lean` / `Reciprocal.lean`:
  bad-starts measure via Chebyshev/Markov from the mean-square bound;
  change of variables `t ↔ x/t` (the "counts up to 4×" step in the referee
  summary); incidence bounds.
- `PrimePowers.lean` (21 theorems): the `Jψ → Jθ` passage
  (`Jtheta_le_Jpsi`, `Dpt_le`, `Jtheta_le_223` — the 2.2258 → 2.23 step),
  `PsiAtFactors` (the `Jψ` bound at the two factor scales),
  `twoScale_of_psi`, `explicit_bounds_of_selberg/psi/twoScale`.
  Parts adapt `sthubbar/lean-lab-preprints` `LeanLab/ChirreHagen2025/ThetaPsi.lean`
  rev `74c2d1a` (Apache 2.0; see `THIRD_PARTY.md`, `LICENSE-LeanLab.txt`).
- `SecondInput.lean`: the Cully-Hugill–Dudek route (`CullyDudekBound`,
  `explicit_bounds_of_cully_dudek`).
- `Siebert.lean` / `SieveWeights.lean` / `SieveMoment.lean` /
  `WindowMoment.lean` / `MixedBands.lean` / `MixedCount.lean` /
  `FixedLower.lean` / `PrimeAsymptotic.lean`: Theorem 1.2 lower (Lemma 3.1
  fixed-length supply, dyadic prime counts from PNT).
- `UpperBand.lean` / `UpperMoment.lean` / `UpperWeights.lean` /
  `UpperSum.lean` / `UpperAsymptotic.lean`: Theorem 1.2 upper.
- `Weights.lean`: `minFac_pair` (`(p*q).minFac = q` for `q ≤ p` prime),
  `weight_pair` (`weight (p*q) = 1/p`), `balanced_weight`
  (`1/(3√x) ≤ weight n` for balanced `n`).

## 3. What the Lean project does NOT do (the remaining work)

The analytic inputs enter **as hypotheses**. From `Statement.lean`'s header:
"The theorems below are implications from the stated mean-square estimate…
That implication [RH → Chirre–Hagen] is not formalized here."
Concretely, NOT in the project:

1. **RH → Chirre–Hagen Theorem 3.** `SelbergBound` is assumed. Its proof
   (Chirre–Hagen §§2–4: explicit formula for ψ, zero-sum bounds,
   Saffari–Vaughan averaging, Perron/Plancherel ψ→θ passage) is the main
   remaining formalization gap (GAP 1 in `Solution.lean`). Note the project
   DOES formalize the *internal* `Jψ → Jθ` passage at the two factor
   scales (`Jtheta_le_223`), but that starts from the `Jψ` bound
   (`PsiAtFactors` / Theorem 2, constant 2.2258) as a hypothesis — the
   `Jψ` bound itself, i.e. Theorem 2, is also not proved in the project.
   The closest the project comes is `target_of_rh_psi`:
   `(RiemannHypothesis → PsiAtFactors) → ConditionalTarget` — the
   RH→`PsiAtFactors` implication is again a hypothesis.
2. **RH → Cully-Hugill–Dudek Theorem 1.** Same status, second input.
3. **Siebert's estimate.** `SiebertBound` (additive-shift prime-pair bound,
   Siebert 1976, p. 327) is a hypothesis. Referee caveat: they could not
   read Siebert's paywalled paper; "If his theorem counts only pairs with
   `p + d ≤ y`, the Lean hypothesis, taken from Ramaré's database of
   explicit estimates, is slightly stronger than what was published; the
   paper's proof needs only the weaker form." So the vendored hypothesis
   should be re-checked against Siebert p. 327 / Ramaré's database before
   it is relied on — or the weaker form substituted.
4. **The prime number theorem.** `PrimeNumberTheorem` is a *defined*
   hypothesis (`PrimeAsymptotic.lean:9-11`, `π(y) log y / y → 1`), used via
   `dyadic_counts_of_pnt` for Theorem 1.2 lower. It is not proved from
   Mathlib in the project. (Mathlib's own PNT status in the checked
   checkout is recorded in README §6; either way Henriksson does not
   discharge it.)
5. **Port to v4.35.0-rc2.** His pin is Lean 4.33.1 / Mathlib
   `0df444a3`. Our scaffold pins v4.35.0-rc2 / Mathlib `06535612`.
   Vendoring requires a toolchain port (expected to be small: the code
   uses only stable Mathlib APIs — `Chebyshev.theta/psi`, interval
   integrals, `Finset` sums — but it must be attempted, not assumed).

## 4. The exact Chirre–Hagen input (verified against the published paper)

Chirre & Hagen, "On Goldbach numbers in short intervals", Res. Number
Theory 12 (2026), art. 82, DOI 10.1007/s40993-026-00767-6
(arXiv:2512.23534).

- **Theorem 3** (§4): "Assume RH. Then, for `x ≥ 10¹³` and
  `δ ∈ (0, 10⁻¹³]` we have `Jθ(x,δ) ≤ 2.5571 · δ · log²(2.0001/δ) · x²`."
  Henriksson's `SelbergBound` is this statement verbatim
  (`25571/10000 = 2.5571`, `20001/10000 = 2.0001`, `Y ≥ 10¹³`,
  `0 < d ≤ 1/10¹³`). The referee: "Chirre–Hagen's Theorem 3 …
  match[es] exactly" (quantifier by quantifier).
- **Theorem 2** (§3): the `Jψ` bound `Jψ(X,δ) ≤ 2.2258 · δ ·
  log²(2.0001/δ) · X²` (constant 2.2258 appears at the end of §3 as
  `C(κ,λ,η)/(κ²−1) = 2.22571…`; Henriksson's `Jtheta_le_223`
  takes it as hypothesis `h2`). I verified the constant and its use,
  not a full re-read of Theorem 2's statement text.
- **Theorem 1:** under RH, a Goldbach number in `(x, x + 123 log²x]`
  for all `x ≥ 2` — context only; not needed for 462.
- **Cully-Hugill–Dudek Theorem 1** (J. Aust. Math. Soc. 117 (2024), 1–15):
  under RH, `Jθ(x,δ) < 202·δ·x²·log²x` for `x ≥ 10⁸`, `δ ∈ (0, 10⁻⁸]`
  (Henriksson's `CullyDudekBound`, `SecondInput.lean:15`).

## 5. The other three Nov 2026 claims (for completeness, not to be duplicated)

- **Mori** (Zenodo 24210937, 14 Nov): smoothed explicit formula in both
  variables; `C ≥ C₀` effective but not computed; NOT formalized; not
  refereed by erdosproblemaday (separate Claude read saw no error).
- **lixiang90** (GitHub `jsp-375-selberg-semiprimes`, 20 Nov): Selberg mean
  square on a grid of factor intervals, "with a Lean derivation from RH
  that we did not build" (erdosproblemaday). Not refereed. Its Lean
  derivation was not inspected here — a future burner could check whether
  it covers GAP 1, but it is an unbuilt, unrefereed Justin Sun Prize
  submission; do not assume it works.
- **Martins** (Zenodo 24431352, 22 Nov): the strongest maths (Thm 1.5:
  `|SC(x) − 4C| ≤ K′√C` under RH; Thm 1.6: Zhang's conjecture under pair
  correlation). Refereed: mathematics sound, verdict PARTIAL (filed as
  solved). **Its Lean file is uncompiled with 19 `sorry`s**, among them
  every lemma carrying the main theorems — it is not a formal proof. Do
  not use it as a formalization base. One slip found by the referee:
  Prop. 5.5 needs `ε ≤ 1/24` but allows `ε ≤ 1/8` (constant 61 → ~74);
  Thms 1.5/1.6 unaffected.
- Priority note (erdosproblemaday): "neither is first" — Mori (14 Nov) is
  the first they found; Henriksson filed 21 Nov. No priority is claimed
  for anyone in this scaffold.

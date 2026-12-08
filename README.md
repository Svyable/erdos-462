# Erdős 462 — GRH-conditional formalization scaffold

Burner: 3GR-P462 · Date: 2026-12-08 · No repo, no PR, no push, no submissions.
Toolchain: `leanprover/lean4:v4.35.0-rc2`. No full `lake build` was run
(this cell kills long builds; prior burners died on SIGTERM) — only targeted
single-file elaboration (see §5).

## 0. Honest framing (read first)

**This is a formalization race, not a new theorem. NOT NOVEL as a
mathematical result.** The RH-conditional composite reading of Erdős 462 was
claimed four times in eight days in November 2026 (Mori 14 Nov, lixiang90
20 Nov, Henriksson 21 Nov, Martins 22 Nov); erdosproblemaday refereed two
of them and both hold (Henriksson VERIFIED, Martins PARTIAL — mathematics
sound in both). The remaining value is a **completed, sorry-free Lean
formalization** — and Henriksson already Lean-verified the computational
half of it. No novelty as a result is claimed anywhere in this scaffold.

## 1. Problem statement (one line)

Let `p(n)` be the least prime factor of `n`. Is there `C > 0` such that
`∑_{x ≤ n ≤ x + C√x (log x)²} p(n)/n ≫ 1` for all large `x`?
(Erdős–Graham 1980, p. 92.)

**Two readings** (Tao's point, Sep 2025, via Henriksson/Zhang/Martins):
- *Literal* (all integers, as in formal-conjectures `erdos_462`): trivial
  under RH — a prime in the window contributes 1 on its own, and RH puts a
  prime in every `[x, x + (22/25)√x log x]` (Carneiro–Milinovich–
  Soundararajan 2019). Classical; not the substantive problem.
- *Composite-only* (Zhang arXiv:2608.24930): the reading matching the
  Erdős–Graham asymptotic `∑_{n<x, composite} p(n)/n ~ c√x/(log x)²`.
  Only products of two primes near `√x` matter; Zhang showed the windows
  carry `4C` on average. This is what the four Nov 2026 preprints prove
  (under RH), and what this scaffold targets. The literal statement follows
  from it (prime terms are nonnegative).

**Status:** open unconditionally (best unconditional prime windows are
`~x^0.525`, Baker–Harman–Pintz — far too long). Under RH: answered
(4×, two refereed). Under the now-machine-verified Lean RH archive: the
conditional results become unconditional *as mathematics* — the remaining
work is purely the Lean formalization.

## 2. What Henriksson already did (so we do NOT duplicate it)

Full inspection record: **HENRIKSSON.md**. Short version:

- **Paper:** Henriksson, Zenodo **24422158 v3** (21 Nov 2026; Hexagon
  2611.00808). Thm 1.1: for every real `x ≥ 9.6·10³⁷`, `(x, x + 384√x
  (log x)²)` contains at least `(14/3)√x` balanced semiprimes `pq`
  (`√x/2 < q < √x < p < 3√x`), contributing `≥ 14/9` to the sum.
  Thm 1.2: every fixed `C` works (lower bound via Cully-Hugill–Dudek +
  Siebert + PNT; unconditional upper bound `20 + 2595840C`).
  Refereed **VERIFIED** by erdosproblemaday (checked line by line,
  constants recomputed, nothing wrong; two small caveats in HENRIKSSON.md §1).
- **Lean project** (in the Zenodo record, `Erdos-462-Lean-project-3.zip`,
  md5 `5d2e2c0c205e0ac0b6c3d80efb51ac81`; inspected firsthand from the
  extracted zip): 25 modules, namespace `Erdos462RH`, Lean **4.33.1**,
  Mathlib rev `0df444a3`. **Zero `sorry`/`admit` in proof code**; every
  headline theorem depends only on `propext`, `Classical.choice`,
  `Quot.sound` (checked by `Audit.lean` over ~120 declarations and by
  `ReplayProofs.lean`, fresh-kernel replay). Referee rebuilt it:
  3,193 jobs, no errors or warnings; replay re-checked 54,397 declarations.
- **What it verifies:** the *entire deduction* from the Chirre–Hagen
  mean-square estimate to the 462 bound — `theorem_1_1`,
  `composite_sum_384`, `cully_dudek_wide_interval`,
  `erdos_462_composites`, `erdos_462_as_printed`, `theorem_1_2_lower`,
  `theorem_1_2_upper`, `fixed_length_supply` — via `twoScale_of_selberg`
  → good-starts measure `≥ 7N/24` → strict count + mass. It also
  formalizes the internal `Jψ → Jθ` passage at the two factor scales
  (`Jtheta_le_223`, 2.2258 → 2.23), adapted in part from LeanLab's
  `ThetaPsi.lean` (Apache 2.0, credited in `THIRD_PARTY.md`).
- **What it does NOT do:** the analytic inputs enter **as hypotheses** —
  Chirre–Hagen Thm 3 (`SelbergBound`), Cully-Hugill–Dudek Thm 1,
  Siebert's prime-pair bound, and the PNT are all assumed, not proved.
  "That implication [RH → Chirre–Hagen] is not formalized here"
  (`Statement.lean` header). The RH→`PsiAtFactors` step is likewise a
  hypothesis (`target_of_rh_psi`).

## 3. What is scaffolded here

`~/workspace/erdos-cook/grh-conditional/erdos-462/`:

| File | Contents |
|---|---|
| `Challenge.lean` | Unconditional statements only: `Erdos462` (printed form, = formal-conjectures `erdos_462`), `Erdos462Composites` (composite form); `erdos_462` / `erdos_462_composites` as sorry-marked TODOs. Proves nothing. |
| `Solution.lean` | Skeleton chain: `Jtheta` + `SelbergBound` defs (Henriksson's form) → GAP 1 `chirre_hagen_of_rh` (sorry) → GAP 2 `explicit_bounds_of_selberg` (sorry, = Henriksson's verified deduction, to vendor/port) → **Lean-checked `mass_of_count`** (§5) → `composite_sum_384_of_bounds` (sorry) → chaining lemmas (proved modulo the sorries) → `erdos_462_unconditional (hRH : RiemannHypothesis)` — RH as an EXPLICIT hypothesis, never faked as proved. |
| `HENRIKSSON.md` | Firsthand inspection record of Henriksson's project + the other three claims. |
| `formalization.yaml` | Draft Palomar-style entry (do not submit). Sorry inventory in-file. |
| `lakefile.toml` / `lean-toolchain` | Project `erdos462-grh`, Lean v4.35.0-rc2, Mathlib rev `06535612` (the rev with a prebuilt cache on this VM — see §5). |
| `README.md` | This file. |

## 4. What was proved (Lean-checked) vs scaffolded

- **Proved (Lean-checked, §5):** exactly one lemma, `mass_of_count`
  (`Solution.lean`): the abstract count-to-mass step — a set `S` with
  `|S| ≥ (14/3)√x` and every weight `≥ 1/(3√x)` has total weight `≥ 14/9`.
  Abstract form of Henriksson's `interior_mass_of_twoScale`.
- **Proved modulo the sorry TODOs:** the chaining lemmas
  `erdos_462_composites_of_selberg` and `erdos_462_unconditional` — the
  chaining itself is real Lean, but it bottoms out in the two GAP sorries,
  so it proves nothing unconditional yet. Stated as such in the file.
- **Scaffolded (sorry, not proved):** `chirre_hagen_of_rh` (GAP 1),
  `explicit_bounds_of_selberg` (GAP 2), `composite_sum_384_of_bounds`,
  the `erdos_462_of_selberg` transport step, and both `Challenge.lean`
  theorems. **Total sorries: 6** (2 in Challenge, 4 in Solution).

## 5. The Lean check (honest account)

- **No `lake build`, no `lake exe cache get`.** A full build is
  SIGTERM-killed on this cell, and fetching/building Mathlib from scratch
  was not attempted.
- **What was done instead:** targeted single-file elaboration with the
  stock `lean` binary from the v4.35.0-rc2 toolchain, with `LEAN_PATH`
  pointed at a sibling project's **prebuilt** Mathlib cache
  (`~/workspace/erdos-cook/erdos-514/.lake/packages/*/​.lake/build/lib/lean`,
  Mathlib rev `06535612`, same toolchain — read-only use, nothing in that
  project was modified). The file `mass_of_count` (identical proof text to
  `Solution.lean`) was elaborated standalone against
  `Mathlib.NumberTheory.Chebyshev` + `Mathlib.Data.Real.Sqrt`.
- **Result: PASSED.** The standalone `mass_test.lean` (proof text identical
  to `mass_of_count` in `Solution.lean`) elaborated with exit code 0 and no
  errors. The only output was a deprecation warning:
  `Mathlib.Data.Real.Sqrt` is deprecated, use
  `Mathlib.Analysis.Real.Sqrt` instead (import-path warning only; the
  proof itself is clean). Wall time 57m11s (almost all of it Lean loading
  the prebuilt Mathlib oleans on this loaded cell: user 4.8s, sys 1m45s).
  `mass_of_count` is therefore genuinely Lean-checked on toolchain
  v4.35.0-rc2 against Mathlib rev `06535612`. Note the check covered the
  lemma in isolation, not the whole `Solution.lean` file (which contains
  sorries and imports full `Mathlib`).
- **What was NOT Lean-checked:** `Challenge.lean` and the rest of
  `Solution.lean` (they import full `Mathlib` and contain sorries; they
  were written to be elaborated, not verified, on a machine that can build
  the project). The `lakefile.toml` Mathlib rev matches the cache used for
  the check, so a future `lake exe cache get` + `lake build` on a bigger
  machine should reproduce the environment.
- **Pure-core attempt (failed, honestly recorded):** a no-import Lean file
  was tried first — `Nat.Prime` and `Nat.minFac` do not exist in Lean core
  in this toolchain (unknown constants without Mathlib/Batteries), so no
  prime-number lemma can be elaborated without Mathlib. The Mathlib-cache
  route above was the fallback that made the check possible.

## 6. Mathlib inventory (checked by grep in the prebuilt checkout)

Checkout: sibling 514 project's Mathlib, rev
`065356127b1dc0016f66b7283ce0ce2c4055aa55`
(`~/workspace/erdos-cook/erdos-514/.lake/packages/mathlib`). Line numbers
are in that checkout.

| Needed ingredient | Status | Evidence |
|---|---|---|
| `Chebyshev.theta`, `Chebyshev.psi` | EXISTS | `Mathlib/NumberTheory/Chebyshev.lean:80` (`theta`), `psi` def nearby; `theta_le_psi` (:404), `psi_sub_theta_le_psi_add_psi_add_psi` (:584), Chebyshev upper bounds `theta_le_log4_mul_x` (:194), `psi_le_const_mul_self` (:456) |
| `RiemannHypothesis` (ζ) | EXISTS | `Mathlib/NumberTheory/LSeries/RiemannZeta.lean:185` |
| `riemannZeta`, log-derivative identities | EXISTS (partial) | `RiemannZeta.lean:121` (`riemannZeta`), `RiemannZetaLogDeriv.lean:32` (`logDeriv_riemannZeta_one_sub`) — functional-equation side only |
| Prime number theorem (π(x) ~ x/log x) | NOT FOUND as a named theorem in this checkout | grep for `primeNumberTheorem` / `PrimeNumberTheorem` over `Mathlib/` returns no theorem; `PrimeCounting.lean` has only `tendsto_primeCounting` (π → ∞, :101) and Chebyshev bounds. Henriksson takes PNT as a hypothesis (`PrimeNumberTheorem` def, `PrimeAsymptotic.lean:9-11`) — do not cite a Mathlib PNT file:line without re-checking a newer Mathlib. |
| Explicit formula for ψ in terms of ζ-zeros | MISSING | No `explicitFormula` / explicit-formula declaration found in `Mathlib/`; the zero-sum over `riemannZeta` zeros needed by Chirre–Hagen §3 is not formalized. (The Alpöge RH archive proves zero *location*; it does not supply the explicit formula either.) |
| Perron's formula | MISSING | No Perron-formula declaration found in `Mathlib/`. Needed for Chirre–Hagen §4 (4.2). |
| Selberg mean-square `Jθ` / `Jψ` bounds | MISSING | No `Jtheta`/`Jpsi`/mean-square declaration in `Mathlib/` (grep: zero hits). Henriksson defines them himself (`Jtheta` in `Problem.lean`, `Jpsi` in `PrimePowers.lean:14`). |
| Mean-value theorem for Dirichlet series (`ζ'/ζ` L² bound, Chirre–Hagen Lemma 2.3) | MISSING | No such mean-value estimate in `Mathlib/` (the `ζ'/ζ` bound `|ζ'/ζ(σ+it)| ≤ 4 log|t|`, Lemma 2.1, is also not in Mathlib). |
| Saffari–Vaughan averaging | MISSING | No such identity in `Mathlib/`. |
| Selberg sieve (general machinery) | EXISTS (partial) | `Mathlib/NumberTheory/SelbergSieve.lean`: `BoundingSieve` / `SelbergSieve` structures (:77), `lambdaSquared` (:236), `siftedSum_le_mainSum_errSum_of_upperMoebius` (:216). Upper-bound sieve only; it does NOT contain Siebert's additive-shift prime-pair estimate (Henriksson's `SiebertBound`, constant 16·twin-product) or the fixed-length supply Lemma 3.1. |
| Siebert additive-shift bound | MISSING | No Siebert declaration in `Mathlib/`. |
| `Nat.minFac`, `Nat.Prime`, prime-pair lemmas | EXISTS | Used by Henriksson's `Weights.lean` (`minFac_pair`, `weight_pair`, `Nat.not_prime_mul`); `minFac` lemmas in `Mathlib/Data/Nat/Prime/Basic.lean`. |
| Interval integrals, measure of bad sets | EXISTS | Used throughout Henriksson (`MeasureTheory.Integral.IntervalIntegral`, `volume.real`); no new Mathlib needed for the assembly half. |

## 7. Exact remaining gaps (with sources)

- **GAP 1 — RH → Chirre–Hagen Theorem 3** (`chirre_hagen_of_rh`).
  The main gap. Sources: Chirre–Hagen §§2–4 (Res. Number Theory 12
  (2026), art. 82). Sub-steps: (a) Thm 2, the `Jψ` bound (constant
  2.2258) — explicit formula for ψ + Lemma 2.2 zero sums + Lemma 2.3
  `ζ'/ζ` mean-square + Saffari–Vaughan averaging (§3); (b) §4 ψ→θ
  passage — Perron (4.2) + Plancherel + the `F(t)` L² estimates (4.5)–
  (4.9), incl. the computational integral bound `∫_{1/2}^{10⁴}
  |ζ'/ζ(1+it) + 1/it|² dt ≤ 8400` (§4.2.1, "computational methods" —
  needs a verified numerics step). Every analytic input in (a)/(b) is
  MISSING from Mathlib (§6). The RH import only supplies the
  zero-location input; the explicit-formula machinery must be built.
  Note: Hubbard's LeanLab `ThetaPsi.lean` (used by Henriksson) already
  formalizes *pieces* of the ψ/θ comparison — check it before building
  from zero. Also check lixiang90's unbuilt Lean derivation (GitHub
  `jsp-375-selberg-semiprimes`) — it claims an RH→Selberg derivation,
  unbuilt and unrefereed; do not assume it works.
- **GAP 2 — SelbergBound → ExplicitBounds** (`explicit_bounds_of_selberg`).
  Already Lean-verified by Henriksson — **vendor/port, do not redo**.
  Work: copy his 25 modules (or the `FromSelberg` + `PrimePowers` +
  `Weights` + `Statement` core) under this namespace, port Lean 4.33.1 →
  v4.35.0-rc2 / Mathlib `0df444a3` → `06535612`, re-run `lake build` +
  `Audit.lean` + `ReplayProofs.lean` on a machine that can build it.
  Two referee caveats to carry over: (i) Siebert hypothesis slightly
  stronger than published (Ramaré database vs Siebert p. 327 — verify
  against the paper or substitute the weaker form); (ii) Lemma 3.1
  proportion `1/2500` vs proved `1/320` (harmless, proof stronger).
- **GAP 3 — Cully-Hugill–Dudek Thm 1 from RH** (only needed for the
  Thm 1.2 / wide-interval leg, not for Thm 1.1). Same machinery as GAP 1
  (Selberg moment formula for `ζ'/ζ`). Source: Cully-Hugill–Dudek,
  J. Aust. Math. Soc. 117 (2024), Thm 1.
- **GAP 4 — Siebert's bound** (only needed for Thm 1.2). Source:
  Siebert 1976, p. 327. Needs the twin-prime-constant product
  normalization (`finite_of_siebert` in Henriksson's `Siebert.lean`).
- **GAP 5 — PNT as a Mathlib theorem** (only needed for Thm 1.2 lower,
  via `dyadic_counts_of_pnt`). Either locate the PNT in current Mathlib
  (not found in the checked checkout — re-check before claiming it is
  missing) or keep it as a hypothesis as Henriksson does.
- **GAP 6 — grh-lean dependency.** The final step
  (`erdos_462_unconditional` with `hRH` discharged by the proved
  `riemannHypothesis`) needs the project to depend on `lsernau/grh-lean`
  (or a vendored copy of `grh-compact/src/Main.lean` + its Mathlib pin
  `56a00585`, toolchain v4.35.0 — note the pin differs from this
  scaffold's Mathlib `06535612`; alignment work needed). Do NOT claim
  the entry is unconditional until that dependency builds and the
  hypothesis is replaced by the proved term.

## 8. First certifiable lemma

**`mass_of_count`** (`Solution.lean`): if `0 < x`, `(14/3)·√x ≤ |S|`,
and every `n ∈ S` has `(n.minFac)/n ≥ 1/(3√x)`, then
`14/9 ≤ ∑ n ∈ S, (n.minFac)/n`. Pure `Finset` + real arithmetic; needs
only `Chebyshev`-adjacent Mathlib (`Real.sqrt_pos`, `Finset.sum_le_sum`).
Lean-checked per §5 (exit 0, 57m11s wall, only a deprecation warning on
the import path). It is the
smallest self-contained piece of the assembly that Lean can certify now
without any analytic input: its hypotheses are exactly what Henriksson's
`strict_count_of_twoScale` (count) and `balanced_weight` (weight) supply.

## 9. Prior art / non-novelty record

- Mori (Zenodo 24210937, 14 Nov 2026) — first found; explicit formula;
  not formalized; not refereed (separate Claude read: no error).
- lixiang90 (GitHub `jsp-375-selberg-semiprimes`, 20 Nov) — Selberg mean
  square + unbuilt Lean derivation from RH; not refereed.
- Henriksson (Zenodo 24422158 v3, 21 Nov) — refereed VERIFIED.
- Martins (Zenodo 24431352, 22 Nov) — refereed PARTIAL, maths sound;
  strongest asymptotic (`4C ± O(√C)`); Lean file uncompiled, 19 sorries.
- Literal reading: classical under RH (Carneiro–Milinovich–Soundararajan
  2019). Zhang (arXiv:2608.24930, Aug 2026) did the composite mean `4C`.
- Unconditional: open; best prime windows `~x^0.525` (Baker–Harman–Pintz).
- The RH archive itself (Alpöge Nov 20, 2026; lsernau/grh-lean compact)
  is machine-verified, no human end-to-end read; the 462 formalization
  inherits that caveat (see `../PHASE1-IMPORT.md`).

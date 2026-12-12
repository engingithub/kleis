# POT Book — External Factual Audit (2026-08-16)

Audited: Chapters 1–5 (pages 9–100 of current PDF).
Chapters 6+ are placeholders — nothing to check.

Overall: the book is in much better epistemic shape than the early drafts,
but several real factual, mathematical, and internal-consistency errors remain.
Fix HIGH items before starting Chapter 6; MEDIUM items in a second pass.

---

## HIGH Severity

### H1. Chapter 2 — Internal contradiction in lensing calculation

Earlier derivation:
- α_POT = 4v²/c², α_SIS = 2πv²/c², ratio = π/2
- For v = 220 km/s: ~0.44″ vs ~0.70″ (correct)

But later, for v = 200 km/s, the manuscript uses α_POT = **8**v²/c², gives
1.19″ vs 1.37″, and calls π/2 a "fifteen-percent effect." These cannot all
be true. Using the book's own formulas: ~0.37″ POT and ~0.58″ SIS at
200 km/s.

**Fix**: Reconcile the numerical example with the derived formula. Either
the formula or the numerical paragraph is wrong.

### H2. Chapter 2 — Tully–Fisher overstates "admissibility alone"

The derivation explicitly requires `r_c ∝ v²` (core-scaling), which the
manuscript itself calls "the only step that requires a new physical input."
The formal theorem lists `core_scales` among axioms. So M_b ∝ v⁴ is a
theorem of admissibility **plus** core-scaling, not of admissibility alone.

Also: equating potentials gives `A/r_c = B·ln(r_c/r_0)`, not `r_c = A/B`.
The `A/B` arises from equating **radial force** terms `A/r² = B/r`.

### H3. Chapter 3 — Q_I / Q_R notation swapped relative to Chapter 2

Chapter 2 assigns one convention for the inner/Newtonian and
outer/logarithmic channels. Chapter 3 says Q_R produces the logarithmic
channel and Q_I the Newtonian/tunneling channel. Pick one convention and
make it canonical across all chapters.

### H4. Chapter 3 — Gravitational vs inertial mass contradiction

The text says the negative term makes "gravitational mass slightly less
than inertial mass," then immediately says the equivalence principle is
preserved because the contribution affects both equally. Both claims cannot
simultaneously be intended.

Also: "gravitational mass, which is what a scale measures" is too loose.
A laboratory scale measures support force/weight in a gravitational field.

### H5. Chapter 3 — Klein-paradox argument does not establish |v_I| < c

The manuscript claims that when a barrier exceeds 2mc², pair creation takes
over, therefore imaginary tunneling velocity must remain subluminal,
guaranteeing positive gravitational mass. The standard pair-production
threshold does not by itself bound a WKB-defined imaginary "velocity."

**Fix**: Make this an explicit POT/model assumption, or remove the claim
that it follows from "established QFT self-limiting physics."

### H6. Chapter 3 — Three v_I constructions claimed numerically identical

WKB imaginary momentum, instanton derivative, and Josephson transport
velocity all have velocity dimensions, but dimensional agreement is not
physical equivalence. If the Kleis proof derives equality because bridge
axioms identify these quantities, say so explicitly.

### H7. Chapter 4 — Faddeev–Popov / Gribov explanation factually wrong

The chapter says FP introduces a determinant that "adjusts the weight to
account for the Gribov copies." Gribov's result is almost the opposite:
standard FP does **not** globally eliminate gauge ambiguity. Gribov's
original paper explicitly states that the divergence condition does not
uniquely fix the gauge.

**Fix**: FP handles local gauge redundancy perturbatively; the Gribov
ambiguity is a residual/global problem beyond naive FP gauge fixing.

### H8. Chapters 4 & 5 — Transversality conflated with Π(0) = 0

The text presents Slavnov–Taylor/Ward transversality (`q_μ Π^μν = 0`) as
implying the scalar vacuum-polarization function satisfies Π(0) = 0. But
from `Π^μν = (q_μ q_ν − q² g_μν) Π(q²)`, transversality follows regardless
of scalar Π(0). In on-shell QED, Π_R(0) = 0 is a renormalization condition.

The convergent integral's pointwise zero at ρ = 0 is a legitimate property
of the normalized POT representative, but the book should not call that
"the Ward identity."

### H9. Chapters 4/5 — "Non-Abelian structure forces beta-function sign"

The manuscript prints `β₀ = (11/3)C_A − (4/3)T_F n_f` but later says the
sign is forced by non-Abelian structure. Sufficient matter content can flip
the sign. For QCD with physical n_f the gauge contribution dominates. Say:
"for QCD with the physically relevant number of light flavors."

### H10. Chapter 5 — Ending contradicts its own epistemic disclaimer

The "Three Levels of Claim" section correctly scopes the result to one-loop
ϕ⁴, QED, and Yang–Mills. But the closing pages say categorically: "The
divergences were never in the theory," "Renormalization was never a
post-processing repair," "The theory never needed it," "There is nothing
to renormalize."

**Fix**: Scope the rhetoric: "In every one-loop case examined here…"

---

## MEDIUM/HIGH Severity

### MH1. Chapter 3 — Ideal Fraunhofer behavior treated as universal

The sinc-squared formula is the ideal short, uniform junction result. Real
junctions can show distorted patterns and lifted minima. Type-II
superconductors (e.g. YBCO) do not universally exhibit complete Meissner
expulsion above H_c1.

**Fix**: State Δm(Φ) ∝ I_c(Φ)² where the actual measured I_c(Φ) provides
the template. Describe sinc-squared zeros as the ideal-junction prediction.

### MH2. Chapter 3 — "Orthogonality" to condensation energy too strong

The text claims condensation energy is constant with magnetic field at
T ≪ T_c while the proposed effect oscillates. But in type-II
superconductors, field changes vortex structure and superfluid density.

**Fix**: The I_c(Φ)² correlation is still a good discriminator, but
"constant versus Fraunhofer" is too clean.

### MH3. Chapter 3 — Cross-material Δ² prediction oversimplified

The manuscript claims five superconductors plotted against Δ² lie on one
straight line. But the formula also depends on V, n_s, A, I_c, and the
relation between I_c and Δ depends on junction properties. Quadratic
scaling holds only with controlled/fixed accompanying parameters.

---

## MEDIUM Severity

### M1. Chapter 1 — K-definition problem

The text says ker(K) includes "free fields," total derivatives, and the
theta term because K "does not touch" them. But a page earlier K is the
Feynman path integral, and a free-field path integral generates the free
propagator. Either K has a more specialized definition, or "free fields
are in ker(K)" is wrong.

### M2. Chapter 2 — Astronomy prose too categorical

- "every well-measured spiral galaxy" — real curves may rise, decline,
  or have structure; the RAR has small but nonzero scatter
- NGC 3198 "30 kpc" — modern HI extends to ~48 kpc; tie to specific dataset
- BTFR: 175-galaxy SPARC parent vs 118-galaxy high-quality BTFR sample;
  slope 3.85±0.09 depending on velocity definition

### M3. Chapter 5 — Uehling history anachronistic

Says the Uehling correction was "first computed in the 1930s using the
standard renormalization procedure." Uehling's paper is from 1935, before
the postwar renormalized-QED framework.

### M4. Chapter 5 — Picard–Lefschetz section too universal

Reads as though arbitrary Feynman path integrals decompose into absolutely
convergent thimble integrals. The literature treats quantum-mechanical
examples and identifies major difficulties for general QFT.

**Fix**: Present as strong evidence in controlled settings, not a completed
nonperturbative construction.

### M5. Chapter 1 — Verification promise too absolute

"Every claim has been formally verified" + "conjectural means the
verification has not yet succeeded." But Chapter 3 contains a verified
implication from an unverified postulate. "Conjectural" often means the
premise is empirical/speculative, not that the logic failed.

**Fix**: "Kleis/Z3 checks that stated conclusions follow from encoded
premises; it does not establish that those premises describe nature."

---

## Things to keep (no changes needed)

- Ch1 revised observability section (Q(x)=0 ≠ universally undetectable)
- Ch3 explicit labeling of Complexified-Time Postulate
- Ch4 admission that ghost-loop activity is representation-local
- Ch5 "Three Levels of Claim" section (strongest part of manuscript)

---

## Execution plan

**Pass 1** (before Chapter 6): Fix H1–H10 — **COMPLETED 2026-08-16**
- H1: Lensing formula corrected (8v²/c² → 4v²/c²; numbers recomputed)
- H2: TF scoped to "admissibility + core-scaling"; r_c derivation fixed to force-matching
- H3: Ch2 QI/QR replaced with informal "inner/outer" + forward reference to Ch3
- H4: "gravitational mass less than inertial" → "total mass reduced"; scale wording fixed
- H5: Klein-paradox bound made explicit POT model assumption
- H6: Three v_I routes → clarified bridge axioms do the work
- H7: FP/Gribov rewritten: FP handles local redundancy; Gribov is separate nonperturbative problem
- H8: Transversality ≠ Π(0)=0 separated in Ch4 and Ch5; Π(0)=0 labeled as renormalization condition
- H9: "non-abelian structure forces" qualified with matter content
- H10: Ch5 ending scoped to "every one-loop case examined here"

**Pass 2**: Fix MH1–MH3
**Pass 3**: Fix M1–M5
**Pass 4**: Rerun manuscript-level consistency audit

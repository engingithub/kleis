# Next Session

## Audit symbolic dimension unification — 2026-12-21

Commit `3286f35d` checks concrete bit-vector widths. The
[static checker](../src/type_checker/widths.rs) treats symbolic widths as
unknown. Passing `kleis check` therefore leaves this question open.

```kleis
define relay(x : BitVec(n)) : BitVec(8) = x
```

**What binds `n` in a top-level definition?** A universally quantified width
must work for every allowed value, so this body would fail. An inference
variable could be constrained to 8, which must then constrain callers.
If dimensions require explicit binders, report an unbound name. Compare the
explicit structure parameters in [matrix multiplication](../stdlib/matrices.kleis)
with the quantified widths in [bit-vector axioms](../stdlib/bitvector.kleis).

1. Review [ADR-019](adr/adr-019-dimensional-type-checking.md) and
   [ADR-028](adr/ADR-028-Dimension-Expressions.md). Trace a repeated dimension
   through the [signature interpreter](../src/signature_interpreter.rs) and
   [type inference](../src/type_inference.rs). The `NatExpr` branches of
   `unify` return an empty type substitution when
   [`unify_dims`](../src/dimension_solver.rs) succeeds. Check whether another
   layer retains the dimension bindings before concluding that matrices are affected.
2. Add tests that bind the same `n` to 8 and 256 in one signature and expect
   a conflict. Check that separate calls to a generic identity can independently
   use 8 and 256 and preserve each result width. Include matching and mismatched
   inner dimensions for matrix multiplication and a quantified width that must
   remain arbitrary.
3. Record the binding and substitution rules in an ADR once decided. Evaluate
   how to reuse the dimension solver across indexed types before implementing
   symbolic bit-vector checks.

## Working-tree reconciliation — 2026-12-11

See [current implementation status](development/CURRENT_STATUS.md) for the
uncommitted software, supporting tools, research inventory and validation gaps.
This is a source/documentation review, not a new solver or test run. The dated
research record below is preserved, including its obstructions and negative results.

Immediate software follow-up: reconcile the simplifier MCP schema with its
handler, review quantified simplification soundness, finish strict bit-vector
width enforcement, then run the full quality gates before preparing commits.
The new simplifier and regression files must be included with their dependencies.

## SESSION STATUS (2026-09-08) — S4-C CONSTRUCTIVE PHASE REACHED

### APOT Closure (2026-09-07)

**11/11 examples pass** in `theories/pot_virtual_work_stability.kleis`.
All 7 APOT results Z3-verified via local-premise architecture:

| Theorem | Content | Dependencies |
|---------|---------|-------------|
| APOT-1a | quotient descent (left) | B7, B8, B2 |
| APOT-1b | quotient descent (right) | B7, B11, B1, B9, B10 |
| APOT-2 | antisymmetry of ω | B7, B3 |
| APOT-3 | global symplectic nondegeneracy | B7, B3(add), B5-S, B4 |
| APOT-L1 | ω left-additivity | B7, B8 |
| APOT-4 | regional isotony | R1 |
| APOT-5 | causal independence | B7, B6, R2 |

Epistemic decomposition: POT-derived P + imported Green-hyperbolic
facts (Layer B) + Kleis/Z3-verified causal-net consequences (Layer C).

**Solver architecture improvements (Pattern 3, verified empirically):**
- Operations at file scope; `GreenHyperbolicData(Dummy)` parameterized
  so axioms never auto-load (non-param structures ALWAYS auto-load;
  param structures NEVER auto-load — no selective mechanism exists).
- Each APOT example carries exactly its dependency cone as local premises.
- B5 Skolemized to B5-S (nested-∀ → Skolem witness for e-matching).
- B3 restated in additive form for APOT-3 (native Real arithmetic).
- Pre-fix: 278K instances, 37s timeout, 1 failure.
- Post-fix: 11 total instances for APOT-3, 1.5s total, 11/11 pass.
- Kleis patterns skill updated with empirical structure loading rules.

### S4-A1: Scalar Objecthood Obstruction (named result, 2026-09-07)

**(P, E, σ, {V(O)}) ≠> persistent object sector.**

The canonically derived causal local net determines local observable
relations but does not determine a nontrivial localized and
transportable sector capable of carrying persistent object identity.

The structure that suffices to define what can causally affect what
does not, by itself, suffice to define what counts as the same thing
through change.

Obstruction sequence (six consecutive failures):
  field value → spectral content → Q-quotient → fiber algebra
  → causal localization → **still no persistent object**.

A genuine identity carrier must supply: localization + equivalence
across localization (transport) + composition + dynamical persistence.
The scalar net gives only the first.

### Next: S4-B — Identity-Generating Structure Audit

Question: which additional POT-derived structures, if any, supply
the missing relation that identifies distinct localized manifestations
as instances of one persistent class?

Candidate sources (each tested against the same criterion):
  - Q/projection structure → fiber/quotient relations
  - K structure → kernel-induced sectors
  - Internal transporter → charge/holonomy classes
  - Topology → global relational classes
  - Nonlinearity → stable coherent/bound structures

**S4-B2: Q/fiber → net — CLOSED NEGATIVE at B1 (typing).**
Projection-to-Net Typing Obstruction: all Q's in corpus act on spaces
distinct from V = C∞_c/PC∞_c. No descent theorem bridges Q-fibers
to endomorphisms or gradings of the scalar causal net.

**S4-B3: Kernel equivariance → net identity (CURRENT).**
The kernel side is typologically adjacent (K acts on C∞_c(M, S⊗W)).
Kernel equivariance theorem (pot_kernel_gauge_geometry) forces the
covariance law M'(x,y) = U(x)M(x,y)U(y)⁻¹ — a transport-covariance
candidate. But the covariance LAW is earned, not a canonical M.
And descent to the enriched quotient V_E = C∞_c(M,E)/P_E C∞_c(M,E)
is not yet proved.

**S4-B3a: Green-Intertwining Descent — KLEIS-VERIFIED (14/14).**
Three conditional theorems verified by Z3:
  B3a-1: G'U = UG + Green inversions ⟹ P'U = UP
  B3a-2: P'U = UP + U-additivity ⟹ quotient descent [f] ↦ [Uf]
  B3b:   ⟨Uf,Uh⟩ = ⟨f,h⟩ + E'U = UE ⟹ σ-preservation

**Kernel-Green Identification Obstruction (named result).**
The corpus does NOT identify bare kernel K with Green operator G±.
Riesz-coherence paper: G± assembled from Riesz/Hadamard data.
Non-Abelian discussion: K = G±_B is a "possible realization," not
a derived identity. K-LOC alone does not supply G'± U = U G±.

**Pairing-Preservation Obstruction (named result).**
Kernel equivariance transports the quotient structure but does not
select the subgroup preserving the symplectic pairing. U†hU = h
is additional structure unless derived from G_Q.

The SINGLE MISSING ARROW:
  equivariant Riesz/Hadamard construction ⟹? equivariant G±.
i.e., is the Hadamard parametrix construction functorial under
bundle transformation? If yes, the verified descent chain fires.

**S4-B3c: Zeroth-Order Transport Obstruction — KLEIS-VERIFIED (18/18).**
Four additional conditional theorems verified:
  B3c-0: P'U = UP + Green inversions ⟹ G'U = UG (REVERSAL!)
  B3c-1: connection law ⟹ D'U = UD
  B3c-2: D-cov + V-cov ⟹ P'U = UP (but V-cov is a PREMISE)
  B3c-3: V-cov independent of D-cov (Z3 countermodel: ∃f. D'f=Df ∧ V'f≠Vf)
Named result: Zeroth-Order Transport Obstruction.

**S4-B3d: Lower-Order Source Audit — CLOSED.**
Named result: Lower-Order Source Obstruction.
No presently earned upstream POT structure determines V.
Characteristic/projection geometry fixes principal/kinetic structure;
zeroth-order term remains additional lower-order physics.

POSITIVE LOOPHOLE: Hadamard data can IDENTIFY V.
  Action paper: G± → {V_k} → P, and V_0, V_1 recover full P.
  BUT: standard construction is P → {V_k} → P (circular).
  Non-circular possibility: K_physical → singularity data → V.

**S4-B3e: Hadamard-Data Availability — CLOSED NEGATIVE.**
Named result: Hadamard-Data Availability Obstruction.
K_E^earned (free Riesz kernel + fiber transport) ≠> {V_0,V_1}_E.
The Hadamard coefficients V_k are recursively determined BY P;
using them to recover V is circular. The free R_α W kernel is
too poor to carry the missing lower-order physics.

**S4-B3f: Physical-Kernel Availability — CLOSED NEGATIVE.**
Named result: Physical-Kernel Availability Obstruction.
Full corpus audit (15 papers, kleis.io/papers):
  K_dyn: placeholder (never constructed)
  K_eff: abstract defect condition (requires dynamical choices)
  K_QFT: ITCM composite (needs w_YM for YM)
  Q∘K: classifies observability, nowhere recovers P or V
  K(β)=e^{-βH}: encodes H (Ising only, stat-mech)
  Action paper: ℰ(G±)=P, but U only constrained real, not determined
  Operator constraints note: "constrains form, not content"
Compressed: K_E^free ≠> V, Q∘K ≠> V, ℰ(G±)=P only after G± supplied.

SURVIVING ESCAPE ROUTE (Riesz coherence §9, open question):
  A(Q∘K) →? G±_phys → P_E → V
  "Which Green operators are permitted by admissibility on Q∘K?"
  This is the ONLY live route. Stated as open problem, not earned.

Live chain:
  A(Q∘K) →? G±_phys → P_E → V → P-cov → G-cov → transport identity

### S4-C: Constructive Phase — Admissibility-Constrained Dynamics

The B3 availability sequence is closed (four independent negatives:
B3c-3, B3d, B3e, B3f). The objecthood problem has reduced to the
dynamical-selection problem of POT itself.

**S4-C1: Admissibility-Constrained Green Selection (ACTIVE).**

Question: What intrinsic condition A on Q∘K, stated without importing
representation-specific physical vocabulary, restricts the admissible
causal Green operators G±?

Deliberately weaker target: distinguish operators sharing principal
geometry/connection but differing in zeroth-order V:
  P₁ = □_∇ + V₁,  P₂ = □_∇ + V₂.

Smallest useful theorem:
  V₁ ≠ V₂ → at most one of Q∘G±_{P₁}, Q∘G±_{P₂} satisfies A.

C1 ACCEPTANCE CRITERION:
  A(Q∘K) must be SENSITIVE to zeroth-order operator data.
  If A is insensitive to V → V + ΔV, reject immediately.

Workflow:
  1. Candidate admissibility condition A
  2. Typing on Q∘G±
  3. Test sensitivity to V
  4. Test covariance / representation independence
  5. Only then attempt Green selection

**C1 harness: 5 structural tests verified (C1-reject-1/2, sensitive-1,
insufficient-1, gates).**

**Candidate A₁: Projection-stability via resolvent identity — BLOCKED AT C1.1.**
  A₁: Q G±_{V+ΔV} = Q G±_V for "Q-null" deformations ΔV.
  Resolvent form: Q ∘ G_{V+ΔV} ∘ ΔV ∘ G_V = 0.
  Algebraic skeleton verified (4 examples).
  But requires independently typed null class N_V ⊆ Γ(End E).
  Null-Class Availability Obstruction (named result):
    ker(K): wrong domain (TheorySpec, not Γ(End E))
    G_Q: classifies invisible transformations, not ΔV deformations;
         central ΔV = λI commutes with G_Q but changes response (Z3-verified)
    Admissibility: measures linearity; both G±_{V₁}, G±_{V₂} linear;
         defect = 0 for both — V-blind (Z3-verified)
  A₁ itself is not mathematically bad; its required primitive N_V
  is not presently earned.

**A₂ (direct selection on response family): SUSPENDED.**
  Valid abstract route, but C1 typing obstructions suggest a
  more productive strategy.

### S4-D: Positive-Control Calibration (NEXT)

**Strategic pivot**: the free linear real scalar is almost the worst
possible sector for objecthood (contractible target ℝ, linear dynamics,
no winding/topological sectors, no nonlinear coherent structures).

Known physics has theories with unquestionable persistent objects.
Use them as calibration targets:

  Theory              | Candidate "thing"    | Persistence carrier
  --------------------|----------------------|-----------------------------
  Free Maxwell        | EM wave packet       | probably nothing canonical
  Maxwell + matter    | charged particle     | conserved current + worldline
  Soliton theory      | kink/vortex/monopole | topological sector + transport

Hypothesis: PERSISTENT OBJECTHOOD REQUIRES A CONSERVED/TRANSPORTED
CLASS, NOT MERELY A LOCALIZED STATE.

What the scalar sector taught us (not wasted):
  causality + localization + linear dynamics + symplectic structure
  ≠> objects. Boundary Kleis-verified (29 examples).

First target: topological soliton (kink).
  Cleanest answer to "what makes this the same thing after it moves?"
  No quantum theory required. Topological charge N is the invariant.
Second target: Maxwell + conserved current.
  Conserved charge Q_Σ as persistence carrier.

Question for each: which of these structures can POT reproduce
without importing the object label?

### S4-D1/D2: Positive-Control Calibration Results

**D1 (kink topological persistence): 7 examples, all pass.**
  D1.1–D1.5 positive: topology supplies persistent sector identity.
  D1.6 positive (separation audit): sector ≠ individual identity.
  First positive result in the objecthood program.

**D2 (transported individual-class): 7 examples, all pass.**
  D2.1–D2.4 (φ⁴ moduli): transport composes, preserves sector,
    changes localization, connects history. Conditional individual
    persistence on the one-kink manifold.
  D2.5–D2.7 (sine-Gordon/IST): constituent invariant separates
    within sector, persists under transport, and permutation
    obstruction for identical objects.

Emerging objecthood formula:
  sector invariant + constituent-resolving invariant + transport morphisms
  = persistent individual identity (up to permutation of identical objects).

Individual identity is not a state label; it is an invariant
carried along admissible transport.

### S4-E1: POT Objecthood-Carrier Availability Audit

Live-corpus audit of the four D-series ingredients against POT:

| Carrier | POT status |
|---------|-----------|
| \(\mathcal{M}_{\rm vac}\) | ❌ not derived (V-gap prevents vacuum topology) |
| \(N\) | ❌ holonomy/topology candidates exist, no persistent classifier |
| \(I\) | ❌ no constituent-resolving persistent invariant |
| \(T\) | ✅ kernel-equivariant transport earned |

Key structural result: **transport alone cannot identify objects.**
The V-gap does double duty — blocks BOTH dynamics AND objecthood.

If V were earned, the two programs unify into one:
  V → M_vac → N (sector identity)
  V → P → G± → spectral I (constituent identity)
  K → T (already earned)

Current status: "morphisms without an earned object-label invariant."

### S4-E2: Lower-Order Structure Typing Audit

Critical correction: V_op (zeroth-order endomorphism) ≠ U (nonlinear potential).
- V_op = U''(φ₀) = Hessian at background (linearized data)
- M_vac = argmin U (global minimizers of full potential)
- V_op ⇏ U ⇏ M_vac without inverse/reconstruction theorem

The richer missing object is W (nonlinear constitutive structure):
  W → V_op (via linearization, forward map exists)
  W → M_vac → N (via global minimizers + topology)
  V_op ⇏ W (inverse problem underdetermined: E2.3)
  I requires additional structure beyond W (E2.5)
  T remains independently POT-earned (E2.6)

Sharpened diagnosis: POT lacks W, not merely V_op. The two programs
converge on a missing nonlinear/lower-order constitutive structure
upstream of both the fluctuation endomorphism and the vacuum topology.

### S4-F1: Nonlinear Reconstruction Audit

Central question: can W be RECONSTRUCTED from POT-native data,
or must it be postulated as a new ontological primitive?

Reconstruction route:
  Q∘K → {G±[φ]}_φ → {P[φ]}_φ → {V_op[φ]}_φ →(integrability)→ W

Results (7 examples, all pass):
- F1.1: single Hessian underdetermines W (restates E2.3)
- F1.2: full Hessian family + integrability CAN recover W
- F1.3a/b: integrability is necessary; without it, reconstruction fails
- F1.4: background-dependent operator varies (structural possibility)
- F1.5: Green family varies with background (structural possibility)
- F1.6: reconstruction is the alternative to new primitive

Key distinction: POT's current CORPUS is incomplete at the
lower-order/nonlinear layer, but we do not yet know whether
POT's ONTOLOGY is incomplete. The missing structure may be a
reconstruction theorem, not a new primitive.

Next question: does POT supply V_op[φ] for varying backgrounds,
and does Q∘K supply the corresponding Green family? If yes,
the "missing thing" is a reconstruction theorem. If no, then
POT must be extended.

### S4-F2: Constructive Composite-Kernel Problem

F1.4–F1.5 audit: NEGATIVE in current corpus. POT does not supply
a background-indexed Green/operator family {G±[φ]}_φ.

Background-Family Availability Obstruction:
- Scalar action paper: linear, does not provide φ ↦ P[φ]
- Admissibility restoration: K_eff(K,φ) has right typing but
  is existential (Δ_eff = 0), not constructive
- ITCM: kernel→operator reconstruction possible, but not
  indexed by field-space backgrounds

F2 target: turn the existential K_eff into a constructive one.
  (K, Q, φ, admissibility) →? K_eff[φ] canonically
  If yes: K_eff[φ] → G±[φ] → P[φ] → D²W|_φ → W (no new primitive)
  If no: POT's ontology must be extended

Key result: the missing structure is likely a reconstruction theorem,
not a new ontological primitive. The corpus already has the right
type signature (K_eff(K,φ)); what's missing is the construction.

### S4-F3: Linearization-to-Physical-Response Identification

F2 advance: K_eff[φ] = DK_φ (Fréchet derivative) is canonical.
Automatically linear → zero admissibility defect. Background-indexed.

But DK_φ ≠ G±[φ] automatically. New typing boundary:
- F3.1: linearization has zero defect (positive)
- F3.2: varies with background (positive)
- F3.3: NOT automatically a Green operator (negative)
- F3.4: NOT automatically P[φ] (negative)
- F3.5: IF K is the equation map F (F[φ]=0), THEN DF_φ = P[φ] (key)
- F3.6: IF P[φ] invertible, THEN Green family exists
- F3.7: IF F = δW/δφ (variational), THEN P[φ] = D²W|_φ → full closure

The complete chain when F is variational:
  F → DF_φ = P[φ] = D²W|_φ → {G±[φ]}_φ → W

Remaining question: does POT's actual K have equation-map typing?
The missing piece may be identifying which POT map IS the nonlinear
field equation whose linearization gives the physical operator.

### S4-F3.7 → G1: Architectural Correction

F3.7: Equation-Map Availability Obstruction — NEGATIVE.
  No POT map has equation-map typing. K_prod ≠ F_eq throughout corpus.
  Maxwell: dA = F (production) ≠ d*F = *J (dynamics).
  GR: e ↦ R(ω(e)) (curvature) ≠ G_ab - 8πGT_ab = 0 (Einstein eq).
  K_dyn in factorization: semantically suggestive, formally insufficient.

F4 (derive F_phys from K,Q,φ): WITHDRAWN.
  Unjustified universality demand. POT does not claim to be a
  universal dynamics generator. Different sectors may legitimately
  contain different physical laws.

Correct architecture: POT constrains realization ≠ POT uniquely
generates every realized law.
  "Ontology supplies the grammar; physical sectors supply the sentences."

### S4-G1: Sector-Invariant Transport Theorem

The objecthood formula (synthesis of D1–F3):
  I (sector-specific) + T (POT-derived) → persistent identity

Seven structural tests (all pass):
- G1.1: sector provides invariant independently of POT
- G1.2: POT transport composes independently of sector content
- G1.3: transport-invariance condition I(T(m)) = I(m)
- G1.4: transport orbits are identity classes
- G1.5: different sectors can have different invariants
- G1.6: transport is defined without knowing I
- G1.7: complete formula — composed transport preserves I

Key result: the negative E1/E2/F1–F3 results are NOT defects in POT.
They are the correct architecture. Kinematic POT data alone do not
determine sector-specific nonlinear dynamics, and should not.

### S4 CLOSURE: Sector-Invariant Transport Theorem

The structural objecthood problem is CLOSED at theorem level.

**Theorem (Sector-Invariant Transport).**
Let a physical sector supply an invariant I : M → Λ that is
sufficiently separating, and let POT supply admissible transport
T_a : M → M with T_b ∘ T_a = T_{a+b}, T_0 = id.
If I(T_a m) = I(m) for admissible transport, then along every
finite composed transport chain, I(m_n) = I(m).

The persistent identity class:
  [m]_I = { T_a m : a admissible and I(T_a m) = I(m) }

**Complete result:**
  Things are persistent invariant classes under admissible transport.

**Architectural division:**
  Sector determines the invariant.
  POT determines how admissible manifestations are related.

**Qualification (D2.7):**
  Identity only up to permutation of intrinsically identical constituents.
  This is not incompleteness — there is no intrinsic physical information
  with which to distinguish the permutation.

**Negative results that established the architecture:**
  - Localized state ⇏ identity
  - Spectral energy measure ⇏ identity
  - Q-fiber ⇏ identity enrichment
  - Causal local net ⇏ object sector
  - Transport alone ⇏ what is transported
  - Kinematic POT data ⇏ sector-specific nonlinear dynamics (correct)

### Next Research Project: Lorentzian–Riesz Factorization

Central question: when does a physical composite kernel factor through
a Lorentzian–Riesz operator?

  K_sector =? R^±_{α,E} ∘ A_sector

This is the mathematical form of "play staged on causal stage."
Does NOT require a global inverse of R. Requires:
  1. Range characterization of im(R)
  2. Right inverse / parametrix on the physical image
  3. Distributional inverse where it exists

Test ladder: scalar wave → Maxwell → QED (via ITCM) → Yang–Mills.
Maxwell is the calibration (clean dynamics, no loops).
QED via ITCM hypergeometric kernel is the first interacting target.

Alternative approach: characterize im(R) by support, covariance,
recursion, singularity class, then test K_sector against those.

Corrected renormalization architecture: Riesz is UPSTREAM (the causal
substrate), not a cleanup operation applied to divergent loops.
Distributional singularity ≠ divergent observable.

Working title: "Lorentzian–Riesz Factorization of Physical Kernel
Compositions"

Paper-driven attack plan (theorem ladder):
  1. Freeze abstract factorization problem: K_S ∈ F_R iff ∃A_S: K_S = R∘A_S
  2. Prove abstract factorization theorem (image/lifting problem)
     - Necessary: im(K_S) ⊆ im(R)
     - Uniqueness: A ~ A' iff R(A-A') = 0 (factor mod ker R)
  3. Characterize im(R) before constructing any inverse
     - Invariants: causal support, Lorentz covariance, □-recursion,
       homogeneity, wavefront structure, bundle equivariance
  4. Investigate partial inverses / parametrices (not global inverses)
     - Riesz recursion □R_{α+2} = R_α as ladder structure
  5. Scalar wave: sanity check / unit test
  6. Maxwell: first physical calibration theorem
     - Linear, causal, geometrically transparent
     - Forces bundle/gauge handling without loop complications
  7. QED/ITCM: first nontrivial interacting test
     - K_QFT = FP ∘ K_ren ∘ K_path (explicit kernel from ITCM)
     - Test: K_QED^ITCM =? R ∘ A_QED
  8. Picard–Lefschetz: nonuniqueness stress test
     - K = R∘A = R∘A' under what transformations?
     - Connection to formulation-fiber
  9. Yang–Mills: sequel / final outlook only

Parallel with objecthood result:
  Objecthood:  I_sector + T_POT = persistent identity
  Dynamics:    A_sector + R_POT = causal realization
  Unifying pattern: POT does not manufacture physical content;
  it constrains how content can persist, propagate, and become observable.

Safe initial thesis: "Lorentzian–Riesz factorability provides a precise
criterion for when a physical kernel admits a causal-stage decomposition."
Stronger thesis (if Maxwell + QED factor): "Distinct physical sectors
admit a common Lorentzian–Riesz causal factor while retaining
sector-specific dynamical factors."

**83 total Z3-verified examples in objecthood theory file.**

### Riesz Factorization — RF1-RF4 (2026-09-08)

**26/26 examples pass** in `theories/riesz_factorization.kleis`.

| Block | Content | Examples | Status |
|-------|---------|----------|--------|
| RF1 | Abstract factorization + image consequences | RF1.1–RF1.6 | ✅ |
| RF2 | Inverse / right-inverse / parametrix hierarchy | RF2.1–RF2.6 | ✅ |
| RF3 | Lift equivalence modulo ker(R) | RF3.1–RF3.6 | ✅ |
| RF4 | Lorentzian–Riesz specialization + typing | RF4.1–RF4.8 | ✅ |

**Key semantic strengthening (session 2):**
- RF1.2: explicit `inImR` predicate for image membership (not tautological rewrite)
- RF1.4: explicit `admissible_rf` predicate separating set-theoretic from admissible lifts
- RF1.5: assumptions separated (right-inverse property + image membership → factorization)
- RF1.6: contrapositive — non-image-element blocks factorization
- RF3.5: explicit `pred_rf3` applied to R-composition (genuine quotient descent)

**Key RF4 results:**
- RF4.3: ∃x. Riesz(A(x)) ≠ A(Riesz(x)) — composition order matters
- RF4.6: wrong order can land outside im(Riesz) — not a factorization
- RF4.7: support inheritance requires Riesz property on A(f), not f
- RF4.8: countermodel: A enlarges support, so supp(Kf) ≠ J±(supp(f))

**RF4.7 failure and fix:** original premise stated Riesz support property
for input f, but the actual Riesz input is A(f). Z3 found the countermodel
at f = 0. Fixed by applying Riesz support to A(f) directly.

**Frozen distinction:** set-theoretic factorability ≠ admissible operator
factorability. A sector kernel may trivially admit a pathological lift
while failing to admit one respecting support, continuity, covariance,
bundle typing, or distribution class.

**RF4 support strengthening (session 2, second pass):**
- Replaced equality (=) with `Sub(S1, S2)` inclusion predicate throughout
- RF4.7: genuine Riesz causal-support inclusion theorem
- RF4.8: countermodel — factorization alone ⇏ J±(supp(f))
- RF4.9: three-step chain: support-preserving A + J± monotonicity
  + Riesz inclusion + Sub transitivity → full supp(Kf) ⊆ J±(supp(f))
- RF4.10: countermodel — non-support-preserving A breaks the chain

Three-step support distinction (paper-worthy):
  K = R±∘A              ⟹ supp(Kf) ⊆ J±(supp(Af))
  K = R±∘A + supp-pres  ⟹ supp(Kf) ⊆ J±(supp(f))
  K = R±∘A alone        ⇏ supp(Kf) ⊆ J±(supp(f))

**RF5 obstruction harness — 8 examples, all pass:**

| Example | Content | Type |
|---------|---------|------|
| RF5.1 | Domain mismatch blocks factorization | ∀ theorem |
| RF5.2 | Range mismatch blocks factorization | ∀ theorem |
| RF5.3 | Support violation blocks factorization | ∀ theorem |
| RF5.4 | Covariance inherited by admissible factorization | ∀ theorem |
| RF5.5 | Bundle representation mismatch blocks factorization | ∀ theorem |
| RF5.6 | Riesz regularity class inherited under admissible A | ∀ theorem |
| RF5.7 | Riesz property does not survive arbitrary precomposition | ∃ countermodel |
| RF5.8 | Admissible obstruction without set-theoretic obstruction | ∃ countermodel |

RF5.4 and RF5.6 required explicit instantiation at composed arguments
(R at A(x), R at U_in(A(x))) — Z3 does not automatically instantiate
universally-quantified premises at compound terms.

Two meta-results frozen:
- Riesz properties need not survive arbitrary precomposition (RF5.7)
- Admissible obstruction ≠ set-theoretic obstruction (RF5.8)

**RF4F Riesz family structure — 7 examples, all pass:**

| Example | Content | Type |
|---------|---------|------|
| RF-F1 | Pointwise family-member factorization | ∀ theorem |
| RF-F2 | Different α can have different sector factors | ∃ countermodel |
| RF-F3 | Single-member factorization ⇏ family | ∃ countermodel |
| RF-F4 | Family factorization without recursion coherence | ∃ countermodel |
| RF-F5 | Common A + Riesz recursion ⟹ kernel inherits recursion | ∀ theorem |
| RF-F6 | Even-tower factorization ⇏ odd-tower factorization | ∃ countermodel |
| RF-F7 | Factorability may fail at exceptional index | ∃ countermodel |

Three-level factorability hierarchy frozen:
  (1) Pointwise: ∃α,A. K = R_α ∘ A  (weakest)
  (2) Family:    ∀α. K_α = R_α ∘ A_α
  (3) Coherent:  Family + A_α respects □R_{α+2} = R_α  (strongest)

Key imported structures from authoritative Riesz theory:
- Riesz recursion: □R_{α+2} = R_α (from riesz_dynamics_step2.kleis)
- Even/odd tower separation (from pot_gravity_lorentzian_riesz.kleis)
- Galactic result: G_POT = C₁A·R₂ + C₂B·R₃ lives in both towers
- RieszP, RieszM as curried two-argument operations: RieszP(α)(z)

RF-F5 is common-factor coherence (sufficient, not necessary): if the
SAME sector factor A works at both α and α+2, kernel inherits recursion.

RF-F8 is quotient-equivalence coherence: A_{α+2} ≠ A_α but
  R_α(A_{α+2}(x)) = R_α(A_α(x))
i.e., equivalent modulo ker(R_α). Still implies □K_{α+2} = K_α.
NOTE: This is quotient-equivalence, not independently-characterized
intertwiner coherence. The original formulation with C_α was
redundant — the "transparent to R_α" premise collapsed C_α out.

RF-F9 witnesses that distinct factors can be quotient-equivalent.

RF-F10/F11 formalize multi-tower staging:
  K = c₁·R₂∘A_even + c₂·R₃∘A_odd  (galactic prototype)
- RF-F10 is a WITNESS: designated single-channel lifts do not
  collapse the two-channel representation. This does NOT yet prove
  staging multiplicity ≥ 2. A sufficiently strange lift A might
  absorb both contributions into one R_α preimage.
  Proving m_R(G_POT) ≥ 2 requires channel independence: e.g.,
  R₃∘A_odd ∉ im(R₂). That is RF6 mathematics.
- RF-F11: two-tower coherence decomposes into per-tower conditions.
  Requires □-linearity as explicit premise.

RF-F11 failure and fix: □ is uninterpreted, so Z3 doesn't know it
distributes over linear combinations. Fixed by adding linearity of □
as explicit premise. This is an imported analytic fact, not structural.

Three axes of factorization structure now frozen:
  (1) Member:     single R_α → family R_α → coherent family
  (2) Tower:      even ⊕ odd (permanently separated by parity)
  (3) Multiplicity: single channel → sum of Riesz-factor channels

Named concept: RIESZ STAGING MULTIPLICITY = minimum number of
Riesz-family channels required to represent a sector kernel.
Galactic kernel has staging multiplicity ≥ 2.

**Total: 47/47 Z3-verified examples (RF1–RF4–RF4F–RF5).**

### RF6-A: Riesz Composition Algebra — CRITICAL CORPUS AUDIT

**The Riesz family satisfies a convolution semigroup law.**

In Fourier space (verified in pot_gravity_lorentzian_riesz.kleis):
  R̃_α(k) = k^{-α}  ⟹  R̃_α · R̃_β = R̃_{α+β}

The galactic file already proves this:
  LR-A-1: R₃/R₂ = R₁   (ratio form of R₂·R₁ = R₃)
  LR-A-2: R₄/R₃ = R₁   (ratio form of R₃·R₁ = R₄)

**CONSEQUENCE FOR STAGING MULTIPLICITY:**

If R₃ = R₂ ∘ R₁ holds as an operator identity, then:
  c₁·R₂∘A_even + c₂·R₃∘A_odd
  = c₁·R₂∘A_even + c₂·R₂∘R₁∘A_odd
  = R₂ ∘ (c₁·A_even + c₂·R₁∘A_odd)

The two-tower representation FORMALLY COLLAPSES to one R₂ channel.

**Three levels of tower independence:**
  (1) Recursion independence: ESTABLISHED (□ preserves parity)
  (2) Range independence: LIKELY FALSE (semigroup gives im(R₃) ⊆ im(R₂))
  (3) Admissible-factor independence: OPEN (may save multiplicity)

The central open question is now whether R₁∘A_odd is admissible —
does R₁ destroy support, regularity, covariance, or bundle typing?
If so, the algebraic collapse to one channel is formally possible
but inadmissible, and staging multiplicity ≥ 2 is genuine.

**Also confirmed: R₀ = δ trivializes multiplicity.**
Must exclude R₀ from eligible staging factors.

**Provisional definition of causal staging multiplicity:**
  m^adm_R(K) = min { n : K = Σᵢ R_{αᵢ}∘Aᵢ, αᵢ > 0, Aᵢ ∈ A_adm }

**RF6 research plan (four blocks):**

  RF6-A: Verify full Lorentzian R^±_α * R^±_β = R^±_{α+β}
         (normalization, domain, support, ±-sector, analytic continuation)

  RF6-B: Map the image poset im(R_α) — determine whether
         cross-tower inclusion im(R₃) ⊆ im(R₂) holds distributionally

  RF6-C: Define the earned eligible staging class R_stage
         (exclude R₀ = δ without ad hoc restriction)

  RF6-D: THE DECISIVE QUESTION —
         Is A_adm closed under R₁-precomposition?
         Is A_adm closed under linear combination?
         If both: m^adm_R = 1 and staging multiplicity collapses.
         If either fails: m^adm_R ≥ 2 survives.

  RF6-E: R₁ operator status in the physical category
         (exceptional-α structure from Bernstein-Sato analysis)

### Maxwell Calibration — CLOSED (55/55 total, 8 MX examples)

| Example | Content | Type |
|---------|---------|------|
| MX1 | Bundle typing: R₂ maps 1-forms to 1-forms, d maps to 2-forms | ∀ theorem |
| MX2 | Green inversion: □₁(R₂(J)) = J | ∀ theorem |
| MX3 | Potential factorization: A = R₂∘I (sector factor = identity) | ∀ theorem |
| MX4 | Causal support: supp(A) ⊆ J±(supp(J)) via RF4.9 | ∀ theorem |
| MX5a | Abstract d∘R₂ ≢ R₂∘d (non-implication) | ∃ countermodel |
| MX5b | Differential intertwining: d∘R₂,Λ¹ = R₂,Λ²∘d (conditional) | ∀ theorem |
| MX6 | Gauge invariance: d²=0 ⟹ d(A+dχ) = dA | ∀ theorem |
| MX7 | d does not enlarge support → F has full causal support | ∀ theorem |

**Three calibration levels:**
- M0: J→A via R₂,Λ¹ ∘ I (positive control, MX3)
- M1: J→F via R₂,Λ² ∘ d (first nontrivial factorization, MX5b)
- M2: gauge quotient A ~ A+dχ, two gauge equivalence notions (MX6)

**Differential intertwining — three-level scope:**
- d□_k = □_{k+1}d : algebraic, general pseudo-Riemannian (from d²=0)
- dG_k± = G_{k+1}±d : general globally hyperbolic (BGP07)
- G_k± = R_{2,Λ^k}± : flat Minkowski Riesz identification only

**Maxwell sector conditions (not supplied by Riesz stage):**
  δJ = 0 (source conservation), δA = 0 (Lorenz gauge), d²=0, bundle typing.

**Gauge distinction frozen:**
- Field-strength gauge: A ~ A+dχ ⟹ F invariant (always, from d²=0)
- Residual Lorenz gauge: A+dχ in Lorenz sector ⟹ □₀χ=0 (additional)

Key results:
- MX3 instantiates the simplest Riesz factorization: A_sector = I
- MX5b gives the first nontrivial physical factorization: K_{J→F} = R₂,Λ² ∘ d
- MX7 shows d is the first natural sector factor satisfying RF4.9

The objecthood/dynamics parallel is now explicit:
  Objecthood:  I_sector + T_POT  → persistent identity
  Maxwell:     d_sector + R₂_POT → causal field realization

  POT supplies structural realization rules;
  the physical sector supplies its characteristic content.

**Total: 55/55 Z3-verified examples (RF1-RF5, RF4F, RF6 plan, MX1-MX7).**

### QED1 — Riesz Factorability Audit: CATEGORY MISMATCH (decisive)

Applied RF5 obstruction harness to K_QED = FP ∘ K_ren ∘ K_path.
Result: **QED cannot be posed in the same terms as Maxwell.**

| Gate | Status | Finding |
|------|--------|---------|
| QED1.1 Typing | ⚠️ Mismatch | K_QFT: sources→observables (spectral), not Ω^k→Ω^k |
| QED1.5 Bundle | ⚠️ Reduced | Scalar amplitude after Dirac trace + Ward identity |
| QED1.3 Causal | ⚠️ Erased | Static radial bridge erases ±-causal orientation |

**Critical finding (from riesz_causal_lift.kleis):**
The Riesz–ITCM bridge passes through ω=0 static projection:
  Q_static(R_α⁺) = Q_static(R_α⁻)
The ITCM channels K_< and K_> are radial ordering, NOT ±-causal.

### QED2 — Reduction-Compatible Riesz Factorization (CLOSED)

The category mismatch splits the factorization into TWO levels:

**Reduced level** (Hankel/radial, same category as ITCM):
  K_QED^ITCM =? R_α^stat ∘ A_QED^stat

**Pre-reduction level** (Lorentzian, stronger):
  K_QED^Lor =? R_{α,E}± ∘ A_QED^Lor

**Bridge**: reduction map Π_red (angular + static + Hankel).
Compatibility question: Π_red(R_α± ∘ A) =? R_α^stat ∘ Π_A(A).

**QED2 examples (10 Z3-verified):**

| # | Name | Status |
|---|------|--------|
| QED2.1a | Lorentzian and reduced are disjoint categories | ✅ |
| QED2.1b | Reduction maps Lorentzian to reduced | ✅ |
| QED2.2a | Retarded and advanced are distinct (Lorentzian) | ✅ |
| QED2.2b | Reduction erases causal orientation Π(R⁺)=Π(R⁻) | ✅ |
| QED2.2c | Reduction is not injective (general) | ✅ |
| QED2.3 | Factorization descends under compatible reduction | ✅ |
| QED2.4 | Descent does not preserve causal orientation | ✅ |
| QED2.5a | Reduced data do not determine unique Lorentzian lift | ✅ |
| QED2.5b | A reduced factorization witness need not lift | ✅ |

Key results:
- Factorization descent: K_L=R_L∘A_L ⟹ K_R=R_R∘A_R (QED2.3, positive).
- Causal erasure: Π(R⁺)=Π(R⁻) (QED2.2b, negative).
- Lift non-uniqueness: Π many-to-one ⟹ no unique causal lift (QED2.5a).
- Lift non-existence for specific witnesses: orphan factor (QED2.5b).
  NB: QED2.5b proves a specific witness doesn't lift, NOT that K_R
  has no Lorentzian factorization at all (RF3: representatives ≠ unique).

### QED3 — Static QED–Riesz Representation Theorem (CLOSED)

**Key insight**: the ITCM weight (-t²)^s is ALREADY the static Riesz factor:
  (-t²)^s = (-1)^s · t^{2s} = (-1)^s · R̃_{-2s}^stat(t)
  (imported from riesz_itcm_bridge.kleis, Level A)

So the ITCM transmutation IS a Hankel-sandwiched Riesz operator:
  T_{ν,μ}^{(s)} = (-1)^s · H_ν ∘ R_{-2s}^stat ∘ H_μ

TERMINOLOGY: with generally different Hankel orders μ ≠ ν, this is a
"Hankel-sandwiched" factorization, not a conjugation (which would
require H_ν = H_μ^{-1}). The output representation change H_ν^{-1}
converts it to the literal right-Riesz form R_{-2s}^stat ∘ H_μ.

**QED3 examples (6 Z3-verified):**

| # | Name | Status |
|---|------|--------|
| QED3.1 | ITCM weight = phase × static Riesz | ✅ |
| QED3.2 | ITCM is Hankel-sandwiched static Riesz | ✅ |
| QED3.3 | Output-transformed ITCM has right-Riesz form | ✅ |
| QED3.4 | Hankel transform is algebraic right factor | ✅ |
| QED3.5 | Euler exponent encodes the Riesz order | ✅ |
| QED3.6 | Same operator, Riesz visible vs absorbed | ✅ |

**Static QED–Riesz Representation Theorem:**
In the established ITCM representation, the QED transmutation kernel
factors as a Hankel-sandwiched static Riesz multiplier:
  K_QED^ITCM = (-1)^s · H_ν ∘ R_{-2s}^stat ∘ H_μ
Where H_ν^{-1} is admissible, the output representation change
exposes the literal right-Riesz form:
  H_ν^{-1} K_QED^ITCM = (-1)^s · R_{-2s}^stat ∘ H_μ

**Status hierarchy:**
  Maxwell Lorentzian Riesz factorization    :  ✓  (R₂± causal)
  QED static/reduced Riesz factorization    :  ✓  (R_{-2s}^stat spectral)
  QED Lorentzian causal Riesz factorization :  OPEN

NOTE: QED3 has NOT solved the Lorentzian causal-lift problem.
R_{-2s}^stat is a static/spectral factor, established after causal
orientation was erased. For s > 0, the Riesz order -2s is negative,
making the factor derivative/fractional-operator-like rather than
propagator-like — a qualitative difference from Maxwell's R₂±.

**Architectural parallel:**

                     sector factor            Riesz structure
  Objecthood:        I_sector                 T_POT
  Maxwell:           d  (local)               R₂±  (Lorentzian causal)
  QED (static):      H_μ (nonlocal)           R_{-2s}^stat (spectral/static)

The nonlocal Hankel factor is characteristic of the reduced
spectral/loop representation.

### QED4 — Representation-Covariant Riesz Factorization (CURRENT)

**Key distinction:**
  "Contains THIS literal Riesz operator" is NOT invariant (QED4.2).
  "Factors through the Riesz CLASS" CAN BE covariant (QED4.3).

**QED4 examples (6 Z3-verified):**

| # | Name | Status |
|---|------|--------|
| QED4.1 | Transported factorization is covariant | ✅ |
| QED4.2 | Literal Riesz visibility is NOT invariant | ✅ |
| QED4.3 | Riesz-class factorability IS covariant | ✅ |
| QED4.4 | Admissible rep change exposes sandwiched Riesz | ✅ |
| QED4.5 | Invertible rep change preserves information | ✅ |
| QED4.6 | Static reduction does NOT preserve causal info | ✅ |

**Emerging hierarchy:**

  literal visible Riesz factor
      ↓  representation dependent (QED4.2)
  Riesz-class factorability
      ↓  candidate invariant property (QED4.3)
  static reduction
      ↓  information loss (QED4.6)
  Lorentzian lift requires extra data (QED2.5)

The physically interesting property is:
  [K]_rep admits an admissible representative that factors
  through the Riesz class.
Not: K literally contains R.

**Important distinction (QED4.5 vs QED4.6):**
  Representation changes are invertible (info-preserving).
  Static reduction Π_red is NOT invertible (erases ± orientation).
  Therefore: representation transformation ≠ causal reduction.

### QED5 — Admissible Representation Classes and Conditional Lorentzian Lift (CURRENT)

**Purpose**: bridge from the quotient-level statement [K]_rep to the
still-open Lorentzian lift.

**QED5 examples (8 Z3-verified):**

| # | Name | Status |
|---|------|--------|
| QED5.1a | Representation equivalence is reflexive | ✅ |
| QED5.1b | Representation equivalence is symmetric | ✅ |
| QED5.1c | Representation equivalence is transitive | ✅ |
| QED5.2 | Factorability descends to the quotient [K]_rep | ✅ |
| QED5.3 | Reduction is NOT a representation isomorphism | ✅ |
| QED5.4 | Compatible sections give Lorentzian factorization | ✅ |
| QED5.5 | Operator lift ≠ factorization lift | ✅ |
| QED5.6 | Causal orientation requires extra data (ε) | ✅ |

**Key results:**
- [K]_rep is well-defined: ~_rep is an equivalence relation (QED5.1).
- RF_𝔑([K]_rep) is well-defined: factorability descends (QED5.2).
- Π_red ∉ Iso_rep: reduction is NOT a representation change (QED5.3).
- Conditional lift: compatible sections give K_L = R_L A_L (QED5.4).
- Operator lift ≠ factorization lift: factor structure > composite (QED5.5).
- Causal orientation is extra data: ε ∈ {+,-} required (QED5.6).

**Remaining open problem (maximally precise):**
Does the actual QED static factorization
  R_{-2s}^stat ∘ H_μ
admit an admissible, composition-compatible Lorentzian lift?
  R_{-2s}^stat ∘ H_μ  ←[Π_red]←  R_{-2s,E}^ε ∘ A_Lor
with correct typing, causal structure, covariance, bundle data,
and admissibility of A_Lor.

**Project status:**
  Maxwell    : manifest Lorentzian Riesz factorization          ✓
  QED/ITCM   : static Riesz factorization (Hankel-sandwiched)   ✓
  Rep theory  : factorability survives admissible isos           ✓
  Quotient    : [K]_rep Riesz-factorable is well-defined         ✓
  Reduction   : not invertible (Π_red ∉ Iso_rep)                ✓
  Lift        : requires compatible sections + causal ε          ✓
  QED Lor lift: OPEN (sharp frontier, all prerequisites earned)

### QED6 — Lorentzian Lift Audit (CURRENT)

**QED6.1 ✓**: Riesz-member availability — R_{-2s}^± exists for all s.
  Entire family (BGP normalization removes poles of γ^{(α-4)/2}).
  Imported from riesz_analytic_geometry_paper.kleis.
  At negative α: derivative distributions, not propagators.

**QED6.2 ✓**: Exact static image — Π_stat(R_{-2s}^±) = R_{-2s}^stat.
  Consistent with QED3 identification (-t²)^s = (-1)^s t^{2s}.
  Imported from riesz_causal_lift.kleis + pot_gravity_lorentzian_riesz.kleis.

**QED6.3 REVISED** (corpus audit + provenance correction):
  H_μ is a representation map (radial Fourier/Hankel), not automatically
  a physical sector operator. The bridge file classifies:
    δ = μ - ν = 0: exact Riesz (P_{νν} = I, no sector factor)
    δ ≠ 0: spectral-index deformation (sector content = P_{νμ} = H_ν^{-1}H_μ)

  **QED6.3a**: Establish H_μ = representation map (corpus-supported).

  **QED6.3b — Audit of the claimed physical QED index shift**:
    OLD CORPUS CANDIDATE: interacting QED ⟹ δ ≠ 0.
    INDEPENDENT DERIVATION: **δ = 0 IS THE BASELINE.**

    Three Z3-verified theorems (6.3b-1/2/3) establish:

    6.3b-1 ✓: K_ν = H_ν⁻¹ M_{Π(k²)} H_ν commutes with B_ν.
      (Ward reduction → scalar multiplier; multiplication commutes;
       same-order intertwining follows by spectral calculus.)

    6.3b-2 ✓: Nontrivial Π(k²) ≠ 0 does NOT imply ν_out ≠ ν_in.
      (Running spectral weight ≠ shift of Bessel order.)

    6.3b-3 ✓: Same-H_ν spectral multiplier cannot intertwine with
      a different B_μ where B_μ(K(x)) ≠ B_ν(K(x)).
      (Uses 6.3b-1 commutation + B_μ ≠ B_ν on range of K → contradiction.)

  **QED6.3c — Bessel-order rigidity on nondegenerate range**:
    UPGRADE from "baseline" to "uniquely forced":

    6.3c ✓: If K B_ν = B_ν K AND K B_ν = B_μ K, then
      B_μ(Kf) = B_ν(Kf) for all f (Z3-verified).
      Classical Bessel structure: (B_μ - B_ν)g = ((μ-ν)/y)g'.
      If (Kf)'(y₀) ≠ 0 for any f, y₀ > 0 → μ = ν exactly.
      Nondegeneracy is satisfied by any nontrivial spectral
      multiplier M_{Π(k²)}, so interacting QED always qualifies.

    CONCLUSION: δ = 0 is not merely the natural baseline; it is
    UNIQUELY FORCED for Ward-reduced QED with nonconstant range.
    The old corpus claim δ ≠ 0 is excluded, not just burden-reversed.

    BURDEN REVERSED: the old corpus claim (§9.3–9.4: running coupling
    = Bessel index shift) is not derived from standard QED. Possible
    source of conflation: dimensional regularization d = 4 - 2ε gives
    ν(d) = d/2 - 1, but that is a regulator shift, not an interaction shift.

    CONSEQUENCE: at δ = 0 the troublesome P_{νμ} disappears.
    The QED Lorentzian-lift problem simplifies to the already-
    characterized causal-lift: R_{-2s}^stat ← R_{-2s}^±.

  Also revised:
    - QED3.4 example renamed: "Hankel transform is algebraic right factor"
    - QED3 summary: physical sector = I for δ=0, P_{νμ} for δ≠0

  Revised architectural table:
                       sector structure         Riesz structure
    Maxwell:           d  (local)               R₂±  (Lorentzian causal)
    Pure ITCM weight:  I                        R_{-2s}^stat
    Ward-reduced QED:  A_{Π,s}                  R_{-2s}^stat
    QED (δ≠0):         P_{νμ} = H_ν^{-1}H_μ    R_{-2s,μ}^stat
    Note: δ≠0 row must defeat rigidity theorem (6.3c).
          A_{Π,s} = H_ν⁻¹ M_{Π(k²)/k^{2s}} H_ν (same-sector spectral dressing).

  **QED6.4 — Same-Order Spectral Factorization (93/93)**:

    KEY DISTINCTION: δ = 0 kills the index-shift factor P_{νμ} but does
    NOT force A_stat = I. The pure ITCM power weight T_s = R_{-2s}^stat
    collapses, but the Ward-reduced QED multiplier M_{Π(k²)} generally
    differs from M_{k^{2s}}.

    6.4a ✓: If M_Π = M_R ∘ M_A (spectral factorization), then
      K_red = R_stat ∘ A_stat (Hankel-dressed factorization inherits).
      Middle cancellation: H_ν H_ν⁻¹ = I between the two factors.

    6.4b ✓: δ = 0 does NOT imply A_stat = I (countermodel exists).
      A nontrivial same-order spectral quotient is consistent.

    6.4c ✓: Pure-Riesz collapse K_red = R_stat requires explicitly A_stat = I.
      Identifies the exact extra premise for the pure causal-lift case.

    CONSEQUENCE: the old "at δ=0, problem collapses to pure Riesz lift"
    was premature. It holds only for pure power-weight, not general QED.

  **QED6.5 — Admissibility of the Spectral Quotient (98/98)**:

    Three distinct questions hidden inside "admissibility":
    IR regularity, representative dependence, and R₀ endpoint collapse.

    6.5a ✓: On-shell representative (Π_R(0)=0) gives admissible quotient.
      F_QED(ρ) = ∫x(1-x)ln[1+ρx(1-x)]dx, F'(0) = 1/30.
      Therefore Π_R(k²) = C·k² + O(k⁴), so a_s ~ C·k^{2-2s}.
      For s < 1 (including dim-reg s = ε/2 → 0): no IR obstruction.

    6.5b ✓: Quotient bounded near physical s→0 specialization.
      Existence of well-defined factorization K_Π = R_stat ∘ A_stat
      with nonzero quotient confirmed.

    6.5c ✓: Representative-dependence OBSTRUCTION.
      Π → Π + C₀ adds singular C₀·k^{-2s} for Re(s) > 0.
      Quotient admissibility is NOT Q-class invariant.
      Clean quotient requires canonical on-shell Π_R(0) = 0.

    6.5d ✓: R₀ ENDPOINT COLLAPSE. s → 0 ⟹ R_{-2s}^stat → I.
      K_Π = I ∘ A_{Π,0} = A_{Π,0}. Factorization becomes trivially
      true but nontrivially empty — no staging separation survives.
      This is the RF6 warning made concrete for QED.

    6.5e ✓: TANGENT-FAMILY nontriviality.
      ∂/∂s k^{2s}|_{s=0} = 2 ln k ≠ 0. Physical one-loop QED retains
      the tangent of the Riesz family at R₀, not a member R_α.
      Bridge formula: [1-(1+ρu)^{-ε}]/ε → ln(1+ρu) is precisely this.

    TWO RIESZ APPEARANCES IN QED:
      R_{-2s}^stat : regularization/analytic-continuation family (→ I at s=0)
      R₂           : physical photon causal propagation (D_dressed ~ R₂ ∘ A_Π)
      These are structurally different and should not be conflated.

  **QED6.6 — Lorentzian Lift and Physical Causal Riesz Staging (108/108)**:

    CRITICAL CORRECTION: standard QED photon propagator is Feynman, not R₂±.
    D₀^F(q) = -ig_μν/(q²+iε). The Riesz causal dictionary identifies R₂±
    with retarded/advanced Green functions. Writing D_dressed^F = R₂± ∘ A_Π
    without proof would repeat the causal-semantic mistake just corrected.

    Branch (a): Regulator-family Lorentzian lift
      6.6a-1 ✓: Finite-s lift is conditional on compatible sections.
        QED5.4 specialized — not a new existence proof.
      6.6a-2 ✓: R₀⁺ = R₀⁻ = δ₀. Both causal orientations coincide
        at α=0. No causal distinction survives at the regulator endpoint.
      VERDICT: R_{-2s} branch is analytic continuation, not physical
        propagation. May admit finite-s lift, but moot at s=0.

    Branch (b): Physical dressed photon factorization
      6.6b-1 ✓: D_eff^F = D₀^F ∘ A_Π^F (Dyson/transverse).
        Standard QED, uses Feynman propagator.
      6.6b-2 ✓: D₀^F ≠ R₂⁺ and D₀^F ≠ R₂⁻.
        Feynman is NOT a single causal Riesz member.
      6.6b-3 ✓: D_eff± = R₂± ∘ A_Π± (conditional on retarded/advanced).
        THIS is the actual candidate for causal Riesz staging.
      6.6b-4 ✓: If supp(A f) ⊆ J⁺(supp f), then supp(R₂± ∘ A f) ⊆ J⁺(supp f).
        Uses Sub for ⊆ (not equality), J⁺ monotonicity + transitivity.
        Passed adversarial support-typing audit.

    Branch (c): POSITIVE CLOSURE — causal dressing from QED microcausality
      6.6c-1 ✓: Retarded polarization from microcausality.
        Π_R = -iθ(x⁰)⟨[j^μ(x),j^ν(0)]⟩, spacelike commutativity
        → supp(Π_R f) ⊆ J⁺(supp f). Imported QFT, verified consequences.
        Uses Sub for ⊆ throughout. Passed adversarial audit.
      6.6c-2 ✓: Causal Dyson dressing.
        D_R = D₀R + D₀R ∘ Π_R ∘ D_R = D₀R ∘ A_Π^R
        where A_Π^R = I + Π_R ∘ D_R.
      6.6c-3 ✓: A_Π^R IS RETARDED (DERIVED, not assumed).
        supp(I(f)) ⊆ J⁺(supp f)         [I local, J⁺ closure]
        supp(Π_R(D_R(f))) ⊆ J⁺(supp f)  [composition chain]
        support-of-sum rule closes. Uses Sub throughout.
        (Repaired from earlier equality-based version that was tautological.)
      6.6c-4 ✓: PHYSICAL CAUSAL RIESZ FACTORIZATION (retarded).
        D_R = R₂⁺ ∘ A_Π^R (in transverse massless sector).
      6.6c-3A ✓: Advanced dressing is advanced (DERIVED).
        supp(A_Π^A f) ⊆ J⁻(supp f). Same structure as 6.6c-3 with J⁻.
        Uses Sub throughout.
      6.6c-4A ✓: PHYSICAL CAUSAL RIESZ FACTORIZATION (advanced).
        D_A = R₂⁻ ∘ A_Π^A (in transverse massless sector).

    *** QED LORENTZIAN CAUSAL RIESZ FACTORIZATION: DERIVED ***
    Both ± branches explicitly verified, not "by analogy."

    Provenance (four-line chain):
      microcausality        → Π_R retarded, Π_A advanced    (imported QFT)
      standard causal QED   → D_R, D_A satisfy Dyson        (imported)
      support algebra       → A_Π^R retarded, A_Π^A advanced (Kleis/Z3)
      D₀R=R₂⁺, D₀A=R₂⁻    → D_R=R₂⁺∘A_Π^R, D_A=R₂⁻∘A_Π^A (Kleis/Z3)
    NOT claimed: nonperturbative existence of exact D_R, D_A.

    SIX RIESZ ROLES IN QED:
      R_{-2s}^stat     : analytic-regulator family
      ∂_s R_{-2s}|₀    : logarithmic one-loop tangent
      R₂⁺              : retarded photon propagation (Riesz staging)
      R₂⁻              : advanced photon propagation (Riesz staging)
      A_Π^R             : retarded interaction dressing
      A_Π^A             : advanced interaction dressing

    FINAL STATUS (110/110, QED6 FROZEN):
      Maxwell Lorentzian causal Riesz factorization   : ✓ (R₂± ∘ d)
      QED static/reduced Riesz factorization          : ✓ (QED3)
      QED same-order rigidity (δ=0)                   : ✓ (QED6.3b/c)
      QED regulator R₀ collapse                       : ✓ (QED6.5d)
      QED Feynman ≠ causal Riesz                      : ✓ (QED6.6b-2)
      QED LORENTZIAN CAUSAL RIESZ FACTORIZATION (+)   : ✓ (QED6.6c-4)
      QED LORENTZIAN CAUSAL RIESZ FACTORIZATION (−)   : ✓ (QED6.6c-4A)

**Total: 110/110 Z3-verified examples (RF1-RF5, RF4F, MX1-MX7, QED1-QED6.6c-4A).**
**QED6: FROZEN. Both ± branches verified. Support uses Sub (adversarial audit passed).**

**PREPRINT CORRECTION (2026-09-08):**
  docs/papers/revised/pot_renormalization_paper.kleis — four surgical edits:
  1. Table: "Running of coupling constants with energy scale" →
     "General unequal-order ITCM transmutation; QED running enters
     through the scale-dependent weight w(k, μ_R), not through a
     Bessel-order shift"
  2. §running paragraph: removed "this is an index shift" claim,
     replaced with [K_ν, B_ν] = 0 and μ = ν for Ward-reduced QED;
     added dimensional-regularization remark (ν(d) = d/2 - 1 is
     regulator effect, not interaction content)
  3. α running paragraph: "is the ITCM index shift in action" →
     "is encoded in the scale dependence of the QED spectral multiplier"
  4. Formalization summary: "intertwining index shift" → "general
     intertwining structure" + note citing QED6 (110 examples)
  5. Conclusion: added sentence citing 110 Riesz factorization examples

**The session's most important result**: RF1.4's abstract distinction
(set-theoretic ≠ admissible factorability) has become the central
theorem-generating mechanism. The Riesz algebra says R₃ = R₂∘R₁;
the ontology does not automatically say R₃∘A ≡ R₂∘(R₁∘A) admissibly.

Conceptual payoff: persistent identity has led directly to the
unresolved dynamical-selection problem of POT itself. The objecthood
problem did not need a new ontology; it exposed exactly where the
existing ontology stops determining physics.

Road map (updated, post full corpus audit):
  enriched fibers                    earned
  → transport covariance law         earned
  → K = G± identification           NEGATIVE (obstruction)
  → connection law → D'U = UD       KLEIS-VERIFIED (B3c-1)
  → D² covariance                   KLEIS-VERIFIED (B3c-2)
  → V'U = UV (zeroth-order)         OBSTRUCTION (B3c-3)
  → B3d: what determines V?         CLOSED (nothing earned does)
  → B3e: K_E^free → Hadamard → V?   CLOSED NEGATIVE (circular)
  → B3f: K_E^phys / Q∘K / ITCM?     CLOSED NEGATIVE (15-paper audit)
  → SURVIVING: A(Q∘K) →? G±_phys    OPEN (Riesz coherence §9)
  → P'U = UP                        KLEIS-VERIFIED conditional (B3c-2)
  → G'U = UG                        KLEIS-VERIFIED (B3c-0, REVERSAL)
  → quotient/local-net isomorphism   KLEIS-VERIFIED (B3a-1, B3a-2)
  → pairing compatibility            KLEIS-VERIFIED conditional (B3b)
  → symplectic transport
  → sector/object test (B3–B7)

Methodology: type first → availability second → construction only
if earned.

### Published

**Riesz kinematical coherence paper** published to kleis.io:
- `riesz_kinematical_coherence_paper.pdf` + 4 companion theory files
- `pot_operator_constraints_note.pdf` updated with [Atik2026i] status changes
- Both deployed to Cloudflare Pages (Production)

### New research direction: Virtual Work and Stability in POT

**Theory files:**
- `theories/pot_virtual_work_stability.kleis` (framework + Step 1 result)
- `theories/pot_tangent_space_step1.kleis` (Z3-verified structures)

Key insight: POT's δS[φ;η]=0 is structurally analogous to the principle
of virtual work δW=0. This provides a four-layer separation from
mechanics of materials: admissibility → stationarity → constitutive → stability.

**Central question:** Can POT define a stable observable structure without
adding dynamics?

**Steps 1–3 RESOLVED (scalar sector)**

Step 1: ker(dQ) route CLOSED (Q ill-typed on field space).
  Induced-constraint audit NEGATIVE (no field constraint beyond test space).
  RESULT: T_{φ₀} A_POT = V_test for every φ₀ ∈ F_action.
  Typing: φ₀ ∈ F_action = C∞(M,ℝ), η ∈ V_test = C∞_c(M,ℝ).
  Physical solutions need NOT have compact support.

Step 2: P = □_g - U is linear and φ-independent.
  RESULT: L_{φ₀} = P (Jacobi operator = operator itself).
  Base point drops out entirely.

Step 3: L G± = P G± = I — ALGEBRAICALLY INHERITED.
  Consequence of L = P + action paper's Green inversion.
  Not a new theorem.

Conceptual result (POT/variation mathematics finished through linearization):
  POT constrains P → derives δS = 0 → variations unrestricted
  → L_{φ₀} = P → all ALGEBRAIC properties transfer
  → OPEN: functional-analytic properties (boundedness, stability)

**Steps 3A–4A CLOSED (inherited functional analysis)**

Step 3A CLOSED (Bär §3.3): smooth mapping properties.
  G+ : C∞_c → C∞_spc,  G- : C∞_c → C∞_sfc
  Extensions Ḡ± on past/future-compact classes (two-sided inverses).
  Continuous in LF/Fréchet topologies. No new mathematics.

Step 3B CLOSED (Bär–Tagne Wafo): finite-energy Sobolev completion.
  FE^k_sc(M,t) = C⁰_sc(t(M), H^k(Σ_•)) ∩ C¹_sc(t(M), H^{k-1}(Σ_•))
  E_k(u,t) = ||u|_{Σ_t}||²_{H^k} + ||∇_ν u|_{Σ_t}||²_{H^{k-1}}
  Forcing: L²_loc,sc(t(M), H^{k-1}(Σ))
  Thm 13: u ↦ (u|_Σ, ∇_ν u|_Σ, Pu) is TVS isomorphism.
  Bridge: G+ f (smooth) = unique FE solution with zero past Cauchy data;
  by uniqueness + density → continuous Sobolev extension.

Step 4A CLOSED (Bär–TW Thm 8 + Cor 17): finite-slab energy estimate.
  E_k(u,t₁) ≤ e^{C(t₁-t₀)} E_k(u,t₀) + ∫ e^{C(t₁-s)} ||Pu||²_{H^{k-1}} ds
  For zero retarded data:
    sup E_k(η,t)^{1/2} ≤ e^{CT/2} ||f||_{L²_t H^{k-1}_x}
  Literature-native mapping (corrects provisional L¹→L∞):
    G+ : L²_t H^{k-1}_x → C⁰_t H^k_x ∩ C¹_t H^{k-1}_x
  Input-to-state: f ∈ L²_t H^{k-1} → (η,∇_ν η) ∈ L∞_t(H^k × H^{k-1})
  Genuine finite-horizon input-to-state boundedness theorem.

Inherited chain CLOSED:
  POT → P → L=P → G± → FE^k_sc completion → energy bound

**NEXT TARGET: Step 4B (Global Stability — Splits Three Ways)**

Global stability is NOT one question. Homogeneous and forced stability
are fundamentally different.

**4B-H: RESOLVED — Spectral–Coercivity Classification Theorem**

  Static splitting: P = □_g - U  →  ü + Au = 0, A = A† on H.
  (A is Laplace-type + potential with lapse/measure structure;
  NOT generically -Δ + U — that is flat/ultrastatic only.)

  FOUR-CASE CLASSIFICATION by σ(A):

    I.   inf σ(A) = μ² > 0       → coercive, uniformly bounded (||U||=1)
    IIa. A ≥ 0, ker A ≠ 0       → exact zero-mode drift u(t) = u₀ + tv₀
                                   → Step 5 quotient may restore coercivity
    IIb. A ≥ 0, ker A = 0,      → gapless; sin(t√λ)/√λ → t as λ→0
         inf σ(A) = 0              → no mode to quotient; needs decay/dispersion
    III. inf σ(A) < 0            → exponential instability (e^{κt})

  Flat witness: A_m = -Δ + m².  m² > 0 → I, m² = 0 → IIb, m² < 0 → III.
  Recovers massive/massless/tachyonic as DERIVED trichotomy.

  CAUTION: A = -Δ + m² is flat/ultrastatic only. On general static (M,g):
    - U < 0 somewhere ⇏ inf σ(A) < 0 (kinetic term may compensate)
    - U > 0 without uniform bound ⇏ spectral gap

  LOWER-ORDER FREEDOM OBSTRUCTION (negative result):
    POT kinematics ⇏ sign(inf σ(A)).
    The action paper states characteristic geometry determines the principal
    symbol but NOT the zeroth-order term U(x). It lists U=0, U=m², and
    curvature-coupled alternatives as different theories with the same
    POT-derived causal structure. Flat witness: A_m for m² ≷ 0 all share
    the same principal symbol.
    Therefore: current scalar POT cannot universally imply A ≥ 0 or A ≥ μ²I.
    Stability is SECTOR-DEPENDENT:
      POT → causal geometry + A=A† → U (sector physics) → σ(A) → class

  4B-H is a CONDITIONAL classification theorem, not a universal stability
  result. This is consistent with the permissiveness thesis.

**4B-F: Forced input-output stability**
  CRITICAL COUNTEREXAMPLE: even spectrally stable, positive-energy
  conservative systems fail global L²-BIBO under resonant forcing.
    Harmonic oscillator: f(t)=sin(ωt) → q(t) grows linearly.
    ||output||_{L∞_t E} / ||f||_{L²_t} ~ √(T/2) → ∞.
  Therefore: G+ : L²(ℝ_t; H^{k-1}) ↛ L∞(ℝ_t; E^k) globally.
  The failure is NOT instability — it is resonant energy pumping.
  Natural global estimate via Duhamel: L¹_t → L∞_t (not L²→L∞).

**4B-D: Dispersive/damping improvements**
  When does local energy decay improve L¹_t to L² or L^p?
  Requires spectral/scattering analysis beyond abstract estimates.

**THE OLD STABILITY HIERARCHY IS KILLED:**
  "variational ⟹ spectral ⟹ BIBO" does NOT hold in general.
  Harmonic oscillator: spectrum on imaginary axis ✓, δ²S > 0 ✓,
  conserved energy ✓, but global BIBO fails ✗.
  These are DIFFERENT AXES, not a linear chain.

For POT objecthood, the right primitive is:
  BOUNDED HOMOGENEOUS EVOLUTION OF IDENTIFYING PERTURBATIONS
  (forced robustness is a separate question).

Three-layer separation:
  Layer 1 (POT): P=P†, G±, causal geometry — DERIVED
  Layer 2 (PDE): G± : X → Y, energy estimate — INHERITED (Bär–TW)
    X = L²_t H^{k-1}_x,  Y = C⁰_t H^k_x ∩ C¹_t H^{k-1}_x
  Layer 3 (global stability — three axes):
    3a. Homogeneous: sup ||U(t,s)|| < ∞
    3b. Forced: L¹_t → L∞_t via Duhamel
    3c. Dispersive: improvements from local energy decay

**Step 5A/5B CLOSED (standard spectral theory):**

  5A. Hilbert quotient: A = A† ≥ 0, N = ker A. H = N ⊕ N⊥.
      H/N ≅ N⊥. A_phys = A|_{D(A) ∩ N⊥}.

  5B. Quotient coercive ⟺ spectral gap:
      ⟨Au,u⟩ ≥ μ²||u||² ∀u ⊥ ker A  ⟺  σ(A) ⊂ {0} ∪ [μ²,∞).
      Quotienting does NOT create a gap — it reveals one.

      Case IIa splits:
        σ(A) = {0} ∪ [μ²,∞)  → quotient restores Case I
        0 accumulation point  → inf σ(A_phys) = 0, collapses to IIb

**Step 5C CLOSED (NEGATIVE — Scalar Gauge-Identification Obstruction):**

  Current POT supplies no nontrivial scalar gauge action
    G_gauge ↷ F_action = C∞(M,ℝ).
  The expression T_{φ₀}(G_gauge · φ₀) is not an established scalar object.
  ker A =? T_{φ₀}(G_gauge · φ₀) cannot be proved.
  No scalar zero mode may be discarded as gauge from current theory.

  RELATED STANDARD THEOREM:
    If g_ε preserves action/source: P(g_ε φ₀)=J, then P ξ=0.
    So T_{φ₀}(G_sym · φ₀) ⊆ ker P. But converse FALSE.

  KEY DISTINCTION: symmetry ≠ gauge.
    Scalar shift φ→φ+c may be a symmetry, but calling it gauge
    requires POT to prove φ and φ+c observationally identical.
    Translational zero mode: position is not gauge — one studies
    ORBITAL stability instead.

**NEXT TARGET: Step 5D — Identity and Persistence (4 sub-steps)**

  PersistentClass.project was using Q on scalar fields — but Step 1
  proved Q does not act on F_action. That smuggles in a missing map.
  PersistentClass rewritten as candidate vocabulary only.

  THREE DISTINCT RELATIONS (do not conflate):
    gauge equivalence (φ,φ+c undetectable) ≠
    symmetry relation (φ→φ(x-a) = different state) ≠
    object-identity equivalence (same "kind" of object)

  5D1. IDENTITY MAP — I_spec CLOSED (persistent, non-separating)
       5D1a: ✓ j^μ(φ,φ)=0 → not identity map. E too coarse.
       5D1b: ✓ I_spec = spectral energy measure μ_z(Δ).
       5D1c: ✓ I_spec ∘ U_t = I_spec (spectral rotation).
       5D1d: ✗ CLOSED NEGATIVELY. S¹ counterexample:
             u₁ = cos x + cos 2x  vs  u₂ = cos x + sin 2x.
             Same μ_z but z₂ ∉ O(2)·z₁.
             Defect: loses eigenspace orientation + cross-sector phase.
       5D1e: fibers too coarse for identity.
       5D1f: relational-invariant ladder (I₁,I₂,I₃) noted.
             Bispectrum (I₃) restores relative phase modulo
             translations, BUT we have not earned translation
             as identity relation. Don't promote prematurely.

       Requirements for ANY candidate I:
         Persistence, Nontriviality, Rep-independence,
         Separation, Stability-compatibility, Composition-sensitivity.

       LITERATURE SURVEY COMPLETED. Two programs:
         INVARIANT ROUTE: G known → separating invariants
           (invariant theory, bispectrum/Kakarala, scattering/Mallat,
            orbital stability/GSS). All require G as input.
         SECTOR ROUTE: G unknown → derive sectors first
           (AQFT/DHR: observables → sectors → composition → G,
            Koopman: state evolution → coherent structures,
            Groupoids/stacks: when coarse quotient inadequate).
         POT needs the SECTOR ROUTE.

       DHR is the closest conceptual match:
         observable algebra → inequivalent representations →
         superselection sectors → composition/statistics →
         tensor category → gauge group (DR reconstruction).
       Compare POT: structure → ??? classes → composites → ??? G.
       The group appears DOWNSTREAM in both.

       5D-S1: OBSERVABLE-ALGEBRA AUDIT — COMPLETED.

       RESULT: Observable-Algebra Obstruction theorem.

       Q is not one object. Five distinct Q-like maps in corpus:
         Abstract K-Q: FormalExpr → Observable (Level 0, set quotient)
         Projection-gauge: V → O (Level 0+, fiber-preserving group)
         Renormalization Bridge: Laurent V → V (Level 1, linear quotient)
         Riesz S_α: C_α → End(V) (Level 1, module quotient)
         Factorization: Q as kernel factor (Level 0, congruence untested)

       Level 1 (linear/module quotient) EARNED.
       Level 2+ (algebra/monoid quotient) BLOCKED.

       EXPLICIT COUNTEREXAMPLE (Laurent multiplication):
         f(ε) = ε⁻¹, g(ε) = ε.
         Q(f) = 0 (f ~_Q 0), but Q(fg) = Q(1) = 1 ≠ 0.
         ker Q is NOT an ideal under ordinary Laurent product.

       Key negatives from full corpus audit:
         - No "observable algebra" phrase anywhere
         - ker Q never called ideal/Lie ideal/normal subgroup
         - Factorization monoid congruence untested
         - Projection-gauge quotient lattice explicitly OPEN
         - Action paper does not use K-Q's Q at all

       NAIVE QUOTIENT-ALGEBRA ROUTE TO DHR: BLOCKED.

       5D-S2: FIBER-INVARIANT ALGEBRA — COMPLETED.

       KEY ISOMORPHISM: O_Q ≅ Fun(X/~_Q, ℂ).
       Every F ∈ O_Q factors uniquely through Q.

       S2a: ✓ well-typed for any set map Q : X → O.
       S2b: ✓ separates distinct Q-fibers (corrected).
            Q(x)≠Q(y) ⟹ ∃F ∈ O_Q with F(x)≠F(y).
       S2c: ✓ equivalence: T*O_Q ⊆ O_Q ⟺ ~_Q respected by T_t
            (collapses exactly onto Step 5D2; no new dynamics).
       S2d: ✗ representation theory = evaluation functionals
            = quotient points back. No new sectors.
       S2e: OPEN — localization/composition (→ S3).
       S2f: ✗ O_Q ≅ Fun(X/~_Q, ℂ). Tautological rewriting.

       FIBER-ALGEBRA NON-ENRICHMENT THEOREM:
         Manufacturing a *-algebra from fibers is always possible
         but adds no identity information beyond the quotient.

       TWO SHORTCUTS KILLED:
         S1: quotient algebra → blocked (congruence fails)
         S2: invariant functions → tautological (no new info)

       5D-S3: CAUSAL LOCALIZATION AUDIT — ACTIVE.

       TWO ROUTES:

       S3-Q: localization through projection Q — ALREADY NEGATIVE.
         Projection-gauge paper: Q may be nonlocal. Fiberwise
         locality (Qf)(x) = q_x(f(x)) is an ADDITIONAL HYPOTHESIS.
         By derived-vs-postulated criterion: Q-locality not earned.

       S3-PG: localization through P and causal propagator — PROMISING.
         POT already has: P = □_g - U (self-adjoint), G±,
         E = G⁺-G⁻ with supp(Ef) ⊆ J(supp f), E† = -E.

         CONSTRUCTION (to be proved rigorously):
           D(O) = C∞_c(O)
           V = C∞_c(M) / P C∞_c(M)
           V(O) = im( C∞_c(O) → V )
           σ([f],[g]) = ∫ f · Eg · dvol_g  (presymplectic form)
           O ↦ (V(O), σ) = local presymplectic net

         ISOTONY: O₁⊆O₂ ⟹ V(O₁)⊆V(O₂). Inherited.
         CAUSAL INDEPENDENCE: O₁⊥O₂ ⟹ σ=0. From supp E.

         LOCAL POISSON ALGEBRA: A_cl(O) = Sym(V(O)), {·,·} from σ.
         CCR/Weyl quantization = optional representation layer.

       SCORECARD:
         S3a: causal support from Riesz/Green              ✓
         S3b_Q: Q-locality derived                         ✗
         S3b_PG: regional presymplectic structure           PROMISING
         S3c: isotony                                       appears inherited
         S3d: causal independence                           appears inherited
         S3e: CCR quantization                              optional layer

       KEY INSIGHT: APOT emerges from P/G±/E causal propagator,
       NOT from Q-fibers. This explains why S1 and S2 kept dying.
       The algebra was in the CAUSAL PROPAGATOR all along.

       S3-PG RESULT: Scalar Causal-Net Theorem (math derived).
         Global symplecticity (not merely presymplectic):
           σ([f],[g])=0 ∀g ⟹ Ef=0 ⟹ f∈im P ⟹ [f]=0.
         Consistent with Step 5C (no scalar gauge degeneracy).
         V(O) = localized linear observables on solution space.

       EPISTEMIC LAYERING:
         Layer A (POT-derived):    P = P†, P = □_g - U
         Layer B (external PDE):   G±, E, ker E = im P, support
         Layer C (Kleis-derived):  quotient well-def, symplecticity,
                                   isotony, causal independence
         Layer D (algebra net):    O ↦ A_cl(O) = Sym(V(O))

       ScalarCausalNet STRUCTURE CREATED in pot_virtual_work_stability.kleis
       with APOT-1 through APOT-6:
         APOT-1: quotient well-definedness (both arguments)
         APOT-2: antisymmetry (from E† = -E)
         APOT-3: nondegeneracy / global symplecticity
         APOT-4: isotony (test-function support inclusion)
         APOT-5: causal independence (E support + disjointness)
         APOT-6: Poisson locality (Leibniz extension; structural)

       TYPING CORRECTION APPLIED:
         E : TestFn → ScField  (NOT TestFn → TestFn)
         ⟨·,·⟩ : TestFn × ScField → Scalar
         This prevents the input/output-space collapse caught earlier.

       EPISTEMICS CORRECTED:
         APOT-1 through APOT-5 are NOT axioms — they must be
         DERIVED from Layer B axioms. Currently stated as proof
         sketches with derivation chains. When formalized as
         example blocks, a passing kleis test means Z3 derived them.

       MISSING LAYER B BRIDGES (now added):
         - Bilinearity of pairing (B8)
         - Linearity of E (B9)
         - omega definition as ⟨f, Eg⟩ (B10)
         - Containment transitivity (R1) — needed for APOT-4
         - Causal-disjointness heredity (R2) — needed for APOT-5

       DERIVATION CHAINS:
         APOT-1: ω(f+Ph, g) = ⟨f+Ph,Eg⟩ = ⟨f,Eg⟩+⟨Ph,Eg⟩ = ω(f,g)
                 (uses B2: ⟨Ph,Eg⟩ = 0 i.e. PE=0 via self-adjointness)
         APOT-1b: ω(f, g+Pk) = ⟨f, E(g+Pk)⟩ = ⟨f,Eg⟩ (uses B3: EP=0)
         APOT-2: ω(f,g) = ⟨f,Eg⟩ = -⟨g,Ef⟩ = -ω(g,f)  (B4: E†=-E)
         APOT-3: ω(f,·)=0 ∀· → ⟨·,Ef⟩=0 ∀· → Ef=0 → [f]=0
         APOT-4: supp f ⊆ O₁ ⊆ O₂ → supp f ⊆ O₂ (R1: transitivity)
         APOT-5: O₁⊥O₂ + supp⊆ → supp f ⊥ supp g (R2) → ω=0 (B5)

       NEXT: formalize APOT-1–5 as Kleis example blocks and run
       kleis test. A PASSING TEST = Z3 DERIVED APOT FROM LAYER B.
       Then freeze Scalar Causal-Net Theorem.
       After that: do persistent identity sectors emerge?

  ALGEBRAIC PROJECTED ONTOLOGY THEORY (APOT) — emerging target.

       APOT STATUS: PROGRAMMATIC / UNPROVED.

       The algebraic turn was NOT an initial philosophical assumption.
       It was FORCED by successive failures:
         stability math → "stable what?" → spectral identity fails
         → invariant route needs G → quotient-algebra obstruction
         → fiber-algebra non-enrichment → local relational structure

       AQFT:     R ↦ A(R)  POSTULATED subject to axioms.
       candidate APOT:
         kernel geometry → causal localization → R ↦ A_POT(R)
         TO BE DERIVED from POT structure.

       DERIVED-vs-POSTULATED CRITERION:
         "APOT" is earned ONLY if POT/Riesz kernel architecture
         canonically induces R ↦ A_POT(R) satisfying isotony
         and causal compatibility. If the net must be independently
         assumed, APOT is only AQFT-like reformulation.

       S3-SUCCESS: (K, Q, supp R_α, causal geometry) ⟹ {A_POT(R)}
         with isotony + causal independence.
         Then: POT → APOT is a derived development.

       S3-FAILURE: regional algebra requires new independent axioms.
         Then: APOT is inspirational analogy, not a theorem.

  5D2. DYNAMICAL COMPATIBILITY (OPEN)
       φ ~_id ψ ⟹ S_t φ ~_id S_t ψ
       Required for evolution to descend to F/~_id.
       Without this, "stability of identity class" is undefined.

  5D3. GROUP REALIZATION (optional, not assumed)
       If ~_id = orbit relation of isometric G_id:
         d_{G_id}(φ,φ₀) = inf_g ||φ - g·φ₀||
       Orbital stability in the GSS framework.
       Group is INPUT structure, not automatic.

  5D4. POT DERIVATION (OPEN — the "what is a body?" question)
       Does current POT derive I, ~_id, or G_id?
       Conserved pairing says SOMETHING persists.
       It does NOT say which configurations = "same object."

  THE IDENTITY-MAP PROBLEM:
    Does current POT derive a map I : F_action → I whose fibers
    are persistent-structure classes?

  Current state:
    Stability mathematics: CLOSED (Steps 1–5C).
    "Stable WHAT?": OPEN (Step 5D).
  This is exactly where the original "what is a body?" question
  was hiding.

**Attack sequence:**
1. ~~Admissible tangent variations~~ ✅ T_{φ₀}A = V_test
2. ~~Linearized (Jacobi) operator~~ ✅ L_{φ₀} = P
3. ~~Green-response relation~~ ✅ algebraically inherited
3A. ~~Smooth mapping properties~~ ✅ Bär §3.3
3B. ~~Finite-energy completion~~ ✅ Bär–Tagne Wafo (FE^k_sc)
4A. ~~Finite-slab energy estimate~~ ✅ Bär–TW Thm 8 + Cor 17
4B-H. ~~Homogeneous stability~~ ✅ conditional spectral classification
      + Lower-Order Freedom Obstruction (POT ⇏ sign inf σ(A))
5A. ~~Hilbert quotient~~ ✅ H/ker A ≅ (ker A)⊥
5B. ~~Quotient coercivity~~ ✅ ⟺ spectral gap
5C. ~~Scalar gauge identification~~ ✅ NEGATIVE (no gauge action)
5D. Identity and persistence ← NEXT TARGET (4 sub-steps)
    5D1: identity map I, 5D2: dynamical compatibility,
    5D3: group realization (optional), 5D4: POT derivation
4B-F. Forced I/O stability (L¹_t → L∞_t via Duhamel)
4B-D. Dispersive/damping improvements (addresses Case IIb)
6. Prove persistence of observable invariants
7. Test nonfactorizable coupled kernels

State of play:
  ✓ Steps 1–5C (entire inherited + negative-result chain CLOSED)
  ✓ Old stability hierarchy REFUTED (counterexample)
  ✓ POT stability: sector-dependent (Lower-Order Freedom Obstruction)
  ✓ Scalar gauge quotient: unavailable (Gauge-Identification Obstruction)
  ○ Step 5D — orbital stability / G_obs (the "what is a body?" question)
  ○ Steps 4B-F/D, 6–7 — downstream

### Previous session headline (preserved)

**S_R[ D^n E_α ]_Δ = 0 for ALL n ≥ 1.**

Riesz-family coefficient coherence is kinematical — automatically
satisfied for any connection, without field equations.

### The discovery

Before algebraic collection, the AST expressions appeared non-zero:
- O(0,1) DDC: 160 raw terms → **0 after collection**
- O(0,1) CC:   24 raw terms → **0 after collection**
- O(1,0) DDC: 160 raw terms → **0 after collection**
- O(1,0) CC:   24 raw terms → **0 after collection**
- O_{(01)} DDC: 320 raw terms → **0 after collection**
- O_{(01)} CC:   48 raw terms → **0 after collection**
- O_{[01]} DDC: 320 raw terms → **0 after collection**
- O_{[01]} CC:   48 raw terms → **0 after collection**
- A-block CC:    8 raw terms → **0 after collection**
- A-block DDC:  80 raw terms → **0 after collection**
- B-block CC:   16 raw terms → **0 after collection**
- B-block DDC:  80 raw terms → **0 after collection**

Individual terms are genuinely non-zero (U8 = K1 has 14 collected terms,
|coeff| = 2.5). The cancellation is structural: hundreds of terms with
opposite signs combine to zero. Both blocks vanish independently.

### The proof (Zero-Order Coefficient Operator Theorem)

The all-orders result follows from ONE operator-theoretic fact:

Define the coefficient operator (before evaluating at coincidence):

    Φ̂_n[f](z) := Σ_{S⊆[n]} (-1)^{|S|} ∂_S D_{S̄} f(z)

THEOREM: Φ̂_n is zeroth order in f, i.e., Φ̂_n[f] = M_n · f.

PROOF (by induction): Split on the innermost index μ₁:

    Φ̂_{n+1}[f] = -∂_{μ₁}(Φ̂_n[f]) + Φ̂_n[D_{μ₁} f]

If Φ̂_n[f] = M_n·f by induction, then:

    = -(∂_{μ₁} M_n)·f − M_n·(∂_{μ₁} f) + M_n·(∂_{μ₁} f + B_{μ₁} f)
    = [-(∂_{μ₁} M_n) + M_n · B_{μ₁}] · f

The ∂_{μ₁}f terms cancel identically. QED.

Recursion: M₁ = B_ν,  M_{n+1} = -(∂_{μ₁} M_n) + M_n · B_{μ₁}.

APPLICATION:
- B-block: S_R[D^n(R·D²W)]_Δ = M_n(0)·[D²W]_Δ = 0 (traced C = 0).
- A-block: S_R[D^n A]_Δ → extra ∂_α gives −[(∂_α M_n)f + M_n(∂_α f)]_Δ.
  First term: 0 (since [D_σ W]_Δ = 0).
  Second term: η^{σα} M_n(0)·(1/2)C_{ασ} = 0 (C antisymmetric).

CONCLUSION: S_R[D^n E_α]_Δ = 0 for all n ≥ 1.

### What was and was not ruled out

RULED OUT: Yang-Mills cannot be obtained as a coincidence obstruction
to transporting the FREE scalar Riesz recursion.

NOT RULED OUT: Kernels encoding dynamics in general. Maxwell's
□ G_ret = δ shows that kernels CAN be the inverse of the dynamical
operator (K = P^{-1}). The theorem rules out one specific route,
not all kernel-based dynamics.

The corrected conclusion: the dynamical information likely resides in
the operator for which the kernel is fundamental, not in demanding that
an independently defined Riesz recursion remain coherent after
transporter insertion.

### Next research direction: Q ∘ K carries dynamics

The K-Q framework's central insight: the physically meaningful object
is not K alone but the composed operator Q ∘ K. The composed kernel
carries geometry + propagation/dynamics + observable projection.

The bare Riesz-family relation □R_{α+2} = R_α is kinematical.
The physical Q ∘ K need not be. (Maxwell and QED confirm this.)

The conceptual error in the YM attempt was searching for dynamics
in a constraint on K alone, rather than in the admissible composite.

Redirected question:

  Can a representation-independent condition on Q ∘ K descend,
  after projection, to the familiar laws of response?

Three possibilities (investigate in order):
  (A) Response already encoded in admissibility of Q ∘ K
  (B) Coherent projection (Zeroth Postulate) forces response laws
  (C) Independent principle needed (least desirable, last resort)

Design criterion: if the proposed principle contains m, F, a, J_μ,
T_{μν}, we are too far downstream. The ontology should not need them.

Common architecture:
  Gravity:     K_g = P_g^{-1}    → P_g     → field dynamics
  Maxwell:     K_EM = P_EM^{-1}  → P_EM    → Maxwell equations
  Yang-Mills:  K_B =? P_B^{-1}   → P_B[B]  → Yang-Mills?

### Established results

**π₁(E_α) = 0** — trivial by Leibniz duality (first-jet theorem).
**π₂(E_α) = 0** — trivial after algebraic collection (second-jet theorem).
Both vanish blockwise (A and B independently zero at both orders).
Both vanish before imposing Bianchi, Yang–Mills, or commuted-D identities.

### Mechanization files

- `theories/riesz_fock_schwinger_jets.kleis` — Layer 1: jets through J₄ (28 ✅)
- `theories/riesz_fock_schwinger_mixing.kleis` — Layer 2: π₁ + π₂ (23 ✅)
- `theories/riesz_pi2_design.kleis` — Mathematical design document
- `theories/pi2_results_20260906.json` — Structured output (pre-collection)
- `theories/pi2_collected_results_20260906.json` — Collected results (post-collection)
- `theories/pi2_jets_output_20260906.txt` — Raw jets output (permanent)
- `theories/pi2_mixing_output_20260906.txt` — Raw mixing output (permanent)
- `scripts/collect_fiber_terms.py` — Algebraic collector (float; upgrade to Fraction later)
- `theories/riesz_dynamics_audit.kleis` — Original falsification (6 ✅)
- `docs/papers/pot_riesz_dynamics_paper.kleis` — **WITHDRAWN as theorem draft**

### Next tasks (priority order)

1. **Compile the paper**: The proof and gravity puzzle are drafted in
   `docs/papers/riesz_coherence_kinematical_note.kleis`. Compile to
   PDF via Typst. The narrative arc:
     apparent YM → distributional mixing kills it → π₁=0 →
     π₂=0 (368-term cancellation) → all-orders operator theorem →
     coherence is kinematical → gravity puzzle → where dynamics lives

2. **Research: does admissibility of Q ∘ K produce dynamics?**
   Investigate in order: (A) admissibility conditions on Q ∘ K already
   encode response, (B) Zeroth Postulate / coherent projection forces
   response laws, (C) independent principle needed (last resort).
   Design criterion: the ontological principle should NOT contain
   m, F, a, J_μ, T_{μν}. Those belong to the projected description.

3. **Optional: Collector precision upgrade**: Change collect_fiber_terms.py
   from float to fractions.Fraction for exact rational arithmetic.

4. **The mechanized π₁, π₂ computations serve as regression tests** of the
   abstract theorem. They confirm the zeroth-order property at n=1,2,3
   by brute force (368 terms → 0 after collection).

### First-Jet Triviality Theorem (unchanged from prior session)

**S_R[ D_ν( D²(RW) − (□R)W ) ]_Δ = 0.**

Two independent proofs (mechanized + abstract). See prior session notes below.

---

## PREVIOUS SESSION STATUS (superseded by audit above)

### ~~Riesz Dynamics — Z3-Verified Yang–Mills Derivation (COMPLETE)~~

**~~Result:~~ Source-free Yang–Mills D^μ C_{νμ} = 0 derived from first-jet
Riesz-family coherence.** ← FALSIFIED. See audit above.

**Gap 1 (technical — ~~Step 7A~~): ~~Calculate N(α).~~** CLOSED but moot.

**Gap 2 (foundational — ~~Step 7B~~): ~~Justify H5.~~** MOOT at first jet;
H5 is vacuously satisfied because Q_Δ(D_ν E_α) = 0 identically.

**~~Gap 2 (foundational — Step 7B): Justify H5 from Riesz-family coherence.~~**
~~WHY must Q_Δ(D_ν E_α) = 0? If the answer is "because Yang-Mills emerges,"~~
the derivation is circular. The candidate POT principle: the transported
kernel family K_α = R_α W must remain a family — the defining recursion
connecting its members must survive local transport. A transporter that
breaks this relation severs the ladder.
Distinguish: Riesz-family coherence —?→ Q_Δ(D_ν E_α) = 0 (to be justified)
vs: Q_Δ(D_ν E_α) = 0 + N ≠ 0 ⟹ D^μ C_{νμ} = 0 (established, 57 Z3 ✅).

### Roadmap (brutally simple)

  Step 7A: Calculate N(α).
  Step 7B: Derive or justify H5 from Riesz-family coherence.
  ─────────────────────────────────────────────────────────────
  Only then: Investigate second-order Q_Δ(D_ρ D_ν E_α) = 0.
             (May produce Bianchi identity or source terms.)
  Only then: Write the paper.

### Explicit limits

  ✗ No matter currents J_ν. Source-free dynamics only.
  ✗ No gauge group selection. Works for any Ĥ ≤ GL(W).
  ✗ No quantization. Classical field equation only.
  ✗ No higher-order result. First coincidence order only.
  ✗ No derivation of H5 from POT ontology (Gap 2).

---

## PREVIOUS STATUS — SM Gauge Realizability Paper (FROZEN) + New Research Direction

### SM Gauge-Group Realizability Paper — FROZEN

**File:** `docs/papers/pot_sm_gauge_realizability_paper.kleis`
**PDF:** `docs/papers/pot_sm_gauge_realizability_paper.pdf` (13 pages, clean compile)

General Gauge-Group Realizability and Compatibility Theorem: for any Ĥ ≤ GL(W),
the product-witness construction yields G_Q^(G) = Ĥ, Ĥ ⊆ G_A^(G), G_K^(G) = G,
G_{Q,K}^(G) = Ĥ. SM corollary instantiates Ĥ ≅ SU(3)×SU(2)×U(1).

Key analytic choices:
- Trivial bundle E = M × (S⊗W) on Minkowski space M = ℝ^{1,3}
- X_in = C_c^∞(M, S⊗W) × G → X_out = C^∞(M, S⊗W) × G (intertwiner, not endomorphism)
- G_K^(G) defined by intertwining: K∘T_g^in = T_g^out∘K
- Distributional convolution R_α * ψ (not ordinary integral throughout)
- Local corollary (Corollary 7) requires closedness of Ĥ; End(W)-valued connection
  with 𝔥-valued refinement conditional on Ĥ-valued transporter

Cross-paper consistency: citation-key namespace (Atik2026f/g) collides across
gauge vs Riesz series. Not a theorem conflict but needs global legend before
publishing multiple papers together.

### New Research Direction: Spectral Polarization and Feynman Compatibility

**Status:** Conceptual development complete. Not yet a paper or theory file.

**The gap in the existing corpus:**

The POT/Riesz arc has substantial control over two of three structural axes:

| Axis | Structure | Status |
|------|-----------|--------|
| α | homogeneity / analytic continuation | ESTABLISHED (Riesz one-loop bridge) |
| ± | future / past causal support | ESTABLISHED (R_α^± = G_ret/adv at α=2) |
| Π± | positive / negative frequency polarization | OPEN |

The existing papers explicitly distinguish retarded/advanced from Feynman:
`pot_riesz_bgp_sectors.kleis` says "Retarded/advanced ≠ Feynman/anti-Feynman."

**The key insight:**

P = P† (forced by self-adjointness theorem) gives spectral theory for p², but p²
does not distinguish p⁰ = +|p| from p⁰ = -|p|. The frequency splitting requires
additional structure — specifically time orientation plus spectral polarization.

On Minkowski space, the time orientation that POT already uses for R_α^± (choosing
which lightcone is "future") plus Poincaré covariance canonically selects the
future mass-shell sheet:

    Π₊ = 1_{H_m^+}  where  H_m^+ = {p : p² = m², p⁰ > 0}

This is Poincaré-covariant (not tied to one inertial frame). The ± causal support
and ± mass-shell sheet are Fourier duals of the same orientation datum.

On generic globally hyperbolic (M, g) without a timelike Killing field, the causal
propagator E = G_ret - G_adv remains canonical but Π₊ does not. This reproduces
the structural vacuum ambiguity of QFT on curved spacetimes.

**Two separate programs — do not merge prematurely:**

**Program I: Spectral Polarization**

    R_α^± → G_ret, G_adv, E →  Minkowski + Poincaré → Π₊ → G_F
                              →  generic curved      → no canonical Π₊

Central test: does the Minkowski positive-frequency splitting follow from
structure POT already possesses (time orientation used for R_α^±, plus Poincaré
covariance), or is it silently inserted as an independent axiom?

Prospective paper: "Causal Propagation and Spectral Polarization in Projected Ontology"

Theorem structure:
- Theorem A (canonical): On any time-oriented globally hyperbolic (M, g, P),
  the Riesz/causal hierarchy determines G_ret, G_adv, E. This is geometry.
- Theorem B (Minkowski): On (ℝ^{1,3}, η), time orientation + Poincaré symmetry
  canonically supply Π₊, hence Δ₊, hence G_F. The POT-derived quadratic action
  then admits the Gaussian Feynman representation.
- Theorem C (curved-spacetime boundary): On generic (M, g) without timelike
  Killing field, E remains canonical but Π₊ does not. Vacuum ambiguity is the
  exact boundary where causal kernel geometry stops determining quantum propagation.

Hierarchy:

    Lorentzian geometry + orientation  →  G_ret, G_adv, E
    + stationary/Poincaré symmetry     →  Π₊ (natural spectral polarization)
    + Π₊                               →  W₊, G_F
    + POT-derived quadratic action      →  Gaussian Feynman/path-integral representation

Precursor investigation (do this first):

Spectral Polarization Problem: Determine whether the POT causal/operator structure
on Minkowski space canonically admits or determines the positive-frequency projector
required for the Feynman two-point function. Specifically: does the time orientation
already used for R_α^± plus Poincaré covariance supply Π₊ without independent axiom?

**Program II: Hadamard Admissibility (separate, do not prejudge)**

    Riesz singularity geometry + operator/Hadamard transport data →? Hadamard class

This is a RESEARCH QUESTION, not a conclusion. "Riesz automatically gives Hadamard"
must be attacked explicitly via the wavefront-set / microlocal spectrum condition.

If it works, the division of labor becomes:

    Geometry/kernel determines        | State data determines
    ----------------------------------|----------------------------------
    G_ret, G_adv, E                   | choice of state within class
    local singular structure           | smooth remainder
    Hadamard admissibility class       | particular vacuum / polarization

Possible negative result (equally valuable): POT determines which states are
admissible without determining which state is realized. That fits the projection
ontology better than discovering a hidden preferred vacuum everywhere.

**Existing corpus connections (both programs):**
- Self-adjointness forced: `pot_action_from_projection_paper.kleis` (Hadamard coefficients used)
- Riesz analytic singularities: `riesz_analytic_geometry_paper.kleis` (Bernstein-Sato, tubes)
- Causal ±: `pot_riesz_bgp_sectors.kleis` (explicit ret/adv ≠ Feynman)
- α ↔ loops: `riesz_phi4_bridge_proof.kleis` (homogeneity bridge)
- Path integral as kernel: `pot_picard_lefschetz_kq_paper.kleis` (thimble K-factorization)
- QED vacuum polarization: `pot_qed_vacuum_polarization_paper.kleis` (Ward, convergent integrals)
- Coupling stability: `pot_alpha_stability_paper.kleis` (thimble-comb isomorphism)

**Epistemic constraint governing both programs:**

    compatibility / realizability  ≠  ontology  ≠  unique selection

POT accommodates the Feynman path-integral representation. It does not claim
nature "sums over histories." The path integral is a mathematical encoding of
dynamics already determined upstream, not an ontological primitive. Parallel to
SM gauge realizability: existence/accommodation, not selection/derivation.

This distinction governs the Feynman work from the first line.

### Program III: Riesz-Family Dynamics and Covariant Recursion

**Status:** Conceptual development complete. Not yet a paper or theory file.

**The untouched half of the kernel program:**

The kinematic side of the Riesz family is now extensive: commutants, sector
exchange, local equivariance, connection kinematics, curvature kinematics, gauge
realizability. All of this tells us what transformations and structures a Riesz
kernel *permits*. None of it tells us what evolution its own recursion *produces*.

**The Riesz recursion as an intrinsic dynamical ladder:**

    □ R_{α+2}^± = R_α^±

This is not a symmetry statement — it relates different members of the kernel
hierarchy by a differential operator:

    ··· →[□] R_{α+2} →[□] R_α →[□] R_{α-2} →[□] ···

The Riesz family can be viewed as a module where the α → α−2 shift is
intertwined by □. The dynamical question is whether that module structure
survives local gauging — or whether its obstruction becomes the field equation.

**Three distinct dynamical questions (keep them separate):**

1. Dynamics of the kernel itself:
   □ K_{α+2} = K_α (the recursion). At exceptional values, □K_2 ~ δ,
   giving □(K_2 * f) = f. Genuine propagation dynamics, not mere geometry.

2. Dynamics induced on transported fields:
   Replace scalar kernel by transported kernel K(x,y) = R_α(x−y) W(x,y).
   Compute □_x[R_{α+2}(x−y) W(x,y)] via the product rule:

       (□R_{α+2})W + 2(∂^μ R_{α+2})(∂_μ W) + R_{α+2}(□W)

   First term = R_α · W (Riesz recursion applied to transported kernel).
   Second term: near y=x, ∂_μ W ~ B_μ (the connection).
   Third term: □W near y=x involves ∂_μ B_ν + B_μ B_ν (curvature ingredients).

3. Dynamics of curvature:
   Does anything force an equation for C_{μν}? Do NOT assume Yang-Mills.

**The first falsifiable calculation:**

Compare:

    □_x K_{α+2}(x,y) − K_α(x,y)    (residual of flat recursion)

versus:

    D²_x K_{α+2}(x,y) − K_α(x,y)    (residual of covariant recursion)

where D_μ = ∂_μ + B_μ. The difference measures whether covariance forces □ → D².

If the flat residual reorganizes into covariant form when the transporter satisfies
a specific equation, that equation IS the dynamics. Do NOT put Yang-Mills in by
hand and then demonstrate compatibility.

**The two-parameter structure:**

    x-evolution:  □ (spacetime differential operator)
    α-evolution:  α → α−2 (Riesz ladder / homogeneity shift)

The recursion ties them together. The gauging question is whether that intertwining
survives when the kernel acquires a nontrivial transporter.

**Research sequence:**

Step 1: Symbolic computation of □_x[R_{α+2}(x−y) W(x,y)] — full product rule,
        classify every term in R_α, ∂R_{α+2}, B_μ, C_{μν}, etc.
Step 2: Coincidence-limit expansion (y → x) — extract the local field content.
Step 3: Compare with D²_x[R_{α+2} W] — identify the difference.
Step 4: Ask whether covariance forces □ → D² (algebraic, Z3-checkable).
Step 5: If Step 4 succeeds, ask whether consistency forces an equation for C_{μν}.
Step 6: Whatever equation emerges, compare with Yang-Mills / other known dynamics.

**Explicit instruction:** Do not assume Yang-Mills dynamics beforehand. If the
Riesz hierarchy produces some other dynamics, that is the result.

---

## SESSION STATUS (2026-09-04, evening) — Operator Constraints Status Report (FROZEN)

### Parser Fix: Implication Right-Associativity

**Branch:** `fix/implication-right-assoc`

The Kleis parser was incorrectly parsing `→` as left-associative.
`A → B → C` was parsed as `(A → B) → C` instead of the correct `A → (B → C)`.

**Fix:** One-line change in `src/kleis_parser.rs` — replaced `loop` with
right-recursive call in `parse_implication`. 19 new tests in
`tests/operator_precedence_test.rs`, all 2664 existing tests pass.

**Impact on theories:** Axioms with chained `→` (guard chains) were
semantically corrupted. Key affected axioms:
- `H_compose`: subgroup closure — was forcing H = entire group
- `orbit_fwd`: orbit equivalence — wrong trigger condition
- `causal_antisym`: antisymmetry — could collapse spacetime to a point

Corrected axioms are now semantically right. The `act_compose` ↔ `H_compose`
feedback loop initially produced 518K+ instantiations, but this was resolved
(2026-09-05) by removing `act_compose` from the global axiom set and using the
left-cancellation lemma as a local premise (Pattern 26). Result: 9/9 P-ADM
examples Z3-verified, ~71 instantiations per example, total runtime ~3s.

### Operator Constraints from Kernel Geometry — Status Report

**Central question:** Starting from the causal kernel K_α, what structural
constraints does the kernel impose on admissible operators — before dynamics
is even formulated?

```
kernel geometry → admissible operator structure → constraints → [dynamics]
                                                       ↑ we are here
```

#### Three Sectors

| Sector | Question | Answer | Status |
|--------|----------|--------|--------|
| Scalar | Must the operator support a variational formulation? | Yes: self-adjointness forced | PROVED |
| Fermion | Must the principal symbol carry a specific algebra? | Yes: Clifford forced (±sign) | PROVED |
| Gauge | Must the operator carry internal symmetry structure? | Projection selects, kernel transports; SM group realizable | BRIDGE PROVED, SM REALIZABILITY PROVED, selection OPEN |

#### Layer 1: Kernel Symmetry Anatomy — COMPLETE

`theories/pot_kernel_symmetry.kleis` — 14/14 Z3-verified.

- Poincaré group is universal across all α (strict commutation)
- The kernel DISTRIBUTION R_α has homogeneity degree α−4 in four dimensions;
  the convolution OPERATOR K_α scales as λ^α under dilation. There is no
  operator-level scale invariance at any α. α = 4 is special only for the
  distribution's homogeneity-zero property.
- Time reversal exchanges K⁺ ↔ K⁻ (sector swap, not commutation)
- □-recursion constrains symmetry propagation only modulo ker □:
  [U, □] = 0 and [U, K_α] = 0 imply [U, K_{α+2}] ∈ ker □, not
  necessarily [U, K_{α+2}] = 0. Full propagation requires an additional
  uniqueness argument. This is the honest connection to the Kolk–Varadarajan
  𝔰𝔩(2) structure.

#### Layer 2: Kernel Curvature — COMPLETE

`theories/pot_kernel_curvature.kleis` — 6/6 Z3-verified.

Curvature = dB + [B,B]; transforms in the adjoint. For Abelian internal
structure, the nonlinear commutator term vanishes; curvature reduces to dB,
which is generally nonzero. (Electromagnetism has C = dB ≠ 0.)

#### Layer 3: Projection-Kernel Gauge Bridge — PROVED

The headline result: Projection selects; kernel transports.

- `theories/pot_projection_kernel_gauge_bridge.kleis` — 9/9
- `theories/pot_projection_kernel_gauge_bridge_bundle.kleis` — 9/9

For scalar bundle lift K_α ⊗ I, kernel imposes no additional constraint:
G_{Q,K} = G_Q. Local equivariance forces M' = U_x M U_y⁻¹.

Paper: `docs/papers/pot_projection_gauge_paper.kleis` — published.

#### Layer 4: Gauge Group Selection — OPEN (the frontier)

**Realizability negative control (done):**
∀G ∀H≤G ∃V,action,Q : G_Q = H — unrestricted projections have zero selectivity.

**Admissibility constraints:**

| File | Mathematical status | Solver status |
|------|-------------------|---------------|
| `pot_projection_sector_compatibility.kleis` | 11 theorems, sound | 11/11 Z3 pass |
| `pot_projection_singularity.kleis` | 29 theorems, sound | 29/29 Z3 pass |
| `pot_projection_admissibility.kleis` | 9 theorems, mathematically sound | 9/9 Z3 pass (fixed 2026-09-05: cancellation lemma as local premise) |
| `pot_projection_gauge_realizability.kleis` | 5 theorems + 3 hand-verified | Z3 crash (Z3 4.16.0 assertion violation) |
| `padm_audit.kleis` | encoding audit companion | Z3 crash (same Z3 bug) |

**SM gauge realizability (done):**

∃ POT-compatible realization with Riesz kernel architecture and
G_{Q,K} ≅ SU(3) × SU(2) × U(1). Not selected. Not unique. Realizable.

| File | Examples | Status |
|------|----------|--------|
| `pot_sm_gauge_realizability.kleis` | 12/12 ✅ | Abstract pieces (orbit, sector, kernel, assembly) |
| `pot_sm_cancellation_lemma.kleis` | 3/3 ✅ | Free-action cancellation steps |
| `pot_sm_group_inverse_lemma.kleis` | 2/2 ✅ | Group inverse recovery (assoc premise) |
| `pot_gauge_product_witness.kleis` | 12/12 ✅ | Product witness assembly theorem |
| `pot_tensor_factor_discharge.kleis` | 6/6 ✅ | Discharges clifford_fixed, kernel_fixed from tensor algebra |
| **Total** | **35/35 ✅** | **All atomic lemmas Z3-verified** |

Layered proof:

    free orbit quotient             ⟹  G_Q = H
    tensor-factor Clifford theorem  ⟹  H ⊆ G_A^strict
    tensor-factor kernel theorem    ⟹  H ⊆ G_K
    product assembly                ⟹  G_{Q,K} = H

Compatibility hypotheses (clifford_fixed, kernel_fixed) derived from
the tensor algebra (A ⊗ I)(I ⊗ B) = (I ⊗ B)(A ⊗ I) via K-INT-1.
Audit: TAUD-1 gives clean counterexample when tensor_compose removed
(load-bearing confirmed); product witness audits solver-inconclusive
(OOM, no rapid artifact).

**METHODOLOGICAL NOTE:** Z3 solver status ≠ mathematical proof status.
A theory can remain mathematically sound while its Z3 confirmation is
invalidated or temporarily unavailable because corrected axioms trigger
quantifier blowup. Track three columns:

| Layer | Mathematical status | Formal/solver status |
|-------|-------------------|---------------------|
| theorem | proved / conditional / hand-verified / external | current Z3 result under corrected parser |
| encoding | semantically faithful / known caveat | audit result |
| solver | pass / timeout / crash / skipped | engineering status |

### Research Tree (Corrected, 2026-09-05)

```
DONE: Q-K bridge (18/18 Z3)
  ↓
DONE: unrestricted realizability negative control (5+3 Z3/hand)
  ↓
DONE: base-only decoupling obstruction (meta-theorem)
  ↓
DONE: base–fiber compatibility — strict sufficient for SM realizability
  (tensor-factor discharge: 6/6 Z3)
  strict compatibility used as hypothesis; POT ⟹ strict still open
  ↓
DONE: multiplicity-space localization — SM lives in I_S ⊗ GL(W)
  (product witness: 12/12 Z3; SM realizability: 12/12 Z3)
  conditional P-SEC result now concretely instantiated
  ↓
DONE: SM gauge realizability — product witness (35/35 Z3)
  G_{Q,K} ≅ SU(3) × SU(2) × U(1) with Riesz kernel architecture
  ↓
DONE: repair P-ADM quantifier architecture (9/9 Z3-verified, 2026-09-05)
  ↓
NOW:  derive or refute POT ⟹ strict Clifford compatibility
  (the decisive arrow: does POT force strict, twisted, projected, or none?)
  ↓
NEXT: what independently constrains W?
  Hermitian / reality / chirality / kernel structure?
  ↓
THEN: compactness / unitarity / special-unitarity
  ↓
THEN: non-scalar K, G_Q ∩ G_K
  ↓
THEN: dynamics
```

**Four increasingly strong findings:**

1. Unrestricted (V, ρ, Q) ⟹ arbitrary H realizable
2. Base-only constraints ⟹ no group selection
3. Base–fiber coupling ⟹ first place genuine restriction can occur
4. Tensor-factor structure + free principal action ⟹ SM gauge group
   concretely realizable within the I_S ⊗ GL(W) multiplicity architecture

P-SEC has identified the conditional mathematical form of the restriction:
A(ξ) = γ(ξ) ⊗ I_W with strict full-Clifford compatibility gives
Cent(A) = I_S ⊗ GL(W). Clifford structure does not yet select the physical
gauge group, but it tells us where internal symmetry is allowed to live:
on the multiplicity factor W, conditional on strict compatibility.

Finding 4 makes this concrete: the SM gauge group fits exactly where
P-SEC says internal symmetry should live, via

    ρ: SU(3) × SU(2) × U(1) ↪ GL(5, C),
    ρ(g₃, g₂, z) = diag(z·g₃, z·g₂).

**Division of labor (emerging from findings 1–4):**

    Riesz index / kernel geometry  →  spacetime / scale behavior
    Clifford structure             →  spinor architecture
    Projection Q                   →  observable internal equivalence G_Q
    Multiplicity W                 →  room for internal gauge representations

The Riesz kernel constrains spacetime physics strongly without
unnecessarily constraining internal physics. The scalar Riesz lift
K_{α,E} = K_α ⊗ I_W is internally nonselective — its commutant
includes ALL of GL(W). This is not a weakness; it is complementary
to the kernel's nontrivial spacetime structure (Newtonian behavior
in the solar-system sector, flat galactic rotation curves).

Cumulative statement: one kernel family accommodates Newtonian local
gravity, galactic-scale non-Keplerian behavior, and SM gauge architecture.

**The decisive unresolved arrow:**

  POT sector coherence ⟹? strict / twisted / projected Clifford compatibility

Until that arrow is derived, the I_S ⊗ GL(W) result is conditional P-SEC
mathematics, not yet a P-ADM-4 selection theorem.

### Corpus Scale

129 POT theory files, ~2,500 axioms, ~1,972 examples, 59 paper sources,
the book Projected Ontology (11 chapters, 4 parts). The danger is no
longer lack of mathematical machinery; it is wandering sideways into
machinery already possessed. The frontier has become unusually narrow.

### Hostile Test Protocol

The hostile test remains: does the new condition actually destroy the
arbitrary regular-action witness from G-REAL-3/6? If not, record another
no-selection theorem. If it does, characterize precisely what survives.
No Standard Model group should appear in the assumptions.

The especially interesting outcome would be if the first genuine restriction
were not a named group but the factorization E ≅ S ⊗ W with
G_internal ⊆ I_S ⊗ GL(W). Then POT would have explained something logically
prior to U(1) × SU(2) × SU(3): why internal symmetry must live in a
multiplicity space distinct from the spacetime/Clifford degrees of freedom.

Only after that would successively reducing GL(W) ⊃ ? ⊃ U(W) ⊃ SU(W)
be mathematically justified.

### P-ADM Quantifier Architecture — RESOLVED (2026-09-05)

The quantifier blowouts in `pot_projection_admissibility.kleis` have been
resolved. All 9 examples now Z3-verify in ~3 seconds total.

**Root cause diagnosis (from z3.log):** `act_compose` is a GENERATIVE axiom —
each `fib_act` term creates new ones via composition, which cascade through
orbit/bundle axioms. After the parser fix made `H_compose` mathematically
correct, it interacted with `act_compose` to produce 26K+ E-matching instances.

**Fix:** Remove `act_compose` from the global `GroupAction` structure. Use the
LEFT-CANCELLATION LEMMA `fib_act(a,v)=fib_act(b,v)→a=b` as a local premise
(Pattern 26). This lemma is a TERMINAL fact: it consumes `fib_act` terms
without generating new ones. Result: 71 instantiations instead of 26,710.

Three distinct failure modes encountered and resolved in this project:

  1. Parser bug concealed semantic mistakes (→ associativity fix)
  2. Shared-sort encoding let Z3 prove stronger-than-intended results (→ padm_audit)
  3. Corrected axioms produce solver explosion (→ current situation)

These are methodological evidence that the formal layer itself needs attention.

**Were the quantifier-heavy axioms necessary?**

The mathematics is necessary — group action law ρ(gh,x) = ρ(g,ρ(h,x)) and
subgroup closure g,h ∈ H ⟹ gh ∈ H are genuine. Their present global
quantified encoding probably isn't. Replace:

  "load the universal associativity axiom and hope E-matching behaves"

with:

  "instantiate exactly the associativity fact required by this theorem"

This doesn't weaken the mathematics. It changes the proof architecture.

**Attack plan:** theorem-by-theorem. For each of the six blowing-up examples:
1. Identify the minimal mathematical lemmas it actually needs
2. Prove those separately as intermediate lemmas
3. Replace unrestricted interacting quantified axioms with local premises
4. Where Z3 still cannot handle a mathematically standard result, mark it
   explicitly hand-proved / solver-incomplete — do NOT weaken the theorem

**Diagnostic opportunity:** After restructuring, rerun the two-sorted audit.
We want four things simultaneously:

  1. correct parser semantics
  2. separate mathematical sorts
  3. controlled quantifier instantiation
  4. the intended theorem — not an encoding-strengthened cousin

P-ADM-1/2 is now formally settled (9/9 Z3-verified, 2026-09-05).

**The locality/causality negative results have independent mathematical
arguments using the free regular-action witness, so they don't disappear
because Z3 currently chokes on the general encoding.**

### ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
### SEQUENCING (updated 2026-09-05)
### ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

```
DONE: SM gauge realizability (35/35 Z3) + tensor-factor discharge (6/6 Z3)
        ↓
DONE: repair P-ADM quantifier architecture (9/9 Z3-verified, 2026-09-05)
        ↓
      clean admissibility baseline established
        ↓
NOW:  derive or refute POT ⟹ gauge–Clifford compatibility
        ↓
THEN: constrain W
```

SM gauge realizability is complete. The next question is no longer
"is the Standard Model gauge group allowed?" — it is.

"What in POT forces gauge–Clifford compatibility?" remains the next
MATHEMATICAL frontier. The P-ADM quantifier architecture has been repaired
(9/9 Z3-verified, 2026-09-05). The admissibility foundation is now clean.

We don't want solver engineering to hijack the research question, and now
we don't have to — the formal layer whose corrected
semantics currently overwhelm the verifier.

P-ADM is now clean (9/9 Z3-verified). Attack the genuinely interesting arrow:

  POT coherence ⟹? { strict / twisted / projected / none } Clifford compatibility

"None of them" has to remain an acceptable result. If POT cannot force
that coupling, P-SEC's I_S ⊗ GL(W) result remains conditional rather
than becoming a gauge-selection theorem.

The genuinely interesting next questions beyond selection are whether
chirality, representation content, anomaly cancellation, hypercharge
assignments, generations, or Higgs representations interact with POT
strongly enough to narrow the realization space.

---

## SESSION STATUS (2026-09-05) — SM Gauge Realizability: Product Witness Assembled

### Standard Model Gauge Realizability: Existence Proof

The SM gauge realizability construction is now formally assembled across
five theory files with 35 Z3-verified atomic examples and 6 audit tests.

**Target theorem:**

  ∃ POT-compatible realization such that G_{Q,K} ≅ SU(3) × SU(2) × U(1).

Not selected. Not unique. Realizable.

**Construction:**

| Component | Mathematical object | Formal sort |
|-----------|-------------------|-------------|
| Matter fiber | S ⊗ W (Clifford + multiplicity) | `Matt` (ADT) |
| Principal realization | GL(W) with free left action | `Princ` (ADT) |
| Combined fiber | X = (S ⊗ W) × P | product |
| Projection | Q_H(ψ, p) = [p]_H (matter-blind) | `prod_ot` |
| Clifford symbol | A(ξ) = γ(ξ) ⊗ I_W (on S ⊗ W) | `A_map` |
| Kernel | K_E = K_S ⊗ I_W (on S ⊗ W) | `kernel_op` |

**Layered proof status:**

| Layer | Theorem | Source | Z3 |
|-------|---------|--------|----|
| Free orbit quotient | G_Q = H | pot_gauge_product_witness.kleis (PW-2a/2b) | ✅ (cancellation premise) |
| Tensor-factor Clifford | H ⊆ G_A^strict | pot_tensor_factor_discharge.kleis (TFD-2a/2b) | ✅ |
| Tensor-factor kernel | H ⊆ G_K | pot_tensor_factor_discharge.kleis (TFD-3a/3b/4) | ✅ |
| Product assembly | G_{Q,K} = H | pot_gauge_product_witness.kleis (PW-5c) | ✅ (cancellation premise) |
| SM corollary | H = SU(3)×SU(2)×U(1) | External: ρ(g₃,g₂,z)=diag(zg₃,zg₂) faithful | External |

**File inventory:**

| File | Examples | Status |
|------|----------|--------|
| `theories/pot_sm_gauge_realizability.kleis` | 12/12 ✅ | Abstract pieces |
| `theories/pot_sm_cancellation_lemma.kleis` | 3/3 ✅ | Action steps of cancellation |
| `theories/pot_sm_group_inverse_lemma.kleis` | 2/2 ✅ | Group inverse recovery |
| `theories/pot_gauge_product_witness.kleis` | 12/12 ✅ | Product witness assembly |
| `theories/pot_tensor_factor_discharge.kleis` | 6/6 ✅ | Discharges clifford_fixed, kernel_fixed |
| **Total** | **35/35 ✅** | **All atomic lemmas Z3-verified** |

**Audit inventory:**

| File | Tests | Status |
|------|-------|--------|
| `theories/pgpw_audit.kleis` | 4 tests | OOM / unresolved (inconclusive) |
| `theories/tfd_audit.kleis` | 1 test | ❌ disproved (load-bearing confirmed) |
| `theories/tfd_audit_2.kleis` | 1 test | ❌ OOM (no cheap path, load-bearing) |

**Cancellation lemma architecture:**

  CANCEL-1 → CANCEL-2 → CANCEL-3 (action steps, Z3-verified) →
  CANCEL-4 (group inverse, Z3-verified with assoc premise) →
  Full cancellation: g·p = h·p ⟹ g = h (hand-composed from verified steps)

Used as local premise in PW-2b, PW-5b, PW-5c, PW-6c, SM-REAL-1b/4b/4c/5a/5d.

**What was axiomatized vs derived:**

| Hypothesis | In product witness | Discharged in |
|---|---|---|
| `clifford_fixed`: Ad_h(A(ξ)) = A(ξ) | Axiomatized (CliffordHCompat) | TFD-2a/2b (Z3 ✅) |
| `kernel_fixed`: Ad_h(K) = K | Axiomatized (KernelHCompat) | TFD-3b + TFD-4 (Z3 ✅) |
| `riesz_scalar_fixed`: Ad_g(K_α) = K_α | Axiomatized (RieszCompat) | TFD-3a + TFD-4 (Z3 ✅) |
| Free-action cancellation | Local premise (Pattern 26) | CANCEL-1→4 (Z3 ✅, hand-composed) |

The compatibility hypotheses are derived from the tensor algebra
(A ⊗ I)(I ⊗ B) = (I ⊗ B)(A ⊗ I), which is K-INT-1 from
pot_kernel_internal_symmetry.kleis (Z3-verified).

**External mathematics (not Z3-encoded):**

- Faithfulness of ρ(g₃,g₂,z) = diag(z·g₃, z·g₂) on C⁵
- Tensor-factor commutation: (A ⊗ I)(I ⊗ B) = (I ⊗ B)(A ⊗ I)
  → Formal status: Z3-verified in K-INT and TFD files
- Schur multiplicity/commutant: G_A^strict = I_S ⊗ GL(W)
- Localization, connection, curvature (bridge paper, 18/18 Z3)

**Summary:**

The product-witness architecture is formally assembled: 35 Z3-verified
atomic examples across five files verify that the projection, matter-sector
compatibility, kernel compatibility, and intersection theorem coexist.
The compatibility hypotheses (clifford_fixed, kernel_fixed) are discharged
from explicit tensor-factor structure (6 additional Z3-verified examples).
Artifact audits are presently solver-inconclusive (OOM on product witness,
clean counterexample on tensor-factor), with no rapid shared-sort overproof
observed.

### Updated Research Tree (2026-09-05)

(Canonical version is in the status report section above. This copy
kept for local context; see the status report tree for the full version
including base–fiber and multiplicity-space entries.)

```
DONE: Q-K bridge → realizability negative → decoupling → base–fiber →
      multiplicity localization → SM gauge realizability (35/35 Z3)
      + tensor-factor discharge (6/6 Z3)
    ↓
DONE: repair P-ADM quantifier architecture (9/9 Z3-verified, 2026-09-05)
    ↓
NOW:  POT ⟹? strict Clifford compatibility → constrain W → dynamics
```

**# NEXT: What in POT forces gauge–Clifford compatibility?**

### Interpretive Summary (paper-relevant)

The SM gauge realizability result is not "POT predicts a new gauge group."
It is the stronger foundational claim:

**POT architecture is broad enough to realize the observed Standard Model
gauge group while preserving the structural results already derived.**

The hierarchy of claims:

    accommodates  <  constrains  <  selects  <  uniquely predicts

The realizability theorem reaches the first level for the full SM gauge
group. But several pieces of the program are already stronger than mere
accommodation:

- Connection/curvature kinematics are structurally forced (bridge paper).
- The projection/kernel bridge is forced under the stated hypotheses.
- Strict Clifford compatibility confines internal action to the
  multiplicity factor W.
- The Riesz tensor-factor structure preserves that internal action.

What is NOT forced: why the realized subgroup should be exactly
SU(3) × SU(2) × U(1) rather than some other H ⊂ GL(W).

**The Riesz kernel across physical regimes:**

The same Riesz family has now survived several very different regimes:

    Riesz kernel architecture ──→  Newtonian behavior (solar-system sector)
                               ──→  non-Keplerian / flat-galaxy behavior (galactic sector)
                               ──→  Standard Model gauge-group realizability

The gauge analysis found that the scalar Riesz lift is internally
nonselective:

    K_{α,E} = K_α ⊗ I_W   ⟹   [K_{α,E}, I ⊗ ρ(h)] = 0.

So the same object that has interesting spacetime/radial structure is
permissive in the internal multiplicity direction. Those properties are
almost complementary, not contradictory.

**The conceptual result:**

    Riesz structure constrains spacetime physics strongly
    without unnecessarily constraining internal physics.

This was not guaranteed. If the Riesz family had forced a tiny internal
commutant incompatible with SU(3)×SU(2)×U(1), we'd have a serious
problem. Conversely, if it were so unconstrained that it told us nothing
anywhere, its gauge permissiveness wouldn't mean much. But that isn't
what happened: in the gravitational analysis, different α-sectors produce
specific radial behavior, while in the internal direction the tensor lift
leaves room for the familiar gauge structure.

**Division of labor (emerging picture):**

    Riesz index / kernel geometry  →  spacetime / scale behavior
    Clifford structure             →  spinor architecture
    Projection Q                   →  observable internal equivalence G_Q
    Multiplicity W                 →  room for internal gauge representations

The Standard Model result is worth more than a compatibility footnote.
We started asking whether the kernel would somehow select the gauge
group. The answer was no — and we learned why it probably shouldn't.
A componentwise Riesz kernel operates on spacetime structure; internal
gauge freedom resides on an independent multiplicity factor.

Meanwhile, the gravitational work says the Riesz family isn't
physically vacuous on spacetime.

**Cumulative statement:**

    One kernel family can accommodate Newtonian local gravity,
    galactic-scale non-Keplerian behavior, and SM gauge architecture.

This is closer to the original ambition of POT than "we found a new
gauge group" would have been. The interesting result is increasingly
not that POT produces unfamiliar mathematics, but that several pieces
of familiar physics occupy different structural aspects of the same
kernel–projection architecture without being inserted into the same
place by hand.

**Strength of the realizability result:**

    POT does not conflict with Standard Model gauge symmetry;
    it naturally has room for it.

And more importantly:

    The Standard Model gauge group fits into the SAME
    projection/kernel architecture as the scalar and fermion sectors.

That is stronger than "we can bolt the SM onto POT."

**Next genuinely interesting questions (optional stronger work):**

Whether the extra structure physicists already know about — chirality,
representation content, anomaly cancellation, hypercharge assignments,
generations, Higgs representations — interacts with POT strongly enough
to narrow the realization space. That is where "different physics" might
eventually appear, if it appears at all.

---

## SESSION STATUS (2026-09-04, afternoon) — Realizability Negative Result

### Adversarial Test: Unrestricted Projections Do Not Select Gauge Groups

The realizability theory file (`theories/pot_projection_gauge_realizability.kleis`)
is frozen after adversarial audit. It establishes the **negative control** for
the gauge-group selection program.

**Central result (G-REAL-3 + G-REAL-6):**

```
∀G ∀H≤G ∃V ∃(G⤳V) ∃Q : G_Q = H
```

Witness: V = G with the regular (left-multiplication) action, Q = Q_H (orbit
quotient). The regular action is free (G-REAL-6, hand-verified: 2-line proof
from id_r). Free action implies G_{Q_H} = H (G-REAL-3, Z3-verified).

**Critical counterexample showing the quantifier order matters:**

G = S₃, H = A₃, V = {1,2,3}. Since A₃ acts transitively, Q_H is constant,
so G_{Q_H} = S₃ ≠ A₃. Therefore:

```
∀(G⤳V) ∀H≤G ∃Q : G_Q = H     ← FALSE
```

**Encoding lesson (G-REAL-4):** Z3 proves G_{Q_H} ⊆ H without freeness in
the Kleis axiomatization because Fib and states share the Int sort, injecting
faithfulness-like constraints absent when G and V are separate sets. This is
documented as an encoding-dependent result, not a mathematical theorem.

**Consequence for the research program:**

The unrestricted map Q ↦ G_Q has zero gauge-group predictive content. Give me
the group I want, and I can encode it into fibers of a suitable Q.

The research question therefore sharpens from:

  ~~Which groups can Q produce?~~  (answer: all of them)

to:

  **Which groups can a POT-admissible Q produce?**

The next theory file should be `theories/pot_projection_admissibility.kleis`,
investigating what the Zeroth Postulate, projection coherence, common causal
geometry, locality, and sector compatibility actually require of Q. The
methodological constraint is:

  **No admissibility condition may be introduced because it produces a
  desired gauge group.**

The realizability file serves as the control: any future gauge-selection claim
must clear the bar set by G-REAL-3/6, because without admissibility constraints
every group is realectable.

**Verified examples:** 5/5 Z3-verified + 3 hand-verified (5b, 5c, 6).
**Run:** `KLEIS_Z3_SKIP_CONSISTENCY=1 kleis test theories/pot_projection_gauge_realizability.kleis`

### Updated Research Tree

```
    DONE: equivalence meets equivariance (bridge paper)
    Q → G_Q → 𝒢_Q → M → B → C
                    |
                    v
    DONE: adversarial realizability test (this session)
    ∀G ∀H≤G ∃V,action,Q : G_Q = H  (negative control)
    Unrestricted projections have no selectivity.
                    |
                    v
    NEXT: POT admissibility constraints on Q
    theories/pot_projection_admissibility.kleis
    What do the Zeroth Postulate, projection coherence,
    common causal geometry, locality, and sector compatibility
    require of Q?  Define 𝒬_POT and study Γ_POT = {G_Q : Q ∈ 𝒬_POT}.
    ⚠ No condition may be introduced because it produces a desired group.
                    |
                    v
    Compactness / unitarity / special-unitarity
    GL(V) ⊃ closed Lie ⊃ compact ⊃ U(n) ⊃ SU(n)
                    |
                    v
    Non-scalar kernels: G_Q ∩ G_K (two-sided selection)
                    |
                    v
    Gauge dynamics / action → phenomenology
```

### Kleis Patterns Skill Updated

Added Patterns 9–10 and five new anti-patterns from debugging this file:
- Pattern 9: SAT/UNSAT interpretation for existentials
- Pattern 10: Associativity blowup on composition proofs
- Anti-patterns: UNSAT existentials, `assert` syntax, `= true` for Bool,
  `iff` semantics, z3.log truncation

---

## SESSION STATUS (2026-09-04) — Gauge Bridge Frozen

### The Gauge Bridge: Where Equivalence Meets Equivariance

The projection-gauge bridge paper is frozen after four rounds of adversarial
referee audit.  The central theorem chain is complete:

```
Q → E_Q → G_Q^global →[Lem.11b] 𝒢_Q^local →[kernel ∩] G_{Q,K}=G_Q →[equivariance] M'=U_xMU_y⁻¹ → B'_μ → C_μν
```

Each arrow has its hypotheses stated, scope bounded, and limitations acknowledged:

| Arrow | Hypotheses | What it establishes |
|-------|-----------|---------------------|
| Q → E_Q → G_Q | Set-theoretic | Pointwise observable stabilizer = per-block Ore closure |
| G_Q^global → 𝒢_Q^local | Fiberwise locality + evaluation surjectivity | Localized G_Q maps remain invisible to Q |
| G_{Q,K} = G_Q | Componentwise scalar bundle kernel K_α⊗I | Kernel imposes no further global constraint |
| → M' = U_xMU_y⁻¹ | Nondegeneracy of scalar kernel | Transport covariance forced by equivariance |
| → B'_μ | Normalization + differentiability | End(V)-valued connection transformation law |
| → C_μν | Path-dependent transport | Curvature in adjoint (conditional on G_Q-valued transport) |

**Derived / Conditionally derived / Not derived:**
- Derived: covariance law, End(V)-valued connection law, curvature structure
- Conditionally derived: B_μ ∈ 𝔤_Q (conditional on G_Q-valued transport)
- Not derived: gauge group G_Q itself, dynamics, compactness/Lie type selection

**Proved results beyond the main chain:**
- Prop 14: G continuous + Q continuous into Hausdorff ⟹ G_Q closed Lie subgroup (Cartan)
- Infinitesimal: 𝔤_Q = {X : dQ_x(X♯_x)=0 ∀x} under smooth hypotheses
- BRIDGE-7: Q₁ ⪯ Q₂ ⟹ G_{Q₁} ⊆ G_{Q₂} (projection coarsening monotonicity)
- Boundary: injective Q + faithful action ⟹ G_Q = {e}; constant Q ⟹ G_Q = Aut(V)
- 𝒢_Q ≤ C^∞(M,G) for nonlocal Q; not comparable with C^∞(M,G_Q)

**Paper:** `docs/papers/pot_projection_gauge_paper.kleis`
**PDF:** `docs/papers/pot_projection_gauge_paper.pdf`
**Title:** "Projection-Selected Gauge Redundancy and Kernel Equivariance:
  From Observational Stabilizers to Connection Structure"
**Companion theories:**
- `theories/pot_projection_kernel_gauge_bridge.kleis` (9/9 — Part A)
- `theories/pot_projection_kernel_gauge_bridge_bundle.kleis` (9/9 — Part B)
**Run:** `KLEIS_Z3_SKIP_CONSISTENCY=1 kleis test theories/pot_projection_kernel_gauge_bridge.kleis`

**Literature (defended):**
- Ore (1944): Galois connection — our G_Q is per-block closure, not partition automorphism group
- Doplicher–Roberts (1989): reconstructs compact group from observables — different question
- Pernambuco–Céleri (2026): thermodynamic gauge group as stabilizer — confirms the association
- Arneth (2026): gauge from projection — concurrent independent work, different framework

**The slogan:**

  Projection selects; kernel transports.

  Q answers "which transformations are invisible?"
  K answers "what structure must those transformations carry when localized?"

**Retrospective arc across the POT papers:**
Two threads developed independently and converge in the bridge paper:
- Projection/equivalence thread: fiber theory → electrodynamics → GR → ker(Q) atlas
  → quantization (gauge equivalence as fiber equivalence, null directions, observability)
- Kernel/equivariance thread: NS epilogue → action-from-projection → kernel gauge geometry
  (singularity structure, transport data, operator reconstruction, local equivariance forcing)
- The Abstract K-Q paper named the two mechanisms and asked if they converge
- The operator-constraints note posed the question explicitly
- The bridge paper answers: yes, via G_{Q,K} = G_Q for scalar lift + locality hypothesis

### Gauge Program — The New Frontier

The sharp frontier question is now:

  What structural properties of Q make G_Q a physically observed gauge group?

This decomposes into:

**Immediate extensions:**
1. Nonlocal projections: characterize 𝒢_Q for non-fiberwise Q
2. Non-scalar kernels: fiber-valued K_E may give G_K ⊊ Aut(V), further reducing G_{Q,K}
3. Classical subgroup selection: what structure on Q/V selects U(n), O(n), Sp(2n)?

**Longer-term questions:**
4. Fiber-equivalence quotient: lattice structure of projection preorder vs subgroup poset?
5. Dynamics: what variational principle selects among admissible connections?

### Updated Three-Sector Status

| Sector | Question | Answer | Paper |
|--------|----------|--------|-------|
| Scalar | Why an action? | Self-adjointness forced | Stationary Action (2026a) |
| Fermion | Why Clifford? | Clifford forced (±sign) | Clifford Forcing (2026b) |
| Gauge I | Why a connection? | Kinematics forced by equivariance | Kernel Gauge Geometry (2026f) |
| Gauge II | Which transformations does it connect? | Projection selects; kernel transports | Bridge (2026g) |
| **Next** | **Why this gauge group?** | **Open — the inverse problem for Q ↦ G_Q** | — |

### Research Tree (Post-Bridge)

```
    DONE: equivalence meets equivariance
    Q → G_Q → 𝒢_Q → M → B → C
                    |
                    v
    NEXT: Inverse/classification problem for Q ↦ G_Q
    Can arbitrary groups occur?
    What does POT admissibility eliminate?
    ⚠ ADVERSARIAL TEST: if any H ≤ Aut(V) can be realized
       as G_Q for some admissible Q, the program has not
       explained gauge-group selection — merely relocated it.
                    |
                    v
    Compactness / unitarity / special-unitarity
    GL(V) ⊃ closed Lie ⊃ compact ⊃ U(n) ⊃ SU(n)
    Each arrow can succeed or fail independently.
    Target: positive-definite fiber structure → unitary;
            determinant condition → special-unitary.
                    |
                    v
    U(1), SU(2), SU(3) as tests — not assumptions
    Only meaningful AFTER establishing that the admissible
    class 𝒞 of stabilizers is restricted.
                    |
                    v
    Non-scalar kernels: G_Q ∩ G_K (two-sided selection)
    Understand projection selector BEFORE adding kernel selector.
    Then: does internal kernel structure produce additional
    physically meaningful symmetry breaking?
                    |
                    v
    Gauge dynamics / action
    Can B_μ, C_μν + self-adjointness + projection coherence
    constrain the admissible gauge action toward tr(CC)?
                    |
                    v
    Phenomenology
```

### The Gauge-Group Selection Problem (Precise Statement)

**Forward problem (SOLVED):** Q ↦ G_Q, monotone under coarsening, boundary cases established.

**Inverse problem (NEXT):** Characterize the image of Q ↦ G_Q on the class
of POT-admissible projections.

The mathematical object:

  {admissible projections} / (same induced fibers)  →  Sub(Aut(V))

The bridge paper flags the quotient lattice as unexplored. Investigate whether
this becomes a restricted Galois correspondence once "POT-admissible" replaces
"arbitrary projection."

**Critical adversarial question:** If for every H ≤ Aut(V) we can manufacture
a Q_H with G_{Q_H} = H, then the bridge theorem remains correct but POT has
not explained gauge-group selection — merely moved the arbitrary choice from
"choose gauge group G" to "choose projection Q whose stabilizer is G."

**What "POT-admissible" might constrain:**
- Projection coherence (common causal geometry / Zeroth Postulate)
- Compatibility with scalar and fermionic sectors already established
- Locality (fiberwise structure required for Lemma 11b)
- Algebraic structure of observable space 𝒪
- Positive-definite fiber structure → unitary stabilizer?
- Determinant/volume conditions → special subgroups?

### Operator-Constraints Note — UPDATED

`docs/papers/pot_operator_constraints_note.kleis` now reflects the current status:
- Gauge sector: "kinematics derived; projection-kernel convergence established"
- The `⟹?` on the gauge line is replaced with a theorem chain
- Remaining questions sharpened to gauge group type, non-scalar kernels, dynamics
- Reference [Atik2026g] (bridge paper) added

---

## SESSION STATUS (2026-09-02 evening) — Previous

### Stationary Action Paper — PUBLISHED

**Paper:** `docs/papers/pot_action_from_projection_paper.kleis` (PDF published to kleis.io)
**Theory companions:**
- `theories/pot_action_from_projection.kleis` (18 Z3 results)
- `theories/pot_projection_self_adjointness.kleis` (18 Z3 results)

The scalar self-adjointness theorem is proved, the paper is published,
and all broken links on `papers.html` are fixed (3 were missing, now resolved).

### Fermionic Clifford Forcing — 2D COMPLETE, 4D NEARLY COMPLETE

#### 2D: Cl(1,1) forced unconditionally (27 Z3 claims)

**Files:**
- `theories/pot_fermionic_clifford_forcing.kleis` (6/6 — F-1 main)
- `theories/pot_f0_boost_classification.kleis` (8/8 — F-0a)
- `theories/pot_f0b_intertwining.kleis` (3/3 — F-0b_trace)
- `theories/pot_f0b_nat_intertwining.kleis` (10/10 — F-0b_nat)

**Chain:**
  Green-kernel naturality → trace covector → (V*)^{CO₊(1,1)}={0}
  → tr(A^μ)=0 → CH → A(ξ)²=q(ξ)I → Cl(1,1)

One cited ingredient: Green-hyperbolic uniqueness (Bär 2015).

#### 4D: A(ξ)² = ±q(ξ)I₄ forced (56 Z3 claims)

**Files:**
- `theories/pot_f1w_counterexample.kleis` (12/12 — B⊕(-B) witness)
- `theories/pot_f1w0_representation_classification.kleis` (25/25 — F-1W0)
- `theories/pot_f1wb_intertwiner_classification.kleis` (19/19 — F-1Wb/c)

**Chain:**
  F-1W0: dim E=4 + Spin naturality + A≠0  ⟹  E = S_L ⊕ S_R
    (CG parity: (1/2,1/2) needs opposite-chirality summands;
     only (1/2,0)⊕(0,1/2) fits in dim 4)

  F-1Wa: V_C only in cross-chiral Hom ⟹ off-diagonal symbol
    (immediate corollary of F-1W0)

  F-1Wb: Schur multiplicity one ⟹ B=aσ, C=bσ̄

  F-1Wb': Sym²(V) ∩ End(S_L) = {(0,0)} ⟹ σσ̄ = qI
    (Weyl quadratic identity DERIVED from rep theory, not Clifford)

  F-1Wc: det A = q² ⟹ (ab)²=1 ⟹ ab = ±1

  **Result:** A(ξ)² = ±q(ξ)I₄, i.e., Cl(1,3) up to sign convention.

**Counterexample:** B⊕(-B) shows determinant+tracelessness is
insufficient without Spin naturality.  The counterexample is killed
by F-1W0 (block-diagonal form is inadmissible).

#### F-1Wd (sign relative to scalar q) — OPEN, FROZEN

Convention audit completed.  Results:
- The i-convention ambiguity is ABSENT: POT uses coefficient-polynomial
  convention (σ_m = homogeneous polynomial in ξ, no Fourier i).
- The remaining ε in A²=εqI₄ is a genuine normalization question,
  not a convention artifact.
- The characteristic variety and determinant cannot distinguish ε=±1.
- Over C, the two signs define isomorphic Clifford algebras.

**Three possible resolutions (unchanged):**
1. POT's scalar/fermionic convention already fixes ε → F-1Wd disappears
2. Spinor adjoint/reality condition (b ~ ā) forces ab > 0 → ε = +1
3. Neither sign physically distinguished → theorem states A²=εqI₄

**Decision: freeze F-1Wd open and write the paper.**
The hard question — whether Clifford algebra emerges at all — is answered.
The remaining sign is a boundary condition on the theory, not the main theorem.

#### Total Z3 count: 83 claims across 7 files (2D + 4D combined)

**Research map:**
  F-0 (CLOSED, 2D) → F-1 (PROVED, 2D)
  F-1W0 (PROVED) → F-1Wa (COROLLARY) → F-1Wb/c (PROVED) → F-1Wd (OPEN: frozen)

#### Literature survey completed

**Closest prior art: Audretsch-Lämmerzahl (1988, 1993)**
- They derive Clifford from operational principles: well-posed Cauchy,
  superposition, finite propagation, probability conservation → first-order
  hyperbolic system; then uniqueness of null cone + two helicities +
  unique mass shell → Clifford/Dirac.
- Key distinction: A-L ASSUME uniqueness of null cone operationally.
  POT DERIVES the unique characteristic cone from Spin representation
  theory (F-1W0 → F-1Wa/b → determinant → A²=εqI).

**Novelty (conservative claim):**
We have not found this theorem stated in forcing form in the literature.
The representation-theoretic ingredients (CG decomposition, Schur lemma,
Sym² analysis) are standard; the synthesis as a forcing chain from kernel
geometry is what appears new:
  causal kernel → natural extracted symbol → fiber classification
  → multiplicity-one → quadratic Clifford relation.

**Other comparisons:**
- Standard spin geometry (Lawson-Michelsohn, Bär): ASSUMES Clifford as
  the definition of Dirac-type operators. Our direction is reversed.
- Hehl-Obukhov-Rubilar (2004): no-birefringence → Riemannian metric.
  Same logical family as A-L, different domain (premetric electrodynamics).
- D'Ariano-Perinotti (2013): Dirac from QCA principles. Different axioms.
- Harvey-Tremblay (2026): geometric probability → 4D + Dirac. Preprint.

#### Paper: WRITTEN AND COMMITTED

**File:** `docs/papers/pot_clifford_forcing_paper.kleis`
**PDF:** `docs/papers/pot_clifford_forcing_paper.pdf` (9 pages)
**Commit:** `e0ecbb20` — "paper: Clifford algebra from kernel geometry"

10 sections: Introduction, Setup, 2D Theorem, Why 4D Is Harder,
Representation Selection, Multiplicity-One & Weyl Identity,
Main Theorem, Residual Sign, Comparison with Prior Work, Discussion.

The comparison table correctly states: the kernel fixes the characteristic
quadric, while Spin representation theory selects the Dirac fiber and
forces the corresponding symbol into the Clifford class.

---

### POT Research Program — Strategic Position (2026-09-02)

**Where we stand:** POT is establishing constraints on the *space of
admissible operators* rather than deriving specific dynamics.

| Sector | Question | Answer | Paper |
|--------|----------|--------|-------|
| Scalar | Must the operator support a variational formulation? | Yes: self-adjointness forced | Stationary Action (2026a) |
| Fermion | Must the principal symbol carry a specific algebra? | Yes: Clifford forced (±sign) | Clifford Forcing (2026b) |
| Gauge/vector | Must the operator carry internal symmetry structure? | **OPEN** | — |

**Methodological principle:** We are not deriving equations of motion.
We are asking what structural constraints the kernel imposes on
admissible operators *before* dynamics is even formulated:

```
kernel geometry → admissible operator structure → variational/algebraic constraints → [dynamics]
                                                        ↑ we are here
```

Both results sit on the boundary between geometry and dynamics:
- Scalar: kernel → □_g − U → self-adjoint → action exists
- Fermion: kernel → Spin fiber → Weyl intertwiners → Clifford symbol

Neither derives specific dynamics.  Both constrain the *form* that
dynamics must take.

**Why spinors were the right second test:**
- Scalar = trivial Lorentz representation (0,0).  Spinor = simplest
  nontrivial representation.  Going scalar → spinor changes the
  mathematical problem from "second-order scalar operator" to
  "matrix-valued first-order symbol," raising a question that simply
  doesn't exist for scalars: what algebra must the A^μ satisfy?
- The scalar sector already fixed q(ξ).  The Zeroth Postulate requires
  the fermionic sector to inhabit the same causal geometry.  So the
  fermionic characteristic structure had to encounter the same q:
  det A(ξ) = q(ξ)².  The two sectors meet at q.
- Gauge/vector sector brings gauge redundancy, constraints, quotient
  spaces, longitudinal/transverse modes — harder to disentangle kernel
  structure from gauge machinery.  Spinors were cleaner.

**Next natural question (gauge sector):**
NOT "does POT force gauge freedom?" — the projection-fiber thread
already shows POT naturally produces something with the mathematical
shape of gauge freedom: Fib(o) = Q⁻¹(o), i.e., many latent
realizations mapping to one observable.

The sharper question is:

  Can the projection-fiber structure already native to POT be FORCED,
  under vector-sector constraints, into ordinary gauge equivalence?

  A ~ A + dχ  (Abelian)
  A ~ gAg⁻¹ + g dg⁻¹  (non-Abelian)

Existing gauge-relevant papers (see kleis.io/papers):
- "Electrodynamics as a Theorem of POT": d²=0 + admissibility → Maxwell
- "Confinement as Fiber Non-Invariance": non-Abelian defect = Lie bracket
- "Admissibility Restoration": Higgs-like compensation for gauge defects
- Projection Fiber Theory: Fib(o) = Q⁻¹(o) formalized
- GR paper: physical invariants vs formulation fibers
- NS epilogue: fluid gradient freedom ↔ EM exact-form freedom ↔ YM gauge

The progression would be:
  scalar:  projection coherence ⟹ self-adjointness/action
  spinor:  kernel geometry + covariance ⟹ Clifford structure
  gauge:   projection fibers + vector covariance ⟹? gauge equivalence

"Projection fiber" is native POT language — unlike Spin groups or Clifford
algebras, we would not be importing the central concept from the physical
theory being recovered.

WARNING: Earlier gauge papers work at a different rigor level than the
scalar/fermionic forcing theorems (36 and 83 Z3 claims respectively).
The test is whether projection-fiber → gauge equivalence can become
a clean forcing theorem without assuming gauge transformations upstream.

**The commutant question (from "Dark Matter and Triangles" conversation):**

The gauge-sector forcing question has a precise mathematical formulation.
For a kernel K acting on sections of a vector bundle, the commutant

  {U : UK = KU}

tells you which symmetries K respects.  The projection Q then discards
further structure.  Observable symmetry is what survives both:

  Aut(f) →[K] Aut(Kf) →[Q] Aut(observable)

The question is NOT "does K_α contain SU(3)?" — that's the wrong level.
The question is:

  Aut(f) →[K] Aut(Kf):  which symmetries does K preserve?

This is the same logical pattern as the Clifford forcing result:

| Fermionic sector                  | Gauge sector (prospective)           |
|-----------------------------------|--------------------------------------|
| Kernel K_spin                     | Kernel K_α on vector bundle          |
| What algebra must σ₁ carry?       | What symmetry does K commute with?   |
| Spin covariance → rep theory      | KU_g = U_g K → commutant structure   |
| → Clifford (output, not input)    | → gauge group (output, not input)    |

The projection-fiber structure Fib(o) = Q⁻¹(o) tells you what Q can't
distinguish.  The commutant {U : UK = KU} tells you what K respects.
Together:

  kernel symmetry ∩ projection equivalence = observable symmetry group

That would be the gauge-sector analogue of the forcing chain.

This is CALCULABLE for a specific kernel family.  The commutant of K_α
acting on sections of a vector bundle is concrete mathematics, not
philosophy.

Three levels to keep separate (from the triangle conversation):
  object → symmetry group → matrix representation of the group

Don't assume SU(3) or any specific group.  Ask what the commutant is.
Don't confuse the representation (3×3 matrices) with the symmetry
(a group), or the symmetry with the object (what has that symmetry).

### Kleis Research Plan: Kernel Symmetry Classification

**The precise theorem to prove first (trivial but foundational):**

  K-SYM-1:  Uf = f  ∧  UK_α = K_α U  ⟹  U(K_α f) = K_α f

Proof: U(Kf) = (UK)f = (KU)f = K(Uf) = Kf.  □

This gives the exact meaning of "K preserves a symmetry":

  Aut(f) ∩ Comm(K) ⊆ Aut(Kf)

**The real experiment:**

  K-SYM-2:  Classify U such that UK_α = K_α U

Plus two generalized relations (invariance ≠ covariance):

  (a) UK_α = K_α U          — strictly preserved symmetry
  (b) UK_α = c(U) K_α U     — covariant symmetry (e.g. dilations)
  (c) UK_α⁺ = K_α⁻ U        — sector-exchanging symmetry (e.g. time reversal)

**Candidate transformations to test against K_α:**

  Translations      K_α T_a  =?  T_a K_α
  Rotations         K_α R    =?  R K_α
  Lorentz boosts    K_α Λ    =?  Λ K_α
  Reflections       K_α P    =?  P K_α
  Time reversal     K_α T    =?  T K_α
  Dilations         K_α D_λ  =?  D_λ K_α   (expect homogeneity weight)

For Riesz kernels (homogeneous distributions), dilation gives:
  K_α D_λ = λ^{c(α)} D_λ K_α
— covariance, not strict commutation.

Retarded/advanced distinction matters:
  R_α⁺ supported in future cone → respects cone-preserving transforms
  Time reversal exchanges R_α⁺ ↔ R_α⁻

**The two-stage POT filter:**

  Aut(f) ⊇ Aut(f) ∩ Comm(K_α) → Aut(K_α f) → Aut(QK_α f)

  latent symmetry →[K] kernel-preserved symmetry →[Q] observable symmetry

**Kleis theory file structure (proposed):**

  1. Encode group action: U : G × H → H with U_e = I, U_{gh} = U_g U_h
  2. Define predicates:
     - symmetry(g, f)        ⟺  U_g f = f
     - K_equivariant(g, K)   ⟺  K U_g = U_g K
     - K_covariant(g, K, c)  ⟺  K U_g = c · U_g K
     - K_sector_swap(g, K⁺, K⁻)  ⟺  U_g K⁺ = K⁻ U_g
  3. Prove K-SYM-1 (trivial preservation lemma)
  4. Specialize to Riesz K_α and classify each transformation type
  5. Identify the resulting algebra/group AFTER computation
  6. Then ask: what survives Q?

**CRITICAL METHODOLOGY:**
  Do NOT ask Kleis for SU(3) or any desired group.
  Enumerate transformation laws of the Riesz family under natural
  transformation classes from its domain geometry.
  Calculate the resulting algebra of commutants, covariants, and
  sector permutations.
  Only AFTERWARD ask: what group/algebra have we obtained?

  Output must be derived, not assumed.

### Kernel Symmetry Anatomy — v1 COMPLETE (2026-09-03)

**File:** `theories/pot_kernel_symmetry.kleis` (13/13 Z3 claims)
**Commit:** `229d55d8`

Results:
- K-SYM-1: Aut(f) ∩ Comm(K) ⊆ Aut(Kf) — the preservation lemma
- K-SYM-1c: covariant version with weight
- K-SYM-1x: sector exchange version
- Commutant closed under composition (K-SYM-2)
- Poincaré group is UNIVERSAL across all α (Lorentz + translations)
- Dilations are COVARIANT with weight λ^{α-4}
  - α = 4 is the UNIQUE scale-invariant sector (strict commutation)
- Time reversal EXCHANGES K⁺ ↔ K⁻ (sector exchange, not commutation)
- K-SYM-REC: symmetry propagates via □-recursion ladder

Two structural highlights:
1. α = 4 ⟺ strict dilation symmetry (intrinsic characterization)
2. Universal symmetry is partly GENERATED by □-recursion, not just
   repeated experimentally

### Next Experiment: Bundle Kernel Commutant → Equivariance Defect

**New file:** `theories/pot_equivariance_defect.kleis` (proposed)

The escalation:

  scalar f ∈ C^∞(M)  →  section s ∈ Γ(E)  →  Comm(K_E) = ?

Step 1: Replace scalar f by bundle-valued section s ∈ Γ(E).
        Does the kernel lift K → K_E create NEW commuting transformations
        U_int : Γ(E) → Γ(E) acting trivially on spacetime?

        This gives the clean split:  U_ext ⊗ U_int
        (scalar work already classified U_ext)

Step 2: Ask  [K_E, U_int] =? 0  for constant U_int.
        If yes → global internal symmetry of the kernel.
        If no  → no internal symmetry at this level.

Step 3: Allow U = U(x) (position-dependent transformation).
        Define the equivariance defect:

          Δ_K(U) = U K_E − K_E U

Step 4: Ask what structure is required to COMPENSATE Δ_K(U).

The key escalation:
  U = constant    →  global internal symmetry
  U = U(x)        →  local transformation
  [U(x), K_E] ≠ 0 →  equivariance defect
  compensate defect →? connection / gauge structure

We have NOT inserted U(1), SU(2), SU(3), a gauge potential, or a
covariant derivative.  The word "gauge" appears only AFTER seeing
what the defect demands.

This is the same methodology as the Clifford work: don't assume the
structure you're trying to derive.

### Literature Survey: Kernel Symmetry and Equivariance (2026-09-03)

**Marcel Riesz (1949), Acta Math. 81, 1–223.**
The original 223-page paper. Constructs R±(α), proves Lorentz invariance
(implicit — they depend only on γ(x) = x₀²−|x|²), □-recursion, and
homogeneity. Did NOT systematically classify the commutant or ask
"which transformations commute with K_α?" — his goal was the Cauchy
problem for the wave equation.

**Gelfand–Shilov (1964), Generalized Functions Vol. I.**
Classifies invariant distributions by behavior under Lorentz group.
Organizing question is "which distributions are invariant?" not "what
is the commutant of the convolution operator?"

**Kolk–Varadarajan (1991, 1992) ⚠️ KEY**
  Math. Scand. 68 (1991), 273–291.
  Compositio Math. 81 (1992), 61–106.
Prove that the space J(U) of Lorentz-invariant U-valued distributions
on Minkowski space supported on the forward light cone has the structure
of a MODULE for a three-dimensional simple Lie algebra:

  𝔞 ≅ 𝔰𝔩(2,ℂ)  generated by  □, ω (quadratic form), E (Euler field)

with commutation relations [□, ω] ~ E.

Our K-SYM-REC propagation theorem is ONE FACE of this 𝔰𝔩(2) action.
The dilation covariance weight λ^{α-4} is controlled by the Euler
operator E in their triple (□, ω, E).

CRITICAL DISTINCTION: Kolk-Varadarajan classify the MODULE STRUCTURE
of invariant distributions. We ask a different question: what is the
COMMUTANT of the kernel as a convolution operator? Their work provides
the algebraic framework inside which our question lives.

We MUST cite Kolk-Varadarajan and note that our □-propagation is
a consequence of their 𝔰𝔩(2) structure.

**Utiyama (1956), Phys. Rev. 101, 1597. ⚠️ KEY for next step**
1,534 citations. Derives gauge connection from localized global symmetry:
  1. System invariant under group with constant parameters ε^a
  2. Replace ε^a → ε^a(x) (arbitrary functions)
  3. Lagrangian is no longer invariant → DEFECT appears
  4. Introduce compensating field A^a_μ to restore invariance
  5. Transformation law of A^a_μ determined by invariance requirement

This is EXACTLY the escalation we planned:
  constant U → U(x) → defect Δ_K(U) → compensate → connection

Utiyama does it at the Lagrangian level. Our question: does the
KERNEL level force the same structure?

If those converge to the same answer from different starting points,
that is significant.

**Yang–Mills (1954), Weyl (1929) — Historical context.**
Weyl proposed U(1) gauge invariance → electromagnetism (1929).
Yang-Mills extended to non-Abelian SU(2) (1954).
Both work at equation/Lagrangian level, not kernel level.

**Cohen et al. (2019) — Gauge equivariant kernels in ML.**
Machine learning community independently developed "gauge equivariant
convolution" for CNNs on manifolds. Key equation:
  K(v) → ρ_out(g) K(v) ρ_in(g)⁻¹
They need parallel transport to compare features at different points —
same structure as when U = U(x).

**Assessment / positioning:**

| Work                     | What they do                          | What we do differently                     |
|--------------------------|---------------------------------------|-------------------------------------------|
| Riesz (1949)             | Constructs R±(α), proves invariance   | Classify full commutant + covariance + exchange |
| Gelfand-Shilov (1964)    | Classifies invariant distributions    | We ask about operator commutant, not which distros are invariant |
| Kolk-Varadarajan (1992)  | 𝔰𝔩(2) module structure of J(U)       | Our □-propagation is one face; we should cite |
| Utiyama (1956)           | Gauge connection from localized symmetry | We approach from kernel level, not Lagrangian |

**WARNINGS:**
- Do NOT quantify over Scalar (ℝ) in theory MCP with many bilinearity
  axioms loaded — Z3 explodes (2.1GB log, 6GB memory)
- Operation name `extract` collides with Kleis internal; use `op_extract`
- Universal quantifiers over OpTag poison Z3 model search; use concrete axioms

### Projection-Kernel Gauge Bridge — PAPER DRAFTED

**Paper:** `docs/papers/pot_projection_gauge_paper.kleis` (10-page PDF compiled)
**Title:** "Projection-Selected Gauge Redundancy and Kernel Equivariance:
From Observational Stabilizers to Connection Structure"

**Literature audit completed.** Key citations:
- Ore (1944): Galois connection between partitions and subgroups (Trans. AMS 55, 493–513)
- Doplicher–Roberts (1989): compact gauge group from observable algebra (Invent. Math. 98)
- Pernambuco–Céleri (2026): thermodynamic gauge group as stabilizer (Phys. Rev. A)
- Arneth (2026): gauge from projection (Zenodo, concurrent independent work)

**Novelty claim (defended):** Not the map Q → G_Q, not stabilizer monotonicity,
not "gauge from observational equivalence." The contribution is the operator-theoretic
bridge: how a projection-selected invisible subgroup intersects the commutant of an
integral kernel and, upon localization, inherits the transport covariance required
by kernel equivariance.

### Projection-Kernel Gauge Bridge — ALL VERIFIED (18/18 examples)

**Files:**
- `theories/pot_projection_kernel_gauge_bridge.kleis` (9/9 — Part A: Projection Side)
- `theories/pot_projection_kernel_gauge_bridge_bundle.kleis` (9/9 — Part B: Bundle/Kernel Side)

**Run:** `KLEIS_Z3_SKIP_CONSISTENCY=1 kleis test theories/pot_projection_kernel_gauge_bridge.kleis`
(The consistency check blows up on group axioms — see Pattern 8 in kleis-patterns SKILL.)

**What is proved:**

| Theorem | Statement | File |
|---------|-----------|------|
| BRIDGE-1 | observable_trivial(U) ⟹ preserves_fibers(U) | Part A |
| BRIDGE-2 | G_Q is a subgroup (id, inv, compose) | Part A |
| BRIDGE-5 | Q constant ⟹ G_Q = Aut(V) (no reduction) | Part A |
| BRIDGE-6 | Q injective + faithful ⟹ G_Q = {e} (maximal) | Part A |
| BRIDGE-7 | Q₂ = F∘Q₁ ⟹ G_{Q₁} ⊆ G_{Q₂} (coarsening monotonicity) | Part A |
| BRIDGE-3 | G_{Q,K} = G_Q ∩ G_K is a subgroup (id, compose, inverse) | Part B |
| BRIDGE-3b | K_α ⊗ I ⟹ G_K = Aut(V) ⟹ G_{Q,K} = G_Q [HEADLINE] | Part B |
| BRIDGE-4 | G_Q-valued local equivariance ⟹ M' = U_x M U_y⁻¹ | Part B |

**Division of labor (the headline result):**
Q selects which internal transformations are observationally invisible (G_Q).
K determines how those selected transformations must be connected across
spacetime when localized. For the trivial scalar bundle lift K_α ⊗ I,
the kernel imposes no additional constraint: G_{Q,K} = G_Q.

**Z3 patterns learned (documented in `.agents/skills/kleis-patterns/SKILL.md`):**
- `iff(P,Q)` → Z3 `P == Q` → bidirectional rewriting loops → OOM
- Separate `→` axioms → independent trigger patterns → works
- `assoc` / `act_compose` (3-variable ∀) cause unbounded instantiation
  in the consistency check, but actual proofs are trivial (~105ms)
- `KLEIS_Z3_SKIP_CONSISTENCY=1` bypasses the consistency check when
  axioms are standard algebraic structures

**Projection–kernel convergence:** Partially established. For the trivial
scalar bundle lift, projection selects G_Q while the kernel imposes no
further global group restriction (G_K = Aut(V)) and supplies transport-type
covariance upon localization. Whether this identification extends to
nontrivial bundle kernels and yields the full physical notion of gauge
symmetry remains open.

**Coarsening monotonicity (BRIDGE-7):** Q ↦ G_Q is a monotone map from
the projection preorder (Q₁ ⪯ Q₂ ⟺ ∃F: Q₂ = F∘Q₁) into the subgroup
poset of Aut(V). No conditions on F required. BRIDGE-5 and BRIDGE-6
are now endpoints of a single ordered structure, not unrelated sanity checks.

Plain language: projection coarsening ⟹ gauge-group inclusion. Whatever
physical Q eventually is, its gauge redundancy is constrained monotonically
by the information structure of projection.

Note: the projection preorder is genuinely a preorder, not a partial order.
Quotienting by fiber equivalence (Q₁ ~ Q₂ iff same partition of states)
yields a partial order on observational partitions. Whether the resulting
quotient carries a useful lattice correspondence with subgroups of Aut(V)
is open.

**Next research questions (in order):**
1. Does the fiber-equivalence quotient of projection coarsening carry
   lattice operations compatible with subgroup intersection/join?
2. Does preserved structure (Hermitian form, volume form, symplectic form)
   on V turn G_Q into the stabilizer of that structure — U(N), SU(N),
   Sp(N) — without ever inserting a group by name?
3. Does G_Q acquire Lie group structure from smoothness of Q?

---

## SESSION STATUS (2026-08-30 post-midnight)

### ITCM Convergence Strip — Mass-Spectrum Constraint on α — ACTIVE

**File:** `theories/pot_itcm_alpha_strip.kleis` (26/26 examples pass)

**What we found:**

1. **Three-lepton locality bound:** Including e, μ, τ thresholds tightens
   the locality bound from α < 0.055 (single lepton) to α < 0.020
   (three leptons). Headroom drops from 7.5× to 2.8×.

2. **Convergence with increasing leptons:** Adding hypothetical geometric-
   spaced leptons (R = m_τ/m_μ ≈ 16.8), the bound converges to a finite
   limit. The analytic formula for the limit is:

   **α_limit = 6π ln(R) / L²**

   where R = m_τ/m_μ (inter-generation mass ratio) and L = ln(Λ²/m_e²).
   With observed values: **1/α_limit = 139.0** (vs measured 1/α = 137.0).

3. **The formula is purely dimensionless** — it depends only on mass ratios,
   never on absolute masses. This is required since α is unitless.

**The hypothesis (to investigate next session):**

The lepton mass ratios are determined by the intersection of TWO analytic
conditions:

- **Condition 1 (Koide):** (1 + x + y) / (1 + √x + √y)² = 2/3, where
  x = m_μ/m_e, y = m_τ/m_e. Equivalently: the sum of geometric means of
  mass pairs equals 1/4 of the total mass:
  (√(m₁m₂) + √(m₁m₃) + √(m₂m₃)) / (m₁ + m₂ + m₃) = 1/4

- **Condition 2 (Riesz convergence):** A second constraint from the
  convergence of a series or integral transform in the Riesz sector
  structure — to be formulated explicitly.

Two equations, two unknowns (x, y). The solution gives the mass spectrum.
The mass spectrum gives α via the convergence-strip formula.

**The test:** Write down the Riesz convergence condition as an explicit
equation in (x, y), intersect with the Koide curve, and check whether
the intersection lands at (207, 3477).

**Gemini notes:** `/Users/eatik_1/Downloads/Koide_Relation_and_Riesz_Kernels.md`
— Explores the Koide relation on a log-mass axis with Riesz kernels as a
force-balance mechanism. Key result: treating √m_i as charges on a 1D
log-mass line, the force balance F_{e→μ} = F_{τ→μ} under a Riesz kernel
|y_i - y_j|^{-(s+1)} gives a confining exponent **s ≈ -7.41** (potential
V ~ r^7.4). **CAVEAT:** Gemini's use of "Riesz kernel" may differ from
ours. In this project, Riesz continuation means the analytic continuation
of the Feynman integral via the exponent s in r^(2s-n), connected to
the ITCM/₂F₁ representation. Gemini uses Riesz kernel as a classical
potential I_α(x,y) = 1/|x-y|^{n-α} on the log-mass axis — a different
(though possibly related) object. Verify whether the two uses connect
before building on the force-balance result.

**Key conceptual points from the discussion:**

- The locality bound mechanism is structural (integral transform convergence).
  The numbers are empirical — until the mass ratios can be derived.
- POT suggests masses are residues of the projection Q (just as gravitational
  potential tells you the mass of a point source — the residue IS the mass).
- Repeated poles in the Riesz sectors produce logarithmic corrections, which
  is WHY the running is logarithmic and WHY the formula has ln(R).
- The Koide formula reformulated with geometric means
  (√(m_i m_j) terms) is more physically transparent than the √m form.
- On a log-mass axis (y_i = ln m_i), geometric means become midpoints,
  and Koide constrains the exponential distances between midpoints.

**What NOT to do:**

- Don't invoke random matrix theory — the question is simpler: can mass
  ratios be analytic?
- Don't conflate the convergence limit (aspirational, needs ~15 leptons)
  with the physical result (3 leptons, α < 0.020).
- Don't claim α = 1/139 is a "prediction" — it's a relationship between
  empirical quantities unless the mass ratios are derived.

**Open question — stability of the force balance:**
The Gemini force balance gives a confining exponent s ≈ -7.41 (stable equilibrium,
V'' > 0). But the physical electromagnetic coupling is repulsive (s > 0), which
would make the mass configuration an UNSTABLE equilibrium (V'' < 0). Two
possibilities: (a) the potential fixing the masses is non-electromagnetic
(family gauge, Yukawa), or (b) α measures the instability rate (Lyapunov
exponent) of the mass spectrum under QED perturbation, with Koide serving
as a topological constraint that stabilizes it. Both are speculative.

---

## SESSION STATUS (2026-08-29 late night)

### Subdivergence Bridge Experiment — COMPLETE (11/11)

**File:** `theories/pot_subdivergence_bridge.kleis`

**The question:** Does a genuine subdivergence destroy the primitive Bridge
hypothesis? And does local subgraph preparation restore it?

**Model:** Multiplicative two-loop schematic G(ε,ρ) = A(ε) · B(ε,ρ), where
A = subgraph (ω_γ=0 bubble, constant pole L_A) and B = outer graph
(ω_{G/γ}=2, J6(ε,ρ)/ε with ρ-dependent pole 1+ρ/6).

**Results (all verified):**

| Test | Result |
|------|--------|
| SD-1a | G_{-2} = L_A(1+ρ/6) is Q₂-null (double pole is local) |
| SD-1b | G_{-1} = −L_A F₆(ρ) + F_A(1+ρ/6) is NOT Q₂-null (OBSTRUCTION) |
| SD-2  | Subgraph γ satisfies primitive locality (Res γ ∈ ker Q₀) |
| SD-3  | R̄G = F_A · B: subtraction removes double pole |
| SD-4a | Res(R̄G) = F_A(1+ρ/6) is Q₂-null |
| SD-4b | Z3: ∀c,ρ. Q₂(c·(1+ρ/6)) = 0 |
| SD-4c | Bridge for R̄G: Q₂(R̄G_ε) → Q₂(FP R̄G) ✓ |
| ADV-1 | Without subtraction: Q₂(G_ε) ∝ 1/ε → DIVERGES |
| ADV-2 | With subtraction: Q₂(R̄G_ε) → finite |

**The dramatic contrast:**
- Q₂(G_ε) = -21, -214, -2140 at ε = 0.01, 0.001, 0.0001 (diverges)
- Q₂(R̄G_ε) = -0.106, -0.107, -0.107 (converges to target -0.107)

**Key discovery:** The forest operation restores the hypotheses of the
primitive Bridge theorem, not its conclusion. The chain is:

  subgraph preparation → overall local singularity → Q-nullity → Bridge Lemma

The forest is NOT "BPHZ equals Q" or "the forest IS the projection."
It is: "subgraph subtraction removes the nonlocal corruption of the
singular part, so the primitive theorem's input is restored."

**Mechanism of failure:** The subgraph pole L_A (constant, Q₀-null)
multiplies the outer finite part F₆(ρ) (nonlocal), injecting nonlocal
content into G_{-1}. Q₀-nullity of the subgraph does not compose to
Q₂-nullity of the full graph. This is why the forest MUST appear.

### Primitive One-Loop Locality Theorem — COMPLETE (26/26)

**File:** `theories/pot_primitive_oneloop_locality.kleis`

**Part A — Scalar theorem (17 examples):**
Hypotheses: (H1) m = ω_UV/2, (H2) w = w(x), (H3) deg_p Δ ≤ 2.
Conclusion: Res G ∈ P^local_{≤ω_UV}.
Verified m = 0,1,2,3 with two weights. Z3: Q_{2m} kills degree-m (m=1,2,3).
Adversarial: each hypothesis necessary.

**Part B — Polynomial-numerator extension (9 examples):**
Conservation law: r + 2m = N + d - 2A = ω_UV (Z3-verified algebraic identity).
The -2j and +2j cancel: loop/external momentum split is irrelevant.
Each monomial independently satisfies deg(residue) = ω_UV.

Instances: (d=4,N=2,A=2) two j-values both degree 2; (d=4,N=4,A=3) j=0
convergent, j=1,2 both degree 2; (d=6,N=0,A=2) recovers scalar P2-B.

Adversarial: j > N/2 → invalid; ω_UV < 0 → no pole; non-polynomial
numerator → theorem fails. Z3-verified: convergent graphs have no valid j.

**Key insight:** r + 2m = ω_UV is a bookkeeping identity, not a dynamical
accident. The total allowed local degree is conserved regardless of how
numerator momentum distributes between loop and external directions.

### Physical omega_UV=2 tests — FROZEN (13/13 examples pass)

**File:** `theories/pot_bridge_omega2_test.kleis`

**Test P2-A: phi^4 tadpole (d=4, omega_UV=2)**
- Gamma(-1+eps) mechanism produces pole proportional to m^2/eps
- Pole scales as m^2 (verified at m^2 = 1, 4, 9)
- No external momentum: entire tadpole is a counterterm direction
- Q_2 kills everything (trivial Bridge Identity: 0 = 0)

**Test P2-B: phi^3_6 bubble (d=6, omega_UV=2)**
- Pole = (1+rho/6)/eps: LOCAL POLYNOMIAL, degree 1 in rho
- Q_2 kills the pole exactly (Z3-verified for all linear polynomials)
- Q_2 does NOT kill the finite part F_6(rho) = int Delta ln Delta dx
- Bridge Identity: lim Q_2(A(eps)) = Q_2(FP A) != 0 — VERIFIED
- Adversarial: Q_0 fails on this pole (wrong projection for omega_UV=2)

**This crosses the omega_UV=0 barrier:**
- Before: 3 physical examples at omega_UV=0 + abstract omega_UV>0 mechanism
- After: physical verification on BOTH sides of omega_UV=0
- The chain critical-homogeneity -> local-polynomial-singularity -> ker Q
  works at omega_UV=2 with momentum-dependent poles and observables

### Bridge Identity theorem — FROZEN (38/38 examples pass)

**File:** `theories/pot_bridge_identity.kleis`

**Central result:** The Bridge Identity

    Q(FP G) = lim_{epsilon→0} Q(G_epsilon)

is proved as an abstract theorem with three independently verified physical
instances (phi^4 bubble, d=6 triangle, QED-A).

**Proof chain (all Z3-verified):**

1. Theorem 0 (Laurent Bridge Lemma — pure algebra):
   Sing G in ker Q  ==>  Q(FP G) = lim Q(G_eps)
   Verified for simple, double, and triple poles (T0-1 through T0-3).
   Adversarial: without hypothesis, Q(G_eps) diverges (T0-4).

2. Theorem 1 (Primitive Logarithmic Parametric):
   primitive + omega=0 + scalarized + w=w(x)
   ==>  Res G = int_D w(x) dx  (kinematically constant)
   ==>  Res G in P^local_0
   Verified for bubble (w=1), triangle (w=1 on S_2), QED (w=x(1-x)).

3. Three instances of Bridge Identity verified at epsilon = 0.001:
   - phi^4 bubble:   error 1.3e-5
   - d=6 triangle:   error 5.5e-8
   - QED-A:          error 1.5e-5

4. Attack 2.1 (kinematic weight):
   - polynomial w(x,rho): pole = local polynomial (safe)
   - nonlocal w(x,rho):   pole = nonlocal (escapes P^local)
   - QFT Feynman parametrization always produces polynomial w

5. Attack 2.2 (omega > 0):
   - Gamma(-m+eps) Delta^{m-eps} mechanism
   - Pole = ((-1)^m / m!) * int Delta^m dx / eps
   - int Delta^m dx = polynomial of degree m in rho (degree 2m in q)
   - Verified for omega = 0 (constant), omega = 2 (linear), omega = 4 (quadratic)

6. Attack 2.3 (projection theorem):
   - P^local_{<=omega} in ker Q_omega (INCLUSION, not equality)
   - Q_0 kills constants, Q_2 kills {c0 + c1*rho}, Q_4 kills {c0+c1*rho+c2*rho^2}
   - Adversarial: Q_2 does NOT kill rho^2 (correct sharpness)
   - Epistemic: inclusion suffices; equality is a bonus

**The projected observable family has a removable singularity even when
its representative Laurent family does not.**

### What the theorem does NOT cover (epistemic boundary):

- Subdivergent (multiloop) graphs: multiple pole orders G_{-N}/eps^N
  need BPHZ/forest structure. The abstract Bridge Lemma handles this
  (proved for N=1,2,3), but proving G_{-j} in ker Q recursively
  through subgraphs is a separate theorem.

- The equality ker Q_omega = P^local_{<=omega}: we only need the
  inclusion for the Bridge Identity. Equality is harder and may fail
  for physical Q operators with additional symmetry constraints.

### Epistemic status table (updated after subdivergence experiment):

| Result         | Status                                                     |
|----------------|------------------------------------------------------------|
| Theorem 0      | General algebra (Laurent Bridge Lemma)                     |
| Theorem 1      | Derived for primitive ω_UV=0                               |
| P2-A           | Physical ω_UV=2, mass-local pole (φ⁴ tadpole)             |
| P2-B           | Physical ω_UV=2, momentum-polynomial pole (φ³₆ bubble)    |
| Scalar theorem | Class result: m=0,1,2,3 verified, adversarial hypotheses  |
| Numerator ext. | r+2m = ω_UV conservation law (Z3 algebraic identity)      |
| Attack 2.3     | P^local_{≤ω_UV} ⊆ ker Q verified for Q₀,Q₂,Q₄,Q₆       |
| **Subdivergence** | **Forest restores primitive hypotheses (11/11)**        |

**Primitive one-loop sector: ESTABLISHED under stated hypotheses.**
**Single-subdivergence sector: forest preparation verified for one subgraph.**

Total verified examples across four theory files: 88
  pot_bridge_identity.kleis:          38
  pot_bridge_omega2_test.kleis:       13
  pot_primitive_oneloop_locality.kleis: 26
  pot_subdivergence_bridge.kleis:     11

The chain:
  power counting → r+2m ≤ ω_UV
  critical Gamma pole → only m≥0 terms contribute to Res
  deg_p Δ ≤ 2 → deg_p(Res G) ≤ ω_UV
  → Sing G ∈ P^local_{≤ω_UV}
  → P^local ⊆ ker Q (projection-nullity)
  → Q(FP G) = lim Q(G_ε) (Bridge Identity)

Three logically independent layers: locality (analytic/QFT), Q-nullity
(projection), removable singularity (Laurent algebra). None defined into another.

### Next target: Decide scope after subdivergence success

The single-subdivergence experiment confirmed both answers:
1. YES — subdivergence destroys the primitive Bridge hypothesis
2. YES — local subgraph preparation restores it

**Natural next candidates (in increasing difficulty):**

A. **Two disjoint subdivergences:** G with γ₁, γ₂ disjoint.
   R̄G = G − (T₁γ₁)(G/γ₁) − (T₂γ₂)(G/γ₂) + (T₁γ₁)(T₂γ₂)(G/γ₁γ₂)
   Tests whether the forest sum over {γ₁}, {γ₂}, {γ₁,γ₂} is needed.

B. **Nested subdivergences:** G ⊃ γ₁ ⊃ γ₂.
   Tests whether the ordering of subtractions matters.

C. **Paper writing:** Formalize the full theorem chain
   (Theorem 0 + Primitive locality + Subdivergence preparation)
   as a POT renormalization paper.

D. **Different direction entirely:** The subdivergence result shows
   the K-Q architecture naturally derives the forest structure.
   This may be the right stopping point for formalization and
   the right starting point for a paper.
Then test whether primitive theorem + recursive local subtraction → Bridge.

This identifies precisely what BPHZ contributes to the K-Q picture.

**Do NOT attempt a grand multiloop theorem.** Start with one concrete
two-loop graph where treating the amplitude as primitive demonstrably
gives the wrong architecture.

### Level C: Causal-Lift Investigation — COMPLETE AND FROZEN

**File:** `theories/riesz_causal_lift.kleis` — FROZEN, do not edit.
**34/34 examples pass** (C0: 7, C1.1: 7, C1.2: 12, C1.3: 8).

**Central result:** Under the established static Riesz-ITCM bridge, causal
orientation Gamma_pm is erased before the ITCM representation:

    Q_static(R^+_alpha) = Q_static(R^-_alpha).

**Reduction chain:**

    Gamma_pm -> J^pm -> (t,r) --[omega=0]--> r --[H_nu]--> x in R_+ (ITCM)

**Key findings:**
- The pm datum is support (1_{J^pm}), not density exponent (C1.2a)
- Spatial radialization preserves pm as sgn(t) with disjoint supports (C1.2b)
- Lorentzian spatial radialization gives F_t x H_nu, not H_nu alone (C1.3b)
- The static projection omega = 0 erases pm (C1.3c)
- K_< and K_> are inner/outer radial representations, not causal orientations

**Correction propagated to POT Renormalization paper:**

`examples/ontology/revised/pot_renormalization_paper.kleis` — surgical edits:
- "forward/reflected channels" -> "inner/outer radial channels"
- "lightcone y = x" -> "diagonal singular locus y = x"
- "two causal regions" -> "two radial regions"
- "forward propagation" / "backward propagation" removed from partial-fraction discussion
- Provenance note added citing the causal-lift analysis

Mathematical content (ITCM factorization, Euler factorization, c - a - b = -1 - 2s)
is completely unaffected.

**Three-way factorization established:**

    alpha, s      <-->  homogeneity / analytic continuation
    Gamma_pm      <-->  causal orientation (independent)
    y lessgtr x   <-->  radial analytic channels across the diagonal

These are three independent structures, not three descriptions of the same binary.

### Next target: Critical-homogeneity / ker Q theorem

The central claim to test:

    Sing_{alpha = alpha_c} K_alpha  subseteq  ker Q  ?

If established, the bubble, triangle, and QED-A calculations become instances
of a general mechanism rather than three suggestive examples. The statement is:

    K_epsilon = L/epsilon + K_nonlocal + O(epsilon),    L in ker Q,

so that

    lim_{epsilon->0} Q K_epsilon = Q K_nonlocal.

This would make "removing infinities" the wrong description. The singular part
occurs in a direction the observable map does not distinguish.

### Previous session context (C0, C1.1 details preserved below)

**File:** `theories/riesz_causal_lift.kleis`

**What C0 established (Z3-verified):**

1. Euclidean coincidence x=y *projects to* the radial diagonal r=ρ
   (many-to-one: loses angular data)
2. Lorentzian null Q(x-y)=0 is NOT equivalent to x=y
   (genuine counterexamples, not accidental equalities)
3. Pre-reduction, the two loci impose different numbers of conditions
   (n conditions vs. 1 quadratic condition)

**What C0 did NOT establish (deferred to C1):**

4. Q=0 --[Fourier/Hankel radial reduction]--> r=ρ  (the C1 question)
5. Γ_± --[reduction]--> ρ≶r  (the branch-counting question)

**Structural discoveries:**

- Three-way ambiguity of ρ: abstract ITCM variable, Euclidean radial
  modulus (Level A), or momentum ratio p²/m² (QFT application).
  Connected by Hankel transform but NOT the same variable.
- Fourier-duality obstruction: tube construction lives in momentum space,
  ITCM output r=|x⃗| is position-space. π_rad must cross Fourier
  boundary, cannot be a simple coordinate projection.
- Pre-reduction inequivalence does NOT rule out C_+ (a many-to-one
  projection can change codimension). C1 is needed.

**Preliminary verdict:** Evidence favors C_× (independent binary structures).

### C1 RESTART POINT

**C1.1 — ITCM Variable Typing: RESOLVED (7 new examples, 14/14 total)**

The CHECK BEFORE ENCODING flag from C0 is resolved. Key findings:

C1.1a — x, y ∈ R_+ in Sitnik-Jebabli Theorem 5 are BOTH Hankel-domain
  variables on the same abstract half-line. No mixed regime.

C1.1b — The two ITCM pieces are inner/outer radial channels K_< and K_>,
  defined by y < x and y > x. Renamed from "forward/reflected" to avoid
  smuggling in unearned causal semantics.

C1.1c — The ITCM theorem contains no tube direction, no Γ_±, no
  retarded/advanced label. The two-piece structure has a COMPLETE internal
  explanation: same half-line → two radial orderings → ₂F₁ convergence.

C1.1d — ρ_{φ⁴} = p²/m² is a kinematic PARAMETER (fixed per observable),
  NOT the ITCM integration variable y. Notation collision, not mixed integral.

The Renormalization paper's "y = x is the lightcone" is now formally
identified as the Level C claim under test. The theorem itself only gives:
  y = x = diagonal singular locus of the Hankel-domain kernel.

**C1.2 — Causal Datum Survival Through Spatial Radialization: COMPLETE (12 new examples, 26/26 total)**

C1.2 tracked the causal ± datum through the reduction chain and established:

C1.2a — The ± in R^±_α is SUPPORT (indicator 1_{J^±}), not a different
  interior density. The density exponent (α−n)/2 is the same for both.
  Source: Corollary 5.2, riesz_analytic_geometry_paper.kleis.

C1.2b — Spatial radialization preserves ± as sgn(t). The supports of
  R^+_rad (t ≥ r > 0) and R^−_rad (t ≤ −r, r > 0) are DISJOINT in t.
  Time reversal: R^−(t,r) = R^+(−t,r). Angular integration does not
  restrict to a subset of S^{n−2} — for fixed (t,r), the entire sphere
  is either inside J^± or not (γ = t²−r² is rotation-invariant).

C1.2c — Domain mismatch: R^±_rad naturally lives on (t,r) ∈ ℝ × ℝ_+
  (dimension 2), but ITCM operates on x ∈ ℝ_+ (dimension 1).
  Something beyond spatial radialization must occur.

C1.2d — The full Lorentzian quadratic in radial variables:
  γ(x−y) = (t−τ)² − r² − ρ² + 2rρ cos θ
  Natural variables: (t, τ, r, ρ, θ). Spatial angular integration
  eliminates θ but NOT t−τ. At r = ρ, θ = 0: γ = (t−τ)², showing
  why r = ρ is NOT the characteristic set.

C1.2e — The question mark has moved: the unknown operation is
  (t, r) → x ∈ ℝ_+, collapsing a signed two-variable Lorentzian
  domain to the unsigned one-variable ITCM half-line.

C1.2f — Updated outcome tree:
  - C_erase RULED OUT at spatial-radialization stage (disjoint t-supports)
  - C_erase REMAINS POSSIBLE in the (t,r) → ℝ_+ step
  - The distinction between "spatial radialization" and "full reduction
    to ITCM half-line" is the heart of Level C

**C1.3 — The Half-Line Reduction: COMPLETE (8 new examples, 34/34 total)**

C1.3 identified the Stage 2 map and resolved the causal fate of ±:

C1.3a — Domain type mismatch refined: R^±_α has a SIGNED first argument
  (t ∈ ℝ), while K_ITCM has UNSIGNED arguments (x, y ∈ ℝ_+). Not merely
  "2D vs 1D" — the ITCM kernel also has two arguments, but both unsigned.

C1.3b — THE DECISIVE OBSERVATION: Lorentzian spatial radialization of
  the Fourier transform gives F_t ⊗ H_{(n−3)/2}, NOT H_ν alone. The
  temporal Fourier variable ω survives. Result: 2 transform variables
  (ω, k), not 1. The Lorentzian symbol P(ω, k²) = ω² − k² is still
  a function of both variables — nothing naturally collapses it.

C1.3c — THE STATIC REDUCTION ω = 0:
  - P(0, k²) = −k², which is (up to a k-independent constant) the
    Euclidean Riesz multiplier (k²)^{−λ}.
  - From C1.2b time reversal: R̂^−(ω,r) = R̂^+(−ω,r) (frequency reversal).
  - At ω = 0: R̂^+(0,r) = R̂^−(0,r). Causal orientation ERASED.
  - The erasure is specific to ω = 0 (the unique fixed point of ω ↔ −ω).

THE COMPLETE CHAIN:

    Γ_± → J^± → (t,r) ──[ω=0]──> r ──[H_ν]──> x ∈ ℝ_+
                           ↑                        ↑
                      ± still visible         ITCM half-line
                              ↑
                         ± ERASED here

### Level C Verdict: C_erase (late) — at the static projection step

The ± datum SURVIVES spatial radialization (C1.2b) but is ERASED by the
static projection ω = 0 (C1.3c). This gives a clean factorization:

  (A) The ITCM is the STATIC SHADOW of the causal Riesz family.
      K_< and K_> are two analytic representations of a radial operator
      across its diagonal, NOT two causal orientations.

  (B) Causal orientation (Γ_±) is an independent layer that lives in
      the Lorentzian Fourier domain and is erased by the static
      projection that produces the ITCM.

  (C) Levels A and B are completely unaffected. What is corrected is
      only the old paper's causal interpretation:
        y < x ↔ "forward"    →  y < x = inner radial channel
        y > x ↔ "reflected"  →  y > x = outer radial channel
      No causal semantics attach to the ITCM ordering.

### Implication for Renormalization

The analytic continuation / complex-power structure (Levels A+B) explains
renormalization. Causal orientation (Γ_±) independently supplies
retarded/advanced propagator structure. These factor:

    Renormalization = analytic continuation of operator family
    Causality       = tube-domain orientation (independent)

### Still Open

  24. Whether Q = 0 maps to y = x under the full chain
  25. Formal identification of BGP normalization with Q-projection

---

## SESSION STATUS (2026-08-27 evening)

### Riesz–ITCM Bridge: LEVELS A AND B VERIFIED (11/11 examples)

**File:** `theories/riesz_itcm_bridge.kleis` — FROZEN, do not edit.

**Discovery:** The ITCM hypergeometric kernel used in the POT Renormalization
paper (`pot_renormalization_paper.kleis`, §9.4) is not an independent
mathematical structure. It is the radial representation of the Riesz
complex-power operator.

**Level A (established, Z3-verified):**

The equal-order ITCM kernel H_ν(-t²)^s H_ν with ν = n/2 - 1 is, after
unitary radial conjugation g(ρ) = ρ^{(n-1)/2} f(ρ), the n-dimensional
Riesz complex-power kernel |x-y|^{-n-2s}.

Specifically:
- Hypergeometric parameters (a,b;c) match exactly:
  (a,b;c)_Riesz = ((n+2s)/2, s+1; n/2) = (a,b;c)_ITCM
- Radial power-law exponents match after conjugation
- Gamma normalization: C_R(n,s)|S^{n-1}| = C_ITCM up to branch factor (-1)^s

**Level B (established, Z3-verified):**

The spectral deformation δ = μ - ν introduces:
  a_δ = (n+2s)/2 + δ/2,  b_δ = s+1 + δ/2,  c_δ = n/2 + δ

Key structural result: the Euler singular exponent c-a-b = -1-2s is
INDEPENDENT of δ. The deformation changes only the regular hypergeometric
factor, not the universal singularity:

  (1-z)^{-1-2s} × ₂F₁(A_δ, B_δ; C_δ; z)
  ↑ universal      ↑ interaction-specific

This is exactly what the Renormalization paper's Euler factorization displays.

**Level C (open, genuinely hard — attack ADVERSARIALLY):**

Does the radial singularity at ρ=r lift to Lorentzian lightcone structure
via the Γ_± tube-domain boundary values from the Analytic Geometry paper?

### Level C0: Causal-Lift Compatibility Test

Attack adversarially, not constructively. Try to DISPROVE the old
Renormalization paper's "lightcone" language first.

**The core suspicion:** The Renormalization paper may have conflated two
independent binary structures:
  - Γ_+, Γ_-  → future/past tube orientation (causal)
  - ρ < r, ρ > r  → radial ordering across the diagonal (geometric)

These are different kinds of data unless a nontrivial transform identifies
them. Retarded vs advanced is an orientation in TIME; r ≶ ρ is an ordering
of two positive RADIAL variables.

**Three possible outcomes:**

  C_+   : ITCM regions really are radial images of the two tube classes.
           The "lightcone" language survives.

  C_×   : Causal sign and radial ordering are independent. There are FOUR
           reduced branches: (ρ<r,+), (ρ<r,-), (ρ>r,+), (ρ>r,-).
           Each causal branch contains both radial regions. The old paper's
           "forward/reflected = retarded/advanced" must be corrected.
           Levels A and B become cleaner (never depended on this).

  C_-   : No natural causal lift exists. "Lightcone" language must be
           withdrawn entirely.

**Expected outcome (before calculation): C_× rather than C_+.**

**Attack sequence:**

1. TYPE THE VARIABLES. Write down exactly what r, ρ mean in ITCM, and what
   x, ξ, η mean in the causal Riesz construction. Define the proposed
   reduction map π_rad : R_α^± → K_rad^±(r,ρ). If no natural map sends
   the Lorentzian characteristic locus Q=0 to ρ=r, the claim already fails.

2. RADIALLY REDUCE THE ACTUAL TUBE BOUNDARY VALUES, not the unsigned kernel:
     bv_{Γ_±} P(ξ+iη)^{-λ}
   Keep the ± prescription all the way through angular integration.
   Target: does the result have the form
     (1 - z ± i0)^{-1-2s} ₂F₁(...; z),  z = ρ²/r²  ?

3. COUNT THE BRANCHES. If both causal orientations cross both radial
   orderings, the answer is four objects, not two. Then radial ordering
   and retarded/advanced orientation are independent.

4. COMPARE DISCONTINUITIES. Around z=1, calculate Disc(1-z)^{-1-2s} and
   compare with R_α^+ - R_α^-. A real Level-C bridge should match not
   only location but branch prescription, phase, support, and
   time-reversal action.

5. ONLY THEN ask whether ρ=r deserves the word "lightcone."
   Currently proved: ρ=r = radial coincidence singularity.
   To promote: ρ=r = reduced image of Q=0 requires an explicit causal
   reduction map. That is the theorem to seek.

If C_+ : the chain is:
  P ∈ Hyp(ϑ) → P^{-λ} → Γ_± → R_α^± → radial reduction → H_ν(-t²)^s H_μ → ₂F₁

If C_× : Levels A and B stand, Renormalization paper needs wording fix.
If C_- : same, plus deeper architectural question about ITCM.

### Preliminary C_× support (2026-08-27 evening, not yet Z3-verified)

Structural argument (needs Kleis/Z3 formalization before treating as proved):

The Lorentzian forward cone Γ_+ is self-dual, so ⟨x, v(ξ)⟩ has sign
determined by BOTH x's causal sector (V_±) AND tube orientation (Γ_±).
This gives 2 × 2 = 4 analytic branches:

  (Γ_-, V_+)  retarded future   Im⟨x,ζ⟩ < 0  (decaying)
  (Γ_-, V_-)  retarded past     Im⟨x,ζ⟩ > 0  (growing)
  (Γ_+, V_+)  advanced future   Im⟨x,ζ⟩ > 0  (growing)
  (Γ_+, V_-)  advanced past     Im⟨x,ζ⟩ < 0  (decaying)

Physical support (supp R^+ ⊆ J_+, supp R^- ⊆ J_-) kills the two
growing branches, leaving 2 physical branches. But radial ordering
(ρ ≶ r) is independent of this causal structure.

Conclusion (preliminary): ITCM integration regions are geometric radial
orderings WITHIN each causal branch, not BETWEEN them. The Renormalization
paper's "forward/reflected = retarded/advanced" is structurally wrong.
Levels A and B are unaffected and cleaner.

STATUS: Plausible structural argument, consistent with the Analytic
Geometry paper's formulas. NOT yet Z3-verified. Next session should
encode in a companion Kleis file (riesz_causal_lift.kleis) and verify.

**Architecture (the main insight of this session):**

                    complex-power operator
                            ↓
                    Riesz homogeneous kernel
                   ↙                      ↘
              δ=0                          δ≠0
         radial Riesz              spectrally deformed Riesz
              ‖                            ‖
        H_ν t^{2s} H_ν             H_ν t^{2s} H_μ
                                           ↓
                                   ₂F₁ QED/ITCM kernel

**What NOT to do:**
- Do not edit riesz_itcm_bridge.kleis (frozen)
- Do not claim ρ=r is a Lorentzian lightcone (Level C open)
- Do not retroactively edit the Renormalization paper's "lightcone" wording
  until Level C is resolved — it is now a falsifiable mathematical claim
- Do not conflate the analytic Gamma normalization (CAS check) with the
  Z3-verified algebraic identities — the file explicitly separates these

### Conceptual Position After This Session

The session revealed that several mathematical constructions that entered the
project from different directions are meeting without being forced to meet:

                    complex powers / characteristic polynomial
                                    ↓
                          Riesz-type analytic family
                         ↙                        ↘
               causal/tube structure         radial/spectral structure
                         ↓                            ↓
            POT characteristic geometry      ITCM ₂F₁ kernels
                         ↓                            ↓
              gravity/static sectors       perturbative QFT observables

The procedural QFT vocabulary now has structural counterparts:

  iε prescription        ↔  tube boundary value
  propagator             ↔  complex-power production kernel
  log divergence         ↔  critical-homogeneity resonance
  subtraction ambiguity  ↔  ker(Q) direction
  ₂F₁ renorm kernel     ↔  radial Riesz kernel + spectral deformation δ

Some arrows are established (Levels A, B). Some are verified only in
particular cases (one-loop: bubble, triangle, QED-A). Some remain
conjectural (Level C, multiloop, ω>0).

This is NOT a GUT in the traditional SU(5)/SO(10) sense. It is potentially
more foundational: a common operator architecture underlying QFT and
gravitational geometry, inside which gauge unification might eventually sit.

The ambitious possibility:

  one analytic production structure → { causal structure,
                                        quantum amplitudes,
                                        observable quotients,
                                        projected spacetime geometry }

We are not entitled to put an equals sign there. But we now have enough
exact identities that putting a question mark over the arrows is
scientifically meaningful.

### Papers Published to kleis.io (this session)

Four papers deployed to https://kleis.io/papers (Production, --branch=main):
- Analytic Geometry of the Causal Riesz Hierarchy (+ theory: pot_riesz_bgp_sectors.kleis)
- Riesz Sector Hierarchy: Critical Exponents (+ theory: pot_riesz_sector_signs.kleis)
- Riesz Homogeneity, Logarithmic Resonance, K–Q One-Loop (+ 3 theory files)
- Physical Implications of the Causal Riesz Hierarchy

Cross-references added to both Analytic Geometry and Sector Hierarchy papers
pointing to the one-loop paper [Atik2026g].

**Deploy lesson learned:** Always use `--branch=main` with wrangler pages deploy.
Without it, Cloudflare deploys to Preview (not Production), and kleis.io won't
update. The deploy script has been fixed. Skills updated.

---

## SESSION STATUS (2026-08-26 late night)

### Riesz–φ⁴ Bridge: VERIFIED (22/22 examples)

The sharpest test passed. File: `theories/pot_riesz_phi4_bridge.kleis`

**What was computed:**

Take the φ⁴ bubble with two propagators combined via Feynman
parametrization. Introduce a complex Riesz exponent α/2 for the
combined denominator [xA + (1−x)B]^{−α/2}. The 4D loop integral is:

    I(α, ρ) = Γ(α/2−2) / [16π² Γ(α/2)] · ∫₀¹ Δ(x)^{2−α/2} dx

where Δ(x) = m²(1 + ρ x(1−x)).

Key structural identity (exact, from Gamma recurrence):

    Γ(α/2−2) / Γ(α/2) = 1 / [(α/2−2)(α/2−1)]

At α = 4+2ε:  ratio = 1/[ε(1+ε)].  The pole 1/ε is explicit.

**The bridge identity (numerically verified at ρ = 1, 4, 10):**

    ∫₀¹ [1 − (1+ρx(1−x))^{−ε}] / ε dx  →  F(ρ) = ∫₀¹ ln(1+ρx(1−x)) dx

as ε → 0. The Riesz α-derivative at the critical exponent produces
EXACTLY the φ⁴ paper's convergent integral. Errors < 0.0005.

**The finite-part structure:**

    I(4+2ε, ρ) = 1/(16π²) · [1/ε − 1 − ln m² − F(ρ) + O(ε)]

    Pole (1/ε):         ρ-independent, UNIVERSAL → ker(Q)
    Constants (−1−ln m²): ρ-independent → ker(Q)
    F(ρ):               ρ-dependent → im(Q) = observable

After Q-projection:

    Q[ FP_{α=4} K(α) ] = (Q ∘ K)_{φ⁴}    ← VERIFIED

**What this means:**

    Riesz analytic continuation ↔ one-loop renormalization ↔ K–Q projection

are three descriptions of one mechanism. The Riesz pole at α=4 plays
the identical structural role as the dimensional regularization pole.
The convergent φ⁴ integral F(ρ) IS the finite part of the Riesz
continuation at the critical exponent.

**H1 (tangent) and H2 (critical exponent) confirmed as equivalent:**

The bubble combines two α=2 propagators into α=4 (H2: critical exponent).
The logarithm is the α-derivative at resonance (H1: tangent direction).
H1 is the local differential description of H2.

**β-function:** dF/dρ|_{ρ=0} = 1/6 → β = 3λ²/(16π²). Verified.

**Gamma function:** Lanczos approximation (g=7, N=9) verified against
tabulated values at Γ(1.10), Γ(1.25), Γ(1.50), Γ(1.75), Γ(1.46)
to 4+ decimal places. Gamma ratio Γ(ε)/Γ(2+ε) = 1/[ε(1+ε)] confirmed.

**Analytic proof note written:**

`docs/papers/riesz_phi4_bridge_proof.kleis` → `.pdf` (6 pages)

Four sections:
1. The analytic-continuation theorem (general d, variable α)
2. The φ⁴ bubble: resonance condition α_tot = d, bridge identity, β-function
3. The K–Q structure: pole in ker(Q), bridge FP_{α=d} = Q∘K
4. Conjectures and tests: counterterm ↔ Q-null, multi-loop, QED

Clearly separates what is standard (analytic regularization, Laurent expansion)
from what is new (resonance condition in Riesz coordinates, ker(Q) identification,
bridge identity).

**Next steps:**

- Test Conjecture 1: verify MS-bar / on-shell / momentum-subtraction schemes
  for B₀ differ by ρ-independent constants only
- Test Conjecture 3: QED vacuum polarization bridge
- Investigate whether the structural parallel BGP normalization ↔ Q-projection
  can be made into a theorem (currently a verified structural analogy)

---

## SESSION STATUS (2026-08-26 evening)

### Frozen Papers

Two papers and one research note are complete and frozen:

1. **Analytic geometry paper** (Atik 2026e):
   `docs/papers/riesz_analytic_geometry_paper.kleis` → `.pdf`
   Central chain: γ_C=0 → b_γ(s)=(s+1)(s+2) → {2,0,−2,…} → R±_α=Φ±_{α/2}(Q) → [σ±*].
   Six adversarial audit passes completed. Mathematics frozen.
   50 Z3-verified checks in `theories/pot_riesz_bgp_sectors.kleis`.

2. **Hierarchy paper** (Atik 2026f):
   `docs/papers/riesz_sector_hierarchy_paper.kleis` → `.pdf`
   Static gravitational phenomenology: 1/r, ln r, r, r² ln r.
   Frozen except for future citation updates.

3. **Physical implications research note**:
   `docs/papers/riesz_physical_implications_note.kleis` → `.pdf`
   Seven physical implications classified by strength (established / made precise / inference).
   Key epistemic boundary: "The analytic hierarchy fixes the candidate sector structure;
   the physical theory must determine sector participation and amplitudes."

### Next Active Calculation: QED–Riesz Comparison

The research note ends with the decomposition K_phys⁺ = Σ_α A_α K_α⁺
and asks what determines both sector participation and amplitudes.

Reading the existing QED papers clarified an important structural point.

**Feynman ≠ retarded/advanced.** The bare QED photon propagator is
1/(q² + i0) (Feynman prescription). The causal Riesz distributions R_2±
are retarded/advanced: R̂_2±(q) ~ 1/(q² ± i0 q⁰). They share the same
massless quadratic form and inverse first power, but D_F ≠ R_2±.

**The natural enlarged parameter space is (α, μ², boundary prescription):**

    Φ_{α,μ}^B(q) = (q² − μ²)^{−α/2}_B

where B ∈ {Feynman, retarded, advanced, ...}. Then:

    Massless causal Riesz:   (α, μ²) = (α, 0),      B = R/A
    Bare QED photon:         (α, μ²) = (2, 0),      B = F
    Källén–Lehmann dressing: α = 2, μ² continuous,   B = F

**Key observation: QED logarithms as α-derivatives.**

    ∂/∂α (q²)^{−α/2} = −½ log(q²) · (q²)^{−α/2}

At α = 2:

    ∂_α (q²)^{−α/2}|_{α=2}  ∝  log(q²) / q²

QED one-loop vacuum polarization generates log(−q²/m²)/q² terms. These
look like the tangent direction of the Riesz family at α = 2, not like
additional discrete sectors R_3, R_4, ...

**Three testable possibilities:**

    A. QED dressing moves only in mass spectral space (Källén–Lehmann);
       Riesz homogeneity is irrelevant to QED.

    B. QED dressing also probes derivatives in Riesz homogeneity space;
       the logarithmic one-loop correction IS ∂_α R_α|_{α=2}.

    C. A genuinely mixed (α, μ²) representation is required;
       neither axis alone suffices.

**The active research problem:**

Determine the relation among the Riesz homogeneity parameter α, the
Källén–Lehmann spectral mass μ², and causal/Feynman boundary prescriptions.
In particular, test whether the logarithmic one-loop QED dressing is
naturally represented by ∂_α R_α|_{α=2} rather than by additional
discrete Riesz sectors.

**Do NOT try to "decompose QED into Riesz sectors."** That was the wrong
question. The right question uses the QED work already done, respects the
Feynman/retarded distinction established in the analytic geometry paper,
and may tell us what motion through Riesz-sector space means physically.

### The φ⁴ Logarithm Connection

The φ⁴ one-loop paper (pot_phi4_oneloop_paper.kleis) puts the logarithm
at center stage. Its observable bubble content is:

    F(ρ) = ∫₀¹ ln(1 + ρ x(1−x)) dx

Observable differences are logarithms of ratios, and the β-function comes
from differentiating this expression.

The Riesz identity is:

    ∂/∂α P^{−α/2} = −½ log(P) · P^{−α/2}

At α = 2:

    ∂_α P^{−α/2}|_{α=2} = −½ log(P) / P

**Two competing hypotheses:**

**H1 — Tangent hypothesis:**
Loop logarithms correspond to derivatives in homogeneity space,
∂_α Φ_{α,μ}^B. The one-loop logarithm IS the tangent direction to the
Riesz family at α = 2.

**H2 — Critical-exponent hypothesis:**
Feynman parametrization combines several α = 2 propagators into a higher
Riesz power, and the logarithm appears because the resulting power meets
a dimension-dependent critical exponent during loop integration:

    A⁻¹B⁻¹ → ∫₀¹ D(x)⁻² dx    (α=4 combined power)
           → log D(x)           (4D critical continuation)

H1 and H2 may not be mutually exclusive. In analytic regularization,
logarithms at a critical exponent are precisely what derivatives with
respect to the exponent produce. H1 may be the local differential
description of H2.

**The K-Q / BGP normalization question (CONSERVATIVE):**

The φ⁴ paper establishes: Q∘K admits convergent representatives;
divergences arise from factoring through ker(Q).

The Riesz paper establishes: γ^s is meromorphic; R_α± is normalized
to an entire family (BGP removes the poles).

These are structurally parallel, but we have NOT proven:

    BGP normalization = Q-projection

The research question is:

    Is the passage from meromorphic complex powers to normalized
    Riesz distributions a concrete analytic model of the same
    quotient mechanism represented abstractly by Q?

If yes:
    meromorphic representative → admissible/normalized representative
maps onto
    K → Q∘K

**Concrete experimental path:**

The φ⁴ paper gives an explicit target:

    F(ρ) = ∫₀¹ ln(1 + ρ x(1−x)) dx

Try to derive this exact logarithmic integrand from an α-dependent
massive complex power Φ_{α,μ}^F, differentiate/continue at the
appropriate critical exponent, and compare constants and branch
prescriptions.

If it works exactly, we have a genuine bridge:

    Riesz analytic continuation ↔ one-loop logarithms ↔ K-Q convergent observables

**IMPORTANT**: The bubble combines two α=2 propagators via Feynman
parametrization into a combined power α=4 before loop integration.
The logarithm may appear because α=4 is the dimensional critical
exponent in n=4 (the base case R_4± = (1/8π)·1_{J±}, where the
Riesz distribution becomes a constant). This is the resonant case
pλ−n ∈ ℤ≥0 in Berest's eq. 3.8, which acquires a logarithmic term.

### The Sharpest Test

Take the φ⁴ bubble with TWO propagators combined via Feynman
parametrization. Introduce a complex exponent α/2 for the combined
denominator [xA + (1−x)B]^{−α/2}. Perform the 4D loop integral
in the convergence region. Analytically continue to the critical
exponent α_c = 4 (where pλ = n in Berest's language). Extract the
finite part at α = α_c.

Then compare, coefficient by coefficient, with the convergent Q∘K
expression already computed and Z3-verified in the φ⁴ paper:

    F(ρ) = ∫₀¹ ln(1 + ρ x(1−x)) dx

If

    FP_{α=α_c} K(α) = (Q∘K)_{φ⁴}

with correct logarithm, constants, momentum dependence, and i0
prescription, then:

    Riesz analytic continuation ↔ one-loop renormalization ↔ K-Q projection

are three descriptions of one mechanism.

If NOT, then the structural parallel is merely formal and we learn
exactly where it breaks.

**Either outcome is a result.**

### The deeper question (DO NOT ASSUME — TEST)

Could what QFT calls "renormalization" sometimes be the projected
manifestation of analytic continuation of the kernel?

If yes, the sequence divergence → regularize → renormalize would be
an artifact of choosing a singular intermediate factorization. The
underlying object K(α) would be well-defined as a distribution-valued
analytic family, while the singularity appears only when we insist on
representing it through an intermediate integral that ceases to exist
classically at the parameter of interest.

This would close the circle with the φ⁴ paper's central claim:

    "divergence in the factorization ≠ divergence of the physical map"

and give it a precise Riesz-family translation:

    meromorphic γ^s  (divergent intermediates)
    BGP-normalized R_α±  (entire / convergent Q∘K representative)

**Source papers to read first:**
- pot_phi4_oneloop_paper.kleis (K, Q, F(ρ), β-function, convergent representatives)
- pot_qed_vacuum_polarization_paper.kleis (K, Q, Π(ρ), Ward identity)
- pot_electrodynamics_paper.kleis (K_em = d, admissibility)
- riesz_analytic_geometry_paper.kleis (tube prescriptions, §5–6, resonance in §5)

### The α=2 Research Question

The analytic geometry paper establishes that α=2 is simultaneously:
- The Huygens/Green sector with light-cone support (causal property)
- The sector whose static shadow is the Newtonian 1/r potential

This is a sharp research question, NOT a result:

    Does physical admissibility preferentially select the Huygens sector?

If yes, Newtonian gravity's apparent privileged position would not come from
a privileged length scale. It would come from a privileged analytic/causal
sector — one that happens to have the cleanest propagation property in 4D.

This is experimentally much more interesting than looking for an arbitrarily
chosen "Planck-scale R₁" effect.

### Key Insight from Adversarial Audit

The six audit passes did not progressively weaken the central result. They
progressively removed claims that were broader than necessary:

    strong central theorem + narrow auxiliary claims + explicit unresolved topology

The one genuinely open mathematical question is cycle distinctness
(Open Question 6.6): are [σ+*(x)] ≠ [σ-*(x)] in relative homology?

---

## POT Methodological Foundations: The Kernel-First Route (2026-08-26)

### The Three Routes to Fundamental Physics

Most approaches to fundamental physics begin with an enormous commitment
at the first line:

**Route 1 — Lagrangian-first:**

    S = ∫ L_everything d⁴x

Choose fields, symmetry group, coupling constants, vacuum, compactification,
quantization. You have already decided what kind of mathematical object the
universe fundamentally is before deriving very much about it.

**Route 2 — State-first:**

    Ψ[universe]

Ask for the equation governing the state of everything. Same enormous
commitment, different object.

**Route 3 — POT (kernel-first):**

    K_i : f ↦ K_i f

Start with operators/kernels and ask what conditions they must satisfy if
they are to represent mutually compatible physical processes. Then examine
their intrinsic structures:

    supp(K_i),  WF(K_i),  C_i,  Σ_i, ...

and ask what can be reconstructed from them.

### The Reversal

The remarkable possibility is that quite a lot comes out before specifying
"the universe":

- If admissibility gives a characteristic quadric with Witt index one,
  you haven't *postulated* a Lorentzian spacetime — Lorentzian causal
  structure has appeared as a compatibility/admissibility consequence.

- If several physical kernel families satisfy Σ_{K₁} = Σ_{K₂} = ···
  in the appropriate sense, then a common conformal geometry can emerge
  without first declaring (M, g) to be the arena in which all of them live.

This reverses an enormous amount of conventional reasoning:

    ┌─────────────────────────────────────────────────────────────┐
    │  physics → compatibility → causal/conformal geometry  (POT) │
    └─────────────────────────────────────────────────────────────┘

rather than

    ┌─────────────────────────────────────────────────────────────┐
    │  spacetime → fields → physics              (conventional)   │
    └─────────────────────────────────────────────────────────────┘

### Euclid's Zeroth Postulate

**"Nothing falls off the universe."**

Before asking whether parallel lines meet, what angles do, or what metric
exists, Euclid assumed that the objects participating in his constructions
remain in one coherent domain. He never adds:

- "Draw a line through two points — *provided the line does not disappear
  halfway through.*"
- "Extend a segment indefinitely — *provided continuation remains admissible.*"
- "Intersect constructions — *provided neither object has wandered into a
  different universe.*"

It's so primitive that it doesn't look like an assumption.

In the operator setting, this becomes mathematically serious. If different
physical kernels are to describe phenomena in one world, their projections
cannot independently generate mutually incompatible arenas:

    K₁ → (M₁, [g₁]),   K₂ → (M₂, [g₂]),   K₃ → (M₃, [g₃])

with no coherence relation. You need:

    Their admissible projections participate in one common structure.

Otherwise "QED happens here" and "gravity happens here" don't even have
a well-defined common "here."

This is deeper than demanding that equations be covariant under the same
coordinate transformations. Covariance already assumes you've supplied the
common arena. The zeroth postulate asks what *permits* there to be a common
arena in the first place.

**Two equivalent colloquial formulations:**

1. Nothing falls off the universe.
2. Everything that interacts must agree on where "the universe" is.

Euclid didn't write it because for geometric constructions it was beneath
notice. Physics may have gotten far enough into its own foundations that
the thing too obvious for Euclid to mention becomes precisely the thing
that needs formalization.

### Connection to the Riesz Hierarchy

The Riesz-sector work becomes less speculative in this framing. We aren't
proposing a "wavefunction of the universe" and asking what happens at
10⁻³⁵ m. We're noticing that an admissible causal operator family possesses
a hierarchy R_α⁺ whose different members have different homogeneities while
sharing causal/conformal structure, and asking:

> What physical manifestations would the rest of that hierarchy have if the
> sectors already suggested by accessible observations are real?

That's a comparatively restrained question — it's a question *within* the
framework, not an additional hypothesis.

### Where This Belongs

This is foundational to the entire POT program. It belongs in:
- The book (Chapter 10 "The Verifier's Landscape" or the conclusion)
- Possibly a standalone methodological essay
- The introduction of any paper that needs to explain why POT exists

It does NOT belong inside any single technical paper (Riesz hierarchy,
lensing, galactic interaction, etc.) — those papers derive consequences
within the framework. This is about why the framework itself is structured
the way it is.

---

## ACTIVE RESEARCH: Riesz Sector Sign Structure and Cosmological Expansion (2026-08-25)

### The Observation

The adjacent Riesz sector hierarchy has a natural physical gradient:

| Sector | Potential | Force | Physical character |
|--------|-----------|-------|--------------------|
| R₂⁺ | 1/r | 1/r² | Strongly clumping (stellar/solar system) |
| R₃⁺ | ln(r/r₀) | 1/r | Coherent extended structure (galaxies) |
| R₄⁺ | r | constant | Confining if attractive; dispersive if repulsive |
| R₅⁺ | r² | ∝ r | Strongly confining if attractive; strongly dispersive if repulsive |

If the higher sectors (R₄⁺, R₅⁺, ...) enter with *repulsive* sign, the
hierarchy naturally produces:
- Gravitational clumping at short range (R₂⁺ attractive)
- Coherent galactic structure at intermediate range (R₃⁺ attractive)
- Accelerating cosmological expansion at large range (R₄⁺/R₅⁺ repulsive)

This would explain the coexistence of gravitational attraction and cosmic
acceleration *from the same hierarchy*, without a separate cosmological
constant Λ. Dark energy would be the effective description of a Riesz
sector transition.

### Connection to GI-14d

The finite-domain constraint (GI-14d from `pot_galactic_interaction_paper`)
already established that the isolated attractive C·ln(r/r₀) interaction
cannot extend unchanged to arbitrarily large separation. We noted that
naive attractive higher sectors (R₄⁺ ~ r, R₅⁺ ~ r²) would *worsen*
the confinement problem. This is now the positive statement: the higher
sectors *must* have repulsive sign (or cancellation) if finite-energy
asymptotic scattering states exist. That's a sign constraint derived
from the theory itself.

### Research Questions

1. **Sign determination**: Can the sign of each sector's coupling be
   derived from the foundational POT kernel structure, or is it a
   free parameter at each scale?
2. **Effective cosmological constant**: If R₄⁺ enters repulsively with
   coupling γ₄, does the constant-force regime reproduce Λ_eff ∝ γ₄?
   What does the observed H₀ constrain?
3. **Transition scales**: Where does R₃⁺ hand off to R₄⁺? Is this the
   boundary between galaxy clusters and the Hubble flow?
4. **Relation to conformal gravity**: Mannheim's CG has the same radial
   forms (1/r, r, r²) but *skips* ln(r). Why? Is the missing R₃⁺ in
   CG related to the fourth-order vs second-order operator difference?

### Mathematical Structure (established 2026-08-25)

**Riesz distribution signs are analytically determined:**

The static reduction of R_α⁺ in 3 spatial dimensions involves
Γ((3-α)/2). The Gamma function at negative half-integers alternates:

    R₂⁺|_static ∝ +1/r      (Γ(1/2) = +√π)
    R₄⁺|_static = -r/(8π)   (Γ(-1/2) = -2√π)
    R₆⁺|_static ∝ +r³       (Γ(-3/2) = +4√π/3)
    R₈⁺|_static ∝ -r⁵       (Γ(-5/2) = -8√π/15)

These signs are mathematical facts (Gamma function), not physical choices.

**The physical sign of each sector is:**

    physical term = C_α × R_α⁺|_static

where C_α is the coupling coefficient from the operator/projection
structure. The known couplings are C₁ = -4π, C₂ = -2π² (both negative,
from the adjacent Riesz paper). C₃ is UNKNOWN.

**Cannot determine C₃ from C₁, C₂ alone.** Two Riesz coefficients do
not determine a unique operator. Infinitely many Fourier multipliers
m(|ξ|) can share the first two terms of an asymptotic expansion.
Need either: (a) a structural principle restricting the operator class,
or (b) empirical constraints from data.

### Sharpened Research Program: Truncated Sector Effective Theory

**Do not try to complete the hierarchy from theory alone.** Instead,
treat the Riesz hierarchy as a truncated effective theory:

    K_N(r) = Σ_{α≤N} C_α R_α⁺(r)

where the truncation level N may depend on the physical regime
(scale, redshift, density).

**Central hypothesis: the Hubble tension is a sector boundary.**

Standard cosmology assumes one universal H₀. POT says: if the
gravitational kernel has scale-dependent sector content, then H₀
is not a single number. It's an effective slope that depends on
which sectors your observation weights:

    H_eff[O] = H[ Σ_α  W_{O,α} · C_α · R_α⁺ ]

where W_{O,α} is the observational weighting function for measurement
technique O on sector α.

Cepheids weight local/galactic scales (R₂⁺ + R₃⁺ dominant).
CMB weights entire causal history (R₂⁺ + R₃⁺ + R₄⁺ all contributing).
They SHOULD disagree if sectors contribute differently.

**Falsifiable prediction:** The scatter in H₀ measurements should
organize by the physical scale/redshift kernel of each technique,
not by experimental systematics. BAO, lensing time delays, standard
sirens, TRGB, masers, cosmic chronometers — each should cluster
according to sector sensitivity.

**The test:**
1. Fit truncated K_N to successively larger-scale datasets
2. Ask whether adding R₃⁺, then R₄⁺, produces statistically discrete
   improvements
3. Check whether the preferred truncation changes with scale/redshift
4. If so: sector boundaries detected empirically
5. The sign of C₃ comes out of the fit, not from theory

**Consequence:** The apparent disagreement between CMB and Cepheids
may not mean "someone measured H₀ incorrectly." It may mean:

    There is no single-sector H₀ for both experiments to measure.

### Verified Results (2026-08-25)

File: `theories/pot_riesz_sector_signs.kleis` (21 Z3-verified propositions)

**Level 1 — Sector dynamics (mathematically derived):**

- RS-2: Repulsive R₄⁺ (D > 0) restores finite-energy escape (reverses GI-14d)
- RS-3: Circular orbit equation becomes cubic (up to 3 orbits)
- RS-4: Stability criterion: a/r² + 2C/r > 3D defines critical radius
- RS-5: Force hierarchy with corrected potential signs:
    U(r) = -A/r + B·ln(r) - D·r - F₅·r²
    (U₅ = -F₅r² so that F = -dU/dr = +2F₅r, repulsive)
- RS-8: Energy-integral derivation of H²_eff:
    H²_eff(r) = 2F₅ + 2D/r - 2B·ln(r)/r² + 2A/r³ + 2E/r²
    Asymptotic: H²_eff ≈ H∞² + 2D/r + O(ln r / r²), H∞ = √(2F₅)
    H_eff approaches H∞ from ABOVE (D > 0 ⟹ H_eff > H∞ at finite r)

**Corrections applied (2026-08-25):**

1. Sign of U₅ fixed (was +F₅r², now -F₅r²)
2. H∞ derived from ODE growing mode (not circular orbits)
3. Shift-of-origin: r̈ = D + 2F₅r → x = r + r₄₅, ẍ = 2F₅x
4. Energy integral gives the 2D/r correction (factor of 2 vs naive fit)
5. "from below" → "from above" in RS-6

**Fitted transition scales (one free parameter D):**

    r₂₃ = A/B ≈ 8.9 kpc   (Newton → galactic)
    r₃₄ = B/D ≈ 1.07 Mpc   (galactic → constant force)
    r₄₅ = D/(2F₅) ≈ 9.9 Mpc   (constant force → Hubble)

χ²/dof = 1.09 with 13 measurements and 1 free parameter (D).

**D-independent invariant:**

    r₃₄ · r₄₅ = B/(2F₅) = (v_flat / H∞)²

This eliminates D entirely. The geometric mean of the two transition
radii is fixed by the galactic velocity scale and asymptotic Hubble rate:

    √(r₃₄ · r₄₅) = v_flat / H∞ ≈ 220/67.6 ≈ 3.3 Mpc

D only determines how this fixed product is divided between the two
boundaries. This is the cleanest invariant from the calculation.

**Solar system constraint (RS-10, Z3-verified):**

The sector coefficients (B, D, F₅) are NOT universal constants like G.
They belong to specific projected systems. Define the anomaly ratio:

    ε_SS = B☉ · r / (G·M☉)

Ephemeris precision requires ε_SS < ε_obs, giving B☉ < ε_obs · GM☉/r.
Naive BTFR extrapolation (B ∝ √M) gives B☉^BTFR ~ 1.5 × 10⁵ m²/s².
An illustrative ε_obs ~ 10⁻⁶ at 1 AU gives B☉ < ~890 m²/s².
Therefore B[ρ] ≠ b₀√M universally. BTFR is emergent within the
galactic class, not a universal charge law.

The proper formulation: B[ρ] = B_gal(M) · C[ρ], where C is the
coherence functional with C[ρ_galaxy] ~ 1 and C[ρ_compact] << 1.

The transition scale becomes source-dependent:

    r₂₃[ρ] = GM / (B_gal · C[ρ])

As C → 0, r₂₃ → ∞: sector truncation emerges continuously.
No discrete rule needed. The projection determines the sector.

The full chain:

    projection/coherence → sector coefficient → transition scale → observed regime


### Two Levels of the Hypothesis

**Level 1: Sector dynamics** (derived, Z3-verified)

    H²_eff(r) = H∞² + 2D/r + O(r⁻² ln r)

This is a genuine dynamical consequence of the truncated sector potential.
The 1/r correction to H² in the intermediate regime comes specifically
from the R₄⁺ constant-force sector.

**Level 2: Observational projection** (not yet derived)

A real H₀ measurement is not H_eff(r_i) at some effective distance.
It is a projection functional:

    H_i^inferred = P_i[K]

where P_i depends on the measurement technique. If the kernel is
K = C₂R₂⁺ + C₃R₃⁺ + C₄R₄⁺ + C₅R₅⁺, then schematically:

    H_i^inferred = Σ_α W_{iα} · H_α

where W_{iα} depends on the observational technique.

The Hubble tension is then not simply H(r₁) ≠ H(r₂) but potentially:

    P_SH0ES[K] ≠ P_CMB[K]

because different techniques have different sector sensitivity W_{iα}.

This explains why techniques sampling similar distance regimes (e.g.,
megamasers, JAGB, SBF, Cepheids all at z < 0.05) return different H₀
values: they have different W_{iα}, not just different effective distances.

**EPISTEMOLOGICAL STATUS of the low-z scatter:** The spread among
techniques at the same redshift (67.8 to 73.9 at z ~ 0.02-0.04) is
*consistent with* the possibility that different observational kernels
weight the sectors differently. It is NOT established as a POT projection
signal. That spread also contains real calibration systematics, different
sample volumes, peculiar-velocity corrections, anchors, distance-ladder
choices, and population effects.

**Falsification structure:**

- A, B, F₅ are fixed independently (solar system, rotation curves, CMB)
- D is fitted once from the Hubble tension
- W_{iα} must be DERIVED from how each experiment observes the universe,
  not fitted independently — otherwise enough free parameters to explain
  anything

### Graph Tooling

The Hubble sector fit plots were generated with:

- **Python 3** with **numpy** + **matplotlib** (+ scipy.optimize for χ² fit)
- Log-scale x-axis (distance in Mpc), linear y-axis (H₀ in km/s/Mpc)
- Data points colored by category (local/intermediate/early universe)
- Residual panel below the main plot

**TODO: Investigate lilaq** — Kleis has lilaq diagram support. Can these
plots be recreated as lilaq diagrams directly from the Kleis theory file?
This would keep the visualization within the Kleis ecosystem rather than
relying on external Python scripts. Key questions:
- Does lilaq support log-scale axes?
- Can lilaq do error bars?
- Can lilaq overlay model curves on scatter data?

### Observational Status (2026-08-25)

**Do not write RS-12 observational propositions yet.** Record the data
here and wait for satellite/lensing results before formalizing.

**Evidence hierarchy:**

1. SPARC → current upper bound permits POT
2. Gaia MW → requires baryonic subtraction before testing D
3. Satellites/lensing → potential direct test of D (not yet collected)

**SPARC (consistent, not confirmed):**

- 2026 paper (New Astronomy): "No evidence for Keplerian taper of
  far-out galactic rotation in the SPARC galaxy database"
  Tests for v ∝ 1/√r decline; finds none. But POT predicts -0.1 km/s/kpc,
  far below SPARC sensitivity.
- Dhiman & Sharma (2026, RAA): Yukawa interaction scale Lg > 688-801 kpc
  at 95% CL from 59 SPARC galaxies' outer logarithmic slopes.
  POT's r₃₄ ≈ 1070 kpc is ABOVE this bound → currently allowed.

**Milky Way (requires baryonic subtraction):**

Gaia DR3 shows declining rotation curve (multiple independent analyses):
- Eilers+19: slope -1.7 ± 0.1 km/s/kpc over 5-25 kpc
- Jiao+23: ~30 km/s decrease between 19.5 and 26.5 kpc
- Ou+24: v_c from ~230 (5 kpc) to ~173 (27.3 kpc)
- A 2026 review (arXiv:2608.10189) surveys the state of the art

WARNING: The raw MW slope includes baryonic structure decline (A/r term).
The proper POT test quantity is the RESIDUAL after baryonic subtraction:

    d/dr [v²_c - v²_bar] ≈ -D

NOT the raw dv/dr. The POT prediction is:

    d/dr (v²_c - v²_bar) ≈ -D ≈ -45.1 (km/s)²/kpc

This D is FIXED from the Hubble analysis. Do NOT refit D to galaxy data.
If independently measured outer-galaxy dynamics gives approximately this
number, then a coefficient extracted from Hubble-scale discrepancy has
predicted a galactic-scale residual. If it doesn't, then D itself may be
projection/source-dependent (like B). Either result is informative.

**Weak lensing (50-1000 kpc) — KEY DATASET:**

Mistele, McGaugh, Lelli et al. (2024, ApJL):
"Indefinitely Flat Circular Velocities and the Baryonic Tully-Fisher
Relation from Weak Lensing"

Using KiDS DR4, they measure circular velocities from stacked weak
lensing out to ~1 Mpc around isolated galaxies. Results are reliable
to 300 kpc (conservative) or ~1 Mpc (with stricter isolation).

Measured V_flat (weighted average, 50-300 kpc range):

    LTG bin 1: log M_b = 10.08, V_flat = 137.4 ± 11.9 km/s
    LTG bin 2: log M_b = 10.66, V_flat = 180.1 ± 13.6 km/s
    LTG bin 3: log M_b = 10.95, V_flat = 200.5 ± 11.9 km/s
    LTG bin 4: log M_b = 11.23, V_flat = 236.1 ± 15.9 km/s

Key findings:
- "No clear hint of a decline out to 1 Mpc"
- Circular velocities remain flat well beyond virial radii
- NFW halos predict decline; data doesn't show it
- Same BTFR as kinematic data — same V_flat at 300 kpc as at 30 kpc
- Both LTGs and ETGs show this behavior

CRITICAL COMPARISON WITH POT:

POT (RS-11) predicts v²_c ≈ B(1 - r/r₃₄), r₃₄ ≈ 1070 kpc.

At 300 kpc: v/v_flat = √(1 - 300/1070) = √(0.72) = 0.849 → ~15% decline
At 1000 kpc: v/v_flat = √(1 - 1000/1070) = √(0.065) = 0.255 → ~74% decline

The Mistele et al. data show NO decline at 300 kpc. The 300 kpc
data are robust and reliable. This appears to be in tension with
the universal r₃₄ from the Hubble fit.

BEFORE CONCLUDING D_galaxy ≠ D_cosmological:

The orbital formula v²_c = A/r + B - Dr describes a massive test
particle. Mistele et al. are NOT measuring orbital velocities at
300 kpc. They measure weak shear, deproject into a gravitational
potential, and express it as an equivalent circular velocity.

POT must calculate the LENSING PROJECTION of

    K = -A/r + B·ln(r) - D·r - F₅·r²

before comparing with their inferred V_c. This is the same
kernel → projection → observable chain we keep encountering.

Keep D = 45.1 (km/s)²/kpc fixed. Do NOT make it source-dependent
yet. Instead ask: what shear/convergence profile does an R₄⁺ ~ -r
kernel actually produce? Then run Mistele's deprojection procedure
conceptually in reverse to determine what "equivalent circular
velocity" they would infer from a POT R₃⁺ + R₄⁺ field.

The R₃⁺ sector alone gives a₃ ∝ 1/r → v²_c = B (exactly flat).
Before concluding that R₄⁺ has failed at 300 kpc, we need to
determine whether the weak-lensing observable is seeing R₃, or
R₃ + R₄, or some projection that differs from the massive-particle
expression.

**THIS IS THE NEXT MATHEMATICAL PROBLEM:** Derive weak gravitational
lensing for an R₃⁺ + R₄⁺ POT kernel. Mistele et al. have handed
us an experiment extending from 50 to 300+ kpc where POT predicts
the sector mixture changes substantially.

Reference: Mistele, McGaugh, Lelli, Schombert, Li, ApJL 969 L3 (2024)

**Grand Rotation Curves (satellites, 30-500 kpc):**

Sofue (2015) constructs "Grand Rotation Curves" for MW and M31 by
combining disk RC + satellite galaxy/globular cluster kinematics:
- Beyond ~30 kpc: rotation velocity declines smoothly
- Slope milder than Keplerian (NOT ∝ r⁻¹/²)
- NFW model provides good fit out to ~400 kpc
- MW virial mass estimates: 0.8-1.5 × 10¹² M☉ within 200-300 kpc

**Numerical correction note:** The slope dv/dr from the point-mass
formula A/r² was incorrectly quoted as -1.4 km/s/kpc. The correct
calculation at r = 20 kpc with A = 4.3 × 10⁵ kpc·(km/s)² gives
A/r² = 1075 (km/s)²/kpc, and with v_c ~ 200 km/s:
dv/dr|_A ≈ -1075/400 ≈ -2.7 km/s/kpc. But even this point-mass
calculation is inappropriate — the actual baryonic contribution
requires bulge + disk + gas decomposition, not a point-mass A/r.

### Next Steps

1. **Derive weak lensing for R₃⁺ + R₄⁺ kernel**: THE priority problem.
   Calculate what shear/convergence profile the POT kernel
   K = -A/r + B·ln(r) - D·r produces. Then determine what "equivalent
   circular velocity" the Mistele et al. deprojection would infer.
   This is a specific, calculable projection — not a free W_{iα}.
   Use D = 45.1 (km/s)²/kpc (fixed from Hubble). 300 kpc is the
   serious test; 1 Mpc is presently suggestive.
2. **Derive C[ρ] — the coherence functional**: What determines when a
   new sector becomes admissible and what fixes its coefficient?
   Must explain C[ρ_compact] << 1 (solar system) and C[ρ_galaxy] ~ 1.
3. **Derive W_{iα} from measurement procedures**: For each H₀ technique,
   determine the observational projection functional.
4. **Fourier multiplier analysis**: Express K₂ and K₃ in Fourier space,
   examine the multiplier structure m(|ξ|) = a|ξ|⁻² + b|ξ|⁻³ + ...
5. **Conformal gravity comparison**: Mannheim's CG has 1/r, r, r² with
   known signs. Map to Riesz sectors. Why is ln(r) missing?

### Key Files

| File | Role |
|------|------|
| `theories/pot_riesz_sector_signs.kleis` | Four-sector dynamics + constraints (26 Z3-verified) |
| `theories/pot_galactic_interaction.kleis` | GI-14d (finite-domain constraint) |
| `docs/papers/pot_galactic_interaction_paper.kleis` | Multi-center dynamics paper |
| `docs/papers/adjacent_riesz_gravity_paper.kleis` | Riesz family derivation |

### Status

**Active research.** Three levels identified:
- Level 1 (sector dynamics): derived and Z3-verified (26 propositions)
- Level 2 (observational projection W_{iα}): open problem
- Level 3 (coherence functional C[ρ]): central open problem — what
  determines sector admissibility for a given source configuration?

The solar system constraint (RS-10) establishes that BTFR cannot be a
universal charge law and that C[ρ_compact] << 1. The D-independent
invariant √(r₃₄ · r₄₅) = v_flat/H∞ ≈ 3.3 Mpc is the cleanest
quantitative result. The conceptual result is:

    sector boundaries belong to projected systems, not to absolute distance.

---

## FUTURE PAPER: Conformal Inversion, UV/IR Pairing, and Dynamical Riesz Sectors

### Origin

From a conversation about celestial navigation and the pre-Socratic instinct
to ask whether different phenomena are manifestations of one physis. The Riesz
hierarchy was recognized as extending naturally in both directions: toward
larger scales (R₃⁺, R₄⁺, R₅⁺ — galactic, intergalactic, cosmological) and
toward smaller scales (α < 2 — increasingly UV-weighted).

Captured in: `~/Downloads/navigation_riesz_conversation.pdf`

### Conformal Inversion — THREE DISTINCT OPERATIONS (2026-08-26)

**CRITICAL CORRECTION (2026-08-26, conformal audit):** The phrase
"conformal pairing" was underspecified. There are THREE distinct
operations, each giving a different pairing. The original α ↔ 8−α
claim was NOT a distributional conformal transformation law — it is
only the transformation of the interior kernel's power.

**Static (Euclidean d=3) pure inversion — CONFIRMED but limited:**

In three static spatial dimensions, Iα(r) ~ r^(α−3). Pure inversion
r → L²/r sends r^(α−3) → r^(3−α) = r^{(6−α)−3}, giving:

    α ↔ 6 − α   (Euclidean d=3, pairing formula 2d−α)

- 2 ↔ 4  (Newtonian 1/r ↔ linear r)
- 1 ↔ 5  (r⁻² ↔ r² ln r at critical)
- 3 ↔ 3  (logarithmic sector is self-dual midpoint)

**Full Lorentzian (n=4) — THREE operations with different pairings:**

    ┌────────────────────────┬──────────────────┬──────────┬──────────────────────┐
    │ Operation              │ Pairing          │ Midpoint │ What it computes      │
    ├────────────────────────┼──────────────────┼──────────┼──────────────────────┤
    │ KernelInversion        │ α ↦ 8−α = 2n−α  │ α = 4    │ Pointwise transform  │
    │ (kernel power only,    │                  │          │ of γ^{(α-4)/2} on    │
    │  NO Jacobian)          │                  │          │ cone interior I±(0). │
    │                        │                  │          │ NOT a distributional  │
    │                        │                  │          │ identity.             │
    ├────────────────────────┼──────────────────┼──────────┼──────────────────────┤
    │ DistributionPullback   │ α ↦ −α           │ α = 0    │ Full pullback I*R±(α)│
    │ (including Jacobian    │ R+ ↔ R−          │ (δ₀)    │ as distribution      │
    │  |det DI| = γ^{-4})   │                  │          │ acting on test fns.  │
    │                        │                  │          │ Flips ± orientation. │
    ├────────────────────────┼──────────────────┼──────────┼──────────────────────┤
    │ ConformalShadow        │ α ↦ 4−α = n−α   │ α = 2    │ CFT shadow: R±(α)    │
    │ (representation-       │                  │(Newton!) │ has scaling dim       │
    │  theoretic, SO(2,4))   │                  │          │ Δ = n−α, shadow has  │
    │                        │                  │          │ Δ' = α → α' = n−Δ'. │
    └────────────────────────┴──────────────────┴──────────┴──────────────────────┘

**Derivation of DistributionPullback (α ↦ −α):**

R±(α) is a distribution: it acts on test functions via integration.
Under conformal inversion I(x) = x/⟨x,x⟩, the pullback I*R+(α) is
computed by substituting y = I(x) in ∫ R+(α)(x) φ(I(x)) d⁴x:

    kernel:   γ(I(y))^{(α-4)/2} = γ(y)^{-(α-4)/2}
    Jacobian: |det DI(y)| = γ(y)^{-n} = γ(y)^{-4}
    product:  γ(y)^{(4-α)/2 − 4} = γ(y)^{(-4-α)/2}

Matching to R−(β)(y) = C(β,4) γ^{(β-4)/2}: (β−4)/2 = (−4−α)/2 → β = −α.

The Jacobian contributes exactly γ^{-4}, shifting the exponent by −4
relative to the kernel-only calculation. That is the entire difference
between α ↦ 8−α and α ↦ −α.

The inversion also maps I+(0) → I−(0) (flips causal orientation):
since ⟨x,x⟩ < 0 for timelike x (BGP convention), I(x)⁰ = x⁰/⟨x,x⟩
reverses the sign of the time component.

**Derivation of ConformalShadow (α ↦ 4−α):**

R±(α) scales as R±(α)(λx) = λ^{α-4} R±(α)(x), so its scaling dimension
is Δ = −(α−4) = 4−α (in the convention φ(λx) = λ^{−Δ} φ(x)).
In CFT, the shadow representation has dimension Δ' = n − Δ = α.
The Riesz parameter of the shadow is α' = n − Δ' = n − α = 4 − α.

**Why KernelInversion is NOT a conformal transformation law:**

The calculation γ^{(α-4)/2} → γ^{(4-α)/2} is the pointwise
substitution of I(x) into the smooth function on I±(0). It does not
define a transformation of the distribution R±(α) because:
(a) distributions act on test functions; the measure factor is required;
(b) the result, compared to R±(8−α), has the wrong action on φ.
Omitting the Jacobian is equivalent to comparing two different
mathematical objects (a function vs a density).

**STATUS:** The "conformal pairing" is now known to be underspecified.
None of the three operations has been established as the correct UV/IR
pairing for POT. The next question is:

    Which conformal action is appropriate to a causal integral operator?

This is determined by how the operator acts on its input/output fields:
a conformally covariant integral operator K: φ → Kφ transforms with
weights on both the kernel and the fields. The answer is NOT determined
by any of the three pairings alone.

**The ConformalPair predicate in Kleis carries ZERO axioms until this
is resolved. The machinery killed the first attractive conjecture
before we built physics on it.**

### Riesz–Picard–Lefschetz Bridge (2026-08-26)

**Connection to existing work:** The Picard–Lefschetz paper (Volume XII,
`docs/papers/pot_picard_lefschetz_kq_paper.kleis`,
https://kleis.io/docs/papers/pot_picard_lefschetz_kq_paper.pdf)
treats the path integral as a kernel K decomposed into Lefschetz
thimbles K_σ, with Stokes jumps changing the decomposition while
leaving Q∘K invariant. The Riesz problem has the same architecture.

**EPISTEMIC BOUNDARY — read this before anything else:**

    ┌─────────────────────────────────────────────────────────────────┐
    │ ESTABLISHED / VERIFIED (50 Kleis checks + literature):         │
    │                                                                 │
    │   BGP sector anatomy (33 checks)                               │
    │     → Bernstein–Sato: b_γ(s) = (s+1)(s+2) (9 checks)         │
    │       → Vanishing cycle: A₁, μ=1, T=id (5 checks)            │
    │         → Tube realization: R±(α) = Φ_{α/2}±(Q) (3 checks)   │
    │           → Petrovsky cycles: T± = σ±* (Berest eq. 3.16–3.23) │
    │             → [σ+*] ↔ [σ−*] under time reversal               │
    │                                                                 │
    │   The Riesz sector ladder's exceptional structure is the       │
    │   analytic shadow of the singularity geometry of the           │
    │   complexified causal quadric. Its two causal branches are     │
    │   distinct Petrovsky relative-cycle classes in the projective  │
    │   complement of the characteristic variety, exchanged by       │
    │   time reversal.                                               │
    │                                                                 │
    │   FULL CHAIN COMPLETE.  This is a paper-level result.          │
    └─────────────────────────────────────────────────────────────────┘

**Methodological note:** This progression was not planned. We began by
asking whether microscopic Riesz sectors (α < 2) might exist, followed
the mathematics rather than forcing phenomenology, and unexpectedly
landed on the singularity/cycle structure already present in the POT
program. The conformal-pairing question (α ↔ 8−α) was killed by the
distributional audit; the Bernstein–Sato route emerged as a replacement
and turned out to connect directly to Volume XII.

**CONCEPTUAL CORRECTION — conformal, not metric (2026-08-26):**

We have not left the conformal realm. The entire chain

    γ_C = 0 → b_γ(s) → R±(α) → T± → [σ±*]

requires NO choice of physical length scale.

The central object is the characteristic quadric γ = 0. A null cone
determines a conformal Lorentzian structure, not a particular metric:
if g → Ω²g, then g⁻¹(ξ,ξ) = 0 defines the same cone. The geometry
feeding the whole construction is fundamentally conformal.

This is especially visible in the final step: projectivization.
Berest works in CP³ \ Ξ*_C, which explicitly discards overall scaling
(ξ ~ λξ). We study directions of characteristics and their topology,
not metric lengths.

What we abandoned was not conformal structure, but the temptation to
confuse conformal structure with a particular conformal inversion
(α ↔ 8−α or α ↔ −α). Those were possible consequences of
particular conformal actions — not what made the construction
conformal in the first place.

The parameter α controls homogeneity (scale covariance):

    R±(α)(λx) = λ^{α−4} R±(α)(x)

This is scale covariance, NOT scale selection. There is no statement
α = 1 ⟺ 10⁻³⁰ m, no conversion α → L. That would require
additional physical information.

Therefore, the original "microscopic sector" framing is premature:

    PREMATURE:  large distances → R₃,R₄,...  small distances → R₁,R₀,...

    CORRECT:    an ordered hierarchy of homogeneities
                ..., R_{-1}, R₀, R₁, R₂, R₃, R₄, ...
                with mathematically distinguished transitions:
                  α = 3: Lorentzian integrability boundary
                  α = 2: Huygens/Green sector
                  α = 1: last classical static potential
                  α = 0: δ₀

Only after a separate scale-selection mechanism do these become
statements about Ångströms, femtometers, AU, or kiloparsecs.

The deeper hierarchy is:

    ┌─────────────────────────────────────────────────────────────────┐
    │ projective characteristic geometry + homogeneity               │
    │                  + causal orientation + analytic continuation   │
    │                                                                 │
    │                       No ruler.                                │
    └─────────────────────────────────────────────────────────────────┘

This is actually BETTER than the microscopic-sector framing. POT
does not say "here are special laws for different sizes." It says:

    HERE IS ONE CONFORMAL CAUSAL HIERARCHY.

Then some separate physical mechanism determines where different
homogeneous sectors become observable. This avoids sneaking the
QFT=small / GR=large division back in through the Riesz hierarchy.

---

#### ESTABLISHED CLAIM (Q_PL1 + Q_PL2 + Q_PL3)

**The exceptional-sector structure of the 4D causal Riesz family is
generated by the Bernstein–Sato singularity data of the complexified
characteristic quadric.**

The root sequence and the Riesz exceptional sequence coincide for a
mathematical reason, not by accident of Gamma-function poles.

**Q_PL1 — Bernstein–Sato polynomial (DONE):**

The complexified Lorentzian quadric γ_C(z) = z₀² − z₁² − z₂² − z₃²
is equivalent over ℂ to f(z) = z₁² + z₂² + z₃² + z₄². The Bernstein–
Sato identity for a nondegenerate quadric in n variables is:

    (1/4) Δ f^{s+1} = (s+1)(s + n/2) f^s

For n = 4:

    b_γ(s) = (s+1)(s+2)

Primitive roots: s = −1, s = −2.

**Q_PL2 — Root-to-sector correspondence (DONE):**

The Riesz substitution s = (α−4)/2 gives:

    b_γ((α−4)/2) = α(α−2)/4

Roots: α = 0, α = 2. These are the first two BGP exceptional values.

The □-recursion □R±(α+2) = R±(α) shifts α ↦ α−2, generating:

    2, 0, −2, −4, −6, …

This is EXACTLY the BGP exceptional set {even integers ≤ 2}.

Verified in Kleis: theories/pot_riesz_bgp_sectors.kleis (42 checks pass,
of which 9 are the PL1/PL2 verifications against the frozen BGP table).

**Q_PL3 — Monodromy of the complexified quadric (DONE):**

The singularity f = Σ z_i² at the origin is type A₁ with:

    μ = 1     (Milnor number: one vanishing cycle δ)

The Milnor fiber f⁻¹(ε) ∩ B_ρ is homotopy equivalent to T*S³
(the tangent bundle of the 3-sphere). The vanishing cycle is [S³].

Vanishing homology: H₃(F) ≅ ℤ (one generator δ).

Self-intersection of the vanishing cycle on the Milnor fiber:

    ⟨δ, δ⟩ = χ(S^{n-1}) = χ(S³) = 0

(since n = 4, the middle dimension n−1 = 3 is odd, so the Euler
characteristic of the vanishing sphere vanishes).

The Picard–Lefschetz monodromy operator:

    T(δ) = δ − (−1)^{n(n−1)/2} ⟨δ,δ⟩ δ = δ − (−1)⁶ · 0 · δ = δ

Therefore T = id on H₃(F).

**Consistency with Bernstein–Sato via Malgrange–Kashiwara:**

The monodromy eigenvalues of T are exp(−2πi s_j) where s_j are the
B-S roots. For s = −1, −2:

    exp(−2πi(−1)) = exp(2πi) = 1
    exp(−2πi(−2)) = exp(4πi) = 1

Both eigenvalues are 1. The B-S roots being integers forces
T = id on vanishing homology. ✓ Consistent.

**Key structural observation:** Topological monodromy is trivial on
the single vanishing homology class, while the Riesz family still has
nontrivial analytic-continuation structure (the exceptional sectors
with support collapse, contact terms, etc.). The non-trivial structure
is not topological winding — it is the analytic-continuation mechanism
governed by the B-S functional equation itself.

---

#### Q_PL4a — PROVED (Gårding/Berest + Liouville)

**Result:**

    R±(α) = Φ_{α/2}±(Q)     for all α ∈ ℂ

where Φ_λ±(P,x) is the Gårding tube-domain Riesz kernel:

    Φ_λ±(P,x) = (2π)^{-n} ∫ P(ξ+iη)^{-λ} e^{i⟨x,ξ+iη⟩} dξ

with η ∈ Γ± (opposite hyperbolicity cones of P).

**Convention alignment (Gårding/Berest ↔ BGP):**

    ┌──────────────────┬──────────────────────┬────────────────────┐
    │                  │ Gårding/Berest       │ BGP                │
    ├──────────────────┼──────────────────────┼────────────────────┤
    │ Polynomial       │ P (degree p)         │ Q = γ (degree 2)   │
    │ Parameter        │ λ                    │ α                  │
    │ Identification   │ λ = α/2              │ α = 2λ             │
    │ Homogeneity      │ pλ − n = 2λ − 4     │ α − 4              │
    │ Recursion        │ P(D)Φ_λ = Φ_{λ-1}   │ □R±(α) = R±(α−2)  │
    │ Base             │ Φ_0 = δ₀             │ R±(0) = δ₀         │
    │ Support          │ ±K(P,ϑ)             │ J±(0)              │
    │ Analyticity      │ entire in λ          │ entire in α        │
    └──────────────────┴──────────────────────┴────────────────────┘

**Normalization proof (N(α) ≡ 1):**

Write R±(α) = N(α) · Φ_{α/2}±(Q). Then:
- Recursion: □(N(α) Φ_{α/2}) = N(α) Φ_{(α-2)/2}
  But □R±(α) = R±(α-2) = N(α-2) Φ_{(α-2)/2}
  → N(α) = N(α-2) for all α.  N is 2-periodic.
- Base: R±(0) = δ₀ = N(0) Φ_0 = N(0) δ₀  → N(0) = 1.
- N is holomorphic, entire, bounded (both families are tempered),
  and 2-periodic → N ≡ 1 by Liouville's theorem.

**Tube ↔ support correspondence (Paley–Wiener–Schwartz):**

- supp(R+) ⊆ J+  ⟹  R̂+ holomorphic in tube with Im(ζ) ∈ −Γ+ = Γ−
- supp(R−) ⊆ J−  ⟹  R̂− holomorphic in tube with Im(ζ) ∈ −Γ− = Γ+

The ± label in Φ_λ± and R±(α) refers to the SUPPORT cone, which
is the dual of the Fourier-holomorphy cone. The sign flip is internal
to both constructions.

**IMPORTANT DISTINCTION (frozen):** retarded/advanced ≠ Feynman/anti-Feynman.

- Q ± i0 (scalar iε): Feynman-type, describes branch-cut sides.
- η ∈ Γ± (tube direction): causal orientation, TIME DIRECTION.
- The ± labels in R±(α) are causal orientations from hyperbolicity
  cones, not ad hoc sign choices. Causal structure emerges from the
  geometry of the cones.

**The complete structure:**

              Q_C = 0
             /       \
         Γ+            Γ−           (hyperbolicity cones)
          ↓              ↓
    bv_{Γ−} Q^{−α/2}   bv_{Γ+} Q^{−α/2}   (Fourier-dual tubes)
          ↓              ↓
     R̂+(α)             R̂−(α)       (boundary values)
          ↓              ↓
     R+(α)             R−(α)        (causal distributions on J±)

Verified in Kleis: TubeRep(α, ±1) = true for all α in range.
50 total checks pass.

---

#### Q_PL4b' — RESOLVED (Berest's HPL construction)

**The Gårding tube prescription IS the Petrovsky cycle construction.**

Substep (i): The relative homology group is (Berest eq. 3.19):

    [σ±*(x)] ∈ H_{n-1}(CP^{n-1} \ Ξ*_C,  X*_C \ (X*_C ∩ Ξ*_C); ℂ)

where:
- Ξ*_C = {ζ ∈ CP^{n-1} : P(ζ) = 0} is the projective characteristic
  hypersurface (complexified light cone, projectivized)
- X*_C = {ζ ∈ CP^{n-1} : ⟨x, ζ⟩ = 0} is the projective hyperplane
  dual to the spacetime point x
- The relative cycle [σ±*] depends only on the homology class, not on
  the representative, and is locally independent of x outside the
  wave front surface ±W(P,ϑ).

Substep (ii): The complex shift map (Berest eq. 3.16) is:

    σ±(x, v) : ξ ↦ ξ ∓ iv(ξ),    v ∈ V(x, P, ϑ)

where V(x, P, ϑ) is a family of smooth vector fields valued in the
hyperbolicity cone Γ(P,ϑ).

This IS the Gårding tube prescription: shifting by ∓iv(ξ) with
v(ξ) ∈ Γ+ is exactly the tube direction η ∈ Γ∓. The ∓ sign flip
matches the Paley–Wiener–Schwartz duality (support ↔ opposite tube).

The "deformation" from tube contour to Petrovsky cycle is not a
separate step — they are the SAME construction described in different
coordinates (affine ξ ∓ iv vs projective [ξ ∓ iv] ∈ CP^{n-1}).
Berest eq. 3.22 explicitly shows the integral over σ±(x,v; γ̃) in
affine coordinates equals the integral over σ±*(x) in projective
coordinates.

Substep (iii): The ± in σ± is tied to the choice of hyperbolicity
cone. Time reversal x⁰ → −x⁰ exchanges:
- The future/past cones Γ+ ↔ Γ−
- The vector fields v ↦ −v (or equivalently, flips ± in σ±)
- Therefore [σ+*] ↔ [σ−*] in the relative homology group.

**The HPL formula (Berest eq. 3.23, for pk ≥ n):**

    Φ±_k(P, x) = C_k ∫_{σ±*(x)} P(ζ)^{-k} ⟨x,ζ⟩^{pk-n} ω(ζ)

where the integral depends ONLY on the homology class [σ±*(x)].
For our case (P = Q, p = 2, n = 4, k = α/2): this is the Riesz
kernel R±(α) expressed as a rational integral over a relative cycle.

**The complete resolution:**

    T± (Gårding tube) = σ±(x,v; γ̃) (affine cycle)
                      = σ±*(x) (projective Petrovsky cycle)

All three are the same geometric object in different descriptions.
The two causal branches R+ and R− correspond to the two relative-
cycle classes [σ+*] and [σ−*], which are exchanged by time reversal.

**Connection to Volume XII:**

    complex Riesz kernel Q_C^{-α/2}
         → choice of admissible cycle [σ±*]
              → causal distribution R±(α)

This is exactly the KQ structure: K (complex kernel) decomposes via
choice of cycle into causal component kernels. The "change of cycle
decomposition ≠ change of observable kernel" principle holds: the
complex kernel Q^{-α/2} is one object, but the two cycle choices
produce two physically distinct distributions (retarded/advanced).

**The full established chain is now:**

    γ_C = 0
      → b_γ(s) = (s+1)(s+2)             [B-S polynomial]
        → exceptional set {2, 0, −2, ...} [B-S roots + recursion]
          → R±(α) = Φ_{α/2}±(Q)         [tube-domain realization]
            → [σ±*] ∈ H_{n-1}(CP^{n-1}\Ξ*, X*\(X*∩Ξ*))
                                           [Petrovsky relative cycles]
              → [σ+*] ↔ [σ−*] under time reversal

The Riesz sector ladder's exceptional structure is the analytic shadow
of the singularity geometry of the complexified causal quadric.
Its two causal branches are distinct Petrovsky relative-cycle classes
in the projective complement of the characteristic variety, exchanged
by time reversal. This connects the hierarchy directly to Volume XII.

**Literature (used):**

- Berest, "The problem of lacunas and analysis on root systems",
  Trans. AMS 352 (2000). Sections 3.1–3.3, eqs. 3.16–3.23.
  https://doi.org/10.1090/s0002-9947-00-02543-5
- Atiyah–Bott–Gårding I (1970), II (1973): original ABG theory.
  https://doi.org/10.1007/bf02394570
  https://doi.org/10.1007/bf02392039

### Lower Sectors (α < 2): Homogeneity, Not Distance

**NOTE (2026-08-26, conceptual correction):** The label "microscopic"
was premature. α labels homogeneity, not distance. Lower α sectors
dominate at higher momentum transfer (larger |k|), but "higher momentum"
≠ "smaller distance" without a scale-selection mechanism. See the
conceptual correction in the Riesz–PL bridge section above.

In momentum space, Ĩα(k) ~ |k|^{−α}. Lower α becomes relatively more
important at large |k| (UV-weighted), higher α at small |k| (IR-weighted).
This makes the hierarchy naturally bidirectional in homogeneity:

    ... α=1 (UV-weighted) ← α=2 (Newton) ← α=3 (galactic) → α=4 (IR-weighted) → α=5 ...

Questions (all concerning homogeneity, not physical distance):
- Do lower sectors (α < 2) with tiny coefficients produce intrinsic
  crossover behavior at high momentum transfer?
- If so, the crossover momentum scale would be determined by the kernel
  hierarchy itself, not by inserting a Planck length by hand.
- Physical observation is limited by information carriers and momentum
  transfer — the probe becomes part of the dynamics (pre-quantum obstruction).
- The conversion from "momentum transfer" to "distance" requires scale
  selection, which POT has not yet performed.

### Key Structural Observations

1. **Newtonian gravity is mathematically situated:** α = 2 is the last
   ordinary negative-power sector before the logarithmic critical point.
   If neighboring sectors participate in physical projections, 1/r is not
   merely historically familiar but structurally positioned in the
   conformal homogeneity hierarchy.

2. **Static shadows are only shadows:** The full Riesz sectors are dynamical
   Lorentzian objects with support, singular propagation, and conformal
   homogeneity. Energetic processes (particles, supernovae, mergers) require
   the full ω ≠ 0 content. The UV/IR pairing should first be established for
   the full causal distributions.

3. **Euclid's zeroth postulate:** "Nothing falls off the universe." Different
   physical kernels must project onto a coherent common structure — the
   admissibility/coherence condition that determines which sectors participate
   in a given physical projection.

4. **No Lagrangian required:** The approach does not start from a model of
   everything. It begins with operator/kernel compatibility conditions and
   asks what geometry can be reconstructed.

### Preliminary Computational Program (2026-08-26)

The key insight: we can do substantial calculations WITHOUT inventing a
microscopic theory or introducing a Planck-length cutoff. Distinguish
three stages:

    causal Riesz family → momentum-space scaling → candidate observables

and postpone absolute scale selection.

**Step 1: The smallest two-sector model (R₁⁺ + R₂⁺)**

In momentum space with the static-shadow convention:

    Ĩ_α(q) ∝ |q|^{−α},    I_α(r) ∝ r^{α−3}

The first UV-weighted neighbor of Newton (α=2) is α=1:

    Ĩ₁(q) ~ 1/|q|,    I₁(r) ~ 1/r²

Write the two-sector kernel:

    K̃(q) = A₂ q⁻² + A₁ q⁻¹  =  A₂ q⁻² (1 + (A₁/A₂)q)

The sector ratio K₁/K₂ = (A₁/A₂)q grows with momentum transfer.
No quantum-gravity ontology required — that's simply the homogeneity
of the Riesz hierarchy.

**Step 2: The effective spectral exponent**

Define a momentum-local homogeneity:

    α_eff(q) = −d ln|K̃(q)| / d ln q

For the two-sector model K̃ = A₂ q⁻² + A₁ q⁻¹:

    α_eff(q) = (2A₂ + A₁ q) / (A₂ + A₁ q)

Therefore:
- q → 0:  α_eff → 2  (Newtonian)
- q → ∞:  α_eff → 1  (UV-weighted sector)

The signature is a smooth crossover 2 → 1 in the logarithmic slope.

**Step 3: Full hierarchy formula**

For the general truncated kernel K̃(q) = Σ_α A_α q^{−α}:

    α_eff(q) = Σ_α  α · A_α q^{−α}  /  Σ_α  A_α q^{−α}

The effective exponent is a weighted sector average:

    α_eff = Σ α K_α / Σ K_α

Instead of thinking "small | Newtonian | galactic" in meters, investigate
trajectories through Riesz-sector space:

    α_eff : 1 → 2 → 3 → 4 ...

depending on the physical state being probed.

**Step 4: Stop setting ω = 0**

The UV-sector application should retain the full Lorentzian momentum
p = (ω, q) and the characteristic quadratic form Q(p). The real prototype:

    K̃(p) = Σ_α g_α R̃_α⁺(p)

Calculate the Lorentzian effective homogeneity:

    h_eff(p) = d ln|K̃(λp)| / d ln λ |_{λ=1}

This is much better than assigning a physical length. We can ask whether
an energetic scattering event, a static gravitational field, and a
supernova disturbance occupy different mixtures of the same hierarchy
while sharing the same characteristic cone and causal orientation.

**Step 5: Three cheap preliminary tests (do these FIRST)**

1. **Homogeneity test.** Derive the exact dilation weight of R_α⁺ and
   verify how neighboring sectors transform under p → λp.

2. **Causal compatibility test.** Verify explicitly that adding R₁⁺ to
   R₂⁺ preserves the same characteristic variety, forward support, and
   wavefront orientation. Lorentzian Riesz families have causal support
   by construction — confirm the sum does too.

3. **Conformal inversion test.** Calculate the full Lorentzian
   transformation before using the static α ↔ 6−α observation.
   Euclidean Riesz potentials have Kelvin/inversion structures, but
   the Lorentzian causal case must be derived independently.

**Step 6: First phenomenological target**

NOT atomic binding energy (gravity far too weak there). Look for an
observable naturally expressed in momentum transfer:

    A(q),  dσ/dq²,  Π(q²),  spectral density

and ask whether adding a neighboring Riesz sector produces a
characteristic change of logarithmic slope. For example, if an
amplitude contains A(q) = A/q² + B/|q|, then:

    q² A(q) = A + B|q|

That is testable and considerably harder to confuse with a mere
constant renormalization.

**The first Kleis notebook should calculate, for R₁⁺ + R₂⁺ + R₃⁺ + R₄⁺:**

- Homogeneity (dilation weights)
- Sector ratios as functions of q
- α_eff(q) for the full four-sector model
- Critical/logarithmic behavior at α = 3
- Causal support (Lorentzian)
- Conformal inversion law (if it survives Lorentzian treatment)

**CRITICAL:** Do NOT put l_P anywhere in the first calculation. If a
distinguished scale eventually appears, let the coefficients or the
scale-selection mechanism produce it rather than telling the calculation
in advance where lower-sector gravity is "supposed" to begin.

### Literature Audit Results (2026-08-26)

**Core sources (read for the audit):**

1. C. Bär, N. Ginoux, F. Pfäffle, *Wave Equations on Lorentzian
   Manifolds and Quantization*, EMS (2007). Sections 1.2, 1.4.
   https://arxiv.org/abs/0806.1036
2. S. Lazzarini & J.M. Gracia-Bondía, *Improved Epstein-Glaser
   renormalization II*, J. Math. Phys. 44 (2003) 3863.
   https://doi.org/10.1063/1.1597420
3. S.E. Trione, *On Marcel Riesz's Ultrahyperbolic Kernel*,
   Stud. Appl. Math. 79 (1988) 185-198.
   https://doi.org/10.1002/sapm1988793185
4. M. Riesz, *L'intégrale de Riemann-Liouville et le problème de Cauchy*,
   Acta Math. 81 (1949) 1-222.
   https://doi.org/10.1007/bf02395016
5. M. Riesz, *The Analytic Continuation of the Riemann-Liouville Integral
   in the Hyperbolic Case*, Canad. J. Math. 13 (1961).
   https://doi.org/10.4153/CJM-1961-003-x
6. J.A.C. Kolk & V.S. Varadarajan, *Lorentz Invariant Distributions
   Supported on the Forward Light Cone*, Compositio Math. 81 (1992) 61-106.
   https://numdam.org/item/CM_1992__81_1_61_0.pdf
7. N. Ginoux, *Linear wave equations* (lecture notes).
   https://nicolas-ginoux.perso.math.cnrs.fr/linearwave.pdf

**To read next:**

8. J.A.C. Kolk & V.S. Varadarajan, *Riesz distributions*,
   Mathematica Scandinavica 68 (1991) 273-291.
   (Directly precedes their light-cone paper; likely more relevant
   to sector-by-sector distributional structure than anything below.)

**Secondary / reconnaissance (discovered, not closely read):**

9. A.D. Soloviev, *When Is a Riesz Distribution a Complex Measure?*,
   Bull. Soc. Math. France 150 (2022). https://doi.org/10.24033/bsmf.2617
10. O. Müller, *Hadamard expansions for powers of causal Green's operators*,
    arXiv:2304.03011 (2023).
11. J. Glaser, *Formulas for Hadamard coefficients*, arXiv:2604.25763 (2026).
12. C. McKell et al., *Wave Simulations in Infinite Spacetime*,
    arXiv:2305.08033 (2023).
13. T. Sugiyama, *Lorentzian inversion and Bateman transformation*,
    Math. J. Ibaraki Univ. 44 (2012). https://doi.org/10.5036/mjiu.44.1
14. R.A. Cerutti, *Causal Riesz potentials and Poisson integrals*,
    Int. J. Pure Appl. Math. 63 (2010).
15. G. Calcagni et al., *Cosmology of fractional gravity*,
    arXiv:2604.28188 (2026).
16. L. Giusti et al., *Relativistic Scalar Fractional Gravity*,
    Class. Quant. Grav. 41 (2024). https://doi.org/10.1088/1361-6382/ad66a8
17. D. Anselmi, *Fractions and Fakeons in QFT*, arXiv:2604.23215 (2026).
18. G. Calcagni & L. Modesto, *Perturbative unitarity of fractional
    gravity*, arXiv:2603.25709 (2026).

---

#### Q1: Convention, Normalization, and Homogeneity — RESOLVED

**BGP convention (n = spacetime dimension = 4 for physics):**

For Re(α) > n:

    R±(α)(X) = C(α,n) γ(X)^{(α-n)/2}   for X ∈ J±(0)
                0                          otherwise

where γ(X) = t² − |x|² (squared Lorentzian "distance"), and

    C(α,n) = 2^{1-α} π^{-(n-2)/2} / [Γ(α/2) Γ((α-n+2)/2)]

Extended holomorphically to all α ∈ C via the recursion.

**Key identities (valid for ALL α ∈ C by analytic continuation):**

    (R1) □R±(α+2) = R±(α)                    [the □-recursion]
    (R2) γ · R±(α) = α(α−n+2) R±(α+2)       [multiplication by γ]
    (R3) (grad γ) R±(α) = 2α grad R±(α+2)
    (R4) R±(0) = δ₀                           [identity element]
    (R5) R±(α) is real for real α

**Homogeneity:** R±(α) is homogeneous of degree α − n = α − 4.
Under dilation x → λx:  R±(α)(λx) = λ^{α-4} R±(α)(x)

**Fourier transform (derived from □-recursion):**

From □R±(α+2) = R±(α) and R̂±(0) = 1:

    R̂±(α) ∝ (p² ∓ iε)^{-α/2}

where p² = p₀² − |p|².

This means the BGP index α directly matches the Euclidean Riesz index:
the static restriction (p₀ = 0) gives |q|^{-α}, which is the Euclidean
Riesz multiplier. **The POT sector index IS the BGP index.** No offset.

**Epstein-Glaser explicit formula (alternative normalization):**

    G_α^±(x) = ∓i e^{∓iπα} Γ(2-α) / [4^α π² Γ(α)] (t²-r² ± iε)^{α-2}
    Ĝ_α^±(p) = (2π)^{-2} e^{∓iπα} (p² ∓ iε)^{-α}

Their α corresponds to BGP's α/2 in the Fourier exponent.

---

#### Q2: What Happens Below R₂⁺ — RESOLVED

**Support classification for n = 4:**

The exceptional set is {even integers ≤ 2} = {..., -4, -2, 0, 2}.
For α NOT in this set: supp(R±(α)) = J±(0) (full causal cone).
For α IN this set: supp(R±(α)) ⊆ C±(0) (light cone or origin).

Specific values:
- R±(2): supp = C±(0). THE retarded/advanced Green function of □.
  Support concentrated on the light cone (Huygens principle in n=4).
- R±(0): = δ₀. Support = {0}.
- R±(-2): = □δ₀. Support = {0}.
- R±(-2k): = □^k δ₀ for k ≥ 0. Support = {0}.

For non-exceptional values:
- R±(1): supp = J±(0) (full cone). R̂±(1) ∝ (p²)^{-1/2}.
  This is a FRACTIONAL power of the propagator.
- R±(3): supp = J±(0). R̂±(3) ∝ (p²)^{-3/2}. Also fractional.
- R±(-1): supp = J±(0). R̂±(-1) ∝ (p²)^{+1/2}. UV-amplifying!

**CRITICAL FINDING:** For α < 0, R̂±(α) ∝ (p²)^{-α/2} GROWS with p.
These are differential-operator-like kernels, amplifying UV modes.
The family crosses from "smoothing" (α > 0) through "identity" (α = 0)
to "differentiating" (α < 0). The crossover at α = 0 is δ₀.

**The naive static picture breaks:** The static shadow of R±(1) is
I₁(r) ∝ r^{-2}, which is perfectly well-behaved as a radial function.
But the FULL Lorentzian R±(1) has Fourier multiplier (p²)^{-1/2}, a
fractional power. This is exactly the kind of operator studied in the
recent fractional gravity literature (Calcagni, Anselmi, Giusti).

For R±(-1): The static shadow would be r^{-4}, very singular. But the
Lorentzian distribution has support on J±(0) and is well-defined. The
distributional machinery handles the singularity automatically.

---

#### Q3: Conformal Transformation Law — RESOLVED: THREE DISTINCT OPERATIONS

**CRITICAL CORRECTION (conformal audit, 2026-08-26):** The original
audit identified α ↔ 8−α as "the most important finding" and called it
the Lorentzian conformal pairing. That claim was WRONG. α ↔ 8−α is only
the transformation of the pointwise kernel on the cone interior. Including
the Jacobian (as required for distributional pullback) gives α ↔ −α.
The CFT shadow representation gives yet another pairing: α ↔ 4−α.

**Euclidean case (d = 3 spatial dimensions):**

Even the Euclidean case already has multiple operations:

Pure inversion: I_α(L²/r) ∝ r^{3-α} ∝ I_{6-α}(r). Pairing: α ↔ 6−α.
Kelvin transform (WITH weight |x|^{2-d}): α ↔ 5−α. Midpoint: α = 5/2.

**Lorentzian case (n = 4) — THREE operations, three pairings:**

(See "Conformal Inversion — THREE DISTINCT OPERATIONS" section above
for the full table, derivations, and the reason KernelInversion is not
a distributional conformal transformation law.)

    KernelInversion:      α ↦ 8−α   (midpoint 4, kernel power only)
    DistributionPullback: α ↦ −α    (midpoint 0, full I*R±(α), flips ±)
    ConformalShadow:      α ↦ 4−α   (midpoint 2, CFT Δ ↔ n−Δ)

The three midpoints (4, 0, 2) are all DIFFERENT and have different
physical interpretations. The original claim "midpoint is R₄" applied
only to KernelInversion, which is not a well-defined distributional law.

**Why the kernel-only calculation was misleading:**

The calculation γ^{(α-4)/2} → γ^{((8-α)-4)/2} is correct on I±(0).
But comparing it to R±(8-α) implicitly assumes the distributions have
the same normalization action on test functions. They do not: the
Jacobian |det DI| = γ^{-4} modifies the measure, shifting the effective
exponent by exactly −4 (turning 8−α into −α).

**Lorentzian conformal invariance of the wave equation:**
McKell et al. confirm that □ is conformally invariant in R^{3,1}:
K_Φ u = ϕ^{(n-1)/2} · u ∘ Φ preserves □u = 0. The inversion x → x/x²
together with Lorentzian similarities generates the full conformal
group SO(2,4).

**STATUS:** "Conformal pairing" is now known to be underspecified.
No paper found giving the full transformation for the causal Riesz
family. The open question is:

    Which conformal action is appropriate to a causal integral operator?

A conformally covariant integral operator K: φ → Kφ transforms with
weights on both the kernel and the fields, so the answer is NOT
determined by any of the three bare pairings alone.

The ConformalPair predicate in Kleis carries ZERO axioms.

---

#### Q4: Critical Sectors and Residues — RESOLVED

**In n=4 Lorentzian spacetime:**

The BGP exceptional values are {even integers ≤ n−2 = 2}:
    α = 2, 0, −2, −4, ...

At these values, R±(α) has support on C±(0) or {0} (not the full cone).
Logarithms, finite parts, and contact terms appear.

**CRITICAL INSIGHT: The logarithmic sectors (α=3,5,...) are NOT
exceptional in the Lorentzian family.** R±(3) and R±(5) are perfectly
well-defined distributions with support on J±(0). The logarithmic
behavior (ln r, r² ln r) appears ONLY in the static shadow — when you
restrict to ω=0 and compute the Euclidean Riesz potential in d=3.

The Lorentzian family is CLEANER than the Euclidean one. The static
restriction introduces its own singularity structure (d=3 poles of
Γ((3-α)/2) at α=3,5,...) that is not present in the n=4 Lorentzian
distributions.

**The Lorentzian exceptional structure vs Euclidean critical structure:**

| α | Lorentzian (n=4) | Euclidean static (d=3) |
|---|---|---|
| -2 | Exceptional: □δ₀ | Regular: r^{-5} |
| -1 | Regular (full cone) | Regular: r^{-4} |
| 0 | Exceptional: δ₀ | Regular: r^{-3} |
| 1 | Regular (full cone) | Regular: r^{-2} |
| 2 | Exceptional: □-Green fn, on C± | Regular: r^{-1} = 1/r |
| 3 | REGULAR (full cone) | CRITICAL: ln(r/r₀) |
| 4 | Regular (full cone) | Regular: r |
| 5 | REGULAR (full cone) | CRITICAL: r² ln(r/r₀) |
| 6 | Regular (full cone) | Regular: r³ |

This table is EXTREMELY important. The "special" sectors in POT
(the logarithmic ones) are special only from the static viewpoint.
The full Lorentzian distributions see no singularity there.

---

#### Q5: Gravitational Phenomenology — RESOLVED

**Active fractional gravity literature (2024-2026):**

1. **Calcagni et al.** (2026): "Cosmology of fractional gravity."
   Uses self-adjoint fractional d'Alembertians (□²)^{γ/2} in the
   gravitational action. UV-complete quantum gravity candidate.
   Finds de Sitter as exact stable solution. Connection to
   multi-fractional spacetime geometry.

2. **Giusti et al.** (2024): "Relativistic Scalar Fractional Gravity"
   (RSFG). DM stress-energy couples to scalar curvature via
   fractional □. Recovers Newtonian fractional gravity in weak field.
   γ_PPN deviates from GR, but lensing unaffected. New non-local
   force on DM fluid.

3. **Anselmi** (2026): "Fractions and Fakeons in QFT." Fractional
   powers of □ with fakeon prescription for unitarity. Multiple
   inequivalent Minkowskian formulations from same Euclidean theory.
   Ward and Cutkosky identities preserved.

4. **Calcagni & Modesto** (2026): Perturbative unitarity of fractional
   field theories. Self-adjoint (□²)^{γ/2} for γ > 0. Physical
   spectrum has standard mass pole plus virtual fakeon cloud.
   Super-renormalizable for γ > 2.

**HOW POT DIFFERS from this literature:**

The fractional gravity papers use a SINGLE fractional operator □^s
with a continuous exponent s, typically in a modified action:

    S = ∫ R (□²)^{γ/2} R d⁴x  + matter

POT proposes a DISCRETE HIERARCHY of causal Riesz sectors:

    K = Σ_α A_α R±(α)   with α = 1, 2, 3, 4, 5, ...

The key differences:
- POT: discrete α values, each with its own coupling A_α
- Fractional gravity: continuous γ, single operator
- POT: sum of sectors with different homogeneities
- Fractional gravity: single operator with one modified homogeneity
- POT: sector transitions at specific scales (r₂₃, r₃₄, etc.)
- Fractional gravity: smooth modification at all scales
- POT: no modified action — works from kernel/operator compatibility
- Fractional gravity: modified gravitational action

**HOWEVER:** The fakeon/unitarity machinery from Anselmi and Calcagni
may be relevant when considering the Lorentzian continuation of
fractional-index Riesz sectors (α = 1, 3, 5, ... are half-integer
in the EG convention). The distributional difficulties they identify
for non-integer powers of p² are exactly the difficulties we'll face.

---

### VERIFIED SECTOR TABLE: R±(α) for α = −1, 0, 1, 2, 3, 4, 5

Source: BGP Prop. 1.2.4, n = 4 (Minkowski R^{3,1}).

**Definitions (BGP §1.2):**

    γ(X) := −⟨X,X⟩ = t² − |x|²        (positive on timelike vectors)

    For Re(α) > 4:
    R±(α)(X) = C(α,4) γ(X)^{(α-4)/2}   on J±(0), zero elsewhere

    C(α,4) = 2^{1-α} π^{-1} / [Γ(α/2) · Γ((α-2)/2)]

    Extended to all α ∈ C by holomorphic continuation via □R±(α+2) = R±(α).

**Normalization constants C(α,4):**

    α=5:  C = 1/(6π²)      [Γ(5/2)=3√π/4, Γ(3/2)=√π/2]
    α=4:  C = 1/(8π)        [Γ(2)=1, Γ(1)=1]
    α=3:  C = 1/(2π²)       [Γ(3/2)=√π/2, Γ(1/2)=√π]
    α=2:  C = 0             [Γ(0) = pole → exceptional]
    α=1:  C = −1/(2π²)      [Γ(1/2)=√π, Γ(−1/2)=−2√π → NEGATIVE]
    α=0:  R±(0) = δ₀        [double pole in denominator]
    α=−1: defined by continuation: R±(−1) = □R±(1)

**Kernel on I±(0) (open interior of the causal cone):**

    R±(5)|_{I±} = γ^{1/2} / (6π²)       smooth, grows mildly
    R±(4)|_{I±} = 1/(8π)                 CONSTANT on the entire cone
    R±(3)|_{I±} = γ^{-1/2} / (2π²)      singular at light-cone boundary C±
    R±(2)|_{I±} = 0                      supported ON C± only (Huygens)
    R±(1)|_{I±} = −γ^{-3/2} / (2π²)     strongly singular at C±, NEGATIVE

Note the sign flip at α=1: C(1,4) < 0 because Γ(−1/2) < 0.

**The table:**

| α | Deg | □-recursion | Support | C±(0) behavior | ω=0 shadow | Except.? |
|----|-----|-------------|---------|----------------|------------|----------|
| −1 | −5 | □R±(1)=R±(−1) | J±(0) | defined by cont. | r⁻⁴ | No |
|  0 | −4 | □R±(2)=δ₀ | {0} | = δ₀ | δ(x) | YES |
|  1 | −3 | □R±(3)=R±(1) | J±(0) | γ⁻³/² singular | r⁻² | No |
|  2 | −2 | □R±(4)=R±(2) | C±(0) | ON the cone | 1/r | YES |
|  3 | −1 | □R±(5)=R±(3) | J±(0) | γ⁻¹/² singular | ln(r/r₀) | No* |
|  4 |  0 | □R±(6)=R±(4) | J±(0) | constant 1/(8π) | r | No |
|  5 | +1 | □R±(7)=R±(5) | J±(0) | γ¹/² → 0 | r²ln(r/r₀) | No* |

*Lorentzian-regular; Euclidean-critical (static shadow has log from
Γ((3−α)/2) pole at α=3,5 in d=3).

**Deg** = homogeneity degree α−4 under dilation X → λX.
**Support**: J± = closed causal cone; C± = light cone; {0} = origin.
**Except.?**: whether α ∈ {even integers ≤ 2} (the BGP exceptional set for n=4).

**Observations from the exact BGP data:**

1. **R±(4) is a constant on its support.** Homogeneity degree 0. It is
   the indicator function of the causal cone (up to normalization).
   This is the ONLY sector that is scale-invariant.

2. **R±(2) is the only sector with support on C±(0) alone** (Huygens
   principle, n=4 specific). All other α > 0 non-exceptional sectors
   fill the full causal cone J±(0). Newton's sector is structurally
   unique: it propagates ON the light cone. All others propagate
   INSIDE it.

3. **The sign of C(α,4) alternates for odd-integer α.** C(3,4) > 0 but
   C(1,4) < 0. This is from the Gamma function at negative half-integers:
   Γ(−1/2) = −2√π, Γ(−3/2) = +4√π/3, Γ(−5/2) = −8√π/15, ...
   The sign alternation is a mathematical fact, not a physical choice.

4. **The logarithmic sectors (α=3,5) are Lorentzian-regular.** R±(3) is
   a perfectly well-defined distribution with support on J±(0). The
   log only appears in the ω=0 static shadow (Euclidean d=3 pole).
   The Lorentzian family is cleaner than the static restriction suggests.

5. **R±(−1) is obtained by applying □ to R±(1).** Since R±(1) is already
   singular at C±(0), R±(−1) is even more singular. For α ≤ 0 the
   distributions become increasingly derivative-like (differential
   operators applied to δ₀ or singular cone distributions).

---

### Execution Plan: Two Parallel Tracks (2026-08-26)

**Track A — Literature Reconnaissance (DO FIRST)**

Survey what is already known. Five specific questions:

1. **Exact convention and homogeneity.** Nail down the normalization of
   R_α±, the relation □R_{α+2}± = R_α±, its dilation degree, Fourier
   transform, and exceptional values. The family extends holomorphically
   as distributions (goes back to Marcel Riesz's hyperbolic
   Riemann-Liouville work) — don't reinvent this.

2. **What actually happens below R₂⁺.** Determine R₁⁺, R₀⁺, R₋₁⁺, ...
   distributionally. Identify when ordinary homogeneous kernels turn into
   cone-supported or origin-supported distributions. This may substantially
   modify the naive static r⁻², r⁻³, ... picture.

3. **Conformal transformation law.** THE BIG ONE. Euclidean Riesz potentials
   definitely have Kelvin/inversion transformation laws (our inversion
   thought wasn't arbitrary). Need the corresponding statement — or proof
   that there isn't one in the form we expect — for the forward Lorentzian
   causal family.

4. **Critical sectors and residues.** Track exactly where logarithms,
   finite parts, δ/contact terms, and scale covariance enter. Substantial
   mathematical literature on Lorentzian complex powers and residues may
   give better machinery than treating every exceptional α manually.

5. **Has anybody attached this hierarchy to gravitational phenomenology?**
   Search broadly, but distinguish genuine causal Riesz-sector constructions
   from generic "fractional gravity." A paper containing (−□)^s isn't
   automatically doing what POT is doing.

Search terms: Lorentzian Riesz distributions, Riesz potentials on
Minkowski space, conformal inversion of causal Green functions, Kelvin
transform hyperbolic operators, fractional powers of d'Alembertian,
fractional wave equations, Bérest-Gindikin-Riesz, causal distributions
analytic continuation, Marcel Riesz hyperbolic Riemann-Liouville,
Lorentzian complex powers residues.

**First milestone (concrete):**

    Can we fill a verified table for R₋₁⁺, R₀⁺, R₁⁺, R₂⁺, R₃⁺, R₄⁺, R₅⁺?

giving for each sector:
- Homogeneity (dilation degree)
- Causal support
- □-recursion relation
- Static shadow (ω = 0 restriction)
- Exceptional/contact terms
- Conformal behavior (known or unknown)

If we can fill that table without hand-waving, we know whether there is
a lower-sector Riesz story worth pursuing.

**Track B — Kleis Scratch Model**

Start with the deliberately minimal static ansatz:

    K̃(q) = A₁ q⁻¹ + A₂ q⁻² + A₃ q⁻³ + A₄ q⁻⁴

Compute:
- Sector ratios: K₁/K₂ = (A₁/A₂)q, K₃/K₂ = (A₃/A₂)/q
  (UV/IR tendencies fall out immediately without meters)
- α_eff(q) = −d ln|K̃| / d ln q  for the four-sector model
- Whether the hierarchy gives clean monotone crossovers, multiple
  transition regions, sign-sensitive cancellations, or pathologies

Use symbolic coefficient ratios A₁:A₂:A₃:A₄ — do NOT fit experimental
data yet. Ask structural questions first.

Kleis should explicitly distinguish three predicates:
- StaticShadow(α) — the ω = 0 restriction
- CausalSector(α) — the full Lorentzian distribution
- ConformalPair(α, β) — CONJECTURE ONLY: α + β = 6?

The last one must NOT be used to prove anything until Track A or an
independent derivation establishes it. Protect against accidentally
turning the static observation into a hidden premise.

**New observation — dimensional consistency of coefficients:**

Different R_α have different homogeneities, so the A_α cannot all
carry the same dimension. The ratios A_{α+1}/A_α must compensate
this difference. These ratios may be precisely where a physical
crossover parameter eventually enters. Look here BEFORE invoking l_P,
particle masses, AU, kpc, or anything else. If POT eventually selects
metric scale, these coefficient relations might tell us how the
conformal hierarchy acquires physical scale after scale selection.

Then repeat with:
- Full Lorentzian variable p = (ω, q) and actual causal Riesz normalization
- h_eff(p) instead of α_eff(q)

**Hard rule — UPDATED by conformal audit (twice):** The phrase
"conformal pairing" was underspecified. Three distinct operations exist:
KernelInversion (α↦8−α), DistributionPullback (α↦−α, flips ±),
ConformalShadow (α↦4−α). See "THREE DISTINCT OPERATIONS" section above.
Do NOT encode any single pairing as "the" conformal law. Encode all
three as separate named operations and keep ConformalPair empty.

**New primary direction: Riesz–Picard–Lefschetz bridge.** The conformal
pairing question is now deprioritized. The more structural question is
whether the Bernstein–Sato polynomial of γ reproduces the exceptional
α-sequence, and whether R+ vs R− are distinct boundary-value cycles
around the complexified quadric γ_C = 0. See "Riesz–Picard–Lefschetz
Bridge" section above.

**Success criterion — UPDATED:** The original criterion (consistent UV/IR
structure) still applies, but the Riesz–PL bridge adds a stronger one:
if Q_PL1 and Q_PL2 align (B-S roots = exceptional Riesz sectors), that
connects the hierarchy paper to Volume XII structurally. If all four
Q_PL questions align, the Riesz hierarchy and PL machinery are two
descriptions of the same analytic-continuation geometry — that is a
paper in itself.

### Prerequisites Before Writing

**Literature (completed 2026-08-26):**

- [x] **Convention and normalization:** BGP is standard. R̂±(α) ∝ (p²)^{−α/2}.
      POT index = BGP index. No offset needed.
- [x] **What happens below R₂:** R±(1) exists with (p²)^{−1/2} multiplier.
      R±(0) = δ₀. R±(−k) are differential operators. UV/IR crossover at α=0.
- [x] **Conformal inversion:** CORRECTED TWICE.
      First correction (kernel-only): α ↔ 8−α, midpoint R₄.
      Second correction (distributional audit): α ↔ 8−α is NOT a
      distributional law — it omits the Jacobian. Three distinct operations:
      KernelInversion (α↦8−α), DistributionPullback (α↦−α, flips ±),
      ConformalShadow (α↦4−α). "Conformal pairing" was underspecified.
      ConformalPair predicate remains empty.
- [x] **Critical sectors:** Logarithmic sectors (α=3,5) are Lorentzian-regular,
      Euclidean-critical. The Lorentzian family is cleaner than the static shadow.
- [x] **Prior phenomenological work:** Active fractional gravity literature
      (Calcagni, Giusti, Anselmi 2024-2026). POT differs by using a DISCRETE
      sector hierarchy vs. a single fractional operator. Fakeon prescription
      may be needed for odd-α Fourier transforms.

**Literature (still open — conformal, deprioritized):**

- [ ] Wavefront set preservation under sector summation R₁ + R₂
- [x] Full distributional pullback of Lorentzian inversion — RESOLVED:
      α ↦ −α (not 8−α). Jacobian γ^{-4} shifts the exponent. Flips ±.
- [ ] Determine which conformal action applies to a causal integral
      operator K: φ → Kφ (kernel + field weights, not kernel alone)
- [ ] Contact terms at exceptional α under DistributionPullback
      (C(α,4)/C(−α,4) ratio diverges when −α is exceptional)

**Literature (Riesz–PL bridge):**

- [x] Q_PL1: b_γ(s) = (s+1)(s+2) for n=4. DONE.
      Derived from Δf^{s+1} = 4(s+1)(s+n/2)f^s for nondegenerate quadric.
      Encoded and verified in theories/pot_riesz_bgp_sectors.kleis (9 checks).
- [x] Q_PL2: Roots reproduce exceptional set. DONE.
      s = (α−4)/2 maps roots s=−1,−2 to α=2,0. □-recursion α↦α−2
      generates {2,0,−2,−4,...} = BGP exceptional set exactly.
      Verified against is_exceptional() in Kleis (42 total checks pass).
- [x] Q_PL3: Monodromy of complexified quadric. DONE.
      A₁ singularity, μ=1 (one vanishing cycle δ ≅ S³).
      ⟨δ,δ⟩ = χ(S³) = 0. T = id on H₃(F) ≅ ℤ.
      B-S roots s=−1,−2 → eigenvalues exp(−2πi·s) = 1,1. ✓ Consistent.
      Topological monodromy trivial; analytic structure non-trivial.
- [x] Connection between B-S roots and monodromy eigenvalues. DONE.
      Integer B-S roots ⟹ unipotent monodromy (eigenvalue 1).
      Verified via Malgrange–Kashiwara theorem for the A₁ case.
- [x] Q_PL4a: R±(α) = Φ_{α/2}±(Q) for all α. DONE.
      Gårding/Berest tube-domain construction. Parameter match λ=α/2.
      Normalization N(α)≡1 by Liouville (holomorphic, 2-periodic, N(0)=1).
      TubeRep promoted from quarantined to proved in Kleis. 50 checks pass.
- [ ] Q_PL4b' substep (i): Identify the exact relative homology group
      H_*(X,A) used in Berest's HPL construction. (Berest, ABG.)
- [ ] Q_PL4b' substep (ii): Trace Gårding tube contour η∈Γ± into
      Petrovsky cycle σ±*(x) via deformation. (ABG I/II, Pham.)
- [ ] Q_PL4b' substep (iii): Action of time reversal x⁰→−x⁰ on
      [σ±*]. Target: [σ+*] ↔ [σ−*]. (ABG, Mizera/Mastrolia.)

**Kleis (to do — conformal, deprioritized):**

- [ ] Encode ALL THREE pairings (KernelInversion, DistributionPullback,
      ConformalShadow) as distinct operations — not as ConformalPair axioms
- [ ] Compute C(α,4)/C(−α,4) normalization ratios for pullback

**Kleis (to do — α_eff and sector ratios):**

- [ ] α_eff(q) for static four-sector model (symbolic coefficients)
- [ ] Sector ratio crossover structure
- [ ] Causal compatibility of R₁⁺ + R₂⁺ sum
- [ ] Lorentzian h_eff(p) and comparison with static α_eff(q)
- [ ] Dimensional consistency of A_{α+1}/A_α coefficient ratios

**Kleis (to do — Riesz–PL bridge, PRIMARY):**

- [x] Encode b_γ(s) = (s+1)(s+2) — DONE (9 verified checks)
- [x] Verify root-to-exceptional-sector correspondence — DONE
- [ ] Encode monodromy data (Q_PL3) if tractable
- [ ] Connect to existing Volume XII structures (K-factorization,
      intersection numbers, Stokes jumps)

### Status — UPDATED (2026-08-26, fourth update: full chain + conceptual correction)

**The Riesz–Picard–Lefschetz bridge is COMPLETE. Full chain established.**

**Completed:**
1. The sector table is filled and frozen (Q1–Q2, 33 BGP checks pass)
2. The conformal question is resolved as three-way split (Q3)
3. The logarithmic sectors are Lorentzian-regular (Q4)
4. The relationship to fractional gravity is clear (Q5)
5. Q_PL1: b_γ(s) = (s+1)(s+2) for n=4
6. Q_PL2: roots reproduce BGP exceptional set exactly
7. Q_PL3: A₁ singularity, μ=1, monodromy T=id
8. Q_PL4a: R±(α) = Φ_{α/2}±(Q) by Gårding/Berest, N(α)≡1 by Liouville
9. Q_PL4b': T± = σ±*(x) by Berest eq. 3.16–3.23; [σ+*] ↔ [σ−*] under
   time reversal (Gårding tube prescription IS Petrovsky cycle construction)
10. CONCEPTUAL CORRECTION: the hierarchy is conformal (no ruler); α labels
    homogeneity, not distance; scale selection is a separate mechanism

**50 Kleis checks pass** (33 BGP + 9 B-S + 5 monodromy + 3 tube rep).

**FULL ESTABLISHED CHAIN:**

    γ_C = 0  →  b_γ(s) = (s+1)(s+2)  →  exceptional set {2,0,−2,...}
             →  R±(α) = Φ_{α/2}±(Q)   (tube-domain boundary values)
             →  [σ±*] ∈ H₃(CP³\Ξ*, X*\(X*∩Ξ*))  (Petrovsky cycles)
             →  [σ+*] ↔ [σ−*] under time reversal

This is a paper-level result connecting the Riesz sector hierarchy
to the Volume XII KQ architecture.

**Conceptual framing (corrected):**

POT does not say "here are special laws for different sizes."
It says: HERE IS ONE CONFORMAL CAUSAL HIERARCHY. The deeper
structure is: projective characteristic geometry + homogeneity +
causal orientation + analytic continuation. No ruler.

Scale selection — which sectors become observable at which momentum
transfer — is a separate physical problem, not part of the hierarchy
itself. The "microscopic" label was premature.

**Next directions:**
- Write the paper (the chain is the paper)
- The conformal three-way split belongs in a separate note, not here
- Scale selection (α → L) is a distinct investigation
- Relationship to Volume XII: explicit KQ factorization dictionary

---

## Compiled Bellman Controller + Book Voice Rewrite

## Current State (2026-08-20)

### Phase Summary

| Phase | Description | Status |
|-------|-------------|--------|
| 1 | Canonical semantic foundation | COMPLETE AND FROZEN |
| 2 | K1_exact controller audit | COMPLETE |
| 3 | K2_exact construction | COMPLETE |
| 4 | Full Krylov chain K1–K5, compiled A₅ | COMPLETE |
| 5 | K5 non-emptiness (A₄⊊A₅) | PROVEN |
| 6 | A₆ compilation | IN PROGRESS (C generated, not wired) |

### Compiled Bellman Controller (Γ₉* / A₅)

The Bellman feedback law is compiled to native C via:

```
Kleis theory → bellman_k{n}.c → WASM → wasm2c → k_mono_a{n}.c → semantic_mcp_c
```

The live binary (`bellman_compiled/semantic_mcp_c`, 2MB) serves `query_move`
over MCP JSON-RPC. It evaluates the full A₅ attractor in pure C enumeration
with no Z3 at runtime.

**Compilation pipeline tools:**
- `gen_bellman.py` — generates C for each K-level
- `build_level.sh` — compiles C → WASM → decompile → monomorphize
- `wire_level.py` — rewires semantic_mcp.c to use new level
- `check_flat.py` — validates monomorphized output

**Artifact status:**

| Level | C source | WASM | Monomorphized | Wired into MCP |
|-------|----------|------|---------------|----------------|
| A3 | yes | 176K | k_mono_a3.c (2.8MB) | no |
| A4 | yes | 545K | k_mono_a4.c (9.1MB) | no |
| A5 | yes | 1.6MB | k_mono_a5.c (29MB) | **YES (live)** |
| A6 | bellman_a6.c exists | no | no | no |

### Match Results vs Tiltak

Controller: `Semantic/Γ₉*` with A₅ attractor.
Opponent: Tiltak MCTS at 10,000 nodes/move.

15 match runs completed (Aug 1–2). All runs were interrupted before full
100-game completion. Best available aggregates:

| Run | Games | F₄ win rate | Bellman % of F₄ moves | Max K fired |
|-----|-------|-------------|----------------------|-------------|
| run14 | 36 | 52.8% | 10.7% | K5 |
| run13 | 34 | 50.0% | 12.8% | K5 |
| run15 | 1 | 100% | 21.7% | K6 |

**Pattern:** As White, F₄ often MCTS-warms then lands a Bellman finishing
ladder (K5→K4→K3→K2→K1). As Black, many games have 0 Bellman moves — pure
MCTS — and Tiltak often wins. Bellman coverage is ~10–14% of total F₄ moves.

**Not yet a clear beat over Tiltak.** The attractor catches positions late
in the game but most early/mid-game play is MCTS fallback.

### K5 Non-Emptiness (A₄⊊A₅)

Proven in `K5_WITNESS_CORPUS.md` (2026-07-20):
- Nine certified K5 placement witnesses (seed 42)
- Straight-line fan exclusion UNSAT; bent-road certificates escape it
- Tooling: `bad_fan_search.py`, `k5_independent_verify.py`

### Two Controller Modes

| Mode | Backend | Theory | Use |
|------|---------|--------|-----|
| Kleis/Z3 | `kleis theory-mcp` | `tak4_full_semantics_bv_v4.kleis` | Exact queries, development |
| Semantic/Γ₉* | `bellman_compiled/semantic_mcp_c` | Compiled A₅ | Match play, real-time |

`main.rs` selects via `--controller=semantic` flag. MAX_K_LEVEL=5 for Z3 path.

---

## Tak 5×5

Complete theory stack (all files dated 2026-06-12):

| File | Content | Status |
|------|---------|--------|
| `tak5_rules.kleis` | 25-cell board, adjacency, roads, win conditions | Complete |
| `tak5_knowledge.kleis` | Feedback law v4, connectivity, bridges, capstone | Complete |
| `tak5_bellman.kleis` | Z3-verified theorems on concrete boards (~30 theorems) | Complete |
| `tak5_capstone_theorems.kleis` | Flatten win, wall asymmetry, bang-bang timing | Complete |
| `tak5_topology.kleis` | Center dominance, betweenness hierarchy, D4 orbits | Complete |

Match runner: `examples/games/tak_match/` (separate binary, `Position<5>`).

**Not on the Krylov/compilation frontier.** No K-shell compilation, no paper.
The 5×5 work is a finished "Strategy as Theorem" executable stack.

---

## Book: Projected Ontology

### Pangram / Voice Rewrite (2026-08-18)

**All prose flagged as 100% AI by Substack's Pangram 4 detector.**

After exhaustive testing (lexical, discourse, token-level, full pipeline),
the definitive finding is:

> No post-processing pipeline can fool Pangram. The discourse structure —
> how ideas are sequenced, how arguments build, how paragraphs are organized —
> must originate from the human author. The signal is a holistic "neural
> texture" analogous to a variational solution (brachistochrone): the global
> shape of the text through information space carries the optimization
> signature of the generating process.

Humanizer pipeline built in `~/git/cee/llm-prose/pipeline.py` (4 phases:
discourse restructuring → sentence transforms → GPT-2 de-optimization →
apertium lexical transfer). Improves feature scores (2/12 → 9/12) but
Pangram still detects 100% AI. Documented in `~/git/cee/llm-prose/FINDINGS.md`.

**The book prose must be rewritten by the author.**

### Chapter Status

| Ch | Title | Print draft | Voice audited |
|----|-------|------------|---------------|
| 1 | Train to Wyndham | Written | false |
| 2 | The Galactic Shadow | Written | false |
| 3 | The Superconducting Thread | Written | false |
| 4 | The Ghost in the Machine | Written | false |
| 5 | The Theory That Was Never Divergent | Written | false |
| 6 | The Turbulent Mirror | Written | false |
| 7 | The Arithmetic Shadow | Partial (placeholders) | false |
| 8 | The Scribe and the Sonata | Not written | false |
| 9 | The Learning Projection | Not written | false |
| 10 | The Verifier's Landscape | Not written | false |
| — | What Survives (conclusion) | Not written | false |

Quality gate: `theories/kleis_pot_book.kleis` — publication requires
`all_voice_audited = true`. Substack draft for Ch10 at `docs/substack/ch10_draft.md`.

---

## Papers

### Game / Strategy Papers (all have PDFs)

| Paper | Topic | Date |
|-------|-------|------|
| Strategy as Theorem (TTT worked example) | Bellman-invariant methodology | Jun 2026 |
| Discovering Compact Bellman Predecessors | Tak connectivity / rewrite algebra | Jul 2026 |
| Complete Strategy Discovery for Tak 4×4 | K1–K6, compilation | Aug 2026 |
| Bellman Pre-Image Iteration over QF_BV | TTT companion | Jul 2026 |

### Recent POT / Physics Papers (Aug 2026)

Conformal geometry, metric reconstruction, dimensional quotient,
adjacent Riesz sectors, galactic gravity — cluster of ~6 papers.

**NEW (2026-08-26):** Paper split — two separate Riesz papers:

| Paper | File | Identity |
|-------|------|----------|
| Riesz Sector Hierarchy (static gravity) | `riesz_sector_hierarchy_paper.kleis` | R₂→R₃→R₄→R₅ phenomenology, transition scales, coherence, lensing. FROZEN except cross-refs. |
| Analytic Geometry of Causal Riesz (new) | `riesz_analytic_geometry_paper.kleis` | B-S singularities, tube boundary values, Petrovsky cycles. Full chain. Architecture page done, prose next. |

The hierarchy paper has a forward reference: "The analytic structure
of the full causal Riesz family ... is developed separately (Atik 2026d)."
The conformal-gravity comparison was also sharpened.

The new paper reverses the ontological direction:
  complex characteristic geometry → causal Lorentzian R±(α) → static shadows
No conjectures.  All claims are literature theorems or verifiable combinations.

### Other Active

- Geometric Unity audit + epilogue
- Picard-Lefschetz K-Q
- α-stability coupling constants
- Skolem and specs essay
- Granite compiler essay

---

## Infrastructure

### ADR-038: Deep Simplification Walker — ACCEPTED

Fused `simplify_deep`: post-order walk, expand non-opaque, decompose
∨∧∀∃, egg only on arithmetic leaves. Implemented in theory MCP.

### ADR-039: BitVector Type System — PARTIALLY IMPLEMENTED

As inspected on 2026-12-11, `bvconst` width inference, width propagation and
parametric Z3 quantifier types are implemented in the working tree. Strict
mismatch rejection remains unfinished; complete LSP/diagnostic acceptance is not
established. The original proposal is retained in ADR-039.

### Egg Simplify

Now a default feature in `Cargo.toml`. Manual chapters 27–28 updated
to document `simplify` / `simplify_deep` MCP tools (9 → 11 tools).

---

## TTT Bellman-BV

Active companion validation: derive readable TTT strategy via
Bellman-Krylov on BitVec9, QF_BV, `simplify_deep`. Plan at
`docs/plans/ttt_bellman_plan.md`. Paper compiled (PDF Jul 25).

---

## IMMEDIATE NEXT STEPS

### Option D (ACTIVE): BV Bellman Saturation Experiment

**Plan:** `docs/plans/bv_bellman_saturation.md`

Theoretical work testing two hypotheses:
1. The Bellman feedback law for Tak 4x4 saturates (A_{N+1} = A_N for some N*)
2. Intelligence is finding the representation in which saturation becomes visible

Build a Python BV expression engine that formulates the COMPLETE Tak 4x4
Bellman iteration as pure bitvector arithmetic (no ITE, no quantifiers, no
gotos), iterates levels with algebraic simplification between each, and
measures whether formula size saturates.

**Non-negotiable:** No heuristics, no shortcuts, no undeclared assumptions.
Full game rules (stacks, spreads, walls, all winning conditions). Every
simplification rule is a provable BV algebraic identity.

**Files:** `examples/games/tak4_match/partial_eval/bv_expr.py`, `bv_tak4.py`, `bv_iterate.py`

**Background:** Previous C partial evaluator (`partial_eval.py`, `iterate.py`)
showed ~3x growth per Bellman level because opaque C functions prevented
algebraic simplification. The BV representation makes all operations explicit
as bitvector arithmetic, enabling branch elimination via BV contradictions.

### Option A: Complete A₆ compilation
- Monomorphize `bellman_a6.c` → `k_mono_a6.c`
- Wire into `semantic_mcp.c`
- Run 100-game match suite to completion
- Measure if A₆ improves Bellman coverage / win rate

### Option B: Improve Bellman coverage
- Current ~10–14% coverage means most play is MCTS fallback
- Investigate why Black-as-F₄ rarely enters attractor
- Earlier frontier detection (warmup ply tuning)

### Option C: Book voice rewrite
- Author rewrites chapters in own voice
- Agent assists with structure, math formatting, verification
- Each chapter must pass Pangram before `chN_voice_audited = true`

---

## Key Files

| File | Purpose |
|------|---------|
| `examples/games/tak4_full_semantics_bv_v4.kleis` | Canonical 4×4 BV theory (11,906 lines) |
| `examples/games/tak4_match/src/main.rs` | Match runner (1,283 lines, dual-mode) |
| `examples/games/tak4_match/bellman_compiled/` | Compiled controller (C, WASM, semantic MCP) |
| `examples/games/tak5_knowledge.kleis` | 5×5 feedback law |
| `examples/games/tak_match/src/main.rs` | 5×5 match runner |
| `theories/kleis_pot_book.kleis` | Book quality gate |
| `output/projected_ontology_print.typ` | Book print file |
| `~/git/cee/llm-prose/pipeline.py` | Humanizer pipeline |
| `docs/plans/bv_bellman_saturation.md` | BV Bellman saturation experiment plan |
| `examples/games/tak4_match/partial_eval/bv_*.py` | BV Bellman saturation engine (Python) |

## Frozen Tags

| Tag | Content | Validation |
|-----|---------|------------|
| `tak4-transition-kernel-v1` | LegalMove + After | Gate sequence verified |
| `tak4-k1-exact-v1` | K1_exact + state views | 8-gate + 5-audit end-to-end |

## What NOT to Do

- Do NOT modify the transition kernel (Layers 1-4) — FROZEN
- Do NOT load tak4_legacy_bv.kleis — it is retired
- Do NOT use Python generators — everything stays in Kleis
- Do NOT attempt MBQI-based encoding — use defines exclusively
- Do NOT build monolithic formulas — use layered views
- Do NOT add heuristics to the feedback law without a Z3-verified theorem
- Do NOT edit book prose without author voice rewrite — Pangram will catch it

---
name: kleis-patterns
description: >-
  Kleis Z3 theory-building patterns for avoiding solver blowup, structuring
  axioms, handling conflicting hypotheses, and organizing multi-file theory
  programs. Use when writing or debugging .kleis theory files, especially
  when Z3 returns Unknown, times out, or crashes with memory errors. Also
  covers MCP tool usage, type mapping, implication parsing, and
  theory-program architecture idioms discovered through the POT research
  program.
allowed-tools:
  - Grep
  - Read
  - Shell
  - CallMcpTool (project-0-kleis-kleis-theory)
---

# Kleis Patterns

Patterns for writing .kleis theories that verify cleanly with Z3.
Each pattern includes the problem, solution, and codebase reference.

## Learning Kleis

Before writing theory files, learn the language from the Kleis manual:

- **Local copy:** `~/git/cee/kleis/docs/manual/` (authoritative source)
- **Online:** https://kleis.io/docs/manual/book/

Key chapters for theory-building:
- [Bit-Vectors](https://kleis.io/docs/manual/book/chapters/16-bit-vectors) —
  `BitVec` types, Z3-native operations, and operations that are declared
  but **not yet translated** in the Z3 backend (e.g., `ite` on bitvectors
  is uninterpreted; `bvugt`/`bvuge` are planned but not yet native).
  Always check the manual's Z3 Status column before using an operation
  in a proof obligation.

For Z3 debugging procedures, CLI reference, and env vars, see
[references/z3-debugging.md](references/z3-debugging.md).

---

## Pattern 1: Example-Local Premises

**Problem:** Extra hypotheses as structure axioms cause Z3 fanout.

**Solution:** Put hypotheses inside `assert` as implication premises.

```kleis
// ❌ BAD — global axiom causes fanout
structure InjectiveProjection {
    axiom inj : ∀(x : ℤ, y : ℤ). project(x) = project(y) → x = y
}

// ✅ GOOD — hypothesis is a local premise
example "theorem" {
    assert(
        (∀(x : ℤ, y : ℤ). project(x) = project(y) → x = y)
        →
        ∀(U : Fib). observable_trivial(U) → U = fib_id)
}
```

---

## Pattern 2: Doctrine Parameterization

**Problem:** Conflicting axiom sets cannot coexist as structures.

**Solution:** Discriminant data type; axioms pinned to tag values.

```kleis
data Doctrine = Strict | Anticipatory
operation lawful : Doctrine × Act → Bool

structure StrictRules {
    axiom req : ∀(a : Act).
        lawful(Strict, a) → armed_attack(target(a), attacker(a))
}
```

---

## Pattern 3: Structure Loading Rules (Empirically Verified 2026-09-07)

**The rule is binary:**

| Structure type | Z3 loading behavior |
|----------------|---------------------|
| **Non-parameterized** | **Always auto-loads** — all axioms immediately available to Z3. No selectivity: every non-parameterized structure in the file loads, regardless of whether its operations or elements are referenced. |
| **Parameterized** (`structure S(T)`) | **Never auto-loads** — skipped with "load on demand" message. Currently there is no mechanism to trigger loading: not `element` references, not `implements S(ℤ)`, not operation usage. Axioms in parameterized structures are invisible to Z3 verification. |

**Consequences for axiom isolation:**

1. Moving operations to file scope does NOT prevent non-parameterized
   structure loading. The structure loads because it exists, not because
   its operations are referenced.

2. Splitting one non-parameterized structure into multiple smaller
   non-parameterized structures does NOT help — all of them auto-load.
   (Useful only if each is small enough to avoid E-matching cascades.)

3. To **prevent** axioms from loading, you must either:
   - Make the structure parameterized (axioms become invisible), OR
   - Put the axioms in a separate `.kleis` file that is not imported.

4. When axioms must be selectively available, use **local premises**
   (Pattern 26): state needed axioms as implication premises inside
   `assert(...)`. Combined with a parameterized structure (so nothing
   auto-loads), this gives each theorem exactly its dependency cone.

**The dependency-cone architecture:**

```kleis
// Operations at file scope — available everywhere
operation f : ℤ -> ℤ
operation g : ℤ -> ℤ

// Axioms in parameterized structure — NEVER auto-loads
structure Axioms(T) {
    axiom ax_f : ∀(x : ℤ). f(x) = x + 1
    axiom ax_g : ∀(x : ℤ). g(x) = x * 2
}

// Each example carries exactly its needed premises
example "theorem using only ax_f" {
    assert(
        (∀(x : ℤ). f(x) = x + 1)      // local premise
        → f(2) = 3)                      // goal
}

example "theorem using both" {
    assert(
        (∀(x : ℤ). f(x) = x + 1)      // premise 1
        → (∀(x : ℤ). g(x) = x * 2)    // premise 2
        → f(2) + g(3) = 9)              // goal
}
```

This yields a dependency ledger: each theorem's premises are its
complete axiom manifest. No solver pollution from unrelated axioms.

**Origin:** `theories/pot_virtual_work_stability.kleis` — APOT-3
(global symplectic non-degeneracy) was trivial (11 instances, 105ms)
with 4 local premises, but timed out (278K instances) when 13
structure axioms auto-loaded and cascaded via E-matching.

---

## Pattern 4: Never Use `iff` — Use Separate → Axioms

`iff(P, Q)` translates to Z3 `P == Q` (boolean equality), NOT
`(P → Q) ∧ (Q → P)`. Creates bidirectional rewriting loops → OOM.
Always use separate `_fwd` / `_bwd` → axioms.

```kleis
// ❌ iff → Z3 == → bidirectional loop → OOM
axiom def : ∀(U : Fib). iff(observable_trivial(U), ∀(x : ℤ). ...)

// ✅ Separate triggers — no matching loops
axiom def_fwd : ∀(U : Fib). observable_trivial(U) → ...
axiom def_bwd : ∀(U : Fib). (∀(x : ℤ). ...) → observable_trivial(U)
```

---

## Pattern 5: ℤ Encoding for Performance

`data State = St(ℤ)` creates ADT overhead. Use bare `ℤ` for
uninterpreted state/observable encodings. But see Pattern 22 for
when ADT wrappers are needed for sort separation.

---

## Pattern 6: Closed-World Guards

Z3 invents witnesses for existentials. Add universal negation:
`axiom no_ev : ∀(e : T). ¬evidence(Iran, US, e)` to prevent
phantom witnesses.

---

## Pattern 7: Bare-Variable Equality in implies()

**Problem:** `x = y` inside `implies(...)` where both sides are bare
variables is parsed as a record literal, not equality.

**Solution:** Use `→` infix in axioms, or `equals(a, b)` in implies().

```kleis
// ❌ Parsed as record literal
axiom inj : ∀(x : ℤ, y : ℤ). implies(project(x) = project(y), x = y)

// ✅ Use → infix
axiom inj : ∀(x : ℤ, y : ℤ). project(x) = project(y) → x = y
```

---

## Pattern 8: Skip Consistency Check for Group-Theoretic Axioms

`KLEIS_Z3_SKIP_CONSISTENCY=1 kleis test file.kleis` — use when
axioms are textbook definitions (groups, rings, modules) whose
consistency check causes 100K+ instantiations. Do NOT use when
axioms are novel or machine-generated.

---

## Pattern 9: SAT/UNSAT Interpretation for Existentials

`assert(∃(g). P(g))` returning UNSAT may be a genuine mathematical
result. Low instances + fast UNSAT = reliable. High instances +
Unknown = Z3 failed to build model, existential may still hold.

---

## Pattern 10: Associativity Blowup

`assoc` triggers 300K+ instances. Drop from loaded structures
(use element-driven loading), split into intermediate lemmas, or
use simpler axioms that don't require full associativity.

---

## Pattern 11: Implication Is Right-Associative

**CRITICAL (parser fix 2026-09-04):** `A → B → C` parses as
`A → (B → C)`, NOT `(A → B) → C`. Guard chains like
`P(x) → Q(x) → R(x)` are logically equivalent to `P ∧ Q → R`.
Before the fix, left-associativity corrupted axioms like subgroup
closure. Fix: `src/kleis_parser.rs` `parse_implication`.

---

## Pattern 12: Quantifier Instantiation Loops

Interacting quantified axioms create feedback loops. Example:
`H_compose` + `act_compose` → 518K+ instantiations (each new
`fib_compose` term triggers both axioms). Solutions: intermediate
lemmas, hand-proved / solver-incomplete, or — if the axiom is
**generative** — replace it with a derived terminal consequence
(Pattern 27). Note: local premises (Pattern 1/26) do NOT fix
generative axioms (see Pattern 27 for why).
Diagnostic: `KLEIS_Z3_DEBUG=1` shows `[quantifier_instances]` counts.

---

## Pattern 13: Three-Column Status Tracking

Track three columns per theorem: **Mathematical** (proved /
conditional / hand-verified / external), **Encoding** (faithful /
known caveat), **Solver** (pass / timeout / crash / skipped).
"2/8 Z3 pass" does NOT mean 6 theorems failed mathematically.

---

## Pattern 14: Use `Bool` Not `𝔹` for Z3 Boolean Sort

**Problem:** `𝔹` (Unicode U+1D539) is NOT in the Z3 type mapping.
Operations typed as `ℤ → 𝔹` are declared as `Int → Int` in Z3,
causing `implies requires Bool arguments` errors.

**Solution:** Always use `Bool` or `Boolean` in operation signatures.

```kleis
// ❌ 𝔹 maps to uninterpreted sort (Int) — implies() will fail
operation p : ℤ → 𝔹

// ✅ Bool maps to Z3 Bool sort
operation p : ℤ → Bool
```

Note: `ℤ`, `ℝ`, `ℚ`, `ℕ`, `ℂ` all have correct Z3 mappings.
Only `𝔹` is missing.

---

## Pattern 15: `element` Required for Z3-Visible Constants

**Problem:** Bare `zero : R` in a structure is a data field. Z3
cannot see it as a distinguished constant.

**Solution:** Use `element` keyword for Z3-visible constants.

```kleis
// ❌ Just a field — invisible to Z3 axiom reasoning
structure Monoid(M) {
    zero : M
}

// ✅ Z3-visible distinguished constant
structure Monoid(M) {
    element zero : M
    axiom identity : ∀(x : M). mul(zero, x) = x
}
```

---

## Pattern 16: assert Two-Path Routing

`assert` routes: top-level `Quantifier` → Z3 directly; everything
else → concrete eval first, Z3 fallback. A top-level
`implies(∀(...), ∀(...))` goes through the fallback path — works
but may hit Z3 capacity limits. Wrap in a quantifier when possible.

---

## Pattern 17: Axiomatize Definitions, Not Derived Properties

Axiomatize only the **definition** (intro/elim). Z3 derives
reflexivity, symmetry, transitivity automatically. Adding redundant
derived axioms creates extra E-matching triggers for no benefit.

---

## Pattern 18: `lift` Is Uninterpreted in Z3

Mixing ℤ and ℝ in axioms silently introduces `lift` as an
uninterpreted function. Z3 doesn't know `lift(3) = 3.0`. Be
explicit about types; don't mix without adding lift axioms.

---

## Pattern 19: Shared-Sort Audit Rule

When types share Int sort, Z3 gains cross-sort information. Test
each theorem with AND without key hypotheses. If Z3 proves without
a required hypothesis, the result is encoding-dependent. See
Pattern 21 for the companion-file approach and `theories/padm_audit.kleis`.

---

---

# Theory-Program Architecture (Patterns 20–26)

*These idioms were discovered through the POT research program
(129 theory files, ~59 paper sources). They address multi-file theory
organization, encoding fidelity, and the gap between what Z3 proves
and what mathematically holds.*

---

## Pattern 20: Hostile Witness / Adversarial Sieve

**Problem:** A candidate admissibility condition might have no
selecting power — it allows every subgroup to be realized.

**Solution:** Before claiming a condition selects, construct the
**adversarial witness** (regular action V=G, ρ=left-mult, Q=Q_H)
and verify Z3 confirms the witness satisfies the condition.

```kleis
// For each candidate condition P_i, the sieve asks:
//   Does the regular-action witness still work?
example "P-ADM-N: condition P_i has no selecting power" {
    assert(
        (∀(g : Fib, x : ℤ). fib_act(g, x) = x → g = fib_id)  // free
        →
        ∀(g : Fib). bundle_ot(g) → in_H(g))                    // G_Q = H
    // If Z3 verifies: P_i cannot prevent this witness → no selection.
}
```

**Origin:** `theories/pot_projection_gauge_realizability.kleis` (G-REAL),
`theories/pot_projection_admissibility.kleis` (P-ADM sieve).

---

## Pattern 21: Permanent Audit Companion File

**Problem:** Z3 can prove theorems stronger than intended due to
encoding artifacts (e.g., shared sorts). A passing test does not
guarantee the mathematics is right.

**Solution:** Create a **permanent companion file** that reproduces
the same axiom set but tests encoding robustness. Classify every
result as ROBUST or ENCODING-DEPENDENT.

```
pot_projection_admissibility.kleis  ←→  padm_audit.kleis
pot_projection_sector_compatibility.kleis  ←→  psec_audit.kleis
```

Each audit example tests whether a theorem survives **without** a
mathematically required hypothesis. If Z3 still proves it, the
result is encoding-dependent — document why.

**Origin:** `theories/padm_audit.kleis` after G-REAL-4 revealed
shared-sort overproof.

---

## Pattern 22: ADT Sort-Separation Firewall

**Problem:** Undeclared types (e.g., `Fib`, `Cov`) collapse to
Int in Z3, sharing a sort with ℤ. This lets Z3 use cross-sort
information that doesn't exist in the intended mathematics.

**Solution:** Wrap semantically distinct types in `data` ADTs
**specifically for sort separation**, even if you never pattern-match.

```kleis
// ❌ Cov, EndS, Lor all collapse to Int — cross-sort leakage
operation A_map : Cov → EndS
operation lor_apply : Lor → Cov → Cov

// ✅ ADT wrappers force Z3 to treat as distinct sorts
data Cov = Cov(ℤ)
data EndS = EndS(ℤ)
data Lor = Lor(ℤ)
```

**Trade-off:** ADT overhead (Pattern 5) vs sort-safety.
Use ADTs when the theory involves **multiple interacting sorts**.
Use bare ℤ when there's only one uninterpreted carrier.

**Origin:** `theories/pot_projection_sector_compatibility.kleis`
after shared-sort audit.

---

## Pattern 23: Decoupling Meta-Theorem via Uninterpreted Predicates

**Problem:** You want to prove that an **entire class** of conditions
has no effect — not just one specific condition.

**Solution:** Represent the generic condition as **uninterpreted
operations** with representative axioms, then verify the main
theorem is unchanged.

```kleis
// Generic base-only condition (uninterpreted)
operation base_condition : ℤ → Bool
operation base_relation : ℤ → ℤ → Bool

structure GenericBaseCondition {
    axiom gbc_reflexive : ∀(x : ℤ). base_condition(x) → base_relation(x, x)
    axiom gbc_closure : ∀(x : ℤ, y : ℤ). base_relation(x, y) → base_condition(x)
}

example "DECOUPLING: generic base condition doesn't affect fiber" {
    // Z3 proves the fiber stabilizer chain is UNCHANGED
    // because base axioms share no operation symbols with fiber axioms.
    assert(∀(g : Fib). in_H(g) → bundle_ot(g))
}
```

Z3 verifies a **structural independence property**: the generic
axioms are provably inert because they share no terms with the
proof chain. This turns an empirical observation into a theorem.

**Origin:** `theories/pot_projection_admissibility.kleis`
(Fiber-Decoupling No-Selection Lemma).

---

## Pattern 24: Hand-Skolemization of Existentials

**Problem:** An existential `∃h ∈ H. h·x = y` as a single axiom
is a complex quantified trigger. Z3 must synthesize the witness
internally, which can cause instantiation blowup.

**Solution:** Declare an explicit **Skolem function** and split the
existential into two simpler axioms (membership + action).

```kleis
// ❌ Single complex existential (Z3 must synthesize witness)
axiom orbit_bwd : ∀(x : ℤ, y : ℤ).
    orbit_equiv(x, y) → ∃(h : Fib). in_H(h) ∧ fib_act(h, x) = y

// ✅ Hand-Skolemized: two simpler triggers
operation orbit_witness : ℤ → ℤ → Fib

axiom orbit_bwd_mem : ∀(x : ℤ, y : ℤ).
    orbit_equiv(x, y) → in_H(orbit_witness(x, y))

axiom orbit_bwd_act : ∀(x : ℤ, y : ℤ).
    orbit_equiv(x, y) → fib_act(orbit_witness(x, y), x) = y
```

Two simple triggers instead of one compound trigger. Z3 gets the
witness as a function it can use directly.

**Origin:** `theories/pot_projection_gauge_realizability.kleis`
(OrbitEquivalence structure).

---

## Pattern 25: MATH / ENCODING / Z3 Documentation Discipline

**Problem:** A Z3 pass can mean the mathematics is right, or it can
mean the encoding is too strong. A Z3 failure can mean the theorem
is wrong, or it can mean the axioms overwhelm the solver.

**Solution:** Document every theorem at three levels:

```kleis
// MATH:     Intended mathematical statement (human-readable proof sketch)
// ENCODING: Kleis axiomatization notes (sort-sharing caveats, etc.)
// Z3:       Verification result and instance count

example "P-ADM-1d: fiberwise + orbit + free → bundle_ot iff in_H" {
    // MATH:     chain: bundle_ot → fiber_ot → obs_trivial_H → (free →) in_H
    // ENCODING: Freeness is example-local premise. Shared-sort caveat on
    //           reverse direction (AUDIT-2). Z3 proves without freeness
    //           but the mathematical theorem requires it (S₃/A₃).
    // Z3:       ✅ with freeness premise; ✅ without (encoding artifact).
    assert(
        (∀(g : Fib, x : ℤ). fib_act(g, x) = x → g = fib_id)
        →
        ∀(g : Fib). bundle_ot(g) → in_H(g))
}
```

This prevents confusing solver results with mathematical results.

**Origin:** `theories/pot_projection_admissibility.kleis` (entire file).

---

## Pattern 26: Dangerous Axiom as Implication Premise

**Problem:** A 3-variable axiom (e.g., `conj_compose`, `lor_compose_apply`)
causes E-matching blowup when loaded globally, but a specific proof
needs exactly that axiom.

**Solution:** State the dangerous axiom as the **premise** of the
implication inside the assertion. Z3 receives it scoped to this proof only.

```kleis
// ❌ conj_compose as global axiom → E-matching blowup
structure ConjugationAction {
    axiom conj_compose : ∀(U V : Fib, M : EndS).
        end_conj(fib_compose(U, V), M) = end_conj(U, end_conj(V, M))
}

// ✅ conj_compose as LOCAL premise — loaded only for this proof
example "P-SEC-2c: strict inverse closure" {
    assert(
        (∀(U : Fib, V : Fib, M : EndS).
            end_conj(fib_compose(U, V), M) = end_conj(U, end_conj(V, M)))
        →
        ∀(U : Fib). strict_compat(U) → strict_compat(fib_inv(U)))
}
```

This is Pattern 1 (example-local premises) applied specifically to
axioms that are **known to be dangerous** when loaded globally.
The axiom is mathematically necessary but operationally lethal as
a permanent E-matching trigger.

**Caveat:** Local premises fix axioms that are dangerous due to
**interaction count** (many axioms loaded simultaneously). They do
NOT fix **generative** axioms — see Pattern 27. When Z3 negates the
outer `∀` for unsatisfiability checking, local premises become
effectively global assertions in the negated context. A generative
axiom will cascade regardless of scoping.

**Origin:** `theories/pot_projection_sector_compatibility.kleis`
(P-SEC-2c, P-SEC-5c, P-SEC-5d).

---

## Pattern 27: Generative vs Terminal Axiom Replacement

**Problem:** A **generative** axiom creates new terms that match
other axioms, which create more terms, cascading to 26K+
instantiations. Making it a local premise (Pattern 26) does NOT
help — Z3 negates `∀(g). premise → goal` by assuming `premise`
as a global assertion, so the generative axiom fires just as hard.

**Key distinction:**

| Type | Behavior | Example |
|------|----------|---------|
| **Generative** | Each match creates new matchable terms | `act_compose`: `fib_act(compose(U,V), x) = fib_act(U, fib_act(V, x))` — every `fib_act` begets two more |
| **Terminal** | Consumes terms without creating new ones | `cancellation`: `fib_act(a,v) = fib_act(b,v) → a = b` — equates atoms, no new `fib_act` |

**Solution:** Replace the generative axiom with a **derived terminal
consequence** that is sufficient for the proof.

```kleis
// ❌ act_compose as global axiom: 26,710 instantiations, 7s timeout
structure GroupAction {
    axiom act_compose : ∀(U V : Fib, x : ℤ).
        fib_act(fib_compose(U, V), x) = fib_act(U, fib_act(V, x))
}

// ❌ act_compose as local premise: STILL 26,876 instantiations
//    (Z3 negation makes it effectively global)
assert(∀(g : Fib).
    (∀(U V : Fib, x : ℤ). fib_act(fib_compose(U,V),x) = fib_act(U,fib_act(V,x)))
    → (bundle_ot(g) → in_H(g)))

// ✅ Derived terminal lemma: 71 instantiations, 101ms
//    Left-cancellation is a THEOREM of act_compose + freeness + group laws.
//    Proved separately in pot_sm_cancellation_lemma.kleis.
assert(∀(g : Fib).
    (∀(a : Fib, b : Fib, v : ℤ). fib_act(a,v) = fib_act(b,v) → a = b)
    → (bundle_ot(g) → in_H(g)))
```

**Why it works:** The terminal lemma is logically **weaker** than
the generative axiom (it's a consequence, not an equivalent). But it
is **sufficient** for the proof, and it cannot create new `fib_act`
terms. The E-matching cascade is structurally impossible.

**The principle:** `solver shortcut ≠ extra hypothesis`. You are
shortening Z3's proof path, not strengthening the theorem. The
generative axiom remains mathematically true — it is just not the
form Z3 should receive.

**Diagnostic:** In `KLEIS_Z3_DEBUG=1` output, look for one axiom
label with 10K+ instances while others have <100. That axiom is
likely generative. Check whether its RHS contains the same function
symbol as its trigger pattern.

**Origin:** `theories/pot_projection_admissibility.kleis` (P-ADM-1d),
where `act_compose` (26,710 instances) was replaced by the
left-cancellation lemma (71 instances). The lemma was proved in
`theories/pot_sm_cancellation_lemma.kleis` (CANCEL-1..3) and
`theories/pot_sm_group_inverse_lemma.kleis` (CANCEL-4/4b).

---

## Pattern 28: Uppercase Names Are Data Constructors

**Problem:** A user-defined function named with an initial capital
letter (e.g., `C_var`, `B_linear`, `J3_computed`) is silently treated
as a **data constructor** by the evaluator. It is never called — its
arguments are evaluated but the "function" returns an unevaluated
constructor application. When this value ends up inside an Expression
ADT tree (Cons cells), `simplify_children` fails with
"Non-exhaustive match" because the constructor name doesn't match
`ENumber | EVariable | EOperation`.

**Root cause:** `src/evaluator/builtins.rs` line ~3505:
```rust
pub(crate) fn is_constructor_name(&self, name: &str) -> bool {
    name.chars().next().map(|c| c.is_uppercase()).unwrap_or(false)
}
```
Any name starting with an uppercase letter is treated as a data
constructor, even if `define` was used.

**Solution:** Always use **lowercase initial letters** for function
names. Reserve uppercase for actual data constructors (`ENumber`,
`Cons`, `Some`, `True`, etc.).

```kleis
// ❌ Treated as data constructor — never called
define C_var(mu, nu) = if mu = nu then num(0) else var(...)
define B_linear(mu, rho) = e_mul(...)
define J3_computed(lam, rho, mu) = sub_zero(...)

// ✅ Lowercase — evaluated as functions
define curv(mu, nu) = if mu = nu then num(0) else var(...)
define b_linear(mu, rho) = e_mul(...)
define j3(lam, rho, mu) = sub_zero(...)
```

**Symptom:** `out()` prints the function call literally (e.g.,
`C_var(0, 0)`) instead of its computed value. `simplify()` crashes
with "Non-exhaustive match" when the unevaluated call appears inside
an Expression tree.

**Origin:** `theories/riesz_fock_schwinger_jets.kleis` — all
functions named `C_var`, `DC_var`, `B_linear`, `B_quad`, `D2W_expr`,
`J1_computed`, etc. were silently treated as constructors.

---

## Anti-Patterns (Quick Reference)

| Don't | Why |
|-------|-----|
| `iff(P, Q)` in axioms | Z3 `==` → rewriting loops (Pattern 4) |
| Conditional hypotheses in structures | Loads globally (Pattern 1) |
| `data State = St(ℤ)` for uninterpreted sorts | ADT overhead (Pattern 5) |
| Retry same Z3 call blindly | Read QI profile first |
| `= true` for Bool predicates | Sort mismatch: Bool vs Int |
| `𝔹` in operation types | Not in Z3 mapping (Pattern 14) |
| Bare field instead of `element` | Invisible to Z3 (Pattern 15) |
| Redundant derived axioms | Extra triggers (Pattern 17) |
| Mixed ℤ/ℝ without lift axioms | Uninterpreted lift (Pattern 18) |
| Trust shared-sort results without audit | Encoding artifacts (Pattern 19) |
| `assert ∀(x). P(x)` without parens | Parse error — use `assert(∀(x). P(x))` |
| Large formulas to `evaluate` directly | OOM — use egg-simplified version |
| Treating Z3 pass as mathematical proof | Encoding artifacts (Pattern 21/25) |
| Undeclared types sharing Int sort | Cross-sort leakage (Pattern 22) |
| Single compound existential axiom | Instantiation blowup (Pattern 24) |
| 3-variable axiom as global structure | E-matching cascade (Pattern 26) |
| Local-premise fix for generative axiom | Still cascades under negation (Pattern 27) |
| Claiming selection without hostile test | May be vacuous (Pattern 20) |
| Uppercase function names (`C_var`, `B_mu`) | Treated as data constructors, never called (Pattern 28) |
| Assuming non-param structure loading is selective | ALL non-param structures auto-load (Pattern 3) |
| Expecting parameterized structure axioms in Z3 | Parameterized structures never auto-load (Pattern 3) |
| Splitting non-param structures to reduce axiom load | All pieces still auto-load — use local premises (Pattern 3) |

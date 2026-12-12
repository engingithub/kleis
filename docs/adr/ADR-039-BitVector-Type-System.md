# ADR-039: BitVector Type System — Width-Aware Inference and Promotions

## Implementation status — 2026-12-11

`bvconst` width inference, propagation through bit-vector operations, and
parametric `BitVec(n)` / `BV(n)` Z3 quantifier annotations are present.
`unify_bv_widths` still logs concrete mismatches and returns the first width;
strict rejection and integration with the main constraint solver remain open.
Backend coercion does not replace type checking. The original problem statement
and proposed phases below are retained as design history, not current absence
claims. No complete LSP or regression acceptance is claimed by this review.

**Date:** July 24, 2026
**Status:** Partially implemented in the working tree (reviewed 2026-12-11)
**Related:** ADR-014 (Hindley-Milner Type System), ADR-016 (Operations in Structures), ADR-028 (Dimension Expressions)

---

## Context

Kleis uses Z3's native BitVec theory for fixed-width bitvector reasoning. The
mathematical formalization lives in `stdlib/bitvector.kleis`, which defines
algebraic structures over `BitVec(n)`, including:

| Structure | Algebraic Identity |
|-----------|-------------------|
| `BitVectorConstruction` | Extensionality, bit extraction, zero/ones vectors |
| `BitVectorVectorSpace` | 𝔽₂ⁿ with XOR addition, scalar mult via AND |
| `BitVectorBooleanAlgebra` | AND/OR/NOT with De Morgan, absorption, distributive laws |
| `BitVectorArithmetic` | Modular add/sub/mul (mod 2ⁿ), two's complement negation |
| `BitVectorOrder` | Unsigned (bvult) and signed (bvslt) total orderings |
| `BitVectorShift` | Logical/arithmetic shift with identity at zero |
| `BitVectorExtract` | Bit extraction, zero-extension, sign-extension |

All axioms are quantified over width: `∀(n : ℕ)(x y : BitVec(n))`. This is
correct mathematically but creates a tension with the type system, because
`BitVec(n)` is a **dependent type** — the type is parameterized by a value,
not another type.

### Original problem (proposal baseline)

The implementation at proposal time had a three-layer disconnect:

```
┌──────────────────────────────────────────────────────────────────────┐
│ Layer 1: SignatureInterpreter (CORRECT)                               │
│   BitVec(5) → Type::Data { constructor: "BitVec", args: [NatValue(5)] } │
└──────────────────────────────────────────────────────────────────────┘
                            ↕ gap
┌──────────────────────────────────────────────────────────────────────┐
│ Layer 2: HM Inference (WIDTH ERASED)                                 │
│   bvand(x, y) → Type::Data { constructor: "BitVec", args: [] }      │
│   bvconst(v, w) → no rule at all                                     │
└──────────────────────────────────────────────────────────────────────┘
                            ↕ gap
┌──────────────────────────────────────────────────────────────────────┐
│ Layer 3: Z3 Backend (RECOVERS WIDTH)                                 │
│   Named aliases: "BitVec5" → Sort::bitvector(5)                      │
│   Width mismatch: silently zero-extends                              │
└──────────────────────────────────────────────────────────────────────┘
```

**Specific issues:**

1. `bvand(bv5_value, bv3_value)` type-checks without error — no width
   unification occurs in HM.

2. `bvconst(value, width)` has no type inference rule. The type system
   produces no result for it.

3. In quantifiers, `∀(x : BitVec(5))` stores the type as the string
   `"BitVec(5)"` which the Z3 backend does not recognize — it falls
   through to `Int`. Users must write `∀(x : BitVec5)` (named alias).

4. Width mismatches are silently fixed at Z3 time via zero-extension
   in `coerce_bv_pair`, never surfaced as type errors.

5. The comment in `type_inference.rs` line 1570 explicitly acknowledges:
   "Width would be a type parameter in full dependent type system."

---

## Decision

### Hybrid Width Inference (Option C)

Propagate width as `NatValue(n)` through BV operation return types using
the same mechanism already used for `Matrix(m, n, T)` dimensions (ADR-028).
This is not full dependent typing — it is **indexed types with concrete
dimension unification**, which Kleis already supports.

### Type Rules

**Constructor:**
```
bvconst(v, n)  where n is a literal  →  BitVec(n)
bvzero(n)                             →  BitVec(n)
bvones(n)                             →  BitVec(n)
bvone(n)                              →  BitVec(n)
```

**Binary operations (width-preserving):**
```
bvand  : BitVec(n) × BitVec(n) → BitVec(n)
bvor   : BitVec(n) × BitVec(n) → BitVec(n)
bvxor  : BitVec(n) × BitVec(n) → BitVec(n)
bvadd  : BitVec(n) × BitVec(n) → BitVec(n)
bvsub  : BitVec(n) × BitVec(n) → BitVec(n)
bvmul  : BitVec(n) × BitVec(n) → BitVec(n)
bvudiv : BitVec(n) × BitVec(n) → BitVec(n)
bvsdiv : BitVec(n) × BitVec(n) → BitVec(n)
bvurem : BitVec(n) × BitVec(n) → BitVec(n)
bvshl  : BitVec(n) × BitVec(n) → BitVec(n)
bvlshr : BitVec(n) × BitVec(n) → BitVec(n)
bvashr : BitVec(n) × BitVec(n) → BitVec(n)
```

Both arguments must unify to the same width `n`. Result has width `n`.

**Unary operations:**
```
bvnot : BitVec(n) → BitVec(n)
bvneg : BitVec(n) → BitVec(n)
```

**Comparisons (return Bool):**
```
bvult, bvule, bvugt, bvuge : BitVec(n) × BitVec(n) → Bool
bvslt, bvsle, bvsgt, bvsge : BitVec(n) × BitVec(n) → Bool
```

Both arguments must unify to the same width.

**Width-changing operations:**
```
bvconcat   : BitVec(m) × BitVec(n) → BitVec(m + n)
extract    : ℕ × ℕ × BitVec(n) → BitVec(high - low + 1)
zero_ext   : ℕ × BitVec(n) → BitVec(n + k)
sign_ext   : ℕ × BitVec(n) → BitVec(n + k)
```

These require `NatExpr` dimension arithmetic (already supported by ADR-028).

**Accessors:**
```
bit   : BitVec(n) × ℕ → ℕ
width : BitVec(n) → ℕ
```

### Unification Behavior

When both operands have known widths:
- Same width → proceed, result has that width
- Different widths → **type error** (not silent zero-extension)

When one or both widths are unknown (e.g., from uninterpreted function return):
- Introduce fresh `NatExpr(Var("?w"))` and unify later when more info arrives
- If never constrained, default to width 8 at Z3 translation (backwards compat)

### Promotions

**No implicit promotions involving BitVec.** Rationale:

| Candidate | Why rejected |
|-----------|-------------|
| `ℕ → BitVec(n)` | Truncation hazard: `nat_to_bv(256, 8)` wraps to 0. Silent coercion would hide bugs. |
| `ℤ → BitVec(n)` | Signed/unsigned ambiguity. `nat_to_bv(-1, 8)` could mean 255 (unsigned) or require sign-extension. |
| `BitVec(n) → BitVec(m)` (m > n) | Zero-extend vs sign-extend is domain-specific. Silent choice violates mathematical intent. |
| `BitVec(n) → ℕ` | Unsigned vs signed interpretation. `bv_to_nat(0xFF : BitVec8)` = 255 or -1? |

Explicit conversion functions (not `Promotes`):
```kleis
define nat_to_bv(value : ℕ, width : ℕ) : BitVec(width) = bvconst(value, width)
define bv_to_nat(x : BitVec(n)) : ℕ = ...  // unsigned interpretation
define bv_to_int(x : BitVec(n)) : ℤ = ...  // signed interpretation
```

These are explicit, named, and unambiguous.

---

## Implementation Plan

### Phase 1: `bvconst` Type Rule

Add `bvconst(v, n)` to `infer_operation` in `src/type_inference.rs`:
- Extract `n` from second argument (must be a literal `Const`)
- Return `Type::Data { constructor: "BitVec", args: [NatValue(n)] }`

### Phase 2: Width Propagation

Modify binary/unary BV op rules to:
1. Infer types of both arguments
2. Extract width from each (if `Data { constructor: "BitVec", args: [NatValue(w)] }`)
3. Unify widths (error if mismatch)
4. Return `BitVec` with the unified width in args

### Phase 3: Quantifier Type Parsing

Fix the Z3 backend's quantifier variable creation to handle `"BitVec(5)"` as
a parametric string:
- Parse the `(n)` suffix → extract width
- Create `Sort::bitvector(n)` instead of falling through to `Int`

This eliminates the `BitVec5` vs `BitVec(5)` gotcha.

### Phase 4: LSP Diagnostics

- Width mismatch errors surface as LSP diagnostics with suggested fixes
- Hover shows inferred width: `x : BitVec(5)`
- Completion suggests width-matching operations

---

## Consequences

### Positive

- Width errors caught at type-check time with clear messages
- IDE shows inferred BV widths on hover
- `BitVec(n)` works in quantifiers (no named alias required)
- Aligns with `stdlib/bitvector.kleis` which already uses `BitVec(n)` throughout
- `NatValue`/`NatExpr` infrastructure already exists (ADR-028)

### Negative

- More complex inference for BV ops (currently a simple early-return)
- Width-changing ops (concat, extract) need dimension arithmetic
- Existing code using untyped BV expressions may surface new errors

### Neutral

- Named aliases (`BitVec5`, `BV8`) continue to work as sugar
- No change to evaluator (BV ops stay symbolic until Z3)

### Deprecation: Remove `coerce_bv_pair`

Once width-aware inference is in place, `coerce_bv_pair` in
`src/solvers/z3/backend.rs` (lines 296–311) must be **removed**, not kept as
a fallback. Its silent zero-extension violates Projection Purity (Tenet 8):
the Z3 backend should not make semantic choices (zero-extend vs sign-extend)
that the user did not explicitly request. With width mismatches caught at type
inference time, `coerce_bv_pair` becomes dead code — and dangerous dead code
at that, because if it ever fires it means a type error slipped through.

**Migration path:**
1. Phase 2 (width propagation) makes width mismatches into type errors
2. Replace `coerce_bv_pair` with `panic!("BV width mismatch reached Z3 — type inference bug")`
3. After confidence period (all tests pass), remove entirely

---

## Existing Codebase References

| File | Role |
|------|------|
| `stdlib/bitvector.kleis` | Axiom structures: 5 algebraic structures with 40+ axioms over `BitVec(n)` |
| `examples/bitvectors/bv_types.kleis` | Operation signatures (fixed-width `BitVec8`) |
| `src/type_inference.rs` (1548–1609) | Current width-erased BV op rules |
| `src/signature_interpreter.rs` (718–731) | Correct `BitVec(n) → NatValue(n)` path |
| `src/solvers/z3/type_mapping.rs` (202–212) | Width extraction for Z3 sort creation |
| `src/solvers/z3/backend.rs` (4344–4354) | `bvconst` Z3 translation |
| `src/solvers/z3/backend.rs` (296–311) | `coerce_bv_pair` silent zero-extension |
| `src/solvers/z3/capabilities.toml` (258–280) | BV operation registry |

---

## The Matrix Precedent — Implementation Blueprint

The entire infrastructure needed for width-aware BitVec inference already exists
and is exercised daily by Matrix types. The implementation is not speculative —
it is a direct port of an existing, tested pattern.

### How Matrix does it

**stdlib declaration:**
```kleis
structure Matrix(m: Nat, n: Nat, T) {
    operation transpose : Matrix(m, n, T) → Matrix(n, m, T)
}
structure MatrixMultipliable(m: Nat, n: Nat, p: Nat, T) {
    operation multiply : Matrix(m, n, T) → Matrix(n, p, T) → Matrix(m, p, T)
}
```

**Type representation (Rust):**
Matrix dimensions are stored as `NatValue` in the `args` vector:
```rust
Type::Data {
    type_name: "Type".to_string(),
    constructor: "Matrix".to_string(),
    args: vec![Type::NatValue(2), Type::NatValue(3), elem_type], // Matrix(2, 3, ℝ)
}
```

**Unification (src/type_inference.rs line 1983):**
```rust
(Type::NatValue(n1), Type::NatValue(n2)) if n1 == n2 => Ok(Substitution::empty()),
(Type::NatValue(n1), Type::NatValue(n2)) => Err(format!(
    "Cannot unify different dimensions: {} vs {}", n1, n2
)),
```

This means `Matrix(2,3)` and `Matrix(3,2)` fail to unify — exactly the
dimension safety we want for BitVec.

**Symbolic dimensions (src/type_inference.rs line 1990):**
```rust
(Type::NatExpr(e1), Type::NatExpr(e2)) => {
    use crate::dimension_solver::{DimUnifyResult, unify_dims};
    match unify_dims(e1, e2) { ... }
}
```

This handles `Matrix(2*n, 2*n)` where dimensions are arithmetic expressions —
directly applicable to width-changing BV ops like `bvconcat : BitVec(m) ×
BitVec(n) → BitVec(m+n)`.

### What BitVec currently does (the bug)

```rust
// src/type_inference.rs line 1567-1571
return Ok(Type::Data {
    type_name: "Type".to_string(),
    constructor: "BitVec".to_string(),
    args: vec![], // ← WIDTH ERASED. Should be: vec![Type::NatValue(width)]
});
```

### The fix (Phase 2 blueprint)

Replace `args: vec![]` with width extraction from the first argument's type:

```rust
// After inferring arg types:
let width = match &arg1_type {
    Type::Data { constructor, args, .. } if constructor == "BitVec" => {
        args.first().cloned().unwrap_or(Type::Nat)
    }
    _ => Type::Nat, // unknown width, fresh variable
};
return Ok(Type::Data {
    type_name: "Type".to_string(),
    constructor: "BitVec".to_string(),
    args: vec![width],
});
```

Both arguments' widths are unified before returning. If they have different
concrete widths → type error. If one is unknown → it gets bound via
substitution. This is identical to how `MatrixAddable(m, n, T)` requires both
operands to have matching dimensions.

### Structural parallel

| Feature | Matrix | BitVec (target) |
|---------|--------|-----------------|
| Parameterization | `Matrix(m: Nat, n: Nat, T)` | `BitVec(n: Nat)` |
| Dimension in type | `args: [NatValue(2), NatValue(3), T]` | `args: [NatValue(5)]` |
| Unification | `NatValue` equality check | Same mechanism |
| Symbolic dims | `NatExpr(Mul(2, n))` via dimension_solver | `NatExpr(Add(m, n))` for concat |
| Mismatch | "Cannot unify dimensions: 2 vs 3" | "Cannot unify widths: 5 vs 3" |
| Test | `test_unify_different_matrix_dimensions` | Add `test_unify_different_bv_widths` |

The task is: copy the Matrix pattern, apply it to BitVec. No new infrastructure
needed — only wiring.

### Tensor — the same pattern at higher rank

Tensors confirm this is a general pattern, not a Matrix-specific hack:

```kleis
structure Tensor(upper: Nat, lower: Nat, dim: Nat, T) {
    operation contract : Tensor(upper, lower, dim, T) → T
}
```

`Tensor(1, 3, 4, ℝ)` (Riemann tensor) carries three `NatValue` parameters.
Unification ensures you can't contract a `Tensor(1,3,4,ℝ)` into a context
expecting `Tensor(0,2,4,ℝ)` — the ranks must match. Same story as Matrix
dimensions, same story as BitVec widths.

All three parametric types — `Matrix(m,n,T)`, `Tensor(upper,lower,dim,T)`,
`BitVec(n)` — are indexed by natural numbers that participate in unification.
The first two already work. BitVec is the only one left behind.

---

## Follow-Up: Manual Update

After implementation, update **Chapter 02 (Types)** of the Kleis manual
(`docs/manual/src/chapters/02-types.md`) with a dedicated "Bit-Vector Types"
section covering:

1. `BitVec(n)` syntax and named aliases (`BitVec5`, `BV8`, `Byte`)
2. Constructor functions: `bvconst(value, width)`, `bvzero(n)`, `bvones(n)`, `bvone(n)`
3. Operations taxonomy: logical (AND/OR/XOR/NOT), arithmetic (add/sub/mul/neg),
   comparison (unsigned/signed), shift (logical/arithmetic), extraction/concatenation
4. Width inference rules and error messages
5. No-promotions rationale (explicit conversion only)
6. Relationship to `stdlib/bitvector.kleis` axiom structures
7. Z3 interaction: how width flows from type annotation to Z3 sort

The current manual has only a single row in the "Parameterized Primitive Types"
table mentioning `BitVec(n)`.

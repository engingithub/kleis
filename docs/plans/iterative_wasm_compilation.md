# Iterative Wasm Compilation of Bellman Feedback Laws

> **Working-tree status — 2026-12-11:** Pipeline policy and regeneration tooling are present. This documentation review did not run the compiler pipeline or establish its end-to-end acceptance.
> See [current implementation and validation status](../development/CURRENT_STATUS.md).

**Author: Engin Atik**

## The Problem

The recursive Bellman evaluator `canonical_kn` in `semantic_mcp.rs`
computes A_n membership by brute-force ∃∀ enumeration: for every legal
action, for every opponent response, recurse. This is O(E^{2N}) per
board position. The compiled binary preserves this recursion — LLVM
optimizes code quality but does not eliminate algorithmic recursion.

We need quantifier-free BV16 predicates:

```rust
fn a_n(v: u16, wp: u16, wopp: u16, e: u16, ...) -> bool {
    // Pure mask arithmetic. No recursion. No enumeration.
}
```

## The Bellman Iteration Structure

The attractor is built by interleaving K (new shell) and A (cumulative):

```
K₁ = terminal wins (base case: road or flat-count victory)
A₁ = K₁

K₂ = CPre(A₁) \ A₁      ← new positions that can FORCE reaching A₁
A₂ = A₁ ∪ K₂

K₃ = CPre(A₂) \ A₂      ← new positions that can FORCE reaching A₂
A₃ = A₂ ∪ K₃

...

K_{n+1} = CPre(A_n) \ A_n
A_{n+1} = A_n ∪ K_{n+1}

STOP when K_{n+1} = ∅  (Bellman saturation)
```

You cannot build A's alone — K_n tells you WHAT to add, A_n tells you
the cumulative attractor for the next K. They are interleaved.

In Rust, each level adds both functions:

```rust
fn k1(...) -> bool { /* terminal win check */ }
fn a1(...) -> bool { k1(...) }

fn k2(...) -> bool { /* CPre(a1) && !a1 — the ∃∀ operator */ }
fn a2(...) -> bool { a1(...) || k2(...) }

fn k3(...) -> bool { /* CPre(a2) && !a2 */ }
fn a3(...) -> bool { a2(...) || k3(...) }
```

## The Insight

LLVM cannot inline a recursive function to arbitrary depth in a single
pass. But it CAN inline a small function into its caller. The iterative
Wasm loop exploits this: each round-trip feeds LLVM's inlined output
back as source code, so the next pass can inline one more level.

**Crucially, you do NOT pre-compute all levels and then optimize.**
You build ONE Bellman level (both K_n and A_n), optimize it to
saturation via the Wasm loop, then build the NEXT level on top of the
now-flat previous level.

```
Step 1: Write k1(), a1()
        → Wasm loop until a1 is flat
        → Typically immediate (a1 = terminal, already flat)

Step 2: Write k2() calling flat-a1, a2() = a1() || k2()
        → Wasm loop until a2 is flat
        → LLVM inlines flat-a1 into k2, then k2 into a2

Step 3: Write k3() calling flat-a2, a3() = a2() || k3()
        → Wasm loop until a3 is flat
        → LLVM inlines flat-a2 into k3, then k3 into a3

... repeat until K_{n+1} = ∅ ...
```

At each step, the previous level is already flat mask arithmetic. The
new K_n just calls flat code, so LLVM can inline it. The Wasm
round-trip is the mechanism that makes inlined output available as
source.

## The Loop (runs once per Bellman level)

```
 lib.rs (no_std, no alloc, fixed-size arrays)
         ↓
    ┌─── ITERATION LOOP (fully automated, no manual intervention) ───┐
    │                                                                │
    │  Rust ──→ rustc/LLVM -O3 ──→ .wasm                            │
    │                                    ↓                           │
    │                              wasm2c ──→ iter_n.c               │
    │                                    ↓                           │
    │                              c2rust ──→ iter_n.rs              │
    │                                    ↓                           │
    │                         strip_wabt.py ──→ clean iter_n.rs      │
    │                                    ↓                           │
    │             diff iter_n.rs iter_{n-1}.rs                       │
    │               │                      │                         │
    │           DIFFERENT              IDENTICAL                     │
    │               │                      │                         │
    │         iter_n.rs becomes       SATURATED ──→ done             │
    │         new lib.rs, repeat                                     │
    │                                                                │
    └────────────────────────────────────────────────────────────────┘
         ↓
    Now lib.rs contains flat k_n() and a_n()
         ↓
    Add k_{n+1}() and a_{n+1}() calling flat a_n()
         ↓
    Re-enter the loop for the next Bellman level
         ↓
    Repeat until K_{n+1} = ∅ (Bellman saturation)
         ↓
    Integrate saturated Rust into semantic_mcp.rs
         ↓
    Play Tiltak (both colors), verify no regression
```

## Saturation Detection

**Two kinds of saturation:**

1. **Wasm loop saturation** (inner loop): `diff iter_n.rs iter_{n-1}.rs`
   produces no meaningful difference. LLVM has done everything it can
   at this Bellman depth. The current level's K_n and A_n are flat.

2. **Bellman saturation** (outer loop): K_{n+1} = ∅. No new positions
   can be added to the attractor. The compiled feedback law is complete.

For the inner loop, compare the *function call graph* between
iterations, not the line count. The wasm2c→c2rust path adds scaffolding
that inflates line count. The right question: does the output still
contain inter-level function calls?

## Scaffolding Overhead

The wasm2c → c2rust path introduces a `wasm_rt_memory_t` abstraction:
struct field access becomes pointer arithmetic into linear memory. This
adds verbosity (more lines of Rust) but does not change the computation.

`strip_wabt.py` removes the wabt runtime scaffolding (extern imports,
memory allocation, assertion macros) and replaces memory access
primitives with direct `core::ptr::read_unaligned` / `write_unaligned`.

The remaining overhead (pointer arithmetic vs struct access) is cosmetic.
LLVM re-optimizes it on the next pass. What matters is whether the
*call graph* simplified, not whether the *line count* grew.

## Validation

**NON-NEGOTIABLE** at every level that changes the feedback law:

- Play Tiltak as WHITE (≥10 games): must win ALL
- Play Tiltak as BLACK (≥10 games): win rate must not drop

A White loss means the compilation introduced a bug. Stop and fix
before proceeding.

## What We Have (2026-08-02)

- `semantic_mcp.rs`: recursive `canonical_kn` (correct, all Tak rules)
- `bellman_compiled/lib.rs`: depth-specialized a1–a5 (input for loop)
- `bellman_compiled/strip_wabt.py`: scaffolding removal (compiles clean)
- `bellman_compiled/iter1_rs/src/iter1.rs`: first c2rust output (20K lines)
- Iteration 0 → Wasm: 21KB, 11 functions, 3284 decompiled lines
- Iteration 1 → Wasm: 29KB, 11 functions, 4003 decompiled lines
- Tools: wabt, c2rust, llvm/lld all installed

## What Needs to Happen Next

1. Restart the process correctly: build lib.rs with ONLY k1() and a1().
   Run the Wasm loop until saturated. This should be trivial (a1 is
   already flat).

2. Add k2() and a2() calling the now-flat a1(). Run the Wasm loop.
   Check whether LLVM inlines flat-a1 into k2.

3. Continue level by level. At each level, only ONE new ∃∀ layer is
   being added on top of already-flat code.

4. After each level: integrate into `semantic_mcp.rs`, validate with
   Tiltak.

5. Stop when K_{n+1} comes back empty (Bellman saturation).

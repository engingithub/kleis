# ADR-038: Deep Simplification Walker

> **Working-tree status — 2026-12-11:** Implemented in the working tree. The algorithm below describes the design; current code also performs caching, CSE and quantifier post-processing. No benchmark or soundness acceptance was rerun.
> See [current implementation and validation status](../development/CURRENT_STATUS.md).

**Status**: Accepted  
**Date**: 2026-07-24  
**Author**: Engin Atik

## Context

The Kleis Theory MCP uses equality saturation (egg) to simplify Bellman
K-shell formulas for Tak4. Prior approaches failed:

1. **Expand everything, then simplify**: OOM at 600K+ nodes. Egg cannot handle
   formulas of this size in a single e-graph.
2. **Keep most functions opaque, simplify shell only**: Produces compact output
   (898 nodes) but egg cannot do any arithmetic simplification because the
   opaque calls hide all the constants.
3. **Layered simplification (expand one layer, simplify, expand next)**:
   Expanding `a1_exact_view_bv` (which contains nested quantifiers) blows up
   from 585K to 601K nodes — egg grows the e-graph without finding reductions.

The fundamental problem: egg works best on small, pure-arithmetic chunks.
Logical connectives (∨, ∧) and quantifiers (∀, ∃) don't benefit from equality
saturation. The solution is to decompose the formula along logical boundaries
and feed only arithmetic leaves to egg.

## Decision

Implement a **fused expand-decompose-simplify walker** (`simplify_deep`) that
interleaves expansion and simplification in a single post-order depth-first
traversal.

### Algorithm

```
simplify_deep(expr, evaluator, opaque):
    match expr:
        // STRUCTURAL: decompose, recurse sequentially (post-order)
        logical_or(A, B):
            a' = simplify_deep(A, evaluator, opaque)
            b' = simplify_deep(B, evaluator, opaque)
            return logical_or(a', b')

        logical_and(A, B):  same
        logical_not(A):     simplify_deep(A), rewrap
        implies(A, B):      simplify_deep each, rewrap

        Quantifier(vars, body):
            body' = simplify_deep(body, evaluator, opaque)
            return Quantifier(vars, body')

        Conditional(cond, then, else):
            simplify_deep each part, rewrap

        // EXPANDABLE: function call not in opaque → expand one level, recurse
        Operation(name, args) where name ∉ opaque AND evaluator.has(name):
            expanded = evaluator.expand(name, args)
            return simplify_deep(expanded, evaluator, opaque)

        // LEAF: pure arithmetic → hand to egg
        _ =>
            return egg::simplify(expr)
```

### Three Function Categories (Auto-Classified)

The walker does NOT need an explicit category list. It auto-classifies by
inspecting the expansion result:

| Category | Condition | Action |
|----------|-----------|--------|
| Opaque | `name ∈ opaque` (user-provided) | Leave as opaque symbol |
| Structural | Expansion starts with ∨/∧/¬/⟹/∃/∀ | Decompose, recurse |
| Arithmetic | Expansion is pure arithmetic/comparison | Send to egg |

The only configuration is `opaque` — a domain-agnostic set of functions that
should never be expanded. For Tak4 board semantics:
```
opaque = {depth_bv, stack_bv, surface_bv, reserve_bv, ply_count_bv, to_move_bv}
```

For other domains these could be physical constants, environment bindings, or
any symbols the user wants to remain abstract.

### Traversal Order

Post-order, depth-first, one branch at a time:

1. Go deep into the leftmost branch until hitting a leaf
2. Simplify that leaf with egg → replace in tree
3. Come back up — parent now sees simplified child
4. Only after completing a branch fully, move to sibling
5. Parents benefit from seeing already-simplified children

### Memory Behavior

At any point, only ONE branch path is "open" (expanded, not yet simplified).
All other branches are either still-unexpanded (compact calls) or
already-simplified (compact results).

The open traversal path is only part of memory use. Retained results, expansion,
cache entries and e-graphs also contribute. There is no established whole-call
memory bound; the original depth-times-chunk estimate is not a guarantee.

## Consequences

- Decomposition reduces the size of individual saturation inputs, but chunks
  and output can still grow; out-of-memory behavior is not ruled out.
- E-graph node/time limits are per run, not global traversal limits.
- Current code transforms quantifiers as well as their bodies; scope and Skolem
  dependency soundness need review before asserting logical equivalence.
- Board-state UFs remain symbolic (instantiated later for specific positions)
- `opaque` is the deep-tool parameter; the basic handler still accepts
  `keep_opaque`, which is currently absent from its advertised schema.
- Round-trip behavior has regression coverage; this review did not rerun it.

## Implementation Location

- `src/theory_mcp/engine.rs` — `simplify_deep()` method (needs evaluator access)
- `src/theory_mcp/egg_simplify.rs` — simplification pipeline called per chunk, including witness handling and CSE
- `src/theory_mcp/server.rs` — MCP tool exposure
- `src/theory_mcp/protocol.rs` — schema

## Related

- ADR-031: Theory MCP Interactive Theory Building
- ADR-022: Z3 Integration for Axiom Verification

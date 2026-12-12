# Bellman-Krylov Strategy Synthesis for Tic-Tac-Toe

> **Working-tree status — 2026-12-11:** The simplifier and bit-vector infrastructure now exist. The performance expectations and acceptance criteria below remain a plan, not a newly validated saturation or strategy-completeness result.
> See [current implementation and validation status](../development/CURRENT_STATUS.md).

## Goal

Derive human-readable Tic-Tac-Toe strategy from pure game rules using the
Bellman-Krylov methodology. Prove each tactic is correct via Z3. Express the
result as a priority-ordered decision list that reads like a strategy book.

## Board Encoding

```
Cell layout (3×3):        BitVec(9) bit positions:
  0 | 1 | 2                bit 0 = cell 0 (top-left)
  3 | 4 | 5                bit 4 = cell 4 (center)
  6 | 7 | 8                bit 8 = cell 8 (bottom-right)

State: (bx : BitVec9, bo : BitVec9)
  bx = X's occupied cells (9-bit mask)
  bo = O's occupied cells (9-bit mask)
  Invariant: bvand(bx, bo) = 0 (no overlap)
```

## Win Masks (the 8 winning lines)

```
Row 0:     0b000_000_111 = 7
Row 1:     0b000_111_000 = 56
Row 2:     0b111_000_000 = 448
Col 0:     0b001_001_001 = 73
Col 1:     0b010_010_010 = 146
Col 2:     0b100_100_100 = 292
Diag ↘:    0b100_010_001 = 273
Diag ↗:    0b001_010_100 = 84
```

## Phase 1: BV Semantics (`ttt_semantics_bv.kleis`)

Rewrite the game rules using native BitVec operations:
- `has_won(board) = bvand(board, mask) = mask` for any of the 8 masks
- `is_empty(cell, bx, bo) = bvand(bvor(bx, bo), cell_bit) = 0`
- `apply_move(bx, cell) = bvor(bx, cell_bit)`
- Cell encoded as BitVec4 (values 0-8), converted to bit mask via shift

No quantified axioms for bit extraction. Pure QF_BV.

## Phase 2: K-Shells

Each K-shell is a formula over (bx, bo) that characterizes positions where
X can force a win in exactly N moves.

```
K1(bx, bo):
  ∃(cell : BitVec4). cell < 9
    ∧ is_empty(cell, bx, bo)
    ∧ has_won_x(bvor(bx, shl(1, cell)))

K2(bx, bo):
  ∃(cell : BitVec4). cell < 9
    ∧ is_empty(cell, bx, bo)
    ∧ ∀(resp : BitVec4). resp < 9
        ∧ is_empty(resp, bvor(bx, shl(1, cell)), bo)
        → K1(bx_after, bo_after)

K3, K4, K5: iterate further (TTT ends by move 9)
```

## Phase 3: Simplify + Verify

1. Load `ttt_semantics_bv.kleis` into theory MCP
2. Call `simplify_deep` on each K-shell with opaque = [bx, bo]
3. The K-shells should simplify to small formulas (9 cells, 8 masks)
4. Verify each K-shell with Z3: SAT for expected positions, UNSAT for others

## Phase 4: Extract Human-Readable Tactics

Map BV conditions to named patterns:
- `bvand(bx, 273) = 273` → "X has the main diagonal"
- `cell = 4` → "play center"
- `popcount(bvand(bx, mask)) = 2 ∧ bvand(bo, mask) = 0` → "X has 2-in-a-row unblocked"

Expected output (the "strategy book"):
```
Priority 1 (K1): If you have 2-in-a-row unblocked → complete it (WIN)
Priority 2 (K1'): If opponent has 2-in-a-row unblocked → block it
Priority 3 (K2): If you can create a fork (2 threats) → play the fork cell
Priority 4 (K2'): If opponent can fork → prevent it
Priority 5: Play center if available
Priority 6: Play a corner
Priority 7: Play an edge
```

## Differences from Tak4

| Aspect | Tak4×4 | TTT |
|--------|--------|-----|
| Cells | 16 | 9 |
| State bits | ~80+ (stacks, surfaces) | 18 (two 9-bit masks) |
| Win check | Road connectivity (flood) | Mask comparison |
| Piece types | 5 | 1 |
| K2 expanded | 10.4M nodes | ~hundreds of nodes |
| Simplification | OOM | should complete in seconds |

## Success Criteria

- K1-K5 formulas all verified by Z3
- Simplified forms are <1000 nodes each
- Extracted tactics match known optimal TTT strategy
- The Bellman methodology is validated end-to-end on a solved game

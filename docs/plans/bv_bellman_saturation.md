# BV Bellman Saturation Engine

> **Working-tree status — 2026-12-11:** Bit-vector and simplification infrastructure is present; this review did not establish saturation or completion of the experiment. The milestones below remain proposed acceptance criteria.
> See [current implementation and validation status](../development/CURRENT_STATUS.md).

## Foundational Principle — NON-NEGOTIABLE

**This is theoretical work testing two hypotheses:**

1. **The Bellman feedback law for a finite game saturates** — there exists a level N* beyond which A_{N+1} = A_N as a Boolean function.
2. **Finding the representation in which saturation becomes visible IS the intelligence** — the bitvector formulation is the candidate representation.

**Consequences for implementation:**

- **No heuristics.** Every simplification rule must be a provable algebraic identity of bitvector arithmetic. No "practical approximations," no "good enough" thresholds.
- **No shortcuts.** The full game rules of Tak 4x4 must be faithfully encoded. Omitting spreads, walls, reserves, or any winning condition would change the game and invalidate the experiment.
- **No undeclared assumptions.** Every encoding decision must be stated explicitly. If the encoding restricts the state space (e.g., bounded stack depth), that restriction must be declared and justified.
- **No pragmatism.** The goal is NOT to win games or to build an efficient player. It is to determine whether the Bellman operator has a finite fixed point in the BV representation. Any "optimization" that changes the mathematical object being computed is forbidden.
- **The game rules are the axioms.** They come from `tak4_full_semantics.kleis` (the semantic authority). If the implementation disagrees with that file, the implementation is wrong.

## Complete Tak 4x4 Game Rules

Source of truth: `examples/games/tak4_full_semantics.kleis`

### Pieces

- 4 piece codes: WhiteFlat(1), BlackFlat(2), WhiteWall(3), BlackWall(4), Empty(0)
- No capstones in 4x4 Tak
- `owner(p)`: 1,3 -> White(1); 2,4 -> Black(2); 0 -> 0
- `is_flat(p)`: p in {1, 2}
- `is_wall(p)`: p in {3, 4}

### Board

- 16 cells, column-major: `cell = file * 4 + rank` (file a=0..d=3, rank 1=0..4=3)
- Each cell has a stack: `stack(c, i)` = piece at depth index i (0 = top)
- `depth(c)` = number of pieces in stack at cell c
- `surface(c)` = `stack(c, 0)` if `depth(c) > 0`, else 0

### Cell Layout

```
        file a(0)  file b(1)  file c(2)  file d(3)
rank 1:    0          4          8         12       <- SOUTH edge
rank 2:    1          5          9         13
rank 3:    2          6         10         14
rank 4:    3          7         11         15       <- NORTH edge
           ^                                ^
         WEST                             EAST
```

Edge masks (BV16):
- `WEST_EDGE  = 0x000F`  (bits 0,1,2,3)
- `EAST_EDGE  = 0xF000`  (bits 12,13,14,15)
- `SOUTH_EDGE = 0x1111`  (bits 0,4,8,12)
- `NORTH_EDGE = 0x8888`  (bits 3,7,11,15)

Directions: 0=North(+1), 1=South(-1), 2=East(+4), 3=West(-4)

### Reserves

- 15 stones per player (single pool: flats + walls combined)
- Placement costs 1 reserve; spreads cost 0
- `reserve(1)` = White reserves, `reserve(2)` = Black reserves

### Opening Swap Rule

- On ply 0 and ply 1 (`ply_count < 2`): player places the OPPONENT's flat
- Specifically: the placed piece must be a flat, its owner must NOT equal `to_move`
- Normal play resumes from ply 2 onward

### Legal Placement

A placement of piece `p` at cell `c` is legal when:
- `c` in 0..15 and `depth(c) = 0` (cell is empty)
- `p` in {1,2,3,4} (valid piece)
- If `ply_count < 2`: `is_flat(p)` and `owner(p) != to_move` (opening swap)
- If `ply_count >= 2`: `owner(p) = to_move` (own piece)
- `reserve(owner(p)) > 0` (pieces available)

### Legal Spread

A spread from `src` in direction `dir` with carry `k` and drops `[d1,d2,d3,d4]`:
- `ply_count >= 2` (no spreads during opening)
- `src` in 0..15, `dir` in 0..3
- `depth(src) > 0` and `owner(surface(src)) = to_move` (own stack)
- `k` in 1..4 (carry limit = board size), `k <= depth(src)`
- `d1 >= 1`, `d2 >= 0`, `d3 >= 0`, `d4 >= 0`, `d1+d2+d3+d4 = k`
- `d2 = 0 -> d3 = 0 and d4 = 0`; `d3 = 0 -> d4 = 0` (contiguous drops)
- Each destination cell along path must be on-board (`path_cell >= 0`)
- No wall on any destination cell's surface: `not is_wall(surface(dest))`
- Carried pieces: top k pieces from src (stack(src, 0..k-1) in order)
- Drop: d1 pieces at path1, d2 at path2, etc. New surface at each dest = last dropped piece

### Spread Transitions

After spread(src, dir, k, [d1,d2,d3,d4]):
- Source: `depth'(src) = depth(src) - k`; surface becomes `stack(src, k)` (piece below carried)
- Path cell j (j=1..4, if dj > 0): receives dj pieces on top of existing stack
- Surface at path_j = the last piece dropped there = `stack(src, sum(d1..dj) - 1)` (carried pieces indexed from bottom of carry)
- Depth at path_j increases by dj
- Reserves unchanged

### Road Detection

A road exists for player `p` when there is a connected path of cells spanning opposite edges, where each cell's surface is a flat owned by `p`:
- Road cell: `surface(c)` is a flat AND `owner(surface(c)) = p`
- Walls do NOT count for roads
- Connectivity: 4-adjacent (north/south/east/west)
- EW road: connected path from WEST edge (cells 0-3) to EAST edge (cells 12-15)
- NS road: connected path from SOUTH edge ({0,4,8,12}) to NORTH edge ({3,7,11,15})
- Curved roads are valid (any connected path, not just straight lines)
- `has_road(p) = has_road_ew(p) OR has_road_ns(p)`

### Winning Conditions (Priority Order)

1. **Road win** (checked after every move):
   - Both players have a road -> last mover (the player who just moved) wins
   - Only one player has a road -> that player wins
2. **Game ends without road** when: board is full (`all 16 cells occupied`) OR either player's reserve = 0
3. **Flat count win**: count top-of-stack flats per player; more flats wins
4. **Draw**: equal flat counts

### State Summary

| Variable | Domain | BV Width | Count |
|---|---|---|---|
| `stack(c, i)` | 0..4 | BV3 | 16 cells x max_depth |
| `depth(c)` | 0..30 | BV5 | 16 |
| `reserve(p)` | 0..15 | BV4 | 2 |
| `to_move` | 1..2 | BV3 | 1 |
| `ply_count` | 0..60 | BV7 | 1 |

## Core Idea

Represent the COMPLETE Tak 4x4 game state as bitvectors and express ALL game logic — legality, placement transitions, spread transitions, road connectivity, winning conditions — as pure bitvector arithmetic. No ITE, no quantifiers in the formula, no gotos. Quantifiers are expanded at construction time into OR/AND over all concrete actions. The Bellman operator becomes a Boolean circuit that can be simplified using BV algebraic identities.

## BV State Encoding

The full game state, encoded as bitvectors:

**Surface masks** (BV16 each — derived from stack state):
- `wf_mask`: bit i set iff `surface(i)` = WhiteFlat
- `bf_mask`: bit i set iff `surface(i)` = BlackFlat
- `ww_mask`: bit i set iff `surface(i)` = WhiteWall
- `bw_mask`: bit i set iff `surface(i)` = BlackWall
- `empty_mask = ~(wf_mask | bf_mask | ww_mask | bw_mask) & 0xFFFF`
- `own_flat_mask(p)`: p=White -> wf_mask; p=Black -> bf_mask

**Stack state** (for spreads):
- `depth[c]`: BV5 per cell (16 cells)
- `stack[c][i]`: BV3 per slot — needed to determine what pieces are carried during spread

**Declared assumption on stack depth bound**: For the BV encoding, we must declare a maximum stack depth per cell. The theoretical maximum in 4x4 Tak is 30 (all pieces on one cell). For the encoding, we use the full 30. If this proves computationally infeasible, any reduction MUST be declared explicitly as an assumption that restricts the state space.

**Scalar state**:
- `reserve_w`: BV4 (White reserves, 0..15)
- `reserve_b`: BV4 (Black reserves, 0..15)
- `to_move`: BV3 (1=White, 2=Black)
- `ply_count`: BV7

## Road Connectivity as Pure BV Circuit

Uses BV v2 approach (quantifier-free BFS flooding on BV16):

```python
# Neighbor shifts on column-major 16-bit mask:
north(m) = (m << 1) & ~NORTH_EDGE    # +1, mask off rank-4 to prevent wrap
south(m) = (m >> 1) & ~SOUTH_EDGE    # -1, mask off rank-1 to prevent wrap
east(m)  = (m << 4) & 0xFFFF         # +4, cells >=12 shift off top
west(m)  = (m >> 4)                  # -4, cells 0-3 shift off bottom

# Road-eligible mask: only flats count
road_mask(p) = own_flat_mask(p)  # wf_mask for White, bf_mask for Black

# EW road: West edge to East edge
reach_0 = road_mask(p) & WEST_EDGE
reach_{i+1} = (reach_i | north(reach_i) | south(reach_i)
              | east(reach_i) | west(reach_i)) & road_mask(p)
has_road_ew = (reach_6 & EAST_EDGE) != 0

# NS road: South edge to North edge
reach_0 = road_mask(p) & SOUTH_EDGE
# ... same propagation ...
has_road_ns = (reach_6 & NORTH_EDGE) != 0
```

## Action Enumeration (Quantifier Expansion)

Quantifiers are expanded at construction time into concrete OR/AND:

**Placement actions** (per player):
- For each cell c in 0..15: place flat, place wall = 32 concrete actions
- Legality guard: `empty_mask bit c` AND `reserve > 0` AND opening rule

**Spread actions** (per player):
- For each src in 0..15, dir in 0..3, and each valid drop pattern:
  - k=1: [1,0,0,0] — 1 pattern
  - k=2: [2,0,0,0],[1,1,0,0] — 2 patterns
  - k=3: [3,0,0,0],[2,1,0,0],[1,1,1,0] — 3 patterns
  - k=4: [4,0,0,0],[3,1,0,0],[2,2,0,0],[2,1,1,0],[1,1,1,1] — 5 patterns
- 11 drop patterns x 4 directions x 16 cells = 704 concrete spread actions (upper bound)
- Legality guards: `owner(surface(src)) = to_move`, `k <= depth(src)`, path cells on-board, no walls on destinations

**Each concrete action produces a deterministic state transition expressible as BV operations.**

**Bellman template at level N:**
```
K_N(s) = OR over all concrete attacker actions a [
    legal(a, s) AND
    AND over all concrete defender responses r [
        NOT legal(r, transition(s, a)) OR A_{N-1}(transition(transition(s, a), r))
    ]
]
```

All disjuncts/conjuncts are concrete — no quantifier nodes in the formula.

## BV Expression AST

Node types for the circuit DAG (all created through hash-consing factory):

**BV nodes** (parameterized by width):
- `BVConst(value, width)` — literal
- `BVVar(name, width)` — symbolic input variable
- `BVAnd(a, b)`, `BVOr(a, b)`, `BVNot(a)`, `BVXor(a, b)` — bitwise logic
- `BVShl(a, amount)`, `BVShr(a, amount)` — shift by constant amount
- `BVAdd(a, b)`, `BVSub(a, b)` — arithmetic

**Bool nodes** (semantically distinct from BV):
- `BoolConst(value)` — true/false
- `And(a, b)`, `Or(a, b)`, `Not(a)` — Boolean connectives
- `BVEq(a, b)`, `BVNeq(a, b)` — BV equality/inequality, returns Bool
- `BVUlt(a, b)`, `BVUgt(a, b)`, `BVUle(a, b)`, `BVUge(a, b)` — unsigned comparisons

Hash-consing: all nodes created via factory. Structurally identical sub-expressions share a single node.

## BV Simplification Rules

Every rule below is a provable algebraic identity. No heuristics.

Applied in a bottom-up fixed-point rewrite pass:

**Constant evaluation** (when all operands are constants):
- `BVAnd(const_a, const_b)` -> `BVConst(a & b)`
- `BVOr(const_a, const_b)` -> `BVConst(a | b)`
- `BVNot(const_a)` -> `BVConst(~a & mask)`
- `BVXor(const_a, const_b)` -> `BVConst(a ^ b)`
- `BVShl(const_a, n)` -> `BVConst((a << n) & mask)`
- `BVShr(const_a, n)` -> `BVConst(a >> n)`
- `BVAdd(const_a, const_b)` -> `BVConst((a + b) & mask)`
- `BVSub(const_a, const_b)` -> `BVConst((a - b) & mask)`
- `BVEq(const_a, const_b)` -> `BoolConst(a == b)`
- `BVNeq(const_a, const_b)` -> `BoolConst(a != b)`
- `BVUlt(const_a, const_b)` -> `BoolConst(a < b)`
- `BVUgt(const_a, const_b)` -> `BoolConst(a > b)`
- `BVUle(const_a, const_b)` -> `BoolConst(a <= b)`
- `BVUge(const_a, const_b)` -> `BoolConst(a >= b)`
- `And(true, x)` -> `x`, `And(false, x)` -> `false`
- `Or(true, x)` -> `true`, `Or(false, x)` -> `x`
- `Not(true)` -> `false`, `Not(false)` -> `true`

**Identity / annihilator** (BV algebra):
- `BVAnd(x, 0)` -> `0`, `BVAnd(x, all_ones)` -> `x`
- `BVOr(x, 0)` -> `x`, `BVOr(x, all_ones)` -> `all_ones`
- `BVXor(x, 0)` -> `x`
- `BVAnd(x, x)` -> `x`, `BVOr(x, x)` -> `x`, `BVXor(x, x)` -> `0`
- `BVShl(x, 0)` -> `x`, `BVShr(x, 0)` -> `x`
- `BVAdd(x, 0)` -> `x`, `BVSub(x, 0)` -> `x`
- `Not(Not(x))` -> `x`, `BVNot(BVNot(x))` -> `x`

**Complement** (BV algebra):
- `BVAnd(x, BVNot(x))` -> `0`
- `BVOr(x, BVNot(x))` -> `all_ones`
- `And(x, Not(x))` -> `false`
- `Or(x, Not(x))` -> `true`

**Absorption** (BV algebra):
- `BVOr(x, BVAnd(x, y))` -> `x`
- `BVAnd(x, BVOr(x, y))` -> `x`
- `Or(x, And(x, y))` -> `x`
- `And(x, Or(x, y))` -> `x`

**Commutativity** (for hash-consing canonicalization):
- `BVAnd(a, b)` with `id(a) > id(b)` -> `BVAnd(b, a)`
- Same for `BVOr`, `BVXor`, `BVAdd`, `And`, `Or`

## File Structure

All new files in `examples/games/tak4_match/partial_eval/`:

- **`bv_expr.py`** — BV expression DAG: node types, hash-consing factory, simplifier with all algebraic rules, node counter
- **`bv_tak4.py`** — Complete Tak 4x4 game encoding: full state representation, all legal move predicates, placement + spread transitions, road connectivity circuit, all winning conditions, Bellman template function
- **`bv_iterate.py`** — Iteration driver: build levels 1..N, simplify between levels, print size at each level, report growth ratio

## Iteration Pipeline

```
1. Build base:
   a. terminal_win(s, p) = has_road(p, s)
   b. K1(s, p) = OR over all concrete actions a:
        legal(a, s) AND terminal_win(transition(s, a), p)
   c. A1 = terminal_win OR K1
   d. Simplify A1

2. For N = 2, 3, 4, ...:
   a. Construct K_N by expanding Bellman template over A_{N-1}
      (all attacker actions x all defender responses, expanded as OR-of-AND)
   b. Simplify K_N (BV algebraic identities only)
   c. A_N = A_{N-1} OR K_N
   d. Simplify A_N
   e. Print: level N, |K_N| nodes, |A_N| nodes, growth ratio |A_N|/|A_{N-1}|
   f. If |K_N| simplifies to false (empty) or |A_N| = |A_{N-1}|:
      saturation detected, stop
```

## Tasks

1. Build `bv_expr.py`: BV expression DAG with all node types, hash-consing factory, simplifier with ALL provable BV algebraic identities (no heuristics), node counter
2. Build `bv_tak4.py` state encoding: full game state (surface masks, depth per cell, stack contents, reserves, ply, to_move) as bitvectors
3. Build `bv_tak4.py` legal move predicates: placement legality (including opening swap rule), spread legality (carry limit, drop patterns, wall blocking, path bounds)
4. Build `bv_tak4.py` transitions: placement transition (surface + depth + stack + reserve changes), spread transition (carry + drop + stack manipulation)
5. Build `bv_tak4.py` terminal conditions: road detection (BFS flood, flats only, EW + NS), game-end (board full, reserves exhausted), flat count win, both-road last-mover rule
6. Build `bv_tak4.py` Bellman template: enumerate ALL concrete actions (32 placements + up to 704 spreads), expand exists/forall as OR/AND, wire transitions into A_{N-1}
7. Build `bv_iterate.py`: Iteration driver that chains Bellman levels, simplifies between levels using only algebraic identities, measures and reports formula size and growth ratio
8. Run iteration from A1 through A8+ and measure whether growth rate approaches 1.0 (saturation)

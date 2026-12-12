# Semantic Feedback Laws

Laws discovered by Bellman compilation of Tak 4×4. Each law replaces a
large operational process with a smaller mathematical object. The
replacement is an equivalence, not an approximation.

The 9,000-line Kleis development is the machine-checked evidence that
these laws are correct. This page is the scientific contribution.

---

## Law 0: Observation Coordinates

**Statement:** The Bellman predicate A₁(s) depends on s only through
a finite tuple of semantic coordinates:

    σ = Γ(s) = (V, W_opp, E, res_p, res_opp)

where V is the ownership mask, W_opp the opponent wall mask, E the empty
mask, and res_p, res_opp the reserve counts.

**Status:** Established for A₁ placement certificates (witness-relative).
**INSUFFICIENT** for A₁ spread certificates on general states — stack
depth at V-cells is required (see Law 10). The refined observation
coordinates are Γ₁ = (V, W_opp, E, res_p, res_opp, H_V) where
H_V = min(depth(c), 5) for c ∈ V.

---

## Law 1: Road-Topology Feedback Law

**Statement:** Win detection depends on the ownership mask V through
road connectivity alone:

    Win(s) = has_road(V(s))

Road connectivity is computed by fixed-point flood-fill on the adjacency
graph, not by board inspection.

**Status:** Verified.

---

## Law 2: Transition-Rewrite Feedback Law

**Statement:** The semantic coordinates after a legal move can be computed
from the pre-move coordinates and the move parameters alone, without
constructing or inspecting the full successor state:

    Γ(After(s, a, r)) = After̄(Γ(s), a, r)

The equality holds componentwise for all five semantic coordinates:

| Coordinate | Transport proof | Time |
|------------|----------------|------|
| V (ownership) | Universal stack + V' mask | 0.53s + 0.34s |
| W_opp (opponent walls) | Universal W_opp transport | 0.15s |
| E (empty cells) | Universal E transport | 0.13s |
| res_p (player reserves) | Invariance (spreads consume no reserve) | 0.01s |
| res_opp (opponent reserves) | Invariance | 0.01s |

All proofs are universal — quantified over all legal spread parameters —
and complete in under 1.2s combined. No strategic search is involved.

**Status:** Established by universal symbolic transport proofs (Layer 1)
together with exhaustive strategic agreement on the reference witness u₂'
(Layer 2: 24/24 oracle == compiled, 281ms, fully deterministic). This is
no longer only an algebraic statement — the transported semantics compute
exactly the Bellman-relevant predicate on the entire witness.

---

## Law 3: Locality

**Statement:** A legal move affects only the source cell and its path
destinations. All other cells preserve their semantic coordinates:

    ∀c ∉ {src} ∪ {path_i : d_i > 0}: σ'(c) = σ(c)

**Status:** Verified.

---

## Law 4: Universal Stack Transport Theorem

**Statement:** For every valid parent interpretation and every legal
opponent spread, the compositional stack accessor `stack_ps_bv` is
extensionally equal to the canonical sequential spread semantics:

    ∀(src_r, dir_r, k_r, dr₁..dr₄) legal,
    ∀c < 16, ∀i < 8:
        stack_ps_compiled(c, i, ...) = stack_canonical(c, i, ...)

where `stack_canonical` is independently defined from the carry
decomposition and `stack_ps_compiled` is the accessor used by the
compiled A₁ evaluator.

**Corollary (V' Transport):** The K₁ spread ownership mask computed
through the compositional accessor agrees with the canonical V' mask
under all legal opponent spreads and all legal candidate White spreads:

    k1_spread_road_after_opp_spread(v, q_W, ...) =
        canonical_v_prime_spread(v, q_W, ...)

Both proofs are universal — quantified over all action parameters,
with no strategic search.

**Status:** Proved. Universal stack accessor: UNSAT (0.53s). Universal
V' mask: UNSAT (0.34s). A compositionality violation in the predecessor
version was mechanically detected and fixed via ground overlap tests
(7 geometries, all PASS).

---

## Law 5: Certificate-Rewrite Feedback Law

**Statement:** The adversarial quantifier ∀r factors through certificate
survival, not response enumeration:

    A₁(After(u, r)) ⟺ W(u) \ D(r) ≠ ∅

where W(u) is the certificate family and D(r) is the disable set
of response r.

**Status:** Verified on witness u₂. 24 responses → 7 certificate-rewrite
classes (3.4× quotient). Biconditional holds ∀r.

---

## Law 6: Response Quotient

**Statement:** The 24 distinct legal responses to u₂ collapse to 7
equivalence classes under the certificate-rewrite relation:

    r₁ ~ r₂ ⟺ D(r₁) = D(r₂)

**Status:** Verified on witness u₂.

---

## Law 7: Observation (hypothesis)

**Statement:** The Bellman operator itself determines the observation
algebra. The coordinates Γ are not engineered — they are extracted from
the structure of T.

**Status:** Thesis. The Bellman Observation Theorem (Interpretive Form)
in the paper. Not yet a formal proof.

---

## Law 8: Recursive Closure (REFUTED for Γ₀ — refinement in progress)

**Statement:** The semantic quotient Γ remains invariant under repeated
application of the Bellman operator:

    Γ ∘ T = T̄ ∘ Γ  ⟹  Γ ∘ Tⁿ = T̄ⁿ ∘ Γ  for all n

If true, the entire Bellman hierarchy follows by induction.

**Status:** REFUTED for Γ₀ = (V, W_opp, E, res_p, res_opp). The
five-coordinate signature does not close even at K₁. A K₁ separation
was found: two states with identical σ₀ but different A₁ truth values,
separated by stack depth at a V-cell affecting source persistence under
spread pickup. See Law 10 below.

The refinement loop Γ₀ → Γ₁ → Γ₂ → ... is now in progress. Each
counterexample identifies a missing coordinate mechanically. The
central question is whether the refinement converges to a
finite-dimensional quotient.

---

## Law 10: Source-Persistence Feedback Law (NEW — 2026-07-30)

**Statement:** The road-topology effect of a spread observes whether
the pickup exhausts its source, not merely the source's visible
ownership:

    c ∈ V' after spread q  ⟺  c ∈ V ∧ (c ≠ src(q) ∨ depth(c) > k(q))

The source-removal set R_q = {src(q) : depth(src(q)) = k(q)} determines
whether the source cell persists in V after the spread.

**Minimal coordinate:** The pickup-survival profile for k ∈ {1,2,3,4}:

    P_c(k) = 1 if depth(c) > k, else 0

Equivalently, the truncated depth H(c) = min(depth(c), 5) at each
V-cell encodes all source-exhaustion distinctions.

**Counterexample (mechanically found):**

    σ = (V=0x4144, W_opp=0x0211, E=0xb888, res_p=9, res_opp=7)

    s₁: cell 6 = [WF] (depth 1)     → spread 6E k=1 exhausts source
                                       V' = {2, 10, 14} — no road
                                       K₂(s₁) = FALSE

    s₂: cell 6 = [WF, WF] (depth 2) → spread 6E k=1 preserves source
                                       V' = {2, 6, 10, 14} — road!
                                       K₂(s₂) = TRUE (via K₁)

**Scientific interpretation:** This is the first coordinate discovered
by the H3 refinement process. It proves that σ₀ is insufficient and
the observation algebra must be extended.

**Status:** FOUND. First coordinate discovered by the H3 refinement process.
Led to successive refinements (depth at all cells, complement
decomposition, revealed-piece class, carry-window insufficiency) through
the current frontier at Γ₇. See "Empirical Refinement Trajectory" below.

---

## Theorem 11: Insufficiency of Carry-Local Observation (2026-07-30)

**Statement:** A fixed carry-local observation window is insufficient
to characterize K₂.

Specifically, the top C+1 = 5 pieces per cell (the "carry window" R₄)
do not determine K₂ truth value. This is proved by two explicit
separating pairs:

**Counterexample 1 (Γ₅ separation):**

    Cell 8 (depth 4), spread 8E k=3 picks up top 3.
    s₁: bottom piece = WF → cell stays in V' → road → K₂ = TRUE
    s₂: bottom piece = BF → cell leaves V' → no road → K₂ = FALSE

    R₄ distinguishes this pair (the 4th piece from top differs).

**Counterexample 2 (Γ₇ separation):**

    Cells 11 (depth 6) and 13 (depth 8).
    depth_swap at 6th-from-top position (below R₄ window).
    Same R₄, same full depth, same Γ₅.
    K₂(s₁) = FALSE, K₂(s₂) = TRUE (via cascading spreads).

    R₄ does NOT distinguish this pair. The winning K₂ path uses
    two sequential pickups from cell 13 (spread 13S k2, then
    spread 13N k3), exposing layers below the carry window.

**Status:** ESTABLISHED by explicit counterexamples. Both pairs are
preserved as permanent regressions.

---

## Surface Reachability Profile (SRP) — Semantic Object Definition

**Definition.** For a state s, source cell c, player p, and horizon h,
the Surface Reachability Profile is:

    SRP_h(c)(d, piece_class) = { x | the piece initially at depth d
        from top of stack(c) with class piece_class can become the
        visible top piece at cell x after at most h legal spreads
        from c by player p }

This is a reachability set under Tak spread mechanics: each spread
must be legal (valid direction, carry ≤ C, wall-respecting drops),
and the source must remain player-controlled between spreads.

**Properties observed on the Γ₇ counterexample (cell 13, depth 8):**

- Depths 0–2 (within R₄): reachable at cells {1,5,9,12,13,14,15} in 1 spread
- Depth 5 (the swapped position): reachable at {5,9,13,14} in 2 spreads
- Depth 6: reachable at {9,13,14} in 2 spreads
- Depth 7 (bottom): reachable only at {13} in 2 spreads

The reachability structure is identical between s₁ and s₂ — the swap
does not change WHERE pieces can go, only WHAT piece class arrives.

**Implementation caveat:** The current SRP definition covers consecutive
same-player spreads from a single source cell. The general Bellman
object for K_n must account for alternating actions and opponent
responses (SRP^game_h), with piece provenance tracked across all
actions. The current definition is appropriate for the observed causal
chain but may need generalization.

---

## Theorem 12: Sequential Transport Visibility (2026-07-30)

**Statement.** A piece initially below the single-move carry window
can affect K₂ when a legal sequence of spreads promotes and transports
it to a Bellman-relevant destination.

**Explicit witness:**

    K₂ action:        spread 13S k2 (2,0,0,0)
    Black response:   place BW@14
    K₁ continuation:  spread 13W k4 (1,2,1,0)

The depth-5 piece (6th from top, below R₄) is promoted by the first
pickup (top-5 → top-3), then picked up and transported by the second
spread. It is deposited as the first dropped piece at cell 9:

    s₁: depth-5 = BF → cell 9 top = BF → cell 9 ∉ V' → no road → K₂ = FALSE
    s₂: depth-5 = WF → cell 9 top = WF → cell 9 ∈ V' → road {1,5,9,13} → K₂ = TRUE

The reveal mechanism is direct physical transport, not indirect
legality alteration. The buried piece becomes the visible top at
a destination cell through ordered carry-and-drop mechanics.

**SRP verification:** Exhaustive SRP₂ enumeration confirms the depth-5
piece reaches cell 9 via 47 distinct two-spread sequences in both
states. The reachability sets are structurally identical; only the
transported piece class differs.

**Status:** ESTABLISHED by explicit separating pair and exhaustive
SRP₂ trace. The theorem proves that sequential transport makes deep
pieces Bellman-visible.

**What this does NOT yet establish:** That SRP captures ALL hidden-stack
information Bellman needs. The counterexample proves at least one
SRP pair is Bellman-relevant. The stronger equivalence
K₂(s) = Φ(SRP₂(s), ...) is a candidate abstraction, not a theorem.

---

## Theorem 13: Alternating Sequential Transport Visibility (2026-07-30)

**Statement.** A buried piece in an initially opponent-controlled stack
can affect K₂ when the opponent's response promotes the stack into player
control and the player's continuation transports that piece to a
Bellman-relevant destination.

**Explicit witness (constructed adversarial position):**

    Board: cell 5 depth 12 (BF on top = Black-controlled)
    Stack (bottom→top): [WF, BF, BF, WF, BF, WF, BF, BF, WF, BF, WF, BF]
    R₄ window (top 5): indices 7–11

    K₂ action:       place WF@0
    Black response:   spread 5E k=3 (2,1,0,0) — Black peels top 3
    Residual at 5:    [WF, BF, BF, WF, BF, WF, BF, BF, WF] — WF on top → White-controlled
    K₁ continuation:  spread 5N k=4 (1,3,0,0) — White carries top 4

    Piece at original index 5 (WF, below R₄) is the FIRST carried piece.
    It is dropped at cell 6:

    s₁ (seed): index 5 = WF → cell 6 top = WF → road cell → K₁ = TRUE
    s₂ (mut):  index 5 = BF → cell 6 top = BF → no road  → K₁ = FALSE

    Mutation: intra_swap cell 5[1]↔[5] (BF↔WF). Both indices are below R₄.
    Γ₈ preserved: TRUE. Γ₉ preserved: FALSE (SRP²_BW distinguishes).

**Classification:** All 193 counterexamples on this constructed position
reduce to the same mechanism: same-source alternating transport. Zero
legality effects, zero destination-becomes-source, zero source-reveal-only.

**Status:** ESTABLISHED by 193 explicit separating pairs from adversarial
position construction. The mechanism is uniform and mechanical.

---

## STRP²_BW — Alternating Transport-Rewrite Profile (Semantic Object)

**Definition.** For an initially Black-controlled source cell c in state s:

    STRP²_BW(c) = { (β, α, R, A) :
        β is a legal Black spread from c that transfers control to White
        (residual top becomes White-owned),
        α is a legal White spread from the same source after β,
        (R, A) = ΔV(s, β ∘ α)  -- ownership delta }

This is the rewrite-centric analogue of STRP²_W, applied to the
opponent-response branch. Each shape encodes (direction, carry count,
drop distribution). The profile forgets buried piece identities and
retains only the semantic ownership rewrites they can induce through
the alternating (Black peel → White spread) channel.

**Why this is the right object:** Γ₈* = (Γ₇, STRP²_W) captures only
White-to-White transport from White-controlled cells. The Γ₈
counterexample (193 pairs) proves a Black-to-White transport channel
exists: Black peels a Black stack → White spreads from the residual.
STRP²_BW captures exactly this channel in rewrite-centric form.

**Empirical result (2026-07-31):** STRP²_BW distinguishes all 10,261
Γ₈ counterexamples from the Black-side attack (100% adequacy). Among
Γ₇-preserving mutations, STRP²_BW provides massive additional
filtering (1,230 → 159, 87% removed), confirming it captures
genuinely new information beyond STRP²_W.

**Current candidate:** Γ₉* = (Γ₇, STRP²_W, STRP²_BW).

---

## Theorem 14: Sequential Transport-Rewrite Feedback Law (2026-07-30)

**Statement.** For a fixed Bellman horizon, the effect of buried stack
composition on K₂ factors through the family of semantic ownership
rewrites induced by legal ordered spread sequences, rather than through
raw buried-piece identities or depths.

This is the transition from piece-centric to rewrite-centric semantic
coordinates. The primitive objects are not "which pieces are buried" but
"which semantic ownership rewrites can those buried pieces induce."

**Proof by separating witnesses.**

Two Γ₇-equivalent pairs are distinguished by STRP²_W:

1. *Cross-cell separator:* swap at depth 5 between cells 11 and 13.
   σ₇(s₁) = σ₇(s₂), STRP²_W(s₁) ≠ STRP²_W(s₂), K₂(s₁) ≠ K₂(s₂).
   The differing piece class produces a different ownership delta
   under the sequential spread 13N k3 → 13W k4.

2. *Within-cell separator:* swap at depth 5 vs depth 7 within cell 13.
   σ₇(s₁) = σ₇(s₂), Q²_W(s₁) = Q²_W(s₂) (multiset SRP fails),
   STRP²_W(s₁) ≠ STRP²_W(s₂), K₂(s₁) ≠ K₂(s₂).
   The ordered sequential dependence — which piece the second spread
   carries — produces distinct rewrite families despite identical
   marginal reachability.

Both separators confirm that the K₂ divergence is explained by
differing rewrite families.

**What failed:**

- Q²_W (class-counted reachability multiset): too coarse. Discards
  depth ordering; within-cell separator has identical Q²_W.
- Depth-indexed SRP: too fine. Essentially reconstructs the stack
  vector; fails non-injectivity.

**Status:** ESTABLISHED. Permanent regressions preserved for both
separators.

---

## STRP²_W — Sequential Transport-Rewrite Profile (Semantic Object)

**Definition.** For a White-controlled source cell c in state s:

    STRP²_W(c) = { (α₁, α₂, R, A) :
        α₁ is a legal first White spread from c,
        α₂ is a legal second White spread from the residual source
        (which must remain White-controlled after α₁),
        (R, A) = ΔV(s, α₁ ∘ α₂)  -- ownership delta }

where R = cells removed from V (White ownership), A = cells added to V.
Each shape encodes (direction, carry count, drop distribution).

**Why this is the right object:** It retains the ordered action-sequence
dependence that Q²_W (multiset SRP) lost, while forgetting buried
labels that produce the same semantic rewrite.

**Non-injectivity:** Demonstrated by synthetic depth-11 position. Swap
at depths 9↔10 (below 2-spread horizon, max reachable ≈ 8) produces
a different state with identical Γ₈* and identical K₂.

---

## Empirical Γ₉* Full-Branch K₂ Closure Conjecture (2026-07-31)

**Statement.** K₂(s) = K̄₂(Γ₉*(s)) for all reachable states s,
where Γ₉* = (Γ₇, STRP²_W, STRP²_BW).

**Evidence.** Two-phase adversarial closure audit:

**Phase 1 — Proponent branch (Γ₈* = Γ₇ + STRP²_W, 2026-07-30):**

| Metric                              | Count | Interpretation                        |
|--------------------------------------|-------|---------------------------------------|
| Corpus positions tested              | 2,911 | Epsilon-greedy MCTS self-play         |
| Γ₇-preserving mutations             | 1,373 | Below-R₄ swaps preserving carry window |
| Γ₈*-preserving pairs                | 752   | Also STRP²_W-equal: genuine collisions |
| K₂ separations among Γ₈*-equal pairs | 0     | Empirical closure (proponent branch)  |

**Phase 2 — Full-branch (Γ₉* = Γ₈* + STRP²_BW, 2026-07-31):**

| Source            | Positions | Γ₇-pres | Γ₈*-pres | Γ₉*-pres | K₂ seps |
|-------------------|-----------|---------|----------|----------|---------|
| Adversarial (100) | 100       | 675     | 675      | 124      | **0**   |
| Corpus (1,220)    | 1,220     | 909     | 555      | 35       | **0**   |
| **Combined**      | **1,320** | **1,584** | **1,230** | **159** | **0**  |

STRP²_BW filtering: 1,230 → 159 (87% removed), confirming it captures
genuinely new information beyond STRP²_W.

**Properties verified for Γ₉*:**

1. **Adequacy:** STRP²_W distinguishes both known Γ₇ separators.
   STRP²_BW distinguishes all 10,261 Γ₈ counterexamples (100%).
2. **Compression:** Γ₉* is non-injective — 159 genuinely different
   pairs share the same signature while agreeing on K₂.
3. **Empirical closure:** No K₂ separation among those 159 equal-
   signature pairs.

**Epistemic status:** The notation Γ₉* (not Γ₉) reflects that this
is an empirical closure candidate, not a proved theorem. Both
branches (same-player and opponent-response) are now resolved.

**Milestone II frozen and extended to K₃.** The dependency order
STRP²_BW → K₂ closure → K₃ → controller is resolved. K₃ also
closes under Γ₉* with no new coordinates needed.

**K₃ closure audit (2026-07-31):**

| Source | K₂=F positions | Γ₉*-pres pairs | K₃ evals | K₃ seps |
|--------|----------------|----------------|----------|---------|
| Adversarial (100) | 90 | 110 | 158 | **0** |
| Corpus (1,220) | 954 | 32 | 46 | **0** |
| **Combined** | **1,044** | **142** | **204** | **0** |

This is evidence for recursive closure — the same STRP coordinates that
close K₂ also close K₃, suggesting T̄ is genuinely well-defined on Γ₉*.

**Γ₉* Transport Theorem (2026-07-31):**

The semantic transition After⁹ is now implemented and verified:

    Γ₉*(After(s, a)) = After⁹(Γ₉*(s), a)

for 17,303 legal actions across 332 positions (adversarial + random +
Tiltak), both players, zero mismatches. This is the executable form of
H2 for the full Γ₉* coordinate system. See Theorem 15.

**Open questions:**
- Multi-source interactions: STRP covers single-source sequential
  spreads only.
- Extension to K₄+: whether Γ₉* continues to close at deeper levels.
- Formal proof: promoting the conjecture to a theorem.

---

## Theorem 15: Γ₉* Transport Theorem (2026-07-31)

**Statement.** The complete refined semantic tuple Γ₉* — including R₄,
full depth, STRP²_W, and STRP²_BW — is preserved by a locality-aware
semantic transition:

    Γ₉*(After(s, a)) = After⁹(Γ₉*(s), a)

for every legal action a of either player.

The semantic transition `After⁹` updates each component using locality:

| Component | Update rule |
|-----------|------------|
| V, W_opp, E, W_p | Recompute only on affected cells; inherit unchanged |
| w_res, b_res | Decrement on placement by the placing player |
| R₄ | Recompute top-5 window on affected cells only |
| H_full | Update depth on affected cells only |
| STRP²_W | Recompute cells whose 2-spread neighborhood intersects affected set |
| STRP²_BW | Recompute cells whose 2-spread neighborhood intersects affected set |

The affected set is {cell} for placements, or {src} ∪ {path destinations}
for spreads.

**Evidence.** Ground universal-over-corpus audit:

| Corpus | Positions | Legal actions | Both players | Mismatches |
|--------|-----------|---------------|-------------|------------|
| Adversarial deep-stack | 39 | — | Yes | 0 |
| Random mid-game | 193 | — | Yes | 0 |
| Tiltak corpus | 100 | — | Yes | 0 |
| **Total** | **332** | **17,303** | **Yes** | **0** |

**Six regression families** covering the difficult cases:

1. **Source rewrite:** White spread from a cell changes the source's
   own STRP profile (57 actions, 0 mismatches).
2. **Remote STRP dependency:** Spread deposits pieces on a neighbor,
   changing that neighbor's STRP profile (48 actions, 0 mismatches).
3. **Wall-path invalidation:** Wall placement on a cell blocks STRP
   spread paths through it (verified exact field-by-field match).
4. **Control transfer:** Black peel from a Black stack transfers
   control to White, changing the cell from BW-profile to W-profile
   family (55 actions, 0 mismatches).
5. **Profile-family conversion:** White captures a Black-controlled
   cell, converting it between STRP²_W and STRP²_BW families
   (45 actions, 0 mismatches).
6. **Adversarial deep stacks:** Deep Black stacks (depth 9–12) with
   both White and Black actions (5 positions, 405 actions, 0 mismatches).

**Epistemic status.** This is a ground universal-over-corpus audit, not
yet a symbolic universal theorem over all legal states. The identity holds
for every tested action across a diverse corpus spanning adversarial,
random, and engine-generated positions. The locality analysis is
conservative (all cells whose 2-spread neighborhood intersects the
affected set are recomputed).

**Significance.** This is the executable form of H2 for the full refined
coordinate system Γ₉* — not just the original five-coordinate tuple.
Without this, Γ₉* would be a sufficient predicate but not a closed
executable semantic state. With it, the semantic controller can operate
entirely on Γ₉* without re-extracting coordinates from the full board.

---

## Law 9: Controller (IN PROGRESS)

**Statement:** The compiled controller is:

    F(σ) = argmin_a max_r ρ(After⁹(σ, a, r))

where ρ is the semantic rank. The Skolem functions at each level factor
through Γ₉*, making the controller a function of semantic coordinates
alone.

**Status:** In progress (Milestone III). The semantic transition After⁹
is implemented and verified (Theorem 15). The remaining components are
the semantic rank ρ and controller extraction F.

---

## Compiled K₂ Theorem (witness u₂')

**Statement:** For the certified witness u₂' = After(s₂, place WF@11),
the compiled Bellman evaluator agrees with canonical semantics on every
legal opponent response:

    ∀r ∈ LegalResp(u₂'): A₁,compiled(r) = A₁,oracle(r)

All 24 responses are refuted by A₁ (White has a K₁ continuation for
each). Therefore K₂(u₂') holds.

**Evidence:**

| Layer | Method | Result |
|-------|--------|--------|
| 1. Transport algebra | Universal symbolic Z3 proofs (UNSAT) | 6/6 coordinates, < 1.2s |
| 2. Ground audit | Deterministic Python enumeration | 24/24 match, 281ms |
| 3. Bellman composition | Layers 1 + 2 | K₂(u₂') established |

**Scope:** This is a witness-relative theorem. The general theorem —
K₂(s) = K̄₂(Γ(s)) for all s — requires recursive closure (Milestone III).
The distinction between universal, witness, and empirical claims is
maintained deliberately.

---

## Empirical Refinement Trajectory (2026-07-30)

The H3 separating experiment applies the Representations-and-Refutations
methodology to the observation algebra itself. Starting from Γ₀, each
counterexample mechanically identifies a missing coordinate.

```
Γ₀ = (V, W_opp, E, res_p, res_opp)
│
│  Counterexample: depth at V-cell determines source persistence
│  under pickup. Spread 6→E exhausts/preserves source depending
│  on depth(6) = 1 vs 2.
▼
Γ₁ = Γ₀ + H_V  (truncated depth at V-cells)
│
│  Counterexample: depth at NON-V cell affects opponent spread
│  capability. Black spread from cell 4 changes strategically
│  with depth(4) = 1 vs 2.
▼
Γ₂ = Γ₁ + T_V  (revealed-piece class at V-cells)
│
│  Same counterexample as Γ₁ — T_V was irrelevant (all zeros
│  in corpus). Predicted coordinate order was wrong.
▼
Γ₃ = Γ₂ + H_all  (truncated depth at ALL cells)
│
│  Counterexample: cells in complement of V ∪ W_opp ∪ E have
│  different strategic properties — player walls block spread
│  deposits, opponent flats permit them.
▼
Γ₄ = Γ₃ + W_player  (player wall mask)
│
│  No separator on random corpus (334 seeds, 13.6s).
│  REFUTED on Tiltak corpus (665 positions, 1.4s).
│
│  Counterexample: depth_swap at cells 6,8. Spreading from
│  cell 8 (WW top) reveals WF vs BF underneath. Same Γ₄,
│  different K₁. Permanent regression verifies.
▼
Γ₅ = Γ₄ + T_all  (revealed-piece class at ALL occupied cells)
│
│  No separator on old Tiltak corpus (665 positions, 3.4s).
│  REFUTED on deep corpus (3,755 positions, 0.7s).
│
│  Counterexample: Cell 8 (depth 4), spread 8E k=3 picks up
│  top 3, reveals bottom piece. WF keeps cell in V' → road.
│  BF removes it → no road. R₄ (top-5 window) distinguishes.
▼
Γ₆ = Γ₅ + T₂  (second buried layer)
│
│  Same pair. T₂ too shallow for depth-9/4 stacks.
▼
Γ₇ = Γ₅ + R₄  (carry-relevant top-5 window per cell)
│
│  Distinguishes the Γ₅ pair (different 4th-from-top at cell 8).
│  But NEW separation found below R₄ window (depth_swap at
│  6th-from-top at cells 11 and 13).
▼
Γ₇ + H_full  (R₄ + untruncated depth)
│
│  REFUTED. depth_swap at positions below the top-5 window.
│  Winning K₂ action: spread 13S k2. K₁ continuation:
│  spread 13N k3 — a SECOND pickup from the same cell.
│  Sequential pickups expose layers deeper than any single
│  spread's carry window.
│
▼
Γ₈ = Γ₇ + SRP²_W  (White surface reachability profile)
│
│  Survived random + Tiltak corpus (no Γ₈ separators found).
│  REFUTED by adversarial construction: deep Black stacks
│  (depth 9-12) with W-B-W alternating control chain.
│
│  Counterexample: cell 5 (depth 12, BF top), Black peels k=3,
│  residual becomes White-controlled, White spreads k=4.
│  Piece at original index 5 (below R₄) is transported to
│  cell 6, where WF→road, BF→no road.
│
│  193 separations, ALL same-source alternating transport.
│  SRP²_W does not analyze opponent-controlled cells.
▼
Γ₈* = Γ₇ + STRP²_W  (Sequential Transport-Rewrite Profile)
│
│  STRP²_W distinguishes both known Γ₇ separators
│  (cross-cell and within-cell).
│  Q²_W (multiset SRP) too coarse: misses within-cell separator.
│  Depth-indexed SRP too fine: essentially reconstructs the stack.
│  STRP is the rewrite-centric abstraction: records ownership
│  deltas (R, A) under ordered spread sequences.
│
│  Non-injective: 752 genuinely different state pairs share
│  the same Γ₈* signature.
│  EMPIRICAL CLOSURE: 0 K₂ separations among 752 Γ₈*-equal pairs.
│  (proponent branch only — opponent branch unresolved)
│
▼
Γ₉* = Γ₈* + STRP²_BW  (Alternating Transport-Rewrite Profile)
│
│  STRP²_BW distinguishes all 10,261 Γ₈ counterexamples (100%).
│  Non-injective: 159 genuinely different pairs share Γ₉*.
│  Massive filtering: 1,230 Γ₈*-preserving → 159 Γ₉*-preserving
│  (87% removed by STRP²_BW).
│  EMPIRICAL FULL-BRANCH K₂ CLOSURE: 0 separations among 159 pairs.
│  EMPIRICAL K₃ CLOSURE: 0 separations among 142 pairs (204 K₃ evals).
│  Same coordinates close K₂ and K₃ — evidence for recursive closure.
│
│  TRANSPORT THEOREM (After⁹): Γ₉*(After(s,a)) = After⁹(Γ₉*(s),a).
│  332 positions, 17,303 legal actions (both players), 0 mismatches.
│  Semantic state, transition, and recursive closure all aligned.
│
▼  CURRENT FRONTIER (controller synthesis in progress)
```

**What Γ₉* captures:**
- Complete surface: exact piece type on every cell
- All stack depths (untruncated)
- Reserves, player/opponent wall masks
- Top-5 carry window (R₄) at all cells
- STRP²_W: the family of semantic ownership rewrites (R, A) producible
  by legal ordered 2-spread sequences from each White-controlled source
- STRP²_BW: the family of semantic ownership rewrites (R, A) producible
  by legal (Black peel, White spread) pairs from each Black-controlled source

**Γ₉* empirical closure audit (2026-07-31):**
- 1,320 positions tested (adversarial + corpus)
- 1,584 Γ₇-preserving mutations
- 1,230 Γ₈*-preserving pairs
- 159 Γ₉*-preserving pairs (STRP²_BW filters 87%)
- **0 K₂ separations among Γ₉*-equal pairs**

**Key results established:**
1. **Carry-local windows are insufficient** (Theorem 11).
2. **Same-player sequential transport is insufficient** (Γ₇ separators).
3. **Piece-centric SRP is insufficient:** Q²_W too coarse (misses
   within-cell separator), depth-indexed SRP too fine (injective).
4. **Rewrite-centric STRP is the correct abstraction** (Theorem 14):
   ownership deltas, not piece identities, are the natural coordinates.
5. **Alternating control transport exists** (Theorem 13): opponent peel
   → player spread is a genuine causal channel.
6. **STRP²_BW resolves the opponent branch** (10,261/10,261 adequacy).
7. **Empirical Γ₉* full-branch K₂ closure** (159 pairs, 0 separations).
   Both same-player and opponent-response branches empirically closed.
8. **Empirical Γ₉* K₃ closure** (142 pairs, 204 K₃ evaluations, 0
   separations). The same coordinates that close K₂ also close K₃ — no
   new semantic coordinate was needed at the third Krylov level.

**Methodological note:** The refinement process itself behaved exactly as
semantic compilation theory predicts: coarse representation → easy
counterexamples, successive refinements → progressively fewer
counterexamples, current frontier → only deep hidden structure remains.
The predicted coordinate order (depth → revealed-piece → certificate)
was wrong; the actual order was forced by the data. This is valuable:
it demonstrates that the representation was discovered, not designed.
The convergence toward rewrite-centric coordinates was not predicted;
it was forced by the within-cell separator that defeated Q²_W.

**Relationship to CEGAR:** This process resembles Counterexample-Guided
Abstraction Refinement but is a different object. CEGAR refines an
abstraction until verification succeeds. This loop refines a semantic
representation until Bellman can no longer distinguish states within
equivalence classes. The "counterexample" is not a verification failure —
it is a Bellman-separating pair that identifies a missing semantic
distinction. The refinement target is not a proof; it is the observation
algebra itself.

**The fourth thesis.** The project's central claim has evolved:
1. Bellman induces an observation algebra.
2. The Bellman Compilation Procedure exposes that algebra.
3. The observation algebra can be discovered by counterexample-guided
   semantic refinement — an implemented algorithm.
4. The observation algebra's natural basis may describe realizable
   _semantic transitions_ rather than static state components — Bellman
   induces semantic _rewrite_ coordinates.

---

## Evidence vs. Hypotheses

### Mechanically established

- **Transport theorems (Laws 1–4):** Universal symbolic Z3 proofs (UNSAT).
  Every semantic coordinate is transported correctly through transitions.
- **Compiled K₂ witness:** Transport algebra + exhaustive ground audit
  (24/24 match) on witness u₂'. Three-layer verification complete.
- **Separating counterexamples (Γ₀–Γ₇):** Each representation from Γ₀
  through Γ₇ is proved insufficient by an explicit Bellman-separating
  pair. Permanent regressions preserved for Γ₄, Γ₅, Γ₇ (2 separators).
- **Insufficiency of carry-local windows (Theorem 11):** A fixed top-5
  observation window does not determine K₂. Proved by the Γ₇
  counterexample, where sequential pickups expose layers below R₄.
- **Sequential Transport Visibility (Theorem 12):** A piece initially
  below the carry window can affect K₂ when a legal sequence of spreads
  promotes and transports it to a Bellman-relevant destination. Proved
  by explicit witness (13S k2 → BW@14 → 13W k4) and exhaustive SRP₂
  trace showing 47 two-spread paths to cell 9. The mechanism is direct
  physical transport, not indirect legality alteration.
- **Alternating Sequential Transport Visibility (Theorem 13):** A piece
  buried in an initially opponent-controlled stack can affect K₂ when
  the opponent's response promotes the stack into player control and
  the player's continuation transports that piece to a Bellman-relevant
  destination. Proved by 193 explicit separating pairs from adversarial
  construction. ALL 193 reduce to the same mechanism: same-source
  alternating transport (opponent peel → player spread).
- **Insufficiency of player-only SRP (Γ₈ separation):** SRP²_W alone
  does not capture opponent-side transport. The alternating control
  channel (Black peel → White spread) is a genuine distinct causal
  mechanism not subsumed by same-player sequential transport.
- **Insufficiency of piece-centric SRP (Q²_W):** The class-counted
  reachability multiset Q²_W is too coarse — it misses the within-cell
  separator where two pieces have identical marginal reachability sets
  but produce different ownership deltas under ordered spread sequences.
- **Sequential Transport-Rewrite Feedback Law (Theorem 14):** Buried-
  stack influence factors through the family of semantic ownership
  rewrites induced by legal ordered spread sequences, not through raw
  piece identities or depths. Proved by two separating witnesses.
- **STRP²_W non-injectivity:** Demonstrated by synthetic depth-11
  position — swap below the 2-spread horizon produces identical Γ₈*
  with identical K₂.
- **Empirical Γ₈* proponent closure:** 752 genuinely different state
  pairs with identical Γ₈* = (Γ₇, STRP²_W) signature, zero K₂
  separations. First non-trivial empirical closure result.
- **STRP²_BW adequacy (Γ₈ counterexamples):** 10,261/10,261 Γ₈
  separations distinguished by STRP²_BW (100%). The opponent-response
  rewrite profile fully captures the alternating transport channel.
- **Γ₉* non-injectivity:** Cell 5, depth 12, swap [0]↔[1] (WF↔BF at
  bottom) preserves Γ₇, STRP²_W, and STRP²_BW. K₂ identical (both
  False). Confirms Γ₉* is a genuine quotient.
- **Empirical Γ₉* full-branch K₂ closure:** 159 genuinely different
  state pairs with identical Γ₉* signature across 1,320 positions
  (adversarial + corpus), zero K₂ separations. Both same-player and
  opponent-response branches empirically closed.
- **Empirical Γ₉* K₃ closure:** 142 genuinely different Γ₉*-equal
  pairs across 1,044 K₂=False positions (adversarial + corpus), 204
  K₃ evaluations, zero K₃ separations. The same rewrite coordinates
  that close K₂ also close K₃ — no new semantic coordinate was needed
  at the third Krylov level. This is evidence for recursive closure:
  T̄ appears to be well-defined on Γ₉*.
- **Counterexample-guided refinement methodology:** The refinement loop
  mechanically discovers missing coordinates. The predicted order was
  wrong; the data forced the correct order.
- **Γ₉* Transport Theorem:** The complete Γ₉* semantic tuple is preserved
  by a locality-aware semantic transition After⁹. Ground universal-over-
  corpus audit: 332 positions, 17,303 legal actions (both players), zero
  mismatches. Six regression families verify the difficult cases: source
  rewrite, remote STRP dependency, wall-path invalidation, control
  transfer, profile-family conversion, adversarial deep stacks.

### Current research hypotheses

- **Γ₉* formal closure:** The empirical closure conjecture
  Kₙ(s) = K̄ₙ(Γ₉*(s)) is supported by audits at K₂ (159 pairs) and
  K₃ (142 pairs), both with zero separations. Promoting it to a
  theorem requires either exhaustive verification or a structural
  argument.
- **Extension to K₄+:** Whether Γ₉* continues to close at deeper
  Krylov levels. K₃ closure is encouraging but not proof of universal
  recursive closure.
- **Finite horizon-dependent observation:** There may exist a tight
  bound on the stack depth Bellman observes, smaller than the full stack
  but growing with the Bellman level.
- **Multi-source interactions:** STRP covers single-source sequential
  spreads. Cross-source transport chains (spread from A deposits on B,
  then spread from B) may appear at K₃.

---

## The Central Equation

All laws are consequences of one commuting diagram:

```
S ——T——→ S
|         |
Γ         Γ
↓         ↓
Σ ——T̄——→ Σ

Γ ∘ T = T̄ ∘ Γ
```

The existence of the semantic quotient Γ: S → Σ on which the Bellman
transition T descends to an induced map T̄: Σ → Σ is the central
organizing principle. Everything else — transport laws, certificate
rewrites, Skolem factorization, controller extraction — follows from
the universal property of the quotient.

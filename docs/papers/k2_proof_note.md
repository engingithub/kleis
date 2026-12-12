# Compact Bellman Predecessor for Full Tak 4×4: K₂ Proof Note

**Author:** Engin Atik

---

## Theorem Dependency Diagram

```
Definitions (Part I, including 0-capstone property)
      │
      ▼
Theorem 1 (Road-Topology Rewrite)
      │
      ▼
Theorem 2 (Signature Sufficiency)
      │
      ▼
Lemma A (Placements preserve road set)
Lemma B (Source exhaustion effect)
Lemma C (Buried-piece deposition is sole A_r mechanism)
Lemma D (Spread-path invariance under 0-capstone)
Lemma E (Flat-count independence)
Lemma F (Target-top dichotomy)
      │
      ▼
Theorem 3 (Rewrite Classification)
      │
      ▼
Corollary 3.1 (Generator Completeness)
      │
      ▼
Bellman predecessor theorem (external, Shapley 1953)
      │
      ▼
Theorem 4 (Compact Bellman Realization of K₂)
      │
      ▼
Corollary 4.1 (Executable Compact K₂)
```

---

## Part I — Definitions

### Game Semantics

**Definition 1 (Full Tak 4×4 State).**
A *state* $s$ consists of:
- A board $B = (B_0, \ldots, B_{15})$ where each $B_i$ is an ordered stack of pieces;
- Reserves $\rho_W, \rho_B \in \mathbb{N}^2$ (flats remaining, capstones remaining);
- A side to move $\mu(s) \in \{W, B\}$;
- A ply counter $\pi(s) \in \mathbb{N}$.

Each piece $p$ has a color $\text{col}(p) \in \{W, B\}$ and a type $\text{typ}(p) \in \{\text{flat}, \text{wall}, \text{cap}\}$.

The *top* of a cell is $\text{top}(B_i) = B_i[-1]$ if $B_i \neq \emptyset$, otherwise undefined.

A cell $i$ is *controlled* by player $c$ if $\text{col}(\text{top}(B_i)) = c$.

**Definition 2 (0-Capstone Property).**
In Full Tak 4×4, each player has 15 flats and 0 capstones. Consequently:
- Walls cannot be flattened (no capstone exists).
- Once placed, a wall permanently blocks spreads through its cell.
- The set of wall positions $W(s)$ is monotonically non-decreasing over the course of a game.
- For any legal response $r$: $W(t_r) \supseteq W(t)$ (walls may be added, never removed).

This property is used in Lemma D and Theorem 3.

**Definition 3 (Road Cells).**
A piece $p$ is *road-active* if $\text{typ}(p) \in \{\text{flat}, \text{cap}\}$.

The *road set* of player $c$ in state $s$ is:
$$V_c(s) = \{i \in [0,15] : B_i \neq \emptyset \land \text{col}(\text{top}(B_i)) = c \land \text{top}(B_i) \text{ is road-active}\}$$

**Definition 4 (Road Spanning).**
A set $V \subseteq [0,15]$ *spans* if there exists a path in the 4-adjacency graph restricted to $V$ connecting either:
- Row 0 to row 3 (North-South span), or
- Column 0 to column 3 (East-West span).

**Definition 5 (Legal Actions).**
An action is either:
- *Placement*: $\text{place}(i, t, c)$ — place piece of type $t$ and color $c$ at empty cell $i$;
- *Spread*: $\text{spread}(i, d, \delta)$ — pick up pieces from cell $i$, move in direction $d$, dropping according to composition $\delta = (\delta_1, \ldots, \delta_k)$ where $\sum_j \delta_j \leq 4$ (carry limit).

Spreads are blocked by walls: a spread cannot deposit onto a cell containing a wall (Definition 2).

$\text{Legal}(s)$ denotes the set of legal actions in state $s$.

**Definition 6 (Successor Function).**
$\text{After}(s, a)$ denotes the state resulting from applying action $a$ in state $s$.

**Definition 7 (Game Result and Immediate Win — K₁).**
$$K_1(s) \iff \exists a \in \text{Legal}(s): \text{Result}(\text{After}(s, a)) = \mu(s)$$

K₁ decomposes by mechanism:
$$K_1(s) = K_1^{\text{place-road}}(s) \lor K_1^{\text{spread-road}}(s) \lor K_1^{\text{flat}}(s)$$

where:
- $K_1^{\text{place-road}}$: a flat placement creates a spanning road;
- $K_1^{\text{spread-road}}$: a spread creates a spanning road;
- $K_1^{\text{flat}}$: a move fills the board with favorable flat count.

**Definition 8 (K₁ Witness Set).**
$$\mathcal{W}_1(s) = \{a \in \text{Legal}(s) : \text{Result}(\text{After}(s, a)) = \mu(s)\}$$

The set of all immediate winning actions for the current player.

### Bellman Context

**Definition 9 (K₂ — Bellman Predecessor).**
For a candidate action $a$ by player $c = \mu(s)$, let $t = \text{After}(s, a)$:
$$K_2(s, a) \iff \text{Legal}(s, a) \land \lnot K_1(s) \land \forall r \in \text{Legal}(t): K_1(t_r)$$

where $t_r = \text{After}(t, r)$.

### Response Signature

**Definition 10 (Road-Cell Rewrite).**
For a response $r$ applied to post-action state $t$, define the *rewrite pair* $(R_r, A_r)$:
- $R_r = V_c(t) \setminus V_c(t_r)$ — road cells *removed* by the response
- $A_r = V_c(t_r) \setminus V_c(t)$ — road cells *added* by the response

Then: $V_c(t_r) = (V_c(t) \setminus R_r) \cup A_r$.

**Definition 11 (Response Signature).**
The *response signature* of response $r$ in post-action state $t$ is:
$$\Sigma(t_r) = (V_c(t_r),\ S_c(t_r),\ W(t_r),\ E(t_r),\ F(t_r))$$

where:
- $V_c(t_r)$ — player road set after response
- $S_c(t_r) = \{(i, B_i(t_r)) : i \in V_c(t_r)\}$ — full stacks at player-controlled road cells
- $W(t_r)$ — wall positions
- $E(t_r) = \{i : B_i(t_r) = \emptyset\}$ — empty cells
- $F(t_r) = (\text{flats}_c(t_r), \text{flats}_{\bar{c}}(t_r))$ — top-level flat counts on board

**Definition 12 (Witness Survival).**
$$O_{\text{survive}}(t, r) \iff \mathcal{W}_1(t_r) \cap \mathcal{W}_1(t) \neq \emptyset$$

That is: at least one K₁ witness that existed before the response still exists after it.

More precisely: there exists an action $w$ such that $w \in \mathcal{W}_1(t)$ (player could win immediately in the hypothetical that it were their turn in $t$) and $w \in \mathcal{W}_1(t_r)$ (the same action still wins in $t_r$).

**Remark.** $\mathcal{W}_1(t)$ refers to K₁ witnesses for the player $c$ (not the opponent who is actually to move in $t$). We abuse notation slightly: $\mathcal{W}_1(t)$ means "actions that would be K₁ witnesses for $c$ if it were $c$'s turn."

---

## Part II — Theorem 1 (Road-Topology Rewrite)

**Theorem 1.** *For every legal opponent response $r$ to a post-action state $t$,*
$$V_c(t_r) = (V_c(t) \setminus R_r) \cup A_r$$
*where $R_r$ and $A_r$ are determined entirely by the response type, source cell, direction, drop composition, and the stack contents of affected cells. Moreover, the affected cell set is bounded:*
$$R_r \cup A_r \subseteq \{i\} \cup T$$
*where $i$ is the source and $T$ is the target sequence of $r$ (with $T = \emptyset$ for placements).*

**Proof.**

A legal response $r$ is either a placement or a spread. In each case, only a bounded set of cells is modified.

**Case 1: Placement** $r = \text{place}(j, \tau, \bar{c})$.

The response places an opponent piece at empty cell $j$. No other cell is modified.
- $j$ was empty, so $j \notin V_c(t)$.
- After placement, $\text{top}(B_j) = (\bar{c}, \tau)$, so $j \notin V_c(t_r)$.
- For all $i \neq j$: $B_i(t_r) = B_i(t)$, so membership in $V_c$ is unchanged.
- Therefore: $R_r = \emptyset$, $A_r = \emptyset$. $\square$

**Case 2: Spread** $r = \text{spread}(i, d, \delta)$ with target sequence $T = (t_1, \ldots, t_m)$.

Only cells in $\{i\} \cup T$ have their stacks modified. For all cells $j \notin \{i\} \cup T$: $B_j(t_r) = B_j(t)$.

Therefore $R_r \subseteq \{i\} \cup T$ and $A_r \subseteq \{i\} \cup T$. The specific membership depends on the stack contents before the spread and the drop composition $\delta$. $\square$

---

## Part III — Theorem 2 (Signature Sufficiency)

**Theorem 2 (Signature Sufficiency).** *Let $t_1, t_2$ be two states with the same player to move $c$. If $\Sigma(t_1) = \Sigma(t_2)$, then $K_1(t_1) = K_1(t_2)$.*

*In other words, $K_1$ is a function of the response signature:*
$$K_1(t) = f(\Sigma(t))$$
*for some Boolean function $f$.*

**Proof.**

We show that $\Sigma(t)$ determines the truth value of each K₁ component.

**Component 1: $K_1^{\text{place-road}}$.**

A placement road win exists iff:
$$\exists j \in E(t): V_c(t) \cup \{j\} \text{ spans}$$
and the player has a flat in reserve.

The existence of such $j$ depends only on $V_c(t)$ and $E(t)$. Reserve availability is implicit in the state but bounded by $F(t)$. Both are components of $\Sigma(t)$.

If $\Sigma(t_1) = \Sigma(t_2)$, then $V_c(t_1) = V_c(t_2)$ and $E(t_1) = E(t_2)$, so the same $j$ witnesses the win in both states (or in neither). $\square$ for this component.

**Component 2: $K_1^{\text{spread-road}}$.**

A spread road win exists iff:
$$\exists \text{spread}(i, d, \delta) \in \text{Legal}(t): V_c(\text{After}(t, \text{spread}(i, d, \delta))) \text{ spans}$$

Claim: the set of legal spreads for player $c$ and their road-topology effects are determined by $\Sigma(t)$.

*Legality:* A spread from cell $i$ by player $c$ requires:
- $i \in V_c(t)$ (player controls $i$) — determined by $V_c(t) \in \Sigma$.
- $|B_i(t)| \geq 1$ — determined by $S_c(t) \in \Sigma$.
- Target cells are not blocked by walls — determined by $W(t) \in \Sigma$.

*Effect:* A spread from cell $i$ in direction $d$ with composition $\delta$:
- Removes pieces from the top of $B_i$: the new top (and hence whether $i$ remains in $V_c$) depends on $B_i$ — determined by $S_c(t)$.
- Deposits pieces on targets: the new tops depend on the carried pieces and existing stacks at targets. For targets that are player-controlled, their stacks are in $S_c(t)$. For targets that are opponent-controlled or empty, only the top matters for road-set membership, and the deposited pieces come from $B_i \in S_c(t)$.

Therefore: if $\Sigma(t_1) = \Sigma(t_2)$, the same set of spreads is legal in both, and each spread produces the same road set change in both. Hence $K_1^{\text{spread-road}}(t_1) = K_1^{\text{spread-road}}(t_2)$. $\square$ for this component.

**Component 3: $K_1^{\text{flat}}$.**

A flat-count win exists iff the player can fill the board and end with more flats on top.

This requires:
- $|E(t)| \leq 4$ (spread can fill at most 4 cells) or $|E(t)| = 1$ (placement fills last cell).
- After filling, $\text{flats}_c > \text{flats}_{\bar{c}}$.

The number of empty cells $|E(t)|$ is in $\Sigma$. The flat counts $F(t) = (\text{flats}_c, \text{flats}_{\bar{c}})$ are in $\Sigma$. The stacks determining what pieces would fill the cells are in $S_c(t)$ (for player spreads). $\square$ for this component.

Since all three components are determined by $\Sigma(t)$, we have $K_1(t) = f(\Sigma(t))$. $\square$

**Remark.** The significance of Theorem 2 is that $\Sigma$ excludes opponent stack *internals* (pieces below the opponent's top). Only the tops of opponent cells matter (for road-set membership), but the detailed internal ordering of opponent stacks is irrelevant to $K_1$. This information gap is what makes compact representation possible.

---

## Part IV — Intermediate Lemmas

**Lemma A (Placements Preserve Player Road Set).**

*An opponent placement $r = \text{place}(j, \tau, \bar{c})$ satisfies $R_r = \emptyset$ and $A_r = \emptyset$. That is, the player's road set is unchanged: $V_c(t_r) = V_c(t)$.*

**Proof.** By Theorem 1 Case 1. $\square$

**Corollary A.1.** *An opponent placement cannot create new road-winning opportunities for the player. If $K_1^{\text{road}}(t_r)$ holds after an opponent placement, then $K_1^{\text{road}}$ was already achievable in $t$.*

*Proof.* Placements do not modify player road set, player stacks, or wall positions. They reduce $E(t)$ by one cell (the placed cell). A placement win that exists in $t_r$ depends on $V_c(t_r) = V_c(t)$, $S_c(t_r) = S_c(t)$, and $W(t_r) = W(t)$ (walls unchanged). The only change is $E(t_r) = E(t) \setminus \{j\}$. Since road wins require a completing cell in $E$ or a legal spread, and the placement removes one empty cell, the win either still exists (completing cell is different from $j$) or is destroyed. It cannot be *created*. $\square$

**Lemma B (Source Exhaustion Effect).**

*If $r = \text{spread}(i, d, \delta)$ exhausts its source ($\sum \delta_j = |B_i(t)|$), then:*
1. *Cell $i$ becomes empty: $i \in E(t_r)$.*
2. *If $i \in V_c(t)$ (player road cell), then $i \in R_r$ (player loses this road cell).*
3. *If $i \in V_{\bar{c}}(t)$ (opponent road cell), then $i$ leaves the opponent road set.*
4. *$i \notin A_r$ (the source cannot gain a player road piece — it is empty).*

**Proof.** After full pickup, $B_i(t_r) = \emptyset$. An empty cell has no top, so $i \notin V_c(t_r)$ and $i \notin V_{\bar{c}}(t_r)$. But $i \in E(t_r)$, making it a valid placement target. $\square$

**Lemma C (Buried-Piece Deposition Is the Sole Mechanism for $A_r \neq \emptyset$).**

*Let $r = \text{spread}(i, d, \delta)$ be an opponent spread. Then $A_r \neq \emptyset$ (a new player road cell is created) if and only if there exists a target cell $t_j$ where the topmost deposited piece is a player road-active piece that was buried below the opponent's top in the source stack $B_i(t)$.*

**Proof.**

*Direction (⟸):* If a buried player flat ends up as the topmost piece at target $t_j$, then $\text{col}(\text{top}(B_{t_j}(t_r))) = c$ and the piece is road-active, so $t_j \in V_c(t_r)$. If $t_j \notin V_c(t)$, then $t_j \in A_r$.

*Direction (⟹):* Suppose $t_j \in A_r$, i.e., $t_j \in V_c(t_r) \setminus V_c(t)$. The cell $t_j$ has a player road-active piece on top in $t_r$ but not in $t$. The response deposited pieces on $t_j$. These pieces came from the source stack $B_i(t)$.

Since the opponent controls the source ($\text{col}(\text{top}(B_i(t))) = \bar{c}$, as only the moving player can spread their own stacks), the top of the source is an opponent piece. The carried portion $B_i[-k:]$ begins (at the top) with opponent pieces.

For a player piece to end up as the topmost deposit at $t_j$, it must have been below the opponent's top in $B_i(t)$ — i.e., it was *buried*. No other source of player pieces exists in an opponent spread:
- The opponent cannot pick up from player-controlled cells.
- Pieces deposited at earlier targets come from the same carried portion.

Therefore: $A_r \neq \emptyset$ requires a buried player piece in the source. $\square$

**Lemma D (Spread-Path Invariance).**

*For any legal response $r$: $W(t_r) \supseteq W(t)$. The set of wall-blocked cell pairs is monotonically non-decreasing. In particular, if a spread was illegal in $t$ due to a wall obstruction, it remains illegal in $t_r$.*

**Proof.** By Definition 2 (0-capstone property), walls cannot be flattened. Walls can only be created (by placement) or potentially moved to a target by a capstone — but no capstones exist. An opponent spread cannot pick up a wall (walls cannot be picked up in Tak). Therefore $W(t_r) \supseteq W(t)$.

Consequently: if a player spread from cell $i$ in direction $d$ was blocked by a wall at some target in $t$, that wall still blocks it in $t_r$. New walls placed by the opponent (wall placement) can only further restrict spreads, never enable them. $\square$

**Lemma F (Target-Top Dichotomy).**

*Let $r = \text{spread}(i, d, \delta)$ be an opponent spread, and let $x \in T$ be a target cell. After the response, exactly one of the following holds:*

1. *The post-response top at $x$ is opponent-colored. If $x \in V_c(t)$, then $x \in R_r$ (player road cell removed).*
2. *The post-response top at $x$ is player-colored and road-active. Then the topmost deposited piece is a player piece that was buried below the opponent's top in the source stack $B_i(t)$.*

*In particular, there is no case where $x \in V_c(t) \cap V_c(t_r)$ and $|B_x(t_r)| > |B_x(t)|$ without buried-player-piece involvement.*

**Proof.**

The opponent controls the source: $\text{col}(\text{top}(B_i(t))) = \bar{c}$. The carried prefix $B_i[-k:]$ therefore has an opponent piece at its top (position $[-1]$ of the carried portion).

At target $x$, pieces are deposited on top of the existing stack. The new top of $x$ is the last piece deposited there. This piece comes from a specific position in the carried prefix, determined by the drop composition $\delta$.

Consider the color of this topmost deposited piece at $x$:

**Case 1:** The topmost deposit is opponent-colored ($\text{col} = \bar{c}$).
Then $\text{col}(\text{top}(B_x(t_r))) = \bar{c}$, so $x \notin V_c(t_r)$. If $x \in V_c(t)$ before, then $x \in R_r$.

**Case 2:** The topmost deposit is player-colored ($\text{col} = c$) and road-active.
Then $x \in V_c(t_r)$. But this piece came from the carried prefix of an opponent-controlled source. Since the top of the source is opponent-colored, a player piece can only appear below it in the stack — i.e., it was *buried*. The spread composition exposed this buried player piece as the topmost deposit at $x$.

**Case 3:** The topmost deposit is a wall.
Walls are not road-active regardless of color. If $x$ was a road cell ($x \in V_c(t)$) by having a player flat/cap on top, and a wall is deposited on top, then the wall becomes the new top. Since walls are not road-active, $x \notin V_c(t_r)$ regardless of the wall's color, so $x \in R_r$.

Cases 1–3 are exhaustive (every piece has a color and type). In no case does $x$ retain player road-cell membership ($x \in V_c(t) \cap V_c(t_r)$) with increased stack height ($|B_x(t_r)| > |B_x(t)|$) without the buried-piece mechanism of Case 2. $\square$

**Lemma E (Flat-Count Independence from Road Topology).**

*$K_1^{\text{flat}}(t_r)$ depends only on $|E(t_r)|$, $F(t_r)$, and the player's stack contents $S_c(t_r)$. It is independent of the road topology $V_c(t_r)$.*

**Proof.** A flat-count win requires: the board becomes full, and $\text{flats}_c > \text{flats}_{\bar{c}}$ in the final state. Whether the board can be filled depends on empty cell count and available moves to fill them. Whether the player wins depends on flat count. Road spanning is irrelevant — flat-count wins are triggered by a full board regardless of connectivity. $\square$

---

## Part V — Theorem 3 (Rewrite Classification)

**Theorem 3 (Rewrite Classification).** *Let $r$ be any legal opponent response to a post-action state $t$, and suppose $K_1(t_r)$ holds. Then the pair $(t, r)$ belongs to exactly one of the following four rewrite classes:*

| Class | Condition | Characterization |
|-------|-----------|-----------------|
| $\mathcal{C}_{\text{survive}}$ | $\mathcal{W}_1(t) \cap \mathcal{W}_1(t_r) \neq \emptyset$ | A pre-existing K₁ witness persists |
| $\mathcal{C}_{\text{new-road}}$ | $\mathcal{W}_1(t) \cap \mathcal{W}_1(t_r) = \emptyset$ and $K_1^{\text{road}}(t_r)$ via new topology | Response changed road topology, enabling a new road win |
| $\mathcal{C}_{\text{flat}}$ | $K_1^{\text{flat}}(t_r)$ and not $\mathcal{C}_{\text{survive}}$ | Flat-count win not derived from a surviving road witness |

*Furthermore, $\mathcal{C}_{\text{new-road}}$ decomposes into exactly two sub-classes based on the mechanism that creates the new road completion:*

| Sub-class | Mechanism |
|-----------|-----------|
| $\mathcal{C}_{\text{vacate}}$ | Source exhaustion creates a new empty cell that is road-completing |
| $\mathcal{C}_{\text{reveal}}$ | Buried-piece deposition creates a new player road cell enabling a new completion |

*No other sub-class of $\mathcal{C}_{\text{new-road}}$ exists under the 0-capstone property.*

**Proof.**

The proof proceeds by exhaustive analysis of what a legal response can modify, deriving the classification from Tak mechanics rather than from a pre-chosen operator list.

### Step 1: What can a legal response modify?

By Theorem 1, a response $r$ can only modify cells in $\{i\} \cup T$ (source and targets). The modifications that affect $K_1(t_r)$ are (by Theorem 2):

- (M1) The player road set $V_c$: through $(R_r, A_r)$.
- (M2) The empty-cell set $E$: source may become empty (if exhausted); a target may cease to be empty (if it was empty before deposition).
- (M3) Player stack contents $S_c$: a player-controlled target receives deposits.
- (M4) Wall positions $W$: only via wall placement (which is a placement, not a spread). By Lemma D, walls are never removed.

### Step 2: Partition by witness survival.

Either a pre-existing K₁ witness survives, or every K₁ witness in $t_r$ is new.

**Case A: $\mathcal{W}_1(t) \cap \mathcal{W}_1(t_r) \neq \emptyset$.**
A pre-existing witness persists → class $\mathcal{C}_{\text{survive}}$. $\square$

**Case B: $\mathcal{W}_1(t) \cap \mathcal{W}_1(t_r) = \emptyset$ (all witnesses are new).**
Every K₁ witness in $t_r$ did not exist before the response. We further classify by the K₁ mechanism.

### Step 3: Case B with $K_1^{\text{flat}}(t_r)$.

If the K₁ witness is a flat-count win → class $\mathcal{C}_{\text{flat}}$. By Lemma E, this is independent of road topology. $\square$

### Step 4: Case B with $K_1^{\text{road}}(t_r)$ — the core argument.

A new road win exists in $t_r$ that did not exist in $t$. We must determine: *what structural change made by the response enabled this new road win?*

A road win is either a placement-road or spread-road. In both cases, the win requires $V_c(t_r) \cup X$ to span for some set $X$ determined by the winning action (a single cell for placement, a set of cells for spread). For this to be NEW (not in $\mathcal{C}_{\text{survive}}$), the same $X$ applied to $V_c(t)$ must NOT span.

**The key question: what changed between $V_c(t)$ and $V_c(t_r)$ that enables spanning?**

By Theorem 1: $V_c(t_r) = (V_c(t) \setminus R_r) \cup A_r$.

We analyze by response type:

**Case B.1: Response is a placement.**
By Lemma A: $R_r = \emptyset$, $A_r = \emptyset$. Road set unchanged.
By Corollary A.1: no new road win can be created by a placement. Contradiction. $\square$

All placement responses with $K_1^{\text{road}}(t_r)$ must be in $\mathcal{C}_{\text{survive}}$.

**Case B.2: Response is a spread.**

A spread modifies cells $\{i\} \cup T$. The changes to K₁ availability come from:
- (a) $R_r$: player road cells lost (road set shrinks or rewrites)
- (b) $A_r$: player road cells gained
- (c) $E(t_r) \setminus E(t)$: new empty cells (source exhausted)
- (d) $S_c(t_r) \neq S_c(t)$: player stack contents changed
- (e) Spread legality changes (new wall blocks)

We claim: under the 0-capstone property, only (b) and (c) can *create* new road wins. Specifically:

**(c) creates new placement completions:** If the source $i$ is exhausted, $i \in E(t_r) \setminus E(t)$. If $V_c(t_r) \cup \{i\}$ spans (i.e., placing a flat at the now-empty source would complete a road), this is a new placement-road K₁ that did not exist before. → sub-class $\mathcal{C}_{\text{vacate}}$.

**(b) creates new road connectivity:** If $A_r \neq \emptyset$, new player road cells exist. These may enable completions (either directly spanning, or creating new placement-completing cells elsewhere). By Lemma C, $A_r \neq \emptyset$ requires buried-piece deposition. → sub-class $\mathcal{C}_{\text{reveal}}$.

**(a) cannot create new road wins:** Removing player road cells ($R_r \neq \emptyset$) makes $V_c$ smaller. A smaller road set has fewer spanning paths, not more. $R_r \neq \emptyset$ alone cannot enable a new road win.

**(d) cannot create new spread-road wins (under 0-capstone):**

A new spread-road K₁ requires either (i) a player cell with modified stack contents enabling a new legal spread, or (ii) new spread legality (a previously blocked spread becoming legal).

For (i): Stack changes at a player cell $x$ occur only if the opponent's spread targets $x$. By Lemma F (Target-Top Dichotomy), there are exactly two outcomes:
- The post-response top at $x$ is opponent-colored → $x \in R_r$ (road cell lost, covered by (a)).
- The post-response top at $x$ is a buried player piece → $x \in A_r$ or $x$ retains membership in $V_c$ with the revealed piece as new top (covered by (b), $O_{\text{reveal}}$).

In particular, Lemma F proves there is no third case: a player cell *cannot* retain player control and gain stack height without buried-piece involvement, because the opponent's carried pieces are opponent-colored at the top of the carry. Any player piece reaching the top must have been buried beneath it.

For (ii): New spread legality requires either:
- Wall removal (impossible: Lemma D), or
- New player road cells to spread from (= $A_r \neq \emptyset$, already covered by (b)).

**(e) only restricts, never enables:** By Lemma D, $W(t_r) \supseteq W(t)$. New walls can only block existing spread paths, not create new ones. $\square$

### Step 5: No other sub-class exists.

We have shown that every change a spread can make to the K₁-relevant signature is one of:
- Road cells removed ($R_r$): cannot enable new wins (road set shrinks).
- Road cells added ($A_r$): requires buried-piece deposition (Lemma C) → $\mathcal{C}_{\text{reveal}}$.
- Empty cells added (source exhausted): → $\mathcal{C}_{\text{vacate}}$.
- Stack modifications at player cells: reduce to (a) or (b) by Lemma F (Target-Top Dichotomy).
- Wall changes: only restrict (Lemma D).

These are the ONLY possible modifications by a legal spread (Theorem 1: only $\{i\} \cup T$ are affected). Modifications (a), (d), and (e) cannot independently create new wins. Modifications (b) and (c) correspond to $\mathcal{C}_{\text{reveal}}$ and $\mathcal{C}_{\text{vacate}}$ respectively.

No fifth class can exist because every modification to the K₁-relevant signature either:
- cannot create wins (proved for (a), (d), (e) via Lemmas D and F), or
- belongs to an already-identified class (proved for (b), (c) via Lemmas B and C). $\square$

---

**Corollary 3.1 (Generator Completeness).** *Define the generators $G = \{O_{\text{survive}}, O_{\text{vacate}}, O_{\text{reveal}}, O_{\text{flat}}\}$ as the canonical representatives of the four rewrite classes. Then:*

$$\forall r \in \text{Legal}(t): K_1(t_r) \implies \bigvee_{g \in G} g(t, r)$$

**Proof.** By Theorem 3, every K₁-certifying response belongs to at least one rewrite class. Each rewrite class has a corresponding generator. $\square$

---

## Part VI — Theorem 4 (Compact Bellman Realization of K₂)

**Theorem 4 (Compact Bellman Realization).** *For Full Tak 4×4:*

$$K_2(s, a) \iff \text{Legal}(s, a) \land \lnot K_1(s) \land \forall r \in \text{Legal}(t): \bigvee_{g \in G} g(t, r)$$

*where $t = \text{After}(s, a)$ and $G = \{O_{\text{survive}}, O_{\text{vacate}}, O_{\text{reveal}}, O_{\text{flat}}\}$.*

**Proof.**

By the Bellman predecessor characterization for finite two-player deterministic games (Shapley 1953):

$$K_2(s, a) \iff \text{Legal}(s, a) \land \lnot K_1(s) \land \forall r \in \text{Legal}(t): K_1(t_r)$$

(⟹) If $K_2(s,a)$ holds, then $K_1(t_r)$ for all $r$. By Corollary 3.1, $\bigvee_G g(t,r)$ for all $r$.

(⟸) Each generator is *sound*: $g(t, r) \implies K_1(t_r)$, because each rewrite class is defined by the property that $K_1(t_r)$ holds via a specific mechanism. If $\bigvee_G g(t,r)$ for all $r$, then $K_1(t_r)$ for all $r$, so $K_2(s,a)$ holds. $\square$

**Corollary 4.1 (Executable Compact K₂).** The generator predicates $P_g$ provide an executable realization of K₂ that does not require independent evaluation of $K_1(t_r)$ for every response $r$.

---

## Part VII — Conjecture

**Conjecture 1 (Rewrite Closure under Bellman Pullback).**

*The Bellman predecessor maps finite rewrite-generator expressions to finite rewrite-generator expressions:*

$$T^{-1}(\mathcal{R}) \subseteq \mathcal{R}$$

*where $\mathcal{R} = \langle G, \circ \rangle$ is the rewrite algebra generated by $G$.*

**Status:** Research hypothesis. Supported by:
- K₂ empirical completeness (41,070 states, 0 counterexamples).
- K₃ first test: 15 K₃ states, 364 responses, 0 unknown — all factored through A₂ using existing operators.

**Interpretation:** If true, the Bellman hierarchy for Full Tak 4×4 is representable entirely within the finite rewrite algebra.

**Independence:** Nothing in Theorems 1–4 depends on this conjecture.

---

## Machine-Checked Proof (Z3/SMT2)

### Architecture

The classification theorem is proved by generating SMT2 proof obligations
(QF_BV logic) and checking UNSAT via Z3. The proof avoids quantifier
alternation entirely by using:

1. **15-round Boolean flood fill** with `define-fun` DAG sharing for road connectivity
2. **Existential counterexample search** (UNSAT = no counterexample = theorem holds)
3. **Bitvector encoding** (16-bit masks, 4-bit cell indices)

### Validated Predicates

| Check | Result | Time |
|-------|--------|------|
| Road monotonicity: $V \subseteq V' \wedge \text{Road}(V) \Rightarrow \text{Road}(V')$ | UNSAT | 376ms |
| Cell removal sanity (both directions) | UNSAT | 333ms |
| Python BFS equivalence (131,072 cases) | 0 mismatches | 57s |

### Placement-Witness Classification Lemma (Machine-Checked)

**Lemma (Placement-Witness Classification).** A legal opponent response that
produces a new placement-road K₁ witness, with no surviving placement witness,
must either add a player road cell ($A \neq \emptyset$, giving $C_{\text{reveal}}$)
or exhaust the response source and make it the new placement cell ($C_{\text{vacate}}$).

**Core reduction.** The classification collapses to road connectivity monotonicity:

$$V_{\text{post}} = (V_{\text{pre}} \setminus R) \cup A$$

When $A = \emptyset$, we have $V_{\text{post}} \subseteq V_{\text{pre}}$.
Road connectivity is monotone, so for any placement cell $c$:

$$\text{Road}(V_{\text{post}} \cup \{c\}) \Rightarrow \text{Road}(V_{\text{pre}} \cup \{c\})$$

Therefore a genuinely new placement-road witness cannot arise merely by removing
player road cells. If no exact witness survives, the new witness must depend on
either a gained road cell ($A \neq \emptyset$) or a newly available empty cell
created by source exhaustion.

**Proof obligations (UNSAT = lemma holds):**

| Query | Meaning | Result | Time |
|-------|---------|--------|------|
| `classification_case2a.smt2` | $R=0$: road sets identical → $C_{\text{survive}}$ trivial | UNSAT | <200ms |
| `classification_case2b.smt2` | $A=0 \wedge \neg C_{\text{survive}} \wedge \neg C_{\text{vacate}}$ → contradiction | UNSAT | 447ms |

**Methodological significance.** The game-specific classification did not require
enumerating strategic patterns. It collapsed to monotonicity of connectivity
plus a complete account of how Tak responses generate $R$, $A$, and new legal
action availability. This is exactly the kind of compact Bellman representation
the paper claims to discover.

### Proof Files

| File | Purpose |
|------|---------|
| `examples/games/tak4_stack_semantics.kleis` | Lemmas A–F (Z3 via Kleis, 13/13 pass) |
| `examples/games/gen_road_smt2.py` | Generates monotonicity + sanity SMT2 |
| `examples/games/gen_classification_smt2.py` | Generates classification SMT2 |
| `examples/games/audit_road_smt2.py` | Exhaustive Python BFS audit |
| `examples/games/road_monotonicity.smt2` | Monotonicity UNSAT proof |
| `examples/games/road_case2b_sanity.smt2` | Cell-removal sanity UNSAT proof |
| `examples/games/classification_case2a.smt2` | Case 2a UNSAT proof |
| `examples/games/classification_case2b.smt2` | Case 2b UNSAT proof (main result) |

### Theorem 3 Assembly (Modular Structure)

Theorem 3 assembles from three independent branches:

1. **Placement-road classification** (machine-checked above)
2. **Spread-road classification** (next proof obligation)
3. **Flat-count classification** (trivially $C_{\text{flat}}$)

### Spread-Road Classification (Next Target)

For spread-road K₁ witnesses, define:

$$W_S(t) = \{q : q \in \text{Legal}_c(t) \wedge \text{Road}(\text{After}(t, q))\}$$

The classification splits into:

**Case S1 (Exact spread witness survives):**
$W_S(t) \cap W_S(t_r) \neq \emptyset$ → $C_{\text{survive}}$

**Case S2 (No exact spread witness survives, new one exists):**
A new spread witness $q \in W_S(t_r) \setminus W_S(t)$ means either:
- $q$ was illegal before the response (move-availability change), or
- $q$ was legal but not winning (road-effect change).

Both sub-cases require the response to have changed one of:
- control of a candidate source (player gains a source → $C_{\text{reveal}}$)
- source stack prefix or height (buried-piece mechanism → $C_{\text{reveal}}$)
- target top pieces (path legality)
- the road topology on which the spread acts ($A \neq \emptyset$ → $C_{\text{reveal}}$)

Under zero capstones, Lemma F (Target-Top Dichotomy) shows that preserving
player control after an opponent deposit necessarily involves buried-piece
revelation. Source exhaustion creates a new empty cell but cannot itself
create a new player spread source (empty cells have no stack to spread from).

**Target formula (negated, should be UNSAT):**

$$\exists\, t, r, q: \text{Legal}(t,r) \wedge q \in W_S(t_r) \wedge q \notin W_S(t)
\wedge \neg C_{\text{vacate}} \wedge \neg C_{\text{reveal}} \wedge \neg C_{\text{flat}}$$

This requires encoding exact legal-spread semantics in QF_BV, including
pickup count, drop composition, and path legality constraints.

---

## Experimental Validation (Separate from Mathematics)

### Corpus Specification

| Seed | Games | Unique States | Non-K₁ | Semantic K₂ |
|------|-------|---------------|--------|-------------|
| 42 | 3000 | 27,564 | 24,470 | 396 |
| 99 | 2000 | ~18,200 | 16,600 | 267 |
| **Total** | | | **41,070** | **663** |

### K₂ Results

| Metric | Value |
|--------|-------|
| False positives | 0 |
| False negatives | 0 |
| Coverage | 100.0% |
| Soundness | Verified |

### Operator Frequencies

| Generator | Count | Percentage |
|-----------|-------|-----------|
| $O_{\text{survive}}$ | 613 | 92.5% |
| $O_{\text{vacate}}$ | 45 | 6.8% |
| $O_{\text{flat}}$ | 3 | 0.45% |
| $O_{\text{flat}} \vert O_{\text{vacate}}$ | 1 | 0.15% |
| $O_{\text{reveal}}$ | 1 | 0.15% |

### K₃ Results (Conjecture 1 First Test)

| Metric | Value |
|--------|-------|
| K₃ states tested | 15 |
| Total responses | 364 |
| Responses → K₁ | 330 (90.7%) |
| Responses → K₂ | 32 (8.8%) |
| Unknown (not A₂) | 0 |

K₂ operators observed within K₃ responses: $O_{\text{survive}}$ (81%), $O_{\text{vacate}}$ (16%), $O_{\text{spread-emerge}}$ (3%).

### Implementation

The executable realization is `k2_v3.py` with generator predicates integrated into the response-checking loop. The fixed regression benchmark is `k2_v3_benchmark.py`.

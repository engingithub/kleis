#import "@preview/lilaq:0.5.0" as lq
#set page(
  paper: "us-letter",
  margin: (top: 1in, bottom: 1in, left: 1in, right: 1in),
  numbering: "1",
  header: align(right)[_Preprint_],
)
#set text(
  font: "New Computer Modern",
  size: 11pt,
  lang: "en",
)
#set par(
  justify: true,
  leading: 0.65em,
  first-line-indent: 1em,
)

// No indent after headings
#show heading: it => {
  it
  par(text(size: 0pt, ""))
}
#set heading(numbering: "1.1")

// Section headings (level 1)
#show heading.where(level: 1): it => {
  v(1em)
  text(size: 12pt, weight: "bold")[#counter(heading).display() #it.body]
  v(0.5em)
}

// Subsection headings (level 2)
#show heading.where(level: 2): it => {
  v(0.8em)
  text(size: 11pt, weight: "bold")[#counter(heading).display() #it.body]
  v(0.4em)
}

// Subsubsection headings (level 3)
#show heading.where(level: 3): it => {
  v(0.6em)
  text(size: 10pt, weight: "bold", style: "italic")[#counter(heading).display() #it.body]
  v(0.3em)
}
#set figure(placement: auto)
#show figure.caption: it => {
  text(size: 9pt)[#it]
}
#show link: it => text(fill: blue.darken(20%))[#underline[#it]]


#align(center)[
  #text(size: 17pt, weight: "bold")[Bellman Pre-Image Iteration over Quantified Bitvectors: Solving Tic-Tac-Toe via Direct K-Shell Computation]
  
  #v(1em)
  
  Engin Atik#super[1]
  
  #v(0.5em)
  
  #super[1]Kleis Research, https://kleis.io
]

#v(1em)

#align(center)[
  #rect(width: 85%, stroke: none)[
    #align(left)[
      #text(weight: "bold")[Abstract]
      #v(0.3em)
      #text(size: 10pt)[We demonstrate a direct implementation of Bellman pre-image iteration for two-player games using quantified bitvector (BV) formulas in SMT. The matrix of each quantified layer is in QF_BV; the full formulas belong to the quantified bitvector theory with alternating ∃∀ structure. Rather than deriving an intermediate measure basis and compiling a memoryless feedback law — as in our prior work — we compute the K-shell formulas directly as nested alternating-quantifier propositions over bitvector arithmetic and let Z3 extract optimal moves as Skolem witnesses at query time. The K-shells form a Krylov sequence using a Not-Lose terminal value: $K_1$ encodes 'can win or draw immediately,' $K_n$ encodes 'exists a move such that for all opponent responses, the resulting position satisfies $K_1 ∨ dots ∨ K_(n-1)$.' For Tic-Tac-Toe on BitVec(9) boards, five shells ($K_1$ through $K_5$) are sufficient; $K_5$ is SAT at the empty board, confirming the game-theoretic fact that the first player can force at least a draw. The controller queries shells in priority order and plays the first Skolem witness found. We validate the implementation by play against a perfect minimax engine: the controller draws on both sides — as first player and as second player — the game-theoretic optimum. The architecture separates concerns completely: all game logic and K-shell definitions reside in the formal language (Kleis); the match runner is a thin JSON-RPC client that relays board bitmasks and executes witnesses, containing zero game knowledge.]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* Bellman pre-image, Krylov iteration, bitvector arithmetic, quantified BV, Skolem witness, SMT solving, game strategy, equality saturation, formal verification, Kleis]

#v(1em)


= Introduction

In a companion paper [1], we presented a methodology for deriving optimal game strategies from rules alone via Bellman pre-image iteration. That work proceeded in two phases: (1) discover the minimal Bellman-invariant basis (a set of measures), then (2) synthesize a compiled priority-based feedback law. The result was a memoryless combinational circuit — elegant but requiring the intermediate representation-discovery step.

This paper demonstrates the methodology in its _direct_ form: skip the representation discovery entirely. Instead, compute the iterated Bellman pre-images as first-class logical formulas — the K-shells — and solve them online. Z3's model-finding capability produces the constructive witness (which cell to play) directly from the alternating-quantifier structure.

The two papers compute the same Bellman operator at different _compilation stages_:

+ *Paper 1 (compiled)*: Bellman iteration + semantic factorization → Bellman-invariant basis → compiled feedback law. The dynamic programming is solved offline; the controller is a constant-time circuit.
+ *Paper 2 (direct)*: Bellman iteration without factorization → quantified formulas solved at runtime by Z3. The dynamic programming is preserved as a first-class logical object.

The companion paper [1] shows that Bellman iteration admits a finite semantic factorization into a Bellman-invariant basis — a minimal set of coordinates that closes the recursion. The present paper demonstrates that this factorization is not _logically necessary_: one may instead evaluate the Bellman recursion directly as quantified formulas. The factorization explains _why_ the direct method works (the recursion terminates at bounded depth), but need not be performed explicitly.

The key enabler is Z3's bitvector decision procedure. By encoding board state as `BitVec(9)` masks (one bit per cell), the game's combinatorial structure maps directly into bitvector arithmetic — `bvand` for intersection, `bvor` for union, `bvshl` for cell selection. The matrix of each quantified formula is in QF_BV; Z3 exploits the finite domain of bitvectors to resolve the alternating quantifiers via expansion or specialized quantified-BV techniques, solving the resulting formulas in milliseconds for Tic-Tac-Toe.

The contributions of this paper are:

+ A _direct K-shell encoding_ of the Bellman pre-image chain as nested ∃∀ formulas over BitVec(9), using a Not-Lose terminal value ($V_0 = $ win $∨$ draw) that captures the full game-theoretic optimum.
+ A _correctness verification_ via play against a perfect minimax engine: the K-shell controller draws on both sides (0W / 2D / 0L) — the game-theoretic optimum for Tic-Tac-Toe.
+ A _complete separation of concerns_: all game logic and K-shell definitions live in verified Kleis source; the match runner is a thin JSON-RPC client that relays board bitmasks and executes Skolem witnesses, containing zero game knowledge — no fallback, no heuristic.

A note on depth terminology: the companion paper reports that Bellman pre-image iteration 'terminates at depth 1' for Tic-Tac-Toe. This refers to _representation discovery_ — only one level of genuinely new semantic measures is needed beyond the terminal predicate. The present paper's '5 K-shells' refers to the _runtime Bellman horizon_ — the number of backward iterations over those coordinates needed to cover all not-lose positions. The former counts new semantic dimensions; the latter counts propagation steps. These are different notions of depth.

Tic-Tac-Toe serves as the proof-of-concept. The methodology applies unchanged to any finite game where the K-shell chain terminates at bounded depth — the same schema scales to larger boards with wider bitvectors.

= Background and Relationship to Prior Work

Our prior work [1] established the theoretical framework: a Bellman-invariant basis is a minimal set of measures (predicates over board state) that (a) close under the game dynamics and (b) suffice to determine the optimal action at every position. The discovery procedure uses Bellman pre-image iteration — seeding with the terminal predicate and repeatedly asking 'what must hold now to guarantee the previous level next?' — until termination.

That paper's output was a _compiled_ controller: a priority composition over 5 measures (win, block, fork, prevent, density) that requires no runtime computation beyond mask arithmetic. The controller is a combinational circuit; the dynamic programming has been algebraically collapsed.

This paper takes a different path. Rather than collapsing the dynamic programming, we _preserve_ it as a nested logical formula and delegate the solving to Z3 at query time. The tradeoff:

- *Compiled approach* (prior paper): O(1) move computation, but requires the representation-discovery pipeline.
- *Direct K-shell approach* (this paper): $O("Z3-solve")$ move computation, but requires only the game rules and a recursion pattern.

The direct approach is simpler to implement, easier to verify (the formula is the specification), and directly extensible to new games without re-deriving measures. Its practical limitation — Z3 solve time per move — is acceptable for games where the bitvector width and quantifier alternation depth are bounded.

The encoding differs fundamentally from the prior paper's integer arithmetic. Where [1] used `mod(div(x, 2^i), 2)` for bit extraction and arithmetic sums for bitwise operations, we use Z3's native `BitVec` sort with hardware-level operations: `bvand`, `bvor`, `bvshl`, `bvult`. The quantified matrix is in QF_BV; Z3 exploits the finite bitvector domain to resolve the alternating quantifiers without general-purpose MBQI or E-matching.

= BitVector Encoding of Tic-Tac-Toe

A game state is a pair $(b_x, b_o)$ of `BitVec(9)` values — one bit per cell for each player. Cell $i$ is occupied by X iff bit $i$ of $b_x$ is set. The board is valid iff $b_x and b_o = 0$ (no shared cells).

== Primitive Operations

Three operations suffice to express all game mechanics:

$ "cell_bit"(c) = 1_9 "<<" "zext"(9, c) $

where $c : "BitVec"(4)$ indexes cells 0-8. The 4-bit cell index is zero-extended to 9 bits before shifting. Then:

$ "is_empty"(c, b_x, b_o) ≡ (b_x | b_o) sect "cell_bit"(c) = 0_9 $
$ "place"(b, c) = b | "cell_bit"(c) $

Move application is a single OR. Occupancy checking is AND-then-compare. No conditionals, no arithmetic — pure bitwise logic.

== Win Detection

The 8 winning configurations are constant masks:

$ bold(W) = {7, 56, 448, 73, 146, 292, 273, 84} $

corresponding to rows (bits 0-2, 3-5, 6-8), columns (bits 0/3/6, 1/4/7, 2/5/8), and diagonals (bits 0/4/8, 2/4/6). Win detection:

$ "has_won"(b) ≡ or.big_(k=0)^7 (b sect W_k = W_k) $

This is a disjunction of 8 equality checks — each a constant-time bitvector comparison. No loops, no iteration. Z3 sees 8 ground comparisons connected by OR.

= K-Shell Construction: The Bellman Pre-Image Chain

The K-shells encode the Bellman pre-image chain directly as nested alternating-quantifier formulas. The terminal value function is $V_0(b_x, b_o) = "has_won"(b_x) ∨ "is_draw"(b_x, b_o)$, capturing both winning and drawing as acceptable outcomes (Not-Lose semantics). Each $K_n$ answers: 'can X force a win-or-draw within $n$ of X's own turns from this position?' (equivalently, within $2n - 1$ plies).

== K₁: Terminal Shell

$ K_1(b_x, b_o) ≡ exists c : "BV4". quad "bvult"(c, 9_4) ∧ "is_empty"(c, b_x, b_o) ∧ V_0("place"(b_x, c), b_o) $

This is the boundary condition: there exists a legal empty cell whose occupation achieves win-or-draw. For positions where a single move wins outright, $"has_won"$ is satisfied; for positions where placing achieves a draw (board full, no winner), $"is_draw"$ is satisfied. Z3's model for $c$ is the move.

== K₂: First Pre-Image

$ K_2(b_x, b_o) ≡ exists c_x : "BV4". quad & "bvult"(c_x, 9_4) ∧ "is_empty"(c_x, b_x, b_o) \ & ∧ "let" b_x' = "place"(b_x, c_x) "in" \ & quad ("has_won"(b_x') ∨ \ & quad quad (forall c_o : "BV4". quad ¬("bvult"(c_o, 9_4) ∧ "is_empty"(c_o, b_x', b_o)) ∨ \ & quad quad quad (¬"has_won"("place"(b_o, c_o)) ∧ A_1(b_x', "place"(b_o, c_o))))) $

Read: there exists a move for X such that _either_ the move wins outright ($"has_won"(b_x')$), _or_ for ALL legal opponent responses, the opponent doesn't win and the resulting position satisfies $A_1 = V_0 ∨ K_1$. The win short-circuit is critical: if X's move completes a winning line, the game is over and no opponent response is considered. Without this, the universal quantifier would incorrectly demand that hypothetical opponent responses also satisfy the guard $¬"has_won"(b_o')$, even after a game-ending win.

The existential $c_x$ is the Skolem witness — the move to play. The universal $c_o$ quantifies over all opponent defenses. The negated guard $¬("legal"(c_o))$ handles the case where no legal response exists (board full after X's move): the universal is vacuously satisfied, which is correct because a full board after X's move is either a win or a draw — both acceptable under Not-Lose semantics.

== $K_n$: The General Shell

The recursion is uniform. The operator includes a _win short-circuit_: if the active player's move completes a winning line, the game is over and the universal quantifier over opponent responses is bypassed.

$ K_n(b_x, b_o) ≡ exists c_x. quad & "legal"(c_x, b_x, b_o) \ & ∧ "let" b_x' = "place"(b_x, c_x) "in" \ & quad ("has_won"(b_x') ∨ \ & quad quad (forall c_o. quad ¬"legal"(c_o, b_x', b_o) ∨ \ & quad quad quad ("let" b_o' = "place"(b_o, c_o) "in" \ & quad quad quad quad ¬"has_won"(b_o') ∧ A_(n-1)(b_x', b_o')))) $

where $A_(n-1) = V_0 ∨ K_1 ∨ dots ∨ K_(n-1)$ is the accumulated not-lose attractor. The disjunction with $"has_won"(b_x')$ at the top handles the case where the active player's move wins outright — the game terminates and no opponent response is considered. Without this short-circuit, the universal quantifier would demand that $¬"has_won"(b_o')$ hold for all hypothetical opponent responses, producing false UNSAT results when X has a winning move but O also has a simultaneous threat on a different line.

Each level nests one more ∃∀ alternation. For Tic-Tac-Toe, the maximum game length is 9 plies. X moves on plies 1, 3, 5, 7, 9 — at most 5 X-moves. Therefore $K_5$ is the deepest shell needed. With Not-Lose semantics ($V_0 = $ win $∨$ draw), $K_5$ is SAT at the empty board — confirming that X can guarantee at least a draw from the opening position. No fallback heuristic is needed: when $K_5$ is SAT, the Skolem witness is the optimal move.

== The Krylov Interpretation

Define the cumulative not-lose attractor:

$ A_1 = K_1, quad A_n = K_1 ∨ K_2 ∨ dots ∨ K_n $

The sequence $A_1 subset A_2 subset dots subset A_5$ is nested by construction — each level adds new positions to the not-lose region. The individual K-shells are the _exact-depth layers_: $K_n$ contains positions where not-losing is achievable in exactly $n$ X-turns but not fewer.

Define the Bellman pre-image operator:

$ T^(-1)(Phi)(b_x, b_o) ≡ exists c_x. quad & "legal"(c_x) ∧ "let" b_x' = "place"(b_x, c_x) "in" \ & quad ("has_won"(b_x') ∨ \ & quad quad (forall c_o. quad ¬"legal"(c_o) ∨ \ & quad quad quad (¬"has_won"("place"(b_o, c_o)) ∧ Phi(b_x', "place"(b_o, c_o))))) $

Then $K_1 = V_0$ (the terminal not-lose predicate), and $K_n = T^(-1)(A_(n-1))$ — each shell is the pre-image of the cumulative attractor at the previous level. The seed $V_0 = "has_won" ∨ "is_draw"$ captures both winning and drawing as acceptable terminal outcomes. The $"has_won"(b_x')$ disjunct at the top of the operator ensures that immediate wins short-circuit the universal — no opponent response is considered after a winning move.

We use 'Krylov' in the generalized operator-theoretic sense: repeated application of a monotone Bellman pre-image operator to a seed predicate, generating an expanding basis until saturation. Unlike classical Krylov methods, the operator is nonlinear and the generated objects are predicates rather than vectors in a linear subspace.

This construction is structurally identical to the attractor computation in reactive synthesis [2]: $"Attr"(T) = T ∪ "Pre"(T) ∪ "Pre"^2(T) ∪ dots$ The difference is that we keep the shells _separate_ rather than merging them, because the shell index determines move _urgency_ — $K_1$ moves are preferred over $K_2$ moves. The controller queries the smallest $n$ for which $A_n$ is satisfiable, which is equivalent to querying $K_1, K_2, dots$ in order.

With Not-Lose semantics, $K_5$ at the empty board is SAT — the iteration confirms that X can guarantee at least a draw from the opening. This is the game-theoretic characterization of Tic-Tac-Toe as a first-player-draw game.

= The K-Shell Controller

The controller is a simple priority cascade: at each position, query $K_1, K_2, dots, K_5$ in order. Play the Skolem witness of the first satisfiable shell.

== Algorithm

```
function FIND_MOVE(bx, bo):
    for k = 1 to 5:
        result ← Z3.check_sat(K_k(bx, bo))
        if result = SAT:
            cell ← Z3.get_model(cell_x)
            return cell
    raise RuntimeError    // should never happen
```

With Not-Lose terminal semantics ($V_0 = $ win $∨$ draw), $K_5$ covers the entire reachable state space for the first player. If the controller plays as X and no shell returns SAT, it indicates an unreachable state or a bug — there is no draw-region fallback. The controller either finds a provably not-losing move or halts with an error.

The priority ordering is _inherent_ in the shell numbering: $K_1$ achieves not-losing immediately (best possible), $K_2$ guarantees not-losing within 2 X-turns (next best), etc. No synthesis step is needed to derive this ordering — it follows from the definition of 'pre-image.' A shallower horizon is always preferable to a deeper one.

== The Dumb Pipe Architecture

A critical design principle: the match runner contains _zero_ game logic. All strategic content — win detection, draw detection, move legality, K-shell definitions — resides in the formal Kleis file. The Python match runner is a JSON-RPC client that:

+ Starts a `kleis theory-mcp` process (the Theory MCP server)
+ Loads the K-shell definitions via `load_theory`
+ For each move, sends an `evaluate` request with the expression `nl_n(bvconst(bx, 9), bvconst(bo, 9))`
+ Extracts the Skolem witness (`cell_x`) from the response
+ Updates the board bitmasks and relays the move

This separation has three benefits:
+ *Verifiability*: the formal artifact (`.kleis` file) is the single source of truth for the entire controller, machine-checkable.
+ *Trustworthiness*: bugs in the Python glue cannot introduce unsound strategic behavior — they can only cause the system to fail (crash, timeout).
+ *Portability*: any JSON-RPC client (Rust, JavaScript, shell script) can drive the same controller without re-implementing game logic.

The match runner is 237 lines of Python, of which ~60 lines are the JSON-RPC transport and ~40 lines are the minimax engine. The strategic decision function `find_move` is 15 lines: a loop over shells, an evaluate call, and a witness extraction.

= Experimental Results

We verify the K-shell controller by playing two complete games against a perfect minimax engine — one as X (first player) and one as O (second player). A deterministic minimax opponent produces a single principal variation per game; the test confirms the controller draws on both sides. Full state-space validation (feasible for TTT's ~5,000 reachable states) is left for future work.

== Correctness: Draw on Both Sides Against Perfect Play

The implementation uses Not-Lose K-shells, where the terminal value function is $V_0(b_x, b_o) = "has_won"(b_x) ∨ "is_draw"(b_x, b_o)$, capturing both winning and drawing as acceptable outcomes. The Bellman operator includes a _win short-circuit_: if the active player's move completes a winning line, the game is over and the universal quantifier over opponent responses is bypassed.

The controller plays two games against a perfect minimax engine — as X (first player) and as O (second player). The K-shell formulas are symmetric: the first argument is always the _active player_ and the second is the _opponent_, regardless of X/O identity.

*Game 1 (Kleis = X):* DRAW. Shell cascade: $K_5$ fires at the opening, $K_4$ through $K_1$ fire as the position simplifies.

*Game 2 (Kleis = O):* DRAW. After X opens with a corner, $K_4$ fires for O (SAT, selecting center). The shell depth decreases with each move: $K_3$, $K_2$, $K_1$ fire in succession.

*Final: 0W / 2D / 0L.* This is the game-theoretic optimum for Tic-Tac-Toe: with perfect play from both sides, the game is always drawn. The controller achieves this on _both_ sides without any compiled strategy or fallback heuristic — Z3 solves the raw ∃∀ formulas at each position and extracts the Skolem witness as the move.

The match runner contains zero game logic. The Python client is a JSON-RPC pipe that relays board bitmasks and executes Skolem witnesses. When no K-shell returns SAT, the program raises a `RuntimeError` — there is no fallback.

== Performance

Z3 solve times for the Not-Lose K-shell queries at the empty board (Apple M-series, single core):

- $K_1$: 224 ms, UNSAT (no immediate win from opening)
- $K_2$: 234 ms, UNSAT (no 2-ply forced win)
- $K_3$: 1.2 s, UNSAT (no 3-ply forced win)
- $K_4$: 5.0 s, UNSAT (no 4-ply forced win)
- $K_5$: 10.8 s, SAT (X can guarantee not-losing from opening)

The $K_5$ SAT result at the empty board confirms the game-theoretic fact that the first player can always force at least a draw in Tic-Tac-Toe. The Skolem witness returned by Z3 is the opening move.

The monotonically increasing solve time ($K_1 < K_2 < dots < K_5$) reflects the growing quantifier alternation depth: each shell adds one ∃∀ layer. At the empty board, the first four shells must prove UNSAT (no forced win at that depth), while $K_5$ searches the full 5-ply horizon to find the satisfying witness.

When a shell is SAT at a concrete game position (fewer empty cells, tighter constraints), solve times drop dramatically. From the actual match against perfect minimax:

- Opening: $K_5$ SAT in 10.6 s (first move)
- After 2 plies: $K_4$ SAT in 1.5 s
- After 4 plies: $K_4$ SAT in 735 ms
- Mid-game: $K_1$–$K_3$ SAT in 108–115 ms
- Late-game: $K_1$ SAT in ~107 ms (immediate tactical wins)

Total match time: 33 seconds for a complete game (9 plies). The controller queries shells sequentially ($K_1$ first); when a winning move exists at depth $n$, only $K_1$ through $K_n$ are queried. Late-game moves where $K_1$ fires cost only ~100 ms. The opening move dominates total time — $K_5$ at the empty board accounts for ~32% of the entire match duration.

For Tic-Tac-Toe, this is entirely practical. For larger games (4×4 Tak with `BitVec(16)` state vectors and deeper K-shells), offline normalization becomes essential — the raw formulas must be expanded and compressed before online solving is feasible.

= Discussion



== Direct vs. Compiled: Two Compilation Stages of One Operator

The prior paper [1] and this paper implement the _same_ Bellman pre-image operator at different compilation stages:

+ *Compiled* (prior paper): The Krylov iteration is performed _once_ as a derivation step. Its output — semantic measures and a priority ordering — constitutes a Bellman-invariant basis: the minimal set of coordinates over which the recursion closes. The dynamic programming is solved offline and the solution is 'burned in' to a constant-time controller.

+ *Direct* (this paper): The Krylov iteration is preserved _verbatim_ as a quantified formula and delegated to Z3 at runtime. No compilation, no intermediate representation. Z3 performs the dynamic programming fresh at each query.

These are two points on a compilation spectrum. As games grow larger, the spectrum shifts toward compilation — offline factorization and partial evaluation become necessary to keep online solve times bounded. Intermediate stages are possible: one can inline function bodies to produce self-contained formulas while preserving quantifier structure, trading modularity for portability.

The first paper tells us _why_ the direct method works: it establishes that the Bellman pre-image chain terminates at bounded depth and that the generated measures are sufficient for optimal play. The second paper demonstrates that this termination guarantee is all that is needed — the factorization into named measures is a human-interpretable convenience, not a logical prerequisite for correct play.

The methodological insight: the Bellman pre-image chain is the _invariant content_ of both approaches. Whether you factor it into named coordinates (compiled) or evaluate it as nested quantifiers (direct), the mathematical structure is the same Krylov sequence.

== Scalability to Larger Games

Tic-Tac-Toe is a solved game with 9 cells and 5 K-shells. The methodology's value lies in its generality. For larger games:

+ *4×4 Tak*: 16 cells, `BitVec(5)` state encoding, up to 22 K-shells. The formulas are vastly larger — $K_2$ alone has ~10 million nodes when fully expanded. Both the direct approach (this paper) and the compiled approach (Paper 1) face the same combinatorial challenge at this scale: the Bellman pre-image formulas must be simplified or factored before they become tractable. Current work on branch-free bitvector arithmetic and chunked equality-saturation normalization addresses this for both compilation stages.

+ *Connect Four*: 42 cells, `BitVec(42)` encoding. The K-shell structure applies directly but Z3 solve times for deep alternations may become prohibitive without formula-level optimizations (symmetry breaking, incremental solving, learned lemmas).

The fundamental bound is _quantifier alternation depth_ × _bitvector width_. For games with short forced-win sequences (low depth) on moderate boards (manageable width), the direct approach remains practical. For deep games on large boards, the compiled approach or hybrid offline-online strategies are needed.

== What Does Z3 Actually Compute?

An open question arises from the direct approach: does Z3's evaluation of a K-shell formula amount to exhaustive search, or does it discover something closer to strategy?

The Z3 tactic `elim-small-bv` eliminates quantifiers over small bitvectors by enumeration — replacing $exists c : "BV4". P(c)$ with $P(0) ∨ P(1) ∨ dots ∨ P(15)$. At this level, the quantifier elimination is exhaustive. The resulting propositional formula represents the same quantified game semantics as an explicit minimax tree.

But the CDCL SAT solver that processes the bit-blasted result is not brute-force. It reasons by conflict-driven clause learning: when a branch is found unsatisfiable, the solver derives a _conflict clause_ — a reusable lemma that prunes all other branches sharing the same pattern. These learned clauses are local invariants that compress the search space, and they bear a structural resemblance to the semantic measures discovered explicitly in [1].

Two empirical observations suggest that Z3 exploits algebraic structure beyond naive enumeration. First, _compositional shells evaluate faster than expanded shells_ — $K_5$ at the empty board takes 10.8 seconds in compositional form but minutes when fully expanded. If Z3 were merely enumerating game continuations, the expanded form (with fewer indirections) should be faster, not slower. The compositional form's advantage implies that Z3 reasons modularly through function boundaries. Second, the prior paper's switch from integer arithmetic encoding to native bitvector operations changed solve times by orders of magnitude — evidence that representation matters, which is inconsistent with pure enumeration.

Whether Z3's internal conflict clauses amount to 'discovering' fragments of the Bellman-invariant basis from [1] — whether the learned boolean lemmas encode something equivalent to 'center controls two diagonals' or 'corner-corner creates a fork threat' — is an open empirical question. The companion paper performs representation discovery explicitly; the present work raises the question of whether an SMT solver performs an analogous representation discovery implicitly during conflict learning. The distinction matters: in the compiled approach, the invariants are permanent and human-readable; in the direct approach, they are ephemeral, valid only for the current SAT instance, and discarded when the solver returns. Investigating this through solver instrumentation — extracting and semantically interpreting Z3's learned clauses during K-shell evaluation — could clarify the relationship between the two approaches and is a direction for future work.

== Formal Guarantees and Trust

The K-shell controller provides a guarantee that no neural-network or heuristic-based player can match: _if Z3 reports SAT with witness $c$ at shell $K_n$, then playing $c$ provably leads to a win or draw within $n$ of X's turns against any opponent strategy._ This is not a statistical claim — it is a logical theorem of the formula's satisfiability.

The guarantee is conditional on:
+ Z3's correctness (trusted computing base)
+ The formula faithfully encoding the game rules
+ The MCP client correctly relaying the witness

The first is a standard assumption in formal methods. The second is verifiable by inspection of the Kleis source (the encoding is ~155 lines). The third is minimized by the dumb-pipe architecture — the client has no strategic logic that could introduce errors.

This stands in contrast to learned strategies, which provide no per-move guarantee. A neural network may play brilliantly on average but has no formal certificate that any specific move is optimal. The K-shell approach trades average-case efficiency for worst-case correctness.

= Conclusion

We have demonstrated the Bellman pre-image methodology in its most direct form: K-shell formulas as nested ∃∀ propositions over bitvector arithmetic, solved online by Z3 to extract optimal moves as Skolem witnesses. For Tic-Tac-Toe, five Not-Lose shells suffice; the controller achieves the game-theoretic optimum (a draw on both sides against perfect play) with zero compiled strategy and zero fallback heuristics.

The key results:

+ *Direct K-shell encoding*: 155 lines of Kleis define the complete strategy for Tic-Tac-Toe — game rules, win detection, draw detection, and all 5 K-shells with Not-Lose semantics. No auxiliary definitions, no computed tables, no positional heuristics.
+ *Correctness*: 0W / 2D / 0L against perfect minimax on both sides. The K-shell controller draws as both X and O — the game-theoretic optimum for Tic-Tac-Toe.
+ *Performance*: Total match time 33 seconds. Opening move ($K_5$) dominates at 10.8s; mid-game moves resolve in 100–500 ms. Compositional shells with named function definitions evaluate faster than monolithic expanded forms.
+ *Separation of concerns*: the 237-line Python match runner contains zero game logic; all strategic content is in the verified formal artifact.

The methodology is the same Krylov sequence from [1], but without the intermediate compilation step. The quantified Bellman formula is the strategy specification; Z3 serves as its execution engine. The contribution is showing that for games of bounded bitvector width and bounded Krylov depth, this direct approach is both practical and formally grounded.

Future work: applying the same K-shell construction to 4×4 Tak (where offline formula expansion becomes essential due to formula size), and developing incremental solving techniques that reuse Z3 state across consecutive queries.



#heading(numbering: none)[References]
#set text(size: 9pt)
#par(hanging-indent: 1.5em)[\[atik2026a\] Atik, E. Strategy as Theorem: Deriving Optimal Feedback Laws from Bellman-Invariant Bases via Operator Iteration. Kleis Research, 2026.]

#par(hanging-indent: 1.5em)[\[bloem2018\] Bloem, R. et al. Graph games and reactive synthesis. In: Handbook of Model Checking, pp. 921-962. Springer. 2018.]

#par(hanging-indent: 1.5em)[\[willsey2021\] Willsey, M. et al. egg: Fast and extensible equality saturation. POPL 2021.]

#par(hanging-indent: 1.5em)[\[demoura2008\] de Moura, L. and Bjørner, N. Z3: An efficient SMT solver. TACAS 2008.]

#par(hanging-indent: 1.5em)[\[bellman1957\] Bellman, R. Dynamic Programming. Princeton University Press, 1957.]

#par(hanging-indent: 1.5em)[\[atik2026b\] Atik, E. Kleis: A Formal Verification Language for Knowledge Production. https://kleis.io, 2026.]

#par(hanging-indent: 1.5em)[\[kroening2016\] Kroening, D. and Strichman, O. Decision Procedures: An Algorithmic Point of View. 2nd ed., Springer, 2016.]

#pagebreak()
// Reset heading counter for appendices
#counter(heading).update(0)
#set heading(numbering: "A.1")

#align(center)[
  #text(size: 14pt, weight: "bold")[Appendix]
]
#v(1em)
= Complete K-Shell Definitions

The complete source for the Bellman-Krylov BV player (v2, `ttt_bellman_player_v2.kleis`). The operator template includes the win short-circuit (`has_won(bx')` before `∀`):

```
// Cell bit mask
define cell_bit(cell) = bvshl(bvconst(1, 9), zext(9, cell))

// Occupancy, move application
define is_empty(cell, bx, bo) =
    bvand(bvor(bx, bo), cell_bit(cell)) = bvconst(0, 9)
define place_x(bx, cell) = bvor(bx, cell_bit(cell))
define place_o(bo, cell) = bvor(bo, cell_bit(cell))

// Win detection (8 masks: 3 rows, 3 cols, 2 diags)
define covers_mask(board, mask) = bvand(board, mask) = mask
define has_won(board) = covers_mask(board, win_row0) ∨ ...

// Draw detection: board full, nobody won
define is_draw(bx, bo) =
    bvor(bx, bo) = bvconst(511, 9) ∧ ¬has_won(bx) ∧ ¬has_won(bo)

// V0: terminal value — win or draw (Not-Lose)
define V0(bx, bo) = has_won(bx) ∨ is_draw(bx, bo)

// NL1 = T[V0] — win short-circuit before ∀
define nl1(bx, bo) =
    ∃(cell1_x : BitVec4). bvult(cell1_x, bvconst(9, 4)) ∧
        is_empty(cell1_x, bx, bo) ∧
        let bx1 = place_x(bx, cell1_x) in
        (has_won(bx1) ∨
         (∀(cell1_o : BitVec4). ¬(bvult(cell1_o, bvconst(9, 4)) ∧
             is_empty(cell1_o, bx1, bo)) ∨
             (let bo1 = place_o(bo, cell1_o) in
              ¬has_won(bo1) ∧ V0(bx1, bo1))))

// A1 = V0 ∨ NL1; NL2 = T[A1]; ...
// NL3–NL5: same pattern, deeper nesting with level-indexed variables
```

To reproduce the match:
```
cd examples/games/ttt_match
python ttt_bellman_match.py --verbose
```

Result: 0W / 2D / 0L against perfect minimax (Kleis as both X and O).

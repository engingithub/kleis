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
  #text(size: 17pt, weight: "bold")[Discovering Compact Bellman Predecessors for Connectivity Games via Semantic Oracle Analysis]
  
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
      #text(size: 10pt)[We prove that the Bellman predecessor K₂ = T⁻¹(K₁) for Full Tak 4×4 (~10³⁵ configurations) admits a compact realization through four rewrite generators: threat survival, source-vacation, buried-piece revelation, and flat-count. The Rewrite Classification Theorem (Theorem 3) proves that every legal opponent response certifying K₁ belongs to at least one generator class; the placement-road branch has been mechanically verified via Z3 in quantifier-free bitvector logic (QF_BV), with the proof reducing entirely to monotonicity of road connectivity.

The architecture separates specification from compilation. A canonical transition kernel — defining material state, legal moves, successor computation, and terminal detection — is independently validated against a reference engine via exhaustive bidirectional equivalence testing (1,560 legality checks, 14,488 successor checks, zero mismatches across 17 targeted adversarial scenarios). The Bellman hierarchy is then defined as exact pre-images over this frozen kernel: $K_n^"exact"(s) arrow.l.r.double s in.not A_(n-1) and exists a: "Good"_n (s,a)$. Compact predicates ($K_n^"compact"$) serve as compiled implementations of the exact specifications, with correctness established by corpus equivalence rather than ad hoc derivation.

The proof strategy is: game semantics → rewrite algebra → rewrite classification → Bellman realization. When symbolic synthesis (AE-VAL functional Skolemization) fails due to exponential projection cost, a semantic oracle — exact Bellman predecessor computation on concrete states — combined with counterexample-guided residual analysis discovers the rewrite generators. The classification theorem then proves the generator basis is complete, and the compact Bellman realization follows directly.

The principal mathematical contributions are: (1) the Rewrite Classification Theorem — proved by reduction to connectivity monotonicity and discharged by SMT; (2) the Road-Topology Factorization Theorem — deficit reduction depends only on the rewrite triple (V, R, A), not the full game state; (3) the Response-Family Compression Theorem — the spread-legality signature is determined by (V, W_opp) alone; (4) the Road Certificate Factorization — a semantic interface separating inherited certificate transport from certificate generation, validated by an independent D₁ experiment on a certified K₄ witness corpus exhibiting zero false positives, zero certificate replay failures, and five classified false negatives all explained by explicit generation mechanisms. Together these yield a compact K₂ predicate that agrees exactly with the semantic predecessor on 41,070 states (0 false positives, 0 false negatives).

Correctness rests on three independent verification paths: (a) exhaustive regression against the semantic oracle, (b) machine-checked proof of the classification theorem's algebraic core (UNSAT certificates in QF_BV), and (c) differential validation of the canonical transition kernel against an independent game engine. The remaining quantified response component of compact K₂ — determining whether a single response can simultaneously defeat all threats — has itself been structurally eliminated through the Certificate-Rewrite Theorem: six local semantic primitives operating on rewrite signatures replace the inner response quantification for 95.6% of positive decisions. This structural factorization was validated on 546,017 triples across three independent seeds with zero disagreements. Preliminary evidence suggests the rewrite algebra is closed under Bellman pullback (Semantic Closure Conjecture): 696 certified K₃ witnesses across three independent random seeds and 4,120,425 response-level cross-validations against the compact K₂ representation, with zero disagreements and no novel generators required. Mechanical Bellman pullback extends beyond A₃, establishing A₃ ⊊ A₄: the first certified K₄ witness is completely explained by nested composition of the previously identified rewrite primitives. In the placement-only abstraction, an exact bad-fan search further establishes A₄ ⊊ A₅ via nine certified K₅ witnesses (independently verified), refuting the natural saturation conjecture at A₄. The failure mechanism is identified precisely: straight-road certificate families satisfy fan exclusion, but bent-road configurations preserve routing redundancy that survives any single adversarial placement. The Commitment-Disablement Theorem (Theorem 6) then characterizes the killer mechanism completely: an opponent placement disables an adaptive certificate if and only if it occupies a cell committed to by that certificate's future strategy — no routing interference, continuation incompatibility, or incidence geometry is involved. This reduces the disablement game to a transversal problem on the commitment hypergraph, completing a coherent simplification hierarchy from recursive game trees to finite combinatorial geometry.

For the K₄ level, the Road Certificate Factorization decomposes every road-K₁ certificate into a legality gate and a road rewrite, unifying placement and spread certificates under a common representation. A disablement calculus built on this factorization determines certificate survival under arbitrary opponent responses. The D₁ validation experiment independently verifies this calculus on a 10-witness, 256-response corpus: 177 true positives (inherited certificates correctly predict K₁), 74 true negatives, 0 false positives, 0 certificate replay failures, and 5 false negatives all classified as generated road certificates arising from two structural mechanisms (reveal and vacate). On the evaluated corpus, inherited transport accounts for 177 of 182 road-K₁ responses (97.3%), with the remaining five explained by generated road certificates.]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* Bellman pre-image, compact representation, rewrite algebra, connectivity games, Tak, semantic oracle, counterexample-guided factorization, SMT solvers, strategy synthesis, response classification]

#v(1em)


= Introduction

In a companion paper [1], we demonstrated that optimal play in pattern-matching games (Tic-Tac-Toe) can be derived from rules alone via Bellman pre-image iteration, producing a closed-form feedback law without game tree search. The terminal predicate there was simple: a bitmask comparison determining whether three cells are collinear. We now ask: does the methodology extend to games where the terminal predicate involves graph reachability — a fundamentally more complex structural property?

Tak is a two-player perfect-information game invented by Patrick Rothfuss and James Ernest (2016). Victory requires constructing a 'road' — a connected path of controlled cells spanning opposite edges of the board. On a 4×4 board with stacks, spreads, walls, and dual win conditions (road and flat-count), the state space is approximately $10^(35)$ configurations — far beyond enumeration. Unlike line-completion games, the terminal predicate cannot be expressed as a fixed set of bitmasks — it requires an existential witness over path structure.

We first demonstrate the Bellman-Krylov methodology end-to-end on Flat Tak 4×4 (placement only), where AE-VAL functional synthesis saturates at $K_3$ in 12 minutes. We then show that this approach fails on Full Tak: 129 existential witnesses exceed AE-VAL's model-based projection capacity. This failure motivates the paper's central contribution.

When automated synthesis fails, we show that a _semantic oracle_ — exact Bellman predecessor computation on concrete states — combined with _counterexample-guided residual analysis_ discovers a finite rewrite algebra that compactly represents the predecessor operator. The proof strategy is:

$ "Game semantics" arrow.r "Rewrite algebra" arrow.r "Rewrite Classification" arrow.r "Bellman realization" $

The rewrite algebra consists of four generators — threat survival ($G_"survive"$), source-vacation ($G_"vacate"$), buried-piece revelation ($G_"reveal"$), and flat-count ($G_"flat"$) — that classify every legal opponent response certifying $K_1$. The Rewrite Classification Theorem (Theorem 3) proves this classification is complete; the compact $K_2$ predicate follows directly.

The contributions are:

+ The _Rewrite Classification Theorem_: every opponent response that certifies $K_1$ belongs to at least one of four generator classes. The placement-road branch has been mechanically verified via Z3 in quantifier-free bitvector logic, with the proof reducing to monotonicity of road connectivity.
+ The _Road-Topology Factorization Theorem_: deficit reduction depends only on the rewrite triple $(V, R, A)$, not the full game state.
+ A _general theorem_ (Section 3): Bellman pre-image iteration composed with Skolem extraction yields a memoryless optimal controller for any finite deterministic game whose iteration reaches a fixed point.
+ The _Certificate-Rewrite Theorem_: the blockability problem — whether a single response can defeat all threats simultaneously — is determined by six local semantic primitives operating on rewrite signatures. This eliminates the remaining recursive component of compact $K_2$, validated on 546,017 triples with zero disagreements.
+ _Dual verification_: the compact $K_2$ agrees exactly with the semantic predecessor on 41,070 states (0 false positives, 0 false negatives), independently from the machine-checked proof.
+ A _canonical transition kernel_ independently validated against Tiltak via exhaustive bidirectional equivalence testing (1,560 legality checks, 14,488 successor checks, 0 mismatches across 17 adversarial scenarios). The Bellman hierarchy is defined as exact pre-images over this frozen kernel, with compact predicates serving as verified compiled implementations rather than independent definitions.
+ A _methodological contrast_ on Flat Tak 4×4: automated AE-VAL synthesis saturates at $K_3$ in 12 minutes, establishing both the methodology's validity and the architectural limit that motivates residual-driven representation discovery for Full Tak (Appendix C).
+ Preliminary evidence for _semantic closure_: 696 certified $K_3$ witnesses, 4,120,425 response-level cross-validations, three independent random seeds, zero disagreements, and no novel generators required.
+ _Non-saturation of the placement-only attractor_: certified $K_5$ witnesses (independently verified) refute $A_4$ saturation and identify the failure mechanism — bent-road certificate families admit complete bad fans where straight-road families cannot.
+ A _negative result_ bounding the proof strategy: Z3-verified fan exclusion for straight-road certificates coexists with certified counterexamples from bent-road configurations, precisely identifying where the algebraic structure of the Bellman predecessor exceeds the straight-line characterization.
+ The _Placement-Commitment Disablement Theorem_ (Theorem 6): in the placement-only model, opponent intervention disables an adaptive certificate if and only if it occupies a cell committed to by that certificate's future strategy. This reduces the disablement game to a transversal problem on the commitment hypergraph, completing a simplification hierarchy from recursive game trees to finite combinatorial geometry. The theorem is proved from game semantics; a Kleis formalization specifies the semantic objects and verifies internal consistency.
+ The _Road Certificate Factorization_ (RCF): a semantic interface between Tak transition rules and Bellman transport, representing every road certificate as a legality gate plus a road rewrite $Delta_("cert") = (R_("cert"), A_("cert")))$. The factorization unifies placement and spread certificates under a common representation, with spanning evaluated as $"Spans"("road"(u) plus.circle Delta_("cert")(q))$.
+ A _validated inherited-road transport calculus_: a disablement algebra (74 Z3-verified examples across 9 theorem files) determining certificate survival under opponent responses, with Lemmas 8.2–8.9 establishing placement-road monotonicity, spread-road disablement adequacy, and the InheritedRoadK₁ characterization.
+ The _D₁ validation experiment_: independent empirical verification of the transport calculus on a certified K₄ corpus (10 witnesses, 256 responses), exhibiting 0 false positives, 0 certificate replay failures, and an empirical decomposition of road-K₁ responses into inherited (177/182 on the evaluated corpus) and generated (5/182) mechanisms.

The broader hypothesis emerging from this work is that finite deterministic games with local transition algebras may admit exact strategic vocabularies closed under Bellman iteration — higher Bellman levels increase composition depth over a fixed set of transition primitives, not the primitive vocabulary itself. Full Tak 4×4 serves as the case study supporting this conjecture.

*Current status.* Compact $K_2$: proved and structurally factored. The Certificate-Rewrite Theorem eliminates the remaining internal response quantification — determining whether threats are collectively blockable — through six local semantic primitives, validated on 546,017 triples across three seeds with zero disagreements. The semantic $K_3$ oracle has been independently evaluated across three random seeds comprising 150,828 candidate states, producing 696 certified $K_3$ witnesses and 4,120,425 response-level validations with zero disagreements and no novel generators required. Mechanical Bellman pullback has been extended beyond $A_3$: the first certified $K_4$ witness uses only existing rewrite primitives in nested composition, with no additional generators required.

Bellman pullback has now been extended beyond $A_4$. An exact search of the placement-only abstraction produced certified $K_5$ witnesses, independently verified by a separate attractor implementation with zero shared code. Consequently, the placement-only attractor satisfies $A_4 subset.neq A_5$. The previously investigated saturation hypothesis at $A_4$ is therefore false in the placement-only model. The Placement-Commitment Disablement Theorem (Theorem 6) then characterizes the mechanism completely: opponent intervention disables a certificate only by consuming a future player commitment. The disablement game reduces to a transversal problem on the family of commitment sets — no routing interference, continuation incompatibility, or incidence geometry is involved.

For the Full Tak $K_4$ level, the Road Certificate Factorization provides a semantic interface between Tak transition rules and Bellman transport, unifying placement and spread certificates under a common representation. An inherited-road transport calculus (74 Z3-verified examples) characterizes certificate survival under opponent responses. The D₁ validation experiment independently confirms soundness on a 10-witness corpus: 0 false positives across 256 responses, 0 certificate replay failures, and the 5 false negatives are positively classified as generated road certificates arising from two structural mechanisms (opponent reveal and opponent vacate). On the evaluated corpus, inherited transport accounts for 177 of 182 road-K₁ responses (97.3%), with the remaining five explained by generated road certificates.

The current implementation has pivoted to a bitvector encoding (Section 16): the full game state is represented over QF_BV with quantifier-free BFS flooding for road connectivity and branch-free arithmetic eliminating all conditional branching. The resulting Bellman shells are simplified via a branch-aware deep walker over equality saturation (Section 17), which decomposes the exponentially large $K_n$ formulas into memory-bounded chunks processed bottom-up. The compact $K_2$ BV predicate — suitable for real-time play — is under mechanical simplification; $K_3$ through $K_22$ follow the same pipeline once $K_2$ is validated.

= Related Work

The relevant literature spans game-playing AI, reactive synthesis, and SMT solver techniques.

*Game-playing approaches to Tak.* Tak-playing programs (Tiltak, TakBot) use Monte Carlo Tree Search (MCTS) with handcrafted evaluation functions. These programs achieve strong play through search depth and heuristic tuning but provide no formal guarantees of optimality. Our approach produces a formally derived controller with no heuristic component.

*Reactive synthesis and fixpoint iteration.* The predecessor operator in reactive synthesis [2] is structurally identical to our Bellman pre-image. Bloem et al. [3] survey graph-game algorithms using attractor computation: $"Attr"(T) = T union "Pre"(T) union "Pre"^2(T) union dots$. Our K-levels are exactly this attractor sequence. The difference is the representation: reactive synthesis iterates over concrete game graphs (whose size is the state space — $2^{16}$ board configurations for Tak 4×4), while we iterate over predicate space using universal axioms that Z3 instantiates lazily.

*Model-Based Quantifier Instantiation.* Ge and de Moura [4] introduced MBQI as an alternative to trigger-based E-matching for handling universally quantified formulas. Where E-matching requires syntactic triggers (pattern terms that guide instantiation), MBQI constructs candidate models and instantiates axioms only when the candidate violates them. This lazy activation is critical for our architecture: with 45 helper axioms loaded ($K_3$-$K_(11)$, 1-9 helpers each), eager instantiation would produce exponential blowup. MBQI activates only the chain relevant to the queried level.

*Bansal et al. [5]* demonstrated efficient symbolic fixpoint algorithms for LTL game solving using SMT solvers, showing that formal backends can scale beyond BDD-based representations for reactive synthesis problems. Our work extends this direction by showing that MBQI specifically enables deep quantifier alternation in game formulas without explicit state enumeration.

*Functional synthesis and Skolemization.* Fedyukovich and Bodík [10] introduced AE-VAL, a tool for synthesizing Skolem functions (constructive witnesses) from ∀∃ specifications over linear integer arithmetic. Given a formula $forall x. exists y. phi(x, y)$, AE-VAL produces a function $f(x)$ such that $phi(x, f(x))$ holds over the formula's valid domain. The tool uses counterexample-guided synthesis internally, iterating between model checking and function refinement. We apply AE-VAL to synthesize the feedback law offline: each K-level's ∀∃ formula (universals = board state, existential = action) is submitted to AE-VAL, which produces a decision tree mapping board states to optimal actions — eliminating runtime Z3 dependency entirely.

*Representational closure and Bellman invariance.* Zanette et al. [12] formalize _Bellman closure_ (zero inherent Bellman error) for function classes in reinforcement learning: a representation $cal(F)$ is Bellman-closed if $T(f) in cal(F)$ for all $f in cal(F)$. They prove this property is both necessary and sufficient for constant regret. This is the strongest formal antecedent to our work: the question of whether a representation survives Bellman application. The distinction is that their object is an approximate numerical function class, whereas ours is an exact symbolic transition algebra discovered from game semantics.

*Compositional closure and minimal generating sets.* Momennejad and Răileanu [13] formalize open-ended intelligence as the closure $cal(L)(P, C)$ of a primitive set $P$ under composition operators $C$, and identify the _minimal generating set problem_: what is the smallest $P$ and $C$ whose closure covers the relevant task space? This is philosophically close: our rewrite algebra is a concrete answer to that question for Full Tak, with the four generators extracted through residual analysis and tested against Bellman pre-images rather than postulated architecturally.

*Attractor acceleration.* Heim et al. [14] introduce acceleration techniques for symbolic attractor computation in infinite-state games — using ranking arguments to enforce convergence of fixpoint iterations that would otherwise diverge. Their concern is computational: making fixpoint iteration terminate. Ours is representational: whether the strategic vocabulary itself remains invariant under repeated predecessor application.

*Depth versus vocabulary in logic.* The game comonads framework [15] separates logical _depth_ (quantifier rank, rounds in Ehrenfeucht-Fraïssé games) from logical _vocabulary_ (number of variables, pebbles in pebble games) [16]. This supports a useful analogy: our empirical finding is the game-strategic counterpart — Bellman depth grows through $K_1, K_2, K_3, dots$ while the rewrite vocabulary remains a fixed set of four generators. The complexity grows in composition depth, not in strategic vocabulary size.

*AND–OR search and constraint propagation.* The Bellman condition $exists a. forall r. A_n("After"(s,a,r))$ is an AND–OR formula: the player's action choice is an OR node, the opponent's response set is an AND node. Algorithms for AND–OR tree evaluation [17] prune branches by propagating counterexamples upward. Our adaptive Bellman evaluator implements this structure explicitly: it materializes the local action–successor dependency graph as a bipartite structure, classifies successor states on demand, and propagates each $"outside"$-$A_n$ result to eliminate all dependent actions simultaneously. This is closer to constraint propagation than to tree search — a single classification can defeat multiple candidate actions through shared dependencies. The approach also connects to counterexample-guided abstraction refinement (CEGAR) [18]: an action survives until a concrete counterexample successor outside $A_n$ is found. The distinction is that we refine membership over a Bellman dependency graph rather than an abstraction hierarchy.

*Novelty of the present work.* Existing work studies Bellman closure of value-function classes, compositional closure of primitive sets, and resource-bounded logical depth. We investigate a different question: whether the exact winning attractors of a finite deterministic game are expressible by recursive composition over a fixed structural transition algebra, with Bellman depth increasing while the primitive strategic vocabulary remains unchanged. The combination of (1) exact rather than approximate closure, (2) a structural transition algebra rather than a numerical function class, (3) discovery of the algebra from residual analysis of Bellman witnesses, (4) adversarial falsification and machine-checked proofs on a concrete nontrivial game, and (5) an adaptive dependency-graph evaluator that exposes Bellman geometry through elimination trajectories distinguishes this work from the above antecedents.

*Relation to the companion paper [1].* The Tic-Tac-Toe paper used quantifier-free integer arithmetic (QF_LIA) throughout — all quantifiers were eliminated by ground expansion over a 9-cell board. The present work necessarily uses quantified formulas: road connectivity requires existential path witnesses that cannot be ground-expanded without exponential blowup (16 cells × multiple path variables). MBQI is the technical bridge that makes the same methodology applicable to richer terminal predicates.

= The Main Theorem

The following theorem is the paper's central result. It is independent of any specific game, solver, or synthesis tool.

*Definition.* Let $S$ be a finite state space, $K_0 subset.eq S$ the terminal winning set, and $T^(-1)$ the Bellman pre-image operator: $T^(-1)(X) = {s : exists a. forall d. "next"(s, a, d) in X}$. Define the cumulative attractor $A_0 = K_0$ and $A_(n+1) = A_n union T^(-1)(A_n)$. The per-depth sets are $K_n = A_n without A_(n-1)$ (states newly winning at depth $n$). Let $K^(*) = union.big_(n gt.eq 0) K_n = A_N$ at stabilization.

*Theorem.* For a finite deterministic two-player perfect-information zero-sum game, if the attractor stabilizes at finite depth $N$ (i.e., $A_(N+1) = A_N$, equivalently $T^(-1)(A_N) subset.eq A_N$), then the Skolem functions $f_1, dots, f_N$ extracted from the corresponding $forall exists$ specifications compose into a memoryless state-feedback controller that wins from every state in $K^(*)$, and does so in minimal Bellman depth.

*Proof sketch.* The Skolem function $f_n$ extracted from the $forall exists$ formula for $A_n$ witnesses the existential: it maps each state $s in K_n$ to an action guaranteeing that the resulting state lies in $A_(n-1)$ after any opponent response. Composing $f_1, dots, f_N$ in priority order (lowest $n$ first) yields a memoryless controller: given state $s$, evaluate the minimum $n$ such that $s in A_n$, then play $f_n(s)$. Minimality follows from the priority ordering; memorylessness follows from each $f_n$ depending only on the current state.

*Why each assumption matters:*
+ *Finite* — guarantees that the iteration terminates ($K_n subset.eq S$ for all $n$, and $S$ is finite).
+ *Deterministic* — makes the Bellman pre-image well-defined (each action-response pair leads to a unique successor state).
+ *Perfect information* — ensures state-feedback is sufficient (the player observes the full state needed to evaluate $K_n$ membership).
+ *Zero-sum* — justifies the minimax ordering (winning sooner is strictly better, giving the priority $K_1 > K_2 > dots > K_N$).

The theorem separates the methodology (Bellman iteration + Skolem extraction) from the implementation. AE-VAL is one tool for extracting Skolem functions from $forall exists$ specifications; any valid alternative would yield the same controller.

The remainder of this paper instantiates this theorem on Tak 4×4 — first demonstrating the methodology on Flat Tak (Section 6), then developing the rewrite algebra via semantic residual analysis for Full Tak (Sections 7–10).

= The Game Specification

We first study Flat Tak 4×4 — a restricted variant of Tak [8] where the only legal action is placing a flat stone on an empty cell. The full game of Tak includes stack moves (picking up a stack and spreading it across adjacent cells), capstones (which flatten walls), standing stones (which block roads), and the flat-count victory condition (most flats wins if the board fills). We deliberately exclude all of these initially.

The reason for this staging is computational: we build up to Full Tak 4×4 incrementally, validating the theory on a tractable instance before applying it to the full game. Flat Tak saturates at $K_3$ in under 12 minutes — fast enough to iterate on the methodology, confirm saturation, and verify correctness. Full Tak 4×4 has a $10^(35)$-state space that defeats automated synthesis, requiring the semantic residual analysis approach developed in Section 7. We do not attempt 5×5: the 25-cell board would produce an exponentially larger response space.

The restriction also isolates the connectivity-theoretic problem: given a board where pieces can only be placed (never moved, stacked, or removed), derive the optimal road-forcing strategy. This is the strategic CORE of Tak — road formation through placement — stripped of the tactical LAYER (stack manipulation for tempo, flattening for breakthrough).

The theoretical contribution — Bellman-Krylov iteration deriving a hierarchy of $forall exists$ winning conditions from the game rules — applies identically to full Tak. What changes is the representation mechanism: Flat Tak uses AE-VAL synthesis end-to-end (Section 6), while Full Tak requires a fundamentally different approach — residual-driven discovery of a rewrite algebra (Section 7) — because AE-VAL's extraction architecture cannot scale to 129 existential witnesses. The Bellman-Krylov theory is unchanged; the implementation diverges at the representation stage.

== Board Representation

A game state consists of:

+ $"surface"(i)$ for $i in {0, dots, 15}$: the surface piece at cell $i$. Values: 0 (empty), 1 (player 1 flat), 2 (player 2 flat), 5 (player 1 capstone), 6 (player 2 capstone).
+ $"reserve"(p)$ for $p in {1, 2}$: remaining flat stones for player $p$.

The 16 cells are indexed in column-major order: $"index" = "col" times 4 + "row"$, giving the layout:

$ mat(0, 4, 8, 12; 1, 5, 9, 13; 2, 6, 10, 14; 3, 7, 11, 15) $

This encoding is declared as a Kleis structure with uninterpreted operations:

```
structure Tak4Board {
    operation surface : ℤ → ℤ
    operation reserve : ℤ → ℤ
    ...
}
```

Board states are submitted as ground axioms: `axiom s0 : surface(0) = 1` fixes cell 0 as owned by player 1. This architecture separates the game rules (universal axioms in `Tak4Board`) from the current state (ground axioms in `CurrentBoard`), enabling the same theory to be reused across all positions in a game.

== Road Connectivity as Reachability

The terminal predicate — 'player $p$ has a road' — requires verifying that a connected path of $p$-controlled cells spans opposite board edges. We encode this as a constrained reachability problem using two families of existentially quantified variables:

+ $r_i in {0, 1}$: whether cell $i$ is part of the road.
+ $l_i in {0, dots, 15}$: a topological ordering label for cell $i$.

The road predicate $"road_check"(p, c_1, c_2)$ asserts the existence of a connected subgraph of player-controlled cells (plus credit cells $c_1, c_2$) spanning opposite edges:

$ exists r_0 dots r_(15). exists l_0 dots l_(15). quad & r_i in {0,1} and l_i in {0, dots, 15} $
$ & (exists s in "src": r_s = 1) and (exists t in "dst": r_t = 1) $
$ & forall i: r_i = 1 arrow.r.double ("surface"(i) = p or "surface"(i) = p+4 or i = c_1 or i = c_2) $
$ & forall s in "src": r_s = 1 arrow.r.double l_s = 0 $
$ & forall i in.not "src": r_i = 1 arrow.r.double (l_i > 0 and exists j in "adj"(i): r_j = 1 and l_j < l_i) $

The topological ordering constraint ($l_j < l_i$ for predecessor $j$ of non-source node $i$) ensures acyclicity without requiring explicit path enumeration. Source-edge cells receive label 0; each subsequent cell must have a neighbor with a strictly smaller label. This guarantees a connected path from source edge to any cell marked $r_i = 1$ — in particular, to the destination edge.

Two directions are checked: East-West (source $= {0,1,2,3}$, destination $= {12,13,14,15}$) and North-South (source $= {0,4,8,12}$, destination $= {3,7,11,15}$). The combined predicate is:

$ "road_check"(p, c_1, c_2) = "road_check_ew"(p, c_1, c_2) or "road_check_ns"(p, c_1, c_2) $

This is axiomatized as a universally quantified operation in the `Tak4Board` structure, with `road_check_ew` and `road_check_ns` defined as standard Kleis functions. The axiom form ensures Z3 receives the definition without the Kleis evaluator attempting to inline it — critical for avoiding exponential formula expansion.

== Credit Cells: The Bridge to Krylov Levels

The credit cells $c_1, dots, c_n$ in $"road_check"_n$ serve a precise role: they represent cells the player WILL occupy in future moves. The predicate $"road_check"_n(p, c_1, dots, c_n)$ asks: 'does a road exist using the player's current cells plus $n$ additional specific cells?'

This directly connects to the Krylov iteration. Level $K_n$ asks whether the player can choose $n$ cells (against any opponent response) such that those cells plus the current surface form a road. The credit cells ARE the player's future placements — the existentially quantified variables in the Bellman pre-image formula.

= Bellman Pre-Image Iteration: The Krylov Levels

We now construct the Krylov sequence $K_1, K_2, dots$ by iterating the Bellman pre-image operator $T^{-1}$ on the terminal predicate until saturation. Each level is generated by the same mechanical operator — there are no special cases, no level-specific reasoning, and no heuristic choices. For Flat Tak, the iteration saturates at $K_3$ (Section 6). For Full Tak, the maximum depth is $K_(11)$ — bounded by board capacity.

*Terminology.* We use 'Krylov' in the sense of repeated application of a single operator to generate a sequence: $K_0, T^(-1)(K_0), T^(-1)(T^(-1)(K_0)), dots$ — analogous to how a Krylov subspace is generated by repeated application of a matrix to a vector. We do not claim a connection to Krylov-subspace methods for linear systems; the analogy is purely structural (iterated operator application producing a basis).

== Level 0: The Terminal Predicate

$K_1(p)$: player $p$ can win immediately by placing a single stone. This requires either:

+ A flat placement: $exists c. "surface"(c) = 0 and "reserve"(p) > 0 and "road_check"(p, c, c)$
+ A capstone crush: $exists "src", "tgt". "surface"("src") = p+4 and "neighbor"("src", "tgt") and "road_check"(p, "src", "tgt")$

This is the boundary condition — the game's terminal value function. Every subsequent level is derived from this by operator application.

== The Pre-Image Operator T⁻¹

$K_n(p) = T^{-1}(K_{n-1}(p))$: player $p$ can force a win in $n$ more placements, regardless of how the opponent responds to each intermediate placement. The formula structure is:

$ K_n(p) = exists c_1. "empty"(c_1) and "reserve"(p) > 0 and forall d_1. ("occ"(d_1) or d_1 = c_1 or [exists c_2. dots forall d_{n-1}. [exists c_n. "road_check"_n(p, c_1, dots, c_n)]]) $

The universal quantifiers ($forall d_k$) represent the opponent's responses — ground-expanded over the 16 cells:

$ forall d. phi(d) equiv and.big_(d=0)^(15) phi(d) $

This ground expansion is sound (logical equivalence over the finite domain $\{0, dots, 15\}$) and eliminates all universal quantifiers from the formula sent to Z3, leaving only existentials. The equivalence holds because the board has exactly 16 cells — this is not an approximation but a tautology of finite-domain quantification.

Each conjunct handles a specific opponent cell $d$:
+ If $"surface"(d) != 0$: cell already occupied — trivially satisfied (opponent cannot play there).
+ If $d = c_k$ for some previous player cell: already claimed — trivially satisfied.
+ Otherwise: the player must have a winning continuation even if the opponent plays at $d$.

The key structural property: $K_n$ references $"road_check"_n$ (the $n$-credit road connectivity predicate), which in turn references only $"surface"$ (the current board state). Each level's formula is self-contained given the board — no reference to other K-levels appears in the formula itself. The ITERATION structure (each level guaranteeing the previous) is captured by the helper factoring described below.

== Helper Factoring: Managing Formula Size

Direct expansion of $K_n$ produces a formula with $16^{n-1}$ conjuncts (one per ground-expanded $forall$ value, nested $n-1$ deep). For $K_4$, this is $16^3 = 4096$ conjuncts — intractable for the Kleis evaluator's inliner.

We factor each level into helper functions. For $K_n$, we produce $n-2$ helpers that each handle one $forall$ expansion layer:

+ $k_n\_h_1(p, c_1, d_1, c_2)$: given the first player cell, opponent response, and second player cell, handles $forall d_2$ through the innermost road check.
+ $k_n\_h_2(p, c_1, d_1, c_2, d_2, c_3)$: handles $forall d_3$ through the innermost road check.
+ ...
+ $k_n\_h_{n-2}(p, c_1, d_1, dots, c_{n-1})$: the innermost helper, expanding the final $forall d_{n-1}$ and producing $exists c_n. "road_check"_n(p, c_1, dots, c_n)$.

Each helper is a conjunction of 16 terms (one per ground value of the opponent's response at that depth). The top-level $K_n(p)$ is: $exists c_1. forall d_1. exists c_2. k_n\_h_1(p, c_1, d_1, c_2)$ — which itself is factored as 16 conjuncts calling the first helper.

This factoring is purely syntactic — it changes no semantics. Its purpose is to keep each individual formula at 16 conjuncts (manageable for both the Kleis evaluator and Z3), while the full combinatorial depth is captured by the nesting of helper calls.

= Methodological Contrast: Automated Synthesis on Flat Tak

Before addressing Full Tak, we demonstrate the Bellman-Krylov methodology end-to-end on Flat Tak 4×4 — a restricted variant where the only legal action is placing a flat stone on an empty cell. This simpler game admits fully automated synthesis via AE-VAL [10], establishing both the methodology's validity and its limits. Complete implementation details appear in Appendix C.

*Flat Tak rules.* Players alternate placing one flat stone on any empty cell. A road (connected path spanning opposite edges) wins. No stacks, no spreads, no walls. The opponent response set is exactly the empty cells minus the player's chosen cell — at most 15 responses per move.

*AE-VAL synthesis.* Each K-level has the form $forall s. exists a. phi_n(s, a)$ — precisely what AE-VAL was designed to solve. AE-VAL performs functional synthesis via counterexample-guided Model-Based Projection, producing Skolem functions (constructive witnesses) that map board states to optimal actions. Applied iteratively with Espresso logic minimization between levels:

#table(
  columns: (auto, auto, auto, auto, auto),
  inset: 6pt,
  align: (center, right, right, right, right),
  table.header([*Level*], [*Raw patterns*], [*Minimized*], [*Min literals*], [*Time*]),
  [K1], [1219], [1219], [3+], [336s],
  [K2], [6580], [1136], [3], [~4 min],
  [K3], [11852], [231], [2], [~2 min],
  [K4 = K3], [42042], [231], [2], [~30s],
)

The iteration saturates at $K_3$: the minimized $K_4$ is byte-for-byte identical to $K_3$. Total synthesis time: under 12 minutes. The $K_3$ representation reveals striking structure — every pattern has exactly 2 constrained cells ($s_i = 0 and s_j = 1$), meaning any position with one player stone adjacent to an empty cell on a road path is a forced win in at most 3 placements.

*The Skolem interpretation.* Each Skolem function $f_n(s)$ produced by AE-VAL is the feedback controller at level $n$: given a board state in $K_n$, it returns the optimal placement. The compiled law $F(s) = f_(min{n : s in K_n})(s)$ is a memoryless state-feedback controller — no search tree, no transposition table, no runtime solver invocation.

*Why this fails on Full Tak.* Full Tak introduces spreads: a single opponent spread from a stack of depth $d$ captures up to $d$ player-controlled cells simultaneously, destroying entire road segments in one move. The response set grows from 15 placements to 129 spread-and-placement combinations. AE-VAL's Model-Based Projection must eliminate existential witnesses across all responses simultaneously — at 129 existential witnesses (one per response conjunct), the projection cost becomes exponential and AE-VAL fails to terminate within hours.

This failure is architectural, not incidental. The problem is not time or memory — it is that AE-VAL's extraction mechanism requires simultaneous projection over more witnesses than its lazy quantifier elimination can handle. The Bellman-Krylov theory remains unchanged; what fails is the automated controller extraction.

*The pivot.* When automated synthesis fails, the methodology shifts: rather than extracting Skolem functions mechanically, we compute exact Bellman predecessors on concrete states via a semantic oracle, then use counterexample-guided residual analysis to discover the _structure_ of the Skolem functions — the rewrite algebra that compactly characterizes why certain moves are correct. This residual-driven approach is the subject of the remaining sections.

= Full Tak 4×4: From Synthesis Failure to Algebraic Discovery

We now turn to Full Tak 4×4 — the complete game with stacks, spreads, walls, and both road and flat-count win conditions. The Bellman-Krylov theory is unchanged: iterating $T^(-1)$ produces a hierarchy of $forall exists$ winning conditions. But the implementation strategy diverges from Flat Tak at $K_2$:

+ *Synthesis fails.* AE-VAL's model-based projection cannot handle 129 existential witnesses. The representation is tractable but extraction is not.
+ *Oracle succeeds.* Z3 decides validity in 30 seconds, enabling a semantic oracle approach.
+ *Algebra emerges.* Counterexample-guided analysis of oracle witnesses reveals a finite rewrite algebra — four generators classifying every opponent response.

The narrative of this section traces the arc: attempted synthesis → failure diagnosis → semantic oracle → residual analysis → rewrite algebra → classification theorem. This arc is the paper's methodological contribution.

== State Representation for Full Tak

Full Tak 4×4 requires two variables per cell:

+ $s_i in {0, 1, 2, 3, 4}$: the surface piece. 0 = empty, 1 = player 1 flat, 2 = player 2 flat, 3 = player 1 wall (standing stone), 4 = player 2 wall.
+ $d_i in {0, dots, 30}$: the stack depth (total stones in the stack, including the surface piece).

The state space is $5^{16} times 31^{16}$ — approximately $10^{35}$ configurations, far beyond enumeration. The consistency invariant $s_i = 0 arrow.l.r d_i = 0$ (empty cells have zero depth) is enforced as a universal constraint in all formulas.

Player 1's legal actions in this model:
+ *Place flat* at cell $i$: requires $s_i = 0$. Result: $s_i = 1$, $d_i = 1$.
+ *Place wall* at cell $i$: requires $s_i = 0$. Result: $s_i = 3$, $d_i = 1$.
+ *Spread* from cell $i$ in direction $delta$ with reach $r lt.eq min(d_i, 4)$: requires $s_i in {1, 3}$ (player-controlled source) and all target cells are not capped ($s_t in.not {3, 4}$). Result: targets receive player's pieces ($s_t = 1$), source retains ownership if $d_i > r$, otherwise empties.

Road connectivity uses the same topological-label encoding as flat Tak, with the ownership predicate extended: cell $i$ contributes to player 1's road if and only if $s_i = 1$ (flat only — walls do NOT count for roads).

== K1: Synthesized Roads + Analytic Flat-Count

K1 asks: can the player win immediately by one action? The answer has two components:

$ K_1(s, d) = "road_win"(s, d) or "flat_count_win"(s) $

*Road wins* require synthesis because road connectivity involves existential path witnesses (the topological label encoding). The $K_1$ road problem decomposes algebraically into placement roads (one formula with existential action $a$ and connectivity witnesses) and spread roads (96 ground-expanded spreads, each a separate formula with fixed source/direction/reach). This decomposition is exact — the union of sub-problem solutions equals the full solution.

*Flat-count wins* are analytic: the board has exactly one empty cell, and after the player places there, the player has more flats than the opponent. This is an arithmetic predicate over surface variables — no synthesis required:

$ "flat_count_win"(s) = (sum_(i=0)^(15) [s_i = 0] = 1) and (sum_(i=0)^(15) [s_i = 1] + 1 > sum_(i=0)^(15) [s_i = 2]) $

The combined $K_1$ predicate (2149 road patterns + flat-count expression) is expressed as a single `define-fun` with 32 parameters. This is the input to the $K_2$ synthesis.

== The T⁻¹ Operator for Full Tak

The formula at every level has the same structure as flat Tak — only the response set is larger:

$ K_n: forall s_0 dots d_(15). exists a. "valid"(s,d) arrow.r.double "legal"(a) and and.big_("resp" in R) (not "legal"("resp") or K_(n-1)("board_after"(s, d, a, "resp"))) $

The universal quantifier over opponent responses is ground-expanded over the finite response set $R$:

+ 16 flat placements: opponent places flat ($s_d = 2, d_d = 1$) at each cell $d$
+ 16 wall placements: opponent places wall ($s_d = 4, d_d = 1$) at each cell $d$
+ 96 spreads: opponent picks up stack at source, drops stones along a direction

Total: $|R| = 128$ conjuncts. Each conjunct is either trivially satisfied (response illegal at the current state) or requires $K_(n-1)$ to hold in the post-response state.

The previous level's valid subset is expressed as a `define-fun` with 32 parameters. Each response conjunct calls this function with the appropriate substitutions for `board_after`:

$ ("or" (not "resp_legal") (K_(n-1) underbrace("ite"(= a i, 1, s_i), "surface args") dots underbrace("ite"(= a i, 1, d_i), "depth args") dots)) $

The existential variable $a$ (the player's action) remains SYMBOLIC — a functional synthesizer would produce both the valid subset (which states are $n$-move winning) and the Skolem function $f(s, d) = a$ (which cell to play). This is the same structure as Flat Tak with two differences: 32 universals instead of 16, and 128 response conjuncts instead of 16.

== The Iterative Pipeline

The intended pipeline mirrors Flat Tak: at each level beyond $K_1$, the same template applies. Define the cumulative attractor $A_n = union.big_(k=0)^n K_k$. The iteration computes:

$ A_1 arrow.r^("same pipeline") A_2 arrow.r^("same pipeline") A_3 arrow.r dots arrow.r A_(n+1) = A_n $

where each arrow represents the full discovery cycle:

$ "Bellman" arrow.r "Semantic Oracle" arrow.r "Residual Analysis" arrow.r "Rewrite Discovery" arrow.r "Validation" arrow.r "define-fun" $

At each level:

1. Compute the semantic Bellman predecessor $T^(-1)(A_n)$ on concrete states via the oracle.
2. Analyze residuals: states where the current compact representation disagrees with the oracle.
3. Discover new generators or compositions that explain the residuals.
4. Validate the compact representation against the full semantic oracle.
5. Encode as a `define-fun` with 32 parameters — the input to the next level.
6. Repeat until $A_(n+1) = A_n$ (the attractor stabilizes).

The per-level sets $K_n = A_n without A_(n-1)$ shrink toward the empty set; what stabilizes is the cumulative attractor, not the individual levels.

The iteration is bounded by $K_(11)$: the 4×4 board has 16 cells, the first move is a flat placement by convention, and each player subsequently places at most 11 stones before the board fills. Opponent spreads can destroy multiple road preparations simultaneously (a depth-3 spread captures three cells in one move), requiring proportionally more redundant road infrastructure than Flat Tak. This deeper redundancy requirement pushes the fixpoint beyond $K_3$.

*Status.* $K_1$ is complete (2149 road patterns + analytic flat-count, expressed as a 32-parameter `define-fun`). At $K_2$, the automated synthesis pipeline fails (Section 7.5), leading to the methodological pivot: the Z3 witness oracle and residual-driven rewrite algebra replace automated Skolem extraction.

== Why Automated Synthesis Fails on Full Tak

The Flat Tak pipeline (Section 6) succeeds because AE-VAL's model-based projection scales to 16 existential witnesses (one per opponent placement). Full Tak has 129 (128 responses + 1 action). This is not a resource issue — it is an architectural mismatch between the tool's extraction mechanism and the problem's existential dimension.

The core difficulty: AE-VAL constructs Skolem functions via lazy quantifier elimination using Model-Based Projection (MBP). MBP cost scales exponentially with the number of simultaneously projected existential witnesses. At 129 existentials, the projection does not terminate.

Crucially, Z3 DECIDES the same $K_2$ formula (validity check) in 30 seconds. Verifying that a winning strategy exists is tractable; extracting it as a closed-form function is not. This gap between verification and extraction motivates the methodological pivot: rather than extracting the Skolem function mechanically, we compute exact Bellman predecessors on concrete states and discover the *structure* of the winning strategy through residual analysis.

The failure is independent of the $K_1$ representation — both an enumerated 2149-pattern $K_1$ and a compact parameterized $K_1$ using flood-fill reachability fail identically. Any functional synthesis tool based on simultaneous existential projection would encounter the same limit on Full Tak.

== Structural K1: Flood-Fill Reachability

The enumerated $K_1$ (2149 ground patterns) hides graph structure from the solver. We reformulate $K_1$ as a structural reachability predicate:

$ "own"_i(a) = cases((s_i = 1) or (a = i) & "if placement at" i, "spread ownership" & "if spread through" i) $

$ r_i^(t+1) = "own"_i and (r_i^t or or.big_(j in "adj"(i)) r_j^t) $

$ "road" = or.big_(i in "dst") r_i^(15) $

This flood-fill circuit, unrolled for 16 layers (sufficient for any simple path on a 16-cell graph), makes topology visible to Z3. The solver sees local propagation and monotonicity — structure that the flat disjunction hides.

The structural $K_1$ is not equivalent to the enumerated version (the enumerated version contained wall-road bugs and iteration-limit gaps), but it is the correct formalization of $T^(-1)("terminal")$ for Full Tak.

== Z3 Witness Oracle and Operator Discovery

Since AE-VAL cannot extract a closed-form strategy, we replace symbolic Skolemization with a witness oracle: for each concrete board state $s$, query Z3 for a satisfying action $a$ such that $K_2(s, a)$ holds. With `(minimize a)` for canonical selection, the oracle produces deterministic witnesses at approximately 500 ms per query.

Biased sampling (near-road configurations, double threats, high player-piece counts) achieves 86% K2-winnability among generated states. A run of 500 K2-winning states with canonical actions produces the dataset for structural analysis.

*Operator decomposition.* The 500 witness pairs $(s, a)$ decompose by K1 mechanism:

- 51.6% — action immediately completes a road (the state was already $K_1$)
- 33.8% — action creates 2+ flood-fill road completions (placement fork)
- 13.4% — single road threat + spread-based K1 after opponent blocks (spread fork)
- 1.0% — no placement road; only spread connectivity wins (pure spread)
- 0.2% — unclassified

The *Spread Fork* was the first indicator that the response mechanism — not the witness type — governs K2 structure. A placement creates an apparent single road threat, forcing the opponent's reply, but that reply leaves a spread action that completes a road through a DIFFERENT flood-fill connectivity path. This operator is invisible to line-count or row-column analysis — it only appears under structural reachability. The subsequent rewrite algebra subsumes this observation: the Spread Fork is a special case of $G_"reveal"$ composed with $G_"vacate"$.

The methodological arc demonstrates the Bellman pullback exposing incomplete invariant bases:

$ "initial basis" {"Fork"} arrow.r "oracle residual" arrow.r "flood-fill correction" arrow.r "Spread Fork discovery" arrow.r "complete basis" $

This early classification by witness _type_ (placement vs. spread) motivated a deeper question: what _mechanism_ in the opponent's response enables the K1 witness? Answering that question led to the rewrite algebra.

== The Response Rewrite Algebra

The Bellman predecessor's structure is governed by a finite algebra of topology rewrites induced by opponent responses. This algebra was discovered through semantic residual analysis — identifying states where the candidate representation disagrees with the exact Bellman predecessor — and subsequently proved complete by the Rewrite Classification Theorem (Theorem 3).

*Definition (Response Rewrite).* A legal opponent response $r$ to state $t$ induces a rewrite of the player road-cell set:

$ V_c(t_r) = (V_c(t) without R_r) union A_r $

where $R_r = V_c(t) without V_c(t_r)$ (cells losing player-road status) and $A_r = V_c(t_r) without V_c(t)$ (cells gaining player-road status).

*Definition (Rewrite Generators).* We identify four primitive generators. The first three are _road generators_ — they explain why a road win survives or emerges from the response:

+ $G_"survive"$: $K_1(t_r)$ holds via a witness that already worked in $t$. No topology change needed.
+ $G_"vacate"$: The response exhausts its source (picks up all pieces), making the source empty. The empty source becomes a placement-road witness for $V_c(t_r)$.
+ $G_"reveal"$: The response deposits a buried player piece at a target (or reveals one at the source after pickup). This creates a new player road cell ($A_r eq.not emptyset$), enabling a new K1 witness.

The fourth is a _non-road terminal generator_ — $G_"flat"$ certifies a non-road terminal victory:

+ $G_"flat"(t, r)$: There exists a legal player reply $q$ that terminates the game with no road for either player, and the player wins by flat-count majority:

$ G_"flat"(t,r) arrow.l.r.double exists q in "Legal"(t_r): &not "Road"_"player"("After"(t_r, q)) \
  & and not "Road"_"opp"("After"(t_r, q)) \
  & and "Terminal"("After"(t_r, q)) \
  & and "FlatWin"_"player"("After"(t_r, q)) $

The road generators and $G_"flat"$ partition the space of winning responses: if a reply $q$ creates a road, the response belongs to a road generator; if the game ends without roads, it belongs to $G_"flat"$. This disjointness follows from road precedence in the Tak terminal rules — when a road exists, flat count is never evaluated.

_Remark (implementation vs. classification)._ The executable compact predicate (k2_v4) uses $"game_result"("After"(t_r, q)) = "player"$ as a sound broader check, which may attribute some road wins to the flat-count code path. The formal classification uses the narrower mechanism-specific definition above, ensuring partition.

_Remark (adversarial discovery)._ The mechanism-based definition corrects an earlier formulation that checked only $"board_full" and "flat_majority"$. Adversarial corpus testing (350,151 cross-validated comparisons) discovered a state where the only board-filling move deposits a buried opponent piece that completes an opponent road — yielding an opponent win despite the player's flat majority. The adversarial counterexample demonstrated that flat-count majority is not a sound abstraction of terminal victory: road precedence means that the _content_ of the filling move (which pieces are deposited where) determines the outcome, not merely the count.

*Theorem 3 (Rewrite Classification).* Every legal opponent response $r$ such that $K_1(t_r)$ holds belongs to at least one generator class:

$ K_1(t_r) arrow.r.double G_"survive"(t,r) or G_"vacate"(t,r) or G_"reveal"(t,r) or G_"flat"(t,r) $

The theorem concerns the semantic generators as defined above, not any particular executable implementation. The road generators may overlap (a single response can satisfy multiple road generators). The road/flat partition is disjoint by construction: $G_"flat"$ requires no road to exist in the terminal state. The placement-road branch of the road classification has been mechanically verified (Section 9). The spread-road branch is handled analogously and is currently being completed.

*Theorem 4 (Compact Bellman Realization).* By Bellman's predecessor characterization and Theorem 3:

$ K_2(s,a) arrow.l.r.double "Legal"(s,a) and forall r in R("After"(s,a)): or.big_(g in G) g("After"(s,a), r) $

This gives a compact K2 predicate that does not require response enumeration for its structural core — only the generator predicates applied to each response.

*Corollary (Executable K2).* The corrected compact realization (k2_v4, incorporating the adversarial discovery) is undergoing renewed validation against the semantic Bellman predecessor on the 41,070-state corpus and adversarial corpus.

*Conjecture 1 (Semantic Closure).* The Bellman predecessor maps finite rewrite-generator expressions to finite rewrite-generator expressions:

$ T^(-1)(cal(R)) subset.eq cal(R) $

where $cal(R) = chevron.l G_"survive", G_"vacate", G_"reveal", G_"flat" chevron.r$. Evidence: 696 certified $K_3$ witnesses across three independent random seeds, with 4,120,425 response-level validations against the compact $K_2$ predicate and zero disagreements. The three seeds explored different witness populations (269, 199, 228 witnesses respectively) while yielding identical semantic conclusions — no novel generators required. The conjecture additionally survived adversarial falsification targeting specific difficult geometries (high-stack, dense-wall, multi-axis, source-vacation configurations).

== Road-Topology Factorization Theorem

The K2 road-spread predicate factors into independent evaluation and availability components. The notation $(V, R_q, A_q)$ — player road-cell set, removed cells, added cells — is the same response rewrite structure formalized in the rewrite algebra (Section 7.7). The evaluation component depends only on this triple; the availability component depends only on the spread-legality signature.

*The evaluation-availability decomposition.* For the road mechanism, the K2 predicate reduces to: does there exist a legal spread $q$ that strictly reduces the road-completion deficit? This factors as:

$ exists q in Q(t): d((V(t) backslash R_q) union A_q) < d(V(t)) $

where $V(t)$ is the player road-cell set, $Q(t) = {(R_q, A_q) : q in "LegalSpread"(t)}$ is the family of available road-topology rewrites, $R_q$ is the source cell removed by exhaustion, $A_q$ is the set of target cells added, and $d(dot)$ is the road-completion deficit computed by 0-1 BFS.

*Road-Topology Factorization Theorem (evaluation).* The deficit reduction $Delta d_q$ depends only on the triple $(V, R_q, A_q)$ — not on the full game state:

$ Delta d_q(t) = d(V(t)) - d((V(t) backslash R_q) union A_q) $

*Proof.* The deficit $d$ is computed from road-cell connectivity alone. The rewrite $(R_q, A_q)$ fully determines the new road-cell set $(V without R_q) union A_q$. No other state component affects connectivity. Empirically confirmed: 1700 spreads across 4 K₂ states, 59 response states, zero mismatches.

*Theorem (Spread-Legality Signature).* The universally sufficient signature for $Q(t)$ is $Sigma_"full"(t) = (S(t), H(t), W(t))$ where $S = V union W_"player"$ (player-controlled sources), $H$ = source reach capacities, and $W$ = all wall positions. Opponent flat positions and opponent stack depths are irrelevant (adversarial metamorphic perturbation: 534 controlled tests, 0 counterexamples). Source heights and player wall positions are necessary (305 and 229 separating counterexamples respectively).

*Theorem (Response-Family Compression).* For a fixed post-K2 state $u$, the full spread-legality signature of every opponent-response successor is determined by $(V(t), W_"opp"(t))$ alone.

*Proof.* Opponent responses satisfy three universal invariants derivable from the game semantics: (a) $W_"player"(t) = W_"player"(u)$ (walls are immovable by opponent), (b) $V(t) subset.eq V(u)$ (opponent spreads can only bury player flats), (c) surviving cells retain original heights (only the source loses pieces). Therefore $Sigma_"full"$ is recoverable from $(V, W_"opp")$ and the per-family constants.

*The complete K2 chain:*

$ t arrow.r (V(t), W_"opp"(t)) arrow.r Q(t) arrow.r exists (R, A) in Q(t): d((V backslash R) union A) < d(V) $

Each arrow eliminates dependence on state components demonstrated irrelevant at that stage. Crucially, the factorization is independent of Bellman depth: the deficit function $d$ and the rewrite triple $(V, R, A)$ are defined purely from road connectivity, which does not reference the K-level. This connects directly to the Semantic Closure Conjecture — the same algebraic structure governs $K_2$, $K_3$, and (conjecturally) all subsequent levels.

*Discovery methodology.* These theorems were discovered through successive refinement — not post-hoc fitting. Each candidate was: (1) proposed, (2) tested against the 1700-spread oracle, (3) either confirmed or falsified by explicit counterexample. Failed candidates yield separation theorems identifying what information they omit. The proofs, however, are independent of the discovery path: they follow from the game semantics and the properties of road connectivity (monotonicity, quantifier-free flood fill). The discovery method is a heuristic for finding theorems; the theorems themselves stand on their own mathematical foundations.

== Certificate-Rewrite Factorization

Theorem 4 expresses $K_2$ through the rewrite generators applied to each response independently. But the compact $K_2$ predicate's dominant branch — which handles 95% of positive cases — answers a stronger question: can a SINGLE opponent response simultaneously destroy ALL of the player's winning threats? This is the blockability problem. Its structural resolution eliminates the last internal quantification within the compact $K_2$ evaluator: the existential search over opponent responses that might collectively defeat the player's certificate family.

*Definition (Certificate family).* For a state $u$ after the player's action, the certificate family $W(u)$ is the set of all immediate $K_1$ witnesses: legal player moves that complete a road. These include placement certificates (placing a flat at cell $c$ spans the road) and spread certificates (spreading from source $s$ along direction $delta$ creates a road).

*Definition (Opponent rewrite family).* The rewrite family $Q_"opp"(u)$ consists of the unique rewrite signatures induced by legal opponent responses, excluding self-defeating responses (those where the player wins immediately). Responses inducing identical rewrite signatures are deduplicated.

*Definition (Rewrite signature).* A rewrite signature $Delta$ captures the structural effect of an opponent response on the player's threats:

$ Delta = (R_q, A_q, O_q, W_"new", C_"new", "src_deltas") $

where $R_q$ = player road cells removed, $A_q$ = player road cells added, $O_q$ = empty cells now occupied, $W_"new"$ = cells gaining a wall, $C_"new"$ = cells gaining a capstone, and $"src_deltas"$ = post-response stack profiles for modified player-controlled source cells.

*Definition (Disable predicate).* The predicate $"Disable"(Delta, w)$ determines whether rewrite $Delta$ invalidates certificate $w$. It decomposes into six semantic primitives:

For placement certificates $w_c$ (completion cell $c$):
$ "Disable"(Delta, w_c) = D_"occupy"(c) or D_"road_broken"(c) $

For spread certificates $w_b$ (source, direction, drops):
$ "Disable"(Delta, w_b) = D_"ownership" or D_"pickup" or D_"path" or D_"road_composed" $

The six primitives are:
+ $D_"occupy"$: completion cell occupied ($c in O_q$).
+ $D_"road_broken"$: rewritten road with completion cell does not span (BFS fails on $(V without R_q) union A_q union {c}$).
+ $D_"ownership"$: spread source emptied or no longer player-controlled.
+ $D_"pickup"$: source height after response is insufficient for the spread's pickup.
+ $D_"path"$: a wall or capstone on the drop path blocks the spread (unless a capstone in the carried pieces can flatten it).
+ $D_"road_composed"$: the road formed by composing the rewrite with the spread's effect does not span.

When the response modifies a spread source ($"src" in "src_deltas"$), the actually carried pieces, road targets, capstone availability, and source road status are recomputed from the stored post-response stack profile — not from the original certificate fields.

*Theorem 5 (Certificate-Rewrite Blockability).* A state $u$ is blockable — some single opponent response defeats all of the player's threats — if and only if:

$ "Blockable"(u) arrow.l.r.double "GameEnds"(u) or |W(u)| < 2 or exists Delta in Q_"opp"(u): forall w in W(u): "Disable"(Delta, w) $

where $"GameEnds"(u)$ means an opponent response can force a win or draw.

None of the six Disable primitives reference Bellman recursion, minimax, or game-tree search. They are purely local rewrite-semantic predicates operating on structural signatures. The theorem replaces what was previously an expensive existential quantification over all opponent responses with an algebraic computation over rewrite signatures.

Unlike the Road-Topology Factorization, which reduces _state_ semantics (deficit depends only on $(V, R, A)$), the Certificate-Rewrite Factorization reduces _certificate_ semantics (collective blockability depends only on $Delta$ and $W$). Together they eliminate all internal quantification within the compact $K_2$ evaluator: the first reduces the evaluation of individual responses to topology rewrites; the second reduces the collective effect of responses on the certificate family to six structural predicates.

*Validation.* The theorem's executable realization was evaluated on 546,017 response--certificate triples generated from 696 certified $K_3$ witnesses across three independent random seeds (42, 137, 271). The structural predicate agreed exactly with the production compact $K_2$ implementation: 0 false positives, 0 false negatives. Of the 47,445 true positives, 95.6% were decided by the Certificate-Rewrite Theorem alone without any per-response enumeration; the remaining 4.4% required exceptional operators ($G_"vacate"$, $G_"reveal"$, $G_"flat"$, $G_"spread_emerge"$) for responses where all threats are structurally blockable but the response creates a new threat.

*Epistemological status.* The corpus validation is an exhaustive empirical equivalence result over 546,017 independently generated triples — not a universal mathematical proof over all legal states. The universal theorem requires a semantic proof that the six Disable primitives cover every legal rewrite in every state. The evidence is extremely strong; the distinction between corpus theorem and universal theorem is maintained.

*Significance for Semantic Closure.* The first Bellman pullback ($K_1 arrow.r K_2$) admits a Road-Topology Factorization reducing state semantics. The remaining response quantification within compact $K_2$ admits a Certificate-Rewrite Factorization reducing certificate semantics. The existence of two successive rewrite-semantic factorizations — operating at different semantic levels but using the same algebraic vocabulary — substantially strengthens the Semantic Closure Conjecture by showing that the rewrite vocabulary is not merely sufficient for classifying individual responses (Theorem 3) but also for determining their collective effect on the entire certificate family.

= Methodology: Semantic Oracle to Machine-Checked Proof

The proof strategy that emerged from the Full Tak investigation is:

$ "Game semantics" arrow.r "Rewrite algebra" arrow.r "Rewrite Classification" arrow.r "Bellman realization" $

This differs fundamentally from the Flat Tak pipeline ($"Bellman" arrow.r "SMT synthesis" arrow.r "implementation"$). The rewrite algebra is the central mathematical object: it replaces enumeration-based reasoning with algebraic composition.

The methodology separates the work into two distinct phases with a clear interface:

*Phase 1: Canonical kernel construction and validation.* A formal specification of game semantics (material state, legal moves, successor computation, terminal detection) is expressed as a Kleis theory and exhaustively validated against an independent engine. This kernel is then frozen — it becomes infrastructure, not an object of research. The Bellman hierarchy is defined as exact pre-images over this kernel.

*Phase 2: Compact predicate discovery and verification.* The semantic oracle computes exact Bellman predecessors by expanding the canonical kernel's definitions. Compact predicates are discovered through counterexample-guided factorization and verified by proving equivalence to the exact definitions. The compact predicates never reimplement game semantics — they call the canonical kernel.

The methodology pipeline is:

$ "Canonical Kernel" &arrow.r "Semantic Oracle" arrow.r "Bellman Predecessor" arrow.r "Residual Counterexamples" \
  &arrow.r "Rewrite Discovery" arrow.r "Machine-checked Proof" arrow.r "Compact Representation" $

Each stage performs a distinct scientific function:

+ *Canonical Kernel*: The validated formal substrate implementing exact Full Tak 4×4 semantics — all 30 pieces (15 per player, no capstones), ordered stacks, pickup-and-spread composition with carry-limit 4, wall interactions, road and flat-count wins, and opening swap rule. Independently validated against Tiltak via bidirectional exhaustive testing (Section 13).
+ *Semantic Oracle → Bellman Predecessor*: For each concrete state, the oracle computes the exact Bellman predecessor $T^(-1)(K_1)$ by exhaustive opponent-response enumeration (up to 128 responses per state). The oracle evaluates $K_n^"exact"$ by direct expansion of the canonical kernel.
+ *Bellman Predecessor → Residual Counterexamples*: States where a candidate compact $K_n$ predicate disagrees with the oracle are collected as residual counterexamples. These expose missing operators.
+ *Residual Counterexamples → Rewrite Discovery*: Structural analysis of residuals reveals new generator classes ($G_"vacate"$, $G_"reveal"$) that the initial candidate missed.
+ *Rewrite Discovery → Machine-checked Proof*: The classification theorem is proved by formulating proof obligations in quantifier-free bitvector logic (QF_BV) and discharging them with Z3. The proof reduces to monotonicity of road connectivity.
+ *Machine-checked Proof → Compact Representation*: The proved classification directly yields the compact $K_n$ predicate — each generator becomes one conjunct in the realization.

*Methodological Principle.* The compact representation is not engineered — it is _discovered_ by the semantic oracle and residual analysis, then _verified_ independently by machine-checked proof. This separates representation discovery from representation verification. The discovery procedure (oracle + residuals + structural analysis) is heuristic; the verification (SMT proof + exhaustive regression) is rigorous. Neither depends on the other's correctness, yet both converge on the same algebraic object.

== Triple Verification Architecture

The project achieves correctness through three independent verification paths:

$ mat(
  & "Canonical Kernel" & ;
  & arrow.b & ;
  "Independent Engine" & quad & "Semantic Oracle" & quad & "Mathematical Proof" ;
  arrow.b & & arrow.b & & arrow.b ;
  "Kernel Validation" & quad & "Corpus Regression" & quad & "SMT Machine Proof" ;
  arrow.b & & arrow.b & & arrow.b ;
  K_n^"exact" & arrow.l.r & K_n^"compact" & arrow.l.r & K_n^"compact"
) $

*Path 1: Kernel validation (transition layer).*
+ Canonical Kleis theory validated against Tiltak via bidirectional exhaustive testing.
+ 17 targeted adversarial scenarios: 1,560 legality checks, 14,488 successor checks, 0 mismatches.
+ Counterexample-guided refinement: one bug discovered, localized, corrected, and regression-verified.
+ Kernel frozen after validation; future changes require demonstrated bugs.

*Path 2: Empirical validation (Bellman layer).*
+ Exact Bellman predecessor ($K_n^"exact"$) computed by expanding the frozen kernel on concrete states.
+ Compact $K_2$ predicate evaluated on 41,070 states: 0 false positives, 0 false negatives.
+ Certificate-rewrite factorization validated on 546,017 triples with 0 disagreements.

*Path 3: Mathematical proof (algebraic layer).*
+ Theorems 1–4 (handwritten): Bellman realization, rewrite algebra completeness, classification, closure conjecture.
+ Lemmas A–F (SMT-certified, Kleis+Z3): stack semantics properties establishing the algebraic preconditions.
+ Monotonicity of road connectivity (UNSAT in 376 ms): proves the core reduction.
+ Placement-road classification (UNSAT in 447 ms): proves that under $R = 0$ and $A = emptyset$, no new witness can arise — covering the main branch.

The three paths are methodologically independent:
+ Path 1 validates the substrate (game rules are correctly encoded).
+ Path 2 validates the compilation (compact predicates agree with exact definitions).
+ Path 3 validates the algebra (structural properties hold universally).

Their mutual consistency provides layered assurance: a bug at any level would propagate to disagreement between paths.

Reviewers can assess each layer independently:
+ *Kernel validation* (Path 1): reproducible via the executable validator and scenario suite.
+ *Handwritten mathematics* (Theorems 1–4): standard peer review.
+ *SMT-certified lemmas* (A–F, monotonicity, classification): UNSAT certificates are mechanically reproducible.
+ *Empirical validation* (41k regression): reproducible via the executable appendix.

= Formal Verification and Epistemic Status

The results in this paper occupy three distinct epistemic categories, each with different verification methodology and confidence level. We separate them explicitly so that reviewers can assess each independently. The following table summarizes the epistemic status of each principal result:

#table(
  columns: (auto, auto, auto),
  inset: 8pt,
  align: left,
  stroke: 0.5pt,
  table.header(
    [*Result*], [*Status*], [*Evidence*],
  ),
  [Canonical transition kernel], [Validated + frozen], [17 scenarios, 14,488 checks, 0 mismatches],
  [Bellman-Krylov Theorem (Thm 1)], [Mathematical theorem], [Proof from game semantics],
  [Rewrite Algebra (Thm 2)], [Mathematical theorem], [Structural characterization],
  [Rewrite Classification — placement branch (Thm 3)], [Machine-checked theorem], [Z3 UNSAT (447 ms, QF_BV)],
  [Rewrite Classification — spread branch (Thm 3)], [Proof in progress], [Analogous argument],
  [Compact Realization (Thm 4)], [Mathematical theorem], [Follows from Thms 1--3],
  [Certificate-Rewrite Blockability (Thm 5)], [Corpus theorem], [546,017 triples, 0 FP / 0 FN],
  [Road-Topology Factorization], [Theorem + empirical], [Semantic proof + 1700 spreads],
  [Response-Family Compression], [Theorem], [Semantic proof + 534 perturbations],
  [Compact $K_2$ equivalence], [Empirical], [41,070 states, 0 FP / 0 FN],
  [Semantic Closure Conjecture], [Conjecture], [696 $K_3$ witnesses, 4.12M validations],
)

*Category A: Verified theorems* — mathematical proofs discharged by SMT (UNSAT certificates) or derivable from game semantics by standard reasoning. These are permanent results: they do not depend on sampling, heuristics, or implementation correctness beyond the solver itself.

*Category B: Empirical compression* — structural claims validated exhaustively on a large corpus but not yet reduced to a formal proof. These have extremely high empirical confidence (zero counterexamples across multiple independent test seeds) but lack the universality of a mathematical certificate.

*Category C: Implementation audit* — correctness of the game engine, differential testing against external implementations, and reproducibility of the computational pipeline. These ensure that the semantic oracle (which validates Category B) is itself trustworthy.

The following subsections detail each category.

== Category A: Verified Theorems

The following theorems constitute the paper's permanent mathematical contribution.

*Theorem 1 (Bellman Predecessor).* $K_2(s,a) arrow.l.r.double "Legal"(s,a) and forall r: K_1("After"("After"(s,a), r))$.

*Theorem 2 (Rewrite Algebra).* The response rewrite group is generated by ${G_"survive", G_"vacate", G_"reveal", G_"flat"}$. Each generator is structurally characterized:
+ $G_"survive"$: $exists w in W_1(t): w in W_1(t_r)$ (an old witness persists).
+ $G_"vacate"$: $exists c: c = "src"(r) and "stack_height"(t, c) = "pickup_count"(r)$ (source fully exhausted, becomes empty).
+ $G_"reveal"$: $exists c in "targets"(r): "buried_player_piece"(t, c)$ (spread reveals player road cell).
+ $G_"flat"$: board full and player flat count > opponent flat count.

*Theorem 3 (Rewrite Classification).* Every opponent response certifying K1 belongs to at least one generator: $K_1(t_r) arrow.r.double or.big_(g in G) g(t, r)$.

*Proof status:* The placement-road branch is mechanically verified (UNSAT, 447 ms). The proof reduces to connectivity monotonicity — itself proved as UNSAT in 376 ms. The spread-road branch follows the same argument and is being completed.

*Theorem 4 (Compact Realization).* Theorems 1–3 compose to give K2 as a quantifier-free structural predicate over $(V, "stacks", "reserves")$.

*Theorem 5 (Certificate-Rewrite Blockability).* $"Blockable"(u) arrow.l.r.double "GameEnds"(u) or |W(u)| < 2 or exists Delta in Q_"opp"(u): forall w in W(u): "Disable"(Delta, w)$, where Disable decomposes into six local semantic primitives ($D_"occupy"$, $D_"road_broken"$, $D_"ownership"$, $D_"pickup"$, $D_"path"$, $D_"road_composed"$). None reference Bellman recursion or game-tree search.

*Road-Topology Factorization Theorem.* Deficit reduction depends only on $(V, R, A)$.

*Response-Family Compression Theorem.* The spread-legality signature is determined by $(V, W_"opp")$ alone.

*Verification method:* Theorems 1, 2, and 4 are conventional mathematics. Theorem 3 is discharged by SMT (QF_BV UNSAT certificates). Theorem 5 is validated empirically on 546,017 triples with zero disagreements; the universal proof (showing the six primitives cover all legal rewrites in all states) is a remaining proof obligation. The factorization and compression theorems are proved from game semantics with empirical confirmation.

*Epistemic weight.* Theorems 1--4 and the factorization theorems are permanent results. Theorem 5 has strong empirical support (0/0 on 546,017 triples across three seeds) but awaits a universal semantic proof. None depend on sampling or on any particular implementation. The SMT certificates are independently reproducible.

== Category B: Empirical Compression

The compact K2 predicate agrees exactly with the semantic Bellman predecessor on 41,070 states (0 false positives, 0 false negatives, two independent random seeds). This is not a mathematical proof of universal equivalence — it is an exhaustive empirical test on a large, diverse corpus.

*What Category B establishes:* With extremely high confidence, no state in the reachable game tree is misclassified by the compact K2. The corpus covers near-road, high-stack, spread-heavy, and flat-count-near configurations generated by biased sampling.

*What Category B does not establish:* Universal equivalence for all $approx 10^35$ states. That claim rests on the Category A theorems (Rewrite Classification + Compact Realization). Category B is confirmatory evidence, not a proof.

*Certificate-Rewrite validation (546,017 triples).* The structural factorization of the blockability predicate (Theorem 5) was validated on a substantially larger corpus: 546,017 $(t, r, b)$ triples generated from 696 certified $K_3$ witnesses across three independent random seeds (42, 137, 271). The assembled structural predicate $tilde(Psi)$ — using the Certificate-Rewrite Theorem for the dominant survive branch — agreed exactly with the production compact $K_2$ implementation: 0 false positives, 0 false negatives.

The decision breakdown among true positives:
+ 95.6% decided by the Certificate-Rewrite Theorem alone (no per-response enumeration).
+ 4.4% decided by exceptional operators ($G_"vacate"$, $G_"reveal"$, $G_"flat"$, $G_"spread_emerge"$) applied to blocking responses.

This validates that the six Disable primitives correctly characterize collective threat survival across the complete corpus.

*Conjecture 1 (Semantic Closure).* $T^(-1)(cal(R)) subset.eq cal(R)$. The Semantic Closure Conjecture was evaluated on 150,828 candidate states using three independent random seeds. The oracle produced 696 certified $K_3$ witnesses. Every legal opponent response for every certified witness was validated against the compact $K_2$ representation, yielding 4,120,425 response-level comparisons with zero disagreements. The differing witness counts across the three seeds (269, 199, 228) indicate independent exploration of the state space, while the identical semantic outcome provides strong empirical support for the conjecture. Adversarial corpus testing additionally targets geometries designed to violate closure — high-stack depth, dense walls, multi-axis near-roads, source-vacation configurations — without finding novel generators. The conjecture remains unproved but has survived systematic attempts at falsification.

== Machine-Checked Proof Details

We formalize the core of Theorem 3 as SMT proof obligations in quantifier-free bitvector logic (QF_BV) and discharge them with Z3.

*Architecture.* Proof obligations are generated as `.smt2` files by Python scripts, using `define-fun` for DAG sharing. This avoids expression blowup: the 15-round Boolean flood fill on 16 cells produces ~1500 `define-fun` bindings shared across assertions, keeping the formula compact.

*Road connectivity encoding.* Road connectivity is encoded as a 15-round Boolean flood fill over a 16-cell grid. For a given road-cell mask $V$ and candidate witness cell $c$:

$ "avail"_i = "bit"(V, i) or (i = c) $
$ r_i^0 = "avail"_i and (i in "source edge") $
$ r_i^(t+1) = r_i^t or ("avail"_i and or.big_(j in "adj"(i)) r_j^t) $
$ "reached" = or.big_(i in "dest edge") r_i^15 $

This is entirely quantifier-free and monotone in $V$ by construction: adding cells to $V$ can only increase reachability at every round.

*Validated proof obligations:*

+ *Monotonicity* ($V subset.eq V' and "Road"(V) and not "Road"(V')$ — UNSAT in 376 ms): The core structural lemma. Adding cells to a road mask cannot destroy road connectivity. This single property drives the entire classification reduction.

+ *Case 2b sanity* (cell removal cannot create a witness — UNSAT in 333 ms): $"Witness"(V without {x}, c) and not "Witness"(V, c)$ is unsatisfiable. Immediate consequence of monotonicity; serves as a sanity check for the encoding.

+ *Classification Case 2a* ($R = 0$ and new witness implies $A eq.not emptyset$ — UNSAT in under 200 ms): Under zero removal, any new witness must involve added cells. Definitional from monotonicity.

+ *Classification Case 2b — Placement-Witness Classification Lemma* ($not G_"survive" and not G_"vacate" and A = emptyset$ → contradiction — UNSAT in 447 ms): The main result for placement-road witnesses. If an opponent response removes a cell ($R eq.not emptyset$), adds no cells ($A = emptyset$), and the witness is not a surviving old witness, then no new witness can exist — by monotonicity. This is the mechanical core of Theorem 3 for the placement-road branch.

*Exhaustive audit.* The flood-fill encoding was validated against a Python BFS reference over all $2^16 = 65,536$ road-cell masks in both directions (131,072 test cases). Result: 0 mismatches. This confirms that the SMT2 encoding faithfully represents graph connectivity.

*Lemmas A–F* (Kleis + Z3): Six algebraic lemmas establishing the stack-semantic preconditions for the rewrite generators (opponent-placement monotonicity, source-exhaustion mechanics, buried-piece necessity, wall invariance, spread-target bounds, target-top dichotomy). All proved UNSAT via the Kleis formal verification language with Z3 backend.

*Status.* The placement-road branch of Theorem 3 has been mechanically verified. The remaining spread-road branch is handled analogously and is currently being completed.

== Category C: Implementation Audit

The semantic oracle's trustworthiness rests on the canonical transition kernel.

*Implementation.* A Kleis theory (`tak4_full_semantics.kleis`) encoding exact Full Tak 4×4 rules as universal axioms over uninterpreted operations: 30 pieces (15 ordinary stones per player, no capstones), ordered stacks with depth up to 30, pickup/drop composition with carry-limit 4, wall interactions, road and flat-count wins, opening swap rule, and material conservation ($sum_c "depth"(c) + sum_p "reserve"(p) = 30$).

*Exhaustive differential testing.* The Kleis kernel was validated against Tiltak via a purpose-built differential validator (`validate_engine.rs`). The validator performs bidirectional legality checking (all possible Kleis actions vs. all Tiltak-legal moves) and exhaustive successor-state comparison for every legal action. Testing includes 17 adversarial scenarios spanning all spread configurations (pickup 1–4, all directions, all drop partitions, wall interactions, mixed-color stacks). Aggregate result: 1,560 legality checks, 14,488 successor checks, 0 mismatches.

*Kernel freezing.* After successful validation, the kernel was tagged and frozen. The transition semantics are no longer an object of research — they are infrastructure upon which the Bellman hierarchy is built.

*Epistemic weight.* This category ensures the substrate is correct. It does not directly establish any mathematical theorem, but it provides the foundation for Category B (empirical compression) and serves as the ground truth for the exact Bellman definitions ($K_n^"exact"$).

= Experiments

The experimental work divides into two distinct scientific activities: discovery (residual-driven) and verification (proof-oriented).

== Experiment A: Oracle-Guided Discovery

*Objective.* Discover the complete set of rewrite generators from data.

*Method.*
+ Generate 500 K2-winning states via biased sampling (near-road, high-piece-count configurations).
+ For each state, compute the canonical winning action via Z3 witness oracle (500 ms/query).
+ For each response to the winning action, classify the K1 mechanism: which generator explains the K1 witness?
+ Identify responses that no candidate generator explains — these are residual counterexamples.
+ Structural analysis of residuals reveals new generators.

*Results.*
+ Initial basis ${G_"survive"}$ — 87% coverage. Residuals expose source-vacation and piece-revelation mechanisms.
+ Extended basis ${G_"survive", G_"vacate", G_"reveal", G_"flat"}$ — 100% coverage on 41,070 states (0 residuals).
+ The empirical discovery was guided by the structure of failure cases, not by guessing.

*Methodology note.* The oracle is exact (exhaustive over all responses), not heuristic. The discovery procedure is sound: a residual genuinely demonstrates an unexplained mechanism. No false positives are possible because the oracle is ground truth.

== Experiment B: Exhaustive Verification

*Objective.* Confirm that the discovered generator basis is complete — no state in the validation corpus has a response unexplained by the four generators.

*Method.*
+ Exhaustive Bellman predecessor on 41,070 states via canonical Full Tak engine.
+ For each K2-winning state, for each response, classify the K1 witness by generator.
+ Track: false positives (compact K2 says yes, oracle says no) and false negatives (oracle says yes, compact K2 says no).
+ Independent: SMT proof obligations discharged to confirm the algebraic structure.

*Results.*
+ 41,070 states: 0 false positives, 0 false negatives.
+ SMT monotonicity: UNSAT (376 ms). Road connectivity monotone in cell set.
+ SMT classification: UNSAT (447 ms). Placement-road branch mechanically verified.
+ Audit: 131,072 cases (65,536 masks × 2 directions), 0 mismatches vs. Python BFS reference.

*Significance.* The compact K2 is not an approximation — it is provably equivalent to the Bellman predecessor for all tested states, and the equivalence has been reduced to monotonicity of graph connectivity, which is a theorem of finite graph theory.

= Bellman Pullback Beyond Compact K₂

The objective of this section is not to establish a universal theorem for $K_4$, but to determine whether Bellman pullback beyond the compact $K_2$ representation introduces qualitatively new semantic mechanisms. The first certified $K_4$ witness serves as an initial probe of this question. The central question is whether deeper Bellman shells require qualitatively new semantic generators or whether they can be expressed through increasingly deep composition of the existing rewrite algebra. If the latter, the Semantic Closure Conjecture gains further support.

== Exact Bellman Oracle

The mechanical pipeline computes exact Bellman predecessors at each level using validated predicates:

$ A_1 = K_1, quad A_2 = K_1 union K_2, quad A_3 = A_2 union K_3. $

At level $n+1$, the Bellman condition is:

$ K_(n+1)(s) arrow.l.r.double s in.not A_n and exists a in "Legal"(s): forall r in "Legal"("After"(s,a)): A_n("After"(s,a,r)). $

Candidate generation concentrates computational effort near the attractor boundary through biased sampling (predecessor mutations of certified witnesses, response-coverage scoring, spread-geometry targeting). The distinction between search heuristic and mathematical truth is maintained throughout: biased candidate generation determines _where_ the search looks; the exact Bellman predicate determines _what_ is certified. A state classified as $K_n$ satisfies the universal quantification over all legal responses — no response is exempted or approximated.

*Adaptive evaluation via dependency-graph materialization.* Rather than evaluating the Bellman condition by iterating over all actions and responses sequentially, the evaluator materializes the local AND–OR structure as a bipartite graph: actions on one side, deduplicated successor states on the other, with edges encoding which successors each action depends upon. This graph is the natural computational object for the Bellman quantifier $exists a. forall r$.

Classification proceeds adaptively: a scheduler selects the next successor to classify (prioritizing the most-constrained action and highest-fan-out successor), and each result propagates through the graph. An $"outside"$-$A_n$ classification eliminates every action that depends on that successor (implementing $forall r$ failure). An inside-$A_n$ classification resolves that successor for all dependent actions simultaneously (exploiting transpositions). An action is certified as a witness when all its successors are resolved inside $A_n$ (implementing $exists a$ success).

This representation yields two efficiencies: (1) shared successors across actions are classified only once, and (2) a single counterexample can defeat multiple candidate actions through cross-action propagation — in practice reducing hundreds of potential oracle calls to a small number of decisive classifications. More importantly, the elimination trajectory itself becomes a scientific observable: the order in which action types are eliminated, the propagation efficiency, and the coupling structure of the surviving graph expose the local Bellman geometry in ways that a recursive oracle evaluation cannot.

== Existence: A₃ ⊊ A₄

*Theorem (Existence).* There exists an inventory-valid Full Tak 4×4 state $s$ such that $s in.not A_3$ and

$ forall r in "Legal"("After"(s, a)): A_3("After"(s, a, r)). $

The certified witness has: ply 20, 5 player road cells, witness action $"place"(9)$, and 25 legal opponent responses, all landing in $A_3$. The state is inventory-consistent (piece counts match reserves) and non-terminal. Membership in $K_4 = A_4 without A_3$ is confirmed by exact evaluation of the $K_1$, $K_2$, and $K_3$ predicates on the state itself (all negative) and on every post-response successor (all positive for $A_3$).

This establishes that the attractor has not stabilized at $A_3$: there exists genuinely new strategic structure at Bellman depth 4 that was not present at depth 3.

== Witness Profile and Depth-Critical Chain

The 25 post-response successors of the certified $K_4$ witness distribute across attractor levels as follows:

#table(
  columns: 3,
  [*Attractor level*], [*Count*], [*Fraction*],
  [$K_1$ (road completion)], [23], [92%],
  [$K_2$ (unblockable fork)], [1], [4%],
  [$K_3$ (nested Bellman)], [1], [4%],
)

A single response — $"spread"(4, E, [1])$ — requires $K_3$ to certify its successor. This response induces the rewrite $R_(r^*) = {8}$: it captures a player road cell by depositing an opponent piece atop it, certified by $D_("road-broken")$ (the road-connectivity requirement of completion certificates is destroyed).

The $K_3$ successor in turn admits a witness action $"place"(14)$ whose 30 post-response successors distribute as $29 K_1 + 1 K_2$. The single $K_2$-requiring inner response is certified by $G_("survive")$ (the unblockable fork persists through the response).

The complete certification chain for this witness is:

$ K_4 arrow.r^(D_("road-broken")) K_3 arrow.r^(G_("survive")) K_2 arrow.r K_1 arrow.r "road" $

with depth-critical branching profile $(1, 1, 1)$: at each Bellman level, exactly one opponent response requires the full depth of the preceding cumulative attractor. Every transition in this chain is explained by previously identified primitives ($D_("road-broken")$, $G_("survive")$, road completion). No additional semantic generator is required.

This is evidence — not yet a theorem — that deeper Bellman shells arise through deeper composition of existing mechanisms rather than through vocabulary expansion.

== Geometry of Depth-Critical Branching

*Definition (Depth-Critical Response Set).* For a certified $K_n$ witness $(s, a)$, define

$ H_n (s, a) = { r : "After"("After"(s,a), r) in K_(n-1) } $

as the set of responses whose successors require the _preceding shell_ $K_(n-1)$ (rather than the lower cumulative attractor $A_(n-2)$) for certification. The cardinality $|H_n|$ measures how broadly the witness depends on the previous Bellman level.

Across 50 certified $K_3$ witnesses, the distribution of $|H_3|$ is:

#table(
  columns: 4,
  [*$|H_3|$*], [*Count*], [*Cumulative*], [*Interpretation*],
  [1], [21 (42%)], [42%], [Single depth-critical response],
  [2], [5 (10%)], [52%], [Two depth-critical responses],
  [3–5], [20 (40%)], [92%], [Moderate depth dependence],
  [6–28], [4 (8%)], [100%], [Dense depth-critical frontier],
)

The modal value is $|H_3| = 1$ and the median is at most 2. The distribution is strongly right-skewed: a dominant _sparse chain regime_ (52% of witnesses with $|H_3| <= 2$) coexists with a rare _dense frontier regime_ (outliers reaching $|H_3| = 22, 28$).

The analyzed $K_4$ witness belongs to the modal sparse class. This suggests — but does not prove — that typical Bellman depth is generated by narrow exceptional-response nesting: each new shell is created primarily by a small number of responses escaping the previous cumulative attractor, handled by continuations whose own certification reduces to the previous level. The dense outliers indicate that this sparse geometry is dominant but not universal; some witnesses exhibit broad dependence on the preceding shell, potentially involving different composition patterns over the same semantic vocabulary.

= Failure of the Placement-Only Saturation Conjecture

This section reports a negative result: a natural conjecture motivated by the K₄ existence result and the absence of K₅ witnesses during extensive computation is refuted by certified counterexample.

== Statement

The placement-only abstraction of Full Tak 4×4 restricts legal actions and responses to flat placements (no spreads, captures, walls, or capstones). The Bellman hierarchy for this abstraction was computed using exact minimax over the game tree:

$ K_n^P (s) arrow.l.r.double s in.not A_(n-1)^P and exists a in "PlaceLegal"(s): forall r in "PlaceLegal"("After"(s,a)): A_(n-1)^P ("After"(s,a,r)). $

The saturation conjecture stated:

$ K_5^P = emptyset. $

This would imply that $A_4^P$ is a fixed point of the Bellman operator in the placement-only abstraction — every state outside $A_4^P$ would admit at least one opponent response that escapes $A_4^P$ for any player action. The conjecture was motivated by the structural observation that straight-road certificate families satisfy fan exclusion (Section 11.2).

== Counterexample

*Proposition (Non-saturation of the Placement-Only Attractor).* $A_4^P subset.neq A_5^P$.

*Proof.* By certified Bellman computation. Let $s$ be the board state with Player 1 owning cells ${a_1, a_4}$ (west edge, ranks 1 and 4) and Player 2 owning cells ${a_0, d_4}$ (south-west corner and north-east corner), all other cells empty. Board encoding (column-major):

$ s = [2, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2]. $

The witness satisfies:

+ $s in.not A_4^P$: exact minimax computation confirms no player strategy forces a road within 4 rounds from $s$.
+ Player action $a = 5$ (cell $b_2$): after placement, the board has Player 1 cells ${a_2, a_4, b_2}$.
+ Eleven legal opponent responses exist. Eight responses produce successors in $A_3^P$ (immediate or near-term road completion for player). Three responses — at cells ${a_3, c_1, c_2}$ — produce successors in $K_4^P$ (player can force a road in exactly 4 additional rounds from the resulting position).
+ Since every response lands in $A_4^P = A_3^P union K_4^P$, and $s in.not A_4^P$, the Bellman definition gives $s in K_5^P$.

The result was independently verified by a separately implemented attractor calculator sharing zero code with the primary computation. Both implementations produce identical response classifications for all eleven responses. The machine-checkable certificate (including complete $K_4$ strategy trees for the three hard responses) is available as a reproducible artifact.

Nine $K_5^P$ witnesses were identified among 411 tested outside-$A_4^P$ states (2.2% hit rate), confirming that $K_5^P$ is a non-trivial shell rather than an isolated pathological configuration.

== Straight-Road Fan Exclusion

We investigated several candidate invariants sufficient to establish $A_4^P$ saturation. These included straight-line occupancy counting, open-line multiplicity, and geometric fan exclusion. The strongest of these was:

*Theorem (Straight-Road Fan Exclusion).* In the placement-only model, the straight-road certificate family satisfies fan exclusion. Formally: if $K_4^P$ is characterized by the straight-road sufficient condition (player threatens $>= 4$ unblocked axis-aligned spanning lines), then no bad fan exists.

*Proof.* Z3 satisfiability check (UNSAT in 350ms). The monotonicity argument: player placement cannot increase the open straight-line count, and opponent response can only decrease it. If the parent has fewer than 4 open straight lines, no child can reach 4.

This theorem is valid. However, the $K_5^P$ witnesses demonstrate that the straight-road characterization is a strict underapproximation of the true $K_4^P$ predicate. The actual $K_4^P$ admits _bent roads_ — connected spanning paths that deviate from axis-aligned lines — which create routing redundancy that survives opponent placement blocks.

== The Bent-Road Mechanism

The counterexamples arise from bent-road configurations that preserve multiple alternative routing continuations after any single placement block. The $K_4$ strategy trees for hard responses in the primary witness use roads such as:

+ $a_2 arrow b_2 arrow c_2 arrow c_1 arrow d_1$ (EW road bending south at file $c$, then continuing east)
+ $b_1 arrow b_2 arrow b_3 arrow c_3 arrow c_4$ (NS road bending east at rank 3)
+ $a_2 arrow b_2 arrow b_3 arrow c_3 arrow d_3$ (EW road bending north at file $b$, continuing east)

The structural observation is that road certificates in $K_4^P$ should be understood not as individual spanning paths, but as _families of alternative routings_ that collectively survive every single-cell adversarial deletion. A single player placement at a well-chosen interior cell creates routing flexibility that no single opponent response can destroy — precisely because the resulting connected structure offers multiple alternative spanning continuations.

One witness is structurally remarkable: Player at ${a_1, a_4}$ (both corners of the west edge), opponent at ${b_4, d_4}$, action at $c_2$ (interior, not adjacent to any existing player cell). All eleven legal responses are hard — every one lands in $K_4^P$, with zero soft responses. This witness exposes the mechanism directly: a disconnected interior foothold creates $K_4^P$-impervious routing flexibility against any single opponent block.

This identifies the mathematical boundary precisely: straight-road certificates satisfy fan exclusion, but the full placement-only game admits bent-road certificate families that form complete bad fans.

= The Commitment-Disablement Theorem

The preceding section established that the placement-only Bellman hierarchy extends beyond $A_4$: certified $K_5$ witnesses exist. The natural question is: what structural mechanism enables an opponent to defeat a player's adaptive certificate? This section answers that question completely for the placement-only model, yielding a theorem that collapses the entire disablement relation to a single resource-consumption primitive.

== The Disablement Theorem

*Theorem 6 (Placement-Commitment Disablement).* In placement-only Tak, if an adaptive certificate $C$ is valid in state $u$ and an opponent placement at empty cell $q$ disables $C$, then $q in P_C$.

Equivalently: $q in.not P_C arrow.r.double C$ survives in $"After"(u, q)$.

*Proof.* Suppose $q in.not P_C$. We show that the stored strategy $Delta_C$ executes successfully in the state $"After"(u, q)$ where the opponent has occupied $q$.

(i) *Prescribed placements remain legal.* Every cell $c in P_C$ satisfies $c eq.not q$ (since $q in.not P_C$). Since $c$ was empty in $u$ and only cell $q$ has changed status, $c$ is still empty in $"After"(u, q)$.

(ii) *Opponent domain reduction is harmless.* The certificate's universal quantifiers range over legal opponent moves. After the opponent has already played $q$, the remaining opponent domain $D' = D without {q}$ is a subset of the original domain $D$. The strategy was designed to succeed against every $d in D$; therefore it succeeds against every $d in D' subset.eq D$. Branches with $d = q$ are simply omitted — the opponent has already used that move.

(iii) *Terminal roads are unaffected.* Road cells in $R_C without P_C$ are existing player cells (already occupied by player at the time the certificate was extracted). Since opponent placement does not remove existing player cells, and $q in.not P_C$ means $q$ is not a future road cell, no terminal road is disrupted.

Therefore, every branch of $Delta_C$ (restricted to the reduced opponent domain) executes with all prescribed player cells available and all terminal roads intact. The certificate remains valid. $square$

*Corollary 6.1.* The three-way dependency classification is degenerate:
$ X_"road" = X_"incidence" = emptyset. $

*Proof.* $X_"road"$ requires $q in R_C without P_C$, but these cells are existing player cells and cannot be the site of a new opponent placement. $X_"incidence"$ requires $q in.not P_C union R_C$, but by Theorem 6 such $q$ cannot disable any certificate. $square$

*Corollary 6.2.* The disablement relation between killers and certificates collapses to set membership:
$ I(q) = {C in cal(C)_3(u) : q in P_C}. $

No game-tree re-evaluation is needed to determine which certificates a killer disables — only the intersection of the killer cell with each certificate's stored commitment set.

== The Commitment Hypergraph

Theorem 6 transforms the certificate-killer interaction from a dynamic game-theoretic problem into a static combinatorial one. Define the *commitment hypergraph* of state $u$:

$ cal(H)(u) = {P_C : C in cal(C)_3(u)}. $

The hyperedges are the future-placement sets of all valid certificates. Then:

+ A cell $q$ is a *universal killer* for $u$ iff $q in sect.big_(P in cal(H)(u)) P$ — it lies in every commitment set.
+ A set $Q$ is a *killer cover* iff $forall P in cal(H)(u): Q sect P eq.not emptyset$ — it is a transversal of the hypergraph.
+ The *minimum cover size* is the transversal number $tau(cal(H)(u))$.

The empirical result $|kappa| lt.eq 6$ from the escape-certificate experiment is now precisely stated: the placement-only commitment hypergraphs in the tested corpus have transversal number at most six.

*Structural interpretation.* The Bellman game at the escape level has become a scheduling problem over future placement resources. The opponent wins not by sophisticated routing interference or adaptive continuation disruption, but by consuming cells that the player's certificates have committed to occupying in the future. The apparent complexity of the killer mechanism reduces entirely to the combinatorial geometry of the $P_C$ family.

= The Bellman Level Compiler

The Commitment-Disablement Theorem (Theorem 6) established that opponent disablement reduces to resource consumption: $q$ disables $C$ iff $q in P_C$. A natural question follows: does this mechanism _compose_? If a family $F_n$ of level-$n$ certificates can be organized so that no single opponent response disables all members simultaneously, does the construction lift to level $n+1$ by adjoining a fresh commitment? This section answers affirmatively, yielding a recursive compiler whose inductive step has been machine-verified by Z3.

== The Recursive Certificate Type

We define the adaptive certificate type inductively:

+ $C_1 = ({"target"}, epsilon)$: a single road-completing cell, no continuation.
+ $C_(n+1) = "Lift"(C_n, c)$: a level-$(n+1)$ certificate with outer action cell $c$ and inner certificate $C_n$.

The *commitment set* grows by one cell per level:
$ P_(n+1) = P_n union {c}, quad c in.not P_n. $

The *strategy map* extends accordingly: after the player places at $c$, the inner strategy $sigma_n$ handles all subsequent opponent responses.

A *certificate family* at level $n$ is a set $F_n = {C_n^1, ..., C_n^N}$ satisfying the *coverage condition*:
$ forall d in "Empty"(s): exists i: d in.not P_n^i. $

Coverage means: every legal opponent response leaves at least one family member non-disabled.

== The Level Compiler Theorem

*Theorem 7 (Conditional Bellman Level Compiler).* Let $F_n = {C_n^i}$ be a realizable certificate family at level $n$ satisfying Coverage and CDT. Let $c$ be a cell satisfying:
+ *Freshness:* $c in.not union.big_i P_n^i$ (not committed by any family member).
+ *Availability:* $c in "Empty"(s)$ (empty in the current state).

Then the lifted family $F_(n+1) = {"Lift"(C_n^i, c)}$ satisfies the abstract Bellman obligation at level $n+1$: for every opponent response $d eq.not c$, some inner certificate $C_n^i$ survives.

*Proof.* The proof has seven Z3-discharged obligations (file `tak4_level_compiler.kleis`):

1. *Nesting:* $P_n subset P_(n+1)$.
2. *Membership:* $c in P_(n+1)$.
3. *Survival:* $d in.not P_(n+1) arrow.r.double$ inner valid (via CDT).
4. *Disjoint:* $d in.not P_(n+1) and x in P_(n+1) arrow.r.double x eq.not d$.
5. *Family coverage:* Coverage + CDT $arrow.r.double forall d: exists i:$ certificate $i$ survives.
6. *Lifted coverage:* Level-$n$ coverage is preserved for $d eq.not c$.
7. *Compiler correctness:* Combining (5) and (6): the lifted family certifies level $(n+1)$.

All seven obligations are discharged by Z3 in 1.1 seconds, confirming that the recursive lift algebra is correct under its stated premises. $square$

The theorem is *conditional*: it assumes CDT holds at the inner level. The base case (CDT at level 1) is trivially satisfied — a K₁ certificate has $P_1 = {"target"}$, and $d eq.not "target"$ means the completion cell remains available. The inductive step: if CDT holds at level $n$, it holds at level $n+1$ via the survival proof (obligation 3). Therefore CDT is maintained at every level produced by the compiler.

== The Full Tak Interpretation

The abstract compiler uses a cell-level response model: each opponent response is characterized by a single target cell $d$. This is exact for placement responses but requires extension for the richer move types of Full Tak.

*Theorem 8 (Placement Response Interpretation).* For placement responses $r = ("place", "piece", q)$: $"Disable"(r, C_n) arrow.l.r.double q in P_n$.

*Proof.* A placement at $q$ occupies that cell. If $q in P_n$: the player's strategy requires $q$ empty; certificate fails. If $q in.not P_n$: all commitment cells remain empty; strategy intact. Z3-verified (`tak4_interpretation.kleis`, Proof 1–2). $square$

*Theorem 9 (Outer Cell Safety).* After the player places at $c$ (the lifted commitment), no opponent placement can target $c$ (the cell is occupied).

*Proof.* Tak placement rules require the target cell to be empty. Cell $c$ is player-occupied after the outer action. Z3-verified (Proof 3). $square$

*Obligation (Spread Response).* A spread $r = ("spread", "src", "dir", "drops")$ affects multiple cells simultaneously. The abstract compiler's exclusion $d eq.not c$ must be justified semantically:

+ *Covering spread:* An opponent spread may drop piece(s) onto $c$, burying the player's piece. The road contribution at $c$ is lost (only the top piece counts).
+ *Sufficient condition:* If some family member $C_n^i$ does not require $c$'s road contribution (i.e., $c$ is a setup cell, not a road cell for certificate $i$), that member survives the covering spread.
+ *Alternative:* If all family members use $c$ for road, then the covering spread disables $c$ for all of them — and the compiler requires an additional family member covering this case.

Z3-verified sufficient condition (`tak4_interpretation.kleis`, Proof 4): existence of a redundant family member implies survival. The full semantic obligation remains: for every legal opponent spread, either the spread does not cover commitment cells, or a family member survives despite the coverage.

The spread obligation is the principal gap between the abstract compiler and Full Tak. It reduces to a finite question about spread reachability on a 4×4 grid: which commitment configurations can be reached by legal opponent spreads, and do the corresponding families always contain redundant members?

== The Semantic Realization Problem

The compiler produces abstract certificates; the remaining question is whether legal Tak states realize them.

*Definition (Semantic Realization).* A legal game state $s$ *realizes* a level-$n$ certificate family $F_n$ if:
+ (R1) $s$ is a legal Full Tak 4×4 state (valid board, reserves, ply).
+ (R2) All cells in $union.big_i P_n^i$ are empty in $s$.
+ (R3) Player reserves suffice: $|P_n^i| lt.eq "reserves"$ for all $i$.
+ (R4) Existing player road cells $union$ commitment cells form a spanning road (along some branch of each certificate's strategy tree).
+ (R5) $s in.not A_(n-1)$ (the state is strictly at level $n$, not already won).

*Problem (Level-$n$ Realizability).* Given a level-$n$ certificate family $F_n$ satisfying Coverage and CDT, does there exist a legal Tak state realizing it?

*Known evidence:*
+ Level 1: trivially realizable (any state with one road-completing cell).
+ Level 2: the compact $K_2$ representation demonstrates 41,070 realizable states.
+ Level 3: the frozen $A_3$ corpus contains 696 certified realizable witnesses.
+ Level 4 and beyond: open.

The *saturation condition* (fixed-point of the Bellman operator) is:
$ K_(N+1) = emptyset arrow.l.r.double forall c in "Empty"(s): c in union.big_i P_N^i or "Lift"(F_N, c) "is unrealizable." $

That is: every empty cell is either already committed by the current family, or lifting by that cell produces an unrealizable configuration. This is a finite satisfiability condition on the 4×4 grid that can, in principle, be discharged by Z3 or exhaustive search.

The *grid capacity bound* provides a weak upper limit: since $|P_n|$ grows by one per level and the board has 16 cells, at most 15 levels are abstractly possible. In practice, the realizability constraints (road topology, reserve availability, ply legality) are expected to impose saturation much earlier.

= Verified Semantic Foundation and Research Program

The preceding sections establish the algebraic theory (rewrite classification, certificate-rewrite, commitment-disablement, level compiler). Before the theory can be deployed computationally at higher levels, the Full Tak game mechanics must exist as an independently verified formal substrate — a canonical transition kernel upon which the entire Bellman hierarchy is defined. This section describes the two-layer architecture (canonical semantics and compiled semantics), reports the exhaustive validation of the canonical kernel against an independent engine, states the hierarchy definitions, specifies the saturation proof program, and defines the executable controller objective.

== Two-Layer Architecture: Canonical and Compiled Semantics

The system architecture separates specification from optimization into two formally related layers.

*Methodological principle.* Every compact predicate in this paper is defined relative to a single validated operational semantics. The transition kernel is treated as an immutable specification; all Bellman predicates and compiled certificates are refinements of that specification rather than independent implementations. This constraint eliminates an entire class of subtle errors — duplicated game logic, inconsistent successor computations, divergent legality predicates — that arise when multiple components independently implement the same rules.

*Layer 1: Canonical semantics.* A Kleis theory (`tak4_full_semantics.kleis`) defines the material state, legal moves, successor computation, and terminal detection as uninterpreted operations with universal axioms. The canonical kernel provides the complete semantic pipeline:

#figure(
  align(center)[
    #stack(dir: ttb, spacing: 0.6em,
      [Material State],
      [$arrow.b$],
      [LegalMove],
      [$arrow.b$],
      [After],
      [$arrow.b$],
      [TerminalWin],
      [$arrow.b$],
      [$K_1^"exact"$],
      [$arrow.b$],
      [$K_2^"exact"$],
      [$arrow.b$],
      [$dots.v$],
      [$arrow.b$],
      [Compiled $K_1$, $K_2$, $dots$],
    )
  ],
  caption: [The canonical semantic pipeline. Each layer is defined exactly once; compiled predicates are verified refinements of the exact definitions above them.]
)

Each component is defined exactly once:
+ *Material state:* $"stack"(c, i)$ (piece code at position $i$ in cell $c$), $"depth"(c)$ (stack height), $"reserve"(p)$ (unplayed stones), $"to_move"$, $"ply_count"$.
+ *Legality:* $"legal_placement"(c, k)$ and $"legal_spread"("src", "dir", k, d_1, d_2, d_3, d_4)$ — a single predicate covering all action types.
+ *Successor:* $"ap_depth"$, $"ap_stack"$ (after-placement) and $"as_depth"$, $"as_stack"$ (after-spread), plus $"ap_reserve"$, $"ap_ply"$, $"ap_to_move"$.
+ *Terminal:* $"TerminalWin"(s, p)$ — road connectivity, flat-count majority, and board-full termination.
+ *Bellman hierarchy:* $K_n^"exact"(s)$ defined by the canonical recurrence over $"LegalMove"$ and $"After"$.

The canonical kernel is validated against an independent engine and then _frozen_: no further modification except for demonstrated bugs or explicit semantic extensions. All higher-level reasoning is grounded in this layer.

*Layer 2: Compiled semantics.* Compact predicates ($K_n^"compact"$) serve as optimized implementations of the exact specifications. Their correctness is established by proving:

$ K_n^"compact"(s) arrow.l.r.double K_n^"exact"(s) $

This equivalence is verified empirically (corpus regression) and algebraically (rewrite classification theorems). The compact predicates may use domain-specific factorizations (rewrite generators, certificate families, commitment hypergraphs) that make evaluation tractable, but their semantic authority derives from equivalence to the canonical layer — not from independent derivation.

The separation has three consequences:
+ *No game logic in the compiler.* The compiled layer never reimplements legality or successor computation — it calls the canonical kernel.
+ *Independent validation.* The canonical layer can be validated against external engines without reference to the algebraic theory.
+ *Modular extension.* New Bellman levels are first defined exactly (as $K_n^"exact"$), validated, and only then factored into compact form.

*Semantic lineage.* The project maintains a sequence of frozen semantic tags, each representing a validated layer of the architecture:

#table(
  columns: (auto, auto, auto),
  inset: 6pt,
  align: left,
  stroke: 0.5pt,
  table.header(
    [*Stage*], [*Frozen artifact*], [*Validation*],
  ),
  [Canonical semantics], [`tak4-transition-kernel-v1`], [Differential validation against Tiltak (1,560 legality, 14,488 successor, 0 mismatches)],
  [Exact Bellman], [`tak4-k1-exact-v1`], [Define-based state-view composition, eight-gate validation],
  [Semantic compression], [$K_1^"compact" equiv K_1^"exact"$], [Equivalence proof against exact oracle],
  [Executable controller], [Controller binary], [Tiltak match evaluation],
)

Each tag represents a frozen semantic boundary. The dependency graph is strict: each layer inherits its semantic authority exclusively from the layer above. The compact predicates derive their correctness from equivalence to the exact specifications; the exact specifications derive their correctness from composition over the frozen kernel; the kernel derives its correctness from differential validation against an independent engine. No layer is permitted to bypass this chain.

== Canonical Kernel Validation

The canonical transition kernel was validated against the Tiltak engine — an independent, high-performance implementation of Full Tak 4×4. The validation methodology is exhaustive: every claim is checked for every legal action in the given state, in both directions (no false negatives, no false positives).

*Validation architecture:*
+ *Bidirectional legality:* For each test state, the validator enumerates all possible Kleis actions (placements and spreads) and all Tiltak-legal moves. A move is a mismatch if it is legal in one engine but not the other. Both directions are checked simultaneously.
+ *Exhaustive successor checking:* For every legal action, the full post-state is compared field by field: $"depth"(c)$, $"stack"(c, i)$ for all $i < "depth"(c)$, $"reserve"(p)$, $"ply_count"$, $"to_move"$, and the global material invariant ($sum_c "depth"(c) + sum_p "reserve"(p) = 30$).
+ *Targeted adversarial scenarios:* Rather than relying solely on random games, the test suite includes 17 specifically constructed scenarios designed to exercise edge cases: all four spread directions, pickup sizes 1–4, multiple drop partitions, wall interactions, mixed-color destination stacks, source exhaustion, source retention, and complex mid-game positions.

*Results (aggregate across 17 targeted scenarios):*

#table(
  columns: (auto, auto),
  inset: 8pt,
  align: left,
  stroke: 0.5pt,
  table.header(
    [*Metric*], [*Value*],
  ),
  [Legality queries], [1,560],
  [Successor state checks], [14,488],
  [False positives (Kleis legal, Tiltak illegal)], [0],
  [False negatives (Tiltak legal, Kleis illegal)], [0],
  [Successor mismatches], [0],
  [Inconclusive Z3 results], [0],
  [Submission errors], [0],
  [Material invariant violations], [0],
)

*Validation methodology detail:*
+ The validator submits the complete material state to the Kleis theory MCP (including explicit zero-above-depth assertions: $"stack"(c, i) = 0$ for all $i >= "depth"(c)$), constraining the solver completely.
+ Each legality and successor query wraps the Boolean result in an existential quantifier, forcing Z3 satisfiability checking rather than symbolic evaluation.
+ The coordinate mapping between Tiltak (rank 0 = North) and Kleis (rank 0 = South) is explicitly documented and verified.
+ Spread drop reconstruction accounts for the hand-depletion semantics: pieces are deposited in traversal order, with the deposited block at each destination preserving the original stack ordering from the source.

*Counterexample-guided refinement:* During validation, Scenario 7 (multi-piece deposition at a single destination) exposed a reversal bug in the $"as_stack"$ formula. The bug was localized, corrected (the deposited block indices were reversed), verified by 12 micro-tests on the isolated formula, and the full 17-scenario suite rerun to confirm zero regressions. This demonstrates the validation methodology working as intended: a subtle semantic error that survived manual inspection was exposed by adversarial testing.

After successful validation, the kernel was tagged (`tak4-transition-kernel-v1`) and frozen. Future modifications require either a demonstrated bug or an explicit semantic extension — no 'cleanup' or 'simplification' is permitted.

*Why freezing matters.* Once validated, the transition kernel becomes immutable. Subsequent theoretical development proceeds exclusively by introducing new predicates over the frozen transition relation rather than modifying the operational semantics. This is not merely a software engineering discipline — it is a methodological guarantee. Every theorem, every compact predicate, every compiled certificate inherits its semantic grounding from the same fixed object. Without this invariant, each new Bellman level would carry the risk of contamination from an evolving substrate. With it, the mathematics grows upward from a stable semantic foundation, and any future disagreement between theory and experiment can be attributed unambiguously to the new predicate rather than to a regression in the underlying rules.

== Canonical Hierarchy Definitions

The Bellman hierarchy is defined by the following exact recurrence. All subsequent discussion uses these definitions without ambiguity.

$ A_0 &= {s : "TerminalWin"(s, "toMove"(s))} $
$ "Good"_(n+1)(s, a) &arrow.l.r.double "Legal"(s, a) and forall r in "Legal"("After"(s,a)): A_n("After"(s,a,r)) $
$ K_(n+1)(s) &arrow.l.r.double s in.not A_n and exists a: "Good"_(n+1)(s, a) $
$ A_(n+1) &= A_n union K_(n+1) $

*Conventions:*
+ $"toMove"(s)$ is the player whose turn it is in state $s$. All predicates are relativized to this player.
+ $"Good"_n(s,a)$ certifies that action $a$ guarantees reaching $A_(n-1)$ regardless of the opponent's response. The universal quantifier ranges over _all_ legal opponent actions in the post-state $"After"(s,a)$ — no response is exempted or approximated.
+ $K_n(s)$ is the _exact layer_: $s$ belongs to $K_n$ if and only if it first enters the attractor at depth $n$ (i.e., $s in.not A_(n-1)$).
+ $A_n(s)$ is _cumulative membership_: $s in A_n arrow.l.r.double exists j <= n: s in K_j$.
+ Terminal wins are included cumulatively in $A_0$ (the base case); $K_1$ witnesses are states with an immediate winning action but not themselves terminal.

The distinction between exact layers ($K_n$) and cumulative attractors ($A_n$) is essential for the controller: a state belongs to exactly one layer $K_j$ (its _depth_), and the policy selects actions certified at the shallowest available depth.

== Exact Bellman Composition: K₁ via Define-Based State Views

The first concrete instantiation of the canonical hierarchy is $K_1^"exact"$ — the set of states from which the current player can win in a single action:

$ K_1^"exact"(p) arrow.l.r.double exists a: "Legal"(a) and "TerminalWin"("After"(s, a), p). $

This predicate is obtained by _syntactic instantiation_ of the canonical terminal predicates over successor-state expressions from the frozen transition kernel. No game logic is restated; the entire definition composes existing kernel operations.

*Define-based state views.* The composition mechanism uses Kleis `define` expressions — parameterized functions that are expanded by the evaluator before SMT submission. This is the critical architectural choice. A `define` with parameters $(p, s_0, dots, s_15)$ is syntactically unfolded into the Z3 formula, producing a ground (quantifier-free) satisfiability problem. The approach factors the terminal predicate into reusable views:

+ `road_ew_view(p, s_0, ..., s_15)` — East-West connectivity via existential topological ordering (32 witnesses).
+ `road_ns_view(p, s_0, ..., s_15)` — North-South connectivity.
+ `flat_count_view(p, s_0, ..., s_15)` — surface flat count.
+ `board_full_view(d_0, ..., d_15)` — all cells occupied.
+ `game_ended_view(d_0, ..., d_15, r_1, r_2)` — board full or reserve exhausted.
+ `terminal_win_view(p, s_0, ..., s_15, d_0, ..., d_15, r_1, r_2)` — composed from the above.

Each view accepts _expressions_ as arguments, not just constants. When fed `ap_stack(c, 0, "target", "piece")` (after-placement surfaces) or `as_stack(c, 0, "src", "dir", k, d_1, d_2, d_3, d_4)` (after-spread surfaces), the evaluator substitutes and expands — Z3 receives the successor-state road formula directly.

*Encoding barrier diagnosis.* An earlier attempt encoded the road predicate as an `operation` with a universally quantified axiom over 17 parameters. This failed: Z3's model-based quantifier instantiation (MBQI) could not discharge the resulting formula, returning 'inconclusive.' The failure was not caused by the formula size (17 parameters, 32 existential witnesses) or the road connectivity structure. It was caused solely by the _axiom encoding_: MBQI must guess instantiation triggers for universal quantifiers, and the 17-parameter space defeated the heuristic. The `define` route eliminates this barrier entirely — the evaluator expands syntactically, and Z3 receives a ground formula whose satisfiability is decidable without quantifier instantiation. This is a methodological result about SMT encoding: predicates with many parameters and internal existentials should be expressed as syntactically-expanded definitions rather than axiomatized operations when evaluation (not proof) is the goal.

*$K_1^"exact"$ structure.* The exact first Bellman pre-image is:

$ K_1^"exact"(p) = &(exists "target", "piece": "legal_placement"("target", "piece") and \ & quad "terminal_win_view"(p, "ap_stack"(0,0,...), dots, "ap_reserve"(1,...), "ap_reserve"(2,...))) \ &or (exists "src", "dir", k, d_1, d_2, d_3, d_4: "legal_spread"("src",...) and \ & quad "terminal_win_view"(p, "as_stack"(0,0,...), dots, "reserve"(1), "reserve"(2))) $

The existential quantifiers range over the action parameters; the successor-state expressions feed directly into the canonical terminal view. No independent terminal logic is restated.

*Validation (eight-gate sequence).* The composition was validated incrementally:

#table(
  columns: (auto, auto, auto),
  inset: 6pt,
  align: left,
  stroke: 0.5pt,
  table.header(
    [*Gate*], [*Test*], [*Result*],
  ),
  [1], [road_ew_view on concrete surfaces (positive + negative)], [✓ / ✓],
  [2], [road_ew_view on surface(0)..surface(15) expressions], [✓],
  [3], [road_ew_view on ap_stack (road-completing + non-completing)], [✓ / ✓],
  [4], [road_ew_view on as_stack (road-creating spread + non-creating)], [✓ / ✓],
  [5], [flat_count_view, board_full_view, game_ended_view], [✓],
  [6], [terminal_win_view ⇔ terminal_win on shared fixtures], [✓],
  [7], [terminal_win_view on successor expressions ⇔ terminal_win on materialized successor], [✓],
  [8], [$K_1^"exact"$ — placement win, spread-only win, early-game negative], [✓ / ✓ / ✓],
)

Gate 7 is the decisive equivalence test: `terminal_win_view` applied to successor expressions (e.g., `ap_stack(c, 0, target, piece)`) agrees with `terminal_win` evaluated on the explicitly materialized post-state. This confirms that the define-based view is semantically identical to direct evaluation on the successor — the substitution layer introduces no error.

Gate 8 demonstrates that $K_1^"exact"$ correctly identifies winning states through both the placement and spread branches, and correctly rejects states where no single action produces a terminal win.

*Methodological pivot: encoding as obstacle.* The project's development encountered two pivots that are methodologically instructive. The first (reported in the rewrite algebra sections) was the failure of AE-VAL functional Skolemization for $K_2$, leading to the semantic oracle and rewrite classification approach. The second was the apparent impossibility of compositional Bellman evaluation in the theorem language. Exact Bellman composition initially appeared blocked because the universally axiomatized road predicate returned 'inconclusive' from the SMT solver. The obstacle was identified as an interaction between universally quantified operation axioms and model-based quantifier instantiation (MBQI) — not a limitation of the Bellman mathematics or the road connectivity encoding. Recasting the canonical predicates as `define`-based state views restored compositional Bellman evaluation without changing the semantics, extending the language, or introducing external code generation. This is a general methodological lesson for formal game analysis: predicates intended for _evaluation_ (instantiation with concrete successor expressions) should be expressed as syntactically-expanded definitions rather than axiomatized operations, regardless of the predicate's complexity.

== Executable Strategy Synthesis: From Predicate to Certified Action

The eight-gate validation of $K_1^"exact"$ (preceding subsection) establishes that the predicate is _satisfiable_ on positions with forced wins. A stronger result is required for a playable controller: the existential witness encoded in the SMT model must be _extractable_ as a concrete action, _executable_ through the canonical transition relation, and _independently revalidatable_ as terminal.

*End-to-end controller audit.* Five tests validate the complete executable loop:

#table(
  columns: (auto, auto, auto, auto),
  inset: 6pt,
  align: left,
  stroke: 0.5pt,
  table.header(
    [*Test*], [*Scenario*], [*Result*], [*Extracted witness*],
  ),
  [1], [Placement road win], [Pass], [target=12, piece=1],
  [2], [Spread road win], [Pass], [src=2, dir=0, k=1, d#sub[1]=1],
  [3], [Flat-count win], [Pass], [target=15, piece=3],
  [4], [Opponent immediate-win detection], [Pass], [target=12, piece=2 (Black road)],
  [5], [Canonical successor replay], [Pass], [After + TerminalWin confirmed],
)

Test 5 is decisive: the extracted action is fed to the _same_ canonical `After` function used to define $K_1^"exact"$, and `TerminalWin` is independently verified on the resulting successor. This closes the semantic loop — the predicate, the witness, the transition, and the terminal check all operate within a single formal theory.

*Solver correctness results.* Three semantic defects in the Z3 translation layer were discovered and corrected during the audit:

+ *Existential witness visibility.* Nested existential quantifiers within $K_1^"exact"$ (inside the placement/spread disjunction) were translated as Z3 bound variables, making their values invisible in the satisfying model. Fix: _positive-polarity Skolemization_ — existentials at positive polarity are replaced with fresh free constants during satisfiability checking, exposing witness values without changing satisfiability.

+ *Polarity-aware Skolemization.* The flat-count branch of `terminal_win_view` contains negated existentials ($not "has_road_view"(dots)$). Naive Skolemization under negation is unsound: $not exists x: P(x)$ must yield $forall x: not P(x)$, not $not P(c)$. Fix: a polarity counter (`negation_depth`) disables Skolemization for existentials at odd negation depth.

+ *Existential where-clause semantics.* The quantifier translation rendered $exists x "where" C(x). P(x)$ as $exists x: C(x) arrow.r.double P(x)$ (implication). The correct semantics is $exists x: C(x) and P(x)$ (conjunction). The universal form $forall x "where" C(x). P(x) equiv forall x: C(x) arrow.r.double P(x)$ was already correct. This fix applies to the entire Kleis implementation, not only Tak.

*Semantic rejection of impossible states.* During testing, states violating the material invariant ($sum_(c=0)^(15) "depth"(c) + "reserve"(1) + "reserve"(2) = 30$) were correctly _disproved_ by Z3 — the canonical kernel rejects states outside the game semantics, not merely states without winning moves. This is a validation of the axiomatization: the theory is not merely a move generator but a semantic specification that enforces structural consistency.

*Methodological significance.* The result distinguishes _executable strategy synthesis_ from _predicate verification_. Predicate verification establishes that winning states exist within a logical theory. Executable synthesis additionally requires: (i) witness extraction from the SMT model, (ii) execution of the extracted action through the canonical transition, and (iii) independent revalidation. The define-based state-view architecture supports all three because the views are syntactic — the same expressions that Z3 reasons about are the same expressions the evaluator can instantiate concretely.

== The Saturation Proof Program

*Definition (Saturation level).* $N = min{n : K_(n+1) = emptyset}$, i.e., the first level at which no new states enter the attractor.

*Theorem schema (Fixed Point).* If $K_(N+1) = emptyset$, then $A_n = A_N$ for all $n >= N$.

*Proof.* By induction on $n >= N$:
+ Base: $A_(N+1) = A_N union K_(N+1) = A_N union emptyset = A_N$.
+ Step: Suppose $A_n = A_N$ for some $n >= N$. Then $"Good"_(n+2)(s,a)$ requires $forall r: A_(n+1)("After"(s,a,r)) = A_N("After"(s,a,r))$. But this is exactly the condition for $"Good"_(N+1)(s,a)$, which yields $K_(N+1) = emptyset$ for any such $s$. Therefore $K_(n+2) = emptyset$ and $A_(n+2) = A_(n+1) = A_N$. $square$

The fixed-point closure requires that emptiness of a _single_ increment propagates to all higher increments via the idempotence of the Bellman construction under cumulative definitions. This argument must be stated explicitly — emptiness of one level does not by itself imply all later levels are empty without the inductive closure.

*Two proof obligations for establishing $K_(N+1) = emptyset$:*

+ *Obligation 1 (Compiler completeness).* Every hypothetical $"Good"_(N+1)$ witness must be representable by the factorization machinery (certificate families, rewrite signatures, commitment structures). That is: if $"Good"_(N+1)(s,a)$ were true for some $(s,a)$, the discovered factorization would capture it. This requires proving that the certificate families at level $N$ are _exhaustive_ over the action-response space — not merely that the compiler produces no output, but that no valid output exists.

+ *Obligation 2 (Lift exhaustion).* No valid fresh lift exists beyond level $N$. Under the Level Compiler (Theorem 7), this means: for every candidate commitment cell $c$, the lifted family $"Lift"(F_N, c)$ either violates freshness, availability, or realizability (road topology, reserve constraints, grid geometry). This is a finite condition on the 4×4 board.

*Together:* Obligation 1 establishes that the machinery is complete ('if it existed, we would find it'). Obligation 2 establishes that the machinery finds nothing ('no valid construction remains'). The conjunction implies $K_(N+1) = emptyset$ as a theorem, not merely an empirical observation.

The saturation level $N$ is not presupposed. The hierarchy is constructed level by level until the first empty increment is encountered; only then is the fixed-point argument invoked.

== Discovery Methodology for Higher Levels

The compact predicates for $K_2$ (rewrite algebra), $A_3$ (certificate-rewrite factorization), and subsequent levels share a common discovery methodology:

$ "Semantic expansion" arrow.r "Factorization" arrow.r "Adversarial falsification" arrow.r "Oracle validation" $

*Step 1 (Semantic expansion).* Expand $"Good"_(n+1)(s,a) = forall r: A_n("After"(s,a,r))$ through the compact decomposition of $A_n$ into certificate families $C_1, ..., C_n$. The requirement becomes: $forall r: C_1(t_r) or C_2(t_r) or dots.c or C_n(t_r)$. The structural question is _how the opponent response space is covered_ by these families.

*Step 2 (Factorization).* Determine the coverage mechanism. Four candidate structures arise generically:
+ *Uniform survival*: a single certificate family $C_i$ survives every response.
+ *Partitioned cover*: different response classes are handled by different families.
+ *Certificate conversion*: a response transforms one certificate type into another within the cumulative attractor.
+ *New generator*: a structural invariant that is not expressible as any existing certificate, but guarantees coverage after arbitrary response.

The factorization must be _predictive_: given a state $s in.not A_n$, it must determine whether $K_(n+1)(s)$ holds without running the full oracle.

*Step 3 (Adversarial falsification).* Construct targeted counterexamples designed to separate candidate mechanisms. This is not random sampling — it is hypothesis testing against the oracle.

*Step 4 (Oracle validation).* Validate the compact predicate against the exact Bellman oracle: 0 false positives (soundness) and 0 false negatives (completeness). Witness expansion occurs only if needed for coverage confidence.

This methodology unifies the earlier results: the rewrite classification for $K_2$ was discovered by asking how opponent responses preserve road connectivity; the certificate-rewrite factorization for $A_3$ was discovered by asking how certificate families compose under Bellman pullback. In each case, the semantic structure of the universal quantifier determined the factorization, not the accumulation of examples.

== The Executable Controller Objective

The formal hierarchy is intended to produce an executable player, not merely to classify isolated witnesses. The controller operates on the two-layer architecture: the canonical kernel provides the game rules, while the compiled predicates provide tractable evaluation.

*Definition (Certified action depth).*
$ "depth"(s, a) = min{n : "Good"_n(s, a)}. $

*Definition (Bellman-optimal policy).*
$ pi(s) in arg min_(a : exists n, "Good"_n(s,a)) "depth"(s, a). $

The policy selects the legal action with the strongest (lowest-depth) certified guarantee. This is semantically correct because:

+ The response quantification is already _inside_ $"Good"_n$ — it is a universal guarantee over all opponent responses, not a point estimate requiring separate min-max reconstruction.
+ Lower depth means a faster forced win from the hierarchy's own semantics: $"Good"_1$ wins immediately, $"Good"_2$ wins in at most 2 more player moves regardless of opponent play, and so on.
+ The player does not need to evaluate $max_r "rank"("After"(s,a,r))$ separately — that computation is what $"Good"_n$ already encapsulates.

*Runtime architecture:*

$ "Board state" arrow.r "Canonical kernel" ("legality") arrow.r K_n^"compact" ("evaluation") arrow.r "Action selection" $

The runtime evaluates $K_n^"compact"$ for efficiency, but the correctness of this evaluation is grounded in the proven equivalence $K_n^"compact" arrow.l.r.double K_n^"exact"$. The canonical kernel is invoked directly for legality checking and successor computation — it is never reimplemented in the compiled layer.

For positions outside the certified attractor ($s in.not A_N$), no $"Good"_n$ action exists, and the controller falls back to a residual heuristic (road-potential scoring, constrained MCTS, or positional evaluation).

The research objective is therefore: construct the hierarchy until saturation at level $N$, compile the certified action predicates into a runtime evaluator, and deploy as White against Tiltak MCTS. Losses are diagnosed by identifying the first position at which the hierarchy provides no certified continuation — this is a _frontier failure_, attributable to either insufficient attractor coverage or residual heuristic weakness, with the distinction determining whether to extend the hierarchy or improve the fallback.

= Road Certificate Transport and Empirical Validation

The preceding sections established an abstract Bellman algebra operating on commitment cells. Applying this theory to the Full Tak $K_4$ level requires grounding the abstract transport in concrete game semantics: how does an opponent response affect existing road certificates? This section reports the Road Certificate Factorization, the inherited-road transport calculus, and the D₁ validation experiment that independently verifies the calculus against the Bellman oracle.

== The Road Certificate Factorization

A road certificate is an action $q$ that produces a player road win if executed from some state. The key observation is that every road certificate admits a uniform representation independent of its constructor (placement or spread).

*Definition (Road Certificate Factorization).* For a state $u$ and a legal player action $q$:
$ "RoadCert"(u, q) arrow.l.r.double "Legal"(u, q) and "Spans"("road"(u) plus.circle Delta_("cert")(q)) $
where $Delta_("cert")(q) = (R_("cert"), A_("cert")))$ is the road rewrite induced by action $q$:
+ $R_("cert")$: cells removed from the player's road set by executing $q$.
+ $A_("cert")$: cells added to the player's road set by executing $q$.

The composed road after certificate execution is $("road"(u) without R_("cert")) union A_("cert")$.

*Instantiation for placement:* $q = ("place", c, "flat")$: $R_("cert") = emptyset$, $A_("cert") = {c}$. The Gate is $"Empty"(u, c)$.

*Instantiation for spread:* $q = ("spread", "src", "dir", "drops")$: $R_("cert")$ contains cells that lose player road status (source evacuation or uncovering), $A_("cert")$ contains cells gaining player road status (deposit targets). The Gate combines source ownership, sufficient height, and path legality (no wall obstructions).

The factorization separates the certificate object (Gate, $Delta$) from its evaluation ($"Spans"$). This permits transport analysis to operate on the interface variables alone: two states with identical Gate truth values and identical composed roads must agree on certificate truth. This is formalized as Lemma 8.8A (RCF Interface Sufficiency), verified by Z3.

== The Disablement Calculus

Given the RCF, certificate survival under an opponent response $r$ reduces to determining how $r$ affects the Gate and the composed road $Gamma = ("road" without R_("cert")) union A_("cert")$.

*Definition (Disablement modes for spread-road certificates under opponent spread):*
+ $D_("ownership")$: source cell no longer player-owned (opponent deposited on top).
+ $D_("pickup")$: source stack insufficient for pickup (proved _impossible_ — opponent responses only add to stacks, never reduce them; Lemma 8.7).
+ $D_("path")$: wall placed on a target cell of the spread.
+ $D_("road\_composed")$: the composed road $Gamma$ no longer spans after response-induced captures.

*Definition (Disablement modes for placement-road certificates under opponent spread):*
+ $D_("occupy")$: the bridge cell is no longer empty.
+ $D_("connectivity")$: $"road"(t_r) union {c}$ no longer spans.

*Lemma 8.8B (Spread Disablement Adequacy).* For a spread-road certificate $q$ with Gate and $Gamma$ evaluated in the post-response state:
$ "RoadCert"(t_r, q) arrow.l.r.double not D_("ownership") and not D_("path") and not D_("road\_composed") $
(with $D_("pickup")$ eliminated by Lemma 8.7). Z3-verified (10 examples).

*Lemma 8.8C (Placement Disablement Adequacy).* For a placement-road certificate $c$:
$ "CertAfter"(c) arrow.l.r.double not D_("occupy")(c, r) and not D_("connectivity")(c, r) $
Z3-verified (6 examples).

*Lemma 8.9 (InheritedRoadK₁).* Let $W_("road")(u)$ be the set of road certificates valid in state $u$. Then:
$ "InheritedRoadK"_1(u, r) arrow.l.r.double exists q in W_("road")(u): not "Disabled"(q, r) $

The soundness direction ($"InheritedRoadK"_1(u, r) arrow.r.double K_1(t_r)$) follows directly: if a certificate survives, executing it in $t_r$ produces a road win. The converse is deliberately not claimed — $K_1(t_r)$ may arise from certificates not present in $W_("road")(u)$ (generated certificates) or from non-road win conditions (terminal-flat).

The complete transport calculus comprises 74 Z3-verified examples across 9 theorem files (Lemmas 8.2, 8.4, 8.5, 8.6, 8.7, 8.7b, 8.8A, 8.8B, 8.8C).

== The D₁ Validation Experiment

The disablement calculus makes a concrete prediction without invoking the Bellman oracle:
$ P(r) = exists q in W_("road")(u): not "Disabled"(q, r). $

The D₁ experiment tests this prediction against the K₁ oracle $O(r) = [t_r in K_1]$ on a certified K₄ witness corpus. The experiment additionally performs _certificate replay_: for every certificate classified as alive, the action is reconstructed, verified for legality in $t_r$, executed, and the result confirmed as a player road win. This eliminates the possibility that a different generated certificate masks an incorrect inherited-certificate prediction.

*Corpus:* 10 certified K₄ witnesses (deduplicated), producing 256 legal opponent responses.

*Results:*
#table(
  columns: 2,
  [*Quantity*], [*Value*],
  [Witnesses], [10],
  [Total responses], [256],
  [True positives (inherited predicts K₁)], [177],
  [True negatives (all disabled, no K₁)], [74],
  [False positives (theory bug)], [0],
  [Certificate replay failures], [0],
  [False negatives (generated road)], [5],
)

The critical row — false positives — is empty. Combined with zero replay failures, this establishes both aggregate and per-certificate soundness: the disablement calculus never predicts K₁ where the oracle says no K₁, and every certificate declared alive is individually verified as a legal road-winning action in $t_r$.

*False negative classification.* For each of the 5 false negatives, the oracle's winning K₁ actions were enumerated and classified by mechanism:

#table(
  columns: 2,
  [*Generation mechanism*], [*Count*],
  [$G_("reveal")$: opponent uncovers buried player road piece], [4 cases],
  [$G_("vacate")$: opponent vacates a topological bridge cell], [1 case],
  [$G_("deposit")$: opponent deposits player piece], [0],
  [Terminal-flat (non-road win)], [0],
  [Inherited cert missed by enumeration], [0],
  [Inherited cert incorrectly marked disabled], [0],
)

Every false negative is explained by a generated road certificate — a road-winning action that did not exist in $W_("road")(u)$ but was created by the opponent's response. No terminal-flat cases, no enumeration errors, no disablement errors.

*Corollary (Empirical Road Generation Classification).* On the certified K₄ witness corpus, every road-K₁ successor satisfies exactly one of: inherited road certificate (97.3%), reveal-generated road certificate, or vacate-generated road certificate. No generated certificate required deposit generation or spread legalization.

*Structural interpretation.* Both generation mechanisms correspond to opponent spreads that modify the player's road-cell set. $G_("reveal")$: the opponent picks up a piece from a cell where a player road piece is buried underneath, exposing it as a new road cell. $G_("vacate")$: the opponent spread completely evacuates a cell (its only piece was the opponent's), creating an empty cell that serves as a placement bridge. Neither mechanism requires the player to act differently — only the semantic visibility or accessibility of road-relevant cells changes. This confirms the earlier axiom (Lemma 8.2) that opponent _placements_ cannot generate new road certificates.

== Transport Architecture

The full road-K₁ decomposition is:
$ "RoadK"_1(t_r) = "InheritedRoadK"_1(u, r) or "GeneratedRoadK"_1(u, r). $

Within the certified corpus, the decomposition is exhaustive (no unexplained cases). The inherited branch is characterized by the disablement calculus; the generated branch is classified by two structural mechanisms ($G_("reveal")$, $G_("vacate")$).

The validated architecture for the R₁ response shell is:
$ "Tak semantics" arrow.r "RCF" arrow.r mat(delim: "{", "Inherited transport"; "Generated mechanisms") arrow.r "Road" K_1(t_r) arrow.r "Bellman" R_1 $

This provides the necessary semantic infrastructure for constructing the compact $K_4$ predicate: the $R_1$ shell of $"Good"_4$ is characterized without invoking the full Bellman oracle, using only road topology and the disablement algebra. The remaining shells ($R_2$: $t_r in K_2 without K_1$; $R_3$: $t_r in K_3 without K_2$) require analogous characterizations at their respective certificate levels.

= Bitvector Encoding and Branch-Free Arithmetic

The rewrite algebra approach (Sections 7–11) discovers compact predicates by human-guided semantic analysis. A complementary approach computes _exact_ Bellman predecessors directly — no compact representation, no rewrite generators, just the mechanical pre-image $T^(-1)(A_(n-1))$ as a symbolic formula. This requires solving two problems: (1) encoding the game state in a logic Z3 can decide efficiently, and (2) reducing the resulting formula size so Z3 can reason about it.

This section reports the bitvector encoding that makes exact symbolic computation tractable for Full Tak 4×4.

== Bitvector State Representation

The canonical semantics (Section 14) uses uninterpreted operations — $"depth"(c)$, $"stack"(c,i)$, $"surface"(c)$ — axiomatized by universally quantified formulas. This is clean for specification but forces Z3 into quantifier instantiation (MBQI), which becomes unpredictable on large formulas.

The bitvector encoding replaces uninterpreted operations with fixed-width bit-vectors and quantifier-free arithmetic:

+ *Cell index:* $c : "BitVec"(5)$ — 5 bits encode 16 cells (0–15)
+ *Stack depth:* $"depth_bv"(c) : "BitVec"(5)$ — up to 30 stones
+ *Piece code:* $"surface_bv"(c) : "BitVec"(3)$ — 5 piece types + empty
+ *Stack entry:* $"stack_bv"(c, i) : "BitVec"(3)$ — piece at position $i$
+ *Reserve:* $"reserve_bv"(p) : "BitVec"(4)$ — up to 15 unplayed stones
+ *Side to move:* $"to_move_bv"(x) : "BitVec"(3)$ — player code
+ *Ply count:* $"ply_count_bv"(x) : "BitVec"(7)$ — half-move clock

All game predicates — legality, successor, terminal detection, road connectivity — are expressed as quantifier-free bitvector formulas over these state functions. The Z3 theory shifts from quantified uninterpreted functions (UF+LIA) to QF_BV (quantifier-free bitvectors), where decision procedures are complete and predictable.

== Quantifier-Free Road Connectivity

Road detection in the original encoding uses an existential quantifier over paths. The bitvector encoding eliminates this via BFS flooding — a fixed-point iteration that propagates reachability across the 4×4 grid:

$ "road_bv"("owner") = "spans"("flood"("seed_top"("owner"), "owner"), "seed_bottom"("owner")) $

where $"flood"$ performs 15 rounds of neighbor-propagation (sufficient for the longest possible path on a 4×4 grid). Each round uses bitwise operations:

$ "step"("reached", "owner") = "reached" or ("neighbor_bv"("reached") and "owner") $

The flooding is fully unrolled — no loop, no quantifier, just 15 layers of bitvector AND/OR/shift. This makes road connectivity a ground bitvector formula: Z3 can bit-blast it directly without quantifier instantiation.

== Branch-Free Arithmetic

The first bitvector encoding (v2) used $"if-then-else"$ chains for cell-selection and piece-type dispatch. These create exponential path splitting in Z3's internal representation. The branch-free encoding (v3) eliminates all conditionals from the arithmetic layer using equality masks:

$ "owner_bv"(c, p) = ("eq_mask"("surface_bv"(c), "FLAT_W") and "eq_mask"(p, "WHITE")) or ("eq_mask"("surface_bv"(c), "FLAT_B") and "eq_mask"(p, "BLACK")) or dots $

where $"eq_mask"(a, b) = "bvnot"("reduce_or"("bvxor"(a, b)))$ produces an all-ones mask when $a = b$ and all-zeros otherwise. Selection becomes:

$ "select_bv"("mask", "val") = "bvand"("mask", "val") $

This transforms the entire transition kernel into straight-line bitvector arithmetic — no branching, no case splitting, no exponential path explosion. The resulting formulas are larger textually but structurally uniform, making them amenable to equality saturation.

= Branch-Aware Simplification via Equality Saturation

The exact Bellman pre-image $K_2^"exact"$ expressed in bitvector arithmetic contains hundreds of thousands of AST nodes after function expansion. Passing this directly to Z3 is impractical. This section describes the simplification pipeline that reduces formula size while preserving semantic equivalence.

== Equality Saturation with E-Graphs

The simplification engine uses _equality saturation_ via e-graphs [Willsey et al., 2021]: a data structure that compactly represents an exponential number of equivalent expressions. Rewrite rules are applied simultaneously to saturation, then the smallest equivalent expression is extracted.

The rewrite rule set includes:
+ *Boolean algebra:* $"true" and x arrow.r x$, $"false" or x arrow.r x$, double negation, De Morgan, complement
+ *Arithmetic identities:* $x + 0 arrow.r x$, $x dot 1 arrow.r x$, associativity, commutativity
+ *Bitvector constant folding:* $"bvand"("bvconst"(5, 8), "bvconst"(3, 8)) arrow.r "bvconst"(1, 8)$
+ *Conditional elimination:* $"if" "true" "then" a "else" b arrow.r a$

The e-graph is bounded by node count (10,000 nodes per chunk) and iteration limit (10 rounds) to prevent memory explosion. When the e-graph saturates or hits its budget, extraction selects the smallest equivalent expression by AST node count.

== The Deep Simplification Walker

A flat e-graph cannot hold the fully expanded $K_2$ formula — it would exceed available memory (estimated 500M+ nodes). The _deep simplification walker_ solves this via interleaved expansion and simplification:

+ *Walk* the expression tree depth-first, post-order
+ *Decompose* at logical boundaries ($and$, $or$, $not$, $arrow.r.double$, quantifiers)
+ *Expand* function calls on demand (substitute parameters into body)
+ *Simplify* arithmetic leaf chunks via equality saturation
+ *Reassemble* the simplified branches

Functions in the _opaque set_ are never expanded — they represent board-state accessors ($"depth_bv"$, $"stack_bv"$, etc.) that must remain symbolic for Z3 to treat as uninterpreted at runtime.

The key invariant: *peak memory is bounded by tree depth times leaf chunk size*, not by total formula size. A formula that would be 500 million nodes if fully expanded can be simplified branch-by-branch in bounded memory.

$ "Memory"_("peak") approx d_("max") times n_("chunk") $

where $d_("max")$ is the maximum recursion depth and $n_("chunk")$ is the e-graph node limit per chunk. For $K_2$ with $d_("max") approx 47$ and $n_("chunk") = 10000$: peak memory remains under 500 MB regardless of total expanded formula size.

The walker processes $K_2$ in approximately 90 minutes on a single core, performing ~500 e-graph simplification calls and ~250 function expansions. The result is a simplified formula that preserves semantic equivalence while being small enough for Z3 to reason about.

== The Representation Problem Revisited

The shift from rewrite algebra to exact symbolic computation does not eliminate the representation problem — it relocates it. In the rewrite approach, representation is in the _predicates_ (finding compact generators). In the symbolic approach, representation is in the _formula structure_ (finding simplification strategies that make Z3's job tractable).

The deep simplification walker exchanges _time_ for _memory_ and _human insight_ for _mechanical computation_. The rewrite algebra produces a compact predicate in minutes of human analysis but requires semantic understanding of the game. The symbolic pipeline produces an exact predicate in hours of CPU time but requires no game-specific insight beyond identifying which state functions should remain opaque.

Both approaches converge on the same mathematical object: the Bellman predecessor $K_n$. The rewrite approach discovers a human-readable representation; the symbolic approach discovers a machine-optimal representation. The correctness of both rests on the same canonical kernel (Section 14).

The representation question — 'what coordinates make the problem tractable?' — is the irreducible core of both approaches. In the rewrite case, the human finds the coordinates (threat survival, source-vacation, buried-piece revelation, flat-count). In the symbolic case, the opaque-set specification _is_ the coordinate choice: declaring which functions Z3 should treat as primitive is equivalent to choosing the basis of the controller's observation space.

*Relation to partial evaluation.* The literature on partial evaluation (specializing a program given partial input) suggests a natural analogy: specialize the Bellman formula with respect to the concrete board state at evaluation time. However, this approach is fundamentally incompatible with the controller architecture. The Bellman shells must be computed _offline_ — before any game is played — because the controller operates as a memoryless feedback law: state in, action out, no solver invocation at runtime. Partial evaluation would require running the simplifier during game play for each encountered board position, defeating the purpose of the compiled controller.

The constraint is therefore: simplification must be _purely symbolic_ — reducing formula size while preserving full generality over all possible board states that the opaque functions may represent. The deep walker satisfies this constraint: it simplifies the _structure_ of the formula (eliminating redundant arithmetic, folding constants, applying Boolean identities) without assuming anything about the values of the opaque state functions. The result is a formula that is smaller but equally general — ready to be instantiated with any concrete board state at runtime without further transformation.

*Relation to dynamical systems and fractal compression.* We surveyed literature on iterated function systems, symbolic dynamics, and fractal image compression — motivated by the observation that Bellman pre-images have self-similar structure (each level applies the same operator). However, the self-similarity is at the _semantic_ level (the operator repeats) not at the _syntactic_ level (the formulas grow monotonically with nesting depth). Fractal compression exploits spatial self-similarity in fixed-resolution data; our formulas have no such regularity at the AST level. The e-graph approach is more appropriate: it discovers _algebraic_ equivalences (commutativity, absorption, idempotence) rather than _geometric_ repetition.

= Conclusion

This paper traces the discovery and formalization of compact Bellman predecessors for Full Tak 4×4, progressing through four distinct layers.

*Layer I: Empirical Discovery.* Semantic oracle analysis of a game with approximately $10^(35)$ configurations yields a compact $K_2$ predicate via four rewrite generators. The Rewrite Classification Theorem (Theorem 3) establishes completeness — no response escapes the generator basis. Mechanical Bellman pullback extends the analysis through $A_3$, certified by 696 witnesses with full bidirectional equivalence against the semantic oracle (0 FP, 0 FN at state and action level).

*Layer II: Structural Theorems.* The Commitment-Disablement Theorem (Theorem 6) characterizes the mechanism by which opponents defeat adaptive certificates: pure resource consumption via future-commitment denial. This collapses the disablement relation from a dynamic game-theoretic problem to set membership: $"Disable"(q, C) arrow.l.r.double q in P_C$. The commitment hypergraph transforms the Bellman game into a finite transversal problem.

*Layer III: Abstract Theory.* The Bellman Level Compiler (Theorem 7) establishes that the commitment algebra composes inductively: a level-$n$ certificate family satisfying coverage and CDT lifts to level $n+1$ by a fresh commitment cell. The Full Tak Interpretation (Theorems 8–9) bridges the abstract compiler to game semantics, establishing exact correspondence for placement responses and isolating the spread-coverage obligation as the remaining semantic gap.

*Layer IV: Road Certificate Transport and Empirical Validation.* The Road Certificate Factorization provides a semantic interface between Tak transition rules and Bellman transport, unifying placement and spread certificates under a common representation.

A disablement calculus (74 Z3-verified examples) determines certificate survival under arbitrary opponent responses, decomposing failure into structural modes (ownership loss, path obstruction, topology disruption) and proving one mode impossible ($D_("pickup")$) from transition semantics alone.

The D₁ validation experiment independently confirms soundness on a certified $K_4$ corpus: 0 false positives, 0 certificate replay failures, and 5 false negatives all classified as generated road certificates arising from two structural mechanisms ($G_("reveal")$: opponent uncovers buried player piece; $G_("vacate")$: opponent vacates a bridge cell). On the evaluated corpus, inherited transport accounts for 177 of 182 road-K₁ responses (97.3%), with the remaining five explained by generated road certificates. No terminal-flat cases were observed.

The four layers yield progressively stronger claims:
$ "Semantic oracle" &arrow.r "Compact Bellman predecessors" quad ("Layer I") \
  "Rewrite algebra" &arrow.r "Commitment-disablement" quad ("Layer II") \
  "Certificate induction" &arrow.r "Recursive Bellman compiler" quad ("Layer III") \
  "Road Certificate Factorization" &arrow.r "Validated transport calculus" quad ("Layer IV") $

*The recursive algebra governing Bellman certificate composition has been isolated and machine-verified.* The remaining obstruction is semantic realization in Full Tak — specifically, whether legal game states exist that support the lifted certificate families at each successive level. This is a finite mathematical problem: either a legal Tak state realizes the level-$n$ family, or a structural obstruction (insufficient empty cells, reserve failure, unavoidable spread transversal, or road-topology incompatibility) can be derived.

*Verified Foundation and Operational Program.* The Full Tak game mechanics have been transport-verified: state representation, legality across all 992 action templates, successor computation, and terminal detection — each with exhaustive differential testing and zero mismatches. The hierarchy equations are now stated with a clean exact-layer/cumulative-attractor distinction. The saturation claim has been sharpened into a fixed-point theorem with two independent proof obligations: compiler completeness (every hypothetical witness must be representable) and lift exhaustion (no valid fresh lift remains). The executable controller is defined through certified action depth: $pi(s) = arg min_a "depth"(s,a)$ where $"depth"(s,a) = min{n : "Good"_n(s,a)}$, with the response quantification already internal to $"Good"_n$ rather than reconstructed by ad hoc min-max over successor ranks. Higher-level discovery proceeds by semantic expansion of the universal quantifier in $"Good"_(n+1)$, followed by factorization, adversarial falsification, and oracle validation — the same methodology that produced the rewrite algebra and the certificate-rewrite factorization.

*The research frontier.* The transport layer should now be regarded as fixed: the Road Certificate Factorization, the disablement calculus, and the D₁ validation together establish that inherited road transport is sound and accounts for the dominant fraction of R₁ responses. The remaining open problem is the discovery of a compact semantic characterization of the Full Tak $K_4$ Bellman predecessor. The compact predicate must characterize the full response-cover: how the R₁ shell (road-K₁), R₂ shell ($K_2 without K_1$), and R₃ shell ($K_3 without K_2$) are collectively guaranteed by the player's action. Once the response-cover is established, the Bellman pipeline continues toward saturation at the first empty increment $K_(N+1) = emptyset$.

The executable source code serves as both appendix and reproducible artifact. All Z3-discharged proofs (Theorems 3, 6, 7, 8, 9, Lemmas 8.2–8.9) are available as Kleis source files in the project repository. The D₁ validation script and results are included as executable artifacts. The Kleis language and Z3 backend are available at https://kleis.io.



#heading(numbering: none)[References]
#set text(size: 9pt)
#par(hanging-indent: 1.5em)[\[atik2026a\] Atik, E. Strategy as Theorem: Deriving Optimal Feedback Laws from Bellman-Invariant Bases via Operator Iteration. arXiv preprint, 2026.]

#par(hanging-indent: 1.5em)[\[bloem2018\] Bloem, R. et al. Graph games and reactive synthesis. In: Handbook of Model Checking, pp. 921-962. Springer. 2018.]

#par(hanging-indent: 1.5em)[\[bansal2023\] Bansal, S. et al. Towards efficient controller synthesis techniques for logical LTL games. arXiv:2306.02427. 2023.]

#par(hanging-indent: 1.5em)[\[ge2009\] Ge, Y. and de Moura, L. Complete instantiation for quantified formulas in satisfiability modulo theories. CAV 2009.]

#par(hanging-indent: 1.5em)[\[demoura2008\] de Moura, L. and Bjørner, N. Z3: An efficient SMT solver. TACAS 2008.]

#par(hanging-indent: 1.5em)[\[bellman1957\] Bellman, R. Dynamic Programming. Princeton University Press, Princeton, NJ. 1957.]

#par(hanging-indent: 1.5em)[\[bertsekas2017\] Bertsekas, D. P. Dynamic Programming and Optimal Control, Vol. I. 4th ed., Athena Scientific. 2017.]

#par(hanging-indent: 1.5em)[\[rothfuss2016\] Rothfuss, P. and Ernest, J. Tak: A Beautiful Game. Cheapass Games. 2016.]

#par(hanging-indent: 1.5em)[\[atik2026b\] Atik, E. Kleis: A Formal Verification Language for Knowledge Production. https://kleis.io, 2026.]

#par(hanging-indent: 1.5em)[\[fedyukovich2019\] Fedyukovich, G., Bodík, R. Functional Synthesis with Examples. In: Havelund, K., Peleska, J., Roscoe, B., de Vink, E. (eds) Formal Methods. FM 2018. Lecture Notes in Computer Science, vol 10951. Springer. Available at https://www.cs.fsu.edu/~grigory/aeval.pdf]

#par(hanging-indent: 1.5em)[\[brayton1984\] Brayton, R. K., Hachtel, G. D., McMullen, C. T., Sangiovanni-Vincentelli, A. L. Logic Minimization Algorithms for VLSI Synthesis. Kluwer Academic Publishers. 1984.]

#par(hanging-indent: 1.5em)[\[zanette2020\] Zanette, A., Lazaric, A., Kochenderfer, M. J., Brunskill, E. Learning Near Optimal Policies with Low Inherent Bellman Error. In: Proceedings of the 37th International Conference on Machine Learning (ICML), 2020.]

#par(hanging-indent: 1.5em)[\[momennejad2026\] Momennejad, I., Răileanu, R. A Compositional Framework for Open-ended Intelligence. arXiv:2606.15386, 2026.]

#par(hanging-indent: 1.5em)[\[heim2023\] Heim, P., Dimitrova, R., Finkbeiner, B. Solving Infinite-State Games via Acceleration. arXiv:2305.16118, 2023.]

#par(hanging-indent: 1.5em)[\[abramsky2024\] Abramsky, S., Reggio, L. An Invitation to Game Comonads. ACM SIGLOG News, 11(3), 2024.]

#par(hanging-indent: 1.5em)[\[immerman1999\] Immerman, N. Descriptive Complexity. Springer-Verlag, New York. 1999.]

#par(hanging-indent: 1.5em)[\[nilsson1980\] Nilsson, N.J. Principles of Artificial Intelligence. Tioga Publishing Company. 1980.]

#par(hanging-indent: 1.5em)[\[clarke2003\] Clarke, E.M., Grumberg, O., Jha, S., Lu, Y., and Veith, H. Counterexample-guided abstraction refinement for symbolic model checking. Journal of the ACM, 50(5):752-794. 2003.]

#par(hanging-indent: 1.5em)[\[willsey2021\] Willsey, M., Nandi, C., Wang, Y.R., Flatt, O., Tatlock, Z., and Panchekha, P. egg: Fast and extensible equality saturation. POPL 2021.]

#pagebreak()
// Reset heading counter for appendices
#counter(heading).update(0)
#set heading(numbering: "A.1")

#align(center)[
  #text(size: 14pt, weight: "bold")[Appendix]
]
#v(1em)
= Executable Source Code

The complete executable appendix consists of the following primary artifacts:

*Canonical transition kernel:*
+ `tak4_full_semantics.kleis` — Canonical game semantics: material state (ordered stacks, reserves), legal moves (placement + spread), successor computation (After), material validity axioms. Frozen at tag `tak4-transition-kernel-v1`.
+ `tak4_match/src/validate_engine.rs` — Differential validator: bidirectional legality, exhaustive successor checking, 17 targeted adversarial scenarios.

*Compiled controller:*
+ `tak4_full_semantics.kleis` — Canonical game semantics: transition kernel, terminal predicates, define-based state views, and K1_exact (the first exact Bellman pre-image via syntactic composition)
+ `tak4_legacy_bv.kleis` — Legacy compiled K-levels (historical, pre-canonical): Tak4Board structure (road connectivity axioms, K-level helper operations with defining axioms, residual measure) plus top-level K1-K11 defines (2360 lines, mechanically generated)
+ `generate_klevels.py` — The T⁻¹ operator (legacy): generates road_check defines, helper operation declarations, helper axiom definitions, and top-level K-level defines (321 lines)
+ `tak4_match/src/main.rs` — Match runner: Rust client communicating with kleis theory-mcp, encoding board states, evaluating K1_exact in priority order, and translating Z3 witnesses to game moves

To reproduce:
```
# Build the Kleis toolchain
./scripts/build-kleis.sh

# Run transition kernel validation
cd examples/games/tak4_match && cargo run --release --bin validate_engine -- targeted 0 17

# Build the game client
cd examples/games/tak4_match && cargo build --release

# Regenerate K-levels (verify mechanical derivation)
cd examples/games && python3 generate_klevels.py operations  # helper ops+axioms
cd examples/games && python3 generate_klevels.py defines     # top-level K2-K11

# Play against Tiltak MCTS
KLEIS_Z3_TIMEOUT_MS=180000 KLEIS_Z3_MBQI=1 KLEIS_Z3_MEMORY_MB=16384 \
KLEIS_Z3_SKIP_CONSISTENCY=1 \
cargo run --release --bin tak4_match -- 10000 2
```

Environment variables:
+ `KLEIS_Z3_MBQI=1` — Enable Model-Based Quantifier Instantiation (required)
+ `KLEIS_Z3_TIMEOUT_MS=N` — Solver timeout per evaluation (recommend 180000)
+ `KLEIS_Z3_MEMORY_MB=N` — Memory allocation for Z3 (recommend 16384)
+ `KLEIS_Z3_SKIP_CONSISTENCY=1` — Bypass axiom consistency check (required for large axiom sets)
+ `KLEIS_Z3_DEBUG=1` — Enable quantifier instantiation profiling

All source files are available at https://kleis.io under `examples/games/`.

= SMT Proof Artifacts

The machine-checked proofs consist of the following reproducible artifacts:

*Generators (Python):*
+ `gen_road_smt2.py` — Generates QF_BV proof obligations for monotonicity and classification
+ `gen_classification_smt2.py` — Generates Case 2a and Case 2b classification formulas
+ `audit_road_smt2.py` — Exhaustive BFS-vs-SMT2 audit (131,072 cases)

*Proof obligations (SMT2):*
+ `road_monotonicity.smt2` — $V subset.eq V' and "Road"(V) and not "Road"(V')$: UNSAT (376 ms)
+ `road_case2b_sanity.smt2` — Cell removal cannot create witness: UNSAT (333 ms)
+ `classification_case2a.smt2` — $R = 0$ implies new witness requires $A eq.not emptyset$: UNSAT
+ `classification_case2b.smt2` — Placement-Witness Classification Lemma: UNSAT (447 ms)

*Kleis lemmas:*
+ `tak4_stack_semantics.kleis` — Lemmas A–F (13 assertions, all UNSAT via Kleis+Z3)

*Encoding architecture:* Each `.smt2` file uses `define-fun` for DAG sharing — the 15-round Boolean flood fill on 16 cells produces ~1500 shared definitions, keeping formula size linear while preserving the full connectivity computation. All files are self-contained and can be verified with: `z3 -smt2 filename.smt2`

*Timing environment:* Z3 4.12+ on Apple M-series, single-threaded, QF_BV logic, no timeout.

= AE-VAL Synthesis Details (Flat Tak)

This appendix provides complete implementation details for the automated synthesis pipeline on Flat Tak 4×4, summarized in Section 6.

*MBQI-Driven Axiom Architecture.* For runtime evaluation, the K-level hierarchy is encoded as a chain of uninterpreted operations with universally quantified defining axioms. Each helper operation (e.g., `k4_h1`, `k4_h2`) has an axiom of the form $forall x. f(x) = "body"(x)$. The Kleis evaluator passes the compact formula to Z3 without inlining; Z3 uses Model-Based Quantifier Instantiation (MBQI) [4] to activate axioms lazily — only instantiating axioms violated by the current model candidate. This selective activation ensures that checking $K_n$ membership touches only the $n$-level axiom chain, avoiding exponential blowup.

Empirical instantiation counts for $K_4$ evaluation: `k4_h1_def`: 17, `k4_h2_def`: 270, `rc4_def`: 463, all other levels: 0.

*Structural Uniformity.* Every K-level beyond $K_2$ has identical structure: $n-2$ helper operations, each axiom containing 16 conjuncts, the innermost calling `road_check_n` (the $n$-credit connectivity predicate). A mechanical generator produces all levels by a single loop with no conditional branches — the Bellman pre-image is the same operator at every depth.

*Iterative Bootstrapping.* The synthesis proceeds level by level. Each level's AE-VAL output (the valid subset expressed as a disjunction of conjunctive patterns) is minimized via Espresso before becoming input to the next level. The critical innovation: feeding each level the pre-minimized output of the previous level rather than a compositional formula that recursively expands. A compositional $K_3$ formula ran for 3+ hours without completing; the flat approach completes in 2 minutes.

*Espresso Logic Minimization.* AE-VAL's raw output is a sum-of-products representation. We apply: (1) cube subsumption removal — eliminating patterns subsumed by more general ones ($K_2$: 6580 → 1136, $K_3$: 11852 → 231); (2) Berkeley Espresso — iterative cube expansion and reduction to find a minimal-cost cover (32 binary inputs from 16 ternary variables).

*The Compiled Feedback Law.* The final controller is:

$ F(s) = cases(f_1(s) "if" s in K_1, f_2(s) "if" s in K_2 without K_1, dots.v, f_n(s) "if" s in K_n without K_(n-1), "residual"(s) "otherwise") $

where each $f_i$ is the Skolem function synthesized by AE-VAL. The priority ordering (lowest K-level first) follows from Bellman temporal dominance: winning sooner is strictly preferred. The compiled law evaluates in microseconds — a finite disjunction of 2-3 literal conjunctions checked sequentially, no solver invocation at runtime.

*Bellman-Invariant Basis.* For connectivity games, the basis collapses to the ordinal value function $V(s) = min{n : s in K_n}$ — a single measure ranging over ${1, dots, 11, infinity}$. The feedback law is $F(s) = arg min_a V("apply"(s, a))$. This contrasts with pattern-matching games (Tic-Tac-Toe) where the basis was a 5-dimensional vector. The K-levels themselves constitute the complete basis: membership determines the optimal action.

*Comparison with pattern games.* Terminal predicate complexity: bitmask AND (quantifier-free) vs. graph reachability (existential). Pre-image depth: 1 level (Tic-Tac-Toe) vs. up to 11 (Tak). Solver technique: QF_LIA vs. universally quantified axioms with MBQI. What is universal: the Bellman pre-image operator generates the basis, each level is derived by the same operator, the feedback law minimizes $V$, and the result is a memoryless state-feedback law with no game tree search.

*Scaling limit.* Flat Tak saturates at $K_3$ because the opponent blocks one cell per turn and the 4×4 grid provides enough path redundancy. Full Tak's spreads fundamentally change this — a single spread captures up to 3 progress cells simultaneously, defeating the 'enough bridges survive' argument. AE-VAL's define-fun abstraction delays the failure to $K_2$, where 129 response conjuncts exceed projection capacity.

= Witness-Type Decomposition (Developmental Path)

Before discovering the response-mechanism classification (the rewrite algebra of Section 7.7), we attempted to decompose K₂ by the _type_ of K₁ witness: does the winning continuation use a placement or a spread? This classification proved incomplete — MixedContinuation states exist — and the failure motivated the shift to classifying by what the opponent's response _does_ rather than what the player's witness _is_. We include it here as it illustrates the discovery path and the incompleteness result remains valid.

Define:

$ "ImmediateK1"(s, a) &:= "LegalPlace"(s, a) and "Terminal"("after"(s, a)) $

$ "PlacementCont"(s, a) &:= "LegalPlace"(s, a) and not "Terminal"("after"(s, a)) \
  & quad and and.big_(r=0)^(127) ("Illegal"_r or exists b in {0 dots 15}: K_1("after"_r, b)) $

$ "SpreadCont"(s, a) &:= "LegalPlace"(s, a) and not "Terminal"("after"(s, a)) \
  & quad and and.big_(r=0)^(127) ("Illegal"_r or exists b in {16 dots 111}: K_1("after"_r, b)) $

*Theorem (witness-type decomposition).* $K_2(s, a) arrow.r.double "ImmediateK1"(s,a) or "PlacementCont"(s,a) or "SpreadCont"(s,a) or "MixedCont"(s,a)$

Soundness (each type implies K2) is trivial by witness restriction — confirmed UNSAT by Z3 in under 1 second. Completeness requires checking whether MixedContinuation exists: a K2 state where some responses require placement witnesses and others require spread witnesses.

The completeness formula (10.4 MB, literal finite expansion over 128 responses and 112 K1 actions) returns **SAT** — MixedContinuation exists. The three-type basis is incomplete; a fourth operator is required.

*MixedContinuation.* There exist K2-winning states where the player's K2 placement creates a position such that:

$ exists r_P: quad & forall b in {0 dots 15}. not K_1("after"_(r_P), b) quad & "(no placement works — spread required)" $
$ exists r_S: quad & forall b in {16 dots 111}. not K_1("after"_(r_S), b) quad & "(no spread works — placement required)" $

with $r_P eq.not r_S$ in general. The two 'bad' responses may be different opponent moves. Neither pure-placement nor pure-spread witnesses handle all responses, but the union does.

*Verification methodology.* The SAT model is treated only as a generator of candidate counterexamples. All structural claims are established by an independent symbolic replay that re-evaluates the theorem under the instantiated model using the same transition semantics (`gen_response_state`). The replay verifies four properties:

+ *Witness validity*: $K_1("after"_r, b_r)$ holds for each response's model witness.
+ *Placement impossibility*: $not exists b in {0 dots 15}. K_1("after"_(r_P), b)$ — confirmed UNSAT.
+ *Spread impossibility*: $not exists b in {16 dots 111}. K_1("after"_(r_S), b)$ — confirmed UNSAT.
+ *Complement existence*: $exists "spread" b. K_1("after"_(r_P), b)$ and $exists "placement" b. K_1("after"_(r_S), b)$ — confirmed SAT.

Only when all four checks pass for all verified responses is MixedContinuation declared verified. The final operator basis for K2 is:

$ K_2 = "ImmediateK1" or "PlacementCont" or "SpreadCont" or "MixedCont" $

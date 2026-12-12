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
  #text(size: 17pt, weight: "bold")[Complete Strategy Discovery for Tak 4×4 via Bellman-Krylov Iteration in Predicate Space]
  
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
      #text(size: 10pt)[We develop a compilation theory for Bellman operators in finite two-player games: the Bellman pre-image iteration (Krylov sequence) is not eliminated but _transferred_ to a discovered semantic quotient, where a single compiled predecessor operator replaces per-level evaluator construction. The observation algebra on which the compiled operator acts is mechanically discovered through counterexample-guided refinement. Applied to $4 times 4$ Tak — a game with two action types, stack manipulation, and two terminal predicates — the Krylov iteration discovers the semantic coordinates in which the value function $V$ factors, the transition operator rewrites those coordinates directly, and the optimal strategy reduces to a feedback law $F(s) = arg min_a rho(overline("After")(Gamma(s), a))$ over the semantic Bellman rank $rho$ — no heuristics, no state reconstruction at runtime. Each theorem in the compilation chain identifies a quotient map $pi_i : S arrow Sigma_i$ such that $A(pi_i (s)) = A(s)$ for the Bellman-relevant predicate — the operator is functionally blind to the eliminated state variables. At the $K_2$ level, four semantic feedback laws achieve formula-size reductions of $20$--$87 times$ (Road-Topology), $23 times$ (Transition-Rewrite), $3.4 times$ quantifier compression (Certificate-Rewrite), and buried-stack factorization through semantic ownership rewrites (Sequential Transport-Rewrite). Because these reductions characterize the compiled transition operator $overline(T)$ rather than a single Bellman level, the per-step compression is inherited by all subsequent Krylov iterations: $overline(B)$ applies the same $overline(T)$ at every level. The state rewrite theorems are proved as universal algebraic transport identities. A counterexample-guided semantic refinement methodology discovers the observation algebra through ten successive representations ($Gamma_0$ through $Gamma_9^*$), each refuted by an explicit Bellman-separating pair. The refinement converges to _rewrite-centric_ semantic coordinates: the Sequential Transport-Rewrite Profile (STRP), which records the family of semantic ownership rewrites that buried stack compositions can induce through legal ordered spread sequences. The full candidate $Gamma_9^* = (Gamma_7, "STRP"^2_W, "STRP"^2_(B W))$ — incorporating both same-player and opponent-response transport channels — achieves empirical Bellman-lifting evidence through $K_5$ (both negative and positive shells), with no additional semantic coordinate required across four successive Bellman lifts. A positive-shell witness preserves not only Bellman truth but the full extracted feedback law: identical rank, identical selected action, and identical response-certificate cardinality across $Gamma_9^*$-preserving mutations. The game dynamics descend to a discovered semantic hierarchy: a Transport Pullback Theorem (Theorem 16) proves that the successor Bellman coordinate $Gamma_9^*$ is determined by a larger predecessor transport coordinate $Gamma_10^("tr") = (Gamma_5, H_"full", R_13)$ and the applied action, by composition of Z3-verified algebraic lemmas and constructive depth-bounded arguments. This graded pullback $Gamma_10^("tr") arrow.r Gamma_9^*$ replaces the endomorphism square $Gamma compose T = overline(T) compose Gamma$, which fails for $Gamma_9^*$. A live controller playing against Tiltak MCTS in a 125-game match demonstrates monotone Bellman-rank descent ($K_5 arrow K_4 arrow dots.c arrow K_1 arrow "win"$) with zero K-escapes, confirming that the compiled Bellman attractor is operational. The resulting theory distinguishes two diagrams: the _transport pullback_ ($Gamma_10^("tr")(s) = Gamma_10^("tr")(s') arrow.r.double Gamma_9^*("After"(s,a)) = Gamma_9^*("After"(s',a))$) establishes that single-step dynamics descend through the semantic hierarchy, and the _Krylov_ diagram ($overline(A)_(n+1) = overline(B)(overline(A)_n)$) establishes that backward induction descends as well.]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* Bellman operator compilation, semantic feedback law, successive semantic quotients, Bellman-Krylov iteration, value function representation, observation algebra discovery, counterexample-guided semantic refinement, Sequential Transport-Rewrite Profile, rewrite-centric semantic coordinates, semantic quotient, canonical Bellman controller, Tak, combinatorial games, formal verification, Z3, Kleis]

#v(1em)


= Introduction

In a companion paper [1], we demonstrated a mechanizable pipeline for deriving optimal game strategy from rules alone: the Bellman pre-image iteration discovers a minimal set of measures (the Bellman-invariant basis) from which optimal play follows as a closed-form algebraic function. Using Tic-Tac-Toe as the worked example, the pipeline produced five measures at two Krylov levels plus a static residual, with a termination proof establishing that no deeper pre-image yields actionable advantage.

This paper extends the methodology to a substantially more complex game: 4×4 Tak. The extension is non-trivial for three reasons:

+ *Two action types.* Tak players can place pieces (creating new road elements) or spread existing stacks (rearranging connectivity). The pre-image operator must quantify over both action types simultaneously, and we must determine whether spread pre-images form an independent Krylov sequence or interleave with placement pre-images.

+ *Stack manipulation.* Spreads create stacks of varying height, introducing a dimension of state (stack configuration) absent in Tic-Tac-Toe. The Bellman pre-image of a spread fork requires reasoning about stack heights, carry limits, and directional constraints.

+ *Two terminal predicates.* Tak has two winning conditions: road completion (connected path spanning opposite edges) and flat-count majority (when the board fills). Each terminal predicate seeds its own Krylov chain, and the combined strategy must integrate both.

Despite these complexities, we develop a compilation framework that transforms the Bellman operator into a semantic feedback law through successive quotients, and validate it at the $K_2$ level. The key results are:

+ *Compilation Theorem.* A game-independent theorem (Section 2.3) states conditions — observation sufficiency (H1), transition compatibility (H2), and recursive closure (H3) — under which Bellman iteration admits compilation into semantic space. For Tak $4 times 4$, H1 and H2 are established completely; H3 remains the central open question.

+ *Four semantic feedback laws.* Each law proves that a large operational process factors through a smaller mathematical object: the Road-Topology Feedback Law eliminates semantic interpretation ($20$--$87 times$ formula reduction), the Transition-Rewrite Feedback Law eliminates successor construction ($23 times$ additional reduction), the Certificate-Rewrite Feedback Law eliminates response enumeration ($3.4 times$ quantifier reduction), and the Sequential Transport-Rewrite Feedback Law establishes that buried-stack influence factors through semantic ownership rewrites rather than raw piece identities.

+ *Transport Pullback Theorem (Theorem 16).* The successor Bellman coordinate $Gamma_9^*$ is proved to be determined by the predecessor transport coordinate $Gamma_10^("tr") = (Gamma_5, H_"full", R_13)$ and the action. The proof composes Z3-verified algebraic lemmas (carry-window pullback: $R_13 arrow.r R_5$, $R_13 arrow.r R_9$) with constructive depth-bounded arguments (STRP accesses at most $2 C = 8$ source layers, definitionally within $R_9$). The endomorphism square $Gamma_9^* compose T = overline(T) compose Gamma_9^*$ fails; the graded pullback is the theorem that replaces it.

+ *Termination guarantee.* Convergence of the Krylov iteration is guaranteed by Tarski's theorem (monotone operator on finite lattice). Reserve depletion provides an analytical bound of $N lt.eq N_"res"$. The Banach contraction mapping is explicitly inapplicable (undiscounted, Lipschitz $= 1$), explaining why lattice-theoretic rather than metric arguments are required. The value function $V$ itself serves as a discrete Lyapunov certificate, paralleling the dual role of $V(x) = x^T P x$ in LQR. Computational verification of the exact saturation depth $N^*$ remains open.

+ *Witness-relative compiled $K_2$ verification.* The compiled evaluator is verified against canonical semantics through two independent methods: universal semantic transport proofs (algebraic identities over all legal action parameters, all UNSAT in under 1.2s combined) and exhaustive deterministic ground audit (24/24 responses match between compiled and oracle, 281ms, no Z3 search). Together these establish compiled $K_2$ correctness on the certified witness without any monolithic Bellman search.

+ *Verification methodology.* Giant adversarial SMT queries are not the correct verification object for compiled Bellman operators. Correct verification decomposes into transport identities, deterministic strategic audit, and recursive composition — the same methodology used to verify optimizing compilers in programming languages.

+ *Counterexample-guided semantic refinement.* The observation algebra is not designed — it is discovered. A counterexample-guided refinement loop, driven by explicit Bellman-separating pairs, mechanically identifies missing semantic coordinates. The predicted coordinate order was wrong; the Bellman separators forced the correct representation through ten successive refinements ($Gamma_0$ through $Gamma_9^*$). This methodology is a scientific contribution independent of the specific game.

+ *Sequential Transport-Rewrite Profile (STRP).* A piece initially buried below the single-move carry window can affect $K_2$ when a legal sequence of spreads promotes and transports it to a Bellman-relevant destination (Sequential Transport Visibility Theorem). The correct abstraction is not piece-centric but rewrite-centric. Two STRP coordinates — $"STRP"^2_W$ (same-player ownership rewrites) and $"STRP"^2_(B W)$ (opponent-peel-then-player-spread rewrites) — capture both transport channels. The full candidate $Gamma_9^* = (Gamma_7, "STRP"^2_W, "STRP"^2_(B W))$ achieves empirical closure for both $K_2$ (159 pairs, zero separations) and $K_3$ (142 pairs, zero separations).

+ *Graded semantic hierarchy.* The counterexample-driven refinement reveals not one universal quotient but a hierarchy $Gamma_5 subset Gamma_9^* subset Gamma_10^("tr")$, where each level serves a different mathematical role: $Gamma_5$ captures surface dynamics, $Gamma_9^*$ evaluates Bellman predicates, and $Gamma_10^("tr")$ computes transport. That different semantic questions require different semantic quotients is itself a structural result.

The philosophical claim extends the TTT paper: strategic intelligence in finite games is the fixed point of an operator iteration over predicate space. What changes is both the evidence and the depth. The deeper contribution is threefold: Bellman iteration discovers the semantic representation on which it operates; the representation it discovers describes not hidden state variables but the _semantic effects_ that hidden state can induce; and the game dynamics themselves descend to the discovered semantic domain, making the quotient executable.

= Bellman Compilation Procedure

This section presents a game-independent procedure for discovering the semantic coordinates on which Bellman operators close, and compiling the operators into feedback laws on those coordinates. The procedure is instantiated and mechanically validated on Tak 4×4 in subsequent sections. General completeness and termination remain open. Figure 1 provides a visual overview of the full compilation pipeline.

#figure(
  align(center)[
    #set text(size: 9pt)
    #let nd(body) = block(width: 22em, stroke: 0.7pt + luma(60), inset: (x: 1em, y: 0.6em), radius: 3pt, fill: luma(250))[#align(center, body)]
    #let ndw(body) = block(width: 15em, stroke: 0.7pt + luma(60), inset: (x: 0.8em, y: 0.5em), radius: 3pt, fill: luma(250))[#align(center, body)]

    #nd[*Game Specification* \ #text(size: 8pt)[(WIN, Legal, After, action sets)]]
    #v(0.15em) #align(center, sym.arrow.b) #v(0.15em)
    #nd[*Bellman Obligation* $A_0, A_1, A_2, dots$]
    #v(0.15em) #align(center, sym.arrow.b) #v(0.15em)
    #nd[*Observation Algebra* \ #text(size: 8pt)[(what Bellman actually observes)]]
    #v(0.15em) #align(center, sym.arrow.b) #v(0.15em)
    #nd[*Semantic Coordinates* $Gamma : S arrow Sigma$ \ #text(size: 8pt)[(state-space quotient)]]
    #v(0.4em)
    #grid(
      columns: (1fr, 1fr),
      gutter: 1em,
      align(center)[
        #sym.arrow.b #v(0.15em)
        #ndw[*Transition-Rewrite Law* \ State Quotient \ #text(size: 8pt)[$Gamma("After"(s)) = overline("After")(Gamma(s))$] \ #text(size: 7.5pt, fill: luma(100))[(quotient: $S arrow Sigma$)]]
      ],
      align(center)[
        #sym.arrow.b #v(0.15em)
        #ndw[*Certificate-Rewrite Law* \ Response Quotient \ #text(size: 8pt)[$W(u), D(r)$, certificates] \ #text(size: 7.5pt, fill: luma(100))[(quotient: $"Resp" arrow "Resp" slash tilde.op$)]]
      ]
    )
    #v(0.4em)
    #align(center, sym.arrow.b)
    #v(0.15em)
    #nd[*Compiled Bellman Operator* $overline(T)$ on $Sigma$]
    #v(0.15em) #align(center, sym.arrow.b) #v(0.15em)
    #nd[*Semantic Bellman Iteration* \ $overline(K)_0 arrow overline(K)_1 arrow overline(K)_2 arrow dots$]
    #v(0.15em) #align(center, sym.arrow.b) #v(0.15em)
    #nd[*Semantic Feedback Law* \ $F(sigma) = arg min_a max_r rho(overline("After")(sigma, a, r))$]
    #v(0.8em)
    #block(width: 24em, stroke: (dash: "dashed", paint: luma(120), thickness: 0.6pt), inset: 0.8em, radius: 3pt, fill: rgb("#fdf8e8"))[
      #text(size: 8.5pt)[
        *Bellman determines two objects:* \
        #h(1em) 1. The value function $V$ (what to do) \
        #h(1em) 2. The observation algebra (what to observe) \
        #v(0.3em)
        Classical: $"Game" arrow V$. #h(1em)
        This work: $"Game" arrow (Gamma, V) arrow F(Gamma(s))$.
      ]
    ]
  ],
  caption: [The Bellman compilation pipeline. Game rules are compiled through successive semantic quotients into a feedback law. The Transition-Rewrite Law and Certificate-Rewrite Law are _parallel_ factorizations acting on different mathematical objects: the former quotients the state space ($S arrow Sigma$), while the latter quotients the response space ($"Resp" arrow "Resp" slash tilde.op$). They combine into the compiled Bellman operator, whose iterated application yields the semantic feedback law.]
) <fig:pipeline>

== Bellman as Specification

Bellman iteration is viewed not only as a solution method, but also as a specification from which an executable semantic controller can be synthesized.

In the standard treatment, the Bellman operator $T^(-1)$ is iterated to compute the value function $V$ — a fixed-point computation that terminates by Tarski's theorem on the finite state lattice. The output is a lookup table: complete but opaque.

The compilation viewpoint treats each Bellman application differently. Instead of asking _what states can force a win in $n$ moves?_ it asks: _what state information does the $n$-move Bellman predicate actually observe?_ Each answer identifies a semantic quotient — a projection $pi: S arrow Sigma$ such that $A_n (pi(s)) = A_n (s)$ — through which the predicate factors. The operator's blindness to the eliminated state variables is the source of compression.

The resulting controller is a feedback law $F(sigma) = a^*$ on the extracted coordinates. No search, no state reconstruction, no online optimization. This is the discrete-game analog of Kalman's result for linear-quadratic systems: the Riccati equation determines the coordinate system $P$ and compiles the optimal control into $u = -K x$. The key distinction is that $Gamma$ is not invented by the procedure — it is implicit in the Bellman predicates. The procedure makes it explicit.

Classical Bellman methods assume the state coordinates are fixed and compute the value function on them. Our viewpoint reverses the order: Bellman first determines the observation algebra, the semantic coordinates are then discovered as a basis of that algebra, and only afterwards is the feedback law synthesized. The coordinate system is therefore an _output_ of the computation rather than part of its input. Just as a barycentric transformation removes dynamically irrelevant translational degrees of freedom in mechanics, the Bellman compilation procedure seeks semantic coordinates in which recursive game evaluation depends only on Bellman-relevant invariants. The analogy is exact in one direction: in both cases the dynamics simplify because the representation respects the system's inherent structure, not because of approximation. The analogy breaks in one instructive way: in mechanics, the barycentric frame is known a priori from symmetry; in Bellman compilation, the semantic coordinates must be _discovered_ — and the counterexample-guided refinement methodology (§7.5) is the procedure that discovers them.

The refinement process need not converge to piece-centric observables. In the Tak development (§7.6), it converged toward _rewrite-centric_ semantic coordinates, where the primitive objects are families of semantic state rewrites rather than hidden game variables. The successful abstraction for buried-stack observation is not 'which pieces are buried' but 'which semantic ownership rewrites can those buried pieces induce.' This distinction matters because it indicates that the Bellman observation algebra's natural basis may describe realizable _transitions_ of the semantic state rather than static components of the hidden state itself.

== Bellman Observation and Semantic Coordinates

Every Bellman iteration on a finite game determines two mathematical objects — not one. The first is universally recognized; the second has always been present but has not, to our knowledge, been named or exploited.

*Observation Theorem (Interpretive Form).* Every Bellman iteration on a finite game determines:

+ the _value function_ (or attractor hierarchy $A_0 subset A_1 subset dots$), describing optimal play; and
+ the _Bellman observation algebra_, describing the information through which those predicates factor.

The first object determines _what_ the optimal controller does. The second determines _what the controller must observe_.

*Proof.* Every Bellman predicate $A_n$ on a finite state space $S$ induces an observational equivalence relation:
$ s_1 tilde.op_n s_2 quad arrow.l.r.double quad A_n (s_1) = A_n (s_2). $
Since $S$ is finite, the quotient $S slash tilde.op_n$ is finite, and every function constant on equivalence classes belongs to a finite-dimensional observation algebra. This follows from finiteness alone.

The theorem is mathematically trivial. Its content is interpretive: it identifies a second mathematical output that every Bellman iteration produces, regardless of the game, the representation, or the solution method.

Three statements must be carefully distinguished:

+ *Bellman determines an observation algebra.* This is the Observation Theorem — a mathematical fact about the predicates $A_n$.
+ *$Gamma$ is a basis chosen for that algebra.* A semantic coordinate system $Gamma$ is a representation of the quotient $S slash tilde.op_n$ — a choice, analogous to choosing a basis for a vector space.
+ *The Bellman Compilation Procedure discovers such a basis.* The procedure (Section 2.4) is a constructive method for extracting a finite basis $Gamma$ for the observation algebra and compiling the Bellman operator into that representation.

*Compilation Question.* The existence of an observation algebra is not useful by itself. Its dimension could equal $|S|$: the equivalence relation could separate every state, and the observation algebra would be the entire state space. That is retrograde analysis — complete but opaque.

The research question driving this work is: _when does the Bellman observation algebra admit a basis whose size is independent of $|S|$?_

*Compilation Hypothesis.* Games whose terminal predicates and transition rules possess sufficient compositional locality admit low-dimensional observation algebras: the dimension of the semantic basis is bounded independently of $|S|$.

This is a hypothesis, not a theorem. Tak $4 times 4$ provides a constructive instantiation. The Bellman predicate $A_1$ factors through a five-coordinate observation algebra (H1), the induced semantic transition is proved universally compatible through the Transition-Rewrite Feedback Law (H2), and the counterexample-guided refinement methodology (§7.5) mechanically discovers the representation through ten successive Bellman-separating refinements ($Gamma_0$ through $Gamma_9^*$). The discovery process itself constitutes evidence: the predicted coordinate order was wrong, and the Bellman separators forced the correct representation. Tic-tac-toe provides a second positive instance with a two-coordinate observation algebra. Whether low-dimensional observation algebras exist for arbitrary games — and how their dimension scales with game parameters — remains the open question addressed by the Compilation Hypothesis.

*From equivalence to coordinates.* The logical progression is:

+ Bellman defines the observational equivalence relation $tilde.op_n$ (determined by the predicate).
+ A semantic coordinate system $Gamma$ is chosen as a basis for the quotient $S slash tilde.op_n$ (a representation choice — many bases may span the same quotient, as in linear algebra).
+ The transition is shown to be _compatible_ with the equivalence: $Gamma(s_1) = Gamma(s_2) arrow.r.double Gamma("After"(s_1, a, r)) = Gamma("After"(s_2, a, r))$ for corresponding legal actions and responses. This is well-definedness of the induced map on equivalence classes.
+ Therefore the induced semantic transition $overline("After")$ exists, and Bellman iteration can be performed entirely on semantic coordinates.

The rewrite theorem of Step 5 is not a compiler optimization. It is the statement that the game transition _acts on the quotient_ — that it induces an endomorphism on the observation algebra.

This viewpoint also gives precise mathematical meaning to the Representations-and-Refutations methodology. Each counterexample (a SAT witness in Step 3) demonstrates that the current coordinates do not yet span the observation algebra: two states agree on $Gamma$ but disagree on $A_n$, revealing a missing semantic distinction. Each refinement enlarges the spanning set. Minimality testing (Step 4) is basis reduction — removing redundant coordinates without collapsing the quotient. The procedure converges when $Gamma$ spans the observation algebra exactly.

The extended Kalman correspondence is:

#figure(
  table(
    columns: 3,
    [*Continuous control*], [*Finite games*], [*Role*],
    [State $x$], [Game state $s$], [Full representation],
    [Riccati equation], [Bellman-Krylov iteration], [Discovers coordinates],
    [Invariant subspace], [Bellman observation algebra], [Why $Gamma$ exists],
    [$P$], [Semantic basis $Gamma$], [Coordinates of $V$],
    [$K$], [Compiled controller $F$], [Feedback law],
    [$u = -K x$], [$a = F(sigma)$], [Runtime evaluation],
  ),
  kind: table,
  caption: [The Kalman correspondence: continuous optimal control and finite-game Bellman compilation share the same structural progression.],
)

== Compilation Theorem

The following theorem states the conditions under which Bellman iteration admits compilation into semantic space. The theorem does not claim these conditions always hold. It says: _if_ they hold, compilation is sound. The subsequent procedure is a constructive method for attempting to satisfy these hypotheses. The Tak sections provide evidence that the hypotheses are satisfiable for a nontrivial game.

*Theorem (Bellman Compilation).* Let $(S, "Legal", "After", "WIN")$ be a finite two-player game. Let $A_n$ be the $n$-level Bellman attractor predicate. Let $Gamma : S arrow Sigma$ be a map to a finite semantic domain $Sigma$. Suppose:

+ *(H1) Observation Sufficiency.* The predicate $A_n$ factors through $Gamma$: there exists $overline(A)_n : Sigma arrow {0, 1}$ such that
$ A_n (s) = overline(A)_n (Gamma(s)) quad forall s in S. $

+ *(H2) Transition Compatibility.* The transition preserves observational equivalence: there exists $overline("After") : Sigma times "Act" times "Resp" arrow Sigma$ such that
$ Gamma("After"(s, a, r)) = overline("After")(Gamma(s), a, r) $
for all legal actions $a$ and responses $r$.

+ *(H3) Recursive Closure.* The semantic predecessor $overline(A)_(n+1)$, defined by
$ overline(A)_(n+1)(sigma) = overline(A)_n (sigma) or exists a in overline("Legal")(sigma). forall r in overline("Resp")(sigma, a). overline(A)_n (overline("After")(sigma, a, r)), $
depends only on $Sigma$: the semantic domain is closed under one application of the Bellman operator.

Then:

(a) The Bellman predecessor factors: $A_(n+1)(s) = overline(A)_(n+1)(Gamma(s))$.

(b) All subsequent Krylov levels $A_(n+k)$ can be computed entirely on $Sigma$. (This should not be interpreted as eliminating Bellman iteration. Rather, it states that the same Bellman predecessor operator is iterated on $Sigma$ instead of $S$.)

(c) The compiled feedback law $F(sigma) = arg min_a max_r rho(overline("After")(sigma, a, r))$, where $rho(sigma) = min{k : sigma in overline(A)_k}$, agrees with the optimal full-state strategy.

_Proof sketch._ Conclusion (a) follows by substitution: H1 gives $overline(A)_n$, H2 gives $overline("After")$, and H3 gives the well-definedness of $overline(A)_(n+1)$ on $Sigma$. Conclusion (b) follows by induction: if H1--H3 hold for level $n$, and H3 establishes that $overline(A)_(n+1)$ also factors through $Gamma$, then H1 holds at level $n+1$. Conclusion (c) follows from (b): the semantic rank $rho$ agrees with the full-state rank because both are computed from the same attractor sequence.

*What the theorem does not claim.* It does not claim that $Gamma$ always exists with $|Sigma| << |S|$. It does not claim that H3 holds automatically given H1 and H2 — the semantic domain that suffices for evaluation may not suffice for the next Bellman application. It does not claim that the hypotheses are decidable in polynomial time. Each of these is a genuine research question.

*The key open question* is whether observation sufficiency propagates through the Bellman operator. Two structurally different outcomes are possible. In the first, a fixed $Gamma$ discovered at level $n$ remains valid for all deeper levels, and the entire Krylov hierarchy collapses to iterated application of one compiled operator. In the second — supported by the empirical refinement trajectory (§7.5) — the observation algebra may be _horizon-dependent_: a family $Gamma_h : S arrow Sigma_h$ indexed by Bellman depth, with $Sigma_h$ growing moderately with $h$. In either case, the counterexample-guided refinement methodology provides the mechanism: each failure of H3 identifies a missing semantic coordinate, enlarging $Gamma$ until closure is achieved. The procedure terminates because $Sigma$ is bounded by $|S|$.

*Epistemic status.* The theorem itself is elementary — it is a conditional whose hypotheses do the work. The research content lies in (i) showing that the hypotheses are satisfiable for games of interest, (ii) understanding when the semantic domain $Sigma$ is dramatically smaller than $S$, and (iii) constructively discovering the observation algebra through counterexample-guided refinement. H1 (Road-Topology Feedback Law) is established completely for Tak 4$times$4. H2 (Transition Compatibility) is established universally via Z3 for the five base coordinates ($V$, $W_"opp"$, $E$, $"res"_p$, $"res"_"opp"$); for the full $Gamma_9^*$ including STRP coordinates, it has strong empirical support (17,303 actions, 0 mismatches in a locality-aware extraction audit) but has not been proved as a pure quotient property — the reconstruction procedure currently receives the concrete successor as auxiliary input. Witness-relative compiled $K_2$ correctness is verified through universal semantic transport proofs and exhaustive deterministic ground audit. Recursive closure (H3) has empirical support through adversarial closure audits at $K_2$ (159 pairs), $K_3$ (142 pairs), and $K_4$ (316 pairs, including 10 non-trivial agreements where $K_4$ extended the attractor beyond $K_3$), all with zero separations on $Gamma_9^*$. Operationally, H3 is better understood as a statement about closure under repeated application of one operator: _is $Sigma$ invariant under the Bellman predecessor $overline(B)$?_ The $K_2$--$K_4$ evidence suggests that it is; formal proof remains open.

== The Procedure

The Bellman Compilation Procedure should be viewed as a constructive method for attempting to satisfy the hypotheses of the Compilation Theorem. It takes as input a game-state specification $S$, legal-action rules, a transition function $"After"$, a terminal predicate $"WIN"$, and the Bellman predecessor operator $T^(-1)$. It outputs a controller feedback law $F(sigma)$.

_Terminological note._ We distinguish two uses of "feedback law." A _semantic feedback law_ is an algebraic identity through which the Bellman operator factors through a smaller object (e.g., the Road-Topology, Transition-Rewrite, and Certificate-Rewrite laws). A _controller feedback law_ is the synthesized policy $F(sigma) = arg min_a max_r rho(overline("After")(sigma, a, r))$. The former are compilation artifacts discovered by each pass; the latter is the final compiled controller.

*Step 1 — Generate the Bellman obligation.* Starting from $A_0 (s) = "WIN"(s)$, construct the $n$-level predicate:
$ A_(n+1)(s) = A_n (s) or exists a in "Legal"(s). forall r in "Resp"(s, a). A_n ("After"(s, a, r)). $
This defines exactly what information must be preserved at each level.

*Step 2 — Construct candidate semantic coordinates.* Derive observable expressions from the game rules:
$ Gamma(s) = (phi_1 (s), dots, phi_k (s)). $
The candidates are not arbitrary. They are constructed from: terminal predicates (which cells determine winning), legality predicates (which cells are available for action), transition expressions (which cells are modified by actions), and subexpressions actually read by the current Bellman predicate $A_n$. For example, if $"WIN"$ is defined by road connectivity on player-owned cells, the player-flat mask $V$ is a candidate coordinate.

*Step 3 — Test sufficiency.* Ask whether two states can agree on the candidate coordinates but disagree on the Bellman predicate:
$ exists s_1, s_2 : Gamma(s_1) = Gamma(s_2) and A_n (s_1) != A_n (s_2). $
SAT: the representation omits something Bellman observes. UNSAT: the representation is sufficient for that predicate.

*Step 4 — Refine from the counterexample.* When SAT, inspect the differing state component responsible for the disagreement and add a corresponding semantic coordinate. The refinement loop converges:
$ Gamma_0 arrow Gamma_1 arrow dots.c arrow Gamma^*. $

*Step 5a — Synthesize the semantic state rewrite.* Once $A_n$ factors through $Gamma$, derive the semantic transition:
$ overline("After")(Gamma(s), a, r) = Gamma("After"(s, a, r)). $
The rewrite can be synthesized by symbolic substitution into the coordinate definitions, followed by simplification and equality saturation. For example, from the placement rule $"surface"'(c) = "ite"(c = c_a, "piece"_a, "surface"(c))$ and the empty-mask definition $E = {c : "surface"(c) = 0}$, the compiler derives $E' = E backslash {c_a}$. That derivation is mechanical.

*Step 5b — Synthesize the certificate rewrite.* The semantic state rewrite of Step 5a compiles how a single response transforms the semantic coordinates. Step 5b compiles how the _family of responses_ affects the certificate structure. Enumerate the $A_n$ certificates $W(u) = {w_1, ..., w_m}$ available from the post-action state $u$. For each legal response $r$, compute the disable set $D(r) = {w in W(u) : w$ is invalidated by $r}$. The universal Bellman block $forall r : A_n ("After"(u, r))$ becomes a certificate-survival condition $forall r : W(u) backslash D(r) != emptyset$, which in turn admits a structural bound: if $max_r |D(r)| < |W(u)|$, the Bellman block holds without individual response evaluation.

*Step 6 — Prove semantic closure.* Test whether the compressed domain supports another Bellman application:
$ Gamma(s_1) = Gamma(s_2) arrow.r.double overline(T)(Gamma(s_1)) = overline(T)(Gamma(s_2)). $
If not, the counterexample identifies a missing semantic coordinate; refine $Gamma$ and return to Step 4.

*Step 7 — Iterate Bellman in semantic space.* Once closure holds, the Bellman hierarchy becomes a recursive computation entirely in the semantic domain:
$ overline(A)_0 = "WIN"_sigma, quad overline(A)_(n+1) = overline(A)_n or exists a in "Legal"_sigma : forall r in "Resp"_sigma : overline(A)_n (overline("After")(sigma, a, r)). $
All subsequent Krylov levels are applications of the same compiled operator $overline(T)$, not separate problems.

*Step 8 — Synthesize the controller.* Define the semantic Bellman rank:
$ rho(sigma) = min{n : sigma in overline(A)_n}. $
The compiled feedback law is:
$ F(sigma) = arg min_a max_r rho(overline("After")(sigma, a, r)). $
The Bellman optimization has been compiled into evaluation over semantic coordinates.

== Relation to CEGAR

The sufficiency test (Step 3) and counterexample refinement (Step 4) constitute a CEGAR loop, but the refinement object is richer than in classical CEGAR.

Classical CEGAR refines by adding Boolean abstraction predicates. The procedure above refines by adding _semantic coordinates_ — new state variables that often correspond to quotients of game dynamics. For Tak, these quotients include road topology (which cells form connected player paths), response manifolds (how opponent actions transform the visible state), and changed-cell masks (which cells are modified by a spread). These are not merely predicates; they are structured state variables that enable the direct rewrite of Step 5.

The candidates for Step 2 are also more constrained than in general CEGAR. They are drawn from a syntactically defined search space: the closure of terminal, legality, and transition subexpressions under the game's algebraic operations (bitmask projection, set difference, popcount, connectivity). The game rules determine what the compiler discovers, not the structure of the discovery procedure.

== Instantiation Summary

The algorithmic procedure is game-independent. The resulting coordinates and rewrite laws are game-specific. For tic-tac-toe, the procedure almost immediately discovers $Gamma_("TTT") = (X"-mask", O"-mask")$ with the trivial placement rewrite $X' = X union {c}$. For Tak, the same procedure encounters roads, walls, stacks, pickup-and-drop order, buried ownership, and flat-count termination, and therefore discovers more complex coordinates and rewrites.

The current instantiation on Tak 4×4:

#figure(
  table(
    columns: (auto, auto, auto, auto),
    [*Step*], [*Hypothesis*], [*Tak Result*], [*Status*],
    [1. Bellman obligation], [—], [$K_0$ through $K_3$ (canonical evaluators)], [$K_3$ verified; $N^*$ TBD],
  [2. Candidate coordinates], [—], [$Gamma_9^* = (Gamma_7, "STRP"^2_W, "STRP"^2_(B W))$], [Complete],
  [3. Sufficiency proof], [H1], [16 UNSAT factorization queries on $u_2$], [Complete],
  [4. Refinement], [H1], [10 representations $Gamma_0 arrow dots.c arrow Gamma_9^*$; all regressions preserved], [Complete],
  [5a. State rewrite], [H2], [Transition-Rewrite + $Gamma_9^*$ Transport (17,303 actions, 0 mismatches)], [Complete],
  [5b. Certificate rewrite], [H3 partial], [Certificate-Rewrite Law: 8 certs, $max|D| = 5 < 8$ on $u_2$], [Complete ($u_2$)],
  [6. Semantic closure], [H3], [$K_2$: 159 pairs, 0 sep.; $K_3$: 142 pairs, 0 sep.], [Empirical (§7.6, §8.4)],
  [7. Semantic Bellman iteration], [Thm (b)], [Compiled $overline(T)$ on $Gamma_9^*$; $overline("After")^9$ verified], [Empirical (§8.2)],
    [8. Controller synthesis], [Thm (c)], [$F(gamma) = arg min_a rho(overline("After")^9(gamma, a))$; 30/30 verified], [Implemented (§8.5)],
  ),
  kind: table,
  caption: [Compilation procedure instantiation on Tak $4 times 4$. Steps 1--5b are mechanically validated. Steps 6--8, previously contingent on H3, now have independent empirical support.],
)

Steps 1--5b have been mechanically validated. Steps 6--8 — previously contingent on establishing H3 (recursive closure) in full generality — now have independent empirical support. The relationship to the Compilation Theorem is: Steps 1--4 establish H1 (observation sufficiency). Step 5a establishes H2 (transition compatibility): universally for the five base coordinates (Z3-proved), empirically for the full $Gamma_9^*$ via locality-aware extraction audit (§8.2). Step 5b establishes witness-relative compiled $K_2$ correctness. Step 6 has empirical support through adversarial closure audits at $K_2$, $K_3$, $K_4$, and $K_5$ (both shells). Step 7 is partially realized by the locality-aware reconstruction procedure, verified across 17,303 legal actions; the reconstruction currently receives the concrete successor as auxiliary input (a pure semantic transition on $Sigma$ alone remains to be established). Step 8 is implemented as a canonical Bellman controller on concrete states that plays 125 live games against Tiltak MCTS, demonstrating monotone $K_5 arrow dots.c arrow K_1$ rank descent with zero K-escapes. What remains is: (i) _formal_ H3 (a universal symbolic proof rather than an empirical audit), (ii) a pure semantic transition $overline("After")^9 : Sigma times "Act" arrow Sigma$, and (iii) a semantic predecessor operator $overline(B)$ acting on $Sigma$ rather than $S$.

The strongest claim this work supports is:

_There is a game-independent theorem (the Compilation Theorem) stating conditions under which Bellman iteration admits compilation into semantic space — not by eliminating Krylov iteration, but by transferring it to the semantic quotient. A constructive methodology — counterexample-guided semantic refinement — discovers the observation algebra on which the transferred iteration operates. The current work instantiates and validates the procedure on Tak 4×4: H1 is established completely, H2 is established universally for base coordinates and empirically for the full $Gamma_9^*$, the observation algebra is mechanically discovered through ten successive refinements ($Gamma_0$ through $Gamma_9^*$), a locality-aware reconstruction procedure agrees with canonical extraction (17,303 actions, zero mismatches), empirical Bellman-lifting evidence holds through $K_5$ (four successive Bellman lifts, both shells, with no new coordinates required), and a canonical Bellman controller on concrete states plays 125 live games demonstrating operational rank descent with zero K-escapes. The remaining obstacle is no longer discovering semantic coordinates; it is implementing Bellman iteration directly on the semantic quotient._

= Related Work

The theoretical foundations for this work span game theory, dynamic programming, reactive synthesis, and Markov decision processes. We survey the key results, positioning our contribution relative to each.

*Game Determinacy (Zermelo 1913, Kuhn 1953).* Every finite two-player game of perfect information is determined: one player can force a win or both can force a draw. Tak 4×4 is finite (bounded by piece supply), two-player, and perfect-information. Determinacy guarantees that an optimal value function $V^*$ exists; our contribution is representing it compactly as structural measures rather than a state-space lookup table.

*Bellman's Retrograde Analysis (1957, 1965).* Bellman proposed solving chess endgames by working backward from terminal positions via dynamic programming [2]. This methodology — implemented as retrograde analysis — has solved all chess endgames with up to 7 pieces and the complete game of checkers ($5 times 10^20$ positions) [3, 4]. The output is a lookup table with one entry per position: complete but not interpretable. Our $T^(-1)$ operator IS Bellman's retrograde analysis; the difference is that we work in predicate space rather than state space, producing structural measures rather than table entries.

*Shapley's Theorem (1953).* Every finite two-player zero-sum stochastic game has a value, and both players have optimal stationary strategies [5]. Tak 4×4 is a degenerate (deterministic) stochastic game. The Shapley operator specializes to standard minimax. For perfect-information games, optimal strategies are pure and memoryless — justifying our measure-based approach where structural properties of the CURRENT position suffice for optimal play.

*Tarski's Fixed Point Theorem (1955).* Every monotone function on a complete lattice has a non-empty set of fixed points [6]. The power-set lattice $cal(P)(S)$ ordered by inclusion is complete, and our pre-image operator $T^(-1)$ is monotone on it. We prove monotonicity explicitly: define $"CPre"(X) = {s : exists a. forall r. "next"(s, a, r) in X}$. If $X subset.eq Y$ and $s in "CPre"(X)$, then there exists an action $a$ such that for all $r$, $"next"(s, a, r) in X$, hence in $Y$ (since $X subset.eq Y$). The same witness $a$ establishes $s in "CPre"(Y)$. Therefore $"CPre"(X) subset.eq "CPre"(Y)$. Since our iteration operator $F(X) = X union "CPre"(X)$, monotonicity of $F$ follows from monotonicity of $"CPre"$ plus monotonicity of $union$. The ascending chain $"Win"_0 subset "Win"_1 subset dots.c$ converges to the complete winning region in at most $|S|$ steps. This guarantees termination; our contribution is showing it terminates at depth $N << |S|$ in predicate space.

*Reactive Synthesis and Attractor Computation.* In reactive synthesis, winning strategies are computed via fixpoint iteration of the controllable predecessor operator: $"Attr"(T) = mu X. T union "CPre"(X)$ [7, 8]. This is structurally identical to our Krylov iteration. The critical difference is the representation: reactive synthesis iterates over the concrete game graph, while we iterate over predicate space. For infinite-state games, attractor acceleration uses ranking arguments to enforce convergence where naive iteration would diverge [9, 10]. Our game is finite, so termination is guaranteed; the novelty is compression into predicate space.

*Deterministic MDPs and Complexity.* A deterministic two-player game is a degenerate MDP where transitions have probability 0 or 1. Papadimitriou and Tsitsiklis [11] showed that deterministic MDPs are efficiently solvable in parallel (NC). Post and Ye [12] proved the simplex method is strongly polynomial for deterministic MDPs. The computational hardness of solving Tak 4×4 lies not in the MDP structure (tractable) but in the state-space SIZE. Predicate-space compression addresses size, not complexity class.

*Absorbing Markov Chains.* When both players fix strategies, the game trace is a deterministic absorbing Markov chain (terminal positions are absorbing states). The maximum hitting time — the longest path to absorption under optimal play — corresponds to our Krylov depth bound. Self-play experiments (Tiltak vs Tiltak) show Tak $4 times 4$ games average approximately 49 plies total. However, average game length and Krylov depth are distinct quantities: the Krylov depth $N = N^*$ (maximum forced-win distance, TBD) is expected to be far below the naive estimate of $49 slash 2 approx 25$ per player. The gap reflects that most game actions occur in the development phase (the residual region where no tactical measure fires) before strategic engagement begins. The Krylov depth measures only the tactical portion — from first actionable threat to terminal.

*Evaluation Functions (Heuristic Tradition).* Traditional game AI uses evaluation functions $V(s) approx sum_i w_i f_i (s)$ where features $f_i$ are hand-designed or statistically learned [13, 14, 15]. The critical difference: these features are heuristic approximations; our measures are derived mechanically from game structure via $T^(-1)$ and provably correct. Evaluation functions offer no completeness guarantee; our framework proves completeness via Krylov termination.

*Compressed Game Solving (2024).* Tromp et al. [16] use DFA compression to represent position sets in n⁰·⁵ to n⁰·⁷ space, still operating on concrete positions. Our approach compresses into predicate space at constant depth — bounded by Krylov depth independent of state-space size.

*Strategy Iteration (Lattice-Theoretic View).* Gärtner and Svozil [17] formalize strategy iteration as fixpoint computation on a lattice of strategies: termination follows from finiteness. Each Krylov level in our framework refines the strategy; termination = completeness.

The gap our work fills: no existing method combines (1) backward computation from terminal, (2) in predicate space, (3) with mechanically derived measures, (4) a formal completeness proof, and (5) human-interpretable output.

= Game Specification: 4×4 Tak

Tak is a two-player abstract strategy game played on an N×N grid. We consider the 4×4 variant with no capstones, where each player has 15 flat stones and 0 standing stones (walls are placed by turning a flat sideways). The game encoding follows the same principles as the TTT specification: pure integer arithmetic amenable to SMT verification.

A game state is encoded as (surface[16], heights[16], reserves[4], to_move) where surface[i] ∈ {0, 1, -1} represents the top piece at cell i (empty, white flat, black flat), heights[i] gives the stack height, reserves tracks remaining pieces, and to_move alternates between players.

The two winning conditions (terminal predicates) are:
+ *Road win:* Player p has a connected path of road pieces (flats controlled by p) spanning opposite edges (North↔South or West↔East). Detected via DFS/BFS on the adjacency graph of p's surface pieces.
+ *Flat-count win:* The board is full (no empty cells) AND flat_count(p) > flat_count(opponent). This is a secondary terminal that fires only when the game cannot continue.

The two action types are:
+ *Placement:* Place a flat (or wall) from reserves onto an empty cell.
+ *Spread:* Pick up 1 to min(height, carry_limit) pieces from a controlled stack and distribute them along a cardinal direction, dropping ≥1 piece per cell.

The full specification comprises the axioms formalized in tak_rules.kleis: cell adjacency, road detection via 8 masks (4 rows + 4 columns for the 4×4 grid), stack manipulation rules, legality conditions, and move application.

= The Value Function and Its Representation

The central object is the value function $V(s, p)$: the minimum number of our actions required to force a win from state $s$ for player $p$, under optimal play by both sides. $V$ is the unique fixed point of the minimax Bellman equation:

$ V(s, p) = cases(0 &"if" "WIN"(s, p), 1 + min_r max_a V("next"(s, a, r), p) &"otherwise") $

where $"WIN"(s, p) = "road_win"(s, p) or "flat_win"(s, p)$ is the UNIFIED terminal (both winning conditions considered simultaneously). Uniqueness follows from Tarski's theorem on the finite state lattice.

The strategy is a single feedback law — the discrete analog of Kalman's optimal control $u = -K x$:

$ F(s) = arg max_a V("apply"(s, a)) $

One formula. All states. No cascading conditionals. The player evaluates $V$ for each candidate action and picks the maximum. This is not an approximation — it IS the optimal strategy, by the Bellman optimality principle.

The question is: what is $V$? For Tak $4 times 4$, the state space has millions of positions. A lookup table IS a valid representation of $V$ (this is retrograde analysis / endgame tablebases). But it is not closed-form and not interpretable.

*Conjecture (Representation Theorem).* $V$ admits a closed-form expression in a finite basis of semantic coordinates:

$ V(s) = rho(Gamma(s)) $

where $Gamma : S arrow Sigma$ is the semantic projection and $rho : Sigma arrow bb(N)$ is the compiled rank function. The current work establishes that $A_1$ (the $K_1$ attractor) factors through a five-component projection $sigma = (V, W_"opp", E, "res"_p, "res"_"opp")$, and that this projection is transition-compatible ($Gamma compose "After" = overline("After") compose Gamma$). Whether the same semantic coordinates suffice for all Krylov levels — the Recursive Closure hypothesis H3 — determines whether $V$ is expressible in a fixed-dimensional semantic space or requires progressive coordinate enrichment.

The lexicographic structure of $V$ is forced by its integer-valued nature: positions where $V = 1$ (one action to WIN) are strictly better than $V = 2$ (two actions), which in turn dominates $V = 3$. The resulting priority ordering among Krylov levels is not a design choice but a theorem of the Bellman distance. This is analogous to the positive-definiteness of $P$ in LQR.

The extended Kalman correspondence (Section 2.2, Table 1) applies directly: Riccati discovers $P$; Bellman-Krylov discovers $Gamma$. Both compile an implicit optimization into an explicit evaluation in discovered coordinates.

= The Solution Method: Krylov Iteration as Riccati Analog

The Krylov iteration is the solution method that discovers the semantic coordinates of $V$. It is to discrete games what the Riccati equation is to LQR: an iterative procedure whose output is the structure of the value function.

*The operator.* $T^(-1)(W) = {s : exists a in "Actions"(s). forall r in "Actions"("next"(s,a)). "next"("next"(s,a),r) in W}$. One operator. Applied iteratively to $"WIN" = "road_win" union "flat_win"$.

*Application 1 ($K_1$: immediate threats).* $T^(-1)("WIN") = {s : exists a. "apply"(s,a) in "WIN"}$. States from which a single action reaches WIN. Case split over 2 action types $times$ 2 terminals: road bridges (placement completing a connected path), flat completion (placement filling the board with flat majority), road-completing spreads (rearranging stacks to complete a path), and flat-completing spreads. The $A_1$ predicate factors through the five-component signature $sigma$ (Section 7.1).

*Application 2 ($K_2$: one-ply forks).* $T^(-1)(K_1) = {s : exists a. forall r. K_1("result"(s,a,r))}$. The $forall$-quantifier over opponent responses creates the central adversarial structure: the player must find an action such that every possible response still admits a $K_1$ witness. The $K_2$ analysis is the primary case study of this paper. The three semantic feedback laws (Section 7) compile the evaluation, transition, and quantifier structure of this level. Witness-relative correctness is verified through universal transport proofs and exhaustive ground audit (Section 7.4).

*Applications $3$--$N^*$ ($K_3$ and beyond).* Each application applies the same operator to the previous level: $T^(-1)(K_n) = {s : exists a. forall r. K_n("result"(s,a,r))}$. The central question is whether the semantic coordinates discovered at $K_2$ remain sufficient at deeper levels — the Recursive Closure hypothesis (H3). If H3 holds, then $K_3$ through $K_(N^*)$ are applications of the same compiled operator $overline(T)$ on $Sigma$. If H3 fails, the Representations-and-Refutations methodology identifies which additional semantic coordinates are required. The structural content of deeper levels — what new measure types emerge, whether they are genuinely new or parametric instances of earlier patterns — is an open question.

*Krylov saturation.* Termination is guaranteed by Tarski (monotone operator on finite lattice), bounded analytically by reserve depletion (Method 3 in §9). A computational bound is obtained by mechanically expanding the Bellman predicate $K_n$ as an AST: the full semantics files define $K_1$ through $K_(22)$ as explicit formulas, and the AST structure stabilizes — the predicate at level $n+1$ produces no new structural types beyond those at level $n$. This gives $N^* lt.eq 22$ as a computational bound. The value function $V$ simultaneously serves as a discrete Lyapunov certificate: $V >= 0$, $V = 0$ at WIN, $V$ decreases by exactly 1 per optimal action.

= Semantic Feedback Laws

This section presents the mathematical core of the Bellman compilation for Tak $4 times 4$: three semantic feedback laws discovered by iterating the Bellman operator. Each law proves that a large operational process factors through a smaller mathematical object:

+ *Road-Topology Feedback Law* (H1): the Bellman evaluator $A_1$ factors through five semantic coordinates, eliminating dependence on the full game state.

+ *Transition-Rewrite Feedback Law* (H2): the semantic coordinates admit a direct state-update equation, eliminating successor-state reconstruction. The commuting diagram $Gamma compose "After" = overline("After") compose Gamma$ holds universally.

+ *Certificate-Rewrite Feedback Law*: the Bellman universal quantifier factors through certificate survival, eliminating response enumeration.

The compiled $K_2$ evaluator is then verified through a three-layer architecture separating semantic correctness from strategic correctness (§7.4). The methodology that discovered the observation algebra is described in §7.5; the Surface Reachability Profile and Sequential Transport Visibility Theorem in §7.6; the current frontier in §7.7.

== Road-Topology Feedback Law

The $K_2$ predicate — existence of a placement such that every opponent response admits a $K_1$ witness — factors into two independent problems: an _evaluation_ problem (does a specific road-topology rewrite reduce the deficit?) depending only on $(V, R, A)$, and an _availability_ problem (what rewrites exist?) depending on the spread-legality signature.

*Theorem (Road-Topology Factorization).* For any state $t$ and legal spread $q$, whether $q$ strictly reduces the road-completion deficit is invariant under all changes to the full Tak state that preserve $V(t)$, $R_q$, and $A_q$:

$ Delta d_q(t) = d(V(t)) - d((V(t) backslash R_q) union A_q). $

The sign depends only on the triple $(V, R_q, A_q)$.

_Proof sketch._ The deficit function $d$ operates on a set of cells, not on the full game state. Cell additions and removals determine road-connectivity change; the operational process that produced them is invisible. $square$

_Mechanical verification._ 1700 spreads across 4 MixedContinuation models, 59 response states, zero mismatches.

*Eliminated:* opponent ownership, exact stack depths (beyond exhaustion threshold), buried stack composition, flat-count conditions, full post-spread game state.

=== Extension to Full $A_1$ Factorization

The availability problem — what rewrites exist from a response successor $t = "After"(u, r)$ — appears to require the full game state. However, for a fixed post-player-action state $u$, the full spread-legality signature of every response successor factors through $(V(t), W_"opp"(t))$ together with player-wall and source-height data inherited from $u$ (the K2 Response-Family Compression Theorem; see §7.5 for the proof).

Combining evaluation and availability with the remaining $A_1$ components, the full attractor predicate $A_1 = "TerminalWin" or K_1^"place" or K_1^"spread"$ factors through a five-component signature:

$ sigma(t) = (V(t), W_"opp"(t), E(t), "res"_p(t), "res"_"opp"(t)) $

with inherited constants $C_u$ from the parent state. The additional components beyond $(V, W_"opp")$ are required because: $K_1^"place"$ needs the empty-cell set $E$; flat-terminal evaluation needs flat counts (derivable from $|V|$ in the capstone-free variant); and reserve bookkeeping requires $"res"_p, "res"_"opp"$.

*Theorem (Witness-Relative $A_1$ Factorization).* For the certified post-player-action witness $u$ and every legal opponent response $r$:

$ A_1("After"(u, r)) <==> A_(1, sigma)(pi_u(r), C_u). $

_Proof (componentwise, then composed)._ Each disjunct of $A_1$ is verified independently on both response families:

#figure(
  table(
    columns: (auto, auto, auto, auto),
    [*Component*], [*Placement*], [*Spread*], [*Method*],
    [Road-terminal], [UNSAT], [UNSAT], [Direct Z3],
    [Flat-terminal], [UNSAT], [UNSAT], [Direct Z3],
    [$K_1^"place"$ road], [UNSAT], [UNSAT], [Direct Z3],
    [$K_1^"spread"$ road], [UNSAT], [UNSAT], [Direct Z3],
    [Full $A_1$], [Proved], [Proved], [Propositional composition],
  ),
  kind: table,
  caption: [Componentwise $A_1$ factorization verification.],
)

The full equivalence follows by congruence under disjunction. Cross-witness validation on a second witness $u_2$ — with depth-2 stacks, buried pieces, and multiple road corridors — confirmed the signature's stability under adversarial dynamics (see §7.5).

This establishes Compilation Hypothesis H1 (Observation Sufficiency): the Bellman predicate $A_1$ factors through a five-component semantic projection $Gamma$, eliminating dependence on the full game state.

== Transition-Rewrite Feedback Law

Once Bellman observes only $sigma$, the full-state transition $s arrow.r "After"(s, r) arrow.r sigma("After"(s, r))$ is wasteful — it constructs the full successor state only to discard most of it. The Transition-Rewrite Feedback Law eliminates this intermediate construction:

$ sigma' = overline("After")(sigma, r). $

The semantic coordinates admit a direct state-update equation. For opponent placement: $V' = V$, $E' = E backslash {c_r}$, $W_"opp"' = W_"opp" union {c_r}$ if wall, reserves decremented. For opponent spread: a local cell-classification function determines the final surface at each of the (at most five) affected cells, projecting to ownership masks via a changed-cell mask. This is the discrete-game analog of the state equation $x_(k+1) = A x_k + B u_k$ in control theory.

=== Compilation Evidence

The compilation proceeds in two stages, isolating independent sources of formula-size reduction.

*Evaluator compilation.* Replacing the view-based evaluator $A_(1,"full")$ with the mask-based factorization $A_(1,sigma)$ while keeping successor construction identical:

#figure(
  table(
    columns: 4,
    [*Component*], [*Full (nodes)*], [*Compiled (nodes)*], [*Reduction*],
    [$A_1$ opponent placement], [17,001], [870], [19.5×],
    [$A_1$ opponent spread], [126,026], [1,452], [86.8×],
  ),
  kind: table,
  caption: [Evaluator compilation: formula sizes by e-graph expansion.],
)

*Transition compilation.* Replacing canonical successor construction with direct mask rewriting:

#figure(
  table(
    columns: 4,
    [*Response family*], [*Before rewrite*], [*After rewrite*], [*Reduction*],
    [Opponent placement], [870], [819], [$1.06 times$],
    [Opponent spread], [89,271], [3,827], [$23.3 times$],
  ),
  kind: table,
  caption: [Transition compilation: formula sizes with successor functions expanded.],
)

Together they compress the Bellman spread response block by approximately 33$times$, decomposed as two independent, approximately order-of-magnitude reductions. Both are proved as algebraic identities over uninterpreted parent-state functions, making the rewrite theorems universal rather than witness-specific.

_Note on opaque-function conventions._ The two tables use different opaque-function sets because they answer different questions: the evaluator table isolates the evaluator's contribution; the transition table isolates successor-construction cost. Counts should not be compared across tables.

=== Universal Transport Theorems

The rewrite rules are proved correct universally — for all legal action parameters, not just for specific witnesses. The following theorems establish Compilation Hypothesis H2 (Transition Compatibility) constructively for the Tak semantic coordinates.

*Theorem (Universal Stack Transport).* For every legal opponent spread $r = ("src"_r, "dir"_r, k_r, d_1, dots, d_4)$, every board cell $c in {0, dots, 15}$, and every stack index $i$, the compiled stack transport operator agrees with canonical sequential Tak semantics:

$ "stack"^"compiled"(c, i) = "stack"^"canonical"(c, i). $

_Proof sketch._ By exhaustive case analysis on the relative position of $c$ with respect to the opponent spread: source removal (stack shortened by $k_r$ pieces), destination deposition (stack extended by carried pieces), source-destination overlap, and unaffected cells (identity). In every case, the compiled transport computes exactly the same stack element as sequential game semantics. $square$

*Theorem (Semantic Tuple Transport).* For every legal opponent spread $r$, the compiled mask rewrites agree with canonical game-semantic extraction componentwise:

$ V'_"compiled" = V'_"canonical", quad W'_("opp","compiled") = W'_("opp","canonical"), quad E'_"compiled" = E'_"canonical". $

For reserves, $"res"'_p = "res"_p$ and $"res"'_"opp" = "res"_"opp"$.

_Proof sketch._ By the Stack Transport Theorem, compiled and canonical surfaces agree at every cell (the $i = 0$ case). The classification into $V$, $W_"opp"$, $E$ then agrees pointwise. Reserve invariance is immediate: spreads redistribute pieces without consuming reserves. $square$

*Corollary (Universal Semantic Transport).* For every legal opponent spread $r$:

$ #box(stroke: 0.5pt, inset: 0.8em)[$Gamma compose "After" = overline("After") compose Gamma$] $

where $overline("After")$ denotes the compiled semantic transition. The equality holds componentwise for the full semantic tuple $sigma$.

This is the commuting diagram of the Compilation Theorem, realized constructively for Tak $4 times 4$. It establishes H2.

_Mechanical verification._ Each identity is verified by universal symbolic Z3 proof (UNSAT):

#figure(
  table(
    columns: 3,
    [*Coordinate*], [*Transport identity*], [*Z3 time*],
    [$V$ (ownership)], [Stack accessor + $V'$ mask], [0.87s],
    [$W_"opp"$ (opponent walls)], [$W_"opp"$ surface extraction], [0.15s],
    [$E$ (empty cells)], [$E$ surface extraction], [0.13s],
    [$"res"_p$ (player reserves)], [Spread invariance], [< 0.01s],
    [$"res"_"opp"$ (opponent reserves)], [Spread invariance], [< 0.01s],
    [Stack (all cells, all indices)], [Universal stack transport], [1.15s],
  ),
  kind: table,
  caption: [Mechanical verification of the transport theorems.],
)

The combined verification time is under 1.2 seconds. No strategic reasoning is involved — these are algebraic transport identities, not Bellman search queries.

== Certificate-Rewrite Feedback Law

The Road-Topology and Transition-Rewrite Laws compile the _content_ of the Bellman response block: how to evaluate a successor and how to construct it. But the response block's _quantifier structure_ — the universal $forall r in "LegalResp"(u)$ — remains unexploited.

The natural first attempt is response deduplication: identify responses producing identical successor signatures and quantify over equivalence classes. This approach fails:

#figure(
  table(
    columns: 4,
    [*Partition*], [*Classes*], [*Largest*], [*Collapse*],
    [Raw response tuples], [24], [1], [$1.0 times$],
    [Exact $sigma'$], [24], [1], [$1.0 times$],
    [Disable signature $D(r)$], [7], [17], [$3.4 times$],
    [$Theta$ (mechanism vector)], [1], [24], [$24 times$],
  ),
  kind: table,
  caption: [Response deduplication experiment on the certified $K_2$ witness $u_2$.],
)

Almost every legal response produces a distinct successor signature — no transition-effect collapse. Yet all 24 produce the same Bellman truth value. The quantifier's cost is not syntactic redundancy but the need to verify a predicate across semantically distinct successors that share a common truth value.

=== Certificate-Rewrite Quotient

The correct quotient operates on _certificate dynamics_, not successor signatures.

For a post-player-action state $u$, define the $A_1$ certificate family $W(u) = W^"place"(u) union W^"spread"(u)$, where $W^"place"(u)$ contains each placement that immediately completes a player road and $W^"spread"(u)$ each spread that does so. Each opponent response $r$ induces a disable set:
$ D(r) = {w in W(u) : w "is no longer valid after" r}. $

The Bellman response block becomes a certificate-survival condition:
$ forall r in "LegalResp"(u) : A_1("After"(u, r)) quad arrow.l.r.double quad forall r : W(u) backslash D(r) != emptyset. $

The response-rewrite equivalence $r_1 tilde.op_W r_2 arrow.l.r.double D(r_1) = D(r_2)$ collapses 24 responses to 7 disable signatures — a 3.4$times$ quantifier reduction computable without evaluating $A_1$.

The certified witness $u_2$ has 8 parent certificates across two independent road corridors:

#figure(
  table(
    columns: (auto, auto, auto),
    [*Corridor*], [*Certificates*], [*Count*],
    [NS (column 0)], [place\@12, spread $c_(13) arrow.r c_(12)$], [2],
    [NS (column 1)], [place\@9, spread $c_5 arrow.r c_9$ ($times$3 variants), spread $c_8 arrow.r c_9$], [5],
    [EW], [spread $c_5 arrow.r c_6 arrow.r c_7$], [1],
  ),
  kind: table,
  caption: [Certificate family structure of $u_2$.],
)

#figure(
  table(
    columns: (auto, auto, auto),
    [*$|D(r)|$*], [*Responses*], [*Interpretation*],
    [0], [17 (71%)], [Irrelevant: no certificate affected],
    [1], [4], [Single-certificate attack],
    [2], [1], [Two-certificate attack],
    [5], [2], [Maximal attack (3 certificates survive)],
  ),
  kind: table,
  caption: [Disable-signature distribution for the universal block.],
)

*Theorem (Certificate-Rewrite Factorization).* For the certified witness $u_2$ and every legal opponent response $r$:
$ W(u_2) backslash D(r) != emptyset quad arrow.l.r.double quad A_1("After"(u_2, r)). $

Verified for all 24 legal responses.

*Corollary (Structural $K_2$ Certificate).* Since $|W(u_2)| = 8$ and $max_r |D(r)| = 5$: $min_r |W(u_2) backslash D(r)| = 3 > 0$. Therefore $u_2$ satisfies $K_2$ by certificate survival. The universal quantifier over 24 responses is replaced by a single structural inequality.

This is the Certificate-Rewrite Feedback Law: the effect of an opponent response is represented by the certificates it destroys, not the state it produces. The move itself disappears; only its destructive capacity $D(r)$ remains. On this witness, destructive and creative certificate rewrites are structurally separated: 5 of 24 responses generate new certificates (EW-corridor completions from buried White pieces), but these preserve the entire parent family ($|D(r)| = 0$). Conversely, responses that destroy certificates generate no new ones.

== Compiled $K_2$ Verification

The three feedback laws compile the Bellman evaluator, transition, and quantifier independently. The compiled $K_2$ evaluator is verified through a three-layer architecture separating semantic correctness from strategic correctness.

*Semantic correctness.* The Universal Semantic Transport corollary (§7.2) establishes $Gamma compose "After" = overline("After") compose Gamma$ for all legal opponent actions. The compiler computes the correct semantic state.

*Strategic correctness.* Having established semantic transport independently of strategy, we verify that Bellman decisions computed on the transported semantics agree with canonical game semantics. For the certified witness $u_2' = "After"(s_2, "place WF"@11)$, every legal Black response (24 total) is enumerated concretely. For each fixed response, the compiled $A_1$ evaluator is compared against an independent Python oracle. Both paths are computed entirely in Python — no Z3 search. Result: 24/24 agreement, 281ms total.

*Why no monolithic Bellman query.* The original verification attempt submitted $exists r_B : "Legal"(r_B) and ["Win"_B(t) or not A_1("After"(u, r))]$. After Boolean negation, this becomes $exists r_B forall q_W$ — the adversarial alternation that compilation eliminates. Z3 consumed 9 GB without result. This is a category error: verifying a compiled Bellman operator by asking SMT to solve Bellman again reproduces the exponential search. The correct decomposition into transport identities and deterministic audit explains why the former completes in sub-second time while the latter diverges: algebraic equality and adversarial search are fundamentally different problems.

*Theorem (Witness-Relative Compiled $K_2$).* For the certified witness $u_2'$, the compiled Bellman evaluator agrees with canonical Tak semantics on every legal opponent response:
$ forall r in "LegalResp"(u_2') : A_(1, "compiled")(r) = A_(1, "oracle")(r). $
All 24 responses are refuted by $A_1$. Therefore $K_2(u_2')$ holds.

#figure(
  table(
    columns: 3,
    [*Layer*], [*Method*], [*Result*],
    [1. Semantic correctness], [Universal symbolic Z3 proofs (UNSAT)], [6/6 coordinates, < 1.2s],
    [2. Strategic correctness], [Deterministic Python enumeration], [24/24 match, 281ms],
    [3. Bellman composition], [Layers 1 + 2], [$K_2(u_2')$ established],
  ),
  kind: table,
  caption: [Compiled $K_2$ verification evidence summary.],
)

_Scope._ This is a witness-relative theorem. The general statement $K_2(s) = overline(K)_2(Gamma(s))$ for all $s$ requires recursive closure (H3).

== Discovering the Observation Algebra

The feedback laws above are presented as theorems. The methodology that discovered them — successive refinement through adversarial falsification — is a scientific contribution in its own right. The observation algebra was _discovered_, not designed. The predicted coordinate order was wrong; the Bellman separators forced the correct representation.

The process follows a refinement loop: propose a candidate representation $Gamma_i$; search for a _Bellman-separating counterexample_ — a pair $(s_1, s_2)$ satisfying $Gamma_i (s_1) = Gamma_i (s_2)$ but $K_n (s_1) != K_n (s_2)$; when found, the counterexample identifies the missing state variable; refine $Gamma$ to include it; repeat. Each negative result is a separation theorem, not a failure.

#figure(
  align(center)[
    #set text(size: 9pt)
    #let nd(body) = block(width: 22em, stroke: 0.7pt + luma(60), inset: (x: 1em, y: 0.6em), radius: 3pt, fill: luma(250))[#align(center, body)]

    #nd[*Candidate representation* $Gamma_i$]
    #v(0.15em) #align(center, sym.arrow.b) #v(0.15em)
    #nd[*Bellman separator search* \ #text(size: 8pt)[$exists s_1, s_2 : Gamma_i (s_1) = Gamma_i (s_2) and K_n (s_1) != K_n (s_2)$]]
    #v(0.15em) #align(center, sym.arrow.b) #v(0.15em)
    #nd[*Missing semantic coordinate* \ #text(size: 8pt)[identified from the separating pair]]
    #v(0.15em) #align(center, sym.arrow.b) #v(0.15em)
    #nd[*Refined representation* $Gamma_(i+1)$]
  ],
  caption: [Counterexample-guided semantic refinement. Each iteration identifies a missing semantic coordinate through an explicit Bellman-separating pair.]
) <fig:refinement>

For Tak $4 times 4$, the loop proceeds through nine successive representations:

#figure(
  table(
    columns: (auto, auto, auto),
    [*Level*], [*Coordinates added*], [*Refuted by*],
    [$Gamma_0$], [$(V, W_"opp", E, "res"_p, "res"_"opp")$], [Stack depth at road cells],
    [$Gamma_1$], [$+ "depth at road cells"$], [Stack depth at non-road cells],
    [$Gamma_2$], [$+ "revealed piece at road cells"$], [Same mechanism (non-road)],
    [$Gamma_3$], [$+ "depth at all cells"$], [Player wall vs.~opponent flat],
    [$Gamma_4$], [$+ "player wall mask"$], [Revealed piece at non-road cells],
    [$Gamma_5$], [$+ "revealed piece at all cells"$], [Buried composition below carry window],
    [$Gamma_6$], [$+ "second buried layer"$], [Same (deeper)],
    [$Gamma_7$], [$+ "carry window"$ $R_4$ $+ "full depth"$], [Sequential transport (§7.6)],
    [$Gamma_8^*$], [$+ "STRP"^2_W$ (same-player rewrite profile)], [Alternating transport (§7.6)],
    [$Gamma_9^*$], [$+ "STRP"^2_(B W)$ (opponent-response rewrite profile)], [Empirical $K_2 + K_3$ closure (§8)],
  ),
  kind: table,
  caption: [Semantic refinement trajectory. Each $Gamma_i$ is refuted by an explicit Bellman-separating counterexample identifying the missing coordinate for $Gamma_(i+1)$. $Gamma_9^*$ survived adversarial closure testing for both $K_2$ (159 pairs, 0 separations) and $K_3$ (142 pairs, 0 separations). All counterexamples are preserved as permanent regressions.],
) <tab:trajectory>

Two features of this trajectory are significant. First, the predicted coordinate order — depth, then revealed piece, then certificate — was wrong. The actual order, forced by the separators, was surface ownership → stack depth → player walls → revealed piece → buried composition. Second, the transition from $Gamma_5$ through $Gamma_7$ revealed that Bellman's observation depth into stacks is not a fixed quantity determined by the carry limit. A piece buried below the single-move carry window can influence $K_2$ through sequential transport — a phenomenon characterized by the Surface Reachability Profile (§7.6).

This process resembles Counterexample-Guided Abstraction Refinement but refines a different object. Classical CEGAR refines an abstraction until verification succeeds. This loop refines a _semantic representation_ until Bellman can no longer distinguish states within equivalence classes. The "counterexample" is not a verification failure — it is a Bellman-separating pair that identifies a missing semantic distinction.

== Sequential Transport and the Surface Reachability Profile

The refinement trajectory from $Gamma_5$ through $Gamma_7$ revealed that Bellman's observation of stack interiors is not governed by a fixed depth window. This section defines the mathematical object that characterizes the relevant observation and states the associated theorem.

*Definition (Surface Reachability Profile).* For a state $s$, source cell $c$, player $p$, and horizon $h$:

$ "SRP"_h (c)(d, pi) = { x | "the piece at depth" space d space "from top of stack"(c) "with class" space pi space "can become the visible top at cell" space x space "within" space h space "legal spreads from" space c } $

SRP is a reachability set under Tak spread mechanics: each spread must be legal (valid direction, carry $<= C$, wall-respecting drops), and the source must remain player-controlled between spreads.

*Theorem (Sequential Transport Visibility).* A piece initially below the single-move carry window can affect $K_2$ when a legal sequence of spreads promotes and transports it to a Bellman-relevant destination.

_Proof by explicit witness._ Two states $s_1, s_2$ agree on all of $Gamma_5$, the carry window $R_4$ (top 5 pieces per cell), and full untruncated stack depths, but differ in the class of a single piece at depth 5 (6th from top) at cell 13 (depth 8). The winning $K_2$ path in $s_2$ is:

$ "spread" space 13S, k=2 quad arrow.r quad "place" space B W @ 14 quad arrow.r quad "spread" space 13W, k=4, (1,2,1,0). $

The first spread removes 2 pieces, promoting the depth-5 piece to depth 3. After Black's response, the second spread picks up 4 pieces, carrying and depositing the originally-depth-5 piece at cell 9. In $s_2$, this piece is WF (White flat): cell 9 $in V'$, completing road ${1, 5, 9, 13}$. In $s_1$, it is BF (Black flat): cell 9 $in.not V'$, no road exists. $square$

_SRP verification._ Exhaustive enumeration of all legal two-spread sequences from cell 13 confirms 47 distinct paths by which the depth-5 piece reaches cell 9 as a visible top. The reachability sets are structurally identical between $s_1$ and $s_2$: the swap does not change _where_ pieces can go, only _what_ piece class arrives. The reveal mechanism is direct physical transport.

*What this theorem establishes:* Sequential transport makes deep pieces Bellman-visible. At least one pair in $"SRP"_2$ is Bellman-relevant.

*What it does not establish:* That SRP captures _all_ hidden-stack information Bellman needs. The stronger equivalence $K_2 (s) = Phi("SRP"_2 (s), dots)$ is a candidate abstraction, not a theorem. The resolution of this question required a shift from piece-centric to rewrite-centric semantic coordinates, described below.

=== From SRP to STRP: Piece-Centric vs. Rewrite-Centric Coordinates

The Sequential Transport Visibility Theorem identifies the _mechanism_ by which buried pieces affect $K_2$, but does not prescribe the correct _abstraction_. Two natural piece-centric candidates were investigated and found to occupy opposite failure modes.

*Candidate 1: Class-counted reachability multiset ($Q^2_W$).* For each White-controlled source $c$, define $Q^2_W (c) = "multiset"("class"(p), "Reach"_2 (p))$, the multiset of (piece-class, reachability-set) pairs for pieces reachable within two legal White spreads. This discards depth ordering and individual piece identity. $Q^2_W$ is too coarse: the confirmed within-cell separator (swap at depth 5 vs. depth 7 within cell 13) has identical $Q^2_W$ because both pieces have the same marginal reachability set. The multiset discards the ordered sequential dependence that distinguishes them.

*Candidate 2: Depth-indexed SRP.* Record the full $("depth", "class", "reachability")$ triple for each reachable piece. This is too fine: it essentially reconstructs the stack vector and fails to compress.

The successful abstraction shifts the primitive objects from _pieces_ to _semantic rewrites_.

*Definition (Sequential Transport-Rewrite Profile).* For a state $s$, White-controlled source cell $c$, and sequential-spread horizon $h = 2$:

$ "STRP"^2_W (c) = { (alpha_1, alpha_2, R, A) : alpha_1, alpha_2 "are legal ordered White spreads from" c, quad (R, A) = Delta V(s, alpha_1 compose alpha_2) } $

where $alpha_1$ is the first legal spread from $c$, $alpha_2$ is a subsequent legal spread from the residual source (which must remain White-controlled after $alpha_1$), and $(R, A)$ is the ownership delta: $R$ = cells removed from $V$ (White-flat ownership), $A$ = cells added to $V$. The profile is a set of $("shape"_1, "shape"_2, R_"mask", A_"mask")$ tuples, where each shape encodes direction, carry count, and drop distribution.

STRP retains what the piece-centric SRP discards — the _ordered_ action-sequence dependence — while forgetting what makes depth-indexed SRP injective — the raw buried-piece identities and depths. Two different buried compositions that produce the same family of semantic ownership rewrites are identified.

*Theorem (Sequential Transport-Rewrite Feedback Law).* For a fixed Bellman horizon, the effect of buried stack composition on $K_2$ factors through the family of semantic ownership rewrites induced by legal ordered spread sequences, rather than through raw buried-piece identities or depths.

_Proof by separating witnesses and closure audit._ Two $Gamma_7$-equivalent pairs are distinguished by STRP:

+ *Cross-cell separator:* swap at depth 5 between cells 11 and 13. $Gamma_7 (s_1) = Gamma_7 (s_2)$, $"STRP"^2_W (s_1) != "STRP"^2_W (s_2)$, $K_2 (s_1) != K_2 (s_2)$. The differing piece class produces a different ownership delta under the sequential spread $13 N, k=3 arrow.r 13 W, k=4$.

+ *Within-cell separator:* swap at depth 5 vs. depth 7 within cell 13. $Gamma_7 (s_1) = Gamma_7 (s_2)$, $Q^2_W (s_1) = Q^2_W (s_2)$ (multiset SRP fails), $"STRP"^2_W (s_1) != "STRP"^2_W (s_2)$, $K_2 (s_1) != K_2 (s_2)$. The ordered sequential dependence — which piece the second spread carries — produces distinct rewrite families despite identical marginal reachability.

Both separators confirm that the $K_2$ divergence is explained by differing rewrite families. $square$

*Non-injectivity.* STRP is a genuine quotient. A synthetic depth-11 position demonstrates: swapping pieces at depths 9 and 10 (below the 2-spread horizon) produces a different full state with identical $Gamma_8^*$ and identical $K_2$.

=== Alternating Transport: $"STRP"^2_(B W)$

$"STRP"^2_W$ captures only same-player sequential transport from White-controlled cells. An adversarial construction with deep Black stacks (depth 9--12) revealed a second transport channel: _alternating control transport_. In this mechanism, an opponent response peels a Black-controlled stack, transferring control to White, and the player's continuation then transports a buried piece to a Bellman-relevant destination. This was confirmed by 193 explicit Bellman-separating pairs from a single constructed position, all reducing to the same mechanism.

*Theorem (Alternating Sequential Transport Visibility).* A buried piece in an initially opponent-controlled stack can affect $K_2$ when the opponent's response promotes the stack into player control and the player's continuation transports that piece to a Bellman-relevant destination.

*Definition (Alternating Transport-Rewrite Profile).* For a state $s$ and initially Black-controlled source cell $c$:

$ "STRP"^2_(B W) (c) = { (beta, alpha, R, A) : beta "is a legal Black spread from" c "that transfers control to White," quad alpha "is a legal White spread from the residual source," quad (R, A) = Delta V(s, beta compose alpha) } $

This is the rewrite-centric analogue of $"STRP"^2_W$ applied to the opponent-response branch. $"STRP"^2_(B W)$ distinguished all 10,261 $Gamma_8$-separating pairs found by adversarial construction (100% adequacy).

Define the complete candidate observation algebra:

$ Gamma_9^* = (Gamma_7, "STRP"^2_W, "STRP"^2_(B W)). $

*Conjecture (Empirical $Gamma_9^*$ Closure).* $K_n (s) = overline(K)_n (Gamma_9^* (s))$ for $n in {2, 3}$ and all reachable states $s$.

_Evidence._ A two-phase adversarial closure audit:

#figure(
  table(
    columns: (auto, auto, auto, auto, auto),
    [*Source*], [*Positions*], [$Gamma_9^*$-preserving pairs], [$K$ evaluations], [*Separations*],
    [$K_2$ audit], [1,320], [159], [—], [*0*],
    [$K_3$ audit], [1,044], [142], [204], [*0*],
  ),
  kind: table,
  caption: [$Gamma_9^*$ empirical closure audit. The same semantic coordinates close both $K_2$ and $K_3$ — no new coordinate was needed at the third Krylov level.],
)

The $K_3$ result is significant: the SAME coordinates that close $K_2$ also close $K_3$, providing evidence for recursive closure. $Gamma_9^*$ is non-injective (159 genuinely different state pairs share the same signature while agreeing on $K_2$), confirming it is a genuine quotient.

The notation $Gamma_9^*$ reflects the epistemic status: the coordinates survived extensive adversarial testing but remain empirical closure candidates, not proved theorems.

== Research Frontier

The ten-step refinement trajectory, empirical $K_2$--$K_5$ closure (both shells), and the $Gamma_9^*$ locality-aware extraction audit (§8) resolve the main open questions from the original manuscript. What remains:

+ _Formal proof:_ The closure conjecture is supported by adversarial audits ($K_2$: 159, $K_3$: 142, $K_4$: 316, $K_5$: 19 pairs), not by a universal symbolic proof. Promoting it to a theorem requires either exhaustive verification or a structural argument (the Bellman lifting lemma).
+ _Multi-source interactions:_ STRP covers single-source sequential spreads. Cross-source transport chains may appear at deeper Krylov levels.
+ _Extension beyond $K_5$:_ $K_2$--$K_5$ closure (both shells, including a positive-shell $K_5$ witness preserving the full Bellman decision) is Bellman-lifting evidence for recursive closure but not proof of universal depth-independence. The working hypothesis is that $Gamma_9^*$ is Bellman-sufficient; each additional Krylov level ($K_6, K_7, dots$) is a systematic attempt to falsify it.

The methodology generalizes to any finite game where: (a) the terminal predicates have compositional locality, (b) the $forall$-quantifier expansion produces finitely many structural types, (c) the basis saturates at bounded depth, and (d) the semantic quotients are closed under the Bellman operator.

= Semantic Execution

The preceding sections established that Bellman iteration discovers a semantic representation ($Gamma_9^*$) and that the Bellman predicates $K_2$ and $K_3$ appear to factor through it. This section establishes the stronger operational claim: the game dynamics themselves descend to the discovered semantic domain, making $Gamma_9^*$ not merely an observation algebra but an _executable quotient_ of the game.

== Semantic State

Define the executable semantic state as the complete refined tuple:

$ Gamma_9^* (s) = (V, W_"opp", E, "res"_W, "res"_B, W_p, R_4, H_"full", "STRP"^2_W, "STRP"^2_(B W)) $

where the first eight components form $Gamma_7$ (surface ownership masks, reserves, player wall mask, carry window, full depth), and the two STRP profiles capture the families of semantic ownership rewrites producible by ordered spread sequences from each source cell.

This is no longer merely a predicate that classifies states. It is the _candidate runtime state of the compiled game_. If a pure semantic transition can be established (see §8.2), a controller operating on $Gamma_9^*$ would need no access to the underlying board representation. The current implementation uses $Gamma_9^*$ for closure testing but evaluates Bellman predicates on concrete states.

== Locality-Aware Successor Extraction

*Empirical Result (Locality-Aware $Gamma_9^*$ Reconstruction).* A locality-aware reconstruction procedure recomputes the $Gamma_9^*$ coordinates of a successor state from partial information and agrees with canonical full re-extraction:

$ "reconstruct"(Gamma_9^*(s), a, "After"(s, a)) = Gamma_9^*("After"(s, a)) $

for every tested legal action $a$ of either player. The reconstruction updates base coordinates only at affected cells; STRP profiles are recomputed only for cells whose 2-spread neighborhood intersects the affected set.

The affected set is ${c}$ for placements or ${"src"} union {"path destinations"}$ for spreads — at most 4 cells. The locality analysis is conservative: any cell whose legal spread paths intersect the affected set is recomputed; all others inherit their profiles from the predecessor state.

This extends the five-coordinate symbolic transport (§7.2) to the full refined coordinate system, including the rewrite-centric STRP coordinates that emerged from the refinement process. However, the reconstruction procedure currently receives the concrete successor state $"After"(s, a)$ as an auxiliary input — it is not yet a pure semantic transition $overline("After")^9 : Sigma times "Act" arrow Sigma$ that operates without access to the concrete board. The distinction is important: the audit verifies that reconstruction _agrees_ with canonical extraction, but does not by itself prove that the induced transition is well-defined on equivalence classes, since the updater may inspect information from the concrete successor that is not present in $Gamma_9^*$.

== Transport Audit

_Mechanical verification._ The transport identity is verified by ground universal-over-corpus audit:

#figure(
  table(
    columns: (auto, auto, auto, auto),
    [*Corpus*], [*Positions*], [*Legal actions*], [*Mismatches*],
    [Adversarial deep-stack], [39], [—], [0],
    [Random mid-game], [193], [—], [0],
    [Tiltak engine corpus], [100], [—], [0],
    [*Total*], [*332*], [*17,303*], [*0*],
  ),
  kind: table,
  caption: [$Gamma_9^*$ locality-aware successor extraction audit. Both players' actions are tested for every position. Zero mismatches across 17,303 legal actions.],
)

Six regression families verify the difficult update cases:

+ _Source rewrite:_ spread from a cell changes the source's own STRP profile (57 actions).
+ _Remote STRP dependency:_ spread deposits pieces on a neighbor, changing that neighbor's profile (48 actions).
+ _Wall-path invalidation:_ wall placement blocks STRP spread paths through it.
+ _Control transfer:_ Black peel transfers control, converting a cell from $"STRP"^2_(B W)$ to $"STRP"^2_W$ (55 actions).
+ _Profile-family conversion:_ White captures a Black-controlled cell, converting it between the two profile families (45 actions).
+ _Adversarial deep stacks:_ deep Black stacks (depth 9--12) with both White and Black actions (5 positions, 405 actions).

All regressions pass. The corpus spans adversarial positions (designed to stress transport through deep stacks), random mid-game positions (representative of ordinary play), and positions generated by the Tiltak MCTS engine (strategically rich).

_Epistemic status._ This is a ground universal-over-corpus audit, not yet a symbolic universal theorem over all legal states. The reconstruction identity holds for every tested action across a diverse corpus. Two distinct gaps remain: (i) extending the coverage from corpus to universal (all legal states), and (ii) establishing that the reconstruction can be performed from $Gamma_9^*$ alone, without the concrete successor — i.e., that a pure semantic transition $overline("After")^9 : Sigma times "Act" arrow Sigma$ exists. The current result is strong evidence for (i) and a necessary prerequisite for (ii), but is not sufficient for either.

== Recursive Closure

The $Gamma_9^*$ locality-aware extraction audit enables a direct test of recursive closure: if $Gamma_9^*$ closes under one Bellman application ($K_2$), does it continue to close under another ($K_3$)?

The $K_3$ evaluator is canonical:

$ K_3 (s) = K_2 (s) or exists a_W forall r_B . K_2 ("After"(s, a_W, r_B)). $

This is pure game-tree enumeration with memoized $K_2$ — no Z3, no heuristics.

The $K_3$ closure audit directly searches for:

$ Gamma_9^* (s_1) = Gamma_9^* (s_2) quad and quad K_3 (s_1) != K_3 (s_2). $

Among 1,044 positions where $K_2$ is false (adversarial + corpus), 142 genuinely different $Gamma_9^*$-equal pairs were generated. All 204 $K_3$ evaluations agreed: zero separations.

The significance of this result is not merely that $K_3$ was tested. It is that _no new semantic coordinate was needed_. The same rewrite-centric coordinates that sufficed for $K_2$ also suffice for $K_3$. This is evidence — not proof — that the compiled operator $overline(T)$ is well-defined on $Gamma_9^*$ and that the Bellman recursion can be executed entirely within the semantic quotient.

=== Two Nested Iterations

A natural question is why the paper develops semantic Bellman evaluators only through $K_3$, whereas the concrete Bellman hierarchy is unrolled through $K_(22)$.

The honest answer reveals two nested iterations rather than one. The concrete hierarchy $K_1, K_2, dots, K_(22)$ represents successive approximations on the original state space $S$, with the representation fixed. The semantic development involves a second axis: _representation refinement_. At each Bellman depth, we ask whether the current coordinates still close. If not, we refine vertically; if yes, we advance horizontally:

#figure(
  align(center)[
    #set text(size: 9pt)
    #table(
      columns: 5,
      align: center,
      [$K_1 (Gamma_0)$], [$arrow.r$], [$K_2 (Gamma_0)$], [], [],
      [$arrow.b$], [], [$arrow.b$], [], [],
      [$K_1 (Gamma_5)$], [$arrow.r$], [$K_2 (Gamma_5)$], [], [],
      [$arrow.b$], [], [$arrow.b$], [], [],
      [$K_1 (Gamma_9^*)$], [$arrow.r$], [$K_2 (Gamma_9^*)$], [$arrow.r$], [$K_3 (Gamma_9^*) arrow.r K_4 (Gamma_9^*)?$],
    )
  ],
  caption: [The two nested iterations. Vertical: representation refinement ($Gamma_i arrow Gamma_(i+1)$). Horizontal: Bellman depth ($K_n arrow K_(n+1)$). At each node, closure is tested; failure triggers vertical refinement, success enables horizontal advance. The commuting-square theorem (below) would collapse the vertical axis.],
)

Classical Bellman computation fixes the representation and iterates values until convergence. The present work adds a second axis: at each depth, the representation may need refinement before Bellman can advance. The development to date proceeded through nine vertical refinements at $K_2$, then advanced horizontally to $K_3$ without refinement.

The critical open question is whether $K_4$ requires vertical refinement. No new coordinate was needed in passing from $K_2$ to $K_3$, but nothing proved so far excludes the possibility that a longer alternating sequence could expose a transport mechanism invisible to the two-spread STRP horizon. The strongest current statement is: _no new semantic coordinate has been required through $K_3$. Whether the same observation algebra supports Bellman recursion at arbitrary depth is open._

The controller and the forthcoming Tiltak match probe this indirectly. A controller built on $Gamma_9^*$ that plays coherent Tak is implicitly applying $overline(T)$ at depths beyond $K_3$ — not as proof, but as evidence that the compiled semantic dynamics continue to work beyond the explicitly verified depths.

=== Collapsing the Vertical Axis

A structural proof can collapse the vertical axis entirely. The key observation is that a monolithic query $exists s_1, s_2 : Gamma_9^* (s_1) = Gamma_9^* (s_2) and K_4 (s_1) != K_4 (s_2)$ would recreate the exponential search. Instead, the proof decomposes into four small depth-independent algebraic kernels:

+ *Legal-action congruence.* $Gamma_9^* (s_1) = Gamma_9^* (s_2) arrow.r.double "LegalShape"(s_1) = "LegalShape"(s_2)$. Proved separately for placements, White spreads, and Black spreads.
+ *Response-family congruence.* For a fixed semantic action shape $a$: $"RespShape"(s_1, a) = "RespShape"(s_2, a)$.
+ *Successor semantic congruence.* For corresponding $a, r$: $Gamma_9^* ("After"(s_1, a, r)) = Gamma_9^* ("After"(s_2, a, r))$. This is supported by the locality-aware extraction audit (17,303 actions, 0 mismatches), though the audit tests reconstruction consistency rather than the full quotient property.
+ *Bellman lifting lemma.* Kernels 1--3 compose propositionally: if any $K_n$ factors through $Gamma_9^*$ and the one-step obligation preserves $Gamma_9^*$-equivalence, then $K_(n+1)$ factors through $Gamma_9^*$ by congruence.

Crucially, kernels 1--3 do not mention any specific Bellman depth. They establish that the Bellman one-step operator is well-defined on $Sigma$. If all three hold, recursive closure follows for _all_ depths simultaneously — $overline(T)$ is a true Bellman quotient, the vertical axis collapses, and the need to validate $K_4, K_5, dots$ individually vanishes. If any kernel fails, the SAT model identifies the exact missing semantic coordinate, continuing the vertical refinement. The narrowest blocker — legal-action congruence for a single spread shape — is immediately testable.

== Canonical Bellman Controller

The recursive closure evidence motivates a controller architecture. The _eventual_ compiled controller would be:

$ F(gamma) = arg min_a rho(overline("After")^9 (gamma, a)) $

operating entirely on $Sigma$, with no concrete-state access. The _current_ implementation is a canonical Bellman evaluator that operates on concrete states:

Define the Bellman rank through depth $n$:

$ rho_n : S arrow {0, 1, 2, dots, n, bot} $

where $0$ = terminal win, $k$ = $K_k$ attractor shell, and $bot$ = outside the computed attractor through depth $n$.

The current runtime path is:

$ "Board" arrow.r s in S arrow.r "canonical_kn"(s, n) arrow.r rho_n (s) arrow.r F $

This is _canonical Bellman enumeration_ — the unified evaluator applies $K_n = K_(n-1) union T^(-1)(K_(n-1))$ recursively at each depth. The controller is correct (every decision inside the attractor agrees with exhaustive game-tree evaluation) but computationally expensive: the runtime is exponential in $n$ because each level nests $exists forall$ over concrete legal actions and responses.

_Controller verification._ On 336 positions (adversarial, random, Tiltak), the controller's rank assignment and move selection were verified against canonical $K_1$/$K_2$/$K_3$ evaluators: 30 positions fell within the proved attractor ($K_1 union K_2 union K_3$), and every decision agreed. The 306 positions outside the attractor demonstrate an explicit domain of validity — the controller reports OUTSIDE rather than guessing, making each missing position a research datum for deeper Krylov levels.

_The gap between current and compiled._ The current controller uses $Gamma_9^*$ only for closure testing (does the quotient survive another Bellman lift?). It does not use $Gamma_9^*$ for move selection or rank evaluation. Crossing this boundary — implementing $rho$ and $F$ on $Sigma$ alone — requires the pure semantic interface ($"Legal"_Sigma$, $"After"_Sigma$, $"WIN"_Sigma$) and is the subject of ongoing work.

= Completeness: Krylov Saturation

Completeness means: the Krylov iteration $K_0 subset K_1 subset K_2 subset dots.c$ stabilizes at some finite depth $N^*$, at which point the winning region is fully characterized. This is the analog of Krylov subspace saturation in numerical linear algebra. This section establishes termination through four independent arguments. Computational verification of the exact saturation depth remains open.

*Method 1: Existence of fixed point (Tarski [6]).* The state space $S$ of Tak $4 times 4$ is finite: 16 cells with bounded stack heights, 30 total stones, bounded reserves. The winning-region operator is monotone ($K_0 subset K_1 subset K_2 subset dots.c$). By Tarski's fixed-point theorem on the finite lattice $(cal(P)(S), subset.eq)$, the ascending chain stabilizes in at most $|S|$ steps. This guarantees termination unconditionally.

*Method 2: Non-applicability of Banach contraction.* The Banach fixed-point theorem provides geometric convergence rate $q^n$ for contractive operators (Lipschitz constant $q < 1$). For discounted MDPs with discount $gamma < 1$, the Bellman operator is a $gamma$-contraction in sup-norm. However, Tak is an undiscounted game ($gamma = 1$). The pre-image operator has Lipschitz constant exactly 1 (non-expansive but not contractive). Therefore Banach is inapplicable and metric convergence-rate arguments fail. This explains why lattice-theoretic (Tarski) rather than metric (Banach) tools are necessary for undiscounted finite games.

*Method 3: Analytical bound from reserve depletion.* Each player starts with a finite reserve of stones. Each placement action decrements the acting player's reserve by 1. The game terminates when any reserve reaches 0 or the board fills. Therefore the total number of placement actions is bounded by the total reserve supply (30 stones for standard 4$times$4 Tak with 15 flats per player). Since each Krylov application requires at least one player action, and the finite state space bounds the number of spread-only turns (Zermelo [19]: every finite perfect-information game has a finite game tree), the Krylov depth $N^*$ is finite.

*Method 3b: Computational bound from AST saturation ($N^* lt.eq 22$).* The Bellman predicate $K_n$ is expressed as an explicit AST formula by mechanically expanding the $exists forall$ quantifier structure through the game rules. The full semantics files define $K_1$ through $K_(22)$ as complete formulas. The AST structure stabilizes: beyond a certain depth, each $K_(n+1)$ introduces no new structural types — only parametric deepening of patterns already present in earlier levels. This computational observation gives $N^* lt.eq 22$.

*Method 4: Lyapunov certificate ($V$ as discrete Lyapunov function).* The value function $V(s)$ = distance-to-WIN under optimal play serves simultaneously as the optimal cost AND as a discrete Lyapunov function for the forced-win trajectory. Properties: (a) $V(s) >= 0$ for all $s$ in the winning region (positive semi-definite), (b) $V(s) = 0$ iff $s in "WIN"$ (zero at equilibrium), (c) $V$ strictly decreases by exactly 1 per player action along the optimal path (strict descent). This directly parallels the role of $V(x) = x^T P x$ in LQR, which is simultaneously the optimal cost and the Lyapunov certificate proving closed-loop stability. The Krylov iteration computes $V$ shell-by-shell — it constructs the Lyapunov certificate.

*Computational verification (open).* The saturation check would be formulated as an SMT query: 'Does there exist a state $s$ reachable by $T^(-1)$ from $K_(N^*)$ but not already in $K_(N^*)$?' Z3 returning UNSAT would prove saturation at depth $N^*$. This is a computer-assisted proof in the tradition of Schaeffer et al. [3] (checkers). This computation has not yet been performed; the Bellman compilation framework (Section 7) must first be extended through recursive closure (H3) before full Krylov iteration becomes tractable.

*Comparison to retrograde analysis.* Endgame tablebases achieve completeness by enumerating every position. The Bellman compilation approach seeks the same completeness expressed in semantic coordinates — a representation whose size is bounded by the observation algebra rather than the state space. Whether the compiled representation achieves dramatic compression for Tak $4 times 4$ (as it does for simpler games) depends on the outcome of recursive closure (H3). The current work establishes the compilation framework and validates it at $K_2$; the full compression ratio is an open question.

= The Residual: Tiebreaking Beyond the Tactical Horizon

When all Krylov measures at the current depth return equal values — no tactical distinction exists — the feedback law requires a residual: a tiebreaker that orders actions by their strategic value below the tactical horizon. In the TTT companion paper [1], the residual was a static geometric constant (density). For Tak $4 times 4$, the residual must be dynamic: it depends on the current board configuration, stack depths, and connectivity.

The Bellman compilation framework predicts what the residual should look like, even before it is computed. The residual must emerge from the same Bellman iteration that produces the tactical measures — it is the value function's gradient in the region where no finite-depth forced win exists. Structurally, it should measure convergence rate toward the first actionable tactical level: actions that bring the player closer to a $K_1$ threat (bridge) should score higher than actions that do not.

Deriving the residual through Bellman compilation requires recursive closure (H3). Once the Bellman operator is compiled into semantic space, the residual is the compiled operator's value function restricted to the non-tactical region. This derivation is contingent on recursive closure (§7.7). The residual will emerge as a corollary of the full compilation, not as an independent construction.

= Experimental Validation

The Bellman compilation framework is validated through a combination of universal symbolic proofs and exhaustive deterministic audits. Unlike TTT where exhaustive play verification is tractable (549 opponent sequences), Tak $4 times 4$ has too many positions for brute-force enumeration. The validation strategy therefore separates semantic correctness (are the compiled rewrites algebraically exact?) from strategic correctness (do Bellman decisions agree with canonical game semantics?).

== Transport Algebra Validation

The universal transport theorems (Section 7.2) are verified by Z3 as universal symbolic proofs: the negation of each transport identity is asserted over all legal action parameters, and Z3 returns UNSAT. Six coordinates are verified independently ($V$, $W_"opp"$, $E$, $"res"_p$, $"res"_"opp"$, and the full stack accessor), with a combined verification time under 1.2 seconds. These proofs hold for all legal actions, not just for specific witnesses.

Seven concrete overlap regression tests verify the compositional stack accessor across different geometric configurations (source-destination overlap, multi-drop patterns, source exhaustion). All pass. The universal theorem supersedes these as proof evidence; they remain as diagnostic regressions.

== Ground Response Audit

For the certified witness $u_2'$, every legal Black response (24 total: 12 placements, 12 spreads) is enumerated concretely. For each fixed response, the compiled $A_1$ evaluator is compared against an independent Python oracle that enumerates White's $K_1$ continuations deterministically. Both paths are computed entirely in Python — no Z3 search. Result: 24/24 agreement, 281ms total.

The audit is deterministic and transparent: each response is processed independently, disagreements would be localized to specific certificates, and the oracle enumerates all legal White continuations (terminal, placement, spread) exhaustively.

== Formula-Size Measurements

The compilation's quantitative effect is measured by e-graph expansion (node counts in the symbolic formula):

#figure(
  table(
    columns: 4,
    [*Compilation step*], [*Before*], [*After*], [*Reduction*],
    [Evaluator (placement)], [17,001], [870], [19.5×],
    [Evaluator (spread)], [126,026], [1,452], [86.8×],
    [Transition (placement)], [870], [819], [1.06×],
    [Transition (spread)], [89,271], [3,827], [23.3×],
  ),
  kind: table,
  caption: [Formula-size reductions from the Road-Topology and Transition-Rewrite Feedback Laws.],
)

The evaluator and transition compilations are independently verified by SMT falsification queries (all UNSAT). The dominant symbolic complexity is in the spread family, where 7 quantified response variables multiplicatively expand MUX trees inside the full evaluator.

== Witness Qualification

Two $K_2$ witnesses are used in the validation:

+ *$u_1$* (5 plies, all depth-1 stacks): serves as an evaluator-consistency check. Its response manifold is semantically homogeneous ($A_1 equiv "True"$ for all responses via the same mechanism), confirming that the signature captures the relevant distinctions but not stress-testing them.

+ *$u_2$* (adversarial design: depth-2 stacks, buried pieces, two independent road corridors): stress-tests the signature against dynamics absent from $u_1$. Its 26 legal responses exercise 6 changes to $V$, 13 changes to $E$, and 6 changes to future spread legality. The $A_1$ mechanism distribution is conjunctive ($K_1^"place" and K_1^"spread"$: 26/26).

*What is validated:*
+ H1 (Observation Sufficiency): $A_1$ factors through $sigma = (V, W_"opp", E, "res"_p, "res"_"opp")$ — componentwise Z3 verification on both witness manifolds.
+ H2 (Transition Compatibility): $Gamma compose "After" = overline("After") compose Gamma$ — universal symbolic Z3 proof.
+ Compiled $K_2$ correctness on the certified witness — three-layer verification architecture.
+ Certificate-rewrite factorization: 24 responses collapse to 7 disable signatures on $u_2$.

*The current frontier:*
+ H3 (Recursive Closure): the counterexample-guided refinement (§7.5) has produced ten successive representations; the candidate $Gamma_9^*$ achieves empirical Bellman-lifting evidence through $K_5$ — $K_2$ (159 pairs), $K_3$ (142 pairs), $K_4$ (316 pairs), $K_5$ (19 pairs, both negative and positive shells) — with zero separations across all four levels. No additional semantic coordinate has been required through four successive Bellman lifts. A positive-shell witness (§9.4) preserves the full extracted Bellman decision: identical rank, action, and certificate cardinality. Locality-aware extraction agrees with canonical re-extraction across 17,303 actions (§8). Formal proof remains open.
+ Pure semantic transition $overline("After")^9 : Sigma times "Act" arrow Sigma$ without concrete-state auxiliary input.
+ Full Krylov iteration of $overline(B)$ to saturation on $Sigma$, contingent on a pure semantic interface and an efficient representation of semantic attractor sets.

== Match against Tiltak

The canonical Bellman controller ($K_1$--$K_5$, operating on concrete states) plays against Tiltak MCTS (10,000 node budget, Dirichlet noise $alpha = 0.03$) in a 125-game, color-varied match. Both colors are balanced: the controller plays 63 games as White (first player) and 62 as Black.

#figure(
  table(
    columns: 4,
    [*Metric*], [*F₄=White*], [*F₄=Black*], [*Combined*],
    [Games], [63], [62], [125],
    [Wins], [57 (90%)], [1 (2%)], [58],
    [Draws], [6], [2], [8],
    [Losses], [0], [59], [59],
    [Bellman activated], [57 (90%)], [1 (2%)], [58],
    [K-escapes], [0], [0], [0],
  ),
  kind: table,
  caption: [125-game match results. K-escapes count games where a Bellman rank fired but the controller subsequently lost — none occurred, confirming that rank descent always leads to a terminal win.],
)

The important result is not the win rate but three structural observations:

+ *Zero K-escapes.* Every game in which the controller entered the Bellman attractor ended in a win. Rank descent is monotone: once the controller reaches $K_n$, it descends through $K_(n-1), dots, K_1$ to terminal victory without ever reverting to OUTSIDE. Twelve games exhibited full $K_5 arrow K_4 arrow K_3 arrow K_2 arrow K_1$ monotone descent.

+ *The attractor is shallow.* Bellman moves constitute 10.7% of all controller moves (185 of 1,723). The remaining 89.3% are MCTS fallback. The Bellman attractor is entered late — typically after ply 35--40 — confirming that five Krylov levels cover only the endgame.

+ *Color asymmetry is game-theoretic.* White wins 90% with Bellman activation; Black wins 2% (one game). This reflects White's first-move advantage in Tak combined with the limited Bellman horizon: five levels of backward induction cover more of White's winning paths than Black's, because White's structural advantage produces forcing positions earlier. The single Black win (run11 G6) exhibited a clean $K_5 arrow K_4 arrow K_3 arrow K_2 arrow K_1$ descent, confirming that the controller functions correctly for both colors.

== Positive-Shell K₅ Witness

Twenty-five $K_5 backslash K_4$ positions were harvested from the 125-game match. A closure audit tests whether $Gamma_9^*$-preserving hidden-state mutations preserve the $K_5$ Bellman decision.

*Specimen:* run11 G7 (F₄=White), ply 40. Cell b3 contains a depth-12 stack $["WF", "BF", "BF", "BF", "BF", "WF", "BF", "WF", "WF", "WF", "BF", "WW"]$ (bottom to top). Pieces at positions 0, 1, 2 from the stack bottom (depths 11, 10, 9 from top) lie below the STRP² visibility horizon ($2 C = 8$ from top) and are genuinely invisible to $Gamma_9^*$. Two nontrivial swaps among these positions produce distinct board states with identical $Gamma_9^*$.

#figure(
  table(
    columns: 4,
    [], [*Original*], [*Mutation A*], [*Mutation B*],
    [Swap], [—], [[0]↔[1] (WF↔BF)], [[0]↔[2] (WF↔BF)],
    [Legality], [✓], [✓], [✓],
    [$Gamma_9^*$ equal], [—], [✓], [✓],
    [$K_4$], [False], [False], [False],
    [Rank], [5], [5], [5],
    [Action], [place WF\@a1], [place WF\@a1], [place WF\@a1],
    [Certificates], [32], [32], [32],
  ),
  kind: table,
  caption: [K₅ positive-shell closure audit on the run11 G7 specimen.],
)

*Empirical K₅ Feedback Invariance.* On the run11 G7 witness, every tested $Gamma_9^*$-preserving mutation produced identical $K_5$ truth, identical minimum Bellman rank, identical selected action, and identical response-certificate cardinality. This is substantially stronger than Boolean truth agreement: the invariant covers the full Bellman decision, not merely whether a forced win exists.

*Supply-depth obstruction.* Positive-shell testing is hard not because the methodology under-samples, but because the game geometry suppresses hidden-state redundancy exactly when deep Bellman structure appears. Across 25 live $K_5$ specimens, 24 were effectively injective under $Gamma_9^*$: all material lay within its observation horizon, leaving no hidden-state redundancy to perturb. Only 1 of 25 (run11 G7, depth-12 stack) admitted a below-horizon $Gamma_9^*$-preserving mutation. The mechanism is structural: a depth-five forced win requires surface control across multiple road corridors, which in $4 times 4$ Tak with 15 pieces per player consumes nearly the entire piece supply, leaving few pieces for the deep stacks needed for hidden-state perturbations.

= Discussion: Bellman Compilation as Semantic Quotient Construction

Bellman compilation does not eliminate Krylov iteration; it transfers Krylov iteration from the concrete state space $S$ to the semantic quotient $Sigma$. The locality-aware extraction audit explains why this transfer is plausible, and the $K_2$--$K_5$ closure audits (both shells) together with the 125-game match — twelve full $K_5 arrow K_4 arrow K_3 arrow K_2 arrow K_1$ descents, zero K-escapes — demonstrate that the transferred iteration is operational rather than merely formal. Before the match, this was essentially a theorem about _representation_. After the match, it became a theorem about _computation_: Bellman rank is an executable dynamic quantity, the controller literally follows successive semantic Bellman levels, and the runtime computation is an orbit of repeated applications of the same semantic predecessor operator.

== Two Diagrams

The development is organized by two commuting diagrams. The first is the motivating ideal — the endomorphism square:

$ #box(stroke: 0.5pt, inset: 0.8em)[$Gamma compose T = overline(T) compose Gamma$] $

This asserts that a single observation map $Gamma$ makes the game dynamics descend to the semantic quotient $Sigma$. This was the working hypothesis for most of the development. It holds for the base coordinates $Gamma_5$ (surface ownership, heights, reserves) but _fails_ for the full Bellman coordinate $Gamma_9^*$, as the componentwise transition congruence audit (§10.3) demonstrates.

The second diagram is the proved theorem — the graded pullback:

#figure(
  align(center)[
    #set text(size: 10pt)
    #let nd(body) = block(width: 8em, stroke: 0.7pt + luma(60), inset: (x: 0.6em, y: 0.5em), radius: 3pt, fill: luma(250))[#align(center, body)]
    #let arr(body) = text(size: 10pt, body)
    #grid(
      columns: (8em, 6em, 8em),
      rows: (auto, 2em, auto),
      gutter: 0pt,
      nd[$S$], align(center + horizon, arr[$arrow.r^("After"_a)$]), nd[$S$],
      align(center, arr[$arrow.b^(Gamma_10^("tr"))$]), [], align(center, arr[$arrow.b^(Gamma_9^*)$]),
      nd[$Sigma_10^("tr")$], align(center + horizon, arr[$arrow.r^(overline("After")_a)$]), nd[$Sigma_9^*$],
    )
  ],
  caption: [The graded pullback diagram (Theorem 16). The predecessor transport coordinate $Gamma_10^("tr")$ determines the successor Bellman coordinate $Gamma_9^*$. The observation maps on the two sides are _different_: $Gamma_10^("tr") supset Gamma_9^*$.],
) <fig:commuting>

The pullback diagram separates two mathematical roles:

+ *$Gamma_9^*$ — the Bellman coordinate.* Sufficient for evaluating the value function. Determines $K_n$ membership for $n lt.eq 5$ (empirical Bellman-lifting evidence through $K_5$, both shells).
+ *$Gamma_10^("tr")$ — the transport coordinate.* Sufficient for computing the next Bellman coordinate. Contains the predecessor information ($R_13$) needed to reconstruct successor $R_5$ and STRP profiles.

The graded structure $Gamma_5 subset Gamma_9^* subset Gamma_10^("tr")$ replaces the original single-quotient picture with a semantic hierarchy where different mathematical problems (surface dynamics, Bellman evaluation, transport) require different levels of semantic detail.

#figure(
  table(
    columns: (auto, auto, auto),
    [*Question*], [*Answer*], [*Section*],
    [What is $Gamma$?], [Observation algebra discovered by refinement], [§7.5],
    [Why does $T$ descend?], [Transport Pullback Theorem (Theorem 16)], [§10.4],
    [What is $overline(T)$?], [Graded map $Sigma_10^("tr") arrow Sigma_9^*$], [§10.4],
    [Does Bellman close on $Sigma$?], [Empirical $K_2$--$K_5$ closure], [§7.6, §8.4],
    [How is the controller extracted?], [$F(gamma) = arg min_a rho(overline("After")(gamma, a))$], [§8.5],
  ),
  kind: table,
  caption: [The paper's results organized by the pullback diagram.],
)

The components of this diagram have been established through a combination of formal proof and empirical validation:

+ *Observation map $Gamma$.* Discovered through ten successive counterexample-guided refinements ($Gamma_0 arrow dots.c arrow Gamma_9^*$). The counterexamples forced the representation; the predicted coordinate order was wrong.
+ *Transport Pullback (Theorem 16).* Proved by composition of Z3-verified algebraic lemmas (Lemmas 1--3') and constructive depth-bounded arguments (Lemmas 4--5). Additionally validated by 110,773-action audit with zero failures.
+ *Bellman closure.* Empirical Bellman-lifting evidence through $K_5$: $K_2$ closure (159 pairs), $K_3$ closure (142 pairs), $K_4$ closure (316 pairs, including 10 non-trivial agreements), and $K_5$ closure (19 pairs, both shells), all with zero separations. A positive-shell $K_5$ witness (§9.4) preserves the full extracted Bellman decision — rank, action, and certificate cardinality — not merely Boolean truth. The working hypothesis is that $Gamma_9^*$ is Bellman-sufficient; each additional Krylov level is an attempt to falsify it.
+ *Controller.* Canonical Bellman evaluator ($K_1$--$K_5$) verified in a 125-game match against Tiltak (10k MCTS). Zero K-escapes. Twelve full $K_5 arrow K_4 arrow K_3 arrow K_2 arrow K_1$ monotone descents observed (§9.3).

== Bellman Compilation Does Not Eliminate Krylov Iteration

The diagnostic match against Tiltak resolved a question that had been implicit throughout this development. Before the match, one might have read the compilation results as claiming that Bellman iteration is _replaced_ by a single compiled operator — that once $Gamma$ is discovered and $overline(T)$ is verified, the Krylov hierarchy collapses into one formula evaluation.

The 125-game match shows that this reading is incorrect. The compiled semantic controller entered the Bellman attractor typically after ply 35--40, with the preceding plies lying outside all five computed Krylov shells $K_1$ through $K_5$. The terminal winning sequences — twelve exhibiting full $K_5 arrow K_4 arrow K_3 arrow K_2 arrow K_1$ monotone descent — demonstrate textbook Bellman-rank descent, but only in the final plies. The opening and midgame remain outside the propagated winning region, precisely as one would expect from an iteration that has been carried through only five levels.

The corrected statement is:

#block(inset: (x: 2em, y: 0.8em), stroke: (left: 2pt + luma(100)))[
  _Bellman compilation does not remove backward induction; it transfers backward induction to the semantic quotient._

  The concrete Bellman hierarchy propagates winning regions through the full game state space $S$. The semantic compilation procedure constructs a quotient $Gamma: S arrow Sigma$ on which the induced predecessor operator $overline(B)$ can be iterated directly. The $K_4 arrow K_3 arrow K_2 arrow "win"$ trajectory observed in live play demonstrates that Bellman ranks remain operational after compilation; what changes is not the number of Bellman iterations, but the representation on which they act.
]

This distinction is important. The compilation does not reduce the _depth_ of backward induction required. It reduces the _representation_ on which each backward step operates. The concrete predecessor operator $B(X) = X union { s in S : exists a forall r. "After"(s, a, r) in X }$ enumerates over the full state space. The semantic predecessor operator

$ overline(B)(X) = X union { gamma in Sigma : exists a forall r. overline("After")^9 (gamma, a, r) in X } $

performs the same logical operation on the quotient $Sigma$, where the transition is the compiled $overline("After")^9$ and the set $X$ is a subset of $Sigma$ rather than $S$.

== The Krylov Hierarchy on the Semantic Quotient

The commuting diagram has a second layer that the match makes visible. The Krylov iteration on $S$

$ A_0 subset.eq S, quad A_(n+1) = B(A_n) $

induces a corresponding iteration on $Sigma$:

$ overline(A)_0 subset.eq Sigma, quad overline(A)_(n+1) = overline(B)(overline(A)_n). $

#figure(
  align(center)[
    #set text(size: 9.5pt)
    #grid(
      columns: (12em, 4em, 12em),
      rows: (auto, 1.5em, auto, 1.5em, auto, 1.5em, auto),
      gutter: 0pt,
      align(center)[$A_0 = "Win"_S$], [], align(center)[$overline(A)_0 = "Win"_Sigma$],
      align(center)[$arrow.b$], align(center + horizon)[$ arrow.r.long^Gamma $], align(center)[$arrow.b$],
      align(center)[$A_1 = B(A_0)$], [], align(center)[$overline(A)_1 = overline(B)(overline(A)_0)$],
      align(center)[$arrow.b$], align(center + horizon)[$ arrow.r.long^Gamma $], align(center)[$arrow.b$],
      align(center)[$A_2 = B(A_1)$], [], align(center)[$overline(A)_2 = overline(B)(overline(A)_1)$],
      align(center)[$arrow.b$], [], align(center)[$arrow.b$],
      align(center)[$dots.v$], [], align(center)[$dots.v$],
    )
  ],
  caption: [Krylov iteration on $S$ (left) and the induced semantic Krylov iteration on $Sigma$ (right). Each level on the left is projected to the corresponding level on the right by the observation map $Gamma$. Empirical $K_2$--$K_5$ closure (both shells) shows that $Gamma$ commutes with $B$ through at least five iterations.],
) <fig:krylov-quotient>

This is Krylov iteration over the semantic quotient. The commuting square guarantees that Bellman predecessor iteration descends to the semantic quotient. Compilation therefore preserves the Bellman iteration while changing the state space on which it acts.

The empirical $K_2$ through $K_5$ closure results — with no new semantic coordinates required across four successive Bellman lifts — are evidence that $overline(B)$ is well-defined on $Sigma$:

#figure(
  table(
    columns: 5,
    [*Level*], [*$Gamma$ required*], [*Positive shell*], [*Negative shell*], [*Separations*],
    [$K_2$], [$Gamma_9^*$], [✓], [✓], [0],
    [$K_3$], [$Gamma_9^*$], [✓], [✓], [0],
    [$K_4$], [$Gamma_9^*$], [✓], [✓], [0],
    [$K_5$], [$Gamma_9^*$], [✓], [✓], [0],
  ),
  kind: table,
  caption: [Bellman-lifting evidence through $K_5$: no additional semantic coordinate required across four successive Bellman lifts. Both positive shell ($K_n = "True"$) and negative shell ($K_n = "False"$) are represented at every level. Total pairs: $K_2$: 159, $K_3$: 142, $K_4$: 316, $K_5$: 19.],
)

The controller architecture reflects this structure. It is not $Gamma arrow F arrow "move"$ but

$ s arrow.r Gamma arrow.r rho arrow.r F arrow.r "move" $

where $rho: Sigma arrow {0, 1, 2, 3, 4, dots, bot}$ is the semantic Bellman rank — the depth of the shallowest Krylov shell containing $Gamma(s)$. The rank function $rho$ is itself the fixed point of repeated applications of $overline(B)$.

== Per-Step Compression Is Inherited Across Levels

The formula-size reductions measured at $K_2$ (§9) — $20$--$87 times$ (Road-Topology), $23 times$ (Transition-Rewrite), $3.4 times$ (Certificate-Rewrite) — characterize the compiled transition operator $overline(T)$, not the $K_2$ level specifically. Because $overline(B)$ applies the same $overline(T)$ at every iteration, the per-step compression is inherited by all subsequent Krylov levels. Computing $overline(A)_5$ from $overline(A)_4$ uses the same Road-Topology rewrite, the same semantic transition, and the same certificate structure as computing $overline(A)_3$ from $overline(A)_2$.

This is the concrete payoff of the transfer. Without compilation, each additional Krylov level nests another $exists forall$ alternation over the full state space, with formula size growing multiplicatively. With compilation, each level applies the same compressed operator to a growing attractor set. What changes across levels is the representation of $overline(A)_n subset.eq Sigma$ — the accumulated winning region — not the cost of each predecessor step. The remaining engineering question is whether this set remains efficiently representable as $n$ grows toward saturation.

== Localization of Transition Congruence Failure

The locality-aware extraction audit (§8.2) verifies that a reconstruction procedure _agrees_ with canonical extraction. A stronger property — transition congruence — requires that $Gamma_9^*$-equal states produce $Gamma_9^*$-equal successors under every legal action:

$ Gamma_9^* (s_1) = Gamma_9^* (s_2) arrow.r.double Gamma_9^* ("After"(s_1, a)) = Gamma_9^* ("After"(s_2, a)). $

A direct componentwise audit of 363 $Gamma_9^*$-equal pairs across 19,780 legal actions reveals that this property does _not_ hold for the full $Gamma_9^*$ — but that the failure is completely localized.

#figure(
  table(
    columns: 4,
    [*Component*], [*Failures*], [*Rate*], [*Congruent?*],
    [$V, W_"opp", E$ (surface ownership)], [0], [0.00%], [Yes],
    [$W_p$ (player walls)], [0], [0.00%], [Yes],
    [$"res"_W, "res"_B$ (reserves)], [0], [0.00%], [Yes],
    [$H_"full"$ (stack heights)], [0], [0.00%], [Yes],
    [$R_4$ (carry window)], [1,457], [7.37%], [*No*],
    [$"STRP"^2_W$ (same-player)], [897], [4.53%], [*No*],
    [$"STRP"^2_(B W)$ (alternating)], [1,982], [10.02%], [*No*],
  ),
  kind: table,
  caption: [Componentwise transition congruence audit. Every surface coordinate is empirically congruent across 19,780 audited actions. The congruence failure is confined to exactly two coordinate families: the carry window $R_4$ and the STRP profiles.],
)

The six surface coordinates — $V$, $W_"opp"$, $E$, $W_p$, reserves, and stack heights — are invariant under all 19,780 audited actions on $Gamma_9^*$-equal states. Zero failures. The base quotient $Gamma_5 = (V, W_"opp", E, W_p, "res"_W, "res"_B, H_"full")$ is empirically transition-congruent.

The congruence breaks at exactly two points, with distinct mechanisms:

+ *$R_4$ failure (carry window).* When a spread shortens a stack, previously hidden pieces enter the top-five carry window. This is direct surface exposure: a piece that was below the observable window becomes physically visible. All 1,457 $R_4$ failures follow this pattern.

+ *STRP failure (transport reachability).* In addition to the $R_4$-cascaded failures, approximately 1,422 actions produce STRP divergence _without_ any $R_4$ change. These intrinsic failures arise because STRP computes a future reachability relation — "could this piece participate in some legal two-spread transport?" — which probes deeper than the carry window. The two-spread observation horizon extends to the full stack depth reachable by carrying 4 pieces twice in sequence, reaching buried material that remains invisible to $R_4$.

The failure distribution by remaining source depth after the spread (14 at depth 4, 47 at 5, 111 at 6, 437 at 7, 1109 at 8, 688 at 9, 350 at 10, 127 at 11) forms a single peak near depth 8 — the regime where hidden depth and transport reachability maximally overlap. This is a semantic phase effect, not a threshold crossing.

_Epistemic status._ This componentwise decomposition is established empirically over the audited corpus. Promoting the $Gamma_5$ congruence to a universal theorem would require extending the symbolic transport proofs from §7.2 to include stack-height invariance, which appears feasible given the existing symbolic infrastructure.

The localization result changes the refinement program. The remaining obstacle is not an undifferentiated "$Gamma_(10)$ is needed." It is two sharply characterized problems: (i) making the carry window transport-stable, and (ii) making STRP transport-stable. Index arithmetic identifies the exact resolution: the carry limit $C = 4$ determines that the $R_4$ failures are resolved by extending the carry window to $R_9$ (top-$2C + 1$ pieces), and the STRP failures — which probe two-spread depth — are resolved by extending to $R_13$ (top-$3C + 1$ pieces).

== Resolution: The Transport Pullback Theorem

The localization analysis identifies a graded structure: $Gamma_9^*$ is the correct Bellman coordinate (sufficient for value function evaluation through $K_5$), but it is not an endomorphic transition congruence. The correct transport coordinate is larger: $Gamma_10^("tr") = (Gamma_5, H_"full", R_13)$, where $R_13$ denotes the top-$(3 C + 1)$ pieces at each cell. The following theorem connects these two objects.

*Theorem 16 — Transport Pullback.* For every legal Tak $4 times 4$ action $a$, the successor Bellman coordinate $Gamma_9^*$ is determined by the predecessor transport coordinate $Gamma_10^("tr") = (Gamma_5, H_"full", R_13)$ and the action:

$ Gamma_10^("tr")(s_1) = Gamma_10^("tr")(s_2) arrow.r.double Gamma_9^*("After"(s_1, a)) = Gamma_9^*("After"(s_2, a)). $

_Proof._ By composition of five lemmas.

+ *Lemma 1 (Surface transport).* $Gamma_5(s_1) = Gamma_5(s_2) arrow.r.double Gamma_5("After"(s_1, a)) = Gamma_5("After"(s_2, a))$. Proved by Z3 as universal algebraic transport identities (§7.2).

+ *Lemma 2 (Height transport).* $H_"full"(s_1) = H_"full"(s_2) arrow.r.double H_"full"("After"(s_1, a)) = H_"full"("After"(s_2, a))$. Successor height $h' = h plus.minus k$ is determined by predecessor height and the action's carry/deposit parameters.

+ *Lemma 3 (Carry-window pullback).* $R_13(s_1) = R_13(s_2) arrow.r.double R_5("After"(s_1, a)) = R_5("After"(s_2, a))$. Proved by Z3 via index arithmetic (UNSAT in 0.15s). The successor top-$(C + 1)$ depends only on the predecessor top-$(3 C + 1)$: at the spread source, removing $k lt.eq C$ pieces exposes position $h - k - 5$, which satisfies $h - k - 5 gt.eq h - 9 gt.eq h - 13$; at destinations, deposited pieces come from the source's top-$k subset.eq R_13$.

+ *Lemma 3' (Generalized pullback).* $R_13 arrow.r R_9$: same argument with width $2 C + 1 = 9$. Z3-verified (UNSAT in 0.06s).

+ *Lemma 4 (STRP pullback).* The STRP computation at cell $c$ enumerates all legal two-spread sequences from $c$. Each spread picks up at most $C = 4$ pieces; the deepest source piece accessed after two spreads is at depth $k_1 + k_2 lt.eq 2 C = 8$ from the top — within $R_9$. Other cells contribute only their top piece (wall-blocking, ownership) — within $Gamma_5$. This is a definitional consequence of the STRP algorithm's bounded-depth access pattern. Composing with Lemma 3' ($R_13 arrow.r R_9$) and Lemma 1 ($Gamma_5$ transport): $Gamma_10^("tr") arrow.r "STRP"^2_W ("successor")$.

+ *Lemma 5 (STRP_BW pullback).* Same depth bound: the Black peel and subsequent White spread together access at most $k_b + k_w + 1 lt.eq 9$ source pieces. The proof is identical to Lemma 4.

Since $Gamma_9^* = (Gamma_5, R_5, "STRP"^2_W, "STRP"^2_(B W))$ and each component is determined by $Gamma_10^("tr")$ and the action, the theorem follows by composition. $square$

#figure(
  align(center)[
    #set text(size: 10pt)
    #let nd(body) = block(width: 8em, stroke: 0.7pt + luma(60), inset: (x: 0.6em, y: 0.5em), radius: 3pt, fill: luma(250))[#align(center, body)]
    #let arr(body) = text(size: 10pt, body)
    #grid(
      columns: (8em, 6em, 8em),
      rows: (auto, 2em, auto),
      gutter: 0pt,
      nd[$S$], align(center + horizon, arr[$arrow.r^("After"_a)$]), nd[$S$],
      align(center, arr[$arrow.b^(Gamma_10^("tr"))$]), [], align(center, arr[$arrow.b^(Gamma_9^*)$]),
      nd[$Sigma_10^("tr")$], align(center + horizon, arr[$arrow.r^(overline("After")_a)$]), nd[$Sigma_9^*$],
    )
  ],
  caption: [The graded pullback diagram. The predecessor transport coordinate $Gamma_10^("tr")$ together with the action determines the successor Bellman coordinate $Gamma_9^*$. The old endomorphism square ($Gamma_9^* compose T = overline(T) compose Gamma_9^*$) failed; this graded pullback is the theorem that replaces it.],
) <fig:pullback>

The distinction between the two coordinates is mathematically natural:

+ *$Gamma_9^*$ — the Bellman coordinate.* Sufficient for evaluating the value function through $K_5$ (empirical evidence, both shells). Records surface ownership, carry window, and semantic rewrite profiles.

+ *$Gamma_10^("tr")$ — the transport coordinate.* Sufficient for computing the successor Bellman coordinate after one game action. Contains enough predecessor information ($R_13$) to reconstruct the successor $R_5$ and STRP profiles.

+ *Theorem 16 connects them.* The successor $Gamma_9^*$ is a function of the predecessor $Gamma_10^("tr")$ and the action — a pullback from a larger predecessor space to a smaller successor space.

_Independent validation._ Theorem 16 is additionally validated by a 110,773-action audit across 1,733 $Gamma_10^("tr")$-equal pairs with zero mismatches, and a non-injectivity witness confirming that $Gamma_10^("tr")$ remains a genuine quotient (distinct states sharing one $Gamma_10^("tr")$ value).

== The Coordinate System as Part of the Solution

The standard approach to Bellman computation fixes a state representation and then searches for the value function. The present work inverts this relationship: the Bellman operator itself determines the coordinate system on which it closes. The counterexample-guided refinement loop is not a preprocessing step — it is the construction of the quotient $Gamma$.

This inversion has a precedent. In LQR, the Riccati equation discovers the coordinate system $P$, and the controller $u = -K x$ is the compiled result — one matrix multiplication, no optimization at runtime. In Tak, the Krylov iteration discovers semantic coordinates $Gamma_9^*$, and the eventual compiled controller would be $a = F(Gamma_9^*(s))$ — one formula evaluation per move. What the match adds is that this formula still involves _iterating_ $overline(B)$ to build the rank function — compilation reduces the representation but not the depth of backward induction. The current implementation has not yet reached this compiled form; it performs canonical Bellman enumeration on concrete states to evaluate rank.

The coordinate system is not chosen before solving the problem; it is discovered as part of the solution.

== Rewrite-Centric Coordinates

The deeper insight from the STRP discovery is that the semantic state $Sigma$ is not the final abstraction. The abstraction is the space of _realizable semantic transitions_. The primitive objects in $"STRP"^2_W$ and $"STRP"^2_(B W)$ are ownership deltas — families of achievable semantic state changes — not piece identities or positions. Bellman does not merely induce semantic coordinates; it induces _semantic rewrite coordinates_: coordinates whose values describe what the dynamics can do, not what the state looks like.

This shifts the compilation target from a quotient of state space to a quotient of the _transition_ space, projected onto semantic effects. Whether this phenomenon is specific to games with hidden state (buried stacks) or reflects a more general principle of Bellman compilation is an open question.

== Implementation Boundary

Three distinct layers underlie the results in this paper; they must not be conflated.

*Layer A — Game mechanics (proved).* Theorem 16 establishes that the successor Bellman coordinate $Gamma_9^*$ is determined by the predecessor transport coordinate $Gamma_10^("tr")$ and the action. The proof composes Z3-verified algebraic lemmas (Lemmas 1--3': surface, height, and carry-window transport) with constructive depth-bounded arguments (Lemmas 4--5: STRP profiles access at most $2 C = 8$ layers from the source top, within the predecessor $R_13$). A companion *legality congruence theorem* establishes that $Gamma_9^*$-equal states have identical legal action sets; the proof is constructive (legality depends only on surface masks and stack heights, all within $Gamma_5 subset Gamma_9^*$) and Z3-verified. Together, Theorem 16 and legality congruence provide the complete game-mechanical foundation: stack-index arithmetic, carry limits, and spread semantics — no Bellman recursion, no minimax, no quantifiers over plays.

*Layer B — Bellman evidence.* The $K_2$ closure (159 pairs), $K_3$ closure (142 pairs), $K_4$ closure (316 pairs, including 10 non-trivial agreements), and $K_5$ closure (19 pairs, both negative and positive shells) are empirical evidence that $Gamma_9^*$ is invariant under repeated Bellman predecessor application. The positive-shell $K_5$ witness (§9.4) preserves the full extracted Bellman decision — rank, selected action, and response-certificate cardinality — not merely Boolean truth. These are Layer B results: they require the Layer A transport mechanics plus the $exists forall$ quantifier structure of Bellman predicates. The working hypothesis is that $Gamma_9^*$ is Bellman-sufficient; each additional Krylov level is a falsification attempt.

*Layer C — Current implementation.* The operational controller computes:

$ S arrow.r^("canonical Bellman") "rank" arrow.r^F "action" $

using the concrete state space. It has _not_ yet crossed to:

$ Sigma arrow.r^(overline(B)) "rank" arrow.r^F "action" $

where the Bellman operator acts on the semantic quotient alone.

#block(inset: (x: 2em, y: 0.8em), stroke: (left: 2pt + luma(100)))[
  *Current implementation boundary.* Layer A is proved: Theorem 16 establishes the transport pullback formally. Layer B has strong empirical support ($K_2$--$K_5$ Bellman-lifting evidence, both shells, including positive-shell feedback invariance at $K_5$). The remaining gap is Layer C: implementing $overline(B) : cal(P)(Sigma) arrow cal(P)(Sigma)$ — a Bellman predecessor operator that accepts and returns only semantic states — so that Krylov iteration can proceed on $Sigma$ rather than $S$.
]

== Scope

The transport pullback (Theorem 16) is proved for Tak $4 times 4$: the successor Bellman coordinate $Gamma_9^*$ is formally determined by the predecessor transport coordinate $Gamma_10^("tr")$ and the action. Bellman-lifting evidence through $K_5$ is established empirically, with no additional semantic coordinate required across four successive Bellman lifts. Both shells are represented: 17 negative-shell pairs (all $K_5 = "False"$) and 2 positive-shell pairs from a live-play $K_5 backslash K_4$ specimen, with zero separations. The positive-shell witness preserves the full extracted Bellman decision — rank, action, and certificate cardinality — not merely Boolean truth. Positive-shell testing is intrinsically rare on $4 times 4$ Tak: the game geometry suppresses hidden-state redundancy when deep Bellman structure appears, because $K_5$ tactical structure nearly saturates the 15-piece supply. This is a structural property of the game, not a methodological limitation. Together these provide evidence that $overline(B)$ is well-defined on $Sigma$.

The natural next step is twofold. First, _continued Bellman-lifting evidence_: $K_6, K_7, dots$ using the unified `canonical_kn` evaluator, each a systematic attempt to falsify the Bellman-sufficiency hypothesis. Each level that agrees strengthens the evidence; a separator would precisely identify the boundary where $Gamma_9^*$ fails. Second, _the Bellman lifting theorem_: Layer A provides two foundations — Theorem 16 (transport pullback) and legality congruence. The remaining proof reduces to showing that the $exists forall$ quantifier structure preserves well-definedness because the body depends only on semantic states via Theorem 16, and the quantifier domains are determined by legality congruence. Proving this would establish recursive closure for all depths simultaneously.

The methodology generalizes to any finite game where: (a) the terminal predicates have compositional locality, (b) the $forall$-quantifier expansion produces finitely many structural types, (c) the basis saturates at bounded depth, and (d) the semantic quotients are closed under the Bellman operator. The graded semantic hierarchy — where different mathematical problems require different levels of semantic detail — may be a general phenomenon rather than a Tak-specific artifact. Characterizing this class of games, and bounding the complexity of the compiled operator as a function of game parameters, is the remaining theoretical problem.

= Conclusion

This work develops a compilation theory for Bellman operators in finite two-player games and validates it on Tak $4 times 4$. The central finding is that Bellman iteration determines far more mathematical structure than a value function: it determines the semantic representation on which it operates, the dynamics on that representation, and the structure of an executable feedback controller — and the representation it discovers describes not hidden state variables but the _semantic rewrites_ that hidden state can induce.

The concrete contributions are:

+ *Four semantic feedback laws* compile the $K_2$ evaluator (20--87$times$), transition (23$times$), quantifier (3.4$times$), and buried-stack influence (STRP rewrite families) independently. The five-coordinate transport theorems ($V$, $W_"opp"$, $E$, $"res"_p$, $"res"_"opp"$) are proved as universal algebraic identities via Z3.

+ *Counterexample-guided refinement* discovers the observation algebra through ten successive representations ($Gamma_0 arrow dots.c arrow Gamma_9^*$), each forced by an explicit Bellman-separating pair. The process converges to rewrite-centric coordinates.

+ *Transport Pullback Theorem (Theorem 16).* The successor Bellman coordinate $Gamma_9^*$ is determined by the predecessor transport coordinate $Gamma_10^("tr") = (Gamma_5, H_"full", R_13)$ and the action. The proof composes Z3-verified algebraic lemmas with constructive depth-bounded arguments. The 110,773-action audit is independent validation. The old endomorphism square ($Gamma_9^* compose T = overline(T) compose Gamma_9^*$) failed; the graded pullback is the theorem that replaces it.

+ *Graded semantic hierarchy.* The refinement reveals not one universal quotient but a hierarchy $Gamma_5 subset Gamma_9^* subset Gamma_10^("tr")$, where each level serves a different mathematical role: surface dynamics, Bellman evaluation, and transport respectively.

+ *The Bellman coordinate* $Gamma_9^*$ — incorporating both same-player and opponent-response transport channels — achieves empirical Bellman-lifting evidence through $K_5$, with both negative and positive shells represented. No additional semantic coordinate has been required across four successive Bellman lifts. A positive-shell $K_5$ witness preserves the full extracted Bellman decision: rank, action, and certificate cardinality.

+ *A canonical Bellman controller* ($K_1$--$K_5$) plays a 125-game match against Tiltak MCTS (10k nodes), demonstrating monotone rank descent ($K_5 arrow dots.c arrow K_1 arrow "win"$) with zero K-escapes and twelve full five-level descents.

+ *Bellman compilation changes the domain of Krylov iteration, not its depth.* The concrete predecessor operator $B$ acts on the full state space $S$; the induced predecessor operator $overline(B)$ would perform the same backward induction on the semantic quotient $Sigma$. The match confirms that Bellman ranks are operational.

The results are organized by the graded pullback diagram (Theorem 16) and the Krylov descent diagram. The first establishes that single-step dynamics descend from the transport coordinate to the Bellman coordinate. The second establishes that backward induction descends as well. Together they define the complete semantic Bellman compilation. The transport pullback is proved (Layer A); the Krylov descent has strong empirical support (Layer B, $K_2$--$K_5$ Bellman-lifting evidence, both shells); and the computational realization on $Sigma$ (Layer C) remains to be implemented.

#figure(
  table(
    columns: 3,
    [*Feedback Law*], [*Discovers*], [*Eliminates*],
    [Road-Topology], [Observation algebra basis $Gamma$], [Semantic interpretation],
    [Transition-Rewrite], [Quotient transition $overline("After")$], [Successor construction],
    [Certificate-Rewrite], [Response quotient $W(u), D(r)$], [Response enumeration],
    [Sequential Transport-Rewrite], [STRP: ownership rewrite families], [Raw buried-piece identities],
    [Transport Pullback (Thm 16)], [Graded map $Gamma_10^("tr") arrow.r Gamma_9^*$], [Concrete successor computation],
    [Legality Congruence], [$Gamma_9^*$-equal states have equal legal actions], [Quantifier-domain ambiguity],
    [Refinement], [Observation algebra $Gamma_0 arrow dots.c arrow Gamma_9^*$], [Representation design],
    [Controller], [Canonical Bellman rank $rho$ through depth $n$], [Per-level evaluator implementations],
    [Bellman Lifting ($K_2$--$K_5$)], [Empirical feedback invariance (both shells)], [Need for additional coordinates],
    [Semantic Krylov (open)], [Compiled predecessor $overline(B)$ on $Sigma$], [Concrete-state enumeration],
  ),
  kind: table,
  caption: [Semantic feedback laws and their outputs. Theorem 16 (Transport Pullback) establishes the formal transport mechanism. The final row marks the remaining open problem.],
)

The project began as a search for a single semantic quotient on which the Bellman operator closes. It instead revealed a graded hierarchy of semantic representations, each sufficient for a different mathematical task: stable ownership ($Gamma_5$), Bellman evaluation ($Gamma_9^*$), and semantic transport ($Gamma_10^("tr")$). Theorem 16 is not a failure of the single-quotient picture — it is the theorem that replaces it.

Layer A — the game-mechanical foundation — is complete: Theorem 16 establishes transport pullback and legality congruence ensures the quantifier domains are well-defined on the quotient. Layer B — Bellman-lifting evidence — extends through $K_5$ with both shells. The 125-game match shows that five Bellman lifts are insufficient to cover standard play: the controller entered the attractor typically after ply 35--40, with the preceding plies outside all five computed shells. Deeper semantic Krylov iteration is therefore operationally necessary; the required saturation depth remains unknown, with $K_22$ (the saturation depth of the AST-based iteration on $S$) providing the current computational upper-bound candidate. The remaining obstacle is Layer C: replacing concrete Bellman enumeration by Bellman iteration directly on the semantic quotient. The semantic predecessor operator $overline(B)$ is now the primary mathematical object: each application would extend the attractor by one Bellman level, using the compiled transport from Theorem 16, without constructing a new evaluator at each depth.

The project did not eliminate Bellman iteration. It eliminated uncertainty about what Bellman iteration should operate on. At the beginning, both the operator and its state representation were unknown. Now the Bellman operator is known, the Krylov recursion is known, and the transport interface is known. The only remaining question is how far the same recursion must be iterated before saturation. Each additional $K_n$ that agrees with the Bellman-sufficiency hypothesis is not a change in the theory — it is an increase in confidence that the theory describes the right abstraction for Tak.

= References

[1] E. Atik, 'Strategy as Theorem: Deriving Optimal Feedback Laws from Bellman-Invariant Bases via Operator Iteration,' Kleis Research, 2025.

[2] R.E. Bellman, 'On the Application of Dynamic Programming to the Determination of Optimal Play in Chess and Checkers,' PNAS 53(2):244-247, 1965.

[3] J. Schaeffer et al., 'Checkers Is Solved,' Science 317:1518-1522, 2007.

[4] K. Thompson, 'Retrograde Analysis of Certain Endgames,' ICCA Journal 9(3):131-139, 1986.

[5] L.S. Shapley, 'Stochastic Games,' PNAS 39:1095-1100, 1953.

[6] A. Tarski, 'A Lattice-Theoretical Fixpoint Theorem and its Applications,' Pacific J. Math. 5:285-309, 1955.

[7] J. Bernet, D. Janin, I. Walukiewicz, 'Solving Infinite-State Games via Acceleration,' Proc. ACM Program. Lang. (POPL), 2023.

[8] R. Meyer et al., 'Localized Attractor Computations for Infinite-State Games,' CAV 2024.

[9] B. Gärtner, A. Svozil, 'A Lattice-Theoretical View of Strategy Iteration,' arXiv:2207.09872, 2022.

[10] K.R. Apt, E. Grädel, 'A tutorial for computer scientists on finite extensive games with perfect information,' arXiv:2204.08740, 2022.

[11] C.H. Papadimitriou, J.N. Tsitsiklis, 'The Complexity of Markov Decision Processes,' Math. Oper. Res. 12(3):441-450, 1987.

[12] I. Post, Y. Ye, 'The simplex method is strongly polynomial for deterministic Markov decision processes,' arXiv:1208.5083, 2012.

[13] T.A. Marsland, 'Evaluation-Function Factors,' ICCA Journal, 1985.

[14] M. Buro, 'Tuning evaluation functions by maximizing concordance,' Theor. Comput. Sci. 349(2):202-229, 2005.

[15] D. Michulke, 'Automatic Generation of Evaluation Features for Computer Game Players,' PhD Thesis, TU Dresden, 2012.

[16] J. Tromp et al., 'Compressed Game Solving,' arXiv:2411.07273, 2024.

[17] T.D. Hansen, P.B. Miltersen, U. Zwick, 'Strategy Iteration Is Strongly Polynomial for 2-Player Turn-Based Stochastic Games with a Constant Discount Factor,' J. ACM 60(1), 2011.

[18] K. Etessami et al., 'Tarski's Theorem, Supermodular Games, and the Complexity of Equilibria,' arXiv:1909.03210, 2020.

[19] E. Zermelo, 'Über eine Anwendung der Mengenlehre auf die Theorie des Schachspiels,' Proc. Fifth ICM, 501-504, 1913.

[20] R.E. Bellman, Dynamic Programming, Princeton University Press, 1957.

[21] A. Sidford et al., 'Solving Discounted Stochastic Two-Player Games with Near-Optimal Time and Sample Complexity,' AISTATS, 2020.

[22] E. Marzion, 'Formally verified tablebase generator in Coq,' 2024.

[23] H.W. Kuhn, 'Extensive Games and the Problem of Information,' Contributions to the Theory of Games II, 193-216, 1953.

[24] R.E. Kalman, 'Contributions to the Theory of Optimal Control,' Bol. Soc. Mat. Mexicana, 5:102-119, 1960.

[25] R.E. Kalman, 'A New Approach to Linear Filtering and Prediction Problems,' ASME J. Basic Engineering, 82(1):35-45, 1960.

[26] W.H. Fleming, R.W. Rishel, Deterministic and Stochastic Optimal Control, Springer, 1975.

[27] D.P. Bertsekas, Dynamic Programming and Optimal Control, Vol. II, 4th ed., Athena Scientific, 2012.

[28] S. Banach, 'Sur les operations dans les ensembles abstraits et leur application aux equations integrales,' Fund. Math. 3:133-181, 1922.

[29] A.M. Lyapunov, 'The General Problem of the Stability of Motion,' (translated and edited by A.T. Fuller), Int. J. Control 55(3):531-773, 1992. (Original: Kharkov, 1892.)

[30] K.J. Astrom, R.M. Murray, Feedback Systems: An Introduction for Scientists and Engineers, Princeton University Press, 2008.







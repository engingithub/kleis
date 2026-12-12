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
  if it.numbering != none {
    text(size: 12pt, weight: "bold")[#counter(heading).display() #it.body]
  } else {
    text(size: 12pt, weight: "bold")[#it.body]
  }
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
  #text(size: 17pt, weight: "bold")[Clifford Algebra from Kernel Geometry]
  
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
      #text(size: 10pt)[Standard spin geometry assumes Clifford multiplication in defining Dirac-type operators; constructive-axiomatic approaches (Audretsch--L\u{00E4}mmerzahl) derive Clifford from operational restrictions including uniqueness of the null cone. We show that the Clifford relation for the principal symbol of a first-order fermionic operator is forced by causal kernel geometry, Spin covariance, and finite-dimensional representation theory, without assuming Clifford structure at any stage. In two Lorentzian dimensions, conformal naturality of the Green-kernel extraction map implies tracelessness of the symbol matrices, and the Cayley--Hamilton theorem then yields $A(xi)^2 = q(xi) I_2$ --- the Clifford relation for $"Cl"(1,1)$. In four dimensions, we prove that a four-dimensional complex $"Spin"^+(1,3)$-module admitting a nonzero equivariant vector-valued endomorphism is necessarily the Dirac representation $S_L plus.o S_R$. Schur multiplicity-one restricts the symbol to the two canonical Weyl intertwiners, a symmetric-square decomposition derives the quadratic identity $sigma overline(sigma) = q I_2$ from representation theory rather than Clifford algebra, and the characteristic determinant normalizes the product to give $A(xi)^2 = epsilon q(xi) I_4$ with $epsilon = plus.minus 1$. An explicit counterexample ($B plus.o (-B)$ with $B$ the Pauli pencil) shows that tracelessness and the correct characteristic determinant are insufficient without Spin naturality; the counterexample is killed by the representation classification. The sign $epsilon$ relative to the scalar-sector quadratic form is left as an open compatibility question; over $CC$, both signs define isomorphic Clifford algebras. All algebraic steps are independently machine-verified (83 Z3-checked examples across seven companion files).]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* Clifford algebra, Dirac operator, principal symbol, spin representation, causal kernel, Green-hyperbolic, projection coherence, Audretsch---L\u{00E4}mmerzahl, Lorentzian geometry, Weyl spinors]

#v(1em)


= Introduction

The Dirac equation requires a set of matrices $A^mu$ satisfying the Clifford relation $\{A^mu, A^nu\} = 2 g^(mu nu) I$. In standard spin geometry (Lawson--Michelsohn 1989, B\u{00E4}r 2015), this relation is the _definition_ of a Dirac-type operator: the Clifford bundle structure is assumed, and the operator is constructed from it via Clifford multiplication composed with a spin connection. The question of _why_ the principal symbol should satisfy such a relation is not addressed --- it is part of the input.

A different approach was taken by Audretsch and L\u{00E4}mmerzahl (1988, 1993), who formulated a generalized Dirac equation $tilde(gamma)^mu partial_mu phi + M phi = 0$ with matrices $tilde(gamma)^mu$ _not_ assumed to satisfy Clifford algebra. From four operational principles --- deterministic evolution, superposition, finite propagation speed, and probability conservation --- they derived a first-order hyperbolic system. They then showed that three additional conditions are needed to recover the standard Dirac equation: (v) uniqueness of the null cone, (vi) two helicity states, and (vii) uniqueness of the mass shell. The deviation from Clifford algebra produces birefringence: the characteristic surfaces split into multiple light cones. Demanding a single null cone forces Clifford.

The present paper starts further upstream. Rather than assuming either a Clifford module or a generalized first-order equation, we begin with the causal kernel --- the distributional two-point function $K(x,y)$ from which local physics is extracted. The extraction map $cal(E)_("spin")$ takes a spinor-valued causal kernel and produces a first-order differential operator $D = A^mu nabla_mu + dots.c$ whose principal symbol $sigma_1(D)(xi) = A^mu xi_mu equiv A(xi)$ is determined by the kernel's singularity structure. The question is:

#quote[_What algebra is the extracted symbol $A(xi)$ forced to possess?_]

We prove two theorems:

*Theorem 1 (2D Clifford Forcing).* In two Lorentzian dimensions, the admissible spinorial kernel structure forces $"Cl"(1,1)$. The proof requires no Clifford input: conformal naturality of the extraction map implies $"tr" A^mu = 0$ (via the triviality of the conformal-isotropy fixed-point space on covectors), and the Cayley--Hamilton theorem for traceless $2 times 2$ matrices then gives $A(xi)^2 = q(xi) I_2$.

*Theorem 2 (4D Clifford Forcing).* Let $E$ be a four-dimensional complex $"Spin"^+(1,3)$-module with a nonzero Spin-equivariant linear principal symbol $A : V_(CC) arrow.r "End"(E)$, and suppose $det A(xi) = q(xi)^2$. Then $E tilde.equiv S_L plus.o S_R$ and $A(xi)^2 = epsilon q(xi) I_4$ with $epsilon in \{plus.minus 1\}$.

The logical structure is:
$ "causal kernel" arrow.r sigma_1(cal(E)(K)) arrow.r "representation selection" arrow.r "multiplicity-one" arrow.r A(xi)^2 = epsilon q(xi) I_4, $
reversing the standard direction where Clifford multiplication is part of the input defining a Dirac-type operator.

The sign $epsilon$ relative to the scalar-sector quadratic form $q$ is left as an open question (Section 8). The $i$-convention that sometimes appears in the principal-symbol definition has been audited against the declared convention of the scalar companion paper [Atik2026a] and shown to be absent; the remaining $epsilon = plus.minus 1$ is a genuine normalization question, not a convention artifact. Over $CC$, both signs define isomorphic complex Clifford algebras.

= Setup and Conventions

We work on a globally hyperbolic Lorentzian manifold $(M, g)$ of dimension $n$ with signature $(+, -, dots.c, -)$. The metric $g$ determines a quadratic form on each cotangent space:
$ q(xi) = g^(mu nu) xi_mu xi_nu. $

*Principal-symbol convention.* Throughout this paper, the principal symbol of a differential operator of order $m$ is the homogeneous polynomial of degree $m$ in $xi$ obtained by replacing each $partial_mu$ with $xi_mu$. No factor of $i$ is included. This is the coefficient-polynomial convention, consistent with the scalar companion paper where $sigma_2(square_g)(xi) = g^(mu nu) xi_mu xi_nu = q(xi)$.

For a first-order operator $D = A^mu nabla_mu + "(lower order)"$,
$ sigma_1(D)(xi) = A^mu xi_mu equiv A(xi). $

*Spin structure.* We assume $(M, g)$ admits a spin structure, so that the orthonormal frame bundle lifts to a principal $"Spin"^+(1,3)$-bundle. The spinor bundle $S$ is the associated vector bundle for a complex representation of the spin group. In $n = 4$, the relevant representations are the two-dimensional Weyl representations $S_L tilde.equiv (1\/2, 0)$ and $S_R tilde.equiv (0, 1\/2)$, with the complexified Lorentz vector representation $V_(CC) tilde.equiv (1\/2, 1\/2)$.

*Notation.* We write $"Hom"_("Spin")$ for the space of Spin-equivariant linear maps and $"End"(E)$ for the endomorphism algebra of a module $E$. The anticommutator is $\{A, B\} = A B + B A$.

= The Two-Dimensional Theorem

In two Lorentzian dimensions, the Clifford relation is forced by an unexpectedly short argument. The proof decomposes into two stages: *F-0* (tracelessness from conformal naturality) and *F-1* (Clifford from Cayley--Hamilton).

=== F-1: Clifford from tracelessness and determinant

Let $A^0, A^1$ be $2 times 2$ complex matrices satisfying:
- *H1.* $"tr"(A^mu) = 0$ for $mu = 0, 1$ (tracelessness);
- *H2.* $det(A^0 xi_0 + A^1 xi_1) = -q(xi)$ for all $xi$ (Lorentzian determinant).

Define the linear pencil $A(xi) = A^0 xi_0 + A^1 xi_1$. From H1, $"tr" A(xi) = 0$. Apply the Cayley--Hamilton theorem for $2 times 2$ matrices: a traceless matrix $M$ satisfies $M^2 = -(det M) dot.c I_2$. By H2:
$ A(xi)^2 = q(xi) dot.c I_2. $

Expanding and comparing coefficients of $xi_0^2$, $xi_0 xi_1$, $xi_1^2$:
$ (A^0)^2 = I_2, quad \{A^0, A^1\} = 0, quad (A^1)^2 = -I_2. $

These are the Clifford relations for $"Cl"(1,1)$. $square$

The proof is three lines of algebra once tracelessness is established. Hypothesis H2 is a direct POT condition: the kernel's singularity structure determines the characteristic variety, which is the Lorentzian light cone. The entire burden falls on H1.

=== F-0: Tracelessness from conformal naturality

Write $A^mu = c^mu I + hat(A)^mu$ where $c^mu = 1/2 "tr"(A^mu)$ and $"tr"(hat(A)^mu) = 0$. The claim F-0 is: $c = 0$.

*Step 1: Naturality of extraction (F-0b_nat).* The Green-kernel extraction map $cal(E)_("spin")$ intertwines the lifted conformal-spin action:
$ cal(E)_("spin")(g dot.c K^(plus.minus)) = g dot.c cal(E)_("spin")(K^(plus.minus)). $
_Proof._ The Green-kernel defining relation is $D_x K^(plus.minus)(x,y) = delta(x,y) I$. Conjugating by a conformal-spin transformation $g$ with intertwiner $Phi$: $(g dot.c D)(g dot.c G^(plus.minus)) = Phi D Phi^(-1) Phi G^(plus.minus) Phi^(-1) = Phi(D G^(plus.minus)) Phi^(-1) = I$, and similarly for the left inverse. The transformed operator $g dot.c G^(plus.minus)$ also inherits retarded/advanced support (conformal transformations preserve the causal structure of globally hyperbolic spacetimes). By the uniqueness theorem for Green operators of Green-hyperbolic operators (B\u{00E4}r 2015, B\u{00E4}r--Ginoux--Pf\u{00E4}ffle 2007), $g dot.c G^(plus.minus)$ is the unique Green operator for $g dot.c D$, giving $cal(E)_("spin")(g dot.c K) = g dot.c D = g dot.c cal(E)_("spin")(K)$. $square$

*Step 2: Trace transforms as a conformal covector (F-0b_trace).* At the principal-symbol level, the naturality gives $sigma_1(g dot.c D)_x (xi) = Omega(g)^w rho(g)_x sigma_1(D)_(g^(-1)x)((d g^(-1))^T xi) rho(g)_x^(-1)$. Taking the trace and using $"tr"(rho A rho^(-1)) = "tr"(A)$ (cyclic property): $c_(g dot.c K, x)(xi) = Omega(g)^w c_(K, g^(-1)x)((d g^(-1))^T xi)$. The trace component $c$ transforms as a conformally weighted covector.

*Step 3: Isotropy kills the covector (F-0a).* At an isotropy-fixed admissible kernel germ ($g dot.c K = K$): $c = g dot.c c$ for every stabilizing $g$. For a nontrivial Lorentz boost $Lambda in "SO"_+(1,1)$, the conformal weight $Omega = 1$, so $c$ must be boost-invariant. But the fixed-point space $(V^*)^("CO"_+(1,1)) = \{0\}$: the system determinant for boost invariance is $("ch" - 1)^2 - "sh"^2 = 2(1 - "ch") eq.not 0$ for any nontrivial boost. Therefore $c = 0$.

*Epistemic status.* Steps 1--2 are analytic proofs with 13 Z3-checked instances of the encoded algebraic consequences (pot_f0b_nat_intertwining.kleis: 10 claims; pot_f0b_intertwining.kleis: 3 claims). Step 3 (fixed-point triviality) is an elementary linear-algebra fact with 8 Z3-checked instances (pot_f0_boost_classification.kleis). The cited ingredient --- uniqueness of the advanced/retarded Green operator for Green-hyperbolic operators on globally hyperbolic spacetimes --- is a standard theorem (B\u{00E4}r 2015; B\u{00E4}r--Ginoux--Pf\u{00E4}ffle 2007).

= Why Four Dimensions Are Harder

In four dimensions, the Cayley--Hamilton theorem gives a degree-four characteristic polynomial, not degree-two. The condition $A(xi)^2 = q(xi) I_4$ is degree-two, strictly stronger than what Cayley--Hamilton provides. Thus the 2D miracle --- where Clifford fell out of tracelessness plus the correct determinant --- has no direct four-dimensional analogue.

To see that the 2D hypotheses are genuinely insufficient in 4D, consider the following counterexample.

*Counterexample.* Let $B(xi) = xi_0 I_2 + xi_1 sigma_1 + xi_2 sigma_2 + xi_3 sigma_3$ be the Pauli pencil, which satisfies $det B(xi) = q(xi)$. Define the $4 times 4$ linear pencil
$ A(xi) = mat(B(xi), 0; 0, -B(xi)). $

Then:
- $"tr" A(xi) = "tr" B - "tr" B = 0$ (traceless);
- $det A(xi) = det B dot.c det(-B) = q(xi)^2$ (correct characteristic determinant);
- $A(xi)^2 = "diag"(B^2, B^2) eq.not q(xi) I_4$ (fails Clifford).

Concretely, at $xi = (1, 1, 0, 0)$: $q(xi) = 0$ but $B^2 = 2(I_2 + sigma_1) eq.not 0$.

The obstruction is a _reducible pencil_: the two $2 times 2$ sectors sit independently on the diagonal. Something must force the sectors to couple. As we show in the next section, that something is the Spin representation theory of the fiber.

= The Dirac Representation Is Uniquely Selected

Let $E$ be a four-dimensional complex $"Spin"^+(1,3)$-module. Consider the question: does there exist a nonzero Spin-equivariant linear map $A : V_(CC) arrow.r "End"(E)$?

Since $"End"(E) tilde.equiv E times.o E^*$ as Spin modules, the question reduces to whether the vector representation $V_(CC) tilde.equiv (1\/2, 1\/2)$ appears in $E times.o E^*$.

*Clebsch--Gordan parity rule.* The representation $(1\/2, 1\/2)$ appears in the tensor product $(a_1, b_1) times.o (a_2, b_2)$ if and only if $|a_1 - a_2| = 1\/2$ and $|b_1 - b_2| = 1\/2$. That is, the two factors must have _opposite half-integer parity_ in both the left and right $"SU"(2)$ labels.

*Irreducible case.* If $E$ is an irreducible four-dimensional module, the candidates are $(3\/2, 0)$, $(0, 3\/2)$, and $(1\/2, 1\/2)$. For any irreducible $(j, k)$:
$ "End"(j, k) = (j, k) times.o (j, k) $
has $|a_1 - a_2| = 0$ in both factors. Hence $(1\/2, 1\/2)$ never appears. No equivariant vector symbol exists on any irreducible four-dimensional module.

*Reducible case.* For $E = plus.o.big_i (a_i, b_i)$, a nonzero vector component in $"Hom"((a_i, b_i), (a_j, b_j))$ requires a pair of summands with opposite parity in both labels: one summand $("odd", "even")$ and another $("even", "odd")$.

The small irreducible representations and their parities:
#table(
  columns: 4,
  align: (left, center, center, center),
  [*Rep*], [*Left parity*], [*Right parity*], [*dim*],
  [$(0, 0)$], [even], [even], [1],
  [$(1\/2, 0)$], [odd], [even], [2],
  [$(0, 1\/2)$], [even], [odd], [2],
  [$(1, 0)$], [even], [even], [3],
  [$(0, 1)$], [even], [even], [3],
)

The only $("odd", "even") + ("even", "odd")$ pair with total dimension $lt.eq 4$:
$ (1\/2, 0) plus.o (0, 1\/2): quad dim space 2 + 2 = 4. quad checkmark $

This is the Dirac representation $S_L plus.o S_R$. All other four-dimensional decompositions either have matching parity in at least one factor (so no vector component in the Hom space) or exceed dimension four.

*Theorem (F-1W0).* The Dirac representation is uniquely selected: $E tilde.equiv (1\/2, 0) plus.o (0, 1\/2)$ is the only four-dimensional complex $"Spin"^+(1,3)$-module admitting a nonzero Spin-equivariant linear map $A : V_(CC) arrow.r "End"(E)$. $square$

*Corollary (F-1Wa).* The vector representation lives only in the cross-chiral Hom spaces:
$ "Hom"(S_R, S_L) tilde.equiv (1\/2, 1\/2) tilde.equiv V_(CC), quad "Hom"(S_L, S_R) tilde.equiv (1\/2, 1\/2) tilde.equiv V_(CC), $
while $"End"(S_L) tilde.equiv (0,0) plus.o (1,0)$ and $"End"(S_R) tilde.equiv (0,0) plus.o (0,1)$ contain no vector component. Therefore the symbol is off-diagonal:
$ A(xi) = mat(0, B(xi); C(xi), 0). $

This immediately explains why the counterexample $B plus.o (-B)$ is inadmissible: it places the symbol on the diagonal, in $"End"(S_L) plus.o "End"(S_R)$, where the vector representation does not live.

= Multiplicity-One and the Weyl Quadratic Identity

Given $E = S_L plus.o S_R$ and the off-diagonal symbol structure from Corollary F-1Wa, the maps $B(xi) in "Hom"(S_R, S_L)$ and $C(xi) in "Hom"(S_L, S_R)$ are Spin-equivariant and linear in $xi in V_(CC)$.

*F-1Wb (Multiplicity-one).* The intertwiner space
$ "Hom"_("Spin")(V_(CC), "Hom"(S_R, S_L)) tilde.equiv "Hom"_("Spin")(V_(CC), V_(CC)) $
is one-dimensional by Schur's lemma (since $V_(CC)$ is irreducible). The unique equivariant map is the canonical $sigma$ intertwiner; similarly for the opposite direction with $overline(sigma)$. Therefore:
$ B(xi) = a dot.c sigma(xi), quad C(xi) = b dot.c overline(sigma)(xi), quad a, b in CC. $

*F-1Wb\u{2032} (Weyl quadratic identity --- derived, not assumed).* Consider $F(xi) = sigma(xi) overline(sigma)(xi) in "End"(S_L)$. This is quadratic in $xi$, so its symmetric part defines a Spin-equivariant map $"Sym"^2(V_(CC)) arrow.r "End"(S_L)$. Decomposing both sides as Spin modules:
$ "Sym"^2(1\/2, 1\/2) = (0, 0) plus.o (1, 1), $
$ "End"(S_L) = (0, 0) plus.o (1, 0). $

The only common irreducible is $(0, 0)$ --- the scalar. Therefore $sigma(xi) overline(sigma)(xi)$ is proportional to the unique Spin-invariant quadratic form on $V_(CC)$:
$ sigma(xi) overline(sigma)(xi) = lambda dot.c q(xi) dot.c I_2, $
and similarly $overline(sigma)(xi) sigma(xi) = lambda' dot.c q(xi) dot.c I_2$. With the standard normalization of $sigma, overline(sigma)$: $lambda = lambda' = 1$.

This is the Weyl quadratic identity $sigma overline(sigma) = q I_2$, derived from representation theory --- not from the Clifford algebra relation. No Clifford hypothesis has been used at any stage.

*F-1Wc (Determinant normalization).* The squared symbol is
$ A(xi)^2 = mat(a b dot.c sigma overline(sigma), 0; 0, b a dot.c overline(sigma) sigma) = a b dot.c q(xi) dot.c I_4, $
so $det A(xi) = (a b)^2 q(xi)^2$. The kernel condition $det A = q^2$ forces $(a b)^2 = 1$, hence $a b = plus.minus 1$:
$ A(xi)^2 = epsilon dot.c q(xi) dot.c I_4, quad epsilon = plus.minus 1. $

By coefficient matching, this is equivalent to
$ \{A^mu, A^nu\} = 2 epsilon g^(mu nu) I_4, $
which is the Clifford relation for $"Cl"(1,3)$ (if $epsilon = +1$) or $"Cl"(3,1)$ (if $epsilon = -1$). Over $CC$, both are isomorphic. $square$

= Main Theorem

Combining the results of Sections 5--6:

*Theorem 2 (4D Clifford Forcing).* Let $E$ be a four-dimensional complex finite-dimensional $"Spin"^+(1,3)$-module and let $A : V_(CC) arrow.r "End"(E)$ be a nonzero Spin-equivariant linear principal symbol naturally extracted from the causal kernel. If $det A(xi) = q(xi)^2$, then $E tilde.equiv S_L plus.o S_R$ and
$ A(xi)^2 = epsilon q(xi) I_4, quad epsilon in \{plus.minus 1\}. $

The proof chain:
+ *F-1W0* (representation selection): $dim E = 4$ + nonzero equivariant symbol $arrow.double$ $E = S_L plus.o S_R$.
+ *F-1Wa* (off-diagonal symbol): $V_(CC)$ lives only in cross-chiral Hom spaces $arrow.double$ $A$ is off-diagonal.
+ *F-1Wb* (multiplicity-one): Schur's lemma on irreducible $V_(CC)$ $arrow.double$ $B = a sigma$, $C = b overline(sigma)$.
+ *F-1Wb\u{2032}* (Weyl quadratic identity): $"Sym"^2(V) inter "End"(S_L) = \{(0,0)\}$ $arrow.double$ $sigma overline(sigma) = q I_2$.
+ *F-1Wc* (normalization): $det A = q^2$ $arrow.double$ $(a b)^2 = 1$ $arrow.double$ $epsilon = plus.minus 1$.

The counterexample of Section 4 shows that the Spin-naturality hypothesis is not merely convenient but _necessary_: without it, the characteristic determinant and tracelessness conditions leave the degree-four minimal polynomial unreduced.

*The role of each ingredient.* The characteristic determinant $det A = q^2$ knows only the characteristic variety --- the light cone. The Spin-naturality condition knows how the field transforms. Either one by itself is insufficient. Together they collapse the admissible symbol to the Clifford class.

*Epistemic ledger.* The representation-theoretic arguments (F-1W0, F-1Wa, F-1Wb, F-1Wb$'$) are analytic proofs. The Green-kernel naturality step (F-0b_nat) uses the standard uniqueness theorem for Green operators of Green-hyperbolic operators (B\u{00E4}r 2015). The 83 Z3 claims across seven companion files are independent machine checks of the encoded algebraic consequences --- not substitutes for the analytic proofs.

= The Residual Sign

The sign $epsilon = plus.minus 1$ in $A(xi)^2 = epsilon q(xi) I_4$ is not resolved by the present argument.

*What has been ruled out.* The obvious explanation --- a factor of $i$ in the principal-symbol convention --- is unavailable. The scalar companion paper (Atik 2026a) defines $sigma_2(square_g)(xi) = g^(mu nu) xi_mu xi_nu = q(xi)$ using the coefficient-polynomial convention (no Fourier $i$). Consistency requires the first-order symbol to use the same convention: $sigma_1(D)(xi) = A^mu xi_mu$. Multiplying $A$ by $i$ would send $A^2 = q I$ to $A^2 = -q I$ while leaving $det A$ unchanged ($i^4 = 1$), but this operation changes the operator, not just the convention.

*What remains open.* The determinant cannot distinguish the signs: both $a b = +1$ and $a b = -1$ give $det A = q^2$. The characteristic variety $\{q = 0\}$ is the same for both. The open question is:

#quote[_F-1Wd: Does kernel-derived fermionic structure fix $epsilon = +1$ relative to the scalar quadratic form $q$?_]

Three possible resolutions exist: (a) the POT convention already fixes $epsilon$ via a connection between $D^2$ and the scalar operator $P$ at the operator level (not just the cone level); (b) a spinor adjoint or reality condition ($b tilde.op overline(a)$) forces $a b > 0$, hence $epsilon = +1$; (c) neither sign is physically distinguished at this level, and the theorem should state $epsilon = plus.minus 1$.

Over $CC$, the complex Clifford algebras $"Cl"(1,3; CC)$ and $"Cl"(3,1; CC)$ are isomorphic ($tilde.equiv "End"(CC^4)$), so the algebraic structure is determined regardless of $epsilon$. The sign becomes meaningful only relative to the already-fixed real quadratic form $q$ of the scalar sector.

= Comparison with Prior Work

*Audretsch--L\u{00E4}mmerzahl (1988, 1993).* The closest logical predecessor. They derive Clifford algebra from operational restrictions on a generalized first-order equation:

#table(
  columns: 2,
  align: (left, left),
  [*Audretsch--L\u{00E4}mmerzahl*], [*This paper*],
  [Assume unique null cone], [Kernel fixes the characteristic quadric; Spin representation theory forces the Clifford class],
  [Assume two helicity states], [Derive $E = S_L plus.o S_R$ from dim 4 + equivariant symbol],
  [Work at the equation level], [Work at the kernel level],
  [No representation theory], [CG parity and Schur and Sym$space^2$ decomposition],
)

The key distinction: Audretsch--L\u{00E4}mmerzahl assume uniqueness of the null cone as an operational input and derive Clifford as the algebraic consequence. In our construction, the kernel fixes the characteristic quadric, while Spin representation theory selects the Dirac fiber and forces the corresponding symbol into the Clifford class. Geometry and representation theory are doing different jobs.

*Standard spin geometry.* Lawson--Michelsohn (1989), B\u{00F6}\u{00F6}ss-Bavnbek--Wojciechowski (1993), B\u{00E4}r (2015). The Clifford relation is the _definition_ of a Dirac-type operator. Our construction reverses this: the Clifford relation is a _theorem_ following from the kernel geometry and Spin covariance.

*Hehl--Obukhov--Rubilar (2004).* Showed that vanishing birefringence in premetric electrodynamics implies a Riemannian metric, with the same implication for generalized Dirac equations. This belongs to the same logical family as Audretsch--L\u{00E4}mmerzahl --- demanding non-split characteristic surfaces --- applied to the electromagnetic rather than fermionic sector.

*D'Ariano--Perinotti (2013).* Derived the Dirac equation from quantum cellular automaton principles (unitarity, locality, homogeneity, discrete isotropy). Philosophically adjacent but technically remote: their axioms concern the discrete update rule of a QCA, while ours concern the singularity structure of a distributional two-point kernel.

*Novelty claim (conservative).* We have not found the theorems of Sections 3--7 stated in forcing form in the existing literature. The representation-theoretic ingredients (Clebsch--Gordan decomposition, Schur's lemma, symmetric-square analysis) are standard; the synthesis as a forcing chain from kernel geometry --- where the fiber, its decomposition, and the quadratic symbol identity are all _derived_ rather than assumed --- is what we believe to be new.

= Discussion

The two theorems of this paper have different characters. The 2D result (Theorem 1) uses conformal geometry and the Cayley--Hamilton theorem; its force comes from the naturality of the extraction map. The 4D result (Theorem 2) uses finite-dimensional representation theory of $"Spin"^+(1,3)$; its force comes from the rigidity of the Clebsch--Gordan decomposition in low dimension.

Together with the scalar self-adjointness theorem of the companion paper [Atik2026a], these results provide two sectors where kernel geometry forces the mathematical framework of the physical operator:
- *Scalar:* kernel $arrow.r$ $square_g - U$ $arrow.r$ self-adjoint $arrow.r$ action.
- *Fermion:* kernel $arrow.r$ Spin fiber $arrow.r$ Weyl intertwiners $arrow.r$ Clifford symbol (up to sign).

In both cases, the conventional explanatory direction is reversed: the operator and its algebraic properties are derived from the causal kernel, rather than assumed as definitions.

Several directions remain open:
+ *The sign question (F-1Wd):* fixing $epsilon = plus.minus 1$ relative to the scalar quadratic form.
+ *The gauge sector:* whether an analogous forcing argument constrains the Yang--Mills structure.
+ *Nonlinear theories:* whether the Helmholtz conditions (the nonlinear generalization of self-adjointness) are forced by kernel admissibility for interacting theories.

The broader claim of the projected-ontology program is that the mathematical structures of fundamental physics --- Lorentzian geometry, variational principles, Clifford algebra --- are not independent postulates but consequences of a single requirement: that distinct physical sectors project onto one common causal geometry.







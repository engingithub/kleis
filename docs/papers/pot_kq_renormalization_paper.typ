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
  #text(size: 17pt, weight: "bold")[Renormalization in the K–Q Framework: Critical Homogeneity, Locality, and Observable Projection]
  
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
      #text(size: 10pt)[Projected Ontology Theory (POT) proposes a $K$-$Q$ architecture in which physical observables are images of ontological representatives under an admissible projection. This paper tests whether perturbative quantum field theory realizes the proposed structure. We establish a Laurent Bridge Lemma: if the singular part of an analytically continued family lies in the null space of the projection, then the projected family has a removable singularity and $Q("FP" G) = lim_(epsilon arrow 0) Q(G_epsilon)$. We then prove a Primitive One-Loop Locality Theorem: under standard Feynman parametrization with scalarized weight and quadratic denominator, the singular part of a primitively divergent amplitude is a local polynomial of degree at most the superficial divergence $omega_("UV")$. A degree-conservation identity $r + 2m = omega_("UV")$ extends the result to polynomial numerators. The locality theorem feeds the projection hypothesis $cal(P)_(lt.eq omega)^("local") subset.eq ker Q_omega$, verified for the Taylor-subtraction operators $Q_0, Q_2, Q_4, Q_6$. Five physical amplitudes across both sides of $omega_("UV") = 0$ are shown to be instances of the class theorem. Finally, a two-loop model with a single divergent subgraph demonstrates that primitive locality is not compositional: the subgraph pole multiplies nonlocal outer data, corrupting the singular coefficient. Local subgraph preparation removes the obstruction and restores the primitive theorem's hypotheses. The forest operation thereby enters the $K$-$Q$ architecture not as an alternative to projection but as the recursive preparation required for projection to apply. All results are formalized with 88 Z3-verified examples in the Kleis verification language.]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* projected ontology, renormalization, K-Q framework, Laurent Bridge Lemma, locality theorem, projection kernel, null space, finite part, critical homogeneity, subdivergence, forest preparation, formal verification, Z3]

#v(1em)


= Introduction

=== The K–Q architecture

Projected Ontology Theory (POT) proposes that the relationship between a mathematical representative and a physical observable is mediated by a projection:

$ K arrow.r^Q [K]_("obs") = Q(K). $

The kernel $K$ is the ontological representative --- carrying the full mathematical content of the model. The projection $Q$ selects the physically observable content. The null space $ker Q$ contains representational directions that are invisible to observation: changing the representative within a $Q$-fiber does not alter the observable class.

This architecture was introduced in the preceding volumes of this series [Atik2026a, Atik2026b, Atik2026c]. The present paper asks a specific question:

#align(center)[_Does perturbative quantum field theory realize the proposed $K$-$Q$ structure?_]

=== The hypothesis

#strong[POT K--Q Renormalization Hypothesis.] _The $K$-$Q$ framework proposed in Projected Ontology Theory provides a structural interpretation of perturbative QFT renormalization: the analytically completed and, where necessary, recursively prepared QFT kernel $K$ contains local singular directions that lie in the null space of the POT projection $Q$, while nonlocal kinematic information survives in its image. Conventional renormalization procedures can therefore be interpreted as the analytic machinery required to construct a representative whose physical content is obtained by the POT $Q$-projection._

This hypothesis refines an earlier identification [Atik2026-ren] of renormalization with the Hadamard finite-part operator. The present work separates the finite-part operation $"FP"$ from the projection $Q$:

- $"FP"$ selects a finite representative from a Laurent family.
- $Q$ identifies the observable equivalence class.

They can agree operationally in simple examples, but they are not the same mathematical object. The Bridge Lemma (Section 3) makes the distinction precise: $Q("FP" G) = lim_(epsilon arrow 0) Q(G_epsilon)$ is a _theorem_ requiring the substantive hypothesis $"Sing" G subset.eq ker Q$, not a definition.

=== The logical direction

The paper's provenance must be explicit. POT proposes $K$-$Q$; we then test whether QFT's established mathematical structures instantiate it:

$ underbrace("POT proposes " K"-"Q, "hypothesis") quad arrow.r.double quad underbrace("ask what QFT must satisfy", "test") quad arrow.r.double quad underbrace("Sing" overline(G) in cal(P)^("local") subset.eq ker Q, "result within stated scope"). $

We did not inspect renormalization, discover something quotient-like, name it $Q$, and retrofit POT around it.

=== The mathematical spine

The paper establishes the following chain:

+ *Laurent Bridge Lemma* (Section 3): pure algebra. If all singular Laurent coefficients are $Q$-null, then $Q("FP" G) = lim Q(G_epsilon)$.

+ *Primitive One-Loop Locality Theorem* (Section 4): under stated hypotheses, $"Res" G in cal(P)_(lt.eq omega_("UV"))^("local"))$.

+ *Degree-conservation identity* (Section 5): $r + 2m = omega_("UV")$ explains why polynomial numerators do not exceed the local degree bound.

+ *Projection-nullity* (Section 6): $cal(P)_(lt.eq omega)^("local") subset.eq ker Q_omega$ verified for $Q_0, Q_2, Q_4, Q_6$.

+ *Physical instances* (Section 7): five QFT amplitudes spanning both sides of $omega_("UV") = 0$.

+ *Subdivergence obstruction and restoration* (Section 8): primitive locality fails under graph insertion; forest preparation restores the hypothesis.

All structural results are formalized with 88 Z3-verified examples across four companion Kleis theory files [Kleis].

= Analytic Motivation: Critical Homogeneity and Riesz Coordinates

The investigation that led to the results of this paper began with the Integral Transform Composition Method (ITCM) and the Riesz distribution family. We summarize the relevant motivation without reproducing the full ITCM development, which is treated elsewhere [Atik2026-ren, Atik2026-riesz].

=== Complex powers and critical homogeneity

The Riesz distribution family $R_alpha$ on $bb(R)^n$ depends analytically on a complex parameter $alpha$ and exhibits a critical homogeneity: at $alpha = n$ (the spacetime dimension), the distribution becomes singular. In dimensional regularization, the regulator $epsilon = alpha - n$ displaces the homogeneity from its critical value.

The mechanism is schematically:

$ Gamma(-m + epsilon) Delta^(m - epsilon) = ((-1)^m) / (m!) dot 1 / epsilon dot Delta^m + "finite" + O(epsilon), $

where $m = omega_("UV") slash 2$ is the critical exponent and $Delta = Delta(x, p)$ is the Feynman-parameter denominator. The singular part is a _power_ of $Delta$ and therefore polynomial in external momenta. This is the analytic origin of the locality of counterterms.

=== The ITCM/Riesz connection

The Riesz--ITCM correspondence provides Hankel and hypergeometric coordinates that expose the complex-power structure. A universal singular exponent

$ c_delta - a_delta - b_delta = -1 - 2s $

independent of the spectral deformation $delta$, governs the singular-regular decomposition in the hypergeometric representation.

The established correspondence is a _static radial_ correspondence: the two hypergeometric solutions represent inner and outer radial channels, not forward and reflected causal channels. The diagonal singular locus $y = x$ is a geometric locus of the radial representation, not a Lorentzian lightcone. Causal orientation has already been erased by the static ($omega_("time") = 0$) reduction that connects the four-dimensional kernel to its radial half-line form [Atik2026-causal].

=== What this motivates

The analytic structure of complex powers, critical homogeneity, and the $Gamma$-pole mechanism motivated the central question of this paper: _when does the singular part of an analytically continued QFT family lie in a subspace that is annihilated by a physically meaningful projection?_

The answer to that question --- the Laurent Bridge Lemma, the Locality Theorem, and the subdivergence analysis --- does not depend on the ITCM formalism. But the ITCM analysis is what posed the question in the form amenable to the results that follow.

= The Laurent Bridge Lemma

=== Laurent families and their structure

Let $G_epsilon$ be a family depending analytically on a regulator $epsilon$ with a finite-order pole at $epsilon = 0$:

$ G_epsilon = sum_(j = -N)^infinity epsilon^j G_j. $

Define the _singular part_, _residue_, and _finite part_:

$ "Sing"(G) := sum_(j = -N)^(-1) epsilon^j G_j, quad "Res"(G) := G_(-1), quad "FP"(G) := G_0. $

The Laurent coefficients $G_j$ live in a vector space $V$ on which a linear operator $Q : V arrow V$ acts. Neither $"FP"$ nor $"Sing"$ depends on $Q$; they are defined by the analytic structure of the family alone.

=== The distinction: $"FP" eq.not Q$

The finite-part operator $"FP"$ extracts the zeroth Laurent coefficient. The projection $Q$ identifies the observable equivalence class. They act at different levels:

- $"FP"$ selects a representative: $G_epsilon arrow.bar G_0$.
- $Q$ projects onto the observable class: $G_0 arrow.bar Q(G_0)$.

The Bridge Lemma below shows under what conditions these two operations compose to give the correct observable limit. The condition is substantive, not tautological.

=== Statement and proof

#strong[Theorem 0 (Laurent Bridge Lemma).] _Let $Q$ be linear and $epsilon$-independent. If_

$ Q(G_j) = 0 quad forall j in {-N, dots, -1}, $

_then_

$ lim_(epsilon arrow 0) Q(G_epsilon) = Q(G_0) = Q("FP" G). $

_Proof._ Apply $Q$ termwise:

$ Q(G_epsilon) = sum_(j = -N)^(-1) epsilon^j underbrace(Q(G_j), = 0) + Q(G_0) + sum_(j = 1)^infinity epsilon^j Q(G_j) = Q(G_0) + O(epsilon). $

Taking $epsilon arrow 0$ gives the result. $square$

The theorem is verified for simple poles ($N = 1$), double poles ($N = 2$), and triple poles ($N = 3$) in the companion file, with explicit numerical convergence tests.

=== Adversarial test: necessity

#strong[Proposition.] _The hypothesis $"Sing" G subset.eq ker Q$ is necessary. There exist Laurent families with $Q("Res" G) eq.not 0$ for which $lim Q(G_epsilon)$ diverges._

The companion file constructs an explicit family with $Q(G_(-1)) = 1 eq.not 0$ and verifies that $Q(G_epsilon) = 1 slash epsilon + Q(G_0) + O(epsilon)$ diverges as $epsilon arrow 0$.

=== The content of the hypothesis

The Bridge Lemma is contentless without a mechanism for establishing $"Sing" G subset.eq ker Q$. The entire technical content of this paper is in supplying that mechanism for the stated class of QFT amplitudes.

= Primitive One-Loop Locality

=== The scalar theorem

Consider a one-loop Feynman-parameter integral at critical homogeneity:

$ G_epsilon (p) = C(epsilon) Gamma(-m + epsilon) integral_(cal(S)) w(x) Delta(x, p)^(m - epsilon) d x, $

where $cal(S)$ is the Feynman-parameter simplex, $Delta(x, p)$ is the second Symanzik-type denominator after completing the square, and $m = omega_("UV") slash 2 in bb(N)_0$.

#strong[Theorem (Primitive one-loop scalar polynomial-locality).] _Under the hypotheses:_

+ _(H1) $m = omega_("UV") slash 2 in bb(N)_0$,_
+ _(H2) $w = w(x)$ (weight depends only on Feynman parameters),_
+ _(H3) $deg_p Delta lt.eq 2$,_

_the residue satisfies $"Res" G in cal(P)_(lt.eq omega_("UV"))^("local")$._

_Proof._ By the $Gamma$-pole expansion,

$ Gamma(-m + epsilon) = ((-1)^m) / (m!) dot 1 / epsilon + O(1), $

so

$ "Res" G = ((-1)^m) / (m!) C(0) integral_(cal(S)) w(x) Delta(x, p)^m d x. $

By (H3), $deg_p Delta lt.eq 2$, so $deg_p Delta^m lt.eq 2m = omega_("UV")$. Integration over Feynman parameters changes coefficients but not external-momentum polynomial degree. Therefore $"Res" G in cal(P)_(lt.eq omega_("UV"))^("local")$. $square$

=== Verification

The theorem is verified numerically for $m = 0, 1, 2, 3$ with two different weights ($w = 1$ and $w = x(1 - x)$), confirming that the residue is polynomial in $rho = q^2 slash m^2$ of degree $m$:

#figure(
    table(
        columns: 4,
        [*$m$*], [*$omega_("UV")$*], [*Residue structure ($w = 1$)*], [*$Q_(2m)$ kills it?*],
        [$0$], [$0$], [$"const"$], [Yes ($Q_0$)],
        [$1$], [$2$], [$1 + rho slash 6$], [Yes ($Q_2$)],
        [$2$], [$4$], [$1 + rho slash 3 + rho^2 slash 30$], [Yes ($Q_4$)],
        [$3$], [$6$], [$1 + rho slash 2 + rho^2 slash 10 + rho^3 slash 140$], [Yes ($Q_6$)],
    ),
    caption: [Residue polynomials for $m = 0, 1, 2, 3$ with $w = 1$. Each is killed by the corresponding $Q_(2m)$.],
)

=== Adversarial tests: each hypothesis is necessary

Each hypothesis earns its place through an explicit counterexample:

- *Break (H3): $deg_p Delta > 2$.* With $Delta_("bad") = 1 + rho^2 g(x)$, the residue at $m = 1$ is $1 + rho^2 slash 6$ (degree 4 in $q$), which $Q_2$ does not kill.

- *Break (H2): polynomial $rho$-dependence in $w$.* With $w_("bad") = 1 + rho$, the residue $(1 + rho)(1 + rho slash 6)$ is degree 4 in $q$, escaping $Q_2$.

- *Break (H2): nonlocal $rho$-dependence in $w$.* With $w_("bad") = ln(1 + rho g(x))$, the residue is not polynomial at all, escaping $cal(P)^("local")$ entirely.

These counterexamples establish that the stated hypotheses are not merely sufficient but independently necessary for the conclusion.

= Polynomial Numerators and the Degree Identity

=== The problem

The scalar theorem assumes $w = w(x)$. In general, Passarino--Veltman decomposition of tensor numerators produces terms of the form $(p dot.c k)^j$ in the loop momentum, which after Feynman parametrization contribute weight factors $w(x, p)$ depending on external momenta. Can the degree bound $deg_p "Res" G lt.eq omega_("UV")$ survive this dependence?

=== The conservation law

After standard Feynman parametrization of a one-loop graph with $N$ propagators carrying masses and external momenta, each term in the Passarino--Veltman expansion contributes:

- $j$ powers of loop momentum contracted with external momenta, producing a factor of degree $r = 2j$ in external momenta and reducing the effective exponent to $m' = m - j$.

Standard power counting gives $m = (d - 2A + N) slash 2$ where $d$ is the spacetime dimension and $A$ is the number of propagators. Therefore:

$ r + 2m' = 2j + 2(m - j) = 2m = N + d - 2A = omega_("UV"). $

#strong[Degree-conservation identity:]

#align(center)[#box(stroke: 0.5pt, inset: 10pt, radius: 3pt)[$ r + 2m = omega_("UV"). $]]

where $r$ is the explicit external-momentum degree from the numerator and $m$ is the denominator exponent.

=== Interpretation

The identity says that the total allowed local degree is _conserved_ regardless of how numerator momentum distributes between loop and external directions. One unit of external-momentum degree in the numerator is compensated by one fewer unit from the $Delta^m$ denominator, and vice versa.

This is a bookkeeping identity, not a dynamical accident. It holds as an algebraic consequence of power counting.

=== Instances

#figure(
    table(
        columns: 5,
        [*Theory*], [*$j$*], [*$r = 2j$*], [*$m' = m - j$*], [*$r + 2m'$*],
        [$phi^4, d = 4, N = 2, A = 2$], [$0$], [$0$], [$1$], [$2 = omega_("UV")$],
        [$phi^4, d = 4, N = 2, A = 2$], [$1$], [$2$], [$0$], [$2 = omega_("UV")$],
        [$phi^4, d = 4, N = 4, A = 3$], [$1$], [$2$], [$0$], [$2 = omega_("UV")$],
        [$phi^3, d = 6, N = 0, A = 2$], [$0$], [$0$], [$1$], [$2 = omega_("UV")$],
    ),
    caption: [Degree-conservation instances. Each monomial independently satisfies $r + 2m' = omega_("UV")$.],
)

The companion file further verifies adversarial tests: $j > N slash 2$ produces invalid $r$ (negative $m'$, no pole); $omega_("UV") < 0$ produces no valid $j$ at all. The Z3 solver confirms the algebraic identity for general integer parameters.

= From Locality to Projection-Nullity

=== The projection hypothesis

The Locality Theorem establishes $"Sing" G in cal(P)_(lt.eq omega_("UV"))^("local")$. For the Bridge Lemma to apply, we additionally need:

$ cal(P)_(lt.eq omega)^("local") subset.eq ker Q_omega. $

This is the point at which the POT K--Q hypothesis enters the mathematics. The inclusion is the _proposed_ relationship between local counterterm structure and the observable projection. We do not derive it from first principles; we test it.

=== Taylor-subtraction projections

Define the $Q_omega$ operators as Taylor subtractions of the appropriate order:

$ Q_0(f)(rho) &= f(rho) - f(0), $
$ Q_2(f)(rho) &= f(rho) - f(0) - rho f'(0), $
$ Q_4(f)(rho) &= f(rho) - f(0) - rho f'(0) - rho^2 / 2 f''(0). $

Here $rho = q^2 slash mu^2$ is the dimensionless kinematic variable. These are the BPHZ-type subtractions at the appropriate order for superficial divergence $omega_("UV") = 0, 2, 4$ respectively.

=== Verification

The companion file verifies:

#figure(
    table(
        columns: 3,
        [*Projection*], [*$ker Q_omega supset.eq$*], [*Adversarial sharpness*],
        [$Q_0$], [constants], [$Q_0(rho) = rho eq.not 0$],
        [$Q_2$], [$\{c_0 + c_1 rho\}$], [$Q_2(rho^2) = rho^2 eq.not 0$],
        [$Q_4$], [$\{c_0 + c_1 rho + c_2 rho^2\}$], [$Q_4(rho^3) = rho^3 eq.not 0$],
        [$Q_6$], [$\{c_0 + c_1 rho + c_2 rho^2 + c_3 rho^3\}$], [$Q_6(rho^4) = rho^4 eq.not 0$],
    ),
    caption: [Each $Q_omega$ kills local polynomials of degree $lt.eq omega slash 2$ in $rho$ (degree $lt.eq omega$ in momentum) and does not kill the next degree. The kernel matches the local polynomial space exactly.],
)

All inclusions are verified by Z3. Each adversarial test confirms degree sharpness.

=== Epistemic note

The inclusion $cal(P)_(lt.eq omega)^("local") subset.eq ker Q_omega$ suffices for the Bridge Lemma. We do _not_ need the stronger equality $ker Q_omega = cal(P)_(lt.eq omega)^("local")$. The equality may fail for physical $Q$ operators with additional symmetry constraints (e.g., transversality in QED), and its failure would not affect the renormalization result. What matters is only that counterterm-type directions are annihilated.

= Physical Instances

The class theorem is not a collection of examples. The five physical amplitudes below are _instances_ of the Primitive Locality Theorem verified numerically against the Bridge Identity end to end.

=== Instances at $omega_("UV") = 0$

*The $phi^4$ bubble in $d = 4$.* One-loop self-energy with superficial degree $omega_("UV") = 0$. The parametric integral $J(epsilon, rho) = integral_0^1 [1 + rho x(1 - x)]^(-epsilon) d x$ yields $"Res" G = 1 slash (16 pi^2)$ (kinematically constant). $Q_0$ annihilates the constant. Bridge Identity error at $epsilon = 0.001$: $1.3 times 10^(-5)$.

*The $d = 6$ scalar triangle.* Two-dimensional Feynman-parameter integral over the simplex $cal(S)^2$ with superficial degree $omega_("UV") = 0$. Residue $= 1 slash (128 pi^3)$ (constant). Bridge Identity error: $5.5 times 10^(-8)$.

*QED vacuum polarization (scalar form factor).* The transverse $Pi_(mu nu)$ after Ward-identity reduction. Weight $w(x) = x(1 - x)$. Residue $= 1 slash (48 pi^2)$ (constant). Bridge Identity error: $1.5 times 10^(-5)$.

All three are instances of the scalarized primitive theorem with $m = 0$: the integrand $[1 + rho g(x)]^(-epsilon) arrow 1$ at $epsilon = 0$, so the residue is $rho$-independent.

=== Instances at $omega_("UV") = 2$

*The $phi^4$ tadpole in $d = 4$.* One-loop self-energy with $omega_("UV") = 2$. The $Gamma(-1 + epsilon)$ mechanism produces a pole proportional to $m^2 slash (16 pi^2 epsilon)$. The pole is local (momentum-independent mass counterterm) and $Q_2$-null. This is the easy case: the entire tadpole amplitude lives in $ker Q_2$, giving a trivial Bridge Identity $0 = 0$.

*The $phi^3_6$ bubble in $d = 6$.* Two-point function with $omega_("UV") = 2$. The $Gamma(-1 + epsilon)$ mechanism produces:

$ "Res" G = (1 + rho slash 6) slash epsilon, $

a _local polynomial_ of degree 1 in $rho$ (degree 2 in external momentum $q$). The projection $Q_2$ kills this exactly (Z3-verified). But $Q_2$ does _not_ kill the finite part $F_6(rho) = integral Delta ln Delta space d x$, which is nonlocal. The Bridge Identity

$ Q_2("FP" G) = lim_(epsilon arrow 0) Q_2(G_epsilon) eq.not 0 $

is verified with nontrivial projected observable.

An adversarial test confirms: $Q_0$ (the wrong projection for $omega_("UV") = 2$) fails to annihilate $1 + rho slash 6$. The projection must be matched to the UV locality class:

$ omega_("UV") arrow.l.r cal(P)_(lt.eq omega_("UV"))^("local") arrow.l.r Q_(omega_("UV")). $

=== Summary

#figure(
    table(
        columns: 5,
        [*Amplitude*], [*$omega_("UV")$*], [*Residue*], [*$Q$*], [*Bridge error*],
        [$phi^4$ bubble ($d = 4$)], [$0$], [const], [$Q_0$], [$1.3 times 10^(-5)$],
        [$d = 6$ triangle], [$0$], [const], [$Q_0$], [$5.5 times 10^(-8)$],
        [QED-A ($d = 4$)], [$0$], [const], [$Q_0$], [$1.5 times 10^(-5)$],
        [$phi^4$ tadpole ($d = 4$)], [$2$], [$prop m^2$ (local)], [$Q_2$], [$0 = 0$ (trivial)],
        [$phi_6^3$ bubble ($d = 6$)], [$2$], [$1 + rho slash 6$ (local poly)], [$Q_2$], [converges],
    ),
    caption: [Five physical instances of the Primitive Locality Theorem + Bridge Identity, spanning both sides of $omega_("UV") = 0$.],
)

= The First Compositional Obstruction: A Two-Loop Subdivergence

=== The question

The primitive locality theorem establishes $"Sing" gamma in cal(P)^("local") subset.eq ker Q_gamma$ for each primitive subgraph $gamma$. A natural hope is that this property composes: if every divergent subgraph individually satisfies the hypothesis, does the full graph automatically satisfy it?

The answer is no. This section demonstrates the failure and identifies its resolution.

=== The multiplicative model

Consider a two-loop graph $G$ containing a single divergent subgraph $gamma$. In the schematic multiplicative approximation:

$ G(epsilon, rho) = A(epsilon) dot.c B(epsilon, rho), $

where $A(epsilon) = L_A slash epsilon + F_A$ is the subgraph amplitude ($omega_gamma = 0$, no $rho$-dependence) and $B(epsilon, rho) = J_6(epsilon, rho) slash epsilon$ is the outer graph ($omega_(G slash gamma) = 2$, $rho$-dependent).

The Laurent expansion of $B$ is $B = (1 + rho slash 6) slash epsilon - F_6(rho) + O(epsilon)$, where $F_6(rho) = integral Delta ln Delta space d x$ is nonlocal.

=== Laurent coefficients of the bare graph

Multiplying:

$ G_(-2) &= L_A (1 + rho slash 6), $
$ G_(-1) &= -L_A F_6(rho) + F_A (1 + rho slash 6). $

=== SD-1: the obstruction

The double pole $G_(-2)$ is a local polynomial --- $Q_2$ kills it. But the single-pole coefficient contains:

$ G_(-1) = underbrace(-L_A F_6(rho), "nonlocal") + underbrace(F_A (1 + rho slash 6), "local"). $

Since $F_6(rho)$ is nonlocal:

$ Q_2(G_(-1)) = -L_A dot.c Q_2(F_6(rho)) eq.not 0. $

At $rho = 4$, the computation gives $Q_2(G_(-1)) approx -0.213$. Therefore:

#align(center)[#box(stroke: 0.5pt, inset: 10pt, radius: 3pt)[$ "Sing" G not subset.eq ker Q_2. $]]

The Bridge Lemma _cannot_ be applied to the unprepared graph $G$.

The structural lesson is precise: _a local subgraph singularity $L_A$ can multiply nonlocal outer data $F_6(rho)$, injecting nonlocal content into the singular coefficient._

Note that the highest pole is not the problem. $G_(-2)$ is perfectly local and $Q$-null. It is the lower pole --- generated by mixing singular and finite pieces across the subgraph/outer-graph boundary --- that breaks the hypothesis.

=== SD-3 and SD-4: subgraph preparation restores the hypothesis

Define the prepared graph by subtracting the local part of $gamma$:

$ overline(R) G := G - (L_A slash epsilon) dot.c B = F_A dot.c B. $

The double pole is removed. The prepared graph has:

$ "Res"(overline(R) G) = F_A (1 + rho slash 6) in cal(P)_(lt.eq 2)^("local") subset.eq ker Q_2. $

Z3 verifies: $forall c, rho. quad Q_2(c dot.c (1 + rho slash 6)) = 0$.

The Bridge Identity now holds for $overline(R) G$:

$ Q_2("FP" overline(R) G) = lim_(epsilon arrow 0) Q_2(overline(R) G_epsilon). $

=== Adversarial contrast

The numerical evidence is decisive:

#figure(
    table(
        columns: 3,
        [*$epsilon$*], [*$Q_2(G_epsilon)$ (unprepared)*], [*$Q_2(overline(R) G_epsilon)$ (prepared)*],
        [$10^(-2)$], [$-21.3$], [$-0.106$],
        [$10^(-3)$], [$-213.9$], [$-0.107$],
        [$10^(-4)$], [$-2140.1$], [$-0.107$],
    ),
    caption: [Without subgraph preparation, $Q_2(G_epsilon)$ diverges as $1 slash epsilon$. With preparation, $Q_2(overline(R) G_epsilon)$ converges to a finite limit. The subtraction is necessary and sufficient.],
)

The unprepared graph's projected observable _diverges_. The prepared graph's projected observable has a _removable singularity_.

=== What the forest operation does in K--Q

The result is not:
- "BPHZ equals $Q$."
- "The forest formula is the projection."

The result is:

#align(center)[#box(stroke: 0.5pt, inset: 10pt, radius: 3pt)[subgraph preparation $arrow.r$ overall local singularity $arrow.r$ $Q$-nullity $arrow.r$ Bridge Lemma.]]

The forest operation restores the _hypotheses_ of the primitive Bridge theorem, not its _conclusion_. $overline(R)$-preparation is not another $Q$. It changes the object so that the already-established locality/$Q$/Laurent chain becomes applicable again.

This was discovered from inside the $K$-$Q$ architecture, not assumed. The formalism encountered a failure and determined what additional operation was required.

= Discussion: What Renormalization Is Doing in K--Q

=== Four distinct operations

The results of this paper identify four logically independent operations within what is conventionally called "renormalization":

#figure(
    table(
        columns: 3,
        [*Operation*], [*What it does*], [*Mathematical character*],
        [Analytic completion], [Extends $K$ to complex powers, exposes $epsilon$-poles], [Complex analysis],
        [Representative selection ($"FP"$)], [Extracts $G_0$ from the Laurent family], [Laurent algebra],
        [Recursive preparation ($overline(R)$)], [Subtracts local subgraph poles], [Graph combinatorics],
        [Observable projection ($Q$)], [Identifies the physical equivalence class], [Linear algebra / POT],
    ),
    caption: [The four operations composing the renormalization procedure in the $K$-$Q$ interpretation.],
)

These are not interchangeable. Analytic completion creates the Laurent family; $"FP"$ selects a finite member; $overline(R)$ removes nested singular structure; $Q$ identifies the observable. Conflating any two of these --- in particular, conflating $"FP"$ with $Q$ --- obscures the structure.

=== The $beta$-function as a ker $Q$ $arrow$ im $Q$ map

The one-loop $beta$-function coefficient is extracted from the _residue_ of the appropriate vertex amplitude. In the $K$-$Q$ language, this residue lives in $ker Q$: it is a representational artifact annihilated by the projection.

Yet the $beta$-function determines the _evolution_ of the physical coupling $g(mu)$, which is an observable ($in "im" Q$). Therefore:

$ ker Q arrow.r^("extract" beta) ("evolution of " "im" Q "observables"). $

The representational artifact controls the dynamics of the observable. This is not a contradiction --- it is the $K$-$Q$ reading of the renormalization group. The singular content, though invisible at any fixed scale, governs how the observable content depends on scale.

=== What K--Q does not say about coupling selection

The Bridge Lemma and Locality Theorem work at _each order in the coupling $g$_. The coupling enters as an overall prefactor $g^n$ at $n$-loop order, and the locality/projection/bridge chain is agnostic to its value.

Perturbatively, therefore, $K$-$Q$ _accommodates_ $g$ rather than constraining it. Whether non-perturbative $K$-$Q$ consistency (requiring the full object $Q(K)$, not just its Taylor expansion in $g$, to exist) could impose constraints on the coupling remains an open question.

=== Relationship to the earlier POT renormalization paper

The earlier paper [Atik2026-ren] proposed the identification "renormalization $approx Q$." The present work refines this to:

$ "renormalization" = underbrace("analytic completion/preparation of " K, "complex powers, criticality, forests") + underbrace("projection to the observable class", Q). $

The refinement is not merely notational. The earlier identification risked defining the result it aimed to explain. The present decomposition keeps $"FP"$ and $Q$ distinct, assigns the content of the renormalization theorem to the _input_ of the Bridge Lemma ($"Sing" G subset.eq ker Q$), and treats the conclusion ($Q("FP" G) = lim Q(G_epsilon)$) as a derived result.

=== The larger POT context

The results fit a pattern already visible in the earlier volumes. Two kinds of projection-null information have now been identified:

- $R_alpha^+ - R_alpha^-  in ker Q_("static")$ for causal orientation under static projection [Atik2026-causal],
- $"Sing" G in ker Q_omega$ for local singular terms under the renormalization projection.

We do not identify these projections or claim they are the same mechanism. But structurally they instantiate the same POT principle: _information can be perfectly real at $K$ while absent from the chosen $Q$-class._

= Conclusions and Boundary of the Result

=== What is established

The POT $K$-$Q$ Renormalization Hypothesis is supported by the following chain, each link verified independently:

+ *Laurent Bridge Lemma* (Theorem 0): $"Sing" G subset.eq ker Q arrow.r.double Q("FP" G) = lim Q(G_epsilon)$. Pure algebra.
+ *Primitive one-loop locality*: under (H1)--(H3), $"Res" G in cal(P)_(lt.eq omega_("UV"))^("local")$.
+ *Degree conservation*: $r + 2m = omega_("UV")$.
+ *Projection-nullity*: $cal(P)_(lt.eq omega)^("local") subset.eq ker Q_omega$ for $omega = 0, 2, 4, 6$.
+ *Five physical instances* spanning both sides of $omega_("UV") = 0$.
+ *One controlled subdivergence*: primitive locality fails under graph insertion; forest preparation restores it.

Three logically independent layers compose: locality (analytic/QFT structure), $Q$-nullity (POT projection hypothesis), and removable singularity (Laurent algebra). None is defined into another.

=== What is not established

- *General forest theorem.* We have demonstrated one subdivergence. Nested, disjoint, and overlapping subdivergences require the full Zimmermann forest formula $overline(R) G = G + sum_(cal(F) eq.not emptyset) product_(gamma in cal(F)) (-T_gamma) G$. The Bridge Lemma can accommodate arbitrary finite pole order, but proving that recursive preparation preserves $"Sing" overline(R) G in ker Q_G$ for arbitrary forests is future work.

- *Non-perturbative $K$-$Q$ consistency.* The results hold order by order in perturbation theory. Whether the full non-perturbative object $Q(K)$ exists --- and whether its existence constrains the coupling --- remains open.

- *Equality $ker Q_omega = cal(P)_(lt.eq omega)^("local")$.* Only the inclusion $cal(P)_(lt.eq omega)^("local") subset.eq ker Q_omega$ is needed and verified. Equality is a stronger claim that may fail for physical $Q$ operators with additional symmetry constraints.

- *$K$-$Q$ for gauge theories beyond scalar form factors.* The QED vacuum polarization instance uses the Ward-identity-reduced scalar form factor. The full tensor structure of gauge-theory renormalization in $K$-$Q$ language is not addressed.

=== Formal verification

All results are machine-verified by the Z3 SMT solver via the Kleis verification language [Kleis]:

#figure(
    table(
        columns: 3,
        [*Companion file*], [*Content*], [*Examples*],
        [`pot_bridge_identity.kleis`], [Theorem 0 + Theorem 1 + $omega_("UV") gt.eq 0$ attacks], [38],
        [`pot_bridge_omega2_test.kleis`], [Physical $omega_("UV") = 2$ amplitudes], [13],
        [`pot_primitive_oneloop_locality.kleis`], [Class theorem + numerator extension], [26],
        [`pot_subdivergence_bridge.kleis`], [Subdivergence obstruction + restoration], [11],
        [*Total*], [], [*88*],
    ),
    caption: [Z3-verified companion theory files. All 88 examples pass.],
)

=== The resulting picture

In the class of amplitudes we have established, the analytically continued family may be singular as a representative while its $Q$-class has a removable singularity:

$ G_epsilon tilde 1 / epsilon dot.c underbrace("local polynomial", in ker Q) + underbrace("nonlocal kinematic content", "survives" Q) + O(epsilon). $

The infinity belongs to the representative, not the observable class. That is now a theorem within the stated scope, not a philosophical interpretation of three calculations.



#heading(numbering: none)[References]
#set text(size: 9pt)
#par(hanging-indent: 1.5em)[\[Atik2026a\] Atik, E. Emergent Conformal Geometry from Projection Kernels: A Projected Ontology Account of QED and Gravitation. Preprint (2026).]

#par(hanging-indent: 1.5em)[\[Atik2026b\] Atik, E. Metric Coherence for Projection Kernel Families. Preprint (2026).]

#par(hanging-indent: 1.5em)[\[Atik2026c\] Atik, E. Characteristic and Topological Signatures of Projection Kernels. Preprint (2026).]

#par(hanging-indent: 1.5em)[\[Atik2026-ren\] Atik, E. Renormalization as Projected Ontology: The Theory That Was Never Divergent. Preprint (2026). Formal companion: theories/pot_renormalization_kernel.kleis.]

#par(hanging-indent: 1.5em)[\[Atik2026-riesz\] Atik, E. Analytic Geometry of the Riesz–ITCM Correspondence. Preprint (2026). Formal companion: theories/pot_riesz_bridge.kleis.]

#par(hanging-indent: 1.5em)[\[Atik2026-causal\] Atik, E. Causal Lift and Static Projection in POT. Kleis theory file: theories/pot_causal_lift.kleis (2026).]

#par(hanging-indent: 1.5em)[\[BPHZ\] Bogoliubov, N. N. and Parasiuk, O. S. On the multiplication of causal functions in the quantum theory of fields. Acta Math. 97, 227–266 (1957). Hepp, K. Proof of the Bogoliubov–Parasiuk theorem on renormalization. Commun. Math. Phys. 2, 301–326 (1966). Zimmermann, W. Convergence of Bogoliubov's method of renormalization in momentum space. Commun. Math. Phys. 15, 208–234 (1969).]

#par(hanging-indent: 1.5em)[\[Collins2006\] Collins, J. Renormalization. Cambridge University Press (2006).]

#par(hanging-indent: 1.5em)[\[Weinberg1960\] Weinberg, S. High-energy behavior in quantum field theory. Phys. Rev. 118, 838–849 (1960).]

#par(hanging-indent: 1.5em)[\[Kleis\] Atik, E. Kleis: A Verification Platform for Mathematical Knowledge Production. https://kleis.io (2025).]



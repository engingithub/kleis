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
  #text(size: 17pt, weight: "bold")[Standard Model Gauge-Group Realizability in Projected Ontology]
  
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
      #text(size: 10pt)[We prove that any subgroup of $"GL"(W)$ can be realized as the joint projection/kernel stabilizer of a product-witness construction within the projected-ontology (POT) framework, and we exhibit $"SU"(3) times "SU"(2) times U(1)$ as a concrete corollary. The witness is built on Minkowski space $M = bb(R)^(1,3)$ with the trivial bundle $E = M times (S times.o W)$, where $S$ carries the Clifford structure and $W = bb(C)^5$ is the multiplicity space. The Riesz-factor kernel $K_(alpha,E) : C_c^infinity (M, S times.o W) arrow.r C^infinity (M, S times.o W)$ is a causal integral operator that maps compactly supported sections to smooth sections. The product state spaces are $X_("in") = C_c^infinity (M, S times.o W) times G$ and $X_("out") = C^infinity (M, S times.o W) times G$ with $G = "GL"(W)$, and $tilde(K)_alpha : X_("in") arrow.r X_("out")$ is the product intertwiner $tilde(K)_alpha (psi, p) = (K_(alpha,E) psi, p)$. For any $hat(H) lt.eq G$, the orbit projection and diagonal $G$-action yield $G_Q^((G)) = hat(H)$; tensor-factor structure gives $hat(H) subset.eq G_A^((G))$ and $G_K^((G)) = G$; and the product assembly gives $G_(Q,K)^((G)) = hat(H)$. Given the factorized Clifford and scalar Riesz lifts established in companion work, both compatibility results are derived from the pointwise commutation identity $(A times.o I)(I times.o B) = (I times.o B)(A times.o I)$ rather than imposed independently. The orbit projection is an engineered existence witness; the nontrivial content is that it simultaneously satisfies the Clifford and Riesz-factor compatibility conditions of the POT architecture. For closed $hat(H)$, under fiberwise locality, the global result extends to spacetime-dependent $hat(H)$-valued transformations with the covariance law of a connection. The same Riesz family already supports Newtonian gravity in the solar-system sector and flat rotation curves in the galactic sector. The algebraic results are supported by 35 Z3-verified atomic examples across five companion files.]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* projected ontology, gauge-group realizability, Standard Model, Riesz kernel, projection operator]

#v(1em)


= Introduction

The projected-ontology program (POT) asks whether the mathematical structures of fundamental physics are forced by a single architectural requirement: that distinct physical sectors project onto one common causal geometry [Atik2026a]. Previous work has established forcing theorems for two sectors: self-adjointness of the physical operator is forced by the causal kernel extraction for real scalar fields [Atik2026a]; the Clifford algebra structure of the principal symbol is forced by the same kernel architecture for spinor fields [Atik2026b]. A bridge result [Atik2026g] shows that projection-selected invisible subgroups and kernel equivariance converge, and kernel equivariance forces connection transformation structure and curvature kinematics upon localization [Atik2026f].

This paper addresses the gauge sector. $"SU"(3) times "SU"(2) times U(1)$ is part of the mathematical representation employed by the Standard Model; its extraordinary empirical success does not by itself imply that this Lie group is an ontological primitive. The question we ask is:

#align(center)[
  _Can the gauge-group architecture used by the Standard Model be realized within the same projection/kernel structure that supports the other POT sectors?_
]

We answer affirmatively, and in fact prove something more general. Let $G = "GL"(W)$ be the ambient group of invertible linear maps on a multiplicity space $W$. The main result is:

#align(center)[
  *Theorem (General Gauge-Group Realizability and Compatibility).* _For any subgroup $hat(H) lt.eq G$, the product-witness construction yields $G_Q^((G)) = hat(H)$, $hat(H) subset.eq G_A^((G))$, $G_K^((G)) = G$, and $G_(Q,K)^((G)) = hat(H)$._
]

The Standard Model result is then a corollary: taking $hat(H) = rho("SU"(3) times "SU"(2) times U(1))$ via a faithful embedding $rho$ on $W = bb(C)^5$ gives $G_(Q,K)^((G)) tilde.equiv "SU"(3) times "SU"(2) times U(1)$.

The orbit projection $Q_(hat(H))$ used in the construction is an engineered existence witness: by design, its stabilizer is $hat(H)$, and this ingredient is classical. The nontrivial content is that this witness simultaneously satisfies the Clifford and Riesz-factor compatibility conditions of the POT architecture, without those conditions being assumed independently.

The proof proceeds in four layers:
+ A free orbit quotient gives $G_Q^((G)) = hat(H)$.
+ Tensor-factor Clifford structure gives $hat(H) subset.eq G_A^((G))$.
+ The tensor-factor argument applied to every $g in G$ gives $G_K^((G)) = G$.
+ The product assembly gives $G_(Q,K)^((G)) = hat(H) inter G = hat(H)$.

Under fiberwise locality, the global result extends to spacetime-dependent $hat(H)$-valued gauge transformations with the covariance law of a connection (Corollary 7). For the smooth/Lie-theoretic aspects of the quotient and the local corollary, closedness of $hat(H)$ is additionally required.

The algebraic decomposition of the theorem is supported by 35 Z3-verified atomic examples across five companion theory files, implemented in the Kleis formal-methods language [Atik2026k]. Section 7.3 states precisely what those checks do and do not verify.

= The Projection/Kernel Framework

We recall the essential definitions from [Atik2026a, Atik2026g], refined to be explicit about the ambient symmetry group and the analytic setting.

== Matter function spaces

For this existence theorem we work on Minkowski space $M = bb(R)^(1,3)$ with the _trivial_ bundle $E = M times (S times.o W)$, where $S$ carries the Clifford structure and $W$ is a finite-dimensional complex multiplicity space. A section is a function $psi : M arrow.r S times.o W$, and the triviality of $E$ makes the fiber identification canonical: no connection or parallel transporter is needed to compare fibers at distinct points.

The Riesz convolution maps compactly supported sections to smooth sections in general, since the causal integral of a compactly supported source acquires extended causal support. We therefore define two function spaces:
$ cal(V)_("in") = C_c^infinity (M, S times.o W), quad cal(V)_("out") = C^infinity (M, S times.o W). $
A constant internal transformation $g in G = "GL"(W)$ acts pointwise on both spaces identically:
$ (T_g psi)(x) = (I_S times.o g) , psi(x). $
We write $T_g^("in")$ and $T_g^("out")$ when the domain needs to be distinguished.

== Ambient group and relative stabilizers

Let $G$ be a group acting on function spaces as above, and $Q$ a projection onto observables. The _observable stabilizer relative to $G$_ is
$ G_Q^((G)) = { g in G : Q(g dot.op x) = Q(x) quad forall x }. $

For an operator $K : cal(V)_("in") arrow.r cal(V)_("out")$, the _kernel intertwiner stabilizer relative to $G$_ is
$ G_K^((G)) = { g in G : K compose T_g^("in") = T_g^("out") compose K }. $
This is an intertwiner condition, not an endomorphism centralizer, because $K$ maps between distinct function spaces. When the domain and codomain coincide, this reduces to the ordinary commutant.

For a family of pointwise operators $tilde(A)(xi)$ on $cal(V)_("in")$ parameterized by a covector $xi$, the _strict Clifford stabilizer relative to $G$_ is
$ G_A^((G)) = { g in G : tilde(A)(xi) compose T_g^("in") = T_g^("in") compose tilde(A)(xi) quad forall xi }. $
Here $tilde(A)(xi)$ preserves compact support (it is a pointwise multiplication), so the intertwiner/centralizer distinction does not arise.

The _joint stabilizer relative to $G$_ is $G_(Q,K)^((G)) = G_Q^((G)) inter G_K^((G))$.

== Riesz kernel family

The Riesz kernel family $K_alpha$, introduced by Riesz [Riesz1949], is a one-parameter family of causal integral operators with distributional kernels $R_alpha$ of homogeneity degree $alpha - n$ in $n$ dimensions. On the trivial bundle $E = M times (S times.o W)$, the _componentwise scalar lift_ is
$ K_(alpha,E) : C_c^infinity (M, S times.o W) arrow.r C^infinity (M, S times.o W), quad (K_(alpha,E) psi)(x) = integral R_alpha (x - y) dot.op I_(S times.o W) dot.op psi(y) , d y. $
The displayed integral is shorthand for the distributional convolution $R_alpha * psi$; where $R_alpha$ is represented by a locally integrable kernel, it reduces to the displayed integral. The integral kernel is a scalar distribution $R_alpha (x - y)$ times the identity on the fiber $S times.o W$. The triviality of the bundle makes this formula canonical: no fiber identification is needed because all fibers are the same vector space.

== The projection fiber

The _projection fiber_ at an observable $o in cal(O)$ is $"Fib"(o) = Q^(-1)(o)$. Two latent states are gauge equivalent if they project to the same observable. The group $G_Q^((G))$ acts on fibers by permutation, and this action is invisible by definition.

== Locality and the bridge

Under a fiberwise locality hypothesis, a bridge result [Atik2026g] establishes that for the scalar lift, $G_(Q,K)^((G)) = G_Q^((G))$: the Riesz kernel imposes no additional constraint beyond what the projection selects. Kernel equivariance then forces the covariance law $M'(x,y) = U(x) M(x,y) U(y)^(-1)$ and, upon localization, connection transformation structure and curvature kinematics [Atik2026f].

= The Faithful Embedding

Let $H_("SM") = "SU"(3) times "SU"(2) times U(1)$. We construct an explicit faithful representation $rho : H_("SM") arrow.hook "GL"(W)$ and write $hat(H) := rho(H_("SM")) lt.eq G$ for its image in the ambient group $G = "GL"(W)$.

== The representation

Take the _multiplicity space_ $W = bb(C)^5 = bb(C)^3 plus.o bb(C)^2$ and define
$ rho(g_3, g_2, z) = mat(z dot.op g_3, 0; 0, z dot.op g_2), $
where $g_3 in "SU"(3)$, $g_2 in "SU"(2)$, $z in U(1)$.

== Faithfulness

*Claim.* $rho$ is injective, so $hat(H) tilde.equiv H_("SM")$.

_Proof._ Suppose $rho(g_3, g_2, z) = I_5$. Then $z g_3 = I_3$ and $z g_2 = I_2$. From the first, $z^3 det(g_3) = z^3 = 1$. From the second, $z^2 det(g_2) = z^2 = 1$. Therefore $z^3 = 1$ and $z^2 = 1$, giving $z = 1$, hence $g_3 = I_3$ and $g_2 = I_2$.  $square$

== Remark

This realizes the literal direct product $"SU"(3) times "SU"(2) times U(1)$. The possible global $bb(Z)_6$ quotient of the Standard Model gauge group is a separate refinement that does not affect the existence theorem. For the SM corollary, only the faithfulness of $rho$ matters; the general theorem applies to any subgroup of $"GL"(W)$.

= The Realizability Theorem

We now prove the main result. The proof has four independent layers, assembled into a product witness.

== The product state spaces

Define the product state spaces
$ X_("in") = C_c^infinity (M, S times.o W) times G, quad X_("out") = C^infinity (M, S times.o W) times G, $
where $G = "GL"(W)$ is the free principal realization space. The ambient group $G$ acts on both spaces by the diagonal action
$ T_g (psi, p) = (T_g^("fib") psi, space g p), quad "where" quad (T_g^("fib") psi)(x) = (I_S times.o g) , psi(x). $
The projection is $Q_(hat(H)) (psi, p) = hat(H) p$, the left $hat(H)$-orbit of $p$; this is _matter-blind_ and targets the left-coset space $hat(H) backslash G$.

The Riesz-factor kernel lifts to the product intertwiner
$ tilde(K)_alpha : X_("in") arrow.r X_("out"), quad tilde(K)_alpha (psi, p) = (K_(alpha,E) psi, space p). $
This is not an endomorphism of a single space: $K_(alpha,E)$ maps $C_c^infinity$ to $C^infinity$ because a causal Riesz integral of a compactly supported source generally acquires extended causal support. The kernel intertwiner stabilizer $G_K^((G))$ is accordingly defined by the intertwining identity $tilde(K)_alpha compose T_g^("in") = T_g^("out") compose tilde(K)_alpha$ (Section 2.2).

The principal symbol lifts similarly:
$ tilde(A)(xi)(psi, p) = (A(xi) psi, space p), $
where $A(xi)$ acts pointwise on sections: $(A(xi) psi)(x) = A(xi) , psi(x)$. Since $A(xi)$ is a pointwise fiber endomorphism, it preserves compact support, and $tilde(A)(xi) : X_("in") arrow.r X_("in")$.

== Free orbit quotient

*Theorem 1.* _Let $G$ act freely on $P$ and let $hat(H) lt.eq G$. Define $Q_(hat(H)) : P arrow.r hat(H) backslash P$ by $Q_(hat(H)) (p) = hat(H) p$. Then $G_(Q_(hat(H)))^((G)) = hat(H)$._

_Proof._ The forward inclusion is immediate: for $hat(h) in hat(H)$, $hat(H)(hat(h) p) = hat(H) p$. For the reverse, suppose $g in G$ with $hat(H)(g p) = hat(H) p$ for all $p$. Then for each $p$ there exists $hat(h) in hat(H)$ with $hat(h) p = g p$. Freeness gives $hat(h) = g$, so $g in hat(H)$. $square$

The free-action cancellation ($g p = h p$ implies $g = h$) is elementary [AbrahamMarsden]. The set-theoretic stabilizer identity requires only freeness. If the quotient $hat(H) backslash G$ is to carry smooth manifold structure, properness of the $hat(H)$-action is additionally needed. In the SM specialization, $hat(H)$ is compact; hence its left action on $G$ is proper, and $hat(H) backslash G$ is a smooth manifold.

*Lemma 2 (Matter-blind lift).* _If $Q_X (psi, p) = Q_P (p)$ for all $psi$, then $G_(Q_X)^((G)) = G_(Q_P)^((G))$._

_Proof._ $g in G_(Q_X)^((G))$ iff $Q_P (g p) = Q_P (p)$ for all $psi, p$; the condition is independent of $psi$, so this is exactly $g in G_(Q_P)^((G))$. $square$

== Clifford compatibility

*Theorem 3.* _If $A(xi) = gamma(xi) times.o I_W$ (strict Clifford compatibility) and $T_(hat(h))^("fib")$ acts pointwise as $I_S times.o hat(h)$, then $tilde(A)(xi) compose T_(hat(h))^("in") = T_(hat(h))^("in") compose tilde(A)(xi)$ for all $hat(h) in hat(H)$._

_Proof._ At each $x in M$:
$ A(xi) compose (I_S times.o hat(h)) = (gamma(xi) times.o I_W)(I_S times.o hat(h)) = (I_S times.o hat(h))(gamma(xi) times.o I_W), $
by the tensor-factor commutation identity $(A times.o I)(I times.o B) = (I times.o B)(A times.o I)$. On the principal component, both $tilde(A)(xi)$ and $T_(hat(h))$ act independently, so the full product operators commute. $square$

This gives $hat(H) subset.eq G_A^((G))$, the strict Clifford stabilizer relative to $G$.

== Kernel compatibility and internal nonselectivity

*Theorem 4.* _For the diagonal action $T_g$ and the product intertwiner $tilde(K)_alpha : X_("in") arrow.r X_("out")$, we have $tilde(K)_alpha compose T_g^("in") = T_g^("out") compose tilde(K)_alpha$ for all $g in G$._

_Proof._ On sections: since $K_(alpha,E)$ has the scalar kernel $R_alpha (x - y) dot.op I_(S times.o W)$,
$ (K_(alpha,E) T_g^("fib") psi)(x) = integral R_alpha (x - y) (I_S times.o g) psi(y) d y = (I_S times.o g) integral R_alpha (x - y) psi(y) d y = (T_g^("fib") K_(alpha,E) psi)(x), $
because the constant fiber automorphism $I_S times.o g$ commutes with the scalar distribution $R_alpha (x - y)$ and passes through the integral. The output $(I_S times.o g) K_(alpha,E) psi$ is in $C^infinity (M, S times.o W)$, matching the codomain $cal(V)_("out")$. On the principal component, $tilde(K)_alpha$ acts as the identity and $T_g$ acts as left multiplication; these trivially commute. $square$

Since the argument applies to every $g in G$, the kernel intertwiner stabilizer is the full ambient group:
$ G_K^((G)) = G. $

== General gauge-group realizability

*Theorem 5 (General Gauge-Group Realizability and Compatibility).* _For any subgroup $hat(H) lt.eq G = "GL"(W)$, the product-witness construction on $X_("in")$ with the orbit projection $Q_(hat(H))$, factorized Clifford symbol $A(xi) = gamma(xi) times.o I_W$, and Riesz-factor intertwiner $tilde(K)_alpha$ satisfies:_
$ G_Q^((G)) = hat(H), quad hat(H) subset.eq G_A^((G)), quad G_K^((G)) = G, quad G_(Q,K)^((G)) = hat(H). $

_Proof._ By Theorem 1 and Lemma 2, $G_Q^((G)) = hat(H)$. By Theorem 3, $hat(H) subset.eq G_A^((G))$. By Theorem 4, $G_K^((G)) = G$. Therefore
$ G_(Q,K)^((G)) = G_Q^((G)) inter G_K^((G)) = hat(H) inter G = hat(H). $ $square$

== Standard Model corollary

*Corollary 6 (SM Gauge-Group Realizability).* _Instantiating $hat(H) = rho(H_("SM"))$ with the faithful representation of Section 3 gives $hat(H) tilde.equiv H_("SM")$, $hat(H) subset.eq G_A^((G))$, and $G_(Q,K)^((G)) tilde.equiv "SU"(3) times "SU"(2) times U(1)$._

_Proof._ Faithfulness of $rho$ (Section 3) gives $hat(H) tilde.equiv H_("SM")$. The general theorem gives all four results. $square$

== Local gauge realizability

*Corollary 7 (Local Gauge Realizability).* _Assume $hat(H)$ is a closed subgroup of $G$. Under the fiberwise locality hypothesis of [Atik2026g], smooth spacetime-dependent transformations $U : M arrow.r hat(H)$ acting pointwise on both the matter sections and the principal bundle are invisible to $Q_(hat(H))$. The kernel-equivariance theorem [Atik2026f] then supplies the covariance law $M'(x,y) = U(x) M(x,y) U(y)^(-1)$. The first jet $B_mu$ is $"End"(W)$-valued and transforms with the connection law under $hat(H)$. If additionally the transporter $M(x,y)$ is $hat(H)$-valued for nearby points, then $B_mu in frak(h)$, the Lie algebra of $hat(H)$._

_Proof sketch._ Replace $P = G$ by the trivial $G$-fiber bundle $M times G arrow.r M$ with the left-action convention and define the fiberwise projection $q_x (p) = hat(H) p$ for $p in G$. Since $hat(h) in hat(H)$ gives $q_x (hat(h) p) = hat(H) p = q_x (p)$, the projection is $hat(H)$-invariant at each fiber. The bridge lemma [Atik2026g, Lemma 11] extends this fiberwise invariance to smooth $U : M arrow.r hat(H)$: the global invisibility $hat(H) subset.eq G_Q^((G))$ lifts to local invisibility $C^infinity (M, hat(H)) subset.eq cal(G)_Q^("local")$ under the fiberwise locality and evaluation-surjectivity hypotheses. Theorem 4 provides the global kernel intertwining, and the localization machinery of [Atik2026f] produces the covariance law. The $"End"(W)$-valued connection law is a consequence of the covariance law; the $frak(h)$-valued refinement requires the additional $hat(H)$-valued transporter hypothesis, as established in the companion paper [Atik2026f, Corollary 13]. $square$

== Existence witness versus physical projection

The projection $Q_(hat(H))(sigma) = hat(H) sigma$ is constructed to establish realizability. By construction, its stabilizer is $hat(H)$; this ingredient is classical and essentially tautological. The nontrivial content of Theorem 5 is that this existence witness simultaneously satisfies the Clifford and Riesz-factor compatibility conditions without those conditions being assumed independently.

The theorem does not identify $Q_(hat(H))$ with a physical measurement map, nor does it derive $hat(H)$ from independently fixed observational data. Whether a particular physical projection has the required orbit structure is a question about the physics of observation, not about the algebraic architecture.

== Remark on the compatibility derivation

Theorems 3 and 4 both follow from the pointwise commutation identity $(A times.o I)(I times.o B) = (I times.o B)(A times.o I)$. Given the factorized forms $A(xi) = gamma(xi) times.o I_W$ and $K_(alpha,E) = K_alpha times.o I_(S times.o W)$ established in companion work, the Clifford and kernel compatibility with the internal action are derived from the tensor-factor identity rather than imposed independently. This derivation is verified in the companion theory files (6 Z3-checked examples), with an audit confirming that the tensor-composition axiom is genuinely load-bearing (clean counterexample when removed). Removal of the fiber-inverse structure remains solver-inconclusive due to memory exhaustion, with no rapid alternative proof detected.

= Related Work

Several programs have addressed the question of why the Standard Model has the gauge structure it does. Each asks a different question and uses different mathematical tools.

== Noncommutative geometry

In the noncommutative-geometric Standard Model [Connes1997, Connes2010, vanSuijlekom2015], a finite spectral triple with internal algebra $bb(C) plus.o bb(H) plus.o M_3(bb(C))$, subject to the relevant spectral-triple conditions, yields the Standard Model gauge structure; the spectral action produces the corresponding bosonic action and Higgs sector. The NCG program obtains both the gauge group and the associated action from algebraic/geometric constraints on the finite spectral triple. POT, in the present paper, proves only _realizability_: that the gauge-group architecture fits the projection/kernel framework. The starting points differ: NCG begins from an algebraic ansatz for the internal algebra; POT begins from causal kernel geometry in four dimensions without postulating an internal algebra.

== Kaluza--Klein

In Kaluza--Klein theory, the gauge group emerges as the isometry group of a compact internal manifold $K$ in the product space $P = M^4 times K$ [BailinLove, CDF]. The spinor decomposition $S_P = S_M times.o S_K$ into horizontal and vertical factors is structurally analogous to our $S times.o W$ decomposition. Recent work by Baptista [Baptista2024] shows that for $K = "SU"(3)$, unravelling the bi-invariant metric along an unstable perturbation breaks the isometry group down to $("SU"(3) times "SU"(2) times U(1)) slash bb(Z)_6$.

POT works in four dimensions: the internal representation capacity is carried by the multiplicity space $W$ rather than by extra spatial dimensions. The tensor-factor commutation $[K_S times.o I_W, I_S times.o rho(h)] = 0$ reflects the same horizontal/vertical tensor-factor separation that appears in Kaluza--Klein spinor theory.

== Anomaly cancellation

Anomaly cancellation strongly constrains hypercharge assignments; under additional assumptions on matter content and gauge structure, uniqueness results can be obtained [MRW1990]. Anomaly arguments need the matter content as input. POT does not yet address matter representations: the realizability theorem takes $H_("SM")$ as given and shows its faithful image fits the projection/kernel architecture.

== Causal fermion systems

The causal fermion system program [Finster2006, Finster2015] defines spacetime as the support of a measure on self-adjoint operators. The kernel of the fermionic projector encodes causal structure and, via the continuum limit, derives field equations from the Euler--Lagrange equations of the causal action. Both CFS and POT start from operator/kernel structures. CFS uses a variational principle from the start; POT derives the variational principle as a forcing theorem.

== Equivariance and connection structure

Utiyama's gauge principle [Utiyama1956] derives the compensating gauge field and its transformation law from localization of a global symmetry. POT's kernel-equivariance forcing [Atik2026f] arrives at connection structure from a different starting point: the kernel intertwiner rather than Lagrangian invariance. The set-theoretic stabilizer identity in Theorem 1 is elementary group-action theory [AbrahamMarsden]; if the quotient $hat(H) backslash G$ is to carry smooth manifold structure, the usual free/proper quotient theorem applies. In the SM specialization, $hat(H)$ is compact, so its action on $G$ is proper and the quotient is indeed a smooth manifold.

= The Riesz Division of Labor

The realizability construction reveals a structural feature of the Riesz kernel architecture that is, in our view, the central conceptual result of this paper.

The scalar Riesz lift $K_(alpha,E)$ is _internally nonselective_. As shown in Theorem 4, the tensor-factor argument applies to every $g in G = "GL"(W)$, giving
$ G_K^((G)) = G. $
The kernel intertwiner stabilizer is the full ambient group. The product assembly then gives a clean factorization of the joint stabilizer:
$ G_Q^((G)) = hat(H), quad G_K^((G)) = G, quad G_(Q,K)^((G)) = hat(H). $
In words: the projection distinguishes the subgroup; the Riesz kernel does not reduce it further.

This is not a weakness. It is complementary to the kernel's nontrivial spacetime structure. In the gravitational analysis [Atik2026i, Atik2026j], different $alpha$-sectors of the Riesz family produce specific radial behavior: Newtonian gravity in the solar-system sector and flat rotation curves in the galactic sector. In the internal direction, the tensor-factor structure leaves room for the familiar gauge architecture.

#figure(
  table(
    columns: 2,
    align: (left, left),
    stroke: 0.5pt,
    [*Structural component*], [*Physical role*],
    [Riesz index / kernel geometry], [spacetime and scale behavior],
    [Clifford structure $A(xi)$], [spinor architecture],
    [Projection $Q$], [observable internal equivalence $G_Q^((G))$],
    [Multiplicity space $W$], [internal representation capacity],
  ),
  caption: [Structural division of labor in the Riesz kernel/projection architecture.],
)

One Riesz kernel family accommodates Newtonian gravity in the solar-system sector, flat rotation curves in the galactic sector, Clifford-compatible matter structure, and Standard Model gauge-group architecture. These pieces of familiar physics occupy different structural aspects of the same kernel--projection architecture without being inserted into the same place by hand. The logical status of these results differs:

#figure(
  table(
    columns: 2,
    align: (left, left),
    stroke: 0.5pt,
    [*Result*], [*Logical status*],
    [Newtonian / galactic Riesz sectors], [derived sector behavior],
    [Clifford structure], [forcing theorem],
    [SM gauge-group architecture], [existence / realizability theorem],
  ),
  caption: [Logical status of the cumulative POT results.],
)

The connection and curvature kinematics are _forced_ by local equivariance [Atik2026f]. The self-adjointness of the scalar operator is _forced_ by the causal kernel extraction [Atik2026a]. The Clifford algebra is _forced_ by the kernel architecture [Atik2026b]. The specific internal gauge representation remains unforced: the architecture accommodates $hat(H) tilde.equiv H_("SM")$ but does not explain why this particular group and not another.

= Scope and Conclusions

We state the boundaries and meaning of this result.

== What the theorem says

$"SU"(3) times "SU"(2) times U(1)$ is part of the mathematical representation employed by the Standard Model; its extraordinary empirical success does not by itself imply that this Lie group is an ontological primitive. The theorem does not posit $"SU"(3) times "SU"(2) times U(1)$ as an ontological primitive of POT. It establishes that the projection/kernel architecture studied here possesses enough structure that an observationally successful gauge description can arise as a projection-compatible realization.

#figure(
  table(
    columns: 2,
    align: (left, left),
    stroke: 0.5pt,
    [*Question*], [*Answer*],
    [Can the SM gauge-group architecture be represented within POT?], [Yes (Corollary 6)],
    [Does the Riesz kernel obstruct that representation?], [No; $G_K^((G)) = G$],
    [Are Clifford and Riesz compatibility inserted as assumptions?], [No; given the factorized lifts, both compatibilities are derived from the tensor-factor identity],
    [Does POT identify the SM gauge group as an ontological primitive?], [No],
    [Does this theorem claim uniqueness?], [No; the general theorem applies to any $hat(H) lt.eq G$],
  ),
  caption: [Scope of the realizability theorem.],
)

== What the theorem does not say

The representation $rho$ on $W = bb(C)^5$ is a faithful embedding of the gauge group; it is not the Standard Model matter representation with its actual hypercharges, chirality, and generation structure. The realizability theorem shows that the gauge-group architecture fits the projection/kernel framework; it does not address the specific matter content.

The product state space $X_("in") = C_c^infinity (M, S times.o W) times G$ was constructed with an auxiliary principal factor $P = G = "GL"(W)$. The theorem establishes compatibility with the projection, Clifford, and Riesz-factor conditions enumerated here. It does not independently establish that this particular product structure is demanded by, or admissible under, the full POT ontology. The projection-admissibility results show that locality and common causal base do not obstruct such fiber factors, but a complete admissibility demonstration requires coupling to the dynamical framework. Whether POT requires a unified ontological state space rather than this modular product is a question for the dynamics program. The $bb(Z)_6$ quotient question is untouched. We have not addressed anomaly cancellation or dynamics.

== Scope of formal verification

The 35 Z3-verified atomic examples across five companion theory files verify the algebraic decomposition of the theorem: subgroup properties, cancellation lemmas, tensor-factor commutation, and the product-witness assembly. They do not independently verify the analytic theory of Riesz distributions [Riesz1949], smooth Lie-group structure, the representation-theoretic facts about $"SU"(3)$, $"SU"(2)$, and $U(1)$, or the semantic adequacy of the chosen state-space model. Those ingredients are supplied by ordinary mathematics and are stated as hypotheses. The free-action cancellation is assembled from individually verified lemmas (cancellation lemma: 3 examples; group-inverse lemma: 2 examples) rather than verified as a single monolithic formula.

== The scientific status

The gauge-group architecture used by an empirically adequate theory lies inside the realizability space of the projection/kernel conditions studied here. The same Riesz kernel family that produces specific radial structure in the gravitational sectors does not obstruct the gauge representation that physicists use for the other interactions.

The theorem is subgroup-generic: Standard Model realizability is a physically important instance of a general result for arbitrary subgroups of the internal ambient group. The Riesz architecture is not tuned to the Standard Model.

The result is an existence datum rather than a derivation. But existence data constrain theories. A framework in which the Standard Model gauge-group architecture were _not_ realizable would face a serious problem. The fact that it is realizable, with the relevant compatibility conditions derived rather than independently postulated, shows that the gauge architecture is structurally consistent with the same kernel/projection framework already supporting the scalar and fermionic sectors.

== What determines which structures are instantiated?

The question that remains genuinely open is not "How does POT select $"SU"(3) times "SU"(2) times U(1)$?"---that question presupposes the gauge group is an ontological target rather than a representational tool. The more POT-native question is:

#align(center)[
  _What determines which mathematical structures are instantiated under a particular projection?_
]

POT need not annihilate every mathematical structure it does not instantiate. Its ontology can support a large realization space while particular projections instantiate particular observable structures. The task ahead is to understand what constrains that instantiation---whether through sector coupling, dynamical principles, or coherence conditions not yet identified.

The Riesz division of labor suggests that this question factorizes: spacetime structure is constrained by the kernel's $alpha$-dependence, spinor structure is constrained by the Clifford architecture, and internal gauge structure is constrained by the projection/multiplicity architecture. These may ultimately be coupled, but the present result establishes that they are at least _compatible_.

= References

#set text(size: 9pt)
#set par(hanging-indent: 1.5em)

\[Atik2026a\] E. Atik, _Stationary Action from Projection Coherence_, Kleis Research, 2026. Available at https://kleis.io/papers/.

\[Atik2026b\] E. Atik, _Clifford Algebra from Kernel Geometry_, Kleis Research, 2026. Available at https://kleis.io/papers/.

\[Atik2026f\] E. Atik, _Connection Structure from Kernel Equivariance_, Kleis Research, 2026. Available at https://kleis.io/papers/.

\[Atik2026g\] E. Atik, _Projection-Selected Gauge Redundancy and Kernel Equivariance_, Kleis Research, 2026. Available at https://kleis.io/papers/.

\[Atik2026i\] E. Atik, _Adjacent Causal Riesz Sectors and Galactic Gravity in Projected Ontology Theory_, Kleis Research, 2026. Available at https://kleis.io/papers/.

\[Atik2026j\] E. Atik, _The Analytic Geometry of the Causal Riesz Hierarchy: Bernstein--Sato Singularities, Tube Boundary Values, and Petrovsky Cycles_, Kleis Research, 2026. Available at https://kleis.io/papers/.

\[Atik2026k\] E. Atik, _Kleis: A Knowledge Production Substrate_, 2026. https://kleis.io.

\[Riesz1949\] M. Riesz, _L'intégrale de Riemann--Liouville et le problème de Cauchy_, Acta Math. *81* (1949) 1--223. DOI: 10.1007/BF02395016.

\[Connes1997\] A. H. Chamseddine and A. Connes, _The Spectral Action Principle_, Commun. Math. Phys. *186* (1997) 731--750.

\[Connes2010\] A. H. Chamseddine and A. Connes, _Noncommutative Geometry as a Framework for Unification_, Fortschr. Phys. *58* (2010) 553--600.

\[vanSuijlekom2015\] W. D. van Suijlekom, _Noncommutative Geometry and Particle Physics_, Springer, 2015.

\[MRW1990\] J. A. Minahan, P. Ramond, and R. C. Warner, _A Comment on Anomaly Cancellation in the Standard Model_, Phys. Rev. D *41* (1990) 715--716. DOI: 10.1103/PhysRevD.41.715.

\[Finster2006\] F. Finster, _The Principle of the Fermionic Projector_, AMS/IP Studies in Advanced Mathematics 35, 2006.

\[Finster2015\] F. Finster, _Causal Fermion Systems --- An Overview_, arXiv:1505.05075, 2015.

\[Utiyama1956\] R. Utiyama, _Invariant Theoretical Interpretation of Interaction_, Phys. Rev. *101* (1956) 1597--1607.

\[AbrahamMarsden\] R. Abraham and J. E. Marsden, _Foundations of Mechanics_, 2nd ed., Benjamin/Cummings, 1978.

\[Baptista2024\] J. Baptista, _Internal Symmetries in Kaluza--Klein Models_, JHEP *05* (2024) 178. arXiv:2306.01049.

\[BailinLove\] D. Bailin and A. Love, _Kaluza--Klein Theories_, Rep. Prog. Phys. *50* (1987) 1087--1170.

\[CDF\] L. Castellani, R. D'Auria, and P. Fré, _Supergravity and Superstrings: A Geometric Perspective_, World Scientific, 1991.







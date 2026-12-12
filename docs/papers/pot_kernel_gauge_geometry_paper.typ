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
  #text(size: 17pt, weight: "bold")[Connection Structure from Kernel Equivariance]
  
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
      #text(size: 10pt)[We derive connection and curvature structure from the equivariance requirements of a bundle-valued convolution operator, without assuming a Lagrangian, gauge group, or covariant derivative. Starting from the Lorentzian Riesz convolution family $K_alpha$, we classify its symmetry commutant into kernel invariance, operator commutation, operator covariance, and causal-sector exchange. Lifting the kernel to a trivial vector bundle $E = M times V$ via $K_(alpha,E) = K_alpha times.o I_V$, we show that every constant fiber automorphism commutes with $K_(alpha,E)$. Localizing the internal symmetry $U arrow.r U(x)$ breaks equivariance: the commutator $[U(x), K_(alpha,E)]$ is nonzero. We prove that among multiplicative fiber completions $K^M f(x) = integral R_alpha(x-y) M(x,y) f(y) d y$ of the bare kernel, local equivariance $K^(M')(U f) = U K^M f$ for all sections $f$ is _equivalent_ to the transformation law $M'(x,y) = U(x) M(x,y) U(y)^(-1)$, subject to nondegeneracy of the scalar kernel. The first jet of $M(x,x+epsilon)$ then transforms as $B'_mu = U B_mu U^(-1) - (partial_mu U) U^(-1)$, which is the connection transformation law, derived rather than assumed. Path-dependent transport around an infinitesimal loop yields a curvature coefficient $C_(mu nu) = partial_mu B_nu - partial_nu B_mu + [B_mu, B_nu]$ transforming in the adjoint representation. All algebraic steps are independently machine-verified (39 Z3-checked examples across six companion files). No Yang--Mills action, structure group, or dynamics is assumed or derived; the result is purely kinematical.]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* connection, curvature, kernel equivariance, Riesz potential, convolution operator, gauge geometry, parallel transport, Wilson line, commutant, vector bundle]

#v(1em)


= Introduction

In the standard formulation of gauge theory, connection structure enters through the Lagrangian. One starts with a globally invariant theory, promotes the constant group parameters to spacetime-dependent functions $U arrow.r U(x)$, observes that the action is no longer invariant, and introduces a compensating gauge field $A_mu$ whose transformation law restores local invariance. This route, due to Utiyama (1956), derives the connection's transformation law from the _Lagrangian_ invariance requirement.

An independent tradition studies integral operators on vector bundles. In the Schwinger--DeWitt heat-kernel expansion, the kernel of a Laplace-type operator $L = nabla^* nabla + V$ on a metric vector bundle takes values in $"Hom"(V_y, V_x)$ and contains parallel transport as its leading coefficient. Here the connection is part of the _input_ data: the operator $L$ is defined using a metric connection $nabla$, and the parallel transport in the kernel is a consequence.

A third body of work, originating with Wilson (1974) and developed extensively in the nonlocal gauge theory and parton distribution literature, uses Wilson lines to make bilocal operators gauge-invariant. When fields at separated spacetime points appear in a nonlocal interaction, the endpoint phase mismatch under local gauge transformation is compensated by a path-ordered exponential of the gauge field. This construction likewise assumes a connection exists.

The present paper reverses the arrow of implication. We begin with a bare convolution kernel---specifically the Lorentzian Riesz potential $K_alpha$---that carries no internal connection structure. We lift it to a trivial vector bundle and ask what happens when a global internal symmetry is made local. The bare kernel loses equivariance, and we prove that _restoring_ it uniquely fixes the transformation law of any multiplicative fiber completion. That transformation law turns out to be the standard parallel-transport law; its first jet transforms as a connection; its path-dependent loop transport yields curvature.

The derivation chain is:

#align(center)[
$ K_alpha times.o I_V #h(6pt) arrow.r^("K-INT") #h(6pt) "Aut"(V) subset C_("op") #h(6pt) arrow.r^(U arrow.r U(x)) #h(6pt) Delta_K eq.not 0 #h(6pt) arrow.r^("K-NEC") #h(6pt) M' = U_x M U_y^(-1) #h(6pt) arrow.r^("K-INF") #h(6pt) B'_mu #h(6pt) arrow.r^("K-CURV") #h(6pt) C_(mu nu) $
]

Each arrow is an independently verified algebraic theorem. The external analytic inputs are: properties of Riesz distributions (homogeneity, Lorentz invariance, $square$-recursion), the identification of integral kernels from operator equality via nondegeneracy, and the infinitesimal loop expansion from four-edge transport. These are explicitly documented and separated from what Kleis/Z3 verifies.

No Yang--Mills action, preferred structure group, coupling constant, or field equation is assumed or derived. The result is that the _form_ of gauge geometry---connection transformation law and curvature structure---emerges from the equivariance requirements of a nonlocal kernel operator.

= Symmetry Anatomy of the Riesz Kernel

The Lorentzian Riesz family $R_alpha^(plus.minus)$ consists of distributions supported on the forward ($+$) and backward ($-$) light cones, characterized by a complex parameter $alpha$ and satisfying the homogeneity relation $R_alpha(lambda x) = lambda^(alpha - n) R_alpha(x)$ and the $square$-recursion $square R_(alpha+2) = R_alpha$.

The convolution operators $K_alpha f = R_alpha * f$ act on test functions (or sections) and inherit symmetry properties from the distributions, but the passage from kernel to operator introduces nontrivial modifications. We identify three distinct levels of symmetry for a transformation $U$:

#enum(
  [_Kernel invariance_: $U dot.c R_alpha = R_alpha$, meaning $U$ leaves the distribution itself fixed.],
  [_Operator commutation_: $U K_alpha = K_alpha U$, meaning $U$ commutes with the convolution operator.],
  [_Operator covariance_: $U K_alpha = c(U, alpha) K_alpha U$ for a scalar weight $c$.]
)

We write $C_("ker")(R_alpha)$, $C_("op")(K_alpha)$, and $N_("op")(K_alpha)$ for the corresponding commutant and normalizer.

*Dilations* illustrate the distinction sharply. The Riesz distribution $R_alpha$ is homogeneous of degree $alpha - n$, so dilations act on it with weight $lambda^(alpha - n)$. But the convolution operator $K_alpha$ transforms with weight $lambda^alpha$ after a change of variables in the integral (the volume element contributes $lambda^n$). In particular, $alpha = n$ does _not_ give strict dilation commutation at the operator level---only at the kernel level when $alpha = n$.

*The orthochronous Poincar\u{00E9} group* $O^+(1,3) lt.tri RR^4$ lies in $C_("op")(K_alpha^(plus.minus))$ for all $alpha$. This includes spatial parity $P : (t, bold(x)) arrow.bar (t, -bold(x))$, which preserves the causal cone ($t^2 - |bold(x)|^2$ and the sign of $t$ are both unchanged). The proper orthochronous subgroup $"SO"^+(1,3)$ is contained in $O^+(1,3)$ but does not exhaust the strict commutant.

*Time reversal* $T : (t, bold(x)) arrow.bar (-t, bold(x))$ is the genuine causal-sector exchanger: $T K_alpha^+ = K_alpha^- T$.

*The $square$-recursion* propagates symmetry: if $[U, square] = 0$ and $[U, K_alpha] = 0$, then $square [U, K_(alpha+2)] = 0$, so that $[U, K_(alpha+2)]$ is a homogeneous wave---an element of $ker square$. This does not in general vanish without additional support or regularity hypotheses.

All of these statements are verified in `pot_kernel_symmetry.kleis` (14 Z3-checked examples).

= Bundle Lift and Global Internal Symmetry

Consider a trivial rank-$N$ vector bundle $E = M times V$ over Minkowski space. The scalar Riesz kernel lifts componentwise:

$ K_(alpha, E) = K_alpha times.o I_V, $

acting on sections $f in Gamma(E)$ as $(K_(alpha,E) f)(x) = integral R_alpha(x-y) f(y) d y$ with the integral applied to each fiber component independently.

A constant internal transformation $U_("int") = I_M times.o rho(g)$, where $rho(g) in "Aut"(V)$, acts on sections by pointwise fiber multiplication. The fundamental commutation theorem is:

*Theorem (K-INT-2).* _Every constant fiber automorphism commutes with the lifted kernel:_
$ [I times.o rho(g), #h(3pt) K_alpha times.o I] = 0 quad "for all" #h(3pt) rho(g) in "Aut"(V). $

_Proof._ $(I times.o rho)(K_alpha times.o I) = K_alpha times.o rho = (K_alpha times.o I)(I times.o rho)$. $square.filled$

The structural conclusion is:
$ C_("op")(K_(alpha,E)) supset.eq C_("op")(K_alpha) times "Aut"(V). $

On a trivial bundle with componentwise kernel, the kernel has _no preference_ for any particular subgroup of $"Aut"(V)$. Every constant fiber automorphism is equally preserved. If $U(1)$, $"SU"(2)$, $"SU"(3)$ etc. are ever to emerge, they cannot come merely from the scalar kernel tensored with an internal vector space.

External symmetries of $K_alpha$ also lift: if $U_("ext") in C_("op")(K_alpha)$, then $U_("ext") times.o I in C_("op")(K_(alpha,E))$.

These results are verified in `pot_kernel_internal_symmetry.kleis` (4 Z3-checked examples).

= Localization and the Equivariance Defect

Now make the internal symmetry position-dependent: $rho(g) arrow.r rho(g(x))$. The local fiber automorphism $U(x)$ acts on a section $f$ pointwise: $(U f)(x) = U(x) f(x)$.

The bare lifted kernel is no longer equivariant. The defect is:

$ Delta_K[U] f(x) = U(x)(K_(alpha,E) f)(x) - (K_(alpha,E)(U f))(x) = integral R_alpha(x-y) [U(x) - U(y)] f(y) d y. $

The integrand is proportional to the _difference_ $U(x) - U(y)$, which vanishes when $U$ is constant and is first-order in $partial U$ when $U$ varies slowly. The failure is inherently two-point: the convolution operator evaluates $f$ at $y$ but must deliver a result in the fiber at $x$, and localization means the fiber action at these two points disagrees.

The bare completion $M(x,y) = I$ gives $M'(x,y) = U(x) U(y)^(-1)$, which is the identity if and only if $U(x) = U(y)$ for all $x, y$---that is, $U$ is constant.

*Theorem (K-NEC-4).* _The bare kernel is equivariance-compatible with a local internal transformation if and only if the transformation is constant._

This makes the subsequent construction of a nontrivial completion _necessary_, not optional: bare kernel plus local symmetry are algebraically incompatible.

= The Two-Point Transporter

To restore equivariance, modify the kernel by inserting a two-point fiber object $M(x,y) in "Hom"(V_y, V_x)$:

$ (K^M f)(x) = integral R_alpha(x-y) M(x,y) f(y) d y. $

Under a local transformation $U(x)$, the completion becomes $M'(x,y)$ and we demand local equivariance:
$ K^(M')(U f) = U K^M f quad "for all sections" f. $

Expanding both sides:
$ integral R_alpha(x-y) M'(x,y) U(y) f(y) d y = U(x) integral R_alpha(x-y) M(x,y) f(y) d y. $

Since $f$ is arbitrary and $R_alpha(x-y)$ is nondegenerate (has nonempty support in a neighborhood of $x$), the integrands must agree pointwise:
$ M'(x,y) U(y) = U(x) M(x,y). $

Right-multiplying by $U(y)^(-1)$:

*Theorem (Local Kernel Equivariance Theorem, K-LOC/NEC).* _For a nondegenerate scalar kernel and multiplicative fiber completion, local equivariance for all sections is equivalent to the transformation law_
$ M'(x,y) = U(x) M(x,y) U(y)^(-1). $

The sufficiency direction (K-LOC-1) verifies that this law cancels the endpoint mismatch. The necessity direction (K-NEC-1) shows it is the _only_ transformation law compatible with equivariance. K-NEC-2 further establishes that while different completions $M$ may exist (corresponding to different connections or paths), the _transformation law_ is unique.

The algebraic consistency conditions follow:
#enum(
  [$M(x,x) = I$ (diagonal), gauge-covariant (K-LOC-2)],
  [$M(x,y) M(y,x) = I$ (inversion), gauge-covariant (K-LOC-3)],
  [$M(x,z) = M(x,y) M(y,z)$ (composition), gauge-covariant (K-LOC-4)]
)

The composition law holds for endpoint-only transport; path-dependent transport is addressed in Section 7.

These results are verified in `pot_kernel_local_equivariance.kleis` (6 examples) and `pot_kernel_transport_necessity.kleis` (5 examples).

= Connection from the First Jet

Expand the transporter at first order in a displacement $epsilon$:

$ M(x, x+epsilon) = I + epsilon^mu B_mu(x) + O(epsilon^2), $

where $B_mu(x) in "End"(V)$ is the first-order coefficient, named neutrally (not $A_mu$).

Applying the transformation law $M' = U(x) M U(y)^(-1)$ at first order requires the jets of $U(x+epsilon)^(-1) = U^(-1) - epsilon^mu U^(-1) (partial_mu U) U^(-1) + O(epsilon^2)$. The triple product $(U, 0) dot.c (I, B) dot.c (U^(-1), -U^(-1)(partial U)U^(-1))$ at first order gives:

*Theorem (K-INF-1).* _The first jet of a locally equivariant kernel transporter transforms as_
$ B'_mu = U B_mu U^(-1) - (partial_mu U) U^(-1). $

This is the connection transformation law.

Two consistency checks land exactly where they should:
- _Constant $U$_ ($partial U = 0$): $B'_mu = U B_mu U^(-1)$ (adjoint action, consistent with the global commutant).
- _Flat transporter_ ($B = 0$): $B'_mu = -(partial_mu U) U^(-1)$ (pure gauge, consistent with the bare-kernel defect).

The derivation uses only the transporter gauge law and the Leibniz rule for first-order jets. No Yang--Mills theory, Lagrangian, specific gauge group, or covariant derivative is assumed.

The identification of $B_mu$ with $minus.plus A_mu$ in a specific sign convention is a consequence of matching to standard gauge theory, not an input.

These results are verified in `pot_kernel_infinitesimal_transport.kleis` (4 Z3-checked examples).

= Curvature from Path-Dependent Transport

The composition law $M(x,z) = M(x,y) M(y,z)$ from Section 5 assumes endpoint-only transport: the result depends only on endpoints, not on the path taken. This corresponds to flat transport.

For path-labelled transport $M_gamma(x,y)$, composition holds for path concatenation $M_(gamma_2 compose gamma_1) = M_(gamma_2) dot.c M_(gamma_1)$, but $M_(gamma_1)(x,y) eq.not M_(gamma_2)(x,y)$ for different paths $gamma_1, gamma_2$ in general.

*Infinitesimal loop transport.* Transport around an infinitesimal rectangle in the $mu nu$-plane, computed by expanding four edge transporters through second order (external calculus), gives:

$ M_(square_(mu nu)) = I + epsilon^mu epsilon^nu C_(mu nu)(x) + O(epsilon^3), $

where the curvature coefficient is:

*Definition.* $C_(mu nu) = partial_mu B_nu - partial_nu B_mu + [B_mu, B_nu].$

*Theorem (K-CURV-2).* _The curvature transforms homogeneously:_
$ C'_(mu nu) = U C_(mu nu) U^(-1). $

_The inhomogeneous derivative term in the connection law cancels in the curvature._

This exhibits the structural progression:
$ underbrace(M, "bi-local covariance") quad arrow.r quad underbrace(B_mu, "connection law") quad arrow.r quad underbrace(C_(mu nu), "adjoint curvature law"). $

*Theorem (K-CURV-3).* _Endpoint-only composition implies trivial loop holonomy (flatness)._ The converse---flatness implies path-independence---requires regularity and topological hypotheses not established here.

*Abelian specialization (K-CURV-4).* When $[B_mu, B_nu] = 0$, the curvature reduces to the exterior derivative $C_(mu nu) = partial_mu B_nu - partial_nu B_mu$. The commutator term is the sole distinction between abelian and non-abelian curvature, arising from the fiber endomorphism algebra without naming Maxwell or Yang--Mills.

These results are verified in `pot_kernel_curvature.kleis` (6 Z3-checked examples).

= Relation to Prior Work

Four traditions are relevant.

*Riesz / invariant distributions.* Riesz (1949) introduced the distributions $R_alpha^(plus.minus)$; Kolk--Varadarajan (1992) studied the $frak(s l)(2)$-module structure of Lorentz-invariant distributions, relevant to our $square$-recursion. The symmetry anatomy and commutant classification at the convolution-operator level (Section 2) do not appear in this form in the existing literature.

*Utiyama (1956).* Utiyama replaced constant group parameters by spacetime-dependent functions in a Lagrangian, observed the failure of invariance, and determined the compensating field's transformation law. Our construction follows the same logical sequence---global symmetry, localization, failure, compensation---but starts from a nonlocal convolution operator rather than a Lagrangian density.

*Wilson lines and nonlocal gauge theory.* The transformation law $M'(x,y) = U(x) M(x,y) U(y)^(-1)$ is standard for Wilson lines (Wilson 1974, Mandelstam 1962). The observation that bilocal operators require such a transporter for gauge invariance is well established in the nonlocal field theory and parton distribution literature. Jordan (1930s) already recognized that charged operators in QED require nonlocal dressing. We do not claim novelty for the transformation law itself.

*Schwinger--DeWitt heat kernel.* The heat kernel $U(t; x, y)$ for a Laplace-type operator on a vector bundle takes values in $"Hom"(V_y, V_x)$ and has parallel transport as its leading Schwinger--DeWitt coefficient. This is the closest mathematical precedent for a two-point fiber-valued integral kernel. The difference is the direction of implication: in the heat-kernel tradition, a connection is given and the kernel acquires transport; here, the bare kernel starts with no connection, and equivariance _forces_ the transport structure.

#align(center)[
  #table(
    columns: (auto, auto),
    stroke: 0.5pt,
    align: (left, left),
    [*Heat-kernel route*], [$nabla arrow.r.long W(x,y) arrow.r.long K_nabla(x,y)$],
    [*Utiyama route*], [$cal(L)_("global") arrow.r.long U(x) arrow.r.long A_mu$],
    [*Our route*], [$K_alpha times.o I arrow.r.long [U(x), K] eq.not 0 arrow.r.long M'=U_x M U_y^(-1) arrow.r.long B_mu$],
  )
]

The novelty claim is narrow: _connection structure arises as the unique equivariance-restoring completion of a bare bundle-valued convolution operator_. Individual ingredients---the transformation law, the connection emergence from its first jet, curvature from loop transport---are standard differential geometry. The ordered derivation from the Riesz commutant through the localization defect to the connection does not appear in prior work known to us.

The gauge-equivariant convolution literature (Cohen--Welling 2016, de Haan--Cohen--Weiler 2021) constructs equivariant neural-network convolutions on manifolds by assuming gauge transport. Our derivation proceeds in the opposite direction, showing that transport is _forced_ by equivariance rather than assumed as a design principle.

= Discussion

The 39 verified claims establish a kinematical result: the _form_ of gauge geometry---connection transformation law and curvature structure---emerges from the equivariance requirements of a nonlocal kernel operator. Several important questions remain open.

*The gauge group is unconstrained.* The trivial lift $K_alpha times.o I_V$ admits all of $"Aut"(V)$ as a symmetry. The connection and curvature structure apply to any internal group; nothing in the derivation selects $U(1)$, $"SU"(2)$, $"SU"(3)$, or even compactness. If specific gauge groups are to emerge from kernel structure, additional constraints beyond equivariance are needed.

*No dynamics.* We derive the transformation laws of $B_mu$ and $C_(mu nu)$ but not an action, field equation, or propagator. The passage from kinematical gauge geometry to dynamical gauge theory---from $C_(mu nu)$ to $"tr" C_(mu nu) C^(mu nu)$ or any other action---requires additional structure that the present framework does not supply.

*The composition axiom and flatness.* The endpoint-only composition law $M(x,z) = M(x,y)M(y,z)$ implies flat transport (K-CURV-3). We establish this implication but not the full converse, which requires regularity and topology hypotheses. On non-simply-connected spaces, flat connections can have nontrivial holonomy.

*The homogeneous-wave ambiguity.* The $square$-recursion propagation theorem (K-SYM-REC-partial) shows that $square [U, K_(alpha+2)] = 0$, placing the commutator defect in $ker square$. This does not imply $[U, K_(alpha+2)] = 0$ without a support or regularity argument. The precise characterization of this ambiguity is a research question.

*Division of labor.* The paper explicitly separates what is verified algebraically by Kleis/Z3 from what is supplied as external analytic input: Riesz distribution properties (homogeneity, Lorentz invariance, $square$-recursion), the identification of integral kernels from operator equality via nondegeneracy, and the infinitesimal loop expansion. The Z3 verification confirms the algebraic consequences of these inputs.

*Methodological remark.* The result illustrates a general pattern: start with a concrete operator family (Riesz convolutions), classify its symmetry commutant, and study how localization of that symmetry constrains the operator's structure. The connection emerged not from an abstract principle but from a specific computation. Whether this pattern extends to other kernel families (heat kernels, Hadamard parametrices, Schwartz kernels of pseudodifferential operators) is an open question.

= Conclusion

We have shown that transporter covariance and connection transformation structure are forced by local equivariance of a bundle-valued Riesz convolution operator; path-dependent transport then carries the corresponding curvature structure:

#align(center)[
$ K_alpha times.o I #h(5pt) arrow.r^("K-INT") #h(5pt) "Aut"(V) subset C_("op") #h(5pt) arrow.r^(U(x)) #h(5pt) Delta_K eq.not 0 #h(5pt) arrow.r^("K-NEC") #h(5pt) M'=U_x M U_y^(-1) #h(5pt) arrow.r^("K-INF") #h(5pt) B'_mu #h(5pt) arrow.r^("K-CURV") #h(5pt) C_(mu nu). $
]

The central theorem is:

#quote[_Local equivariance of a multiplicative fiber completion of a nondegenerate scalar convolution kernel is equivalent to the completion transforming as $M'(x,y)=U(x)M(x,y)U(y)^(-1)$._]

The first jet of this transformation law is the connection transformation law; path-dependent loop transport carries the corresponding curvature structure. No Lagrangian, gauge group, covariant derivative, or dynamics was assumed.

The strongest comparison is with the Schwinger--DeWitt heat-kernel tradition, where a given connection produces transport inside the kernel. Our construction reverses the arrow: a bare kernel with no connection, combined with the demand of local equivariance, produces the transport structure from which a connection can be extracted. The two approaches meet in the middle at $M(x,y) in "Hom"(V_y, V_x)$.

= References

#set text(size: 9pt)

+ R. Utiyama, _Invariant theoretical interpretation of interaction_, Phys. Rev. *101* (1956) 1597--1607.

+ K.G. Wilson, _Confinement of quarks_, Phys. Rev. D *10* (1974) 2445--2459.

+ B.S. DeWitt, _Dynamical Theory of Groups and Fields_, Gordon and Breach, 1965.

+ I.G. Avramidi, _Heat Kernel and Quantum Gravity_, Lecture Notes in Physics, Springer, 2000.

+ A.O. Barvinsky and G.A. Vilkovisky, _The generalized Schwinger--DeWitt technique in gauge theories and quantum gravity_, Phys. Rep. *119* (1985) 1--74.

+ M. Riesz, _L'int\u{00E9}grale de Riemann--Liouville et le probl\u{00E8}me de Cauchy_, Acta Math. *81* (1949) 1--222.

+ J.A.C. Kolk and V.S. Varadarajan, _Riesz distributions_, Math. Scand. *68* (1991) 273--291.

+ J. Audretsch and K. L\u{00E4}mmerzahl, _A new constructive axiomatic scheme for the geometry of space-time_, in: Majer and Schmidt (eds.), Semantical Aspects of Spacetime Theories, 1994.

+ T.S. Cohen, M. Weiler, B. Kicanaoglu, M. Welling, _Gauge equivariant convolutional networks and the icosahedral CNN_, ICML 2019.

+ P. de Haan, T.S. Cohen, M. Weiler, _Coordinate independent convolutional networks_, 2021, arXiv:2106.06020.

+ S. Mandelstam, _Quantum electrodynamics without potentials_, Ann. Phys. *19* (1962) 1--24.

+ V.P. Gusynin, _Covariant expansion of the heat kernel_, in: Methods of Functional Analysis and Topology, 2001.

+ E. Atik, _Scalar Self-Adjointness from Projection Coherence_, Kleis Research, 2026.

+ E. Atik, _Clifford Algebra from Kernel Geometry_, Kleis Research, 2026.








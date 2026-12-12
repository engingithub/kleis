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
  #text(size: 17pt, weight: "bold")[Projective Metric Reconstruction from Coherent Kernel Families]
  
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
      #text(size: 10pt)[The preceding papers in this series established that a projection kernel on a smooth manifold determines a Lorentzian conformal class $[g]_K$ from its projective singular directions. This paper addresses the residual calibration problem: selecting a metric representative from the conformal class. We prove that a classically Weyl-invariant coherent kernel family, at one loop on a compact four-manifold whose Paneitz operator has trivial kernel, determines the metric up to a single global positive rescaling. The proof proceeds through three independent results. First, a conformal scale $sigma in Gamma(E^+[1])$ selects a metric representative $g_sigma = sigma^(-2) tilde(g)$, with the selection being injective on positive scales (Theorem 1). Second, a common-sign semidefinite kernel lemma: if $s dot H_A >= 0$ with $ker H_A = bb(R) dot 1$ and $s dot H_B >= 0$ with $1 in ker H_B$, then $ker(H_A + H_B) = bb(R) dot 1$ (Theorem 2). Third, the Barvinsky--Wachowski decomposition of the one-loop effective action into anomalous and Weyl-invariant parts implies that the conformal-mode Hessian is entirely determined by the anomaly, giving $H_F = H_A prop -a dot Delta_4$ where $a > 0$ is the type-A anomaly coefficient and $Delta_4$ is the Paneitz operator. On backgrounds where $ker Delta_4 = bb(R) dot 1$, the full Hessian has one-dimensional kernel: precisely the global Weyl orbit (Theorem 3, PROJ-1A). The surviving $bb(R)_+$ is not unresolved local geometry but dimensional calibration --- choosing a unit of length. The trilogy therefore terminates at a precise conceptual boundary: individual kernels determine conformal shape; coherent families determine relative scale; one global $bb(R)_+$ calibration remains. All results are formalized with 20 Z3-verified examples; dependency graph and epistemic boundaries are explicitly recorded.]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* projected ontology, metric reconstruction, conformal scale, Paneitz operator, Weyl anomaly, kernel family, conformal mode, effective action, formal verification, Z3]

#v(1em)


= Introduction: The Calibration Problem

=== From conformal class to metric

The preceding papers in this series established a reconstruction chain from projection kernels to conformal geometry. Paper 1 [Atik2026a] identified a common characteristic signature across physically distinct production kernels: $C_("QED") = C_("GR") = C_("CG")$. Paper 2 [Atik2026b] proved that a projection kernel on a smooth manifold determines a Lorentzian conformal class $[g]_K$ whenever its projective singular directions satisfy algebraic saturation, Witt index one, and smooth variation. Those three conditions were shown to be irredundant.

Paper 2 also identified the precise boundary of individual-kernel geometry. Two distinct enrichments branch from the conformal class: directed propagation (requiring orientation data $O(K)$) and metric calibration (requiring family-level information $S(F)$). The present paper resolves the second branch.

The question is:

#align(center)[_What collective structure of a coherent physical kernel family selects a metric representative $g in [g]$?_]

=== What the answer turns out to be

The answer is not the one originally anticipated. We initially sought a family-generated mechanism that selects a unique metric $g_F$ from the conformal class --- that is, a construction $F arrow.r g_F$ with no residual ambiguity. The investigation instead reveals that the intrinsic output of a coherent kernel family is a _projective metric_:

$ F arrow.r [sigma_F]_(bb(R)_+) arrow.r [g_F]_(bb(R)_+), $

where $[sigma_F]_(bb(R)_+) = {c sigma_F : c > 0}$ and $[g_F]_(bb(R)_+) = {c^2 g_F : c > 0}$.

The family determines all local conformal variation --- the enormous $C^infinity_+(M)$ freedom of local Weyl rescaling is reduced to a single global $bb(R)_+$ orbit. What survives is dimensional calibration: the choice of a unit of length. One experimental measurement then converts the entire relational solution into conventional units.

=== Two projectivizations

This result extends a structural motif already present in Paper 2. Paper 2 projectivized the covector: the characteristic singular direction $xi_x in T^*_x M without 0$ was replaced by its projective equivalence class $[xi_x] in P(T^*_x M)$, removing local covector magnitude. Paper 3 projectivizes the scale: the conformal scale $sigma_F in Gamma(E^+[1])$ is replaced by its $bb(R)_+$-orbit $[sigma_F]$, removing global dimensional normalization.

At both levels, what is quotiented out is unphysical magnitude; what survives is relational structure.

$ "Paper 2":& quad q_x &arrow.r [q_x] quad &"(projectivize local covector magnitude)" \
  "Paper 3":& quad sigma_F &arrow.r [sigma_F]_(bb(R)_+) quad &"(projectivize global dimensional scale)" $

=== Structure of the paper

Section 2 establishes the mathematical setting: conformal scales as positive sections of a density bundle, and the map from scale to metric representative. Section 3 states and proves the semidefinite kernel lemma, a sign-independent result about the kernels of sums of operators. Section 4 explains the Barvinsky--Wachowski decomposition of the one-loop effective action and its consequence that $H_B = 0$ for classically Weyl-invariant families; it also discusses the $gamma = 0$ scheme choice. Section 5 states the projective metric reconstruction theorem (PROJ-1A), which is the paper's central physical result. Section 6 gives full epistemic accounting. Section 7 discusses the conceptual content and identifies open extensions.

= Conformal Scale Geometry

This section establishes the mathematical infrastructure for metric calibration. All results here are standard conformal geometry, independent of quantum field theory.

=== Conformal scales

Let $(M, [tilde(g)])$ be a smooth manifold equipped with a conformal class of Riemannian (or Lorentzian) metrics. A _conformal scale_ is a positive section

$ sigma in Gamma(E^+[1]), $

where $E^+[1]$ denotes the bundle of positive conformal densities of weight $+1$. Under a Weyl rescaling $tilde(g) arrow.r Omega^2 tilde(g)$, a scale of weight $+1$ transforms as $sigma arrow.r Omega sigma$.

=== Scale-metric reconstruction

A conformal scale $sigma$ selects a metric representative from the conformal class via

$ g_sigma := sigma^(-2) tilde(g). $

This map is the _scale-metric reconstruction_. It is well-defined: $g_sigma$ is independent of the choice of representative $tilde(g)$ within $[tilde(g)]$, because replacing $tilde(g)$ by $Omega^2 tilde(g)$ and simultaneously replacing $sigma$ by $Omega sigma$ gives $(Omega sigma)^(-2)(Omega^2 tilde(g)) = sigma^(-2) tilde(g) = g_sigma$. This invariance is formalized as result SCL-1 in the companion theory file.

=== Injectivity

If $sigma_1$ and $sigma_2$ are positive conformal scales with $g_(sigma_1) = g_(sigma_2)$, then $sigma_1^(-2) tilde(g) = sigma_2^(-2) tilde(g)$, hence $sigma_1 = sigma_2$ pointwise. Conformal scale selection is therefore _injective_ on positive scales: equal metrics imply equal scales (SCL-4). In the reverse direction, distinct positive scales give distinct metric representatives (SCL-3).

=== The family-level problem

Paper 2 established that an individual kernel $K$ determines a conformal class $[g]_K$ but not a specific metric representative. Selecting $g$ requires a scale $sigma$ not available from any single kernel. The family-coherence formalism introduces a coherent family $F = {K_i}$ of physical kernels and asks whether the collective quantum structure of $F$ determines a scale.

The results of Sections 3--5 will show that the family determines a scale _projectively_: not a specific $sigma_F$, but an equivalence class $[sigma_F]_(bb(R)_+) = {c sigma_F : c > 0}$. The $bb(R)_+$-orbit removes only a single global positive constant --- the dimensional normalization. All local variation of $sigma$ is fixed by the family's quantum dynamics.

= The Semidefinite Kernel Lemma

This section states and proves a result about self-adjoint operators on a Hilbert space. It is pure mathematics, independent of quantum field theory, conformal geometry, or any physical model.

=== Statement

#align(center)[#box(stroke: 0.5pt, inset: 12pt, radius: 4pt, width: 85%)[
*Lemma (common-sign kernel intersection).* Let $H_A$, $H_B$ be self-adjoint operators on $L^2(M)$ and let $s in {+1, -1}$. Suppose:

(i) $s dot H_A >= 0$ with $ker H_A = bb(R) dot 1$,

(ii) $s dot H_B >= 0$ with $1 in ker H_B$.

Then $ker(H_A + H_B) = bb(R) dot 1$.
]]

=== Proof

Let $u in ker(H_A + H_B)$. Then $chevron.l u, (H_A + H_B) u chevron.r = 0$. Multiply by $s$:

$ s chevron.l u, H_A u chevron.r + s chevron.l u, H_B u chevron.r = 0. $

By hypotheses (i) and (ii), each summand is nonnegative. A sum of nonnegative reals vanishes only if each summand vanishes:

$ chevron.l u, H_A u chevron.r = 0 quad "and" quad chevron.l u, H_B u chevron.r = 0. $

Therefore $u in ker H_A inter ker H_B$. By (i), $ker H_A = bb(R) dot 1$, so $u in bb(R) dot 1$.

Conversely, $1 in ker H_A$ by (i) and $1 in ker H_B$ by (ii), so $1 in ker(H_A + H_B)$.

Therefore $ker(H_A + H_B) = bb(R) dot 1$.  $square$

=== Remarks

The case $s = +1$ covers positive-semidefinite operators. The case $s = -1$ covers negative-semidefinite operators, which is the physically relevant case (Section 4).

Condition (ii) requires only semidefiniteness of $H_B$ with the same sign as $H_A$, and $1 in ker H_B$. It does _not_ require strict definiteness of $H_B$ on $"span"{1}^perp$. The operator $H_A$ already supplies the spectral gap there. In particular, $H_B = 0$ satisfies condition (ii) trivially.

= Weyl Anomaly and the Conformal-Mode Hessian

=== The conformal anomaly

In a classically Weyl-invariant quantum field theory (conformal scalars, massless fermions, gauge vectors), the trace of the renormalized stress-energy tensor acquires a nonzero expectation value in curved spacetime:

$ chevron.l T^mu_mu chevron.r = a E_4 - c W^2 + gamma' square R, $

where $E_4$ is the Euler density, $W^2 = C_(mu nu alpha beta) C^(mu nu alpha beta)$ is the Weyl tensor squared, and $square R$ is a total-derivative term. The coefficients $a$ and $c$ are unambiguous: $a$ (the type-A coefficient) is positive for all unitary matter content. For free fields:

#align(center)[#table(
    columns: 3,
    [*Field*], [$a$], [$c$],
    [Real conformal scalar], [$1/(90(8 pi)^2)$], [$3/(90(8 pi)^2)$],
    [Weyl fermion], [$(11 slash 2)/(90(8 pi)^2)$], [$9/(90(8 pi)^2)$],
    [Gauge vector], [$62/(90(8 pi)^2)$], [$36/(90(8 pi)^2)$],
)]

The coefficient $gamma'$ of $square R$ is scheme-dependent: it can be shifted by adding a finite local $R^2$ counterterm to the effective action. This scheme dependence is standard [DeserDuffIsham1976] and reflects the fact that $square R$ is a trivial cocycle in the Weyl cohomology.

=== Effective action decomposition (Barvinsky--Wachowski)

Barvinsky and Wachowski [BW2023] prove, for the one-loop effective action of a classically Weyl-invariant theory in curved spacetime, the decomposition

$ Gamma_("ren")[g] = Gamma_A [g] + Gamma^("conf")[g], $

where $Gamma^("conf")$ is _exactly Weyl-invariant_: $g_(mu nu) (delta Gamma^("conf"))/(delta g_(mu nu)) = 0$. The anomalous part $Gamma_A$ generates the trace anomaly; the Weyl-invariant part $Gamma^("conf")$ is obtained by 'conformization' --- restricting the full effective action to the conformally invariant representative of the Weyl orbit.

The decomposition is exact at one loop. It is not an approximation, truncation, or perturbative expansion.

=== Why $H_B = 0$

The conformal-mode Hessian is the second functional derivative of $Gamma_("ren")$ with respect to the conformal factor $phi$, where $g_(mu nu) = e^(2 phi) hat(g)_(mu nu)$ for a fixed background $hat(g)$:

$ H_F := (delta^2 Gamma_("ren")))/(delta phi^2). $

Since $Gamma^("conf")$ is Weyl-invariant, its conformal-mode variation vanishes identically:

$ (delta)/(delta phi) Gamma^("conf")[e^(2 phi) hat(g)] = 0 quad "for all" phi(x). $

Therefore:

$ H_F = (delta^2 Gamma_A)/(delta phi^2) = H_A. $

The 'correction' Hessian is $H_B := H_F - H_A = 0$, identically, for any classically Weyl-invariant family in the one-loop domain.

This is the critical step: not that $H_B$ is small, or negligible, or bounded --- it vanishes exactly. The entire conformal-mode dynamics of the family is captured by the anomaly.

=== The anomaly Hessian and the Paneitz operator

In the Wess--Zumino form of the anomaly action [Riegert1984], the conformal factor $sigma$ enters through

$ Gamma_A supset (2 beta)/(16 pi^2) integral sqrt(macron(g)) space sigma macron(Delta)_4 sigma, $

where $Delta_4 = square^2 + 2 R^(mu nu) nabla_mu nabla_nu - 2/3 R square + 1/3 (nabla^mu R) nabla_mu$ is the Paneitz operator and $beta = -16 pi^2 a$ in the Barvinsky convention.

The conformal variation of the anomaly gives, using $delta_omega[sqrt(g) C^2] = 0$ (conformal invariance in four dimensions) and $delta_omega[sqrt(g) cal(E)_4] = 4 sqrt(g) Delta_4 omega$ [BW2023, Eq. 2.18]:

$ H_A = (4 beta)/(16 pi^2) Delta_4 + gamma"\text{-dependent terms}". $

=== The $gamma = 0$ scheme choice

The $square R$ coefficient $gamma'$ is scheme-dependent and can be set to zero by an appropriate choice of finite $R^2$ counterterm. We adopt this _trivial anomaly scheme_ ($gamma = 0$) throughout, in which:

$ H_A = (4 beta)/(16 pi^2) Delta_4 = -(a)/(pi^2) Delta_4. $

Since $a > 0$ for any non-trivial classically Weyl-invariant matter content, the anomaly Hessian is _negative-semidefinite_:

$ H_A = -(a)/(pi^2) Delta_4 <= 0. $

This is the well-known conformal factor problem: the conformal mode has a wrong-sign kinetic term. As we will see in Section 5, this does not affect the kernel.

We emphasize that $gamma = 0$ is stated as a domain hypothesis of the theorem, not as a claim about physics. Whether the kernel $ker H_F$ remains $bb(R) dot 1$ for all admissible finite $R^2$ scheme changes is left as an open proposition (Section 7).

= Projective Metric Reconstruction Theorem

=== The Paneitz constant-kernel class

#emph[Definition.] We say a compact four-dimensional Riemannian manifold $(M, hat(g))$ belongs to the _Paneitz constant-kernel class_ if the Paneitz operator $Delta_4$ on $(M, hat(g))$ satisfies

$ Delta_4 >= 0, quad ker Delta_4 = bb(R) dot 1 quad ("constants only"). $

This is a spectral property of the background geometry. Known sufficient conditions for membership include:

- Gursky [Gursky1999]: $R_(hat(g)) >= 0$ and $integral Q_(hat(g)) "dvol" >= 0$.
- Gursky--Viaclovsky [GV2003]: $R_(hat(g)) > 0$ and $k_(hat(g)) + 1/6 Y[hat(g)]^2 > 0$.
- Lai [Lai2014]: three-positive Ricci curvature.

Examples: $S^4$, $bb(C) P^2$, $S^2 times S^2$, and many connected sums.

=== Statement of the theorem

#align(center)[#box(stroke: 0.5pt, inset: 12pt, radius: 4pt, width: 90%)[
*Theorem (PROJ-1A: Projective Metric Reconstruction).* Let $F$ be a coherent physical kernel family on a compact four-manifold $(M, hat(g))$. Suppose:

+ $F$ is _classically Weyl-invariant_: its matter content consists of fields with classically Weyl-invariant action (conformal scalars, massless fermions, gauge vectors).
+ $F$ is in the _one-loop domain_: the effective action $Gamma_("ren")$ is computed at one loop (quantum matter on a classical gravitational background).
+ The Barvinsky--Wachowski decomposition holds: $Gamma_("ren") = Gamma_A + Gamma^("conf")$ with $delta_sigma Gamma^("conf") = 0$.
+ $(M, hat(g))$ belongs to the Paneitz constant-kernel class: $ker Delta_4 = bb(R) dot 1$.
+ The trivial anomaly scheme is adopted: $gamma = 0$.

Then $H_F = H_A prop -a dot Delta_4$ with $a > 0$, and

$ ker H_F = bb(R) dot 1. $
]]

=== Proof

By hypothesis (3), the conformal-mode Hessian decomposes as $H_F = H_A + H_B$ with $H_B = 0$ (Section 4). By hypothesis (5), $H_A = -(a slash pi^2) Delta_4$. By hypothesis (4), $Delta_4 >= 0$ with $ker Delta_4 = bb(R) dot 1$.

Therefore $H_F = -(a slash pi^2) Delta_4$ is negative-semidefinite with $ker H_F = ker Delta_4 = bb(R) dot 1$.

(Alternatively, apply the semidefinite kernel lemma of Section 3 with $s = -1$, $H_A = -(a slash pi^2) Delta_4$, and $H_B = 0$.)  $square$

=== Geometric conclusion

The one-dimensional kernel $ker H_F = bb(R) dot 1$ means the only conformal transformations preserving the effective action's stationarity conditions are _global constant rescalings_ $g_(mu nu) arrow.r c^2 g_(mu nu)$, $c in bb(R)_+$. All nonconstant local Weyl transformations are broken by the anomaly.

Therefore the family $F$ determines a _projective conformal scale_: an equivalence class $[sigma_F]_(bb(R)_+)$ rather than a specific $sigma_F$. The reconstruction is:

$ F arrow.r [sigma_F]_(bb(R)_+) arrow.r [g_F]_(bb(R)_+). $

The residual $bb(R)_+$ is dimensional calibration. After choosing one physical unit of length $ell_0$ (for example, one atomic transition wavelength):

$ ([g_F]_(bb(R)_+), ell_0) arrow.r g_F. $

This final step is metrology, not physics.

=== Physical domain

The theorem applies to any coherent family whose matter content consists of free, massless, classically Weyl-invariant fields on a compact four-manifold in the Paneitz constant-kernel class. This includes:

- Pure Yang--Mills theory (gauge vectors) with massless fermions.
- The Standard Model in its conformal (ultraviolet) limit, where all explicit mass parameters are taken to zero.
- Large-$N$ conformal field theories.
- Families of conformal higher-spin fields.

The domain is physically substantial: it contains the conformal limit of realistic particle physics on geometrically natural backgrounds.

= Epistemic Accounting

=== Verified results

The formal companion file #emph[theories/pot_metric_coherence.kleis] contains 20 Z3-verified results. All consistency checks pass.

#align(center)[#table(
    columns: 4,
    [*Label*], [*Result*], [*Type*], [*Status*],
    [SCL-1], [Scale invariance: $(Omega sigma)^(-2)(Omega^2 tilde(g)) = sigma^(-2) tilde(g)$], [Algebraic], [Verified],
    [SCL-2], [Scale-metric reconstruction: $([g], sigma) arrow.r g_sigma$], [Definition], [Verified],
    [SCL-3], [Equal scales give equal representatives], [Algebraic], [Verified],
    [SCL-4], [Positive injectivity: $g_(sigma_1) = g_(sigma_2) arrow.r.double sigma_1 = sigma_2$], [Theorem], [Verified],
    [COH-1], [Metric coherence $arrow.r.double$ conformal coherence], [Derived], [Verified],
    [COH-2], [Conformal coherence $arrow.r.double.not$ metric coherence], [Countermodel], [Verified],
    [COH-3], [Field diversity compatible with coherence], [Countermodel], [Verified],
    [COH-4], [Family scale + conformal class $arrow.r$ metric], [Axiomatized], [Verified],
    [COH-5], [Admissibility $arrow.r.double.not$ coherence], [Countermodel], [Verified],
    [CAND-1], [Individual mass fails family generation], [Countermodel], [Verified],
    [CAND-2], [Arbitrary RG scale fails uniqueness], [Countermodel], [Verified],
    [REL-CM-1], [$|S_F| = 0$: incompatible family], [Countermodel], [Verified],
    [REL-CM-2], [$|S_F| > 1$: under-determined (residual Weyl)], [Countermodel], [Verified],
    [REL-CM-3], [$|S_F| = 1$: metric-coherent (unique scale)], [Countermodel], [Verified],
    [ZERO-BL], [$ker H_A = "span"{1}$ (Paneitz constant-kernel class)], [Established], [Verified],
    [ZERO-1], [$H_("break") = 0 arrow.r$ residual $bb(R)_+$], [Countermodel], [Verified],
    [ZERO-2], [$H_("break") != 0$, external $arrow.r$ imported scale], [Countermodel], [Verified],
    [ZERO-3], [$H_("break") != 0$, family-generated $arrow.r$ POT closure], [Obligation], [Verified],
    [PROJ-1], [Semidefinite kernel lemma (sign-independent)], [Theorem], [Verified],
    [PROJ-1A], [One-loop Weyl-invariant realization], [Theorem], [Verified],
)]

=== Dependency structure

The central theorem PROJ-1A depends on:

- _External mathematics_ (not Z3-verified): the Barvinsky--Wachowski decomposition [BW2023]; the Paneitz constant-kernel theorem [Gursky1999, GV2003, Lai2014]; standard anomaly coefficients.
- _Internal mathematics_ (Z3-verified): the semidefinite kernel lemma (PROJ-1); the scale-metric reconstruction (SCL-1--4).

The Z3 verification confirms that the formal implications are correctly stated: if the five hypotheses (A1--A5) hold, then $ker H_F = bb(R) dot 1$ and the projective reconstruction follows. Z3 does not verify the quantum field theory or the Paneitz spectral results; those are grounded by the cited literature.

=== The zero-mode trichotomy

The theory file records three exhaustive cases for the source of scale:

- *ZERO-1*: No Weyl breaking ($H_("break") = 0$). The metric is determined only up to global rescaling. _This is the case realized by PROJ-1A._
- *ZERO-2*: External Weyl breaking (masses, external VEVs). The metric is fully determined, but the absolute scale is imported from outside the family, not generated by it.
- *ZERO-3*: Family-generated Weyl breaking. The absolute scale emerges from the family's own dynamics. _This remains an open obligation._

PROJ-1A realizes ZERO-1 on its stated domain. The residual $bb(R)_+$ is the unavoidable consequence of having no external dimensionful scale in a classically Weyl-invariant family. This is not an incompleteness of the reconstruction; it is the correct physical answer for this class of families.

= Discussion: Two Quotients and the Trilogy Result

=== The reconstruction chain

The three papers of this series compose into a single reconstruction chain:

#align(center)[#table(
    columns: 4,
    [*Paper*], [*Input*], [*Output*], [*What is determined*],
    [1], [Kernel $K$], [$C(K)$], [Characteristic signature],
    [2], [Signature $C(K)$], [$[g]_K$], [Conformal class],
    [3], [$([g]_K, F)$], [$[g_F]_(bb(R)_+)$], [Projective metric],
)]

Each stage extracts geometric structure from the kernel data by quotienting out unphysical degrees of freedom. The surviving structure at each level is relational, not absolute.

=== Two quotients, two levels

The trilogy involves two distinct quotient operations, operating at different geometric levels.

*Paper 2: local covector magnitude.* The characteristic singular direction at $x in M$ is a covector $xi_x in T^*_x M without 0$. Projectivization removes the local positive function $lambda(x)$ relating $xi_x$ and $lambda(x) xi_x$:

$ xi_x tilde lambda(x) xi_x, quad lambda(x) > 0, $

producing the projective singular direction $[xi_x] in P(T^*_x M)$. This quotient is _local_: a separate positive factor is removed at each point. The surviving data is the projective cone field $P Sigma_K$, which determines the conformal class $[g]_K$.

*Paper 3: global dimensional scale.* After the anomaly has eliminated all nonconstant Weyl modes, the conformal scale $sigma_F$ is determined up to a single global constant $c in bb(R)_+$:

$ sigma_F tilde c sigma_F, quad c > 0. $

This quotient is _global_: a single positive number, the same at all points, is the residual freedom. It is dimensional calibration.

The progression from Paper 2 to Paper 3 is therefore a reduction of ambiguity:

#align(center)[#box(stroke: 0.5pt, inset: 12pt, radius: 4pt, width: 80%)[
$ underbrace([g]_K, "local" C^infinity_+(M) "freedom") arrow.r^("anomaly") underbrace([g_F]_(bb(R)_+), "global" bb(R)_+ "freedom") $
]]

The anomaly converts the infinite-dimensional group $C^infinity_+(M)$ of local Weyl rescalings to the one-dimensional group $bb(R)_+$ of global rescalings.

=== What the surviving $bb(R)_+$ means physically

The residual global rescaling $g_(mu nu) arrow.r c^2 g_(mu nu)$ changes the dimensional normalization of the metric --- the numerical value of lengths, areas, and curvature scalars in a given unit system --- without changing any dimensionless ratio. It is the transformation that relates 'measuring in meters' to 'measuring in feet.'

For a classically Weyl-invariant family with no external dimensionful parameters, no intrinsic mechanism can distinguish $c = 1$ from $c = 2$. Asking the theory to determine $c$ would be analogous to asking a theory of angles to determine whether a triangle has side length one meter. The request is not unanswered; it is meaningless within the theory's ontology.

One external measurement --- any single dimensionful observable --- calibrates the entire structure:

$ ([g_F]_(bb(R)_+), ell_0) arrow.r g_F, $

where $ell_0$ is one measured length. This is metrology, not physics.

=== Open extensions

Three directions extend PROJ-1A without weakening it:

*Scheme independence (SCH-?).* The theorem is stated in the $gamma = 0$ anomaly scheme. A finite $R^2$ counterterm shifts $gamma$ and adds lower-order terms to $H_A$ beyond the Paneitz operator. Whether $ker H_F$ remains $bb(R) dot 1$ across all admissible scheme changes is an open proposition. If established, the scheme restriction in hypothesis (5) can be removed.

*Higher loops.* The Barvinsky--Wachowski decomposition is proved at one loop. Whether $Gamma^("conf")$ acquires conformal-mode dependence at higher loops is a separate question. Wess--Zumino consistency constrains the form of anomalies at all orders but does not by itself imply that higher-loop contributions to the Weyl-invariant part are absent.

*Approach B (beyond Weyl invariance).* For families with explicit mass parameters or spontaneous symmetry breaking, $H_B != 0$. The semidefinite kernel lemma (Section 3) then becomes the operative tool: if $H_B$ has the same sign as $H_A$ and $1 in ker H_B$, the projective reconstruction survives. Establishing this for specific symmetry-breaking models (Ghilencea--Stueckelberg, Coleman--Weinberg, the Standard Model Higgs sector) is a model-by-model question, deferred to future work.

=== The trilogy result

The three-paper program terminates at a precise conceptual boundary:

#align(center)[#box(stroke: 0.5pt, inset: 12pt, radius: 4pt, width: 80%)[
Individual kernels determine conformal shape.

Coherent families determine relative scale.

One global $bb(R)_+$ calibration remains.
]]

=== Geometry as reconstructed structure

The three results of this series suggest a reversal of the usual explanatory order. In conventional field theory, geometric structure is supplied first: a metric $g_(mu nu)$ enters the action or kinetic operator, and propagators are subsequently constructed on that background:

$ (M, g) arrow.r cal(L)[g, Phi] arrow.r L arrow.r K = L^(-1). $

POT begins from the opposite end. Projection kernels are taken as primary, while structures conventionally supplied in advance are recovered as invariants of those kernels:

$ K arrow.r "WF"'(K) arrow.r P Sigma_K arrow.r [g]_K arrow.r^F [g_F]_(bb(R)_+). $

Paper 1 showed that physically relevant structure can survive changes of formulation at the kernel level. Paper 2 then identified the complete projective characteristic cone field $P Sigma_K$ as sufficient to reconstruct a Lorentzian conformal class $[g]_K$. The present paper adds the family level: under the hypotheses of the projective metric theorem, coherent kernel-family dynamics removes the local conformal freedom, leaving only a global positive rescaling.

This changes the ontological role of the metric tensor within POT. The tensor $g_(mu nu)$ is not part of the primitive data from which the kernel is constructed. Rather, tensorial geometry appears as a representation of relational structure already encoded in the kernel family. In this sense, POT is not fundamentally a tensor theory: tensors emerge as reconstructed descriptions of projection structure.

The two projectivizations encountered in the reconstruction make this particularly explicit. At the individual-kernel level, projectivization removes covector magnitude while preserving the characteristic directions that determine conformal shape. At the family level, the effective dynamics removes local Weyl freedom while leaving a single global $bb(R)_+$ normalization. What remains unfixed is therefore not local spacetime geometry but dimensional calibration.

This gives a concise interpretation of the trilogy's result:

#align(center)[#emph[Projection kernels determine geometry up to the choice of ruler.]]

The remaining 'ruler' is operational rather than geometric: fixing one dimensional calibration chooses conventional units for a geometry whose relational structure has already been determined. Thus the reconstruction does not place projection kernels in an independently specified geometry. Within its stated domain, it reverses that relation: geometry is reconstructed from projection kernels.

$ K arrow.r C(K) arrow.r [g]_K arrow.r^F [g_F]_(bb(R)_+) arrow.r^(ell_0) g_F. $

The first three arrows are physics. The last is metrology.



#heading(numbering: none)[References]
#set text(size: 9pt)
#par(hanging-indent: 1.5em)[\[Atik2026a\] Atik, E. Emergent Conformal Geometry from Projection Kernels: A Projected Ontology Account of QED and Gravitation. Kleis Research (2026).]

#par(hanging-indent: 1.5em)[\[Atik2026b\] Atik, E. Conformal Reconstruction from Projection Kernels: Minimal Microlocal Signatures for Emergent Lorentzian Geometry. Kleis Research (2026).]

#par(hanging-indent: 1.5em)[\[BW2023\] Barvinsky, A. O. and Wachowski, W. Notes on conformal anomaly, nonlocal effective action, and the metamorphosis of the running scale. Phys. Rev. D 108, 045014 (2023). arXiv:2306.03780.]

#par(hanging-indent: 1.5em)[\[Gursky1999\] Gursky, M. J. The principal eigenvalue of a conformally invariant differential operator, with an application to semilinear elliptic PDE. Commun. Math. Phys. 207, 131--143 (1999).]

#par(hanging-indent: 1.5em)[\[GV2003\] Gursky, M. J. and Viaclovsky, J. A. A fully nonlinear equation on four-manifolds with positive scalar curvature. J. Differential Geom. 63, 131--154 (2003). arXiv:math/0301350.]

#par(hanging-indent: 1.5em)[\[Lai2014\] Lai, Y. A remark on the nonnegativity of the Paneitz operator. Proc. Amer. Math. Soc. 143, 4893--4900 (2015).]

#par(hanging-indent: 1.5em)[\[Riegert1984\] Riegert, R. J. A non-local action for the trace anomaly. Phys. Lett. B 134, 56--60 (1984).]

#par(hanging-indent: 1.5em)[\[DeserDuffIsham1976\] Deser, S., Duff, M. J. and Isham, C. J. Non-local conformal anomalies. Nucl. Phys. B 111, 45--55 (1976).]

#par(hanging-indent: 1.5em)[\[Kleis\] Atik, E. Kleis: A Verification Platform for Mathematical Knowledge Production. https://kleis.io (2025).]



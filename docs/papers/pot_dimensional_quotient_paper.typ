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
  #text(size: 17pt, weight: "bold")[The Dimensional Quotient of a Projected Physical Universe]
  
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
      #text(size: 10pt)[The POT geometry trilogy established that a coherent kernel family determines a Lorentzian metric up to a global positive rescaling $bb(R)_+$. This note investigates the nature of that residual freedom. We observe that the same $bb(R)_+$ action that rescales the metric simultaneously rescales all dimensionful physical quantities --- masses, temperatures, Newton's constant, the cosmological constant --- while leaving dimensionless couplings invariant. We prove a structural theorem: if $bb(R)_+$ acts globally on the complete projected physical configuration $P_F$, then any internal measurement (a map depending only on relations between components of $P_F$) factors through the orbit space $P_F slash bb(R)_+$. An internal observer cannot distinguish representatives of the dimensional orbit using apparatus belonging to that orbit. We test this claim adversarially across 19 physical observables spanning Maxwell theory, massive particles, atomic clocks, QED, QCD, gravitational dynamics, black hole thermodynamics, and cosmology, with 10 wrong-formula countermodels demonstrating the weight system is discriminating. All correct observables have total $bb(R)_+$-weight zero; all incorrect formulas do not. The identification $bb(R)_+("metric reconstruction") = bb(R)_+("dimensional family")$ is nontrivial: the metric reconstruction could have left a metric-specific ambiguity unrelated to mass or temperature scaling. Instead, it is the same action. The trilogy's conclusion therefore upgrades from 'one global calibration remains' to: the remaining $bb(R)_+$ is the common dimensional quotient of the projected physical universe. Vacuum Maxwell theory, being conformally invariant, occupies the weight-zero sector and witnesses that fundamental physics can be formulated entirely at the conformal level. Massive sectors enrich the quotient with nonzero-weight relational scales without destroying it. Formal companion: theories/pot_dimensional_quotient.kleis (43 checked examples).]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* projected ontology, dimensional analysis, conformal invariance, scale quotient, Maxwell theory, measurement theory]

#v(1em)


= Introduction

=== The residual freedom

The POT geometry trilogy [Atik2026a, Atik2026b, Atik2026c] established a reconstruction chain from projection kernels to metric geometry:

$ K arrow.r "WF"'(K) arrow.r P Sigma_K arrow.r [g]_K arrow.r^F [g_F]_(bb(R)_+). $

The final output is a projective metric: a metric determined up to a single global positive rescaling $g_(mu nu) arrow.r c^2 g_(mu nu)$, $c in bb(R)_+$. Paper 3 described this residual $bb(R)_+$ as dimensional calibration --- 'the choice of ruler.'

This note asks a sharper question: _what is that residual $bb(R)_+$?_

Three progressively stronger interpretations are available:

+ *Missing calibration.* POT has failed to determine one number. The reconstruction is incomplete.
+ *Unit convention.* POT has exhausted the physical content. The $bb(R)_+$ is the arbitrary choice of dimensional units.
+ *Common dimensional quotient.* The $bb(R)_+$ that acts on the metric is the _same_ $bb(R)_+$ that acts on all dimensionful physical quantities. The entire projected physical universe lives in the orbit space of a single global dimensional scaling.

We present evidence for interpretation (3). The key observation is that the $bb(R)_+$ identified by metric reconstruction is not metric-specific. It extends coherently across masses, temperatures, gravitational and cosmological constants, while every operational observable descends to the quotient.

=== Maxwell and the arc of POT

An early POT paper [AtikEM] established that Maxwell's equations follow as theorems of a 4D Lorentzian manifold equipped with a closed 2-form: the electromagnetic kernel $K_("em") = d bar_(Omega^1)$ gives $F = d A$, and gauge equivalence $A tilde A + d chi$ is literal projective equivalence under that kernel. That construction required $g_(mu nu)$ as background data --- the metric determines causal structure and is needed to define the Hodge star $ast$.

The reconstruction trilogy subsequently attacked precisely that assumption. Papers 1--3 showed that the conformal geometry needed by electrodynamics can itself arise from coherent projection kernels:

$ {K_i} arrow.r P Sigma_F arrow.r [g]_F. $

In four dimensions, $ast$ acting on 2-forms is conformally invariant, so the relevant Maxwell structure is insensitive to the conformal representative within $[g]$. The old electrodynamics paper therefore required more geometric input than Maxwell itself actually needs: a full metric $g$, when the conformal class $[g]$ suffices.

The research program has consequently moved through three increasingly deep positions:

#figure(
  table(
    columns: 2,
    inset: 8pt,
    stroke: 0.5pt,
    [*Stage*], [*Logical architecture*],
    [Early POT], [$g$ given; $K_("em")$ projective],
    [Reconstruction trilogy], [$K$ prior; $[g]$ reconstructed],
    [Dimensional quotient], [$(g, "matter scales")$ may themselves form one projective physical object],
  ),
  kind: table,
  caption: [Three stages of the POT research program. At each stage, what was previously treated as primitive data becomes a derived or quotient structure.],
)

The present note investigates the third stage. Maxwell's characteristic equation $g^(mu nu) k_mu k_nu = 0$ witnesses the Lorentzian null cone directly. In POT language, the electromagnetic kernel participates in the family from which conformal geometry is reconstructed, and its dynamics saturates the reconstructed structure: it needs everything POT gives and nothing POT withholds. Maxwell is blind to the residual $bb(R)_+$.

The introduction of massive matter appears to break this picture: an electron has a Compton wavelength $lambda_C = 1 slash m_e$ that picks out a scale. But the question is whether this breaking is absolute or relational. If the family determines all dimensionless ratios ($m_e slash m_p$, $G m_e^2$, $Lambda slash m_e^2$, $dots$) without determining any individual dimensionful value, then massive sectors _enrich_ the quotient rather than _eliminating_ it.

=== Structure of this note

Section 2 defines the $bb(R)_+$-weight system and the quotient principle. Section 3 proves the structural theorem about internal measurements. Section 4 presents the adversarial validation across 19 observables and 10 wrong-formula countermodels. Section 5 discusses the identification with the trilogy's residual $bb(R)_+$ and its consequences.

= The Weight System

=== Global dimensional action

Let the complete projected physical configuration be

$ P_F = (g_(mu nu), m_1, dots, m_n, Lambda_("QCD"), G, Lambda, T_1, dots; alpha, y_1, dots). $

We define a global $bb(R)_+$-action by assigning each quantity a _dimensional weight_ $w$ such that, under $c in bb(R)_+$, the quantity transforms as $c^w$. In natural units ($planck = c_("light") = 1$), the assignments are:

#figure(
  table(
    columns: 3,
    inset: 8pt,
    stroke: 0.5pt,
    [*Quantity*], [*Weight*], [*Dimension*],
    [Metric $g_(mu nu)$ (through $d s^2$)], [$+2$], [$[L^2]$],
    [Length $ell$], [$+1$], [$[L]$],
    [Proper time $d tau$], [$+1$], [$[L]$],
    [Area $A$], [$+2$], [$[L^2]$],
    [Mass $m$], [$-1$], [$[L^(-1)]$],
    [Energy $E$], [$-1$], [$[L^(-1)]$],
    [Frequency $omega$], [$-1$], [$[L^(-1)]$],
    [Newton's constant $G$], [$+2$], [$[L^2]$],
    [Cosmological constant $Lambda$], [$-2$], [$[L^(-2)]$],
    [Curvature $R$], [$-2$], [$[L^(-2)]$],
    [Dimensionless couplings $alpha, y_i$], [$0$], [$[1]$],
  ),
  kind: table,
  caption: [Dimensional weight assignments in natural units ($planck = c_("light") = 1$). Under the global $bb(R)_+$-action $c$, each quantity transforms as $c^w$.],
)

The weights are additive under multiplication and subtractive under division. A product of quantities with weights $w_1, w_2$ has weight $w_1 + w_2$; a ratio has weight $w_1 - w_2$.

=== The quotient principle

#align(center)[#box(stroke: 0.5pt, inset: 12pt, radius: 4pt, width: 85%)[
*Principle (dimensional quotient).* An operationally measurable quantity has total $bb(R)_+$-weight zero.
]]

That is, operational observables are invariant under the simultaneous global transformation

$ g_(mu nu) arrow.r c^2 g_(mu nu), quad m_i arrow.r c^(-1) m_i, quad G arrow.r c^2 G, quad Lambda arrow.r c^(-2) Lambda, quad alpha arrow.r alpha, $

and the physical content of the projected family resides in the orbit space $P_F slash bb(R)_+$.

This is _not_ a restatement of dimensional analysis. Dimensional analysis says each quantity has some dimension. The quotient principle says something stronger: there exists _one_ global action under which _all_ sectors transform coherently and _all_ observables are simultaneously invariant. The nontrivial content is that the $bb(R)_+$ acting on geometry, the $bb(R)_+$ acting on masses, and the $bb(R)_+$ acting on gravitational/cosmological constants are the _same_ $bb(R)_+$.

=== Weight consistency

The weight assignments satisfy internal consistency conditions:

- Frequency = inverse length: $w(omega) = -w(ell)$.
- Energy = mass (natural units): $w(E) = w(m)$.
- Area = length squared: $w(A) = 2 w(ell)$.
- Curvature = inverse area: $w(R) = -w(A)$.
- $G$ and $Lambda$ are complementary: $w(G) + w(Lambda) = 0$.

These are not independent axioms; they follow from the dimensional assignments. But they serve as cross-checks that the weight system is self-consistent.

= Internal Measurements Factor Through the Quotient

=== Statement

#align(center)[#box(stroke: 0.5pt, inset: 12pt, radius: 4pt, width: 90%)[
*Theorem.* Let $P_F$ be the complete projected physical configuration and let $rho_c : P_F arrow.r P_F$ be the global $bb(R)_+$-action ($c > 0$). Suppose an operational measurement is a map

$ O : P_F arrow.r X $

whose outcome depends only on relations between components of $P_F$ (i.e., $O$ uses no external reference). Then $O$ factors through the orbit space:

$ O(rho_c (P_F)) = O(P_F) quad "for all" c > 0. $

Equivalently, there exists $overline(O) : P_F slash bb(R)_+ arrow.r X$ with $O = overline(O) compose pi$, where $pi : P_F arrow.r P_F slash bb(R)_+$ is the orbit projection.
]]

=== Proof

A measurement is a physical process: an interaction between a system $S$ and an apparatus $A$, both of which are parts of $P_F$. The measurement outcome is a function of the joint state $(S, A)$.

Since $bb(R)_+$ acts globally, it transforms $S$ and $A$ simultaneously:

$ rho_c(S, A) = (rho_c(S), rho_c(A)). $

The measurement outcome is a _comparison_ between $S$ and $A$: a count of oscillations, a ratio of lengths, a fraction of events. Mathematically, it is a function of the form

$ O(S, A) = f(s_1 slash a_1, s_2 slash a_2, dots), $

where $s_i$ and $a_i$ are dimensional quantities of the system and apparatus with _equal weights_. Each ratio $s_i slash a_i$ has weight zero, so $O$ is weight-zero.

More precisely: $rho_c$ multiplies each quantity by $c^(w_i)$. In any ratio of equal-weight quantities, the factors cancel: $c^w s slash (c^w a) = s slash a$.  $square$

=== Remarks

The theorem is elementary once the global action is granted. Its content is not mathematical depth but _physical interpretation_: an internal observer --- one whose clocks, rulers, and detectors belong to $P_F$ --- cannot detect the $bb(R)_+$ orbit in which the universe sits, because the observer's own reference standards transform with the universe.

This is analogous to the impossibility of detecting the absolute spatial position of the universe from within: the translation group acts on all spatial positions simultaneously, so no internal observable depends on the absolute position.

The analogy is precise:

#figure(
  table(
    columns: 3,
    inset: 8pt,
    stroke: 0.5pt,
    [*Redundancy*], [*Group*], [*Undetectable from within*],
    [Spatial position], [Translation $bb(R)^3$], [Absolute location],
    [Temporal origin], [Translation $bb(R)$], [Absolute epoch],
    [Orientation], [Rotation $"SO"(3)$], [Absolute direction],
    [Dimensional scale], [$bb(R)_+$], [Absolute unit of length],
  ),
  kind: table,
  caption: [Representational redundancies of physical description. The dimensional quotient extends this familiar list by one entry.],
)

The dimensional quotient adds $bb(R)_+$ to the familiar list of representational redundancies.

= Adversarial Validation

We test the quotient principle against 19 physical observables spanning the full adversarial sequence: Maxwell theory, massive particles, atomic clocks, QED scattering, decay rates, gravitational dynamics, black hole thermodynamics, and cosmology. For each positive test, we verify that nearby wrong formulas do _not_ have weight zero, demonstrating the weight system is discriminating.

=== Observables tested (weight 0)

#figure(
  table(
    columns: 3,
    inset: 8pt,
    stroke: 0.5pt,
    [*Observable*], [*Formula*], [*Weight computation*],
    [Particle action], [$m dot d s$], [$(-1) + (+1) = 0$],
    [Gravitational potential], [$G m slash r$], [$(+2) + (-1) + (-1) = 0$],
    [Black hole entropy], [$A slash G$], [$(+2) - (+2) = 0$],
    [QED event count], [$sigma dot n dot ell$], [$(+2) + (-3) + (+1) = 0$],
    [CC ratio], [$Lambda slash m^2$], [$(-2) - (-2) = 0$],
    [Gravitational coupling], [$G m^2$], [$(+2) + (-2) = 0$],
    [Bekenstein bound], [$E dot R$], [$(-1) + (+1) = 0$],
    [Curvature invariant], [$cal(R) dot ell^2$], [$(-2) + (+2) = 0$],
    [$G dot Lambda$], [$G dot Lambda$], [$(+2) + (-2) = 0$],
    [Branching ratio], [$Gamma_1 slash Gamma_2$], [$(-1) - (-1) = 0$],
    [Cross section $times$ luminosity], [$sigma dot cal(L)_("int")$], [$(+2) + (-2) = 0$],
    [Photon count (thermal)], [$n dot V$], [$(-3) + (+3) = 0$],
    [Temperature ratio (redshift)], [$T_1 slash T_2$], [$(-1) - (-1) = 0$],
    [RG beta function], [$mu dot d alpha slash d mu$], [$(-1) + (+1) = 0$],
    [Anomaly coefficient $a$], [$a$], [$0$],
    [Hawking relation], [$G dot M dot T_H$], [$(+2) + (-1) + (-1) = 0$],
    [Schwarzschild/Compton], [$G M^2$], [$(+2) + (-2) = 0$],
    [Hubble age], [$H dot t$], [$(-1) + (+1) = 0$],
    [S-matrix amplitude], [$cal(M)$], [$0$],
  ),
  kind: table,
  caption: [Nineteen physical observables tested against the quotient principle. All have total $bb(R)_+$-weight zero. The Hawking relation is the strongest test: it combines gravity, quantum mechanics, and thermodynamics in a single expression.],
)

The Hawking relation $G M T_H tilde 1$ is a particularly strong test: it involves gravity ($G$, weight $+2$), quantum mechanics ($M$, weight $-1$), and thermodynamics ($T_H$, weight $-1$) in a single expression, and the weights cancel nontrivially across three different sectors.

=== Wrong-formula countermodels (weight $!= 0$)

For each observable, we verify that plausible but incorrect formulas do not have weight zero:

#figure(
  table(
    columns: 3,
    inset: 8pt,
    stroke: 0.5pt,
    [*Wrong formula*], [*Weight*], [*Error*],
    [$m dot d s^2$], [$(-1) + (+2) = +1$], [Area not length],
    [$G m$ (no $1 slash r$)], [$(+2) + (-1) = +1$], [Missing distance],
    [$A dot G$ (product)], [$(+2) + (+2) = +4$], [Product not ratio],
    [$sigma dot n$ (no path)], [$(+2) + (-3) = -1$], [Missing path length],
    [$Lambda slash m$], [$(-2) - (-1) = -1$], [Linear not quadratic],
    [$G m$ (not $G m^2$)], [$(+2) + (-1) = +1$], [Missing mass factor],
    [$E dot R^2$], [$(-1) + (+2) = +1$], [Area not length],
    [$cal(R) dot ell$], [$(-2) + (+1) = -1$], [Length not area],
    [$T_H dot M$], [$(-1) + (-1) = -2$], [Missing $G$],
    [$H$ alone], [$-1$], [Rate not dimensionless],
  ),
  kind: table,
  caption: [Ten wrong-formula countermodels. Each is a plausible but incorrect physical combination that fails to have weight zero. The weight system discriminates between correct and incorrect formulas.],
)

These countermodels demonstrate that the weight system is doing real discriminatory work. It is not the case that 'any combination of physical quantities has weight zero.' The correct physical observable is a specific combination whose weight cancels; nearby wrong combinations fail.

=== Non-observable countermodels (weight $!= 0$)

Raw dimensionful quantities are not weight zero and hence not $bb(R)_+$-invariant:

- Proper time $d tau$: weight $+1$.
- Mass $m$: weight $-1$.
- Newton's constant $G$: weight $+2$.
- Cosmological constant $Lambda$: weight $-2$.

These can only enter observables through weight-cancelling combinations with other quantities.

= Discussion

=== The nontrivial identification

Paper 3 of the POT trilogy established that a coherent kernel family determines the metric up to $bb(R)_+$. That residual could, in principle, have been a metric-specific ambiguity --- a freedom to rescale $g_(mu nu)$ that has nothing to do with how masses or temperatures transform.

The present investigation shows that the metric $bb(R)_+$ admits a coherent extension across the tested physical sectors. The same $bb(R)_+$ that rescales $g_(mu nu) arrow.r c^2 g_(mu nu)$ simultaneously rescales $m arrow.r c^(-1) m$, $G arrow.r c^2 G$, $Lambda arrow.r c^(-2) Lambda$, while leaving all observables invariant. The identification

$ bb(R)_+("metric reconstruction") = bb(R)_+("dimensional family") $

is the central result. It upgrades the trilogy's conclusion from 'one global calibration remains' to:

#align(center)[#box(stroke: 0.5pt, inset: 12pt, radius: 4pt, width: 85%)[
_The remaining global $bb(R)_+$ is the common dimensional quotient of the projected physical universe._
]]

=== Matter enriches the quotient

Vacuum Maxwell theory is conformally invariant and occupies the weight-zero sector. It needs only $[g]$ and is entirely blind to the $bb(R)_+$ orbit.

Introducing massive matter does not destroy the quotient. An electron provides a Compton wavelength $lambda_C = 1 slash m_e$, but what is physically measurable is not $lambda_C$ itself (weight $+1$) but ratios such as $m_e ell$ (weight $0$) or $m_e slash m_p$ (weight $0$). The massive sector populates the orbit with nonzero-weight quantities whose _ratios_ are the physical content.

The complete physical object is therefore not a metric plus independently absolute masses. It is:

$ U_F = [g_(mu nu), m_1, dots, m_n, Lambda_("QCD"), G, Lambda, dots]_(bb(R)_+). $

Choosing one representative --- fixing $c$ --- simultaneously assigns numerical values to every dimensionful quantity. But no physical prediction depends on which representative is chosen.

=== Three successive projectivizations

The POT reconstruction exhibits a recurring structural motif: the physical content at each level is a quotient in which unphysical magnitude is removed while relational structure survives.

#figure(
  table(
    columns: 3,
    inset: 8pt,
    stroke: 0.5pt,
    [*Level*], [*Projectivization*], [*What is removed*],
    [Paper 2], [$q arrow.r [q]$], [Local covector magnitude],
    [Paper 3], [$sigma_F arrow.r [sigma_F]_(bb(R)_+)$], [Global metric normalization],
    [This note], [$(g, {s_i}) arrow.r [g, {s_i}]_(bb(R)_+)$], [Absolute dimensional unit],
  ),
  kind: table,
  caption: [Three successive projectivizations in the POT reconstruction. At each level, unphysical magnitude is removed while relational structure survives.],
)

At every level, what survives the quotient is relational. The characteristic cone determines shape but not magnitude. The conformal scale determines local variation but not global normalization. The dimensional system determines all ratios but not the unit.

=== What cannot be detected from within

The structural theorem of Section 3 gives this result an operational interpretation. An internal observer --- one whose measuring apparatus belongs to the projected physical universe --- cannot distinguish dimensional orbits. Detecting the 'absolute size' of the universe would require an external ruler that does not participate in the global $bb(R)_+$ transformation.

POT has no such external object. The observer, the electron, the cesium clock, the black hole, and the geometry against which their intervals are expressed all belong to $P_F$. Asking for the absolute representative of $[P_F]_(bb(R)_+)$ is analogous to asking for the absolute spatial position of the universe without specifying anything relative to which it is positioned.

#align(center)[#emph[The calibration is not an unresolved physical question. It may not be a physical question at all.]]

=== Two quotient symmetries

There is a structural parallel --- not an identity --- between the quotient investigated here and the gauge equivalence of the early electrodynamics paper [AtikEM]. In Maxwell theory, different vector potentials encode the same physical field strength:

$ A tilde A + d chi quad arrow.r.double quad F = d A "is physical"; A "is a representative." $

The dimensional quotient says that different dimensional representatives encode the same physical universe:

$ (g, {s_i}) tilde (c^2 g, {c^(-w_i) s_i}) quad arrow.r.double quad [P_F]_(bb(R)_+) "is physical"; (g, {s_i}) "is a representative." $

These are different mathematical quotients: the first quotients by a local gauge group acting on sections of a vector bundle; the second quotients by a global $bb(R)_+$ acting on dimensional magnitudes. They should never be identified. But both instantiate the same POT motif:

#align(center)[#emph[Physical significance attaches to invariant structure on the quotient, not to an arbitrary representative.]]

That motif appeared first in gauge equivalence, then in the projective characteristic cone $P Sigma_K$ (which discards covector magnitude), then in the conformal scale $[sigma_F]_(bb(R)_+)$ (which discards global metric normalization), and now in the full dimensional family $[P_F]_(bb(R)_+)$ (which discards the absolute unit). The idea that was originally visible in $A tilde A + d chi$ may extend to the dimensional representation of reconstructed spacetime itself.

=== Relation to the trilogy

This note does not modify the trilogy's theorems. Paper 3's PROJ-1A establishes $F_E arrow.r [g_(F,E)]_(bb(R)_+)$ on its stated compact Riemannian domain. The present investigation adds an interpretive layer: the residual $bb(R)_+$ is not an isolated defect of metric reconstruction but the common quotient symmetry of the entire projected physical description.

The trilogy's conclusion can therefore be restated:

#align(center)[#box(stroke: 0.5pt, inset: 12pt, radius: 4pt, width: 85%)[
The reconstructed geometry and the dimensional physical family share a common global $bb(R)_+$ quotient.

The remaining global $bb(R)_+$ is the freedom to name the unit.
]]



#heading(numbering: none)[References]
#set text(size: 9pt)
#par(hanging-indent: 1.5em)[\[AtikEM\] Atik, E. Electrodynamics as a Theorem of Projected Ontology. Kleis Research (2025).]

#par(hanging-indent: 1.5em)[\[Atik2026a\] Atik, E. Emergent Conformal Geometry from Projection Kernels: A Projected Ontology Account of QED and Gravitation. Kleis Research (2026).]

#par(hanging-indent: 1.5em)[\[Atik2026b\] Atik, E. Conformal Reconstruction from Projection Kernels: Minimal Microlocal Signatures for Emergent Lorentzian Geometry. Kleis Research (2026).]

#par(hanging-indent: 1.5em)[\[Atik2026c\] Atik, E. Projective Metric Reconstruction from Coherent Kernel Families. Kleis Research (2026).]

#par(hanging-indent: 1.5em)[\[Kleis\] Atik, E. Kleis: A Verification Platform for Mathematical Knowledge Production. https://kleis.io (2025).]



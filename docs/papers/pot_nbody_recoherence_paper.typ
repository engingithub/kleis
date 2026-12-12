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
  #text(size: 17pt, weight: "bold")[Collisionless Relaxation Under Adjacent Riesz Sectors: N-body Dynamics of the Composite $R_2^+ + R_3^+$ Potential]
  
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
      #text(size: 10pt)[In Projected Ontology Theory (POT), the gravitational pair interaction is $U(r) = -A\/r + B ln(r\/r_0)$, a linear combination of Newtonian ($R_2^+$) and galactic ($R_3^+$) Riesz sectors. The companion paper (Atik 2026) derived the multi-center mechanics algebraically and identified a central open question: what quasi-stationary or equilibrium state does a collisionless many-body system select under this composite interaction?

We address this through $N$-body simulation with a three-column control design: pure $R_2^+$ ($A\/r$ only), pure $R_3^+$ ($B ln r$ only), and the composite $R_2^+ + R_3^+$. Starting from isolated spherical systems at controlled virial ratios, we track energy and angular momentum distributions, density and velocity profiles, and an empirical estimator of the effective logarithmic strength $lambda_("eff")$. We test three competing hypotheses: (H1) the composite dynamics selects a quasi-stationary state compatible with BTFR scaling $M prop lambda_("eff")^2$; (H2) it selects a stable state with different mass scaling; (H3) no universal state exists and the outcome depends strongly on initial conditions. A scaling experiment over a mass sequence $M_1, ..., M_k$ directly tests whether BTFR-like scaling emerges dynamically from the microscopic law. A subsequent merger experiment collides two equilibrated composite systems to measure the transient coincident-source overshoot and post-merger relaxation.

[TODO: results]]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* N-body simulation, Riesz sectors, logarithmic potential, violent relaxation, quasi-stationary state, baryonic Tully-Fisher relation, collisionless dynamics, Projected Ontology Theory]

#v(1em)


= Introduction

=== Research question

What quasi-stationary or relaxed state is selected by a collisionless $N$-body system governed by
$
U(r) = -A / r + B ln(r \/ r_0) ?
$
Do the emergent large-scale observables --- density profile, velocity dispersion, rotation curve --- satisfy BTFR-like scaling $M prop v^4$ without imposing it?

=== Motivation

The companion paper (Atik 2026) developed the algebraic structure of multi-center dynamics under the POT gravitational kernel $K(r) = -A\/r + B ln(r\/r_0)$ and proved:
- Every circular orbit is stable (GI-14c).
- No finite-energy trajectory escapes to infinity for $B > 0$ globally (GI-14d).
- Coincident-source superposition gives an instantaneous field with $lambda_("coinc") = lambda_A + lambda_B$, but the post-merger equilibrium source strength depends on an unknown coherence functional $cal(C)[rho, "structure"]$.
- Violent relaxation (Lynden-Bell 1967) provides a candidate Hamiltonian mechanism for the transition $lambda_("coinc") arrow lambda_("eq")$, but no $N$-body simulation has been performed under the composite $R_2^+ + R_3^+$ force law.

Three existing literatures bound the problem:
+ *3D Newtonian merger dynamics* (Lynden-Bell 1967; Young et al.\ 2018): violent relaxation drives rapid ($tilde 1$ Gyr) energy redistribution followed by slow ($tilde 8$ Gyr) mixing toward a DARKexp-like state.
+ *MOND $N$-body* (Nipoti, Londrillo & Ciotti 2007--2008): changing the gravitational law materially changes violent relaxation timescales, phase mixing, and merger efficiency.
+ *2D logarithmic self-gravity* (Teles, Levin & Pakter 2010--2014): the logarithmic pair potential is self-confining, and the system relaxes to a quasi-stationary state (qSS) with core-halo structure rather than Maxwell-Boltzmann equilibrium. The qSS lifetime diverges as $tau_times tilde N \/ ln N$.

No study combines these: the composite $-A\/r + B ln r$ interaction in 3D is unexplored.

=== Competing hypotheses

We formulate the experiment around three mutually exclusive outcomes:
- *H1*: The composite dynamics selects a quasi-stationary state compatible with BTFR scaling ($lambda_("eff") prop sqrt(M)$). If so, the coherence functional $cal(C)$ may be a coarse-grained property of the qSS rather than an independently postulated object.
- *H2*: It selects a stable qSS with *different* mass scaling ($lambda_("eff") prop M$, or some other power). If so, the bare pair law is insufficient and the coherence functional requires additional physics.
- *H3*: No universal qSS exists; the outcome depends strongly on initial conditions. If so, POT requires either a selection principle or a more constrained initial-condition theory.

Any of the three outcomes is scientifically useful.

=== Domain of the experiment

An exact sectoral kernel need not be a globally complete physical kernel. The composite kernel $K_(23)(r) = -A\/r + B ln(r\/r_0)$ is treated here as the exact kernel of the active $R_2^+ + R_3^+$ sector combination, not as a globally complete gravitational interaction. The companion multi-center analysis establishes a separate large-distance consistency constraint: an isolated attractive logarithmic interaction cannot extend unchanged to arbitrarily large separation if finite-energy asymptotic scattering states are admitted (GI-14d). The present work does not attempt to determine that large-distance completion. Instead, it probes the interior dynamics of the $K_(23)$ regime and asks what collisionless statistical states are selected within its domain of applicability.

= Analytical Expectations Before Simulation

=== Virial theorem for the composite potential

For $N$ equal-mass particles with pairwise interaction $U_(i j)(r) = -A m^2\/r + B m^2 ln(r\/r_0)$, the scalar virial is
$
W = -sum_(i < j) bold(r)_(i j) dot nabla_(bold(r)_(i j)) U_(i j) = sum_(i < j) (A m^2 / r_(i j) - B m^2).
$
The Newtonian contribution depends on separations; the logarithmic contribution is a *constant per pair*:
$
W_("log") = -N(N-1) / 2 dot B m^2.
$
The virial equilibrium condition $2 K + W = 0$ becomes
$
2 K = -W_("Newton")) + N(N-1) / 2 dot B m^2.
$

=== Continuum-limit normalization

For fixed total mass $M = N m$, the total logarithmic virial scales as
$
W_("log") = -N(N-1) / 2 dot B dot (M \/ N)^2 = -B M^2 (N-1) / (2 N) arrow -B M^2 / 2 quad (N arrow infinity).
$
This converges provided $B$ is held fixed and $m = M\/N arrow 0$. The Kac-like prescription $B_("pair")) = B_0 \/ N$ used in some long-range interaction studies is *not* needed here because the logarithmic pair count already produces an extensive total via the $m^2 = M^2\/N^2$ factor.

This is a crucial sanity check: the continuum limit is well-defined with the physical normalization.

=== Predicted virial ratio

At virial equilibrium for the composite potential:
$
2 K = |W_("Newton"))| - B M^2 / 2.
$
If the logarithmic term is dominant at large radii (the galactic regime), it *reduces* the kinetic energy relative to pure Newtonian virial. This is consistent with the flat rotation curves: $v^2 = lambda = "const"$ rather than $v prop r^(-1\/2)$.

[TODO: derive the explicit virial equilibrium for an isothermal-sphere-like density profile under the composite potential. Check whether $rho prop 1\/r^2$ is a self-consistent equilibrium.]

=== Expected core-halo structure

The 2D logarithmic gravity literature (Teles et al.\ 2010, 2014) predicts that violent relaxation under a confining logarithmic potential produces core-halo quasi-stationary states through parametric resonances. In the composite 3D case, the small-$r$ Newtonian divergence adds a second energy scale. We expect the core to be Newtonian-dominated (cuspy or softened) and the halo to be logarithmic-dominated (extended, confining). Whether the transition radius between these regimes corresponds to the crossover $r_c = A\/B$ is a quantitative prediction testable in the simulation.

= Experimental Design

=== Three-column comparison

All three runs share identical initial conditions except the force law:

#figure(
  table(columns: 4, stroke: 0.5pt, inset: 6pt,
    table.header([*Column*], [*Potential*], [*Force $F(r)$*], [*Expected behavior*]),
    [$R_2^+$], [$-A\/r$], [$A\/r^2$], [Standard Newtonian: core collapse or equilibrium depending on virial ratio. Escapers possible.],
    [$R_3^+$], [$B ln(r\/r_0)$], [$B\/r$], [Self-confining. Core-halo qSS expected (cf.\ 2D log gravity). No escapers.],
    [$R_2^+ + R_3^+$], [$-A\/r + B ln(r\/r_0)$], [$A\/r^2 + B\/r$], [Novel. Newtonian core + logarithmic confinement. Crossover at $r_c = A\/B$.],
  ),
  caption: [Three-column control design. Same $N$, mass, density profile, virial ratio, random seed.],
  kind: table,
)

=== Initial conditions

- *Geometry*: Isolated spherical system. No rotation in the first pass.
- *Particles*: $N = 10^4$ equal-mass collisionless particles (convergence tests at $N = 10^3, 10^4, 10^5$).
- *Density profile*: Plummer sphere ($rho prop (1 + r^2\/a^2)^(-5\/2)$) or Hernquist profile.
- *Virial ratios*: $2K\/|W| in {0.1, 0.5, 1.0, 1.5}$ to trigger strong collapse, moderate collapse, equilibrium, and expansion.
- *Coupling*: Microscopic universality $q_i\/m_i = "const"$, so $B_(i j) = beta m_i m_j$ with $beta$ fixed.
- *$R_3^+$ cutoff*: Explicit truncation at $r_("max")$ (e.g., $100 r_c$, $1000 r_c$), with convergence test in cutoff scale.
- *Softening*: Plummer softening $epsilon$ at small $r$ for both Newtonian and logarithmic terms.

=== Force implementation

Pairwise force on particle $i$ from particle $j$:
$
bold(F)_(i j) = -(A m_i m_j / r_(i j)^2 + B m_i m_j / r_(i j)) hat(bold(r))_(i j)
$
for $r_(i j) < r_("max")$, with Plummer-softened $r_(i j) arrow sqrt(r_(i j)^2 + epsilon^2)$.

For $r_(i j) > r_("max"))$: pure Newtonian $-A m_i m_j \/ r_(i j)^2$ (the $R_3^+$ sector has terminated).

The superposition principle holds for the POT kernel, so tree-code force approximations remain valid. However, the $1\/r$ logarithmic force term decays more slowly than the Newtonian $1\/r^2$, so tree-opening criteria must be tightened or a hybrid tree-PM split used.

=== Convergence tests

#figure(
  table(columns: 3, stroke: 0.5pt, inset: 6pt,
    table.header([*Parameter*], [*Baseline*], [*Convergence range*]),
    [$N$], [$10^4$], [$10^3, 10^4, 10^5$],
    [$epsilon$ (softening)], [$0.01 r_c$], [$0.001, 0.01, 0.1$ in units of $r_c$],
    [$Delta t$ (timestep)], [adaptive], [CFL-like with $1\/r$ force],
    [$r_("max")$ ($R_3^+$ cutoff)], [$100 r_c$], [$10, 100, 1000$ in units of $r_c$],
  ),
  caption: [Convergence parameters.],
  kind: table,
)

= Observables

=== Phase-space distributions

- $N(E, t)$: energy distribution. Compare to Lynden-Bell, DARKexp, and Boltzmann predictions.
- $N(L, t)$: angular momentum distribution.
- $N(E, L, t)$: joint distribution --- tracks approach to ergodicity or broken ergodicity.

=== Spatial profiles

- $rho(r, t)$: density profile. Test for isothermal ($1\/r^2$), NFW-like, core-halo, or other structure.
- $v_c(r, t)$: circular velocity profile. Identify the flat region and extract $lambda_("eff")$.
- $sigma_r(r, t)$, $sigma_t(r, t)$: radial and tangential velocity dispersions.
- $beta(r, t) = 1 - sigma_t^2 \/ sigma_r^2$: anisotropy parameter.

=== Global quantities

- $Q_("vir")(t) = 2K(t) \/ |W(t)|$: virial ratio (using composite $W$). Convergence to the predicted analytical value is a sanity check.
- $lambda_("eff")(t)$: empirical logarithmic strength, defined from $v_c^2(r, t)$ in the flat region. This is the key observable for the BTFR test.
- Bound mass fraction $M_("bound")(t) \/ M$.
- Core radius $r_("core")(t)$: half-mass or King-model core.
- Halo radius $r_("halo")(t)$: 90% mass radius.
- Escaper fraction (relevant for $R_2^+$ column; should be zero for $R_3^+$ and composite if cutoff is large).

=== Diagnostics for qSS identification

- Persistent oscillations in $Q_("vir")(t)$, $rho(0, t)$, $lambda_("eff")(t)$: signature of incomplete violent relaxation.
- Core-halo decomposition: identify resonant particle populations.
- Ergodicity test: track whether $N(E, t)$ continues to evolve or freezes.
- Initial-condition dependence: run the same mass/energy but different random realizations and different virial ratios. If the qSS depends on initial conditions, H3 is supported.
- Emergent coherence scale: monitor whether the collective $R_3^+$ response develops a characteristic radius $R_c$ beyond which it weakens or disappears. If such a scale emerges dynamically from the many-body evolution, it would connect the interior problem (this paper) to the boundary problem (sector-selection theory) without external imposition.

= Mass Scaling Experiment

=== Design

Repeat the composite ($R_2^+ + R_3^+$) isolated-collapse experiment over a mass sequence:
$
M_1, M_2, ..., M_k
$
spanning at least two orders of magnitude, with the *same* microscopic coupling constants $A$ and $beta$ (so $B_(i j) = beta m_i m_j$).

For each $M_k$, evolve to the quasi-stationary state, extract $lambda_("eff")$ from the flat rotation curve, and plot $lambda_("eff")$ vs.\ $M$.

=== Predicted scalings

#figure(
  table(columns: 3, stroke: 0.5pt, inset: 6pt,
    table.header([*Hypothesis*], [*Predicted scaling*], [*Implication*]),
    [H1 (BTFR emerges)], [$lambda_("eff") prop M^(1\/2)$], [$cal(C)$ is a coarse-grained property of the qSS. Extraordinary result.],
    [H2 (different scaling)], [$lambda_("eff") prop M$ or other], [Bare pair law insufficient. $cal(C)$ needs additional physics.],
    [H3 (no universal scaling)], [Large scatter, IC-dependent], [Selection principle required.],
  ),
  caption: [Competing predictions for the mass scaling experiment.],
  kind: table,
)

=== Controls

- Fixed $A$, $beta$, softening, cutoff, $N\/M$ ratio.
- Vary only $M$ (and hence $m = M\/N$).
- Same virial ratio and density profile shape for all masses.
- Track whether the core-halo transition radius $r_c = A\/(beta M)$ (for $B_("eff")) = beta M$ in the continuum) scales correctly with mass.

= Merger Experiment

=== Prerequisites

Only after the isolated-relaxation problem is understood (Sections 3--5):
- The qSS or equilibrium has been characterized for the composite potential.
- The mass scaling has been measured.
- Convergence in $N$, softening, and cutoff has been established.

=== Setup

Initialize two equilibrated composite systems with masses $M_A$ and $M_B$ (initially $M_A = M_B$ for simplicity). Place them at separation $d_0 >> r_c$ with initial relative velocity $v_0$.

The companion paper (Atik 2026) predicts:
- At coincidence: $lambda_("coinc")) = lambda_A + lambda_B$ (instantaneous superposition).
- At BTFR equilibrium: $lambda_("eq")) = sqrt(lambda_A^2 + lambda_B^2)$.
- Overshoot factor: $f = (lambda_A + lambda_B)^2 \/ (lambda_A^2 + lambda_B^2)$, equal to 2 for identical progenitors.

=== Key measurements

- $lambda_("eff")(t)$: track through approach, coincidence, and post-merger. Does it pass through $lambda_("coinc"))$ and relax toward $lambda_("eq"))$?
- $N(E, t)$: compare progenitor distributions during mixing (cf.\ Young et al.\ 2018).
- Merger timescale: compare to Newtonian+DM and MOND (Nipoti et al.\ 2007).
- Remnant morphology: does the 3D composite qSS resemble the isolated-collapse qSS from Section 3?

=== Unequal-mass extension

Repeat with $M_A \/ M_B in {1, 3, 10}$ to test the general overshoot formula $f = (q+1)^2 \/ (q^2+1)$ and mass-ratio-dependent relaxation.

= Discussion

=== Relation to the coherence functional

If H1 obtains --- the composite dynamics produces $lambda_("eff")) prop sqrt(M)$ --- then the coherence functional $cal(C)[rho, "structure"]$ may not be an independently postulated object. It would instead be *defined* as the coarse-grained property of the quasi-stationary distribution produced by violent relaxation under the $R_2^+ + R_3^+$ Hamiltonian. That would be a substantial conceptual simplification.

If H2 obtains, the coherence functional requires physics beyond the bare pair law: perhaps gas dynamics, star formation feedback, or a non-trivial $q(M)$ at the microscopic level.

If H3 obtains, the theory needs a cosmological or formation-history-dependent selection principle for initial conditions.

=== Interior and boundary problems

The $K_(23)$ kernel generates two independent open problems:

#figure(
  table(columns: 3, stroke: 0.5pt, inset: 6pt,
    table.header([*Problem*], [*Question*], [*Method*]),
    [Interior], [What collective states does $K_(23)$ dynamically select?], [N-body simulation (this paper)],
    [Boundary], [What selects\/deactivates\/combines sectors outside the $K_(23)$ regime?], [Foundational sector theory (open)],
  ),
  caption: [Two independent unknowns generated by the $R_2^+ + R_3^+$ kernel.],
  kind: table,
)

The companion paper proved that $U_("eff")(r) arrow +infinity$ for global $B > 0$, forcing a finite $R_3^+$ domain (GI-14d). In the simulation, this appears as the explicit cutoff $r_("max"))$. A natural follow-up is to test sensitivity to $r_("max"))$: if the qSS properties depend strongly on the cutoff scale, that constrains the physical domain of $R_3^+$ observationally.

These problems need not ultimately be independent. If the many-body evolution develops a characteristic coherence scale beyond which the collective $R_3^+$ response weakens or disappears, part of the large-distance sector-selection problem may emerge from the interior dynamics itself. The simulations should therefore monitor for such a scale without imposing its emergence as an expected outcome.

=== Relation to 2D logarithmic gravity

The pure $R_3^+$ column connects directly to the Teles-Levin-Pakter literature on 2D self-gravitating systems. If our 3D pure-log run also produces core-halo qSS with broken ergodicity, that extends their results to three dimensions and establishes a bridge between long-range interaction statistical mechanics and galactic dynamics.

=== Computational considerations

The $1\/r$ logarithmic force decays more slowly than the Newtonian $1\/r^2$, so:
- Tree-opening criteria must be more conservative.
- Force truncation at $r_("max"))$ is physically motivated (GI-15) and computationally necessary.
- Energy conservation must be monitored carefully: the logarithmic contribution to total energy includes $sum_(i<j) B m_i m_j ln(r_(i j)\/r_0)$, which has different numerical sensitivity than Newtonian potential energy.



#heading(numbering: none)[References]
#set text(size: 9pt)
#par(hanging-indent: 1.5em)[\[atik2026gi\] Atik, E. (2026). Multi-Center Dynamics of Adjacent Causal Riesz Sectors. Preprint, Kleis Research.]

#par(hanging-indent: 1.5em)[\[lyndenbell1967\] Lynden-Bell, D. (1967). Statistical mechanics of violent relaxation in stellar systems. MNRAS, 136, 101.]

#par(hanging-indent: 1.5em)[\[young2018\] Young, L. M., Williams, L. L. R., & Hjorth, J. (2018). Dynamics of merging: post-merger mixing and relaxation of an Illustris galaxy. JCAP, 2018(02), 033.]

#par(hanging-indent: 1.5em)[\[nipoti2007\] Nipoti, C., Londrillo, P., & Ciotti, L. (2007). Galaxy merging in MOND. ApJ, 660, 256.]

#par(hanging-indent: 1.5em)[\[nipoti2008\] Nipoti, C., Ciotti, L., & Londrillo, P. (2008). N-body simulations in modified Newtonian dynamics. J. Phys. Conf. Ser., 174, 012029.]

#par(hanging-indent: 1.5em)[\[teles2010\] Teles, T. N., Levin, Y., Pakter, R., & Rizzato, F. B. (2010). Statistical mechanics of unbound two-dimensional self-gravitating systems. J. Stat. Mech., P05007.]

#par(hanging-indent: 1.5em)[\[levin2014\] Levin, Y., Pakter, R., Rizzato, F. B., Teles, T. N., & Benetti, F. P. C. (2014). Nonequilibrium statistical mechanics of systems with long-range interactions. Phys. Rep., 535, 1.]

#par(hanging-indent: 1.5em)[\[marcos2013\] Marcos, B., Gabrielli, A., & Joyce, M. (2013). Collisional relaxation of two-dimensional self-gravitating systems. Phys. Rev. E, 88, 032112.]

#par(hanging-indent: 1.5em)[\[brandao2012\] Brandao, C. S. S., & de Araujo, J. C. N. (2012). A recipe to probe alternative theories of gravitation via N-body numerical simulations. I. Spiral galaxies. ApJ, 750, 29.]

#par(hanging-indent: 1.5em)[\[mcgaugh2000\] McGaugh, S. S., et al. (2000). The baryonic Tully-Fisher relation. ApJL, 533, L99.]

#par(hanging-indent: 1.5em)[\[moura2008\] de Moura, L., & Bjorner, N. (2008). Z3: An efficient SMT solver. TACAS 2008.]



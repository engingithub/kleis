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
  #text(size: 17pt, weight: "bold")[The Riesz Sector Hierarchy: Critical Exponents and Long-Range Gravitational Structure]
  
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
      #text(size: 10pt)[The Euclidean Riesz kernel in three dimensions, $I_alpha (r) prop r^(alpha - 3)$, produces a hierarchy of gravitational potentials as $alpha$ ranges over consecutive integers. At $alpha = 2$ the kernel is Newtonian ($1\/r$). At the first critical exponent $alpha = 3$, the normalization has a pole; the finite part is a logarithm, $ln(r\/r_0)$. At $alpha = 4$ the potential is linear ($r$). At the second critical exponent $alpha = 5$, the Riesz recursion produces a static shadow $r^2 ln(r\/r_0) + beta r^2$ rather than a pure $r^2$, with a reference-scale covariance between $r_0$ and $beta$. The force laws from the first three sectors are $r^(-2)$, $r^(-1)$, and $r^0$; the $r^(-1)$ force gives constant circular velocity ($v_c^2 = B$) without inserting a logarithmic potential phenomenologically; the coupling $B$ itself remains empirical.

Assembling the three established sectors into a kernel,
$
Phi(r) = -A\/r + B ln(r\/r_0) - D r,
$
the force hierarchy covers Newtonian gravity ($r^(-2)$), flat galactic rotation ($r^(-1)$), and a constant-acceleration regime ($r^0$). The Newtonian coefficient $A = G M$ is standard. The galactic coefficient $B$ is determined by flat rotation curves and the baryonic Tully-Fisher relation. The constant-acceleration coefficient $D$ is not determined within this paper; numerical illustrations use an illustrative value giving $r_(3 4) = B\/D approx 1$ Mpc. The $R_5^+$ sector's physical coupling, sign, and long-range role are developed in a separate section.

Each regime has a characteristic transition scale: $r_(2 3) = A \/ B$ (Newtonian to galactic), $r_(3 4) = B \/ D$ (galactic to intergalactic). These scales are source-dependent through the coherence functional: compact sources (stars, planets) suppress higher sectors, while extended coherent configurations (galaxies) admit them. Under the assumption of universal $D$ and galaxy-sourced $R_4^+$, the model predicts mass-dependent outer-rotation decline ($a_4 \/ a_3 prop M^(-1\/2)$ at fixed radius). Conditional lensing projections (dependent on the unknown gravitational slip $eta_alpha$) and finite-cutoff corrections are derived as algebraic consequences of the phantom-density structure.

The algebraic skeleton --- covering transition identities, Poisson consistency, phantom densities, surface-density projections, and observational constraint formulae --- is machine-verified with Z3 via Kleis.]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* Riesz distributions, gravitational potential hierarchy, flat rotation curves, critical exponent, dark matter, modified gravity, baryonic Tully-Fisher relation, gravitational lensing, Projected Ontology Theory]

#v(1em)


= Introduction

Two regimes of gravitational phenomenology beyond Newtonian inverse-square gravity are observationally established at galactic and intergalactic scales: approximately flat rotation curves in disk galaxies beyond the visible disk, and a characteristic acceleration scale $a_0 approx 1.2 times 10^(-10)$ m/s${}^2$ separating Newtonian from non-Newtonian dynamics. Large-scale accelerated expansion, described by a cosmological constant $Lambda$, provides a third regime whose theoretical connection to the first two is not established. Each regime is conventionally addressed with independent theoretical machinery: Newtonian gravity, dark matter halos, MOND, and vacuum energy.

Logarithmic gravitational potentials and their connection to flat rotation have been studied in the fractional-Laplacian gravity literature (Giusti 2020, Varieschi 2018, Calcagni and Varieschi 2022). This paper contributes a distinct structural perspective: consecutive members of the causal Riesz operator family, indexed by integer $alpha$, produce a static-sector hierarchy whose critical members yield logarithmic potentials and whose even/odd pattern, transition identities, and projection algebra provide a unified organization of the first two regimes and their mathematical long-range continuation. The Riesz kernel
$
I_alpha (r) prop r^(alpha - 3)
$
evaluated at $alpha = 2, 3, 4$ gives potentials $r^(-1)$, $ln(r\/r_0)$, and $r$, with corresponding forces $r^(-2)$, $r^(-1)$, and $r^0$. The $alpha = 3$ member is exceptional: at this critical exponent, the normalization $C(alpha)$ has a pole and the finite part yields the logarithm rather than a constant potential. The resulting force $prop r^(-1)$ immediately gives constant circular velocity, making flat galactic rotation a structural consequence of the critical Riesz exponent rather than a fitted phenomenological term. At the second critical exponent $alpha = 5$, the same mechanism produces a static shadow $r^2 ln(r\/r_0) + beta r^2$ rather than a pure $r^2$; the mathematical structure and its physical interpretation are developed in Section 6.

The three-sector kernel
$
Phi(r) = -A\/r + B ln(r\/r_0) - D r
$
is governed by three coefficients: $A = G M$ from Newtonian physics, $B = v_("flat")^2$ from flat rotation curves, and $D$ (the constant-acceleration coefficient) which is not determined within the present analysis. The transition scales are algebraically determined: $r_(2 3) = A\/B$, $r_(3 4) = B\/D$. Numerical illustrations throughout use $D approx 45$ (km/s)${}^2$\/kpc, giving $r_(3 4) approx 1$ Mpc for a Milky-Way-scale galaxy; this value is illustrative and its observational determination is an open problem.

A crucial structural feature is that the sector coefficients need not be universal constants. While $D$ may be universal, $B$ is manifestly source-dependent: BTFR scaling gives $B prop sqrt(M)$ for galaxies, but solar-system constraints require extreme suppression of $B$ for compact objects. This is formalized through a coherence functional $cal(C)[rho]$ that determines which sectors are admissible for a given projected source. Sector boundaries belong to projected systems, not to absolute distance.

The paper is organized as follows. Section 2 derives the static Riesz sector hierarchy, with particular attention to the critical logarithmic sector $R_3^+$. Section 3 assembles the gravitational kernel and derives transition scales. Section 4 develops the projection and coherence framework. Section 5 presents galactic phenomenology. Section 6 derives the $R_5^+$ static shadow at the second critical exponent. Section 7 develops weak-lensing phenomenology. Section 8 presents mass-dependent predictions. Section 9 summarizes observational constraints and falsification conditions. Section 10 discusses limitations and open problems.

All algebraic identities are machine-verified with Z3 through the Kleis language. Appendix A provides a mapping between paper equations and verified propositions.

= Static Riesz Sector Hierarchy

=== The Riesz kernel in three dimensions

The Euclidean Riesz kernel in $n$ dimensions is defined by analytic continuation of the distribution
$
I_alpha (bold(x)) = (Gamma((n - alpha)\/2)) / (2^alpha pi^(n\/2) Gamma(alpha\/2)) dot r^(alpha - n),
$
where $r = |bold(x)|$ and $alpha$ is a complex parameter. Note that $Gamma((n - alpha)\/2)$ appears in the *numerator*: it is this factor that produces poles at $alpha = n, n + 2, dots$ For $n = 3$ and spherical symmetry, the radial dependence is
$
I_alpha (r) = C(alpha) dot r^(alpha - 3), quad C(alpha) = (Gamma((3 - alpha)\/2)) / (2^alpha pi^(3\/2) Gamma(alpha\/2)).
$
Evaluating at consecutive even integers:
$
alpha = 2: quad & I_2(r) prop r^(-1), \
alpha = 4: quad & I_4(r) prop r.
$
The cases $alpha = 3$ and $alpha = 5$ require separate treatment because $C(alpha)$ diverges (the numerator $Gamma((3 - alpha)\/2)$ has poles at $alpha = 3, 5, 7, dots$).

=== The first critical exponent $alpha = 3$

At $alpha = 3$, the numerator $Gamma((3 - alpha)\/2) = Gamma(0)$ has a simple pole, so $C(alpha)$ diverges while $r^(alpha - 3) = r^0 = 1$. To extract the finite radial dependence, set $alpha = 3 + epsilon$ and expand.

*Step 1 (power).* $r^epsilon = e^(epsilon ln(r\/r_0)) = 1 + epsilon ln(r\/r_0) + O(epsilon^2)$, where $r_0$ is an arbitrary reference scale.

*Step 2 (normalization).* Using $Gamma(-epsilon\/2) = -2\/epsilon - gamma_E + O(epsilon)$ and $2^3 pi^(3\/2) Gamma(3\/2) = 4 pi^2$:
$
C(3 + epsilon) = (Gamma(-epsilon\/2)) / (2^(3 + epsilon) pi^(3\/2) Gamma((3 + epsilon)\/2)) = (-2\/epsilon + O(1)) / (4 pi^2 + O(epsilon)) = (-1\/(2 pi^2)) dot 1\/epsilon + O(1).
$
Therefore $c_(-1) = -1\/(2 pi^2)$.

*Step 3 (product).* Multiplying:
$
C(3 + epsilon) r^epsilon = c_(-1)\/epsilon + c_(-1) ln(r\/r_0) + c_0 + O(epsilon).
$

*Step 4 (finite part).* Subtracting the $r$-independent divergent and constant terms:
$
op("FP")_(alpha = 3) I_alpha (r) = c_(-1) ln(r\/r_0) = -1\/(2 pi^2) ln(r\/r_0).
$
This is the Euclidean finite-part coefficient, consistent with $cal(F)^(-1)(|k|^(-3)) = -1\/(2 pi^2) ln(r\/r_0)$ under the Gel'fand--Shilov convention. The Lorentzian Riesz distribution $R_3^+$ has a distinct normalization: its static shadow is $R_3^+|_(omega = 0) = -1\/(2 pi) ln r$ (BGP convention). The ratio between Euclidean and Lorentzian normalizations is an additional factor that is traced through in the companion paper (Atik 2026a). In the present paper, all normalizations are absorbed into the physical coupling constant $B$:
$
Phi_3(r) = B ln(r\/r_0).
$
The reference scale $r_0$ is not a new physical parameter: changing $r_0 arrow.r r_0'$ adds $ln(r_0\/r_0')$ to the potential, a constant whose gradient vanishes [RS-4d].

=== Lorentzian-to-static bridge

The preceding derivation used the Euclidean Riesz kernel directly. For completeness, we record the Lorentzian route. The causal Riesz distribution $R_alpha^+$ on $(3+1)$-dimensional Minkowski spacetime (BGP convention) has Fourier representation $hat(R)_alpha^+(k) prop (k^2 + i epsilon)^(-alpha\/2)$ with $k^2 = omega^2 - bold(k)^2$. The static shadow is the $omega = 0$ restriction:
$
hat(R)_alpha^+|_(omega = 0) prop |bold(k)|^(-alpha).
$
Inverse spatial Fourier transform then yields the Euclidean Riesz potential. For the two cases of interest:
$
cal(F)^(-1)(|bold(k)|^(-2)) prop 1\/r quad (alpha = 2), quad quad quad cal(F)^(-1)(|bold(k)|^(-3)) = -1\/(2 pi^2) ln(r\/r_0) quad (alpha = 3).
$
The first is the standard Newtonian Green's function. The second is the Gel'fand--Shilov finite part at the critical exponent, with the BGP convention contributing an additional $pi$ to the Lorentzian normalization (see Atik 2026a for the explicit trace). In either case, the Lorentzian route and the direct Euclidean route yield the same static potential up to a normalization constant that is absorbed into $A$ or $B$.

=== Force and circular velocity

Differentiating the four potentials:

#figure(
  table(
    columns: (auto, auto, auto, auto),
    align: (center, center, center, center),
    [$alpha$], [Potential $Phi_alpha (r)$], [Force $a_alpha = -d Phi_alpha \/ d r$], [Structural role],
    [2], [$-A\/r$], [$-A\/r^2$], [Newtonian],
    [3], [$B ln(r\/r_0)$], [$-B\/r$], [First critical static shadow],
    [4], [$-D r$], [$+D$], [Linear potential],
    [5], [$kappa[r^2\/6 thin ln(r\/r_0) - 5r^2\/36]$], [$-kappa r[1\/3 thin ln(r\/r_0) - 1\/9]$], [Second critical static shadow],
  ),
  caption: [Riesz sector hierarchy. The potential at $alpha = 3$ is the finite part at the first critical exponent. At $alpha = 5$, a second pole produces $r^2 ln(r\/r_0)$ rather than pure $r^2$; the entries show the particular solution for fixed $r_0$. The reference-scale covariance $(r_0, beta)$ and its invariant are developed in Section 6. The cosmological interpretation of the $alpha = 5$ sector is not assumed here.]
) <tab:hierarchy>

The critical sector gives flat rotation structurally. For circular motion at radius $r$:
$
v_c^2 / r = |a_3| = B / r quad ==> quad v_c^2 = B = "const".
$
This is a consequence of the force law, not a fitted parameter [RS-4d3].

=== Spherical Laplacian and effective density

The spherical Laplacian $nabla^2 f = f'' + (2\/r) f'$ applied to each sector yields the Poisson-equation source that a Newtonian observer would infer [RS-4d4, RS-12a--c]:
$
nabla^2 (B ln r) &= B\/r^2 quad &&==> quad rho_(3,"eff") = B\/(4 pi G r^2), \
nabla^2 (-D r) &= -2D\/r quad &&==> quad rho_(4,"eff") = -D\/(2 pi G r).
$
The $R_3^+$ effective density is an isothermal sphere --- the standard dark-matter halo profile. The $R_4^+$ phantom density is negative and $prop 1\/r$, producing a net repulsive effect that grows with radius.

=== Growth-rate ordering

The logarithm is the unique monotone function at the boundary between decaying and growing power behaviors. The growth rates satisfy the strict ordering [RS-4d6]
$
d / (d r) (1\/r) < d / (d r) (ln r) < d / (d r) (r) quad "for" r > 1,
$
i.e., $-1\/r^2 < 1\/r < 1$. The logarithm grows slower than any positive power of $r$ (hence $R_4^+$ eventually dominates $R_3^+$ [RS-2a]) and faster than any negative power (hence $R_3^+$ eventually dominates $R_2^+$).



#figure(
  lq.diagram(
  width: 10cm,
  title: [$(x^epsilon - 1) slash epsilon arrow ln(x)$ at the Critical Exponent],
  xlabel: [$x = r slash r_0$],
  ylabel: [$(x^epsilon - 1) slash epsilon$],
  legend: (position: left + top),
  lq.plot(
    (0.100000, 0.200000, 0.300000, 0.400000, 0.500000, 0.600000, 0.700000, 0.800000, 0.900000, 1.000000, 1.100000, 1.200000, 1.300000, 1.400000, 1.500000, 1.600000, 1.700000, 1.800000, 1.900000, 2.000000, 2.100000, 2.200000, 2.300000, 2.400000, 2.500000, 2.600000, 2.700000, 2.800000, 2.900000, 3.000000, 3.100000, 3.200000, 3.300000, 3.400000, 3.500000, 3.600000, 3.700000, 3.800000, 3.900000, 4.000000, 4.100000, 4.200000, 4.300000, 4.400000, 4.500000, 4.600000, 4.700000, 4.800000, 4.900000, 5.000000, 5.100000, 5.200000, 5.300000, 5.400000, 5.500000, 5.600000, 5.700000, 5.800000, 5.900000, 6.000000, 6.100000, 6.200000, 6.300000, 6.400000, 6.500000, 6.600000, 6.700000, 6.800000, 6.900000, 7.000000, 7.100000, 7.200000, 7.300000, 7.400000, 7.500000, 7.600000, 7.700000, 7.800000, 7.900000, 8.000000, 8.100000, 8.200000, 8.300000, 8.400000, 8.500000, 8.600000, 8.700000, 8.800000, 8.900000, 9.000000, 9.100000, 9.200000, 9.300000, 9.400000, 9.500000, 9.600000, 9.700000, 9.800000, 9.900000, 10.000000),
    (-0.900000, -0.800000, -0.700000, -0.600000, -0.500000, -0.400000, -0.300000, -0.200000, -0.100000, 0.000000, 0.100000, 0.200000, 0.300000, 0.400000, 0.500000, 0.600000, 0.700000, 0.800000, 0.900000, 1.000000, 1.100000, 1.200000, 1.300000, 1.400000, 1.500000, 1.600000, 1.700000, 1.800000, 1.900000, 2.000000, 2.100000, 2.200000, 2.300000, 2.400000, 2.500000, 2.600000, 2.700000, 2.800000, 2.900000, 3.000000, 3.100000, 3.200000, 3.300000, 3.400000, 3.500000, 3.600000, 3.700000, 3.800000, 3.900000, 4.000000, 4.100000, 4.200000, 4.300000, 4.400000, 4.500000, 4.600000, 4.700000, 4.800000, 4.900000, 5.000000, 5.100000, 5.200000, 5.300000, 5.400000, 5.500000, 5.600000, 5.700000, 5.800000, 5.900000, 6.000000, 6.100000, 6.200000, 6.300000, 6.400000, 6.500000, 6.600000, 6.700000, 6.800000, 6.900000, 7.000000, 7.100000, 7.200000, 7.300000, 7.400000, 7.500000, 7.600000, 7.700000, 7.800000, 7.900000, 8.000000, 8.100000, 8.200000, 8.300000, 8.400000, 8.500000, 8.600000, 8.700000, 8.800000, 8.900000, 9.000000),
    color: purple,
    label: [$epsilon = 1.0$]
  ),
  lq.plot(
    (0.100000, 0.200000, 0.300000, 0.400000, 0.500000, 0.600000, 0.700000, 0.800000, 0.900000, 1.000000, 1.100000, 1.200000, 1.300000, 1.400000, 1.500000, 1.600000, 1.700000, 1.800000, 1.900000, 2.000000, 2.100000, 2.200000, 2.300000, 2.400000, 2.500000, 2.600000, 2.700000, 2.800000, 2.900000, 3.000000, 3.100000, 3.200000, 3.300000, 3.400000, 3.500000, 3.600000, 3.700000, 3.800000, 3.900000, 4.000000, 4.100000, 4.200000, 4.300000, 4.400000, 4.500000, 4.600000, 4.700000, 4.800000, 4.900000, 5.000000, 5.100000, 5.200000, 5.300000, 5.400000, 5.500000, 5.600000, 5.700000, 5.800000, 5.900000, 6.000000, 6.100000, 6.200000, 6.300000, 6.400000, 6.500000, 6.600000, 6.700000, 6.800000, 6.900000, 7.000000, 7.100000, 7.200000, 7.300000, 7.400000, 7.500000, 7.600000, 7.700000, 7.800000, 7.900000, 8.000000, 8.100000, 8.200000, 8.300000, 8.400000, 8.500000, 8.600000, 8.700000, 8.800000, 8.900000, 9.000000, 9.100000, 9.200000, 9.300000, 9.400000, 9.500000, 9.600000, 9.700000, 9.800000, 9.900000, 10.000000),
    (-1.367544, -1.105573, -0.904555, -0.735089, -0.585786, -0.450807, -0.326680, -0.211146, -0.102633, 0.000000, 0.097618, 0.190890, 0.280351, 0.366432, 0.449490, 0.529822, 0.607681, 0.683282, 0.756810, 0.828427, 0.898275, 0.966479, 1.033150, 1.098387, 1.162278, 1.224903, 1.286335, 1.346640, 1.405877, 1.464102, 1.521363, 1.577709, 1.633180, 1.687818, 1.741657, 1.794733, 1.847077, 1.898718, 1.949684, 2.000000, 2.049691, 2.098780, 2.147288, 2.195235, 2.242641, 2.289522, 2.335897, 2.381780, 2.427189, 2.472136, 2.516636, 2.560702, 2.604346, 2.647580, 2.690416, 2.732864, 2.774935, 2.816638, 2.857983, 2.898979, 2.939636, 2.979960, 3.019960, 3.059644, 3.099020, 3.138093, 3.176872, 3.215362, 3.253570, 3.291503, 3.329165, 3.366563, 3.403702, 3.440588, 3.477226, 3.513620, 3.549775, 3.585696, 3.621388, 3.656854, 3.692100, 3.727128, 3.761944, 3.796551, 3.830952, 3.865151, 3.899152, 3.932959, 3.966574, 4.000000, 4.033241, 4.066300, 4.099180, 4.131884, 4.164414, 4.196773, 4.228965, 4.260990, 4.292853, 4.324555),
    color: blue,
    label: [$epsilon = 0.5$]
  ),
  lq.plot(
    (0.100000, 0.200000, 0.300000, 0.400000, 0.500000, 0.600000, 0.700000, 0.800000, 0.900000, 1.000000, 1.100000, 1.200000, 1.300000, 1.400000, 1.500000, 1.600000, 1.700000, 1.800000, 1.900000, 2.000000, 2.100000, 2.200000, 2.300000, 2.400000, 2.500000, 2.600000, 2.700000, 2.800000, 2.900000, 3.000000, 3.100000, 3.200000, 3.300000, 3.400000, 3.500000, 3.600000, 3.700000, 3.800000, 3.900000, 4.000000, 4.100000, 4.200000, 4.300000, 4.400000, 4.500000, 4.600000, 4.700000, 4.800000, 4.900000, 5.000000, 5.100000, 5.200000, 5.300000, 5.400000, 5.500000, 5.600000, 5.700000, 5.800000, 5.900000, 6.000000, 6.100000, 6.200000, 6.300000, 6.400000, 6.500000, 6.600000, 6.700000, 6.800000, 6.900000, 7.000000, 7.100000, 7.200000, 7.300000, 7.400000, 7.500000, 7.600000, 7.700000, 7.800000, 7.900000, 8.000000, 8.100000, 8.200000, 8.300000, 8.400000, 8.500000, 8.600000, 8.700000, 8.800000, 8.900000, 9.000000, 9.100000, 9.200000, 9.300000, 9.400000, 9.500000, 9.600000, 9.700000, 9.800000, 9.900000, 10.000000),
    (-1.845213, -1.376102, -1.069985, -0.837234, -0.647247, -0.485598, -0.344250, -0.218238, -0.104258, 0.000000, 0.096224, 0.185686, 0.269370, 0.348052, 0.422359, 0.492803, 0.559808, 0.623731, 0.684872, 0.743492, 0.799811, 0.854025, 0.906301, 0.956789, 1.005622, 1.052916, 1.098777, 1.143298, 1.186565, 1.228655, 1.269636, 1.309573, 1.348524, 1.386542, 1.423676, 1.459970, 1.495467, 1.530204, 1.564217, 1.597540, 1.630202, 1.662234, 1.693661, 1.724508, 1.754800, 1.784558, 1.813803, 1.842554, 1.870830, 1.898648, 1.926025, 1.952975, 1.979514, 2.005655, 2.031412, 2.056797, 2.081821, 2.106497, 2.130835, 2.154845, 2.178537, 2.201921, 2.225004, 2.247797, 2.270306, 2.292540, 2.314505, 2.336211, 2.357662, 2.378866, 2.399829, 2.420557, 2.441056, 2.461332, 2.481389, 2.501234, 2.520871, 2.540305, 2.559541, 2.578583, 2.597435, 2.616102, 2.634588, 2.652897, 2.671032, 2.688997, 2.706796, 2.724432, 2.741908, 2.759228, 2.776394, 2.793411, 2.810280, 2.827004, 2.843587, 2.860031, 2.876338, 2.892511, 2.908553, 2.924466),
    color: teal,
    label: [$epsilon = 0.2$]
  ),
  lq.plot(
    (0.100000, 0.200000, 0.300000, 0.400000, 0.500000, 0.600000, 0.700000, 0.800000, 0.900000, 1.000000, 1.100000, 1.200000, 1.300000, 1.400000, 1.500000, 1.600000, 1.700000, 1.800000, 1.900000, 2.000000, 2.100000, 2.200000, 2.300000, 2.400000, 2.500000, 2.600000, 2.700000, 2.800000, 2.900000, 3.000000, 3.100000, 3.200000, 3.300000, 3.400000, 3.500000, 3.600000, 3.700000, 3.800000, 3.900000, 4.000000, 4.100000, 4.200000, 4.300000, 4.400000, 4.500000, 4.600000, 4.700000, 4.800000, 4.900000, 5.000000, 5.100000, 5.200000, 5.300000, 5.400000, 5.500000, 5.600000, 5.700000, 5.800000, 5.900000, 6.000000, 6.100000, 6.200000, 6.300000, 6.400000, 6.500000, 6.600000, 6.700000, 6.800000, 6.900000, 7.000000, 7.100000, 7.200000, 7.300000, 7.400000, 7.500000, 7.600000, 7.700000, 7.800000, 7.900000, 8.000000, 8.100000, 8.200000, 8.300000, 8.400000, 8.500000, 8.600000, 8.700000, 8.800000, 8.900000, 9.000000, 9.100000, 9.200000, 9.300000, 9.400000, 9.500000, 9.600000, 9.700000, 9.800000, 9.900000, 10.000000),
    (-2.056718, -1.486601, -1.134318, -0.875565, -0.669670, -0.497998, -0.350389, -0.220672, -0.104807, 0.000000, 0.095766, 0.183994, 0.265836, 0.342197, 0.413797, 0.481224, 0.544959, 0.605405, 0.662901, 0.717735, 0.770154, 0.820374, 0.868579, 0.914934, 0.959582, 1.002651, 1.044254, 1.084492, 1.123457, 1.161232, 1.197889, 1.233498, 1.268118, 1.301807, 1.334616, 1.366591, 1.397777, 1.428214, 1.457938, 1.486984, 1.515383, 1.543166, 1.570359, 1.596990, 1.623081, 1.648655, 1.673734, 1.698337, 1.722483, 1.746189, 1.769473, 1.792349, 1.814833, 1.836938, 1.858678, 1.880065, 1.901110, 1.921827, 1.942224, 1.962312, 1.982101, 2.001601, 2.020819, 2.039765, 2.058446, 2.076870, 2.095045, 2.112977, 2.130673, 2.148140, 2.165384, 2.182411, 2.199226, 2.215835, 2.232244, 2.248456, 2.264478, 2.280314, 2.295968, 2.311444, 2.326748, 2.341882, 2.356851, 2.371659, 2.386308, 2.400804, 2.415149, 2.429346, 2.443398, 2.457309, 2.471082, 2.484719, 2.498224, 2.511598, 2.524845, 2.537967, 2.550967, 2.563846, 2.576608, 2.589254),
    color: olive,
    label: [$epsilon = 0.1$]
  ),
  lq.plot(
    (0.100000, 0.200000, 0.300000, 0.400000, 0.500000, 0.600000, 0.700000, 0.800000, 0.900000, 1.000000, 1.100000, 1.200000, 1.300000, 1.400000, 1.500000, 1.600000, 1.700000, 1.800000, 1.900000, 2.000000, 2.100000, 2.200000, 2.300000, 2.400000, 2.500000, 2.600000, 2.700000, 2.800000, 2.900000, 3.000000, 3.100000, 3.200000, 3.300000, 3.400000, 3.500000, 3.600000, 3.700000, 3.800000, 3.900000, 4.000000, 4.100000, 4.200000, 4.300000, 4.400000, 4.500000, 4.600000, 4.700000, 4.800000, 4.900000, 5.000000, 5.100000, 5.200000, 5.300000, 5.400000, 5.500000, 5.600000, 5.700000, 5.800000, 5.900000, 6.000000, 6.100000, 6.200000, 6.300000, 6.400000, 6.500000, 6.600000, 6.700000, 6.800000, 6.900000, 7.000000, 7.100000, 7.200000, 7.300000, 7.400000, 7.500000, 7.600000, 7.700000, 7.800000, 7.900000, 8.000000, 8.100000, 8.200000, 8.300000, 8.400000, 8.500000, 8.600000, 8.700000, 8.800000, 8.900000, 9.000000, 9.100000, 9.200000, 9.300000, 9.400000, 9.500000, 9.600000, 9.700000, 9.800000, 9.900000, 10.000000),
    (-2.174981, -1.546383, -1.168450, -0.895618, -0.681273, -0.504357, -0.353513, -0.221903, -0.105083, 0.000000, 0.095538, 0.183155, 0.264093, 0.339319, 0.409603, 0.475570, 0.537730, 0.596509, 0.652264, 0.705298, 0.755871, 0.804205, 0.850496, 0.894913, 0.937605, 0.978704, 1.018329, 1.056583, 1.093561, 1.129346, 1.164016, 1.197639, 1.230279, 1.261992, 1.292831, 1.322844, 1.352075, 1.380565, 1.408351, 1.435469, 1.461950, 1.487825, 1.513121, 1.537864, 1.562078, 1.585787, 1.609011, 1.631770, 1.654083, 1.675968, 1.697440, 1.718517, 1.739212, 1.759539, 1.779511, 1.799142, 1.818442, 1.837423, 1.856096, 1.874471, 1.892557, 1.910363, 1.927899, 1.945172, 1.962191, 1.978963, 1.995495, 2.011794, 2.027867, 2.043721, 2.059360, 2.074792, 2.090022, 2.105054, 2.119895, 2.134549, 2.149021, 2.163315, 2.177437, 2.191389, 2.205177, 2.218805, 2.232275, 2.245592, 2.258759, 2.271779, 2.284657, 2.297395, 2.309996, 2.322463, 2.334800, 2.347008, 2.359091, 2.371051, 2.382891, 2.394613, 2.406219, 2.417713, 2.429095, 2.440369),
    color: gray,
    label: [$epsilon = 0.05$]
  ),
  lq.plot(
    (0.100000, 0.200000, 0.300000, 0.400000, 0.500000, 0.600000, 0.700000, 0.800000, 0.900000, 1.000000, 1.100000, 1.200000, 1.300000, 1.400000, 1.500000, 1.600000, 1.700000, 1.800000, 1.900000, 2.000000, 2.100000, 2.200000, 2.300000, 2.400000, 2.500000, 2.600000, 2.700000, 2.800000, 2.900000, 3.000000, 3.100000, 3.200000, 3.300000, 3.400000, 3.500000, 3.600000, 3.700000, 3.800000, 3.900000, 4.000000, 4.100000, 4.200000, 4.300000, 4.400000, 4.500000, 4.600000, 4.700000, 4.800000, 4.900000, 5.000000, 5.100000, 5.200000, 5.300000, 5.400000, 5.500000, 5.600000, 5.700000, 5.800000, 5.900000, 6.000000, 6.100000, 6.200000, 6.300000, 6.400000, 6.500000, 6.600000, 6.700000, 6.800000, 6.900000, 7.000000, 7.100000, 7.200000, 7.300000, 7.400000, 7.500000, 7.600000, 7.700000, 7.800000, 7.900000, 8.000000, 8.100000, 8.200000, 8.300000, 8.400000, 8.500000, 8.600000, 8.700000, 8.800000, 8.900000, 9.000000, 9.100000, 9.200000, 9.300000, 9.400000, 9.500000, 9.600000, 9.700000, 9.800000, 9.900000, 10.000000),
    (-2.302585, -1.609438, -1.203973, -0.916291, -0.693147, -0.510826, -0.356675, -0.223144, -0.105361, 0.000000, 0.095310, 0.182322, 0.262364, 0.336472, 0.405465, 0.470004, 0.530628, 0.587787, 0.641854, 0.693147, 0.741937, 0.788457, 0.832909, 0.875469, 0.916291, 0.955511, 0.993252, 1.029619, 1.064711, 1.098612, 1.131402, 1.163151, 1.193922, 1.223775, 1.252763, 1.280934, 1.308333, 1.335001, 1.360977, 1.386294, 1.410987, 1.435085, 1.458615, 1.481605, 1.504077, 1.526056, 1.547563, 1.568616, 1.589235, 1.609438, 1.629241, 1.648659, 1.667707, 1.686399, 1.704748, 1.722767, 1.740466, 1.757858, 1.774952, 1.791759, 1.808289, 1.824549, 1.840550, 1.856298, 1.871802, 1.887070, 1.902108, 1.916923, 1.931521, 1.945910, 1.960095, 1.974081, 1.987874, 2.001480, 2.014903, 2.028148, 2.041220, 2.054124, 2.066863, 2.079442, 2.091864, 2.104134, 2.116256, 2.128232, 2.140066, 2.151762, 2.163323, 2.174752, 2.186051, 2.197225, 2.208274, 2.219203, 2.230014, 2.240710, 2.251292, 2.261763, 2.272126, 2.282382, 2.292535, 2.302585),
    color: black,
    stroke: 2.5pt,
    label: [$ln(x)$ (limit)]
  ),
)
,
  caption: [Emergence of the logarithm at the critical Riesz exponent. The curves show $(x^epsilon - 1) slash epsilon$ for $x = r slash r_0$ at several values of $epsilon$, converging toward $ln(x)$ (black) as $epsilon arrow 0$. This is the mechanism by which the $R_3^+$ sector produces a logarithmic potential.]
) <fig:critical>

#figure(
  lq.diagram(
  width: 12cm,
  title: [Three-Sector Force Hierarchy],
  xlabel: [$r$ [kpc]],
  ylabel: [$|a|$ [(km/s)²/kpc]],
  legend: (position: right + top),
  xaxis: (scale: "log"),
  yaxis: (scale: "log"),
  lq.plot(
    (0.100000, 0.300000, 1.000000, 3.000000, 10.000000, 30.000000, 100.000000, 300.000000, 1000.000000, 3000.000000, 10000.000000, 30000.000000, 100000.000000),
    (43560000.000000, 4840000.000000, 435600.000000, 48400.000000, 4356.000000, 484.000000, 43.560000, 4.840000, 0.435600, 0.048400, 0.004356, 0.000484, 0.000044),
    color: blue,
    stroke: 2pt,
    label: [$|a_2| = A slash r^2$ (Newton)]
  ),
  lq.plot(
    (0.100000, 0.300000, 1.000000, 3.000000, 10.000000, 30.000000, 100.000000, 300.000000, 1000.000000, 3000.000000, 10000.000000, 30000.000000, 100000.000000),
    (484000.000000, 161333.333333, 48400.000000, 16133.333333, 4840.000000, 1613.333333, 484.000000, 161.333333, 48.400000, 16.133333, 4.840000, 1.613333, 0.484000),
    color: green,
    stroke: 2pt,
    label: [$|a_3| = B slash r$ (flat rotation)]
  ),
  lq.plot(
    (0.100000, 0.300000, 1.000000, 3.000000, 10.000000, 30.000000, 100.000000, 300.000000, 1000.000000, 3000.000000, 10000.000000, 30000.000000, 100000.000000),
    (45.100000, 45.100000, 45.100000, 45.100000, 45.100000, 45.100000, 45.100000, 45.100000, 45.100000, 45.100000, 45.100000, 45.100000, 45.100000),
    color: red,
    stroke: 2pt,
    label: [$a_4 = D$ (constant)]
  ),
  lq.plot(
    (9.000000, 9.000000),
    (0.001000, 100000.000000),
    color: gray,
    stroke: 0.7pt,
    label: [$r_(2 3)$]
  ),
  lq.plot(
    (1073.170732, 1073.170732),
    (0.001000, 100000.000000),
    color: gray,
    stroke: 0.7pt,
    label: [$r_(3 4)$]
  ),
)
,
  caption: [Three-sector force hierarchy for a Milky-Way-scale galaxy ($M = 10^(11) M_sun$, $v_("flat") = 220$ km/s) with illustrative $D approx 45$ (km/s)${}^2$\/kpc. Log-log axes reveal the characteristic slopes: $-2$ (Newtonian), $-1$ (flat rotation), $0$ (constant acceleration). Vertical lines mark transition radii $r_(2 3) approx 9$ kpc, $r_(3 4) = B slash D approx 1$ Mpc (illustrative). The $R_5^+$ sector is not plotted; its force law ($tilde r ln r$) is derived in Section 6.]
) <fig:hierarchy>

= Three-Sector Gravitational Kernel

=== The gravitational kernel

Assembling the first three Riesz sectors with coupling constants $A$, $B$, $D > 0$:
$
Phi(r) = -A\/r + B ln(r\/r_0) - D r,
$
with corresponding total acceleration
$
a(r) = -A\/r^2 - B\/r + D.
$
The Riesz hierarchy determines the *radial dependence* of each sector; the *amplitude and sign* of each physical coupling are not determined by the hierarchy and must be set by phenomenological matching. The sign convention adopted here ($A, B, D > 0$ with the displayed signs) makes $R_2^+$ and $R_3^+$ attractive and $R_4^+$ repulsive. The Euclidean finite-part coefficient $c_(-1) = -1\/(2 pi^2)$ (Section 2) is absorbed into $B$; the physical sign of $B > 0$ comes from phenomenology (attractive $R_3^+$ floor), not from the Riesz mathematics. The $R_5^+$ sector is developed separately in Section 6.

The circular velocity is:
$
v_c^2(r) = A\/r + B - D r.
$
In dimensionless form [RS-14e]:
$
v_c^2(r) = B (r_(2 3)\/r + 1 - r\/r_(3 4)).
$

=== Transition scales

Adjacent sectors have equal force magnitude at the transition radii [RS-9b--c]:
$
r_(2 3) = A\/B, quad r_(3 4) = B\/D.
$
These are exact algebraic identities, not fitted parameters. The ratio $r_(3 4)\/r_(2 3) = B^2\/(A D)$ [RS-14i] is independent of $R_5^+$. A transition between $R_4^+$ and $R_5^+$ exists in principle but its location depends on the physical coupling of the second critical sector (Section 6).

=== Coefficient provenance

#figure(
  table(
    columns: (auto, auto, auto),
    align: (center, left, left),
    [Coefficient], [Physical meaning], [Determination],
    [$A = G M$], [Newtonian coupling], [Laboratory/solar-system $G$],
    [$B = v_("flat")^2$], [Galactic rotation coupling], [Flat rotation curves + BTFR],
    [$D$], [Constant-acceleration coupling], [Not determined here; illustrative value used (Section 10)],
  ),
  caption: [Coefficient provenance. Two of three coefficients ($A$, $B$) are independently anchored. $D$ is not determined within this paper; all numerical illustrations use $D approx 45$ (km/s)${}^2$\/kpc.]
) <tab:coefficients>

=== The value-cancellation radius

The Keplerian ($R_2^+$) and constant-acceleration ($R_4^+$) contributions to $v_c^2$ have opposite signs. Their *values* cancel exactly at [RS-14g]
$
r_("cancel") = sqrt(A\/D) = sqrt(r_(2 3) r_(3 4)),
$
the geometric mean of the first two transition scales, giving $v_c^2(r_("cancel")) = B$ exactly [RS-14g3]. Note that this is a value cancellation, not a slope cancellation: $d v_c^2 \/ d r = -A\/r^2 - D < 0$ for all $r > 0$ (both corrections steepen the decline), so the curve is monotonically decreasing and has no flatness extremum at $r_("cancel")$.

= Projection, Coherence, and Sector Truncation

=== The coherence problem

The Newtonian coefficient $A = G M$ is universal: the same $G$ applies to all gravitating systems. The question is whether $B$ and $D$ are similarly universal.

A naive application of BTFR scaling ($B prop sqrt(M)$) to the Sun gives $B_dot.o approx 1.5 times 10^5$ m${}^2$ s${}^{-2}$. At 1 AU, the resulting anomalous acceleration would be
$
a_3\/a_N = B_dot.o r\/(G M_dot.o) approx 2 times 10^(-4),
$
a 0.02% correction to solar gravity. This is ruled out by planetary ephemerides, which constrain deviations from inverse-square gravity at the $10^(-6)$ level.

Therefore [RS-10]:
$
B[rho] != b_0 sqrt(M[rho]) quad "universally".
$
BTFR is an emergent relation within the galactic class, not a universal source-charge law.

=== The coherence functional

The proper formulation replaces universal $B$ with a source-dependent coupling:
$
B[rho] = B_("gal")(M) dot cal(C)[rho],
$
where $cal(C)[rho]$ is a coherence functional satisfying
$
cal(C)[rho_("gal")] approx 1, quad cal(C)[rho_("compact")] << 1.
$
This makes the transition scale source-dependent [RS-10c]:
$
r_(2 3)[rho] = (G M[rho]) / (B_("gal")(M) dot cal(C)[rho]).
$
As $cal(C)[rho] arrow 0$, the transition radius $r_(2 3) arrow infinity$: the $R_3^+$ boundary recedes continuously. Sector truncation is parameterized by coherence suppression; deriving $cal(C)[rho]$ from the underlying projected structure is an open problem (Section 10). A further open question is compositionality: if the Riesz operator is linear while $B[rho]$ is a nonlinear configuration functional, the theory must establish whether $Phi[rho_1 + rho_2] = Phi[rho_1] + Phi[rho_2]$ and how $cal(C)$ behaves under source superposition.

=== Solar-system constraint

For the compact-source limit, the ephemeris bound requires [RS-10b]
$
B_dot.o < epsilon_("SS") dot (G M_dot.o) / r,
$
where $epsilon_("SS")$ is the observational upper limit on anomalous $1\/r$ acceleration. The naive BTFR extrapolation exceeds this bound, requiring
$
cal(C)_dot.o lt.tilde 6 times 10^(-3)
$
--- at least two orders of magnitude suppression relative to the galactic branch.

=== Galactic consistency window

Analogously, the $R_4^+$ sector must not intrude too strongly within the observed flat-rotation regime. The contamination ratio [RS-11a] is
$
a_4\/a_3 = r\/r_(3 4).
$
For a Milky-Way-scale galaxy at 50 kpc, $a_4\/a_3 approx 5%$. The three-sector galactic analysis assumes that the physical $R_5^+$ coupling $lambda_5$ is sufficiently small that $|a_5| = |lambda_5| r |1\/3 thin ln(r\/r_0) - 1\/9| << B\/r$ over the radii considered. This assumption must be checked once the $R_5^+$ coupling is derived. The domain of validity for the flat-rotation approximation is [RS-11c]
$
r_(2 3) lt.tilde r << r_(3 4),
$
numerically $approx 9$ kpc $lt.tilde r << r_(3 4)$ (illustratively $approx 1$ Mpc).

=== Source-dependent versus universal sectors

The hierarchy naturally separates into source-dependent sectors ($R_2^+$, $R_3^+$: coefficients $A$, $B$ depend on $M$ and $cal(C)[rho]$) and a potentially universal sector ($R_4^+$: coefficient $D$ may be independent of the source). The transition scales $r_(2 3)$ and $r_(3 4)$ are source-dependent. The $R_5^+$ sector's coupling and its transition to $R_4^+$ depend on the physical interpretation of the second critical static shadow (Section 6).

= Galactic Dynamics

=== Rotation curves with full corrections

The three-sector circular velocity is
$
v_c^2(r) = A\/r + B - D r.
$
Under the assumption that the $R_5^+$ physical coupling is sufficiently suppressed at galactic radii (Section 4), the three-sector circular velocity is an adequate approximation.
In the flat-rotation regime ($r_(2 3) << r << r_(3 4)$), the Keplerian term is a perturbation:
$
v_c^2(r) approx B (1 + r_(2 3)\/r - r\/r_(3 4)) quad "[RS-14f]".
$
The leading correction to flat rotation is the $R_4^+$ decline $-D r$, giving
$
v_c^2 approx B(1 - r\/r_(3 4)).
$
This predicts a gradual velocity decline in the outer regions. The exact zero of $v_c^2$ occurs at $r_("zero") = (B + sqrt(B^2 + 4 A D))\/(2 D) approx r_(3 4)$ when $A\/r_(3 4) << B$ [RS-11f]. For the illustrative value $r_(3 4) approx 1$ Mpc, the slope is
$
d v_c \/ d r approx -v_("flat") \/ (2 r_(3 4)) approx -0.1 "km/s/kpc",
$
likely undetectable in most current surveys but potentially accessible through satellite kinematics and weak lensing at $100$--$500$ kpc.

=== Baryonic Tully-Fisher relation

Since $v_c^2 = B$ in the flat regime and $B = v_("flat")^2$, the BTFR $M_("bar") prop v_("flat")^4$ constrains the relationship between $B$ and source mass:
$
B prop sqrt(M_("bar")),
$
within the galactic class. This is not assumed as a universal law but derived as a property of the galactic coherence branch.

#figure(
  lq.diagram(
  width: 12cm,
  title: [Three-Sector $v_c^2$ Decomposition],
  xlabel: [$r$ [kpc]],
  ylabel: [$v_c^2$ [(km/s)²]],
  legend: (position: right + top),
  lq.plot(
    (1.000000, 21.191919, 41.383838, 61.575758, 81.767677, 101.959596, 122.151515, 142.343434, 162.535354, 182.727273, 202.919192, 223.111111, 243.303030, 263.494949, 283.686869, 303.878788, 324.070707, 344.262626, 364.454545, 384.646465, 404.838384, 425.030303, 445.222222, 465.414141, 485.606061, 505.797980, 525.989899, 546.181818, 566.373737, 586.565657, 606.757576, 626.949495, 647.141414, 667.333333, 687.525253, 707.717172, 727.909091, 748.101010, 768.292929, 788.484848, 808.676768, 828.868687, 849.060606, 869.252525, 889.444444, 909.636364, 929.828283, 950.020202, 970.212121, 990.404040, 1010.595960, 1030.787879, 1050.979798, 1071.171717, 1091.363636, 1111.555556, 1131.747475, 1151.939394, 1172.131313, 1192.323232, 1212.515152, 1232.707071, 1252.898990, 1273.090909, 1293.282828, 1313.474747, 1333.666667, 1353.858586, 1374.050505, 1394.242424, 1414.434343, 1434.626263, 1454.818182, 1475.010101, 1495.202020, 1515.393939, 1535.585859, 1555.777778, 1575.969697, 1596.161616, 1616.353535, 1636.545455, 1656.737374, 1676.929293, 1697.121212, 1717.313131, 1737.505051, 1757.696970, 1777.888889, 1798.080808, 1818.272727, 1838.464646, 1858.656566, 1878.848485, 1899.040404, 1919.232323, 1939.424242, 1959.616162, 1979.808081, 2000.000000),
    (435600.000000, 20555.004766, 10525.848182, 7074.212598, 5327.288450, 4272.280563, 3566.063012, 3060.204371, 2680.032316, 2383.880597, 2146.667330, 1952.390438, 1790.359945, 1653.162616, 1535.495816, 1433.466294, 1344.151108, 1265.313068, 1195.210776, 1132.468487, 1075.984930, 1024.868102, 978.387821, 935.940620, 897.023401, 861.213404, 828.152786, 797.536618, 769.103458, 742.627863, 717.914398, 694.792808, 673.114084, 652.747253, 633.576728, 615.500114, 598.426377, 582.274311, 566.971247, 552.451960, 538.657740, 525.535597, 513.037582, 501.120201, 489.743910, 478.872676, 468.473597, 458.516565, 448.973983, 439.820500, 431.032794, 422.589370, 414.470384, 406.657488, 399.133694, 391.883247, 384.891515, 378.144894, 371.630717, 365.337174, 359.253243, 353.368623, 347.673678, 342.159383, 336.817277, 331.639417, 326.618345, 321.747045, 317.018915, 312.427733, 307.967635, 303.633086, 299.418859, 295.320012, 291.331870, 287.450008, 283.670234, 279.988573, 276.401254, 272.904696, 269.495497, 266.170426, 262.926404, 259.760505, 256.669940, 253.652052, 250.704307, 247.824288, 245.009687, 242.258300, 239.568022, 236.936838, 234.362823, 231.844134, 229.379006, 226.965748, 224.602741, 222.288430, 220.021326, 217.800000),
    color: blue,
    label: [$A slash r$ (Keplerian)]
  ),
  lq.plot(
    (1.000000, 21.191919, 41.383838, 61.575758, 81.767677, 101.959596, 122.151515, 142.343434, 162.535354, 182.727273, 202.919192, 223.111111, 243.303030, 263.494949, 283.686869, 303.878788, 324.070707, 344.262626, 364.454545, 384.646465, 404.838384, 425.030303, 445.222222, 465.414141, 485.606061, 505.797980, 525.989899, 546.181818, 566.373737, 586.565657, 606.757576, 626.949495, 647.141414, 667.333333, 687.525253, 707.717172, 727.909091, 748.101010, 768.292929, 788.484848, 808.676768, 828.868687, 849.060606, 869.252525, 889.444444, 909.636364, 929.828283, 950.020202, 970.212121, 990.404040, 1010.595960, 1030.787879, 1050.979798, 1071.171717, 1091.363636, 1111.555556, 1131.747475, 1151.939394, 1172.131313, 1192.323232, 1212.515152, 1232.707071, 1252.898990, 1273.090909, 1293.282828, 1313.474747, 1333.666667, 1353.858586, 1374.050505, 1394.242424, 1414.434343, 1434.626263, 1454.818182, 1475.010101, 1495.202020, 1515.393939, 1535.585859, 1555.777778, 1575.969697, 1596.161616, 1616.353535, 1636.545455, 1656.737374, 1676.929293, 1697.121212, 1717.313131, 1737.505051, 1757.696970, 1777.888889, 1798.080808, 1818.272727, 1838.464646, 1858.656566, 1878.848485, 1899.040404, 1919.232323, 1939.424242, 1959.616162, 1979.808081, 2000.000000),
    (48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000, 48400.000000),
    color: green,
    label: [$B$ (flat, $R_3^+$)]
  ),
  lq.plot(
    (1.000000, 21.191919, 41.383838, 61.575758, 81.767677, 101.959596, 122.151515, 142.343434, 162.535354, 182.727273, 202.919192, 223.111111, 243.303030, 263.494949, 283.686869, 303.878788, 324.070707, 344.262626, 364.454545, 384.646465, 404.838384, 425.030303, 445.222222, 465.414141, 485.606061, 505.797980, 525.989899, 546.181818, 566.373737, 586.565657, 606.757576, 626.949495, 647.141414, 667.333333, 687.525253, 707.717172, 727.909091, 748.101010, 768.292929, 788.484848, 808.676768, 828.868687, 849.060606, 869.252525, 889.444444, 909.636364, 929.828283, 950.020202, 970.212121, 990.404040, 1010.595960, 1030.787879, 1050.979798, 1071.171717, 1091.363636, 1111.555556, 1131.747475, 1151.939394, 1172.131313, 1192.323232, 1212.515152, 1232.707071, 1252.898990, 1273.090909, 1293.282828, 1313.474747, 1333.666667, 1353.858586, 1374.050505, 1394.242424, 1414.434343, 1434.626263, 1454.818182, 1475.010101, 1495.202020, 1515.393939, 1535.585859, 1555.777778, 1575.969697, 1596.161616, 1616.353535, 1636.545455, 1656.737374, 1676.929293, 1697.121212, 1717.313131, 1737.505051, 1757.696970, 1777.888889, 1798.080808, 1818.272727, 1838.464646, 1858.656566, 1878.848485, 1899.040404, 1919.232323, 1939.424242, 1959.616162, 1979.808081, 2000.000000),
    (-45.100000, -955.755556, -1866.411111, -2777.066667, -3687.722222, -4598.377778, -5509.033333, -6419.688889, -7330.344444, -8241.000000, -9151.655556, -10062.311111, -10972.966667, -11883.622222, -12794.277778, -13704.933333, -14615.588889, -15526.244444, -16436.900000, -17347.555556, -18258.211111, -19168.866667, -20079.522222, -20990.177778, -21900.833333, -22811.488889, -23722.144444, -24632.800000, -25543.455556, -26454.111111, -27364.766667, -28275.422222, -29186.077778, -30096.733333, -31007.388889, -31918.044444, -32828.700000, -33739.355556, -34650.011111, -35560.666667, -36471.322222, -37381.977778, -38292.633333, -39203.288889, -40113.944444, -41024.600000, -41935.255556, -42845.911111, -43756.566667, -44667.222222, -45577.877778, -46488.533333, -47399.188889, -48309.844444, -49220.500000, -50131.155556, -51041.811111, -51952.466667, -52863.122222, -53773.777778, -54684.433333, -55595.088889, -56505.744444, -57416.400000, -58327.055556, -59237.711111, -60148.366667, -61059.022222, -61969.677778, -62880.333333, -63790.988889, -64701.644444, -65612.300000, -66522.955556, -67433.611111, -68344.266667, -69254.922222, -70165.577778, -71076.233333, -71986.888889, -72897.544444, -73808.200000, -74718.855556, -75629.511111, -76540.166667, -77450.822222, -78361.477778, -79272.133333, -80182.788889, -81093.444444, -82004.100000, -82914.755556, -83825.411111, -84736.066667, -85646.722222, -86557.377778, -87468.033333, -88378.688889, -89289.344444, -90200.000000),
    color: red,
    label: [$-D r$ ($R_4^+$ decline)]
  ),
  lq.plot(
    (1.000000, 21.191919, 41.383838, 61.575758, 81.767677, 101.959596, 122.151515, 142.343434, 162.535354, 182.727273, 202.919192, 223.111111, 243.303030, 263.494949, 283.686869, 303.878788, 324.070707, 344.262626, 364.454545, 384.646465, 404.838384, 425.030303, 445.222222, 465.414141, 485.606061, 505.797980, 525.989899, 546.181818, 566.373737, 586.565657, 606.757576, 626.949495, 647.141414, 667.333333, 687.525253, 707.717172, 727.909091, 748.101010, 768.292929, 788.484848, 808.676768, 828.868687, 849.060606, 869.252525, 889.444444, 909.636364, 929.828283, 950.020202, 970.212121, 990.404040, 1010.595960, 1030.787879, 1050.979798, 1071.171717, 1091.363636, 1111.555556, 1131.747475, 1151.939394, 1172.131313, 1192.323232, 1212.515152, 1232.707071, 1252.898990, 1273.090909, 1293.282828, 1313.474747, 1333.666667, 1353.858586, 1374.050505, 1394.242424, 1414.434343, 1434.626263, 1454.818182, 1475.010101, 1495.202020, 1515.393939, 1535.585859, 1555.777778, 1575.969697, 1596.161616, 1616.353535, 1636.545455, 1656.737374, 1676.929293, 1697.121212, 1717.313131, 1737.505051, 1757.696970, 1777.888889, 1798.080808, 1818.272727, 1838.464646, 1858.656566, 1878.848485, 1899.040404, 1919.232323, 1939.424242, 1959.616162, 1979.808081, 2000.000000),
    (483954.900000, 67999.249211, 57059.437070, 52697.145932, 50039.566227, 48073.902785, 46457.029678, 45040.515482, 43749.687872, 42542.880597, 41395.011775, 40290.079327, 39217.393279, 38169.540394, 37141.218038, 36128.532961, 35128.562219, 34139.068624, 33158.310776, 32184.912932, 31217.773819, 30256.001435, 29298.865599, 28345.762842, 27396.190068, 26449.724515, 25506.008341, 24564.736618, 23625.647903, 22688.516752, 21753.147732, 20819.370586, 19887.036306, 18956.013919, 18026.187839, 17097.455670, 16169.726377, 15242.918755, 14316.960136, 13391.785293, 12467.335518, 11543.557819, 10620.404248, 9697.831312, 8775.799466, 7854.272676, 6933.218041, 6012.605454, 5092.407316, 4172.598278, 3253.155016, 2334.056036, 1415.281495, 496.813044, -421.366306, -1339.272309, -2256.919596, -3174.321773, -4091.491505, -5008.440604, -5925.180091, -6841.720266, -7758.070766, -8674.240617, -9590.238279, -10506.071694, -11421.748321, -12337.275177, -13252.658863, -14167.905600, -15083.021254, -15998.011358, -16912.881141, -17827.635544, -18742.279241, -19656.816659, -20571.251988, -21485.589205, -22399.832080, -23313.984193, -24228.048947, -25142.029574, -26055.929152, -26969.750606, -27883.496726, -28797.170170, -29710.773471, -30624.309045, -31537.779202, -32451.186144, -33364.531978, -34277.818718, -35191.048288, -36104.222533, -37017.343216, -37930.412030, -38843.430593, -39756.400459, -40669.323118, -41582.200000),
    color: black,
    stroke: 2.5pt,
    label: [Full $v_c^2$]
  ),
  lq.plot(
    (1.000000, 2000.000000),
    (0.000000, 0.000000),
    color: gray,
    stroke: 0.5pt
  ),
  lq.plot(
    (98.277854, 98.277854),
    (-80000.000000, 80000.000000),
    color: purple,
    stroke: 0.7pt,
    label: [$r_("cancel")$]
  ),
  lq.plot(
    (1073.170732, 1073.170732),
    (-80000.000000, 80000.000000),
    color: maroon,
    stroke: 0.7pt,
    label: [$r_(3 4)$ ($v_c^2 approx 0$)]
  ),
)
,
  caption: [Rotation curve decomposition in $v_c^2$ for a Milky-Way-scale galaxy with illustrative $D$. Blue: Keplerian contribution $A slash r$. Green: flat $R_3^+$ floor $B = v_("flat")^2$. Red: $R_4^+$ decline $-D r$. Black: full $v_c^2$ (three-sector). Vertical markers: $r_("cancel") approx 100$ kpc ($v_c^2 = B$ exactly), $r_(3 4) = B slash D approx 1$ Mpc (illustrative; $v_c^2 approx 0$ when $A slash r << B$). The exact zero $r_("zero") = (B + sqrt(B^2 + 4 A D)) slash (2 D)$ exceeds $r_(3 4)$ by $approx 0.9%$.]
) <fig:rotation>

= The Second Critical Sector: $R_5^+$ Static Shadow

=== The $alpha = 5$ critical exponent

The Euclidean Riesz normalization $C(alpha) = Gamma((3-alpha)\/2) \/ (2^alpha pi^(3\/2) Gamma(alpha\/2))$ has poles at all odd $alpha >= 3$ in three spatial dimensions: the numerator $Gamma((3-alpha)\/2)$ diverges at $alpha = 3, 5, 7, dots$ The $alpha = 3$ pole produces the logarithmic potential $ln(r\/r_0)$ (Section 2). The $alpha = 5$ pole requires the same finite-part treatment.

The Riesz recursion $square.stroked R_(alpha+2)^+ = R_alpha^+$ gives $square.stroked R_5^+ = R_3^+$. In the static limit ($omega = 0$), this becomes the Poisson equation
$
nabla^2 phi_5 = K ln(r\/r_0), quad K = 1\/(2 pi^2),
$
where the right-hand side is the Euclidean static shadow of $R_3^+$ with its Gel'fand--Shilov normalization (the physical coupling is absorbed later).

=== Particular solution

With spherical symmetry, $(r^2 phi_5')' = K r^2 ln(r\/r_0)$. Integrating twice:
$
phi_5^(("part"))(r) = K [r^2\/6 thin ln(r\/r_0) - 5r^2\/36].
$
*Verification:* $nabla^2(r^2 ln r) = 6 ln r + 5$ and $nabla^2(r^2) = 6$, so $nabla^2[r^2\/6 thin ln r - 5r^2\/36] = ln r$. $checkmark$

Note that the $-5r^2\/36$ term is *not* a freely adjustable piece: it is required by the particular solution to cancel the $+5$ generated by $nabla^2(r^2 ln r)$. Nor is $r^2$ a homogeneous solution of the spherical Laplacian ($nabla^2 r^2 = 6 eq.not 0$).

=== Fixed-source solution and boundary conditions

For fixed $r_0$, the PDE $nabla^2 phi_5 = K ln(r\/r_0)$ has a unique particular solution (up to the Poisson homogeneous freedom $C_1\/r + C_2$):
$
phi_5(r) = K [r^2\/6 thin ln(r\/r_0) - 5r^2\/36] + C_1\/r + C_2.
$
The coefficient $beta = -5\/36$ is *forced* by the PDE: substituting $K[r^2\/6 thin ln(r\/r_0) + beta r^2]$ into the Laplacian gives $K[ln(r\/r_0) + 5\/6 + 6 beta]$, which equals $K ln(r\/r_0)$ only when $5\/6 + 6 beta = 0$. The $C_1\/r$ term is a Newtonian potential (absorbed into $A$); the constant $C_2$ has no dynamical effect. These are the standard boundary-condition freedoms.

=== Reference-scale covariance

Two distinct operations involve the reference scale $r_0$:

*Change of finite-part scale.* Replacing $r_0 arrow.r r_0'$ in the PDE changes the source:
$
nabla^2 phi_5' = K ln(r\/r_0').
$
This is a *different* PDE with a *different* canonical particular solution: $beta' = -5\/36$ again (the canonical value is always $-5\/36$). The physical potential $phi_5'$ differs from $phi_5$ by the Poisson solution of the constant source $K ln(r_0\/r_0')$, which is $prop r^2$.

*Same-potential reparameterization.* One may instead represent the *same* physical potential using the scale $r_0'$ by writing
$
phi_5(r) = K [r^2\/6 thin ln(r\/r_0') + beta' r^2] + C_1\/r + C_2,
$
where
$
beta' = beta + 1\/6 thin ln(r_0'\/r_0).
$
This compensating shift of $beta$ absorbs the $r^2$ term generated by rewriting $ln(r\/r_0) = ln(r\/r_0') + ln(r_0'\/r_0)$. Crucially, the Laplacian of the reparameterized form still equals $K ln(r\/r_0)$ (the original source), not $K ln(r\/r_0')$: the extra $6 beta' - 6 beta = ln(r_0'\/r_0)$ term under the Laplacian exactly compensates the rewriting of the logarithm.

*Invariant.* Under the same-potential reparameterization, neither $r_0$ nor $beta$ is individually invariant; the invariant combination is
$
1\/6 thin ln(r\/r_0) + beta.
$
This is *not* a homogeneous-solution ambiguity (the Poisson homogeneous solutions are $1\/r$ and constants, not $r^2$). It is a covariance of the finite-part representation.

*Sanity check:* In the canonical representation, $beta = -5\/36$. The same-potential reparameterization to $r_0'$ gives $beta' = -5\/36 + 1\/6 thin ln(r_0'\/r_0)$. The invariant $1\/6 thin ln(r\/r_0) + beta = 1\/6 thin ln(r\/r_0') + beta'$ is unchanged.

=== Force law

The force from the fixed-source solution (dropping the Newtonian piece $C_1\/r$) is
$
a_5(r) = -phi_5'(r) = -K r [1\/3 thin ln(r\/r_0) + 2 beta + 1\/6].
$
With $beta = -5\/36$: $2 beta + 1\/6 = -5\/18 + 3\/18 = -1\/9$, recovering $a_5 = -K r[1\/3 thin ln(r\/r_0) - 1\/9]$. The force grows as $|a_5| tilde r ln r$ asymptotically, not as a pure linear force $prop r$. The $(r_0, beta)$ reparameterization changes the sub-leading coefficient but not the asymptotic $r ln r$ behavior.

=== Comparison with earlier pure-$r^2$ approximation

An earlier version of this analysis treated the $R_5^+$ static shadow as a pure $r^2$, leading to the identification $F_5 = Lambda c^2\/6$ and $H_Lambda^2 = Lambda c^2\/3$ (de Sitter). The exact recursion calculation shows this is not the $R_5^+$ static shadow: the $r^2 ln(r\/r_0)$ term is structurally forced by the pole at $alpha = 5$. The effective density from $r^2 ln r$ is not uniform, and the cosmological ODE does not reduce to exponential growth. The physical coupling sign and the resulting dynamics are the subject of separate analysis.

=== Even/odd pattern

The calculation reveals a structural pattern in the static shadows:
$
&R_2^+ arrow.r r^(-1), quad R_4^+ arrow.r r, quad R_6^+ arrow.r r^3, quad dots quad "(even: clean powers)"\
&R_3^+ arrow.r ln r, quad R_5^+ arrow.r r^2\/6 thin ln(r\/r_0) - 5r^2\/36, quad dots quad "(odd: logarithmic)".
$
Odd-order sectors, which sit at poles of $Gamma((3-alpha)\/2)$, acquire logarithmic factors through the finite-part mechanism. Even-order sectors produce ordinary powers. This alternation is a consequence of the Gamma function's pole structure.



= Effective Densities and Weak-Lensing Projections

=== Phantom densities and enclosed masses

A Newtonian observer interpreting each sector through the Poisson equation $nabla^2 Phi = 4 pi G rho$ infers phantom densities (Section 2). The enclosed phantom masses are [RS-12d--g]:
$
M_(3,"ph")(r) = B r \/ G, quad M_(4,"ph")(r) = -D r^2 \/ G.
$
These are consistent with the orbital accelerations: $G M_(3,"ph")\/r^2 = B\/r$ (flat rotation), $G M_(4,"ph")\/r^2 = -D$ (constant repulsive) [RS-12h].

=== Surface density and excess surface density

For gravitational lensing, the relevant quantity is the excess surface density (ESD):
$
Delta Sigma(R) = overline(Sigma)(< R) - Sigma(R),
$
where $R$ is the projected radius.

*$R_3^+$ lensing.* The isothermal phantom density $rho_3 prop 1\/r^2$ projects to $Sigma_3 prop 1\/R$, yielding [RS-13a, RS-13b]
$
Delta Sigma_3(R) = B \/ (4 G R).
$
The resulting lensing circular velocity is $V_(c,"lens")^2 = B$ --- flat and $R$-independent [RS-13c], conditional on the gravitational slip $eta_3 = 1$.

*$R_4^+$ lensing.* The phantom density $rho_4 prop -1\/r$ projects through Abel integration to give, in the limit $r_("max") >> R$ [RS-13d]:
$
Delta Sigma_(4,infinity) = -D \/ (2 pi G),
$
which is both $R$-independent and cutoff-independent [RS-13e, RS-13f]. This is remarkable: the $R_4^+$ sector contributes a constant ESD in the asymptotic limit, unlike the $1\/R$ profile of $R_3^+$.

At finite cutoff, the exact ESD is [RS-13d2]:
$
Delta Sigma_(4,"exact")(R, r_("max")) = alpha (r_("max")^2 - r_("max") sqrt(r_("max")^2 - R^2)) / R^2,
$
where $alpha = -D\/(pi G)$. This exceeds the asymptotic limit in magnitude, with a correction that is always positive and scales as $O(R^2\/r_("max")^2)$ [RS-14h]. At $R\/r_("max") = 0.3$ the correction is $< 3%$ [RS-14h2].

=== Two-layer lensing structure

The lensing predictions have a two-layer structure:

*Layer 1* (Z3-verified): mathematical projection of phantom densities through the Abel transform, yielding $Sigma(R)$ and $Delta Sigma(R)$ as algebraic identities.

*Layer 2* (open): mapping from POT potentials to photon deflection requires derivation of the gravitational slip $eta_alpha = Psi_alpha \/ Phi_alpha$ for each sector. In GR, $eta = 1$ and lensing mass equals dynamical mass. POT must independently derive its $eta$; until then, all lensing comparisons are conditional on $eta = 1$.

#figure(
  lq.diagram(
  width: 10cm,
  title: [Finite-Cutoff ESD Correction],
  xlabel: [$R slash r_("max")$],
  ylabel: [Correction [%]],
  lq.plot(
    (0.010000, 0.021899, 0.033797, 0.045696, 0.057595, 0.069494, 0.081392, 0.093291, 0.105190, 0.117089, 0.128987, 0.140886, 0.152785, 0.164684, 0.176582, 0.188481, 0.200380, 0.212278, 0.224177, 0.236076, 0.247975, 0.259873, 0.271772, 0.283671, 0.295570, 0.307468, 0.319367, 0.331266, 0.343165, 0.355063, 0.366962, 0.378861, 0.390759, 0.402658, 0.414557, 0.426456, 0.438354, 0.450253, 0.462152, 0.474051, 0.485949, 0.497848, 0.509747, 0.521646, 0.533544, 0.545443, 0.557342, 0.569241, 0.581139, 0.593038, 0.604937, 0.616835, 0.628734, 0.640633, 0.652532, 0.664430, 0.676329, 0.688228, 0.700127, 0.712025, 0.723924, 0.735823, 0.747722, 0.759620, 0.771519, 0.783418, 0.795316, 0.807215, 0.819114, 0.831013, 0.842911, 0.854810, 0.866709, 0.878608, 0.890506, 0.902405, 0.914304, 0.926203, 0.938101, 0.950000),
    (0.002500, 0.011992, 0.028573, 0.052258, 0.083067, 0.121027, 0.166169, 0.218533, 0.278164, 0.345113, 0.419440, 0.501209, 0.590492, 0.687370, 0.791928, 0.904262, 1.024474, 1.152675, 1.288984, 1.433529, 1.586450, 1.747892, 1.918014, 2.096985, 2.284985, 2.482206, 2.688852, 2.905142, 3.131309, 3.367599, 3.614277, 3.871623, 4.139937, 4.419536, 4.710761, 5.013973, 5.329560, 5.657933, 5.999532, 6.354829, 6.724328, 7.108568, 7.508128, 7.923629, 8.355738, 8.805173, 9.272709, 9.759179, 10.265489, 10.792614, 11.341616, 11.913648, 12.509966, 13.131943, 13.781081, 14.459027, 15.167597, 15.908794, 16.684838, 17.498196, 18.351622, 19.248201, 20.191409, 21.185176, 22.233975, 23.342925, 24.517923, 25.765814, 27.094609, 28.513767, 30.034581, 31.670693, 33.438808, 35.359719, 37.459798, 39.773272, 42.345807, 45.240503, 48.548557, 52.409994),
    color: blue,
    stroke: 2pt
  ),
)
,
  caption: [Fractional correction of the exact finite-cutoff $R_4^+$ excess surface density relative to the asymptotic limit. At $R slash r_("max") = 0.3$ the correction is $< 3%$ [RS-14h2]. The correction grows rapidly for $R slash r_("max") > 0.5$.]
) <fig:esd>

= Sector-Specific Gravitational Slip and Mass-Dependent Predictions

=== The $q_alpha$ parameterization

In a metric theory, the lensing potential is $Phi_("lens") = (Phi + Psi)\/2$, where $Psi$ is the spatial-curvature potential. The lensing efficiency of each sector is parameterized by [RS-14a--d]
$
q_alpha = (1 + eta_alpha) / 2,
$
where $eta_alpha = Psi_alpha \/ Phi_alpha$. The normalization is:
- $q_alpha = 1$: GR-like lensing ($eta = 1$, no gravitational slip),
- $q_alpha = 0$: sector invisible to lensing ($eta = -1$),
- $q_alpha = 1\/2$: no spatial curvature from this sector ($eta = 0$).

The lensing circular velocity with sector-specific factors is
$
V_(c,"lens")^2(r) = q_2 A\/r + q_3 B - q_4 D r.
$
The $R_5^+$ contribution to lensing is omitted under the same suppression assumption (Section 4). For the Newtonian sector, $q_2 = 1$ is required by the weak-field limit. For $R_3^+$, the companion lensing analysis (Atik 2026d) derives $gamma_("PPN") = 1$ from the scalar structure of the POT coherence function (equal time and space metric perturbations). In the present notation this corresponds to $Psi_3 = Phi_3$, i.e. $eta_3 = 1$ and $q_3 = 1$: the $R_3^+$ sector has GR-like lensing as a structural consequence of scalar coherence, not as an assumption. The scalar-coherence argument has been verified only for $R_3^+$; for $R_4^+$, $q_4$ is genuinely open.

In the galactic flat-rotation regime with $q_2 = q_3 = 1$ [RS-14d]:
$
V_(c,"lens")^2 approx B(1 - q_4 r\/r_(3 4)).
$

=== Exact observational bound on $q_4$

Given a lensing measurement $V_("obs")$ at radius $r_("obs")$ with uncertainty $sigma$, the exact constraint on $q_4$ is [RS-14k4a]:
$
q_4 < r_(3 4) / r_("obs") (2 sigma / sqrt(B) - sigma^2 / B).
$
The linearized approximation $q_4 < 2 sigma r_(3 4) \/ (sqrt(B) r_("obs"))$ [RS-14k] overestimates the allowed region; the exact bound is strictly tighter [RS-14k4a] by a correction $sigma^2 r_(3 4) \/ (B r_("obs"))$ [RS-14k4b].

When the exact bound is saturated, $V_(c,"lens") = sqrt(B) - sigma$, i.e., the velocity deficit equals $sigma$ exactly [RS-14k4d].

=== Mass-dependent contamination

Under BTFR scaling $B prop sqrt(M)$ and universal $D$, the $R_4^+$ contamination ratio at fixed radius is [RS-14l2]
$
a_4\/a_3 = D r \/ B(M) prop M^(-1\/2).
$
A galaxy 100 times less massive experiences 10 times stronger contamination at the same physical radius. This is probably the sharpest differential prediction of the frozen-$D$ model.

The transition scale also inherits mass dependence [RS-14l3]:
$
r_(3 4)(M) = B(M)\/D prop sqrt(M),
$
and the cancellation radius scales identically [RS-14l5]: $r_("cancel") prop sqrt(M)$.

This gives an immediate observational test: mass-binned weak-lensing stacks should show mass-dependent decline in outer circular velocity, with lower-mass galaxies declining more rapidly [RS-14l4].

#figure(
  lq.diagram(
  width: 12cm,
  title: [Mass-Dependent Outer Decline ($a_4 slash a_3 prop M^(-1 slash 2)$)],
  xlabel: [$r$ [kpc]],
  ylabel: [$v_c slash sqrt(B)$],
  legend: (position: right + top),
  lq.plot(
    (10.000000, 20.000000, 30.000000, 40.000000, 50.000000, 60.000000, 70.000000, 80.000000, 90.000000, 100.000000, 110.000000, 120.000000, 130.000000, 140.000000, 150.000000, 160.000000, 170.000000, 180.000000, 190.000000, 200.000000, 210.000000, 220.000000, 230.000000, 240.000000, 250.000000, 260.000000, 270.000000, 280.000000, 290.000000, 300.000000, 310.000000, 320.000000, 330.000000, 340.000000, 350.000000, 360.000000, 370.000000, 380.000000, 390.000000, 400.000000, 410.000000, 420.000000, 430.000000, 440.000000, 450.000000, 460.000000, 470.000000, 480.000000, 490.000000, 500.000000, 510.000000, 520.000000, 530.000000, 540.000000, 550.000000, 560.000000, 570.000000, 580.000000, 590.000000, 600.000000, 610.000000, 620.000000, 630.000000, 640.000000, 650.000000, 660.000000, 670.000000, 680.000000, 690.000000, 700.000000, 710.000000, 720.000000, 730.000000, 740.000000, 750.000000, 760.000000, 770.000000, 780.000000, 790.000000, 800.000000, 810.000000, 820.000000, 830.000000, 840.000000, 850.000000, 860.000000, 870.000000, 880.000000, 890.000000, 900.000000, 910.000000, 920.000000, 930.000000, 940.000000, 950.000000, 960.000000, 970.000000, 980.000000, 990.000000, 1000.000000),
    (0.998525, 0.997049, 0.995570, 0.994089, 0.992605, 0.991120, 0.989632, 0.988142, 0.986650, 0.985155, 0.983658, 0.982159, 0.980658, 0.979154, 0.977648, 0.976140, 0.974629, 0.973116, 0.971601, 0.970083, 0.968563, 0.967041, 0.965516, 0.963988, 0.962459, 0.960927, 0.959392, 0.957855, 0.956315, 0.954773, 0.953229, 0.951682, 0.950132, 0.948580, 0.947026, 0.945468, 0.943909, 0.942346, 0.940782, 0.939214, 0.937644, 0.936071, 0.934496, 0.932918, 0.931337, 0.929753, 0.928167, 0.926578, 0.924987, 0.923392, 0.921795, 0.920196, 0.918593, 0.916987, 0.915379, 0.913768, 0.912154, 0.910537, 0.908918, 0.907295, 0.905670, 0.904041, 0.902410, 0.900776, 0.899138, 0.897498, 0.895855, 0.894209, 0.892559, 0.890907, 0.889251, 0.887593, 0.885931, 0.884267, 0.882599, 0.880928, 0.879253, 0.877576, 0.875895, 0.874212, 0.872524, 0.870834, 0.869140, 0.867443, 0.865743, 0.864040, 0.862333, 0.860622, 0.858908, 0.857191, 0.855470, 0.853746, 0.852019, 0.850288, 0.848553, 0.846815, 0.845073, 0.843327, 0.841578, 0.839826),
    color: blue,
    label: [$10^(12) M_dot.o$]
  ),
  lq.plot(
    (10.000000, 20.000000, 30.000000, 40.000000, 50.000000, 60.000000, 70.000000, 80.000000, 90.000000, 100.000000, 110.000000, 120.000000, 130.000000, 140.000000, 150.000000, 160.000000, 170.000000, 180.000000, 190.000000, 200.000000, 210.000000, 220.000000, 230.000000, 240.000000, 250.000000, 260.000000, 270.000000, 280.000000, 290.000000, 300.000000, 310.000000, 320.000000, 330.000000, 340.000000, 350.000000, 360.000000, 370.000000, 380.000000, 390.000000, 400.000000, 410.000000, 420.000000, 430.000000, 440.000000, 450.000000, 460.000000, 470.000000, 480.000000, 490.000000, 500.000000, 510.000000, 520.000000, 530.000000, 540.000000, 550.000000, 560.000000, 570.000000, 580.000000, 590.000000, 600.000000, 610.000000, 620.000000, 630.000000, 640.000000, 650.000000, 660.000000, 670.000000, 680.000000, 690.000000, 700.000000, 710.000000, 720.000000, 730.000000, 740.000000, 750.000000, 760.000000, 770.000000, 780.000000, 790.000000, 800.000000, 810.000000, 820.000000, 830.000000, 840.000000, 850.000000, 860.000000, 870.000000, 880.000000, 890.000000, 900.000000, 910.000000, 920.000000, 930.000000, 940.000000, 950.000000, 960.000000, 970.000000, 980.000000, 990.000000, 1000.000000),
    (0.995330, 0.990638, 0.985924, 0.981187, 0.976427, 0.971643, 0.966836, 0.962005, 0.957150, 0.952270, 0.947365, 0.942434, 0.937477, 0.932494, 0.927484, 0.922447, 0.917383, 0.912290, 0.907168, 0.902018, 0.896838, 0.891628, 0.886387, 0.881115, 0.875811, 0.870475, 0.865106, 0.859704, 0.854267, 0.848796, 0.843289, 0.837746, 0.832166, 0.826548, 0.820892, 0.815197, 0.809461, 0.803685, 0.797866, 0.792006, 0.786101, 0.780152, 0.774156, 0.768115, 0.762025, 0.755886, 0.749697, 0.743456, 0.737163, 0.730815, 0.724412, 0.717952, 0.711433, 0.704853, 0.698212, 0.691507, 0.684736, 0.677898, 0.670990, 0.664010, 0.656956, 0.649825, 0.642615, 0.635324, 0.627948, 0.620484, 0.612929, 0.605280, 0.597533, 0.589684, 0.581729, 0.573664, 0.565485, 0.557184, 0.548759, 0.540202, 0.531507, 0.522668, 0.513677, 0.504525, 0.495204, 0.485705, 0.476016, 0.466125, 0.456020, 0.445686, 0.435107, 0.424264, 0.413137, 0.401701, 0.389930, 0.377793, 0.365252, 0.352265, 0.338781, 0.324738, 0.310059, 0.294649, 0.278388, 0.261116),
    color: green,
    label: [$10^(11) M_dot.o$]
  ),
  lq.plot(
    (10.000000, 20.000000, 30.000000, 40.000000, 50.000000, 60.000000, 70.000000, 80.000000, 90.000000, 100.000000, 110.000000, 120.000000, 130.000000, 140.000000, 150.000000, 160.000000, 170.000000, 180.000000, 190.000000, 200.000000, 210.000000, 220.000000, 230.000000, 240.000000, 250.000000, 260.000000, 270.000000, 280.000000, 290.000000, 300.000000, 310.000000, 320.000000, 330.000000, 340.000000, 350.000000, 360.000000, 370.000000, 380.000000, 390.000000, 400.000000, 410.000000, 420.000000, 430.000000, 440.000000, 450.000000, 460.000000, 470.000000, 480.000000, 490.000000, 500.000000, 510.000000, 520.000000, 530.000000, 540.000000, 550.000000, 560.000000, 570.000000, 580.000000, 590.000000, 600.000000, 610.000000, 620.000000, 630.000000, 640.000000, 650.000000, 660.000000, 670.000000, 680.000000, 690.000000, 700.000000, 710.000000, 720.000000, 730.000000, 740.000000, 750.000000, 760.000000, 770.000000, 780.000000, 790.000000, 800.000000, 810.000000, 820.000000, 830.000000, 840.000000, 850.000000, 860.000000, 870.000000, 880.000000, 890.000000, 900.000000, 910.000000, 920.000000, 930.000000, 940.000000, 950.000000, 960.000000, 970.000000, 980.000000, 990.000000, 1000.000000),
    (0.985155, 0.970083, 0.954773, 0.939214, 0.923392, 0.907295, 0.890907, 0.874212, 0.857191, 0.839826, 0.822094, 0.803971, 0.785430, 0.766440, 0.746968, 0.726974, 0.706415, 0.685240, 0.663388, 0.640792, 0.617370, 0.593023, 0.567633, 0.541052, 0.513097, 0.483528, 0.452029, 0.418163, 0.381302, 0.340473, 0.294029, 0.238712, 0.165874, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000),
    color: orange,
    label: [$10^(10) M_dot.o$]
  ),
  lq.plot(
    (10.000000, 20.000000, 30.000000, 40.000000, 50.000000, 60.000000, 70.000000, 80.000000, 90.000000, 100.000000, 110.000000, 120.000000, 130.000000, 140.000000, 150.000000, 160.000000, 170.000000, 180.000000, 190.000000, 200.000000, 210.000000, 220.000000, 230.000000, 240.000000, 250.000000, 260.000000, 270.000000, 280.000000, 290.000000, 300.000000, 310.000000, 320.000000, 330.000000, 340.000000, 350.000000, 360.000000, 370.000000, 380.000000, 390.000000, 400.000000, 410.000000, 420.000000, 430.000000, 440.000000, 450.000000, 460.000000, 470.000000, 480.000000, 490.000000, 500.000000, 510.000000, 520.000000, 530.000000, 540.000000, 550.000000, 560.000000, 570.000000, 580.000000, 590.000000, 600.000000, 610.000000, 620.000000, 630.000000, 640.000000, 650.000000, 660.000000, 670.000000, 680.000000, 690.000000, 700.000000, 710.000000, 720.000000, 730.000000, 740.000000, 750.000000, 760.000000, 770.000000, 780.000000, 790.000000, 800.000000, 810.000000, 820.000000, 830.000000, 840.000000, 850.000000, 860.000000, 870.000000, 880.000000, 890.000000, 900.000000, 910.000000, 920.000000, 930.000000, 940.000000, 950.000000, 960.000000, 970.000000, 980.000000, 990.000000, 1000.000000),
    (0.952270, 0.902018, 0.848796, 0.792006, 0.730815, 0.664010, 0.589684, 0.504525, 0.401701, 0.261116, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000),
    color: red,
    label: [$10^9 M_dot.o$]
  ),
  lq.plot(
    (10.000000, 20.000000, 30.000000, 40.000000, 50.000000, 60.000000, 70.000000, 80.000000, 90.000000, 100.000000, 110.000000, 120.000000, 130.000000, 140.000000, 150.000000, 160.000000, 170.000000, 180.000000, 190.000000, 200.000000, 210.000000, 220.000000, 230.000000, 240.000000, 250.000000, 260.000000, 270.000000, 280.000000, 290.000000, 300.000000, 310.000000, 320.000000, 330.000000, 340.000000, 350.000000, 360.000000, 370.000000, 380.000000, 390.000000, 400.000000, 410.000000, 420.000000, 430.000000, 440.000000, 450.000000, 460.000000, 470.000000, 480.000000, 490.000000, 500.000000, 510.000000, 520.000000, 530.000000, 540.000000, 550.000000, 560.000000, 570.000000, 580.000000, 590.000000, 600.000000, 610.000000, 620.000000, 630.000000, 640.000000, 650.000000, 660.000000, 670.000000, 680.000000, 690.000000, 700.000000, 710.000000, 720.000000, 730.000000, 740.000000, 750.000000, 760.000000, 770.000000, 780.000000, 790.000000, 800.000000, 810.000000, 820.000000, 830.000000, 840.000000, 850.000000, 860.000000, 870.000000, 880.000000, 890.000000, 900.000000, 910.000000, 920.000000, 930.000000, 940.000000, 950.000000, 960.000000, 970.000000, 980.000000, 990.000000, 1000.000000),
    (0.839826, 0.640792, 0.340473, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000),
    color: purple,
    label: [$10^8 M_dot.o$]
  ),
)
,
  caption: [Mass-dependent outer decline: $v_c slash sqrt(B)$ versus radius for five galaxy masses under BTFR scaling ($B prop sqrt(M)$) and frozen illustrative $D$. Lower-mass galaxies encounter $R_4^+$ suppression at smaller radii, with $a_4 slash a_3 prop M^(-1\/2)$ [RS-14l2]. The curves reach $v_c^2 approx 0$ near $r_(3 4) = B slash D$; beyond this radius no circular orbit exists in the three-sector approximation.]
) <fig:mass>

#figure(
  lq.diagram(
  width: 12cm,
  title: [Lensing $V_c$ for Different $q_4$],
  xlabel: [$r$ [kpc]],
  ylabel: [$V_(c,"lens")$ [km/s]],
  legend: (position: right + top),
  lq.plot(
    (10.000000, 16.202532, 22.405063, 28.607595, 34.810127, 41.012658, 47.215190, 53.417722, 59.620253, 65.822785, 72.025316, 78.227848, 84.430380, 90.632911, 96.835443, 103.037975, 109.240506, 115.443038, 121.645570, 127.848101, 134.050633, 140.253165, 146.455696, 152.658228, 158.860759, 165.063291, 171.265823, 177.468354, 183.670886, 189.873418, 196.075949, 202.278481, 208.481013, 214.683544, 220.886076, 227.088608, 233.291139, 239.493671, 245.696203, 251.898734, 258.101266, 264.303797, 270.506329, 276.708861, 282.911392, 289.113924, 295.316456, 301.518987, 307.721519, 313.924051, 320.126582, 326.329114, 332.531646, 338.734177, 344.936709, 351.139241, 357.341772, 363.544304, 369.746835, 375.949367, 382.151899, 388.354430, 394.556962, 400.759494, 406.962025, 413.164557, 419.367089, 425.569620, 431.772152, 437.974684, 444.177215, 450.379747, 456.582278, 462.784810, 468.987342, 475.189873, 481.392405, 487.594937, 493.797468, 500.000000),
    (220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000, 220.000000),
    color: green,
    stroke: 2pt,
    label: [$q_4 = 0$ ($eta_4 = -1$)]
  ),
  lq.plot(
    (10.000000, 16.202532, 22.405063, 28.607595, 34.810127, 41.012658, 47.215190, 53.417722, 59.620253, 65.822785, 72.025316, 78.227848, 84.430380, 90.632911, 96.835443, 103.037975, 109.240506, 115.443038, 121.645570, 127.848101, 134.050633, 140.253165, 146.455696, 152.658228, 158.860759, 165.063291, 171.265823, 177.468354, 183.670886, 189.873418, 196.075949, 202.278481, 208.481013, 214.683544, 220.886076, 227.088608, 233.291139, 239.493671, 245.696203, 251.898734, 258.101266, 264.303797, 270.506329, 276.708861, 282.911392, 289.113924, 295.316456, 301.518987, 307.721519, 313.924051, 320.126582, 326.329114, 332.531646, 338.734177, 344.936709, 351.139241, 357.341772, 363.544304, 369.746835, 375.949367, 382.151899, 388.354430, 394.556962, 400.759494, 406.962025, 413.164557, 419.367089, 425.569620, 431.772152, 437.974684, 444.177215, 450.379747, 456.582278, 462.784810, 468.987342, 475.189873, 481.392405, 487.594937, 493.797468, 500.000000),
    (219.743601, 219.584418, 219.425119, 219.265705, 219.106175, 218.946528, 218.786765, 218.626886, 218.466889, 218.306775, 218.146544, 217.986195, 217.825727, 217.665142, 217.504438, 217.343615, 217.182673, 217.021611, 216.860430, 216.699129, 216.537708, 216.376167, 216.214505, 216.052722, 215.890817, 215.728791, 215.566644, 215.404374, 215.241982, 215.079467, 214.916830, 214.754069, 214.591185, 214.428177, 214.265045, 214.101789, 213.938408, 213.774902, 213.611272, 213.447515, 213.283633, 213.119625, 212.955491, 212.791230, 212.626842, 212.462327, 212.297685, 212.132915, 211.968016, 211.802989, 211.637834, 211.472550, 211.307136, 211.141593, 210.975919, 210.810116, 210.644182, 210.478118, 210.311922, 210.145594, 209.979135, 209.812544, 209.645821, 209.478965, 209.311976, 209.144853, 208.977597, 208.810207, 208.642683, 208.475024, 208.307230, 208.139300, 207.971236, 207.803035, 207.634698, 207.466224, 207.297614, 207.128866, 206.959981, 206.790957),
    color: blue,
    label: [$q_4 = 0.25$ ($eta_4 = -0.5$)]
  ),
  lq.plot(
    (10.000000, 16.202532, 22.405063, 28.607595, 34.810127, 41.012658, 47.215190, 53.417722, 59.620253, 65.822785, 72.025316, 78.227848, 84.430380, 90.632911, 96.835443, 103.037975, 109.240506, 115.443038, 121.645570, 127.848101, 134.050633, 140.253165, 146.455696, 152.658228, 158.860759, 165.063291, 171.265823, 177.468354, 183.670886, 189.873418, 196.075949, 202.278481, 208.481013, 214.683544, 220.886076, 227.088608, 233.291139, 239.493671, 245.696203, 251.898734, 258.101266, 264.303797, 270.506329, 276.708861, 282.911392, 289.113924, 295.316456, 301.518987, 307.721519, 313.924051, 320.126582, 326.329114, 332.531646, 338.734177, 344.936709, 351.139241, 357.341772, 363.544304, 369.746835, 375.949367, 382.151899, 388.354430, 394.556962, 400.759494, 406.962025, 413.164557, 419.367089, 425.569620, 431.772152, 437.974684, 444.177215, 450.379747, 456.582278, 462.784810, 468.987342, 475.189873, 481.392405, 487.594937, 493.797468, 500.000000),
    (219.486902, 219.168047, 218.848728, 218.528943, 218.208688, 217.887963, 217.566766, 217.245093, 216.922943, 216.600314, 216.277204, 215.953611, 215.629532, 215.304965, 214.979908, 214.654359, 214.328315, 214.001775, 213.674735, 213.347194, 213.019150, 212.690600, 212.361541, 212.031972, 211.701889, 211.371291, 211.040176, 210.708539, 210.376381, 210.043696, 209.710485, 209.376742, 209.042467, 208.707657, 208.372309, 208.036420, 207.699988, 207.363010, 207.025483, 206.687405, 206.348774, 206.009586, 205.669838, 205.329528, 204.988654, 204.647211, 204.305198, 203.962611, 203.619448, 203.275706, 202.931381, 202.586472, 202.240974, 201.894884, 201.548201, 201.200920, 200.853038, 200.504553, 200.155462, 199.805760, 199.455445, 199.104514, 198.752964, 198.400790, 198.047990, 197.694560, 197.340498, 196.985799, 196.630460, 196.274478, 195.917850, 195.560570, 195.202637, 194.844047, 194.484795, 194.124878, 193.764293, 193.403036, 193.041102, 192.678489),
    color: orange,
    label: [$q_4 = 0.50$ ($eta_4 = 0$)]
  ),
  lq.plot(
    (10.000000, 16.202532, 22.405063, 28.607595, 34.810127, 41.012658, 47.215190, 53.417722, 59.620253, 65.822785, 72.025316, 78.227848, 84.430380, 90.632911, 96.835443, 103.037975, 109.240506, 115.443038, 121.645570, 127.848101, 134.050633, 140.253165, 146.455696, 152.658228, 158.860759, 165.063291, 171.265823, 177.468354, 183.670886, 189.873418, 196.075949, 202.278481, 208.481013, 214.683544, 220.886076, 227.088608, 233.291139, 239.493671, 245.696203, 251.898734, 258.101266, 264.303797, 270.506329, 276.708861, 282.911392, 289.113924, 295.316456, 301.518987, 307.721519, 313.924051, 320.126582, 326.329114, 332.531646, 338.734177, 344.936709, 351.139241, 357.341772, 363.544304, 369.746835, 375.949367, 382.151899, 388.354430, 394.556962, 400.759494, 406.962025, 413.164557, 419.367089, 425.569620, 431.772152, 437.974684, 444.177215, 450.379747, 456.582278, 462.784810, 468.987342, 475.189873, 481.392405, 487.594937, 493.797468, 500.000000),
    (219.229902, 218.750884, 218.270815, 217.789688, 217.307495, 216.824230, 216.339886, 215.854455, 215.367929, 214.880302, 214.391566, 213.901713, 213.410736, 212.918627, 212.425378, 211.930981, 211.435427, 210.938710, 210.440820, 209.941749, 209.441489, 208.940031, 208.437367, 207.933488, 207.428385, 206.922049, 206.414470, 205.905641, 205.395551, 204.884191, 204.371551, 203.857623, 203.342395, 202.825859, 202.308004, 201.788820, 201.268297, 200.746424, 200.223190, 199.698586, 199.172600, 198.645222, 198.116439, 197.586241, 197.054617, 196.521555, 195.987043, 195.451069, 194.913621, 194.374687, 193.834255, 193.292312, 192.748845, 192.203841, 191.657287, 191.109171, 190.559478, 190.008194, 189.455307, 188.900801, 188.344663, 187.786878, 187.227431, 186.666307, 186.103491, 185.538969, 184.972723, 184.404739, 183.834999, 183.263489, 182.690190, 182.115087, 181.538162, 180.959398, 180.378777, 179.796281, 179.211891, 178.625590, 178.037357, 177.447175),
    color: red,
    label: [$q_4 = 0.75$ ($eta_4 = 0.5$)]
  ),
  lq.plot(
    (10.000000, 16.202532, 22.405063, 28.607595, 34.810127, 41.012658, 47.215190, 53.417722, 59.620253, 65.822785, 72.025316, 78.227848, 84.430380, 90.632911, 96.835443, 103.037975, 109.240506, 115.443038, 121.645570, 127.848101, 134.050633, 140.253165, 146.455696, 152.658228, 158.860759, 165.063291, 171.265823, 177.468354, 183.670886, 189.873418, 196.075949, 202.278481, 208.481013, 214.683544, 220.886076, 227.088608, 233.291139, 239.493671, 245.696203, 251.898734, 258.101266, 264.303797, 270.506329, 276.708861, 282.911392, 289.113924, 295.316456, 301.518987, 307.721519, 313.924051, 320.126582, 326.329114, 332.531646, 338.734177, 344.936709, 351.139241, 357.341772, 363.544304, 369.746835, 375.949367, 382.151899, 388.354430, 394.556962, 400.759494, 406.962025, 413.164557, 419.367089, 425.569620, 431.772152, 437.974684, 444.177215, 450.379747, 456.582278, 462.784810, 468.987342, 475.189873, 481.392405, 487.594937, 493.797468, 500.000000),
    (218.972601, 218.332924, 217.691368, 217.047915, 216.402549, 215.755253, 215.106009, 214.454799, 213.801606, 213.146411, 212.489196, 211.829941, 211.168629, 210.505239, 209.839752, 209.172148, 208.502406, 207.830505, 207.156426, 206.480146, 205.801643, 205.120897, 204.437883, 203.752580, 203.064964, 202.375012, 201.682700, 200.988003, 200.290896, 199.591355, 198.889353, 198.184864, 197.477863, 196.768321, 196.056211, 195.341506, 194.624175, 193.904191, 193.181524, 192.456143, 191.728018, 190.997117, 190.263408, 189.526859, 188.787437, 188.045106, 187.299834, 186.551584, 185.800322, 185.046009, 184.288608, 183.528082, 182.764391, 181.997496, 181.227356, 180.453928, 179.677172, 178.897043, 178.113497, 177.326489, 176.535972, 175.741899, 174.944223, 174.142892, 173.337857, 172.529066, 171.716465, 170.900000, 170.079617, 169.255256, 168.426861, 167.594372, 166.757726, 165.916862, 165.071714, 164.222217, 163.368303, 162.509902, 161.646943, 160.779352),
    color: purple,
    stroke: 2pt,
    label: [$q_4 = 1.0$ ($eta_4 = 1$, GR)]
  ),
)
,
  caption: [Lensing $V_c$ profiles for different values of the sector-specific gravitational-slip factor $q_4 = (1 + eta_4) slash 2$, using illustrative $D$. The $q_4 = 0$ curve (sector invisible to lensing) is flat; increasing $q_4$ produces progressively steeper decline. For a Milky-Way-scale galaxy with illustrative $r_(3 4) approx 1$ Mpc, the difference between $q_4 = 0$ and $q_4 = 1$ reaches $approx 30$ km/s at 300 kpc.]
) <fig:q4-lensing>

#figure(
  lq.diagram(
  width: 10cm,
  title: [Exact vs Linearized $q_4$ Bound],
  xlabel: [$sigma_V$ [km/s]],
  ylabel: [$(q_(4,"lin") - q_(4,"exact")) slash q_(4,"exact")$ [%]],
  lq.plot(
    (1.000000, 2.253165, 3.506329, 4.759494, 6.012658, 7.265823, 8.518987, 9.772152, 11.025316, 12.278481, 13.531646, 14.784810, 16.037975, 17.291139, 18.544304, 19.797468, 21.050633, 22.303797, 23.556962, 24.810127, 26.063291, 27.316456, 28.569620, 29.822785, 31.075949, 32.329114, 33.582278, 34.835443, 36.088608, 37.341772, 38.594937, 39.848101, 41.101266, 42.354430, 43.607595, 44.860759, 46.113924, 47.367089, 48.620253, 49.873418, 51.126582, 52.379747, 53.632911, 54.886076, 56.139241, 57.392405, 58.645570, 59.898734, 61.151899, 62.405063, 63.658228, 64.911392, 66.164557, 67.417722, 68.670886, 69.924051, 71.177215, 72.430380, 73.683544, 74.936709, 76.189873, 77.443038, 78.696203, 79.949367, 81.202532, 82.455696, 83.708861, 84.962025, 86.215190, 87.468354, 88.721519, 89.974684, 91.227848, 92.481013, 93.734177, 94.987342, 96.240506, 97.493671, 98.746835, 100.000000),
    (0.227790, 0.514719, 0.803294, 1.093532, 1.385446, 1.679050, 1.974360, 2.271390, 2.570156, 2.870672, 3.172954, 3.477018, 3.782880, 4.090555, 4.400060, 4.711411, 5.024625, 5.339718, 5.656707, 5.975610, 6.296444, 6.619226, 6.943974, 7.270707, 7.599443, 7.930199, 8.262996, 8.597851, 8.934783, 9.273813, 9.614960, 9.958244, 10.303684, 10.651302, 11.001118, 11.353152, 11.707427, 12.063963, 12.422782, 12.783907, 13.147358, 13.513160, 13.881335, 14.251906, 14.624897, 15.000331, 15.378232, 15.758625, 16.141535, 16.526986, 16.915005, 17.305616, 17.698845, 18.094720, 18.493267, 18.894514, 19.298486, 19.705214, 20.114724, 20.527046, 20.942208, 21.360240, 21.781172, 22.205034, 22.631857, 23.061672, 23.494511, 23.930405, 24.369387, 24.811490, 25.256748, 25.705193, 26.156861, 26.611787, 27.070005, 27.531553, 27.996465, 28.464779, 28.936533, 29.411765),
    color: blue,
    stroke: 2pt
  ),
)
,
  caption: [Fractional overestimate of the linearized $q_4$ bound relative to the exact bound: $(q_(4,"lin") - q_(4,"exact")) slash q_(4,"exact") = sigma slash (2 sqrt(B) - sigma)$. This ratio is independent of the observation radius $r_("obs")$ and depends only on $sigma slash sqrt(B)$. For typical weak-lensing uncertainties ($sigma_V approx 15$ km/s with $sqrt(B) = 220$ km/s), the linearized bound overestimates by $approx 3.5%$.]
) <fig:q4-tightening>

= Observational Constraints and Falsification Conditions

#figure(
  table(
    columns: (auto, auto, auto, auto, auto),
    align: (left, left, left, left, left),
    [Scale], [Observable], [POT prediction], [Status], [Caveat],
    [Solar system], [$epsilon_("SS") = a_3\/a_N$], [$< 10^(-6)$ (requires $cal(C)_dot.o << 1$)], [Constraint satisfied], [Imposed coherence suppression; not independent confirmation],
    [Galaxy ($< 50$ kpc)], [Flat $v_c$], [$v_c^2 = B$, BTFR], [Consistent], [Standard flat-rotation regime],
    [Galaxy ($50$--$300$ kpc)], [Outer $v_c$ decline], [$v_c^2 approx B(1 - r\/r_(3 4))$], [Constraining], [Mass-dependent; stacks may wash signal],
    [Weak lensing ($< 1$ Mpc)], [$Delta Sigma(R)$ profile], [Flat $+$ constant, mass-dependent], [Open], [Requires $eta$ derivation],
    [Long-range], [$R_5^+$ force law], [$|a_5| tilde r ln r$ (Section 6)], [Derived], [Physical coupling and sign open],
  ),
  caption: [Observational status. Two predictions are consistent with existing data (solar-system bounds, flat rotation). One is constraining but not yet decisive (outer decline). One requires further theoretical development (gravitational slip for lensing). The $R_5^+$ force law is derived but its physical coupling is open.]
) <tab:observations>

=== Falsification conditions

The model makes several falsifiable predictions:

1. *Solar-system coherence.* If a persistent $1\/r$ anomalous acceleration exceeding $approx 10^(-6) a_N$ is detected at $approx 1$ AU, either the coherence functional $cal(C)[rho_("compact")]$ is larger than required or the model is wrong.

2. *Mass-dependent outer decline.* Under the universal-$D$, galaxy-sourced, GR-like-lensing branch ($q_4 = 1$), the three-sector formula $V^2\/B = 1 + r_(2 3)\/r - r\/r_(3 4)$ predicts at $r = 300$ kpc (with illustrative $r_(2 3) approx 9$ kpc, $r_(3 4) approx 1$ Mpc): $V^2\/B approx 0.73$, hence $V\/V_("flat") approx 0.85$, roughly a 15% velocity decline. This is qualitatively pressured by the nearly flat lensing-inferred profiles of Mistele et al.; a quantitative significance assessment requires their covariance matrix and a POT-specific lensing map ($eta_alpha$). If mass-binned stacks at $200$--$300$ kpc show no mass-dependent signal ($a_4\/a_3 prop M^(-1\/2)$), then either $D$ is not universal, the coherence functional modifies the prediction, or $R_4^+$ is not galaxy-sourced.

3. *Gravitational slip.* If combined dynamical and lensing observations yield $eta_3 != 1$ or $eta_4$ values inconsistent with the observed lensing profile, the sector-metric structure requires modification.

4. *Second critical sector.* The $R_5^+$ static shadow is $r^2 ln(r\/r_0) + beta r^2$ (Section 6), not a pure $r^2$. The physical coupling, sign, and long-range dynamics of this sector are the subject of separate analysis. The relationship to $Lambda$ and large-scale expansion is an open problem.

5. *Cancellation-radius prediction.* For a galaxy with known $A = G M$ and measured $D$, the radius at which $v_c^2 = B$ exactly is $r_("cancel") = sqrt(A\/D)$. This is the radius where the rotation curve crosses the $R_3^+$ floor, and is testable from rotation-curve shape.

= Discussion

=== Relationship to existing modified-gravity theories

*Fractional-Laplacian and Riesz-potential gravity.* Critical or fractional constructions producing logarithmic gravitational potentials and flat-rotation phenomenology predate the present work. Giusti (2020) derives MOND-like behavior from a fractional Poisson operator near its critical order $s = 3\/2$, explicitly connecting the resulting $ln r$ potential with the Tully-Fisher relation. Varieschi (2018) discusses gravitational Riesz-type potentials in a fractional-dimension framework, noting their relevance to flat rotation curves. Calcagni and Varieschi (2022) obtain logarithmic large-radius potentials in a multi-fractional theory and apply them to SPARC galaxy rotation data. The novelty claimed here is therefore *not* the isolated logarithmic potential or its $1\/r$ force law, which are already present in the fractional-gravity literature.

What the present paper contributes is the organization of *consecutive* causal Riesz sectors ($R_2^+ arrow.r R_3^+ arrow.r R_4^+ arrow.r R_5^+$) into a single static hierarchy, including: the even/odd critical pattern (even sectors yield clean powers, odd sectors acquire logarithmic factors); the multi-sector kernel with algebraically determined transition scales $r_(2 3) = A\/B$, $r_(3 4) = B\/D$; the second critical sector at $alpha = 5$ with its $(r_0, beta)$ covariance; source-dependent sector admissibility through the coherence framework; and a machine-verified projection algebra (phantom densities, ESD, lensing identities). None of these structural features appear in the fractional-Laplacian treatments, which typically study a single fractional order rather than the full integer-indexed hierarchy.

*Conformal gravity.* The three-sector kernel $Phi = -A\/r + B ln r - D r$ has structural similarities to the Mannheim conformal gravity potential, which includes $-A\/r$ and $gamma r$ terms. The present construction differs in that the logarithmic sector $R_3^+$ (which conformal gravity skips) is the source of flat rotation rather than a linear potential, and the sector hierarchy has a mathematical origin in the Riesz operator family rather than conformal symmetry.

*MOND.* The constant-acceleration $R_4^+$ sector resembles the MOND transition, and the critical acceleration $a_0$ may be related to $D$, but the present framework does not derive this identification.

*Lorentzian existence versus physical admissibility.* All sectors $R_alpha^+$ belong to the causal Lorentzian Riesz family (BGP convention), with $hat(R)_alpha^+|_(omega = 0) prop |bold(k)|^(-alpha)$ and the recursion $square.stroked R_(alpha+2)^+ = R_alpha^+$ connecting them. The companion paper (Atik 2026a) establishes for $R_2^+$ and $R_3^+$ a detailed physical admissibility package: retarded support, wavefront-set analysis, characteristic variety, source interpretation, and coupling normalization. For $R_4^+$ and $R_5^+$, the Lorentzian *existence* is immediate from the Riesz family, and the static shadows are derived here, but the corresponding admissibility analysis — retarded support verification, microlocal structure, and physical source coupling — has not been performed. Lorentzian existence is necessary but not sufficient for physical-sector admissibility.

=== Possible large-scale interpretation

The motivation for extending the hierarchy beyond $R_3^+$ is not purely formal. Since the adjacent $R_2^+$ and $R_3^+$ sectors generate the Newtonian and logarithmic radial structures relevant to two distinct gravitational regimes, it is natural to ask whether subsequent sectors contribute to still larger-scale phenomena. The present analysis does not identify $R_4^+$ or $R_5^+$ with cosmological expansion. Indeed, the second critical static shadow $R_5^+ tilde r^2 ln r$ rules out the simplest identification with a pure quadratic de Sitter potential. More generally, however, the existence of a sector in the underlying Riesz hierarchy need not imply that it appears with the same weight in every physical or observational projection. Determining which sectors are excited by a source, and which sectors are accessible to a particular observable, requires the still-unknown coherence and projection functionals. Thus the possible relation between higher Riesz sectors and large-scale cosmological observations remains a question posed by the hierarchy rather than a conclusion of this paper.

=== No-escape constraint and sector transitions

The companion multi-center analysis (Atik 2026b) establishes that the isolated $R_3^+$ logarithmic interaction cannot remain globally valid to arbitrarily large separation: $U prop ln r arrow +infinity$ implies no finite-energy asymptotic escape, which conflicts with the observed existence of gravitationally unbound systems. The present hierarchy supplies a possible mathematical mechanism for terminating $R_3^+$ dominance: the subsequent $R_4^+$ sector, whose repulsive acceleration $+D$ competes with the attractive $R_3^+$ force $-B\/r$ and drives $v_c^2 arrow 0$ near $r_(3 4) = B\/D$. Whether this sector transition provides the physically required global completion — rather than merely a mathematical cancellation in $v_c^2$ — depends on the source dependence and domain of validity of $D$, which remain open. The structural suggestion is that the no-escape theorem and the sector hierarchy may be related: $R_3^+$ cannot persist globally, and the hierarchy provides the next sector that can terminate it.

=== Open problems

Three theoretical problems remain open:

1. *Gravitational slip.* Deriving $eta_alpha = Psi_alpha \/ Phi_alpha$ from the projected metric structure. This determines whether the Layer 1 lensing projections (Section 7) translate directly into physical lensing predictions.

2. *Coherence functional and compositionality.* Deriving $cal(C)[rho]$ from first principles. The solar-system constraint ($cal(C)_dot.o << 1$) and the galactic condition ($cal(C)_("gal") approx 1$) are boundary conditions on this unknown functional. Its form would determine whether the sector hierarchy is a property of the gravitational field itself or of the projected observation. A related open question is compositionality: the BTFR scaling $B prop sqrt(M)$ is nonlinear in mass and therefore not additive under source superposition. The theory must establish whether the Riesz operator's linearity survives when $B[rho]$ depends nonlinearly on the source configuration.

3. *Source dependence and determination of $D$.* The present analysis treats $D$ as a universal coefficient and uses an illustrative numerical value. Weak-lensing data (Mistele et al. 2024, finding flat lensing profiles to $approx 1$ Mpc) may constrain $D$ but also may suggest that $D$ is not universally galaxy-sourced. Determining whether $D$ depends on source class, projection geometry, or cosmological boundary conditions is necessary for the mass-dependent predictions of Section 8.

=== What has been established

The first three static shadows and their force laws are mathematically established within the construction. The Riesz hierarchy determines *radial dependence*; physical *amplitude and sign* are set by phenomenological matching. Within the present hierarchy construction, the $R_3^+$ sector supplies the radial functional form for flat rotation ($v_c^2 = B$); determination of the coupling $B$ and BTFR normalization lies outside the sector hierarchy itself and is addressed in the companion POT treatment (Atik 2026c). The physical role and source dependence of $R_4^+$ (constant acceleration) remain conditional predictions of the universal-$D$ branch. The $alpha = 5$ sector produces a static shadow $r^2 ln(r\/r_0) - 5 r^2\/6$ with a reference-scale covariance (Section 6); its physical coupling is an open problem. The model generates conditional predictions (mass-dependent outer decline under universal $D$; lensing projections under assumed $eta_alpha$) and has a machine-verified algebraic skeleton.

What has not been established is: the physical coupling signs and amplitudes from first principles; the coherence functional $cal(C)[rho]$ and its compositionality; the gravitational slip $eta_alpha$; the source dependence of $D$; or whether this hierarchy is the unique gravitational kernel. These distinguish the mathematical sector construction from a physical theory of gravity.

= Conclusions

The Euclidean Riesz kernel hierarchy $I_alpha (r) prop r^(alpha - 3)$, evaluated in three spatial dimensions, produces the potential sequence $1\/r arrow.r ln(r\/r_0) arrow.r r$ at $alpha = 2, 3, 4$ with force laws $r^(-2) arrow.r r^(-1) arrow.r r^0$. The logarithmic member arises at the first critical exponent $alpha = 3$ as a finite-part extraction, not as a phenomenological insertion. At the second critical exponent $alpha = 5$, the same finite-part mechanism produces a static shadow $r^2 ln(r\/r_0) + beta r^2$, with a reference-scale covariance $beta' = beta + 1\/6 ln(r_0'\/r_0)$.

The three-sector kernel $Phi(r) = -A\/r + B ln(r\/r_0) - D r$ is the principal result:

- The $R_2^+$ sector reproduces Newtonian gravity with the standard $G$.
- The $R_3^+$ sector supplies the radial functional form for flat circular velocity ($v_c^2 = B$) and the isothermal effective density ($rho prop r^(-2)$). The coupling $B$ is empirical within this construction; the Riesz sector hierarchy alone does not determine the BTFR normalization or zero point.
- The $R_4^+$ sector introduces a constant acceleration; its physical role and source dependence are predictions to be tested, not observationally established facts.

The $R_5^+$ second critical sector has force $|a_5| tilde r ln r$ asymptotically. The physical coupling sign and the resulting long-range dynamics are open questions requiring separate analysis. The pair $(r_0, beta)$ has a reparameterization covariance that is structurally distinct from the Poisson homogeneous freedom $(C_1\/r + C_2)$; the invariant content of the $alpha = 5$ static shadow is the $r^2 ln r$ term.

Two of the first three coefficients ($A$, $B$) are independently anchored. Transition scales are algebraically determined. Under the assumption of universal $D$, the model predicts mass-dependent outer-rotation decline ($a_4\/a_3 prop M^(-1\/2)$). Lensing projections are conditional on the unknown gravitational slip $eta_alpha$; until $Phi + Psi$ is derived from POT, the ESD calculations are effective-GR phantom mappings, not the theory's photon-deflection law.

The central unresolved questions are: the physical coupling and dynamics of the $R_5^+$ second critical sector; the coherence functional $cal(C)[rho]$ (why different source classes admit different sectors); the gravitational slip $eta_alpha$ (whether lensing mass equals dynamical mass in each sector); and whether $D$ is cosmological or source-dependent.



#heading(numbering: none)[References]
#set text(size: 9pt)
#par(hanging-indent: 1.5em)[\[Atik2026a\] Atik, E. (2026). Adjacent Causal Riesz Sectors and Galactic Gravity. Preprint, kleis.io/papers.]

#par(hanging-indent: 1.5em)[\[Atik2026b\] Atik, E. (2026). Multi-Center Dynamics of Adjacent Causal Riesz Sectors. Preprint, kleis.io/papers.]

#par(hanging-indent: 1.5em)[\[Mistele2024\] Mistele, T., McGaugh, S., & Lelli, F. (2024). Indefinitely flat circular velocities and the baryonic Tully-Fisher relation from weak lensing. Astrophys. J. Lett., 969, L3.]

#par(hanging-indent: 1.5em)[\[McGaugh2000\] McGaugh, S. S., Schombert, J. M., Bothun, G. D., & de Blok, W. J. G. (2000). The baryonic Tully-Fisher relation. Astrophys. J., 533, L99.]

#par(hanging-indent: 1.5em)[\[Mannheim2012\] Mannheim, P. D. & O'Brien, J. G. (2012). Fitting galactic rotation curves with conformal gravity and a global quadratic potential. Phys. Rev. D, 85, 124020.]

#par(hanging-indent: 1.5em)[\[Milgrom1983\] Milgrom, M. (1983). A modification of the Newtonian dynamics as a possible alternative to the hidden mass hypothesis. Astrophys. J., 270, 365.]

#par(hanging-indent: 1.5em)[\[Atik2026c\] Atik, E. (2026). Flat Galactic Rotation Curves from Projected Ontology. Preprint, kleis.io/papers.]

#par(hanging-indent: 1.5em)[\[Atik2026d\] Atik, E. (2026). POT vs GR: Gravitational Lensing Predictions. Preprint, kleis.io/papers.]

#par(hanging-indent: 1.5em)[\[Giusti2020\] Giusti, A. (2020). MOND-like fractional Laplacian theory. Phys. Rev. D, 101, 124029. arXiv:2002.07133.]

#par(hanging-indent: 1.5em)[\[Varieschi2018\] Varieschi, G. U. (2018). Newtonian fractional-dimension gravity and MOND. Found. Phys., 48, 1526--1548. arXiv:1805.05950.]

#par(hanging-indent: 1.5em)[\[CalcagniVarieschi2022\] Calcagni, G. & Varieschi, G. U. (2022). Gravitational potential and galaxy rotation curves in multi-fractional spacetimes. J. High Energy Phys., 2022, 24. arXiv:2106.15430.]

#pagebreak()
// Reset heading counter for appendices
#counter(heading).update(0)
#set heading(numbering: "A.1")

#align(center)[
  #text(size: 14pt, weight: "bold")[Appendix]
]
#v(1em)
= Machine-Verified Algebraic Identities

All algebraic identities in this paper were verified with Z3 through the Kleis language (https://kleis.io). The companion theory file `pot_riesz_sector_signs.kleis` contains 80 verified examples.

#figure(
  table(
    columns: (auto, auto, auto),
    align: (left, left, left),
    [Paper result], [Kleis proposition], [Type],
    [Reference-scale independence], [RS-4d], [Identity],
    [Flat rotation $v_c^2 = B$], [RS-4d3], [Identity],
    [$nabla^2(ln r) = 1\/r^2$], [RS-4d4], [Laplacian],
    [Force equality at $r_(2 3)$], [RS-9b], [Identity],
    [Force equality at $r_(3 4)$], [RS-9c], [Identity],
    [Solar-system $B_dot.o$ bound], [RS-10b], [Inequality],
    [Coherence suppression], [RS-10c], [Limit],
    [Contamination $a_4\/a_3 = r\/r_(3 4)$], [RS-11a], [Identity],
    [Rotation decline], [RS-11e], [Identity],
    [Isothermal density], [RS-12a], [Laplacian],
    [Phantom mass consistency], [RS-12h], [Identity],
    [$Delta Sigma_3 = B\/(4 G R)$], [RS-13b], [Projection],
    [$R_4^+$ ESD cancellation], [RS-13d], [Projection],
    [Exact finite-cutoff ESD], [RS-13d2], [Inequality],
    [$q_4 = 0$ removes $R_4^+$ lensing], [RS-14a], [Identity],
    [$V^2$ in dimensionless form], [RS-14e], [Identity],
    [Cancellation radius], [RS-14g], [Identity],
    [$r_("cancel") = sqrt(r_(2 3) r_(3 4))$], [RS-14g2], [Identity],
    [Exact $q_4$ bound], [RS-14k4a], [Inequality],
    [Exact bound $<$ linearized], [RS-14k4a], [Inequality],
    [$a_4\/a_3 prop M^(-1\/2)$], [RS-14l2], [Scaling],
    [$r_(3 4) prop sqrt(M)$], [RS-14l3], [Scaling],
  ),
  caption: [Mapping between paper results and Z3-verified propositions. Z3 verifies the algebraic structure; physical assumptions (coherence, gravitational slip, coefficient values) are not claimed as machine-verified.]
) <tab:verification>

The verification establishes internal algebraic consistency of the sector hierarchy. It does not verify the physical assumptions (choice of sign convention, universality of $D$, coherence functional form) or observational inferences.

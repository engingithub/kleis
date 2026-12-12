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
  #text(size: 17pt, weight: "bold")[Stationary Action from Projection Coherence]
  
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
      #text(size: 10pt)[The stationary-action principle is derived rather than postulated. For a real scalar field whose dynamics are extracted from an admissible Lorentzian Riesz kernel, we prove that the physical operator $P = square_g - U$ is formally self-adjoint (the Scalar Self-Adjointness Theorem). The proof decomposes into two pieces: (SA-1) the extraction map from kernel to local operator is insensitive to causal orientation, because the d'Alembertian $square_g$ is determined by the characteristic variety and not by the support condition distinguishing retarded from advanced; and (SA-2) the zeroth-order coefficient $U$ is real, because the operator must preserve the real section of the scalar field space. Self-adjointness then implies (i) a natural quadratic action functional whose stationary points reproduce $P phi = J$, (ii) a Green/Lagrange reciprocity identity, and (iii) a conserved bilinear pairing on the solution space. For $P = square_g - U$, the Lagrangian density $cal(L) = -1/2 sqrt(|g|)(g^(mu nu) partial_mu phi partial_nu phi + U phi^2)$ is derived by integration by parts, and the Euler---Lagrange equation is verified to reproduce the original operator. The Lorentzian characteristic geometry itself follows from a more primitive structural requirement: that distinct physical sectors project onto a common nondegenerate characteristic quadric of Witt index one --- the Zeroth Postulate of Euclid. For the real linear scalar sector, the conventional explanatory chain $S arrow.r delta S = 0 arrow.r "field equations"$ is reversed: the action is the variational representation of an operator whose reciprocity is forced by the coexistence of physical laws. The generalization to gauge fields, fermions, and nonlinear systems remains an open conjecture. All algebraic steps are machine-verified (36 Z3-checked examples across two companion files).]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* stationary action, variational principle, self-adjoint operator, Helmholtz conditions, projection coherence, Witt index, Lorentzian geometry, Klein---Gordon, reciprocity, conservation law, projected ontology]

#v(1em)


= Introduction

The standard formulation of classical field theory begins with an action functional $S[phi]$ and derives the field equations from the stationarity condition $delta S = 0$. This procedure is extraordinarily successful, but it raises a foundational question that is rarely addressed: _why does an action exist?_

The conventional answer is that the action is a postulate. We write down the Einstein---Hilbert action, or the Klein---Gordon action, or the Yang---Mills action, and declare the corresponding field equations to be the Euler---Lagrange equations of that functional. The action is given the status of a primitive law of nature.

But there is an older and more precise mathematical question, the _inverse problem of the calculus of variations_ (Helmholtz 1887, Douglas 1941, Vainberg 1964, Tonti 1968): given a system of differential equations, under what conditions do they arise as the Euler---Lagrange equations of some functional? The answer is well known: the necessary and sufficient condition is that the linearized operator be formally self-adjoint (or, more generally, satisfy the Helmholtz integrability conditions).

This paper asks a different question. Suppose the physical differential operator is not freely chosen but is _structurally constrained_ by the requirement that different physical sectors --- gravity, electrodynamics, the weak interaction --- produce compatible causal geometry. Under what conditions is the operator forced to be self-adjoint, and hence forced to admit an action?

We prove the following:

*Scalar Self-Adjointness Theorem.* Let an admissible POT kernel in the Lorentzian Riesz class extract a local, second-order operator $P = square_g - U$ on a real scalar field. Then: (SA-1) the principal part $square_g$ is formally self-adjoint, because the extraction map reads the characteristic variety and not the causal orientation of the kernel; (SA-2) the coefficient $U$ is real, because $P$ must preserve the real section $C^infinity (M, RR)$. Therefore $P = P^dagger$.

*Projection-to-Action Theorem.* Given $P = P^dagger$: (i) the quadratic functional $S[phi] = 1/2 chevron.l phi, P phi chevron.r_g - chevron.l J, phi chevron.r_g$ has stationary points exactly at the solutions of $P phi = J$; (ii) the Lagrangian density is $cal(L) = -1/2 sqrt(|g|)(g^(mu nu) partial_mu phi partial_nu phi + U phi^2)$, derived by integration by parts; (iii) the Euler---Lagrange equation recovers $P phi = J$; (iv) the Green/Lagrange identity $phi P psi - psi P phi = nabla_mu j^mu$ provides a conserved bilinear current on the solution space.

Together, these theorems show that for the real linear scalar sector, the stationary-action principle is a consequence of the Lorentzian Riesz construction and the reality of the scalar field --- not an independent postulate. The generalization to gauge fields, fermions, and nonlinear systems is formulated as *Conjecture SA* and remains open.

= Coherent Projection and Lorentzian Geometry

We begin with a structural axiom that we call the *Zeroth Postulate of Euclid*:

#quote[_Nothing falls off the universe._]

The precise mathematical content is:

#quote[All admissible physical sectors must project onto one mutually compatible causal geometry.]

Different laws of physics cannot disagree about the geometry in which they coexist. If gravity projects onto one characteristic cone and electrodynamics onto an incompatible cone, there is no common spacetime in which both operate. Denoting the characteristic variety of a physical kernel $K_i$ by $Sigma_(K_i)$, the Zeroth Postulate requires

$ Sigma_(K_("grav")) tilde Sigma_(K_("EM")) tilde Sigma_(K_("weak")) tilde dots.c $

in the sense that their projective quadrics determine a single common conformal structure.

This is deeper than covariance. Covariance assumes a common arena has already been supplied and asks that equations transform correctly under coordinate changes. The Zeroth Postulate is prior: it asks what _permits_ a common arena in the first place.

The reconstruction chain (detailed in [Atik2026a]) extracts conformal geometry from a projection kernel's microlocal singular structure:

$ K arrow.r "WF"'(K) arrow.r C_K arrow.r Sigma_K arrow.r P Sigma_K arrow.r Q_K arrow.r [g]_K. $

Three conditions on the projective quadric $Q_K$ --- algebraic saturation, Witt index one, and smooth variation over the base manifold --- suffice to determine a unique Lorentzian conformal class $[g]_K$. These conditions are irredundant: removing any one produces an explicit countermodel. Notably, "Lorentzian" does not appear in the hypotheses; it appears only in the conclusion. The Witt index is a purely algebraic condition on the quadratic form determined by the characteristic variety.

The Zeroth Postulate enters at the family level: if all physical sectors must share the common quadric, then the quadric must be compatible with well-posed causal propagation, which excludes Witt index $> 1$ (where the Cauchy problem is ill-posed).

= From Characteristic Geometry to the Physical Operator

The common Lorentzian characteristic cone determines the principal symbol of the physical operator, but not its lower-order terms.

For a local, second-order scalar theory, the principal symbol matching the cone is

$ sigma_2(K)(x, xi) = g^(mu nu) xi_mu xi_nu. $

The most general formally self-adjoint operator with this principal symbol, acting on scalar fields with respect to the Lorentzian volume measure $d V_g = sqrt(|g|) d^n x$, takes the divergence form

$ K = square_g - U(x), $

where $square_g = 1/sqrt(|g|) partial_mu (sqrt(|g|) g^(mu nu) partial_nu)$ is the d'Alembertian and $U(x)$ is a real scalar function encoding the lower-order physics.

Different choices of $U$ produce different physical theories:

#table(
  columns: (auto, auto),
  [$U$], [Theory],
  [$0$], [massless scalar wave equation],
  [$m^2$], [minimally coupled Klein---Gordon],
  [$m^2 + xi R$], [curvature-coupled Klein---Gordon],
  [$m^2 + (n-2)/(4(n-1)) R$], [conformal scalar],
)

The cone determines the _kinetic_ structure. The zeroth-order term $U$ carries additional physical information that the characteristic geometry alone does not fix. This distinction is important: we do not overclaim. The defensible statement is:

#quote[Projection geometry determines the kinetic Lagrangian. Lower-order physics determines the potential terms.]

In four dimensions, Lovelock's theorem [Lovelock1969] provides further rigidity: the Einstein---Hilbert action (plus cosmological constant) is the _unique_ gravitational action satisfying locality, second-order field equations, and Lorentzian signature.

= The Operator-to-Action Theorem

We now prove the central result. No Z3 or formal verification is needed to follow the argument; the machine-checked companion file (theories/pot_action_from_projection.kleis, 18 Z3-verified examples) provides independent algebraic verification of each step.

*Theorem 1 (Operator-to-Action).* _Let $K$ be a densely defined, formally self-adjoint linear operator on a function space with inner product $chevron.l dot, dot chevron.r_g$. Define_

$ S[phi] = 1/2 chevron.l phi, K phi chevron.r_g - chevron.l J, phi chevron.r_g. $

_Then the first variation of $S$ at $phi$ in the direction $eta$ is_

$ D S_phi [eta] = chevron.l eta, K phi - J chevron.r_g. $

_Therefore $D S_phi = 0$ if and only if $K phi = J$._

*Proof.* Perturb $phi arrow.r phi + epsilon eta$:

$ S[phi + epsilon eta] = 1/2 chevron.l phi + epsilon eta, K(phi + epsilon eta) chevron.r - chevron.l J, phi + epsilon eta chevron.r. $

Expanding the bilinear form:

$ = S[phi] + epsilon (1/2 chevron.l eta, K phi chevron.r + 1/2 chevron.l phi, K eta chevron.r - chevron.l J, eta chevron.r) + O(epsilon^2). $

Formal self-adjointness gives $chevron.l phi, K eta chevron.r = chevron.l K phi, eta chevron.r = chevron.l eta, K phi chevron.r$, so the two cross terms combine:

$ D S_phi [eta] = chevron.l eta, K phi - J chevron.r_g. $

Since $eta$ is arbitrary (in the appropriate function space, with compact support or suitable boundary conditions), $D S_phi = 0$ if and only if $K phi = J$. $square$

The proof is six lines. The mathematical content is entirely classical (Vainberg [Vainberg1964], Tonti [Tonti1968]). What is new is not the theorem but its _placement_ in the explanatory chain: the operator $K$ is not freely chosen but constrained by projection coherence.

= Derivation of the Scalar Lagrangian

We now specialize Theorem 1 to $K = square_g - U$ and derive the Lagrangian density explicitly.

The quadratic functional is

$ S[phi] = 1/2 integral_M sqrt(|g|) dot phi dot (square_g - U) phi thick d^n x. $

The key step is integration by parts (Green's first identity) on the d'Alembertian term:

$ integral_M sqrt(|g|) dot phi dot square_g phi thick d^n x = - integral_M sqrt(|g|) dot g^(mu nu) (partial_mu phi)(partial_nu phi) thick d^n x + integral_(partial M) ("boundary"). $

For compactly supported variations, or appropriate boundary conditions, the boundary term does not contribute to the Euler---Lagrange equation. Therefore

$ S[phi] = -1/2 integral_M sqrt(|g|) [g^(mu nu) partial_mu phi partial_nu phi + U phi^2] d^n x - integral_M sqrt(|g|) J phi thick d^n x. $

The Lagrangian density is thus _derived_, not postulated:

$ cal(L) = -1/2 sqrt(|g|) (g^(mu nu) partial_mu phi partial_nu phi + U phi^2) - sqrt(|g|) J phi. $

*Closing the loop.* We verify that the Euler---Lagrange equation recovers the operator. From $cal(L)$:

$ (partial cal(L))/(partial phi) = -sqrt(|g|) U phi - sqrt(|g|) J, $

$ (partial cal(L))/(partial(partial_mu phi)) = -sqrt(|g|) g^(mu nu) partial_nu phi. $

The Euler---Lagrange equation $(partial cal(L))/(partial phi) - partial_mu ((partial cal(L))/(partial(partial_mu phi))) = 0$ gives

$ -sqrt(|g|) U phi - sqrt(|g|) J + partial_mu (sqrt(|g|) g^(mu nu) partial_nu phi) = 0. $

Dividing by $sqrt(|g|)$:

$ (square_g - U) phi = J. $

This is exactly $K phi = J$. The operator-to-Lagrangian-to-Euler-Lagrange loop is closed:

$ K = square_g - U arrow.r S = 1/2 chevron.l phi, K phi chevron.r arrow.r cal(L) = -1/2 [(nabla phi)^2 + U phi^2] arrow.r "EL" arrow.r K phi = 0. $

*What was not assumed.* The derivation used: (1) the Lorentzian principal symbol (from the characteristic cone), (2) locality and second order (structural), (3) formal self-adjointness (proved for the scalar sector in the companion file), (4) integration by parts (Green's identity). At no point did we invoke a "kinetic minus potential" decomposition, an energy concept, or the principle of least action as a metaphysical claim.

= Reciprocity and Conservation

Formal self-adjointness produces more than a variational principle. It simultaneously yields a reciprocity identity and a conservation law.

*Green/Lagrange Identity.* For $K = square_g - U$ and any two fields $phi, psi$:

$ phi K psi - psi K phi = phi(square_g psi - U psi) - psi(square_g phi - U phi) = phi square_g psi - psi square_g phi, $

where the $U$-terms cancel by commutativity of scalar multiplication. The remaining second-derivative terms form a divergence:

$ phi square_g psi - psi square_g phi = nabla_mu j^mu (phi, psi), $

where the _reciprocity current_ is

$ j^mu (phi, psi) = phi nabla^mu psi - psi nabla^mu phi. $

*Conservation on solutions.* If both fields satisfy the homogeneous equation ($K phi = 0$, $K psi = 0$), then

$ nabla_mu j^mu = phi dot 0 - psi dot 0 = 0. $

Integrating over a spacetime region and applying Gauss's theorem:

$ integral_(Sigma_1) j^mu n_mu thick d Sigma = integral_(Sigma_2) j^mu n_mu thick d Sigma. $

The flux through any Cauchy surface is conserved.

*Three consequences from one assumption.* Self-adjointness does three things simultaneously:

$ K = K^dagger quad arrow.r.double quad cases(
  "quadratic action" S[phi] = 1/2 chevron.l phi\, K phi chevron.r - chevron.l J\, phi chevron.r,
  "Green reciprocity:" phi K psi - psi K phi = nabla_mu j^mu,
  "conserved pairing:" K phi = K psi = 0 arrow.r.double nabla_mu j^mu = 0.
) $

This is stronger than the usual presentation, where the action is primary and conservation follows from Noether's theorem applied to symmetries of the action. Here, _both_ the action and the structural conservation law emerge from the same algebraic property of the operator.

An important distinction: the conserved pairing $j^mu$ is _always_ present for self-adjoint $K$. Noether charges --- energy, momentum, electric charge --- require _additional_ symmetries (Killing vectors, phase invariance). The two conservation structures are:

#table(
  columns: (auto, auto),
  [Source], [Conserved quantity],
  [$K = K^dagger$ (self-adjointness)], [structural bilinear pairing],
  [symmetry of $S$ (Noether)], [specific physical charge],
)

= Scalar Self-Adjointness from Projection Structure

Sections 4---6 derived the action, Lagrangian, reciprocity identity, and conserved pairing from the hypothesis $P = P^dagger$. We now prove that hypothesis for the real linear scalar sector.

=== SA-1: Causal orientation invariance of the extraction map

The central observation is that the retarded and advanced Riesz distributions are related by the distributional adjoint. For real order $alpha$, the retarded distribution $R_alpha^+$ has support in the future light cone $J^+$; the advanced distribution $R_alpha^-$ has support in the past light cone $J^-$. Time reversal gives $R_alpha^- (x, y) = R_alpha^+ (y, x)$, which for a real kernel is precisely the adjoint:

$ (R_alpha^+)^dagger = R_alpha^-. $

Yet both distributions satisfy the _same_ recursion with the _same_ operator:

$ square_g R_(alpha+2)^+ = R_alpha^+, quad quad square_g R_(alpha+2)^- = R_alpha^-. $

This is BGP Proposition 1.2.4. The $plus.minus$ label appears on $R$, not on $square_g$.

The extraction map $cal(E)$ reads off the local differential operator from the kernel's singular structure, ultimately from the characteristic variety. Since the characteristic variety --- the light cone in cotangent space --- is the _same_ for both causal branches, $cal(E)$ necessarily extracts the same operator:

$ cal(E)_("principal") (R_alpha^+) = cal(E)_("principal") (R_alpha^-) = square_g. $

The reason is structural: $square_g$ is a _local_ differential operator. Locality means it depends only on the germ of its argument at a point. It cannot detect whether the kernel's support extends into the future ($J^+$) or the past ($J^-$). The principal symbol $sigma_2(square_g)(x, xi) = g^(mu nu) xi_mu xi_nu$ is a pointwise algebraic object determined by the metric at $x$, not by any global property of a Green kernel.

The d'Alembertian $square_g = 1 / sqrt(|g|) partial_mu (sqrt(|g|) g^(mu nu) partial_nu)$ is formally self-adjoint with respect to the Lorentzian volume measure, because the divergence form and the metric symmetry $g^(mu nu) = g^(nu mu)$ make the two integrations by parts symmetric. Therefore:

$ square_g^dagger = square_g. $

This completes SA-1.

=== SA-2: Reality of the lower-order coefficient

For the full operator $P = square_g - U$, formal self-adjointness requires $P^dagger = square_g - overline(U) = P$, hence $U = overline(U)$.

This follows from the definition of the real scalar sector. A real scalar field theory has $phi in C^infinity (M, RR)$ and source $J in C^infinity (M, RR)$. The operator $P$ must map real functions to real functions:

$ P : C^infinity (M, RR) arrow.r C^infinity (M, RR). $

Write $U = U_R + i U_I$ with $U_R, U_I$ real-valued. For any real test field $phi$,

$ P phi = square_g phi - U_R phi - i U_I phi. $

Since $square_g phi$ and $U_R phi$ are both real, we have $"Im"(P phi) = -U_I phi$. Reality preservation for arbitrary real $phi$ requires $U_I phi = 0$ for all $phi$, hence $U_I = 0$ pointwise. Therefore $U = overline(U)$.

This is not a smuggled assumption. It is the consistency condition for what it means to have a real scalar field theory: the equation-of-motion operator preserves the sector it governs.

=== The scalar self-adjointness theorem

Combining SA-1 and SA-2:

$ P^dagger = square_g^dagger - overline(U) = square_g - U = P. $

*Theorem 2 (Scalar Self-Adjointness).* _Let an admissible POT kernel in the Lorentzian Riesz class extract a local, second-order operator $P = square_g - U$ on a real scalar field. Then $P$ is formally self-adjoint._

Sections 4---6 therefore apply unconditionally to this sector: the action $S[phi]$, the Lagrangian $cal(L)$, the reciprocity identity, and the conserved solution pairing all exist and are derived, not postulated.

=== Generalized Conjecture SA

What remains conjectural is whether analogous sector-specific structures enforce the appropriate self-adjointness or Helmholtz conditions for:

- *Gauge theories*, where the operator involves gauge connections and the BRST/BV structure replaces simple self-adjointness.
- *Fermions*, where the Dirac operator $i gamma^mu D_mu - m$ is first-order, and the relevant condition is $gamma^0$-hermiticity rather than formal self-adjointness.
- *Nonlinear theories*, where the Helmholtz integrability conditions apply to the Fr\u{00E9}chet derivative of the field equations.

The scalar theorem provides a template: decompose self-adjointness into a principal-part statement (causal orientation invariance, which is structural and should generalize) and a lower-order statement (reality or hermiticity of coefficients, which depends on the sector's defining properties). Then prove each from the sector's own structure.

= Discussion

The analysis identifies conditions under which an action functional need not be independently postulated: it is the variational representation of a reciprocal projected operator.

The conventional explanatory chain runs:

$ S thick arrow.r thick delta S = 0 thick arrow.r thick "field equations". $

The results of this paper support a reversal:

$ "admissible projection" thick arrow.r thick "causal geometry" thick arrow.r thick K thick arrow.r^("SA-1 + SA-2") thick K = K^dagger thick arrow.r thick S thick arrow.r thick delta S = 0. $

For the real linear scalar sector, the entire chain is now proved. SA-1 (causal orientation invariance of the extraction map) is structural: the d'Alembertian is local, so it cannot detect whether the kernel is supported on the future or past light cone. SA-2 (reality of the lower-order coefficient) follows from the definition of a real scalar field theory: the operator must map $C^infinity (M, RR)$ to itself.

For this sector, the following is a theorem rather than a conjecture:

#quote[_For the real scalar sector generated by the Lorentzian Riesz construction, stationary action follows from coexistence._]

Note the careful phrasing: _stationary_ action, not _least_ action. The mathematics proves stationarity of the functional. In Lorentzian signature the extremum need not be a minimum.

The result should be compared with three related programs:

- *Ehlers---Pirani---Schild* [EPS1972] reconstruct Lorentzian geometry from observable structures (light rays, free-fall trajectories) but do not address the existence of an action.
- *Jacobson* [Jacobson1995, Jacobson2016] derives the Einstein equation from thermodynamic or entanglement equilibrium conditions, bypassing the action entirely. The field equations are primary.
- *Lovelock* [Lovelock1969] proves that in four dimensions, the Einstein---Hilbert action is the unique second-order gravitational action, given Lorentzian signature. This provides enormous rigidity once geometry is established, but takes the signature as given.

None of these assembles the complete chain from a cross-sector coherence postulate through Witt index to self-adjointness to action. The inverse problem of the calculus of variations (Helmholtz [Helmholtz1887], Vainberg [Vainberg1964], Tonti [Tonti1968]) establishes the self-adjointness $arrow.l.r.double$ variational equivalence but does not ask _where_ self-adjointness comes from physically.

*Scope and limitations.* This paper treats the scalar case: a real scalar field governed by a second-order linear operator. Extensions to: (a) the Dirac operator (first-order, formally self-adjoint, characteristic cone via $gamma^mu xi_mu$), (b) gauge theories (BRST/BV structure), (c) nonlinear theories (Helmholtz conditions on the Fr\u{00E9}chet derivative), and (d) the gravitational field (Lovelock rigidity) are natural next steps but are left for future work.

The particle action --- $S[x] = -m c integral d s$, uniquely determined by Lorentzian metric plus reparametrization invariance --- follows a different logical route (homogeneity degree argument rather than operator self-adjointness) and is recorded in the companion theory file but not included in the main argument.

*The research target.* For the real linear scalar sector, the principle of stationary action has been shown to follow from the Lorentzian Riesz construction and the reality of the scalar field. The remaining open problem is whether the appropriate self-adjointness or Helmholtz conditions hold for gauge fields (where the operator involves gauge connections and BRST structure), fermions (where the Dirac operator is first-order), and nonlinear theories (where the Helmholtz conditions apply to the Fr\u{00E9}chet derivative). This is the generalized Conjecture SA. The scalar theorem provides the template: decompose self-adjointness into a principal-part statement (causal orientation invariance) and a lower-order statement (reality/hermiticity of coefficients), then prove each from the sector's defining properties.



#heading(numbering: none)[References]
#set text(size: 9pt)
#par(hanging-indent: 1.5em)[\[Atik2026a\] Atik, E. Conformal Reconstruction from Projection Kernels: Minimal Microlocal Signatures for Emergent Lorentzian Geometry. kleis.io/papers (2026). Formal companion: theories/pot_causal_reconstruction.kleis.]

#par(hanging-indent: 1.5em)[\[Atik2026b\] Atik, E. Effective Functional Definition Audit. kleis.io/theories (2026). Formal companion: theories/pot_gravity_effective_functional.kleis.]

#par(hanging-indent: 1.5em)[\[Atik2026c\] Atik, E. The Bridge Identity. kleis.io/papers (2025). Formal companion: theories/pot_bridge_identity.kleis.]

#par(hanging-indent: 1.5em)[\[EPS1972\] Ehlers, J., Pirani, F. A. E., Schild, A. The geometry of free fall and light propagation. In General Relativity (Synge Festschrift), Clarendon Press (1972). Republished: Gen. Relativ. Gravit. 44, 1587 (2012).]

#par(hanging-indent: 1.5em)[\[Jacobson1995\] Jacobson, T. Thermodynamics of spacetime: The Einstein equation of state. Phys. Rev. Lett. 75, 1260 (1995).]

#par(hanging-indent: 1.5em)[\[Jacobson2016\] Jacobson, T. Entanglement equilibrium and the Einstein equation. Phys. Rev. Lett. 116, 201101 (2016).]

#par(hanging-indent: 1.5em)[\[Lovelock1969\] Lovelock, D. The uniqueness of the Einstein field equations in a four-dimensional space. Arch. Rational Mech. Anal. 33, 54 (1969).]

#par(hanging-indent: 1.5em)[\[Helmholtz1887\] von Helmholtz, H. Ueber die physikalische Bedeutung des Princips der kleinsten Wirkung. J. Reine Angew. Math. 100, 137 (1887).]

#par(hanging-indent: 1.5em)[\[Vainberg1964\] Vainberg, M. M. Variational Methods for the Study of Nonlinear Operators. Holden-Day, San Francisco (1964).]

#par(hanging-indent: 1.5em)[\[Tonti1968\] Tonti, E. Variational formulation for linear equations of mathematical physics. Atti Accad. Naz. Lincei 44, 75 (1968).]

#par(hanging-indent: 1.5em)[\[Douglas1941\] Douglas, J. Solution of the inverse problem of the calculus of variations. Trans. Amer. Math. Soc. 50, 71 (1941).]

#par(hanging-indent: 1.5em)[\[Finster2026\] Finster, F., Kindermann, A. A Geometric Derivation of the Einstein Equations from the Causal Action Principle. arXiv:2607.13871 (2026).]



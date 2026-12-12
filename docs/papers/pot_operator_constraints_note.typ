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
  #text(size: 17pt, weight: "bold")[Operator Constraints from Kernel Geometry: A Status Report]
  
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
      #text(size: 10pt)[Four results in the projected-ontology program are placed in a common methodological frame. For a real scalar field, the causal kernel extraction forces formal self-adjointness of the physical operator and therefore the existence of a stationary-action principle. For a spinor field, the same kernel architecture forces the principal symbol into the Clifford algebra class. For the gauge/vector sector, two complementary results address the emergence of connection structure: lifting the Riesz kernel to a trivial vector bundle and localizing an internal symmetry forces connection transformation structure and curvature kinematics [Atik2026f]; separately, a projection-selected invisible subgroup intersects the kernel commutant and, under fiberwise locality, inherits transport covariance upon localization [Atik2026g]. A product-witness construction further establishes that $"SU"(3) times "SU"(2) times U(1)$ is concretely realizable within the projection/kernel architecture with a Riesz-factor kernel: tensor-factor structure derives the compatibility hypotheses, a free principal orbit quotient fixes $G_Q = H$, and the product assembly gives $G_(Q,K) tilde.equiv H$ (35 Z3-verified atomic examples across five files) [Atik2026h]. The Riesz kernel constrains spacetime physics strongly --- different $alpha$-sectors produce specific radial behavior --- while leaving internal multiplicity structure unconstrained, so the same kernel family accommodates both the astrophysical and gauge-theoretic settings. None of these results derives specific equations of motion or selects a unique gauge group. They constrain the mathematical form that dynamics must take and establish that the observed Standard Model gauge group fits naturally into the projection/kernel architecture. A subsequent all-orders theorem [Atik2026i] closes one natural route toward gauge dynamics: the transported free-Riesz family recursion, under the formal Riesz coincidence functional, produces no differential constraint on the connection at any jet order. The free-family recursion coherence is purely kinematical. This note describes the emerging pattern and identifies the remaining open questions: gauge group selection and the identification of the intrinsic operator/projection admissibility condition that exposes gauge dynamics.]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* projected ontology, operator constraints, causal kernel, variational principle, Clifford algebra, gauge sector]

#v(1em)


= The Pattern

The projected-ontology program (POT) asks whether the mathematical structures of fundamental physics are forced by a single architectural requirement: that distinct physical sectors project onto one common causal geometry [Atik2026a].

This question can be pursued at several levels. At the most ambitious level, one would derive specific equations of motion --- the Einstein equation, the Dirac equation, the Yang--Mills equation --- from the kernel architecture alone. We have not done that. Instead, we have been working one level upstream, asking what structural constraints the kernel imposes on the space of _admissible operators_ before dynamics is even formulated.

Two sectors have now been completed:

#table(
  columns: 3,
  align: (left, left, left),
  [*Sector*], [*Question*], [*Answer*],
  [Scalar], [Must the operator support a variational formulation?], [Yes: self-adjointness is forced [Atik2026a]],
  [Fermion], [Must the principal symbol carry a specific algebra?], [Yes: Clifford is forced [Atik2026b]],
  [Gauge/vector], [Must the operator carry internal symmetry structure?], [Kinematics derived [Atik2026f]; SM gauge realizability established [Atik2026h]; instantiation constraints and dynamics open],
)

In both cases, the conventional explanatory direction is reversed. Standard formulations begin with the mathematical structure --- an action, a Clifford bundle --- and derive consequences. The kernel program begins with causal compatibility and discovers the structure as a consequence.

The results sit at the boundary between geometry and dynamics. The original hope was a single linear chain:
$ "kernel geometry" arrow.r "admissible operator structure" arrow.r "variational/algebraic constraints" arrow.r "dynamics". $

The actual architecture has turned out to be more branched. From kernel/transport/projection constraints, several distinct structural consequences emerge:

- Self-adjointness $arrow.r$ action representation (scalar sector),
- Clifford structure (fermionic sector),
- Connection/curvature kinematics (gauge sector),
- Free-family recursion coherence $arrow.r$ all-orders kinematical identity [Atik2026i].

Dynamics is not simply "the next box." The all-orders Riesz coherence theorem [Atik2026i] establishes that one very natural arrow toward that box --- extracting a gauge-connection equation from the transported free Riesz recursion --- is identically empty. The remaining route to dynamics must therefore pass through the physical operator relation ($P G^(plus.minus) = I$) or the composed observable ($Q compose K$), not through bare family-recursion coherence.

= What the Two Results Actually Say

=== The scalar sector

For a real scalar field whose dynamics are extracted from an admissible Lorentzian Riesz kernel, the physical operator $P = square_g - U$ is formally self-adjoint [Atik2026a]. Self-adjointness implies:

+ A natural quadratic action functional $S[phi]$ whose stationary points reproduce $P phi = J$.
+ A Green/Lagrange reciprocity identity.
+ A conserved bilinear pairing on the solution space.

The Lagrangian density $cal(L) = -1\/2 sqrt(|g|)(g^(mu nu) partial_mu phi partial_nu phi + U phi^2)$ is derived by integration by parts, and the Euler--Lagrange equation recovers the original operator. The result does not determine $U$ --- that is dynamics. It establishes that whatever $U$ turns out to be, the operator admits a variational formulation.

=== The fermionic sector

For a spinor field in four Lorentzian dimensions, the kernel architecture forces the principal symbol into the Clifford algebra class [Atik2026b]. The proof proceeds by:

+ *Representation selection:* a four-dimensional complex $"Spin"^+(1,3)$-module admitting a nonzero equivariant vector symbol is uniquely the Dirac representation $S_L plus.o S_R$.
+ *Multiplicity-one:* Schur's lemma restricts the symbol to the two canonical Weyl intertwiners.
+ *Quadratic identity:* a symmetric-square decomposition derives $sigma overline(sigma) = q I_2$ from representation theory, not from Clifford algebra.
+ *Normalization:* the characteristic determinant forces $A(xi)^2 = epsilon q(xi) I_4$ with $epsilon = plus.minus 1$.

The result does not determine the mass, coupling constants, or interaction structure --- that is dynamics. It establishes that whatever first-order operator the kernel extracts, its principal symbol must satisfy Clifford multiplication.

=== The common structure

Both results have the same logical shape:

$ "causal kernel" arrow.r "extracted operator" arrow.r "structural constraint on operator class". $

The scalar constraint (self-adjointness) says the operator must admit an action. The fermionic constraint (Clifford symbol) says the operator must be Dirac-type. Neither says which particular operator nature chooses within that class.

= Why Spinors Were the Natural Second Test

The scalar sector involves the trivial Lorentz representation $(0, 0)$. The question "what algebra must the operator carry?" does not arise for a scalar --- there are no matrix-valued coefficients. The simplest nontrivial representation is spin-$1\/2$.

Going from scalar to spinor changes the mathematical problem qualitatively:

$ "second-order scalar operator" quad arrow.r quad "matrix-valued first-order symbol". $

This raises a question that has no scalar analogue: what algebra must the coefficient matrices $A^mu$ satisfy? The answer turns out to be Clifford.

Two additional features made spinors an ideal test:

*Shared geometry.* The scalar sector had already fixed the quadratic form $q(xi) = g^(mu nu) xi_mu xi_nu$. The Zeroth Postulate requires all sectors to inhabit the same causal geometry. The fermionic characteristic structure therefore had to encounter the same $q$:
$ det A(xi) = q(xi)^2. $
The two sectors meet at $q$. If the fermionic kernel had required an unrelated geometry, the program would have faced a serious problem.

*Minimal extra structure.* The gauge/vector sector $(1\/2, 1\/2)$ immediately brings gauge redundancy, constraints, quotient spaces, and the distinction between longitudinal and transverse modes. Disentangling what comes from the kernel and what comes from gauge machinery would be considerably harder. The spin-$1\/2$ sector avoids these complications while still being representation-theoretically nontrivial.

= The Gauge Sector

The natural progression is:
$ (0, 0) arrow.r (1\/2, 0) plus.o (0, 1\/2) arrow.r (1\/2, 1\/2) arrow.r dots.c $

=== Connection kinematics from kernel equivariance

A recent result [Atik2026f] addresses the gauge sector from a different direction than the projection-fiber framework. Starting from the Lorentzian Riesz convolution family $K_alpha$, lifting to a trivial vector bundle $E = M times V$ via $K_(alpha,E) = K_alpha times.o I_V$, and localizing an internal symmetry $U arrow.r U(x)$, the derivation proceeds:

+ Every constant fiber automorphism commutes with $K_(alpha,E)$: $"Aut"(V) subset C_("op")(K_(alpha,E))$.
+ Localization breaks equivariance: the bare kernel and local symmetry are algebraically incompatible.
+ Among multiplicative fiber completions, local equivariance is _equivalent_ to the transformation law $M'(x,y) = U(x) M(x,y) U(y)^(-1)$ (39 Z3-checked claims).
+ The first jet of $M$ transforms as $B'_mu = U B_mu U^(-1) - (partial_mu U) U^(-1)$ --- the connection transformation law.
+ Path-dependent loop transport yields curvature $C_(mu nu) = partial_mu B_nu - partial_nu B_mu + [B_mu, B_nu]$ transforming in the adjoint.

The three-sector pattern is now:
$ "scalar:" quad & "projection coherence" arrow.double "self-adjointness\/action", \
"spinor:" quad & "kernel geometry + covariance" arrow.double "Clifford structure", \
"gauge:" quad & "kernel equivariance + projection bridge" arrow.double "connection\/curvature kinematics". $

A companion result [Atik2026g] closes the question of how projection-fiber gauge freedom and kernel equivariance meet. For a projection $Q : cal(V) arrow.r cal(O)$, the pointwise observable stabilizer $G_Q = {U : Q(U x) = Q(x)}$ is the projection-selected invisible subgroup. For the componentwise scalar kernel $K_(alpha,E) = K_alpha times.o I_V$, the kernel commutant is all of $"Aut"(V)$, so $G_(Q,K) = G_Q inter G_K = G_Q$: the kernel imposes no further global constraint. Under a fiberwise locality hypothesis on $Q$, these global symmetries extend to spacetime-dependent transformations while remaining invisible; kernel equivariance then forces the two-point covariance law $M'(x,y) = U(x) M(x,y) U(y)^(-1)$.

The gauge-sector status is now:

#table(
  columns: 2,
  align: (left, left),
  [*Gauge kinematics*], [Derived: connection transformation law + curvature structure [Atik2026f]],
  [*Projection--kernel bridge*], [Established: $G_(Q,K) = G_Q$ for scalar lift; projection selects, kernel transports [Atik2026g]],
  [*Global-to-local*], [Established under fiberwise locality + evaluation surjectivity [Atik2026g]],
  [*SM gauge realizability*], [Established: $G_(Q,K) tilde.equiv "SU"(3) times "SU"(2) times U(1)$ with Riesz kernel [Atik2026h]],
  [*Free-Riesz dynamics route*], [Closed: all-orders kinematical cancellation under $cal(S)_(alpha+2)$ [Atik2026i]],
  [*Gauge-structure instantiation*], [Open: what constrains which observable internal structures are instantiated under $Q$; SM realizability does not imply unique or ontological group selection],
  [*Gauge dynamics*], [Open: which intrinsic admissibility condition on $Q compose K$ exposes gauge dynamics],
)

=== Projection fibers and gauge freedom

The gauge/vector sector is also not virgin territory from the projection-fiber side. A substantial thread running through the POT corpus already identifies projection fibers --- the preimages $"Fib"(o) = Q^(-1)(o)$ of a projection map --- as the structural mechanism behind gauge freedom. Several earlier papers develop this explicitly:

- The _projection fiber_ framework formalizes gauge equivalence as non-injectivity of projection: distinct latent realizations $x_1 eq.not x_2$ map to the same observable $Q(x_1) = Q(x_2)$ [Atik2026c].
- A separate paper derives $d^2 = 0$ plus the POT admissibility conditions as sufficient to produce Maxwell structure, classifying electrodynamics as an admissible gauge sector [Atik2026d].
- The non-Abelian extension identifies the admissibility defect with the Lie bracket, connecting fiber non-invariance to confinement [Atik2026e].

The gauge concept also surfaces in less obvious places: the gravity paper distinguishes physical invariants from formulation fibers; the factorization paper interprets those fibers as different factorizations over the same observable content; the Navier--Stokes epilogue identifies the ambiguity in recovering velocity from vorticity as a null-space phenomenon and draws the explicit analogy
$ "fluid gradient freedom" quad lr(arrow.l.r) quad "EM exact-form freedom" quad lr(arrow.l.r) quad "Yang--Mills gauge freedom", $
with the general interpretation that gauge freedom is associated with what the relevant projection cannot distinguish.

The bridge result [Atik2026g] now partially answers the convergence question. For the componentwise scalar kernel, the two mechanisms compose cleanly:

$ Q arrow.r G_Q^("global") arrow.r^("locality") cal(G)_Q^("local") arrow.r^("kernel inter") G_(Q,K) = G_Q arrow.r^("equivariance") M' = U_x M U_y^(-1) arrow.r B'_mu arrow.r C_(mu nu). $

Projection selects which internal transformations are invisible ($G_Q$); kernel equivariance determines how those transformations must be transported when localized (the covariance law). The map $Q arrow.bar G_Q$ is monotone nondecreasing under projection coarsening: more information loss implies no less gauge freedom.

The updated progression is:
$ "scalar:" quad & "projection coherence" arrow.double "self-adjointness/action", \
"spinor:" quad & "kernel geometry + covariance" arrow.double "Clifford structure", \
"gauge:" quad & "projection selection + kernel equivariance" arrow.double "connection/curvature kinematics". $

The third line is now a theorem rather than a question mark, at least for the scalar bundle lift under fiberwise locality. It has 18 + 39 Z3-checked claims across two companion files plus the bridge theory.

=== Standard Model gauge realizability

The natural question after establishing the bridge is whether the architecture is broad enough to accommodate the observed gauge group. A product-witness construction [Atik2026h] answers affirmatively.

The construction proceeds in layers. First, abstract subgroup realizability: for any $H lt.eq G$ acting freely on a principal space $P$, the orbit projection $Q_H : P arrow.r P\/H$ has stabilizer $G_Q = H$. This is the free-action orbit theorem.

For the Standard Model, one takes $W = bb(C)^5 = bb(C)^3 plus.o bb(C)^2$ with the faithful representation
$ rho(g_3, g_2, z) = op("diag")(z dot.op g_3, z dot.op g_2), $
where $g_3 in "SU"(3)$, $g_2 in "SU"(2)$, $z in U(1)$. Faithfulness follows from $z g_3 = I_3, z g_2 = I_2$ implying $z^3 = 1, z^2 = 1$, hence $z = 1$ and $g_3 = g_2 = I$.

The combined fiber is $X = (S times.o W) times P$, where $S times.o W$ is the matter/Clifford fiber and $P = "GL"(W)$ is the free principal realization space. The group acts diagonally: $g dot.op (psi, p) = ((I_S times.o rho(g)) psi, g p)$. The projection $Q_H (psi, p) = [p]_H$ depends only on $P$ (matter-blindness), so the stabilizer computation reduces to the free-action case.

The compatibility hypotheses are then derived rather than assumed. The tensor-factor algebra gives
$ [K_S times.o I_W, I_S times.o rho(h)] = 0 quad forall h in H, $
from the elementary commutation theorem $(A times.o I)(I times.o B) = (I times.o B)(A times.o I)$. This discharges the kernel compatibility hypothesis. The same algebraic fact discharges Clifford compatibility: $A(xi) = gamma(xi) times.o I_W$ commutes with $I_S times.o rho(h)$ because they act on different tensor factors.

The layered proof gives:
$ "free principal orbit quotient" &arrow.double G_Q = H, \
"tensor-factor Clifford theorem" &arrow.double H subset.eq G_A^("strict"), \
"tensor-factor kernel theorem" &arrow.double H subset.eq G_K, \
"product assembly" &arrow.double G_(Q,K) = H. $

The result is supported by 35 Z3-verified atomic examples across five companion files, including six examples in the tensor-factor discharge theory. Audit removal of the tensor-composition axiom yields a clean counterexample, confirming that it is load-bearing. Removal of the fiber-inverse structure remains solver-inconclusive due to memory exhaustion, with no rapid alternative proof detected.

=== The division of labor

The realizability construction reveals a structural feature of the Riesz kernel architecture that was not apparent from the individual sector analyses.

The scalar Riesz lift $K_(alpha,E) = K_alpha times.o I_(S times.o W)$ is internally nonselective: its operator commutant includes _all_ of $"GL"(W)$. This is not a weakness --- it is complementary to the kernel's nontrivial spacetime structure. In the gravitational analysis, different $alpha$-sectors of the Riesz family produce specific radial behavior: Newtonian gravity in the solar-system sector and flat rotation curves in the galactic sector. In the internal direction, the tensor-factor structure leaves room for the familiar gauge architecture.

The emerging division of labor is:
#table(
  columns: 2,
  align: (left, left),
  [*Riesz index / kernel geometry*], [spacetime and scale behavior],
  [*Clifford structure*], [spinor architecture],
  [*Projection $Q$*], [observable internal equivalence $G_Q$],
  [*Multiplicity $W$*], [room for internal gauge representations],
)

One kernel family accommodates Newtonian gravity in the solar-system sector, flat rotation curves in the galactic sector, and Standard Model gauge architecture. These pieces of familiar physics occupy different structural aspects of the same kernel--projection architecture without being inserted into the same place by hand. The Riesz kernel constrains spacetime physics strongly without unnecessarily constraining internal physics.

=== What remains open

What remains genuinely open is sharper than the original question. It is no longer _whether_ the Standard Model gauge group fits into the POT architecture --- it does. The open questions are now:

+ What determines which mathematical structures are instantiated under a particular projection? The Standard Model gauge group is part of the mathematical representation employed by an empirically adequate theory; its realizability within POT does not by itself imply that this Lie group is an ontological primitive. The open problem is not selection of a specific group but understanding what constrains the instantiation of observable structures from a large realization space.
+ Whether the additional structures physicists already know about --- chirality, representation content, anomaly cancellation, hypercharge assignments, generations, Higgs representations --- interact with POT strongly enough to narrow the realization space.
+ Whether non-scalar kernels provide further reduction of $G_(Q,K)$.
+ Which intrinsic operator/projection admissibility condition exposes the dynamics already carried by the physical kernel construction. The all-orders coherence theorem [Atik2026i] rules out extracting Yang--Mills dynamics as a coincidence obstruction of the transported free-Riesz recursion under the formal Riesz coincidence functional; it does not rule out dynamical operator relations ($P G^(plus.minus) = I$) or dynamics encoded in the physical $Q compose K$ composition.

= Scope and Limitations

Several things should be stated plainly.

*This is not a derivation of dynamics.* Neither the scalar nor the fermionic result determines specific equations of motion. The scalar result does not derive the Klein--Gordon mass or any interaction potential. The fermionic result does not derive the electron mass, electromagnetic coupling, or any particular Dirac equation. The scalar self-adjointness result gives a stationary-action _representation_ of whatever operator the kernel determines; the gauge kinematics result gives connection/curvature structure but the free Riesz recursion produces no gauge equation under the formal coincidence functional [Atik2026i]. These results constrain the _form_ that dynamics must take, not its content.

*This is not a claim of novelty for the ingredients.* The mathematical tools --- Clebsch--Gordan decomposition, Schur's lemma, Cayley--Hamilton, Helmholtz conditions, Green-hyperbolic theory --- are standard. The claim is about the synthesis: that starting from kernel geometry and applying these tools in sequence produces forcing theorems for structures that physics normally introduces as definitions.

*This is not yet a theory of nature.* A research program that constrains operator classes is interesting mathematics and potentially interesting physics, but it does not predict new phenomena, explain existing measurements, or improve computational methods. The scientific value, if any, lies downstream: if kernel constraints eventually narrow the space of admissible theories enough to make contact with observation.

*The gauge sector is partially resolved; SM gauge realizability is established but selection is open.* The kernel equivariance result [Atik2026f] establishes a kinematical forcing theorem: connection transformation structure and curvature are forced by local equivariance of a bundle-valued convolution operator (39 Z3-checked claims). A subsequent bridge result [Atik2026g] shows that the projection-fiber mechanism and the kernel-equivariance mechanism converge: for the componentwise scalar lift, $G_(Q,K) = G_Q$. A product-witness construction [Atik2026h] further establishes that $"SU"(3) times "SU"(2) times U(1)$ is concretely realizable within this architecture with a Riesz-factor kernel (35 Z3-verified atomic examples, with compatibility hypotheses derived from tensor-factor structure). The gauge-group architecture used by an empirically adequate theory fits naturally into the projection/kernel framework rather than being bolted on. The remaining open problems are: (i) what determines which mathematical structures are instantiated under a particular projection --- the Riesz kernel is maximally permissive internally ($G_K = G$ for the scalar lift), so all subgroup discrimination comes from $Q$; (ii) whether non-scalar bundle kernels further reduce $G_(Q,K)$; and (iii) which intrinsic admissibility condition on the physical composition $Q compose K$ exposes gauge dynamics. The all-orders Riesz coherence theorem [Atik2026i] has closed the route through transported free-family recursion; the remaining candidates are the Green-operator relation ($P G^(plus.minus) = I$) and admissibility constraints on $Q compose K$ itself.







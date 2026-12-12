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
  #text(size: 17pt, weight: "bold")[Research Status Report: Persistent Identity in Projected Ontology Theory]
  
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
      #text(size: 10pt)[This report documents the complete research trajectory from stability analysis to persistent identity in the $K$--$Q$ projection framework (Projected Ontology Theory). The investigation began with the question 'stable *what*?' --- stability predicates require a referent whose robustness they test, but the linear scalar sector provides no canonical such referent. Through systematic obstruction analysis (S3--B3), positive-control calibration against known classical physics (D1--D2), carrier availability audits (E1--E2), reconstruction analysis (F1--F3), and architectural correction (G1), the investigation converges on a theorem-level result: *persistent identity is a transport-preserved sufficiently separating invariant*. The physical sector supplies the invariant content ($I$, $N$, $cal(M)_("vac")$); POT supplies the admissible transport architecture ($T$). Stability then applies to manifestations of already-identified persistent classes, rather than defining those classes. All 83 structural results are Z3-verified in `theories/pot_virtual_work_stability.kleis`.]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* persistent identity, objecthood, projected ontology, stability, transport, sector invariant, topological charge, soliton, formal verification]

#v(1em)


= Executive Summary

The central result of this investigation is:

$ "Persistent identity" = "transport-preserved sufficiently separating invariant." $

The architectural division:
- *Physical sector* supplies the identity content: invariant $I$, topological charge $N$, vacuum manifold $cal(M)_("vac")$, constitutive structure $cal(W)$.
- *POT* supplies the admissible transport framework: morphisms $T_a : cal(M) -> cal(M)$ with $T_b compose T_a = T_(a+b)$ and $T_0 = "id"$.

The objecthood condition:
$ I(T_a m) = I(m) $
for admissible transport, yielding persistent identity classes $[m]_I = {T_a m : a "admissible"}$.

*Stability does not create identity; it tests the robustness of its manifestations.*

The investigation is closed at 83 Z3-verified examples across 14 sections (S3 through G1).

= The Arc: From Stability to Identity

The investigation began with a natural question within the POT stability program: *stable what?*

Spectral stability, variational stability, and bounded-response conditions are legitimate mathematical predicates, but they require a referent --- an object whose manifestations are being tested for robustness. The linear scalar sector provides field configurations, energy measures, and causal propagation, but none of these canonically individuate a persistent thing.

The investigation proceeded through five phases:

+ *Obstruction analysis* (S3--B3, C1): Systematic search for POT-native objecthood carriers. Causal localization, spectral measures, $Q$-fiber enrichment, Green covariance, and admissibility conditions were tested and found insufficient. The Scalar Causal-Net Theorem established the positive result (causal propagation induces the regional presymplectic net), while the Scalar Objecthood Obstruction established the negative (that net does not generate persistent objects). Named obstructions: Scalar Objecthood Obstruction (causal net $arrow.double.not$ identity), Lower-Order Source Obstruction ($V$-gap), Kernel--Green Identification Obstruction, Hadamard-Data Availability Obstruction, Physical-Kernel Availability Obstruction, Null-Class Availability Obstruction.

+ *Positive-control calibration* (D1--D2): Classical field theories with known persistent objects (topological solitons, integrable systems) were used to identify the mathematical carriers of identity. D1 established that topological charge gives persistent sector identity but not individual identity. D2 showed that individual identity requires a constituent-resolving invariant plus transport morphisms, with a natural permutation obstruction for identical objects.

+ *Carrier availability audit* (E1--E2): Live-corpus audit of the four D-series ingredients against POT. Result: $T$ earned (kernel equivariance), $cal(M)_("vac")$, $N$, $I$ not earned. Critical typing correction: the zeroth-order operator endomorphism $V_("op")$ is Hessian data of a richer nonlinear structure $cal(W)$, not the structure itself.

+ *Reconstruction analysis* (F1--F3): Explored whether the missing nonlinear structure could be reconstructed from POT-native data. The Hessian-family integration route (F1) requires a background-indexed operator family. The Fréchet-derivative construction (F2) is canonical but yields a linearized operator, not a Green inverse. The equation-map identification (F3) requires POT to supply a nonlinear residual $F[phi]$ whose zero locus is the field equation --- but no such map has equation-map typing in the current corpus.

+ *Architectural correction* (G1): The reconstruction failures (F-series) are not defects in POT. They reflect the correct separation of responsibilities: POT constrains how physical sectors can be realized, but does not uniquely generate every sector-specific dynamical law. The final theorem joins sector-supplied invariants to POT-supplied transport.

= Obstruction Ledger

The following named obstructions were established during the investigation. Each represents a structural impossibility result, verified by Z3 countermodel or conditional proof.

*S3 Obstructions (causal net / scalar sector):*
- Scalar Causal-Net Theorem: causal propagation canonically induces the regional presymplectic/local observable net (positive, 7 examples).
- Scalar Objecthood Obstruction: that causal local net, even with linear dynamics and symplectic structure, does not by itself generate a persistent object sector.
- Enriched descent obstructions: $Q$-fiber restriction does not automatically produce identity-enriched localization (3 examples).
- Green covariance obstruction: covariance condition $V' U = U V$ is not derivable from presently earned upstream structures (4 examples, including Z3 countermodel).

*C1 Obstructions (constructive phase):*
- Causal-support predicates are $V$-blind (cannot distinguish lower-order terms).
- Self-adjointness is insufficient for $V$-selection.
- Null-Class Availability Obstruction: no independently typed class of lower-order deformations serves as Q-null deformations for the resolvent-based admissibility candidate.

*E--F Obstructions (carrier/reconstruction):*
- $cal(M)_("vac")$, $N$, $I$ not earned from POT kinematic data (E1).
- $V_("op") arrow.double.not cal(W)$: single Hessian underdetermines nonlinear potential (E2.3).
- Background-Family Availability Obstruction: POT does not supply $phi |-> G^(plus.minus)[phi]$ (F1.4--F1.5).
- Equation-Map Availability Obstruction: $K_("prod") eq.not F_("eq")$ throughout corpus (F3.7).

All obstructions are recorded in `theories/pot_virtual_work_stability.kleis` with Z3-verified structural tests.

= Positive Results

*D1: Persistent Topological-Class Theorem* (7 examples). The classical 1+1-dimensional double-well scalar theory ($phi^4$ kink) provides a clean positive control. Topological charge $N$ separates sectors, is preserved under evolution, localizes energy, and is transportable. The separation audit (D1.6) confirms that $N$ alone does not identify individuals.

*D2: Transported Individual-Class Calibration* (7 examples). The $phi^4$ one-kink moduli supply conditional individual persistence: transport composes ($T_b compose T_a = T_(a+b)$), preserves sector, changes localization, and connects history. The sine-Gordon inverse-scattering example provides a stronger positive control: isospectral scattering eigenvalues $lambda_i$ are persistent constituent-level labels that survive interactions. The permutation obstruction (D2.7) for intrinsically identical constituents is a correct physical feature, not a defect.

*G1: Sector-Invariant Transport Theorem* (7 examples). The capstone result. Given a sector-supplied invariant $I$ and POT-supplied composable transport $T$, transport-invariance $I(T_a m) = I(m)$ yields persistent identity along any composed chain:
$ T(T(m, a), b) = T(m, a + b) quad and quad I(T(m, a + b)) = I(m) quad arrow.double quad I(T(T(m, a), b)) = I(m). $

*F2--F3 partial positives:* The Fréchet-derivative construction $K_("eff")[phi] = D K_phi$ is canonical and automatically admissible. If $K$ is the nonlinear equation map $F$ with $F[phi] = 0$, then $D F_phi = P[phi]$. If $F$ is variational ($F = delta cal(W) slash delta phi$), the full Hessian reconstruction closes. These are constructive tools, even though the required equation-map typing is not presently earned in the corpus.

= The Sector-Invariant Transport Theorem

*Theorem.* Let a physical sector supply an invariant $I : cal(M) -> Lambda$ that is sufficiently separating for the class of objects under consideration, and let POT supply admissible transport morphisms $T_a : cal(M) -> cal(M)$ satisfying
$ T_b compose T_a = T_(a+b), quad T_0 = "id". $
If $I(T_a m) = I(m)$ for admissible transport, then along every finite composed transport chain
$ m arrow.r^(T_(a_1)) m_1 arrow.r^(T_(a_2)) dots.c arrow.r^(T_(a_n)) m_n, $
we have $I(m_n) = I(m)$.

The persistent identity class is therefore
$ [m]_I = { T_a m : a "admissible and" I(T_a m) = I(m) }. $

*Qualification (D2.7):* For individual identity, $I$ must be sufficiently separating. Intrinsically identical constituents (same $I$, same $N$, same history-class) remain identifiable only up to permutation. This is not an incompleteness; it reflects the absence of intrinsic physical information distinguishing the permutation.

*Architectural conclusion:*
- The sector determines the invariant.
- POT determines how admissible manifestations are related.
- Identity $eq.not$ stability. Stability tests whether a manifestation of an already-identified persistent class remains viable under perturbation.

G1.7 provides the algebraic kernel of the induction, verified by Z3:
$ T(T(m, a), b) = T(m, a + b) and I(T(m, a + b)) = I(m) arrow.double I(T(T(m, a), b)) = I(m). $

= Separation of Responsibilities

The F-series reconstruction analysis (F1--F3) explored whether the missing nonlinear/lower-order structure could be derived from POT-native data. The negative results are important not as failures but as characterizations of POT's correct architecture.

POT is not a universal dynamics generator. It does not claim that once the ontological framework is specified, every contingent dynamical law is analytically recoverable. The correct relationship is:
$ "POT constrains realization" eq.not "POT uniquely generates every realized law." $

Different physical sectors may legitimately contain different physical kernels, nonlinear functionals, constitutive relations, boundary data, and coupling information. POT's role is to constrain how such structures can exist and project --- not to manufacture them all from one master kernel.

This is analogous to the gauge-group discussion: POT does not derive $"SU"(3) times "SU"(2) times U(1)$ from pure ontology. It admits many possible symmetry structures, with our physical sector realizing one of them.

The separation also explains the early frustration with the scalar sector. The linear real scalar is nearly the worst possible sector for discovering objecthood: its vacuum manifold is connected (no topological sectors), its dynamics are linear (no coherent structures), and its field takes values in the contractible space $RR$ (no winding). The investigation was not failing to find objecthood in the scalar sector; it was correctly discovering that the scalar sector has very little objecthood to find.

*Ontology supplies the grammar; physical sectors supply the sentences.*

= Verification Summary

All structural results are verified by the Z3 SMT solver via the Kleis formal verification language. The authoritative theory file is `theories/pot_virtual_work_stability.kleis` with 83 passing examples.

#table(
  columns: (auto, auto),
  align: (left, center),
  stroke: 0.5pt,
  [*Section*], [*Count*],
  [APOT (S3, causal net)], [7],
  [B3a--b (enriched descent)], [3],
  [B3c (Green covariance)], [4],
  [Stability / dynamics], [4],
  [C1 harness], [5],
  [C1-A1 (typing + null-class)], [6],
  [D1 (kink sector persistence)], [7],
  [D2 (individual-class transport)], [7],
  [E1 (carrier availability audit)], [6],
  [E2 (lower-order typing audit)], [6],
  [F1 (reconstruction audit)], [7],
  [F2 (constructive composite-kernel)], [7],
  [F3 (linearization identification)], [7],
  [G1 (sector-invariant transport)], [7],
  table.hline(),
  [*Total*], [*83*],
)

Each example is either:
- An existential assertion ($exists$) verified SAT by Z3 (structural possibility),
- A universal/conditional assertion ($forall$) verified valid by Z3 (structural theorem), or
- A Z3 countermodel establishing structural independence (obstruction).

= What Remains Open

+ *The G1 transport-invariance condition.* The theorem assumes $I(T_a m) = I(m)$. Under what conditions on the sector and on POT's kernel-equivariant transport does this hold? A sufficient condition linking the algebraic structure of $T$ (fiber covariance) to invariance of specific classes of $I$ (topological charges, spectral data) would strengthen the result from conditional to derived.

+ *Constructive equation-map identification.* F3.7 showed that no current POT map has equation-map typing ($K_("prod") eq.not F_("eq")$). If the factorization $K = K_("univ") compose K_("dyn") compose K_("rep")$ could be developed to give $K_("dyn")$ explicit residual-map structure, the F1 Hessian-reconstruction route would activate.

+ *Multi-sector identity.* G1 addresses identity within a single sector. Cross-sector identification (e.g., particle--antiparticle, duality transformations) may require additional structure linking different sectors' invariants.

+ *Quantum extensions.* The entire investigation is classical. Quantum identity (indistinguishability, statistics, superselection) may modify the permutation obstruction (D2.7) and the notion of 'sufficiently separating.'

+ *Paper extraction.* The publishable paper is narrower than this report. Its thesis: causal localization and stability do not generate objecthood; known physics shows persistent identity requires invariant plus transport; POT supplies the transport; therefore sector-invariant transport yields persistent identity classes. The B--F chain becomes supporting analysis, not the main arc.







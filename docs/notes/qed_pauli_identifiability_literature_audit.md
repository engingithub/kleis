# QED Pauli Identifiability: Focused Literature Audit

## Question

For

\[
D_\kappa=\gamma^\mu\nabla_\mu+mI+\kappa\sigma^{\mu\nu}F_{\mu\nu},
\]

does equality of an associated second-order operator imply equality of the
Pauli coefficients? The second-order construction must be specified: the
literal square, the adjoint square, and a complementary sign-flipped product
are different maps.

## 1. Generalized Lichnerowicz/Weitzenbock formulas

Ackermann and Tolksdorf give an intrinsic generalized Lichnerowicz formula for
the square of a general Dirac operator on a Clifford module. A useful explicit
specialization is the canonical Laplace-type decomposition: every Laplace-type
operator has a unique connection and endomorphism in its Weitzenbock form.

For `D = L + Phi`, with `L = gamma^mu nabla_mu` and covariantly constant gamma
matrices, direct expansion gives

\[
D^2=L^2+\{\gamma^\mu,\Phi\}\nabla_\mu
       +\gamma^\mu\nabla_\mu\Phi+\Phi^2.
\]

Thus `Phi` changes both the induced connection and the second-order
endomorphism. Comparing only the raw zeroth-order term is insufficient.

Primary sources:

- T. Ackermann and J. Tolksdorf, *The generalized Lichnerowicz formula and
  analysis of Dirac operators*, arXiv:hep-th/9503153.
- J. Wu, Y. Wang, and Y. Wang, explicit generalized Lichnerowicz formulas,
  DOI: 10.1007/s44198-021-00009-6, especially equations (2.5)--(2.8).

## 2. Pauli endomorphism

Let `M = sigma^{mu nu} F_{mu nu}` and `Phi_k = m I + k M`. For the literal
same-sign square, the canonical connection shift is

\[
a_\mu(\kappa)=m\gamma_\mu+
\frac{\kappa}{2}\{\gamma_\mu,M\}.
\]

The canonical endomorphism is

\[
E_\kappa=E_L+\Phi_\kappa^2
+\frac12[\gamma^\mu,\nabla_\mu\Phi_\kappa]
-\frac14\{\gamma^\mu,\Phi_\kappa\}
          \{\gamma_\mu,\Phi_\kappa\}.
\]

In four dimensions,

\[
\{\gamma_\rho,M\}\propto
\gamma_{\rho\mu\nu}F^{\mu\nu}
\propto(*F)_{\rho\lambda}\gamma^\lambda\gamma_5.
\]

Consequently, on the full faithful Dirac bundle and at fixed background,
nonzero `F` makes the full second-order operator sensitive to `kappa` already
through its first-order coefficient. This is an algebraic deduction made in
QED-SPIN-2, not a theorem located in the surveyed literature.

The often-cited Persson paper (arXiv:math/0604066) concerns ordinary magnetic
Dirac operators and Pauli operators realized as their squares. It is not an
explicit computation of an anomalous zeroth-order Pauli coupling and should
not be cited as one.

## 3. Inverse problems and factorization

The surveyed inverse-problem results recover first-order Dirac potentials from
rich first-order data such as Weyl functions or boundary spectral/Cauchy data.
They do not establish injectivity of `D -> D^2` or of the restricted Pauli
family considered here.

- A. L. Sakhnovich, inverse problems for Dirac systems from Weyl functions,
  arXiv:1401.3605.
- Y. Kurylev and M. Lassas, inverse problems for Dirac-type operators from
  boundary data, DOI: 10.1016/j.aim.2008.10.016.

General nonuniqueness of squaring is immediate without fixed-symbol and
fixed-background restrictions (`D` and `-D` have the same square). The
restricted `kappa`-family therefore requires its own proof.

## 4. Heat and Hadamard coefficients

For a Laplace-type operator `P = -(nabla^2 + E)`, the local untraced heat
coefficients begin with `a_0 = I` and `a_2 = E + R I/6` (notation varies).
Higher coefficients contain `E^2`, derivatives of `E`, and curvature of the
canonical connection. Traced or integrated coefficients retain only traces and
integrals of these combinations and are not generally injective for `E`, much
less for the first-order factor `Phi`.

The full off-diagonal parametrix contains parallel transport for the canonical
connection, while the subsequent transport recursion contains `E`. Complete
bundle-valued local data may therefore identify the second-order operator, but
recovery of `Phi` remains a separate factorization/injectivity theorem.

Primary sources:

- D. V. Vassilevich, *Heat kernel expansion: user's manual*,
  arXiv:hep-th/0306138.
- C. Baer, N. Ginoux, and F. Pfaeffle, *Wave Equations on Lorentzian
  Manifolds and Quantization*, DOI: 10.4171/037.

## Outcome for POT

The literature does not select a value of `kappa`. It supplies the canonical
decomposition needed to pose the comparison correctly. The independent Kleis
calculation gives the conditional result:

\[
F\ne0\ \land\ P_{\kappa_1}=P_{\kappa_2}
\quad\Longrightarrow\quad \kappa_1=\kappa_2
\]

when `P` is the complete literal square (and likewise for the complete
complementary product with its own nonzero Clifford witness), at fixed gamma,
connection, and electromagnetic background. The result does not yet show that
POT observes the complete canonical pair. Under traced or otherwise projected
data, `kappa ~ -kappa` or stronger degeneracies may remain.

Exceptional cases must be stated by observation level:

- `F = 0`: complete non-identifiability of `kappa`;
- covariantly constant or null `F`: full-operator identification may survive
  while derivative terms or scalar invariants vanish;
- chiral restriction: a self-duality sector may act trivially;
- bundle automorphisms: equality must be replaced by the explicitly permitted
  POT equivalence relation.


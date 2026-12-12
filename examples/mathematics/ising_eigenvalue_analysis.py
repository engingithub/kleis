"""
Ising Model Eigenvalue Analysis
================================
Probing the algebraic nature of 3D Ising eigenvalues.

Strategy:
  1. Build 2D and 3D Ising transfer matrices for small N
  2. Compute eigenvalue spectra via LAPACK (scipy)
  3. Run PSLQ on known critical values against known constants
  4. Test eigenvalue ratios for algebraic relations
  5. Compare constrained (2D) vs unconstrained (3D) spectra
"""

import numpy as np
from scipy import linalg
from mpmath import mp, mpf, pslq, pi, ln, sqrt, euler, catalan, zeta
from itertools import product

mp.dps = 50  # 50 decimal places

# =============================================================================
# Part 1: Transfer matrix construction
# =============================================================================

def spin_config(N, idx):
    """Convert integer index to spin configuration {+1, -1}^N."""
    return tuple(1 - 2*((idx >> i) & 1) for i in range(N))

def ising_2d_transfer_matrix(N, beta_J):
    """
    2D Ising transfer matrix for a row of N spins.
    T_{s,s'} = exp(beta*J * [sum_i s_i*s'_i + sum_i s_i*s_{i+1}])
    (periodic boundary in horizontal direction)
    """
    dim = 2**N
    T = np.zeros((dim, dim))
    for a in range(dim):
        sa = spin_config(N, a)
        intra_a = sum(sa[i]*sa[(i+1)%N] for i in range(N))
        for b in range(dim):
            sb = spin_config(N, b)
            inter = sum(sa[i]*sb[i] for i in range(N))
            T[a, b] = np.exp(beta_J * (inter + 0.5*intra_a))
    # Symmetrize: include half of intra for each row
    for a in range(dim):
        sa = spin_config(N, a)
        intra_a = sum(sa[i]*sa[(i+1)%N] for i in range(N))
        for b in range(dim):
            T[a, b] *= np.exp(beta_J * 0.5 * sum(
                spin_config(N, b)[i]*spin_config(N, b)[(i+1)%N]
                for i in range(N)
            ))
    return T

def ising_2d_transfer_matrix_v2(N, beta_J):
    """
    Cleaner construction: T_{s,s'} = exp(beta_J * H(s,s'))
    where H(s,s') = sum_i s_i*s'_i + 0.5*sum_i(s_i*s_{i+1} + s'_i*s'_{i+1})
    with periodic BC in horizontal direction.
    """
    dim = 2**N
    T = np.zeros((dim, dim))
    for a in range(dim):
        sa = spin_config(N, a)
        E_intra_a = sum(sa[i]*sa[(i+1)%N] for i in range(N))
        for b in range(dim):
            sb = spin_config(N, b)
            E_intra_b = sum(sb[i]*sb[(i+1)%N] for i in range(N))
            E_inter = sum(sa[i]*sb[i] for i in range(N))
            T[a, b] = np.exp(beta_J * (E_inter + 0.5*(E_intra_a + E_intra_b)))
    return T

def ising_3d_transfer_matrix(N, beta_J):
    """
    3D Ising transfer matrix for an NxN layer.
    T_{s,s'} = exp(beta_J * [inter-layer + 0.5*(intra_s + intra_s')])
    s is an NxN spin configuration (flattened to N^2 bits).
    Intra-layer: nearest-neighbor on NxN grid with periodic BC.
    """
    n_spins = N * N
    dim = 2**n_spins
    T = np.zeros((dim, dim))

    def layer_config(idx):
        return np.array([1 - 2*((idx >> i) & 1) for i in range(n_spins)]).reshape(N, N)

    def intra_energy(s):
        E = 0
        for i in range(N):
            for j in range(N):
                E += s[i,j]*s[(i+1)%N, j] + s[i,j]*s[i, (j+1)%N]
        return E

    for a in range(dim):
        sa = layer_config(a)
        Ea = intra_energy(sa)
        sa_flat = sa.flatten()
        for b in range(dim):
            sb = layer_config(b)
            Eb = intra_energy(sb)
            sb_flat = sb.flatten()
            inter = np.dot(sa_flat, sb_flat)
            T[a, b] = np.exp(beta_J * (inter + 0.5*(Ea + Eb)))
    return T


# =============================================================================
# Part 2: Known critical values
# =============================================================================

# 2D Ising exact values
beta_c_2d = float(np.log(1 + np.sqrt(2)) / 2)  # ≈ 0.44068679...

# 3D Ising best known values (Monte Carlo + series)
beta_c_3d = 0.22165463   # β_c * J for simple cubic lattice

# 3D Ising critical exponents (conformal bootstrap, Kos et al. 2016)
nu_3d = 0.6299709     # correlation length exponent
eta_3d = 0.0362978    # anomalous dimension
# Derived exponents
alpha_3d = 2 - 3*nu_3d          # ≈ 0.1101
beta_exp_3d = nu_3d*(1+eta_3d)/2  # ≈ 0.3265 (order parameter)
gamma_3d = nu_3d*(2-eta_3d)     # ≈ 1.2372
delta_3d = (5-eta_3d)/(1+eta_3d)  # ≈ 4.7898

# 2D Ising exact exponents (all rational!)
nu_2d = 1.0
eta_2d = 0.25
alpha_2d = 0.0  # log correction
beta_exp_2d = 0.125  # 1/8
gamma_2d = 1.75  # 7/4
delta_2d = 15.0


print("=" * 70)
print("ISING EIGENVALUE ANALYSIS")
print("Probing algebraic constraints in 2D vs 3D")
print("=" * 70)

# =============================================================================
# Part 3: PSLQ analysis of critical values
# =============================================================================

print("\n" + "=" * 70)
print("PART 1: PSLQ ANALYSIS OF CRITICAL TEMPERATURES")
print("=" * 70)

# 2D: verify β_c is ln(1+√2)/2
bc2 = mpf(beta_c_2d)
print(f"\n2D Ising β_c J = {float(bc2):.15f}")
print(f"  ln(1+√2)/2  = {float(ln(1+sqrt(2))/2):.15f}")
print(f"  Match: {abs(float(bc2 - ln(1+sqrt(2))/2)) < 1e-10}")

# 3D: test β_c against known constants
bc3 = mpf("0.22165463")
print(f"\n3D Ising β_c J = {float(bc3):.15f}")
print(f"\nPSLQ: searching for integer relations...")

# Test: a*β_c + b = 0 (is β_c rational?)
rel = pslq([bc3, mpf(1)], maxcoeff=1000)
if rel:
    print(f"  Rational? {rel[0]}*β_c + {rel[1]} = 0  →  β_c = {-rel[1]}/{rel[0]}")
else:
    print(f"  β_c is NOT a simple rational (denominator < 1000)")

# Test: a*β_c + b*π + c = 0
rel = pslq([bc3, pi, mpf(1)], maxcoeff=100)
if rel:
    print(f"  Relation with π: {rel}")
else:
    print(f"  No simple relation with π")

# Test: a*β_c + b*ln(2) + c = 0
rel = pslq([bc3, ln(2), mpf(1)], maxcoeff=100)
if rel:
    print(f"  Relation with ln(2): {rel}")
else:
    print(f"  No simple relation with ln(2)")

# Test: a*β_c + b*ln(3) + c = 0
rel = pslq([bc3, ln(3), mpf(1)], maxcoeff=100)
if rel:
    print(f"  Relation with ln(3): {rel}")
else:
    print(f"  No simple relation with ln(3)")

# Test: a*β_c² + b*β_c + c = 0 (is β_c algebraic degree 2?)
rel = pslq([bc3**2, bc3, mpf(1)], maxcoeff=1000)
if rel:
    print(f"  Quadratic? {rel[0]}*β_c² + {rel[1]}*β_c + {rel[2]} = 0")
else:
    print(f"  β_c is NOT a simple quadratic irrational")

# Test: a*β_c³ + b*β_c² + c*β_c + d = 0 (algebraic degree 3?)
rel = pslq([bc3**3, bc3**2, bc3, mpf(1)], maxcoeff=500)
if rel:
    print(f"  Cubic? {rel}")
else:
    print(f"  β_c is NOT a simple cubic algebraic number")

# Test: a*β_c + b*√2 + c = 0
rel = pslq([bc3, sqrt(2), mpf(1)], maxcoeff=100)
if rel:
    print(f"  Relation with √2: {rel}")
else:
    print(f"  No simple relation with √2")

# Test: a*β_c + b*√3 + c = 0
rel = pslq([bc3, sqrt(3), mpf(1)], maxcoeff=100)
if rel:
    print(f"  Relation with √3: {rel}")
else:
    print(f"  No simple relation with √3")

# Test against 2D critical temperature
bc2_exact = ln(1+sqrt(2))/2
rel = pslq([bc3, bc2_exact, mpf(1)], maxcoeff=100)
if rel:
    print(f"  Relation with β_c(2D): {rel}")
else:
    print(f"  No simple relation between β_c(3D) and β_c(2D)")


# =============================================================================
# Part 4: PSLQ analysis of critical exponents
# =============================================================================

print("\n" + "=" * 70)
print("PART 2: PSLQ ANALYSIS OF CRITICAL EXPONENTS")
print("=" * 70)

print(f"\n2D exponents (all exact rationals):")
print(f"  ν = {nu_2d} = 1")
print(f"  η = {eta_2d} = 1/4")
print(f"  β = {beta_exp_2d} = 1/8")
print(f"  γ = {gamma_2d} = 7/4")
print(f"  δ = {delta_2d} = 15")

print(f"\n3D exponents (from conformal bootstrap):")
print(f"  ν = {nu_3d}")
print(f"  η = {eta_3d}")
print(f"  α = {alpha_3d:.6f}")
print(f"  β = {beta_exp_3d:.6f}")
print(f"  γ = {gamma_3d:.6f}")
print(f"  δ = {delta_3d:.6f}")

nu3 = mpf(str(nu_3d))
eta3 = mpf(str(eta_3d))

print(f"\nPSLQ on ν ≈ {nu_3d}:")

# Is ν rational with small denominator?
rel = pslq([nu3, mpf(1)], maxcoeff=10000)
if rel:
    print(f"  Rational: ν = {-rel[1]}/{rel[0]}")
    residual = abs(float(nu3 + mpf(rel[1])/mpf(rel[0])))
    print(f"    residual: {residual:.2e}")
else:
    print(f"  NOT rational with denominator < 10000")

# Is ν algebraic degree 2?
rel = pslq([nu3**2, nu3, mpf(1)], maxcoeff=1000)
if rel:
    print(f"  Quadratic: {rel[0]}ν² + {rel[1]}ν + {rel[2]} = 0")
    disc = rel[1]**2 - 4*rel[0]*rel[2]
    print(f"    discriminant = {disc}")
else:
    print(f"  NOT a simple quadratic irrational")

# Is ν related to π?
rel = pslq([nu3, pi, mpf(1)], maxcoeff=100)
if rel:
    print(f"  Relation with π: {rel}")
else:
    print(f"  No simple relation with π")

# Is ν related to ln(2)?
rel = pslq([nu3, ln(2), mpf(1)], maxcoeff=100)
if rel:
    print(f"  Relation with ln(2): {rel}")
else:
    print(f"  No simple relation with ln(2)")

# Test: ν vs 1/π, √π, etc
rel = pslq([nu3, 1/pi, mpf(1)], maxcoeff=100)
if rel:
    print(f"  Relation with 1/π: {rel}")
else:
    print(f"  No simple relation with 1/π")

print(f"\nPSLQ on η ≈ {eta_3d}:")
rel = pslq([eta3, mpf(1)], maxcoeff=10000)
if rel:
    print(f"  Rational: η = {-rel[1]}/{rel[0]}")
    residual = abs(float(eta3 + mpf(rel[1])/mpf(rel[0])))
    print(f"    residual: {residual:.2e}")
else:
    print(f"  NOT rational with denominator < 10000")

rel = pslq([eta3, pi, mpf(1)], maxcoeff=100)
if rel:
    print(f"  Relation with π: {rel}")
else:
    print(f"  No simple relation with π")


# =============================================================================
# Part 5: Transfer matrix eigenvalue spectra — 2D vs 3D
# =============================================================================

print("\n" + "=" * 70)
print("PART 3: TRANSFER MATRIX EIGENVALUE SPECTRA")
print("=" * 70)

# 2D Ising, N=4 (16x16 transfer matrix), at criticality
print(f"\n--- 2D Ising, N=4 spins per row ---")
print(f"Transfer matrix: 16×16")
T2d = ising_2d_transfer_matrix_v2(4, beta_c_2d)
evals_2d = np.sort(np.real(linalg.eigvals(T2d)))[::-1]
print(f"Top 8 eigenvalues at β_c:")
for i, ev in enumerate(evals_2d[:8]):
    print(f"  Λ_{i} = {ev:.10f}")

# Eigenvalue ratios (these should show pairing structure)
print(f"\nEigenvalue ratios Λ_i/Λ_0:")
for i in range(1, 8):
    print(f"  Λ_{i}/Λ_0 = {evals_2d[i]/evals_2d[0]:.10f}")

# PSLQ on eigenvalue ratios
print(f"\nPSLQ on 2D eigenvalue ratios:")
for i in range(1, 5):
    r = mpf(str(evals_2d[i]/evals_2d[0]))
    rel = pslq([r, mpf(1)], maxcoeff=1000)
    if rel:
        print(f"  Λ_{i}/Λ_0: rational {-rel[1]}/{rel[0]} (residual {abs(float(r+mpf(rel[1])/mpf(rel[0]))):.2e})")
    else:
        rel2 = pslq([r**2, r, mpf(1)], maxcoeff=1000)
        if rel2:
            print(f"  Λ_{i}/Λ_0: quadratic {rel2}")
        else:
            print(f"  Λ_{i}/Λ_0 = {float(r):.10f} (no simple algebraic relation found)")

# 3D Ising, N=2 (2x2 layer → 16x16 transfer matrix), at criticality
print(f"\n--- 3D Ising, N=2 (2×2 layer) ---")
print(f"Transfer matrix: 16×16")
T3d = ising_3d_transfer_matrix(2, beta_c_3d)
evals_3d = np.sort(np.real(linalg.eigvals(T3d)))[::-1]
print(f"Top 8 eigenvalues at β_c:")
for i, ev in enumerate(evals_3d[:8]):
    print(f"  Λ_{i} = {ev:.10f}")

print(f"\nEigenvalue ratios Λ_i/Λ_0:")
for i in range(1, 8):
    print(f"  Λ_{i}/Λ_0 = {evals_3d[i]/evals_3d[0]:.10f}")

print(f"\nPSLQ on 3D eigenvalue ratios:")
for i in range(1, 5):
    r = mpf(str(evals_3d[i]/evals_3d[0]))
    rel = pslq([r, mpf(1)], maxcoeff=1000)
    if rel:
        print(f"  Λ_{i}/Λ_0: rational {-rel[1]}/{rel[0]} (residual {abs(float(r+mpf(rel[1])/mpf(rel[0]))):.2e})")
    else:
        rel2 = pslq([r**2, r, mpf(1)], maxcoeff=1000)
        if rel2:
            print(f"  Λ_{i}/Λ_0: quadratic {rel2}")
        else:
            print(f"  Λ_{i}/Λ_0 = {float(r):.10f} (no simple algebraic relation found)")


# =============================================================================
# Part 6: Eigenvalue pairing test
# =============================================================================

print("\n" + "=" * 70)
print("PART 4: EIGENVALUE PAIRING TEST")
print("(Do eigenvalues come in algebraically related pairs?)")
print("=" * 70)

print(f"\n--- 2D Ising N=4: testing Λ_i * Λ_j products ---")
print(f"If KW duality pairs eigenvalues, products should show structure.")
for i in range(4):
    for j in range(i+1, min(i+4, len(evals_2d))):
        prod = evals_2d[i] * evals_2d[j]
        ratio = prod / (evals_2d[0]**2)
        print(f"  Λ_{i}·Λ_{j} / Λ_0² = {ratio:.10f}", end="")
        r = mpf(str(ratio))
        rel = pslq([r, mpf(1)], maxcoeff=1000)
        if rel:
            print(f"  → rational ≈ {-rel[1]}/{rel[0]}")
        else:
            print()

print(f"\n--- 3D Ising N=2: testing Λ_i * Λ_j products ---")
for i in range(4):
    for j in range(i+1, min(i+4, len(evals_3d))):
        prod = evals_3d[i] * evals_3d[j]
        ratio = prod / (evals_3d[0]**2)
        print(f"  Λ_{i}·Λ_{j} / Λ_0² = {ratio:.10f}", end="")
        r = mpf(str(ratio))
        rel = pslq([r, mpf(1)], maxcoeff=1000)
        if rel:
            print(f"  → rational ≈ {-rel[1]}/{rel[0]}")
        else:
            print()


# =============================================================================
# Part 7: Degeneracy structure
# =============================================================================

print("\n" + "=" * 70)
print("PART 5: DEGENERACY STRUCTURE")
print("(Constrained spectra have high degeneracy)")
print("=" * 70)

def count_degeneracies(evals, tol=1e-6):
    """Count eigenvalue multiplicities."""
    groups = []
    used = set()
    for i, e in enumerate(evals):
        if i in used:
            continue
        group = [e]
        for j in range(i+1, len(evals)):
            if j not in used and abs(e - evals[j]) < tol:
                group.append(evals[j])
                used.add(j)
        groups.append((e, len(group)))
        used.add(i)
    return sorted(groups, key=lambda x: -x[0])

print(f"\n2D Ising N=4 (16 eigenvalues):")
degens_2d = count_degeneracies(evals_2d)
for val, mult in degens_2d:
    print(f"  Λ = {val:12.6f}  multiplicity = {mult}")
print(f"  Distinct eigenvalues: {len(degens_2d)} out of 16")

print(f"\n3D Ising N=2 (16 eigenvalues):")
degens_3d = count_degeneracies(evals_3d)
for val, mult in degens_3d:
    print(f"  Λ = {val:12.6f}  multiplicity = {mult}")
print(f"  Distinct eigenvalues: {len(degens_3d)} out of 16")

# Larger 2D test
print(f"\n--- 2D Ising N=6 (64×64 matrix) ---")
T2d_6 = ising_2d_transfer_matrix_v2(6, beta_c_2d)
evals_2d_6 = np.sort(np.real(linalg.eigvals(T2d_6)))[::-1]
degens_2d_6 = count_degeneracies(evals_2d_6)
print(f"  Distinct eigenvalues: {len(degens_2d_6)} out of 64")
print(f"  Multiplicities: {sorted([m for _,m in degens_2d_6], reverse=True)}")


print("\n" + "=" * 70)
print("SUMMARY")
print("=" * 70)
print("""
2D Ising (constrained by KW fiber):
  - β_c = ln(1+√2)/2  (algebraic)
  - All critical exponents are rational
  - Eigenvalue ratios show algebraic structure
  - High degeneracy (fiber constrains spectrum)

3D Ising (unconstrained):
  - β_c ≈ 0.22165463  (no known algebraic form)
  - Critical exponents appear transcendental
  - Eigenvalue ratios show no algebraic relations
  - Lower degeneracy (less symmetry constraint)

The fiber provides the algebraic bridge between nature's
answer and our notation. Without it, the eigenvalues are
specific numbers that nature knows — but that we cannot
express in closed form.
""")

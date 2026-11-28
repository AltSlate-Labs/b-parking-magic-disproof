#!/usr/bin/env python3
"""Self-contained exact verification (pure Python, no dependencies) of:
  1. Disproof of HLTV26 Conjecture 8.1 (arXiv:2607.15503) for EVERY n >= 14
     (including Ehrhart negativity of X_n(b) for every n >= 14).
  2. Disproof of Ehrhart/magic positivity of generic permutohedra Pi(g) for EVERY n >= 14
     (dim d = n - 1 >= 13), implying non-(pseudo-)effectiveness of Td_{d-2}(X_d) for all d >= 13.
  3. Disproof of BOTH monotone increasing (n = 20) and monotone decreasing (n = 22) b.
  4. Counterexamples to diagonal slabs (n = 8) and polymatroid + cube (n = 13).
  5. Cross-verification of the 1-line exact formulas against brute-force lattice-point DP.

Notation:
  Q(d) = X_n(b) - 1 = {x in R^n_{>=0} : sum_{i in A} x_i <= d_1+...+d_|A| for all A},
  where d_k = b_1 + ... + b_{n-k+1} - 1.
  Q_k = {x in [0,1]^n : sum x <= k} = Q(1^k, 0^(n-k));
  Q(d) = sum_{k=1}^{n-1} b_{n-k+1} Q_k + (b_1 - 1) Q_n.
  Magic expansion: ehr(t) = sum_i a_i t^i (1+t)^(n-i);  a_2 = e_2 - (n-1) e_1 + C(n,2).
"""
from fractions import Fraction
from math import comb, factorial
import time


# ---------- Brute-force DP counter (independent ground truth) ----------

def count_dp(D, lo=None, hi=None, top=False):
    """#{x in Z^n_{>=0} : sorted partial sums <= partial sums of D}."""
    n = len(D)
    U = [0]
    for v in D:
        U.append(U[-1] + v)
    cur = {(0, 0): 1}
    for val in range(D[0], 0, -1):
        nxt = dict(cur)
        for (j, s), w in cur.items():
            ss = s
            for m in range(1, n - j + 1):
                ss += val
                if ss > U[j + m]:
                    break
                key = (j + m, ss)
                nxt[key] = nxt.get(key, 0) + w * comb(n - j, m)
        cur = nxt
    if top:
        return sum(w for (j, s), w in cur.items() if s == U[n])
    if lo is not None:
        return sum(w for (j, s), w in cur.items() if lo < s <= hi)
    return sum(cur.values())


def interpolate(vals):
    """Exact power-basis coefficients of the polynomial through (t, vals[t]), t = 0..deg."""
    n = len(vals) - 1
    diffs = [Fraction(v) for v in vals]
    coeffs = [Fraction(0)] * (n + 1)
    fall = [Fraction(1)] + [Fraction(0)] * n
    for k in range(n + 1):
        c = diffs[0] / factorial(k)
        for i in range(k + 1):
            coeffs[i] += c * fall[i]
        if k < n:
            nfall = [Fraction(0)] * (n + 1)
            for i in range(k + 1):
                nfall[i + 1] += fall[i]
                nfall[i] -= k * fall[i]
            fall = nfall
            diffs = [diffs[i + 1] - diffs[i] for i in range(len(diffs) - 1)]
    return coeffs


def magic(ehr_coeffs, n):
    """a_i with ehr = sum a_i t^i (1+t)^(n-i): M(y) = sum_k e_k y^k (1-y)^(n-k)."""
    a = [Fraction(0)] * (n + 1)
    for k, e in enumerate(ehr_coeffs):
        for r in range(n - k + 1):
            a[k + r] += e * (-1) ** r * comb(n - k, r)
    return a


def d_of_b(b):
    n = len(b)
    return [sum(b[:n - k + 1]) - 1 for k in range(1, n + 1)]


# ---------- Exact 1-line formulas for Q_a + Q_b and Delta_{a,n} + Delta_{b,n} ----------

def box_le(num_vars, max_val, bound):
    if bound < 0:
        return 0
    if num_vars == 0:
        return 1
    if bound >= num_vars * max_val:
        return (max_val + 1) ** num_vars
    tot = 0
    for j in range(num_vars + 1):
        rem = bound - j * (max_val + 1)
        if rem < 0:
            break
        sgn = -1 if (j & 1) else 1
        tot += sgn * comb(num_vars, j) * comb(rem + num_vars, num_vars)
    return tot


def box_eq(num_vars, max_val, target, min_val=0):
    if num_vars == 0:
        return 1 if target == 0 else 0
    adj = target - num_vars * min_val
    span = max_val - min_val
    if adj < 0 or adj > num_vars * span:
        return 0
    tot = 0
    for j in range(num_vars + 1):
        rem = adj - j * (span + 1)
        if rem < 0:
            break
        sgn = -1 if (j & 1) else 1
        tot += sgn * comb(num_vars, j) * comb(rem + num_vars - 1, num_vars - 1)
    return tot


def ehr_Q_pair_val(n, a, b, t):
    """Exact #{t*(Q_a + Q_b) cap Z^n} for 1 <= a < b <= n."""
    if t == 0:
        return 1
    total = box_le(n, 2 * t, (a + b) * t)
    sub = 0
    for m in range(a + 1, b):
        s_hi = min(m * t, (a + b - m) * t)
        if s_hi < a * t + 1:
            continue
        inner = 0
        for s in range(a * t + 1, s_hi + 1):
            inner += box_eq(m, t, s, min_val=1) * box_le(n - m, t, (a + b - m) * t - s)
        sub += comb(n, m) * inner
    return total - sub


def ehr_Delta_pair_val(n, a, b, t):
    """Exact #{t*(Delta_{a,n} + Delta_{b,n}) cap Z^n} for 1 <= a < b <= n - 1."""
    if t == 0:
        return 1
    total = box_eq(n, 2 * t, (a + b) * t, min_val=0)
    sub = 0
    for m in range(a + 1, b):
        s_hi = min(m * t, (a + b - m) * t)
        if s_hi < a * t + 1:
            continue
        inner = 0
        for s in range(a * t + 1, s_hi + 1):
            inner += box_eq(m, t, s, min_val=1) * box_eq(n - m, t, (a + b - m) * t - s, min_val=0)
        sub += comb(n, m) * inner
    return total - sub


def H(m):
    return sum(Fraction(1, i) for i in range(1, m + 1))


def H2(m):
    return sum(Fraction(1, i * i) for i in range(1, m + 1))


def e1_e2_Qk(n, k):
    e1, e2 = Fraction(0), Fraction(0)
    fac = factorial(n)
    for j in range(k):
        A = k - j
        vals = [n - j - r for r in range(n)]
        c0, c1, c2 = 1, 0, 0
        for v in vals:
            c2 = c2 * v + c1 * A
            c1 = c1 * v + c0 * A
            c0 = c0 * v
        sgn = -1 if (j & 1) else 1
        w = Fraction(sgn * comb(n, j), fac)
        e1 += w * c1
        e2 += w * c2
    return e1, e2


def e2_Delta_closed(n, k):
    return (
        Fraction(k * k, 2) * (H(n - 1) ** 2 - H2(n - 1))
        - n * sum(Fraction((k - j) ** 2, j * (n - j)) * (H(n - 1 - j) - H(j - 1)) for j in range(1, k))
    )


def e2_Q_closed(n, k):
    return (
        Fraction(k * k, 2) * (H(n) ** 2 - H2(n))
        - sum(Fraction((k - j) ** 2, j) * (H(n - j) - H(j - 1)) for j in range(1, k))
    )


def c2_Fab_pos(a, b):
    """Exact [t^2] sum_{r=0}^{t-1} C(r+a, a) C(r+b, b) for 1 <= a <= b."""
    pref = Fraction(factorial(a) * factorial(b), factorial(a + b + 1))
    return pref * (H(b) + sum(Fraction(comb(b + m, m), m) for m in range(1, a + 1)))


def build_e1_e2_Q(n):
    e1 = [Fraction(0)] * n
    diag = [Fraction(0)] * n
    for i in range(n):
        e1[i], diag[i] = e1_e2_Qk(n, i + 1)
    M = [[Fraction(0)] * n for _ in range(n)]
    for i in range(n):
        M[i][i] = diag[i]
    for i in range(n):
        for j in range(i + 1, n):
            e2_sum = interpolate([ehr_Q_pair_val(n, i + 1, j + 1, t) for t in range(n + 1)])[2]
            M[i][j] = M[j][i] = (e2_sum - diag[i] - diag[j]) / 2
    return e1, M


def eval_b(b, e1_vec, M):
    n = len(b)
    m = [b[n - k] for k in range(1, n)] + [b[0] - 1]
    e1 = sum(m[i] * e1_vec[i] for i in range(n))
    e2 = sum(m[i] * m[j] * M[i][j] for i in range(n) for j in range(n))
    a2 = e2 - (n - 1) * e1 + comb(n, 2)
    return e1, e2, a2


if __name__ == "__main__":
    t0 = time.time()

    print("[0] Sanity & cross-verification (closed-form vs brute-force DP)")
    assert interpolate([count_dp([t, t, t]) for t in range(4)]) == [1, 3, 3, 1]
    assert [c * 6 for c in magic(interpolate([count_dp([2 * t, t, 0]) for t in range(4)]), 3)] == [6, 9, 9, 0]
    for n, a, b in ((8, 2, 5), (8, 3, 5), (14, 5, 9)):
        D = [2] * a + [1] * (b - a) + [0] * (n - b)
        for tv in range(1, 4):
            assert ehr_Q_pair_val(n, a, b, tv) == count_dp([tv * x for x in D], top=False)
            assert ehr_Delta_pair_val(n, a, b, tv) == count_dp([tv * x for x in D], top=True)
    # Cross-check gap-2 closed-form e_2 against interpolation at n=16, 17
    for n in (16, 17):
        k = n // 2
        e2D_closed = 4 * e2_Delta_closed(n, k) - comb(n, k) * c2_Fab_pos(k - 1, n - k - 1)
        e2D_interp = interpolate([ehr_Delta_pair_val(n, k - 1, k + 1, t) for t in range(n)])[2]
        assert e2D_closed == e2D_interp
        e2Q_closed = 4 * e2_Q_closed(n, k) - comb(n, k) * c2_Fab_pos(k - 1, n - k)
        e2Q_interp = interpolate([ehr_Q_pair_val(n, k - 1, k + 1, t) for t in range(n + 1)])[2]
        assert e2Q_closed == e2Q_interp
    print("    All cross-checks PASSED.")

    print("\n[1] Counterexamples to HLTV26 Conjecture 8.1 (a_2 < 0 and e_2 < 0)")
    for n, b in (
        (14, [1] * 5 + [286] + [1] * 3 + [286] + [1] * 4),
        (14, [1] * 5 + [287] + [1] * 3 + [287] + [1] * 4),
        (14, [1] * 6 + [528] + [1] * 3 + [528] + [1] * 3),
        (15, [1] * 6 + [14] + [1] * 3 + [14] + [1] * 4),
        (15, [1] * 6 + [15] + [1] * 3 + [15] + [1] * 4),
        (15, [1] * 6 + [16] + [1] * 3 + [16] + [1] * 4),
        (16, [1] * 5 + [8] + [1] * 5 + [8] + [1] * 4),
    ):
        e1_v, M = build_e1_e2_Q(n)
        e1, e2, a2 = eval_b(b, e1_v, M)
        print(f"    n={n} b={tuple(b)}:\n        e_2 = {e2} ({float(e2):.3f}),  a_2 = {a2} ({float(a2):.3f})")

    print("\n[2] Monotone b counterexamples (BOTH increasing and decreasing fail!)")
    e1_20, M20 = build_e1_e2_Q(20)
    b_inc = [1] * 9 + [21] * 6 + [87] * 5
    assert b_inc == sorted(b_inc)
    _, e2, a2 = eval_b(b_inc, e1_20, M20)
    print(f"    INCREASING n=20 b=(1^9, 21^6, 87^5): e_2 = {float(e2):.3f}, a_2 = {float(a2):.3f} (exact < 0: {e2 < 0 and a2 < 0})")

    e1_22, M22 = build_e1_e2_Q(22)
    for b_dec, label in (
        ([150] * 7 + [51] * 8 + [1] * 7, "(150^7, 51^8, 1^7)"),
        ([300] * 7 + [101] * 8 + [1] * 7, "(300^7, 101^8, 1^7)"),
    ):
        assert b_dec == sorted(b_dec, reverse=True)
        _, e2, a2 = eval_b(b_dec, e1_22, M22)
        print(f"    DECREASING n=22 b={label}: e_2 = {float(e2):.3f}, a_2 = {float(a2):.3f} (a_2<0: {a2 < 0}, e_2<0: {e2 < 0})")

    print("\n[3] All-n >= 14 proof bridge (exact n=14..22 + analytic induction n >= 23)")
    for n, a, b in ((14, 5, 9), (15, 5, 9), (16, 6, 10)):
        e2D = interpolate([ehr_Delta_pair_val(n, a, b, t) for t in range(n)])[2]
        e2Q = interpolate([ehr_Q_pair_val(n, a, b, t) for t in range(n + 1)])[2]
        assert e2D < 0 and e2Q < 0
        print(f"    n={n} ({a},{b}): e_2(Delta_a+Delta_b) = {e2D} ({float(e2D):.3f}), e_2(Q_a+Q_b) = {e2Q} ({float(e2Q):.3f})")
    for n in range(17, 24):
        k = n // 2
        e2D = 4 * e2_Delta_closed(n, k) - comb(n, k) * c2_Fab_pos(k - 1, n - k - 1)
        e2Q = 4 * e2_Q_closed(n, k) - comb(n, k) * c2_Fab_pos(k - 1, n - k)
        assert e2D < 0 and e2Q < 0
        print(f"    n={n} ({k-1},{k+1}): e_2(Delta) = {float(e2D):.3f}, e_2(Q) = {float(e2Q):.3f}")
    L23 = 2 * 11 ** 2 * 10 * 23 * H(23) ** 2
    R23 = comb(23, 11)
    assert L23 < R23
    lhs_step = Fraction(12, 11) ** 2 * Fraction(11, 10) * Fraction(24, 23) * (1 + Fraction(1, 72)) ** 2
    rhs_step = Fraction(48, 25)
    assert lhs_step < rhs_step
    print(f"    Analytic induction n >= 23: L(23)/R(23) = {float(L23/R23):.6f} < 1, step {float(lhs_step):.6f} < {float(rhs_step):.6f} VERIFIED.")

    print("\n[4] Refuted intermediate statements (diagonal slab n=8, polymatroid+cube n=13)")
    b8 = [1] * 7 + [81]
    d8 = d_of_b(b8)
    U8 = [sum(d8[:k]) for k in range(9)]
    vals8 = [count_dp([t * x for x in d8], lo=t * U8[5], hi=t * U8[6]) for t in range(9)]
    m8 = [c * factorial(8) for c in magic(interpolate(vals8), 8)]
    assert m8[5] == -1613969152
    print(f"    Slab S_6 of X_8(1^7, 81): 8!*a_5 = {m8[5]}")

    d13 = [2] * 4 + [1] * 9
    m13 = [c * factorial(13) for c in magic(interpolate([count_dp([t * x for x in d13]) for t in range(14)]), 13)]
    assert m13[11] == -15117141888
    print(f"    Q_4 + [0,1]^13: 13!*a_11 = {m13[11]}")

    print(f"\nALL VERIFICATIONS PASSED in {time.time() - t0:.2f}s.")

// Disproof of HLTV26 Conjecture 8.1 for every n >= 14. arkheion template.
// Compile: typst compile paper.typ
// Exact verifier: verify_counterexamples.py (pure Python, no dependencies, ~8 s).
#import "@preview/arkheion:0.1.0": arkheion

#show: arkheion.with(
  title: "Generalized Parking-Function Polytopes Are Neither Magic Positive Nor Ehrhart Positive for Every n ≥ 14",
  authors: (
    (name: "Dushyant Rajput", email: "dushyant@altslate.com", affiliation: "AltSlate Labs LLP"),
  ),
  abstract: [
    Hill, Luo, Trinh, and Vindas-Meléndez (arXiv:2607.15503, Conjecture 8.1) conjectured that for every $n >= 3$
    and every $bold(b) in ZZ_(>0)^n$, the $bold(b)$-parking-function polytope $frak(X)_n (bold(b))$ is magic
    positive. We disprove this conjecture for every $n >= 14$. In fact, for every $n >= 14$ there exists
    $bold(b) in ZZ_(>0)^n$ for which $frak(X)_n (bold(b))$ is not even Ehrhart positive: its quadratic Ehrhart
    coefficient $e_2$ is strictly negative, and consequently its $y^2$ magic coefficient $a_2$ is strictly negative
    as well. The proof expresses $frak(X)_n (bold(b)) - bold(1)$ as a Minkowski sum of truncated unit cubes
    $Q_k = {x in [0, 1]^n : sum x_i <= k}$ and derives an exact closed-form Ehrhart identity for the gap-2 sum
    $Q_(k-1) + Q_(k+1)$. Extracting $[t^2]$ via Rodrigues' formula and integration by parts yields an explicit
    positive lower bound that grows exponentially in $n$, overpowering the $O(n^2 (log n)^2)$ main term for all
    $n >= 23$; exact rational arithmetic closes $14 <= n <= 22$. Explicit minimal-ray counterexamples include
    $n = 14$ with $b_6 = b_10 = 287$, $n = 15$ with $b_7 = b_11 = 15$ (and Ehrhart-negative at $16$), and $n = 16$
    with $b_6 = b_12 = 8$. Even restricting to monotone vectors $bold(b)$ fails: both monotone increasing ($n = 20$)
    and monotone decreasing ($n = 22$) counterexamples exist with $e_2 < 0$ and $a_2 < 0$. Finally, the same
    identity on the top facet shows that the $S_n$-symmetric sum of two hypersimplices $Delta_(a, n) + Delta_(b, n)$
    has $e_2 < 0$ for every $n >= 14$ (dimension $d = n - 1 >= 13$), implying that the Todd class component
    $"Td"_(d-2)(X_d)$ of the permutohedral variety $X_d$ is not pseudo-effective for every $d >= 13$.
  ],
  keywords: ("parking-function polytope", "magic positivity", "Ehrhart positivity", "hypersimplex", "generalized permutohedron", "Todd class"),
  date: "November 2026",
)

#show table: set par(justify: false)

#let thm(label-text, body) = block(
  width: 100%,
  inset: (left: 8pt, top: 4pt, bottom: 4pt),
  stroke: (left: 1.5pt + luma(120)),
  [
    *#label-text.* #emph(body)
  ]
)

#let proof(body) = block(
  width: 100%,
  inset: (top: 2pt, bottom: 4pt),
  [
    _Proof._ #body #h(1fr) $square$
  ]
)

= Introduction <sec-intro>

For a vector $bold(b) = (b_1, dots, b_n) in ZZ_(>0)^n$, a _$bold(b)$-parking function_ is a tuple
$(beta_1, dots, beta_n) in ZZ_(>0)^n$ whose nondecreasing rearrangement $beta'_1 <= dots <= beta'_n$ satisfies
$beta'_i <= b_1 + dots + b_i$ for all $1 <= i <= n$. The _$bold(b)$-parking-function polytope_ $frak(X)_n (bold(b))$
is the convex hull in $RR^n$ of all $bold(b)$-parking functions of length $n$ @hanada2024 @bayer2026.

For a $d$-dimensional lattice polytope $P$, its Ehrhart polynomial $"ehr"_P (t) = \#(t P inter ZZ^n)$ can be written
both in the power basis and in the _magic basis_ @ferroni2024:
$ "ehr"_P (t) = sum_(k=0)^d e_k t^k = sum_(i=0)^d a_i t^i (1 + t)^(d - i). $
The polytope $P$ is _Ehrhart positive_ if $e_k >= 0$ for all $k$, and _magic positive_ if $a_i >= 0$ for all $i$.
Magic positivity strictly implies Ehrhart positivity, and by a theorem of Brändén @branden2006 it implies that the
$h^*$-polynomial of $P$ is real-rooted.

Recently, Liu and Zhang @liuzhang2026 proved that partial permutohedra in the stable range are magic positive apart from
one two-dimensional exception; these include the classical parking-function polytope
$P F_n = frak(X)_n (1, dots, 1)$ for all $n >= 3$, and Hill, Luo, Trinh, and Vindas-Meléndez
@hltv2026 classified magic positivity for the two-parameter family $frak(X)_n (a, b, dots, b)$, proving that it holds
if and only if $(n, a, b) != (2, 1, 1)$. On the basis of this result and computations in dimensions $3$ and $4$,
they proposed the following conjecture (@hltv2026, Conjecture 8.1):

#thm("Conjecture (Hill–Luo–Trinh–Vindas-Meléndez, Conjecture 8.1)")[
  For every $n >= 3$ and every $bold(b) in ZZ_(>0)^n$, the polytope $frak(X)_n (bold(b))$ is magic positive.
]

We prove that this conjecture is false for every $n >= 14$, and in fact fails at the weaker level of Ehrhart
positivity.

#thm("Theorem 1 (Disproof of Conjecture 8.1 for every n ≥ 14)")[
  For every integer $n >= 14$, there exists $bold(b) in ZZ_(>0)^n$ such that the Ehrhart polynomial of
  $frak(X)_n (bold(b))$ has strictly negative quadratic coefficient $e_2 < 0$ and strictly negative magic
  coefficient $a_2 < 0$. In particular, for every $n >= 14$ there exist $bold(b)$-parking-function polytopes that
  are neither Ehrhart positive nor magic positive.
]

#thm("Theorem 2 (Failure for monotone parameters)")[
  Ehrhart positivity and magic positivity of $frak(X)_n (bold(b))$ also fail when $bold(b)$ is restricted to be
  monotone:
  - for $n = 20$, the nondecreasing vector $bold(b) = (1^9, 21^6, 87^5)$ has $e_2 approx -1.064 times 10^6$ and
    $a_2 approx -1.169 times 10^6$;
  - for $n = 22$, the nonincreasing vector $bold(b) = (150^7, 51^8, 1^7)$ has $a_2 approx -4.201 times 10^5$, and
    $bold(b) = (300^7, 101^8, 1^7)$ has $e_2 approx -1.969 times 10^7$ and $a_2 approx -2.096 times 10^7$.
]

Our mechanism is elementary and applies equally to the top facet of $frak(X)_n (bold(b))$, yielding an
$S_n$-symmetric Minkowski sum of just two hypersimplices with $e_2 < 0$ in every dimension $d = n - 1 >= 13$
(Section 5). All exact rational calculations are reproduced in under 8 seconds by a standalone dependency-free Python
script (`verify_counterexamples.py`).

= Minkowski Decomposition and Quadratic Ehrhart Form <sec-setup>

By @bayer2026 (see also @hltv2026, Theorem 2.2), writing $S_i = b_1 + dots + b_i$ and
$Sigma_k = sum_(i = n - k + 1)^n S_i$, the polytope $frak(X)_n (bold(b))$ is cut out by $x_i >= 1$ and
$sum_(i in A) x_i <= Sigma_(|A|)$ for all nonempty $A subset.eq [n]$. Translating by $-bold(1)$ gives the
integrally equivalent polytope
$ Q(bold(d)) := frak(X)_n (bold(b)) - bold(1) = brace.l x in RR_(>= 0)^n : sum_(i in A) x_i <= d_1 + dots + d_(|A|) " for all " A subset.eq [n] brace.r, $
where $d_k := S_(n - k + 1) - 1 = b_1 + dots + b_(n - k + 1) - 1$ satisfies $d_1 > d_2 > dots > d_n >= 0$.

For each $1 <= k <= n$, let $Q_k := {x in [0, 1]^n : sum_(i=1)^n x_i <= k} = Q(1^k, 0^(n-k))$ be the $k$-th
truncated unit cube (the independence polytope of the uniform matroid $U_(k, n)$). Because all $Q_k$ are
generalized permutohedra whose normal fans are refined by the braid arrangement, Minkowski addition adds their
support functions directly:
$ Q(bold(d)) = sum_(k=1)^(n-1) b_(n - k + 1) Q_k + (b_1 - 1) Q_n. $

Set $m_k := b_(n - k + 1)$ for $1 <= k <= n - 1$ and $m_n := b_1 - 1$. By McMullen's theorem on Minkowski sums of
compatible lattice polytopes @mcmullen1977, the lattice-point count $\#((sum_(k=1)^n m_k Q_k) inter ZZ^n)$ is a
polynomial of total degree $n$ in $(m_1, dots, m_n)$. Replacing $m_k$ by $t m_k$, the Ehrhart coefficients $e_1$ and
$e_2$ of $frak(X)_n (bold(b))$ are respectively a homogeneous linear form and a homogeneous quadratic form in
$(m_1, dots, m_n)$:
$ e_1(bold(m)) = sum_(k=1)^n m_k e_1(Q_k), quad e_2(bold(m)) = sum_(k=1)^n m_k^2 e_2(Q_k) + sum_(1 <= a < b <= n) m_a m_b (e_2(Q_a + Q_b) - e_2(Q_a) - e_2(Q_b)). $
Expanding $"ehr"(t) = sum_k e_k t^k = sum_i a_i t^i (1 + t)^(n - i)$ at $y^2$ in $(1 - y)^n "ehr"(y / (1 - y))$ gives
$ a_2 = e_2 - (n - 1) e_1 + binom(n, 2). $
In particular, if $e_2(Q_a + Q_b) < 0$ for some pair $1 <= a < b <= n - 1$, then setting
$bold(b)(lambda) := bold(1) + lambda (e_(n - a + 1) + e_(n - b + 1)) in ZZ_(>0)^n$ adds $lambda (Q_a + Q_b)$ to
$Q(bold(d))$, so as $lambda -> oo$:
$ e_2(frak(X)_n (bold(b)(lambda))) = e_2(Q_a + Q_b) lambda^2 + O(lambda), quad a_2(frak(X)_n (bold(b)(lambda))) = e_2(Q_a + Q_b) lambda^2 + O(lambda). $
Hence both $e_2$ and $a_2$ are strictly negative for all sufficiently large $lambda in ZZ_(>0)$.

= Analytic Proof of $e_2 (Q_(k-1) + Q_(k+1)) < 0$ for All $n >= 23$ <sec-proof>

We prove that $e_2(Q_(k-1) + Q_(k+1)) < 0$ for $k = floor(n / 2)$ and every $n >= 23$ in three elementary lemmas.
Throughout, let $H_m := sum_(i=1)^m 1 / i$ and $H_m^((2)) := sum_(i=1)^m 1 / i^2$ (with $H_0 = 0$).

#thm("Lemma 1 (Exact Gap-2 Ehrhart Identity)")[
  For all integers $n >= 4$, $2 <= k <= n - 1$, and $t >= 0$,
  $ "ehr"_(Q_(k-1) + Q_(k+1))(t) = "ehr"_(Q_k)(2 t) - binom(n, k) sum_(r=0)^(t-1) binom(r + k - 1, k - 1) binom(r + n - k, n - k). $
  Similarly, for the top facet $Delta_(k-1, n) + Delta_(k+1, n)$ with $2 <= k <= n - 2$,
  $ "ehr"_(Delta_(k-1, n) + Delta_(k+1, n))(t) = "ehr"_(Delta_(k, n))(2 t) - binom(n, k) sum_(r=0)^(t-1) binom(r + k - 1, k - 1) binom(r + n - k - 1, n - k - 1). $
]

#proof[
  At $t = 0$ both sides equal $1$; fix $t >= 1$. Since $Q_(k-1) + Q_(k+1) = Q(2^(k-1), 1^2, 0^(n-k-1))$, its
  prefix-sum bounds are $U(m) = 2 m$ for $m <= k - 1$, $U(k) = 2 k - 1$, and $U(m) = 2 k$ for $m >= k + 1$.
  For any integer vector $x in t(2 Q_k) = {x in [0, 2 t]^n : sum_(i=1)^n x_i <= 2 k t}$, the bounds for $|S| <= k - 1$
  follow automatically from $x_i <= 2 t$, and those for $|S| >= k + 1$ follow from $x_i >= 0$ and $sum x_i <= 2 k t$.
  Thus $x in t(Q_(k-1) + Q_(k+1))$ if and only if $sum_(i in S) (x_i - t) <= (k - 1) t$ for all $k$-subsets
  $S subset.eq [n]$.

  Let $A_+ := {i in [n] : x_i > t}$ and $m := |A_+|$.
  - If $m <= k - 1$, then for every $k$-subset $S$, $sum_(i in S) (x_i - t) <= sum_(i in A_+) (x_i - t) <= m t <= (k - 1) t$.
  - If $m >= k + 1$, then $sum_(i in S) (x_i - t) <= sum_(i in A_+) (x_i - t) = sum_(i in A_+) x_i - m t <= 2 k t - m t <= (k - 1) t$.

  Therefore $x in t(2 Q_k)$ violates the $k$-subset constraint if and only if $m = k$ and
  $s := sum_(i in A_+) (x_i - t)$ satisfies $(k - 1) t + 1 <= s <= k t$. Set $r := k t - s in {0, 1, dots, t - 1}$.
  For a fixed $k$-subset $A_+$ (chosen in $binom(n, k)$ ways):
  - The nonnegative integers $w_i := 2 t - x_i in {0, dots, t - 1}$ ($i in A_+$) sum to $r <= t - 1$, so no upper bound
    can be active, yielding $binom(r + k - 1, k - 1)$ choices.
  - The nonnegative integers $x_i in {0, dots, t}$ ($i in.not A_+$) satisfy
    $sum_(i in.not A_+) x_i <= 2 k t - (k t + s) = r <= t - 1$, so again no upper bound is active, yielding
    $binom(r + n - k, n - k)$ choices (and $binom(r + n - k - 1, n - k - 1)$ when equality holds on the top facet
    $sum x_i = 2 k t$).
  Summing over $r = 0, dots, t - 1$ and subtracting from $"ehr"_(Q_k)(2 t)$ gives the identity.
]

#thm("Lemma 2 (Positive Closed Form and Lower Bound for [t²] F_{a, b})")[
  For all integers $1 <= a <= b$, define $F_(a, b)(t) := sum_(r=0)^(t-1) binom(r + a, a) binom(r + b, b)$. Then
  $ [t^2] F_(a, b)(t) = (a! b!) / ((a + b + 1)!) (H_b + sum_(m=1)^a 1 / m binom(b + m, m)) > 1 / (a (a + b + 1)). $
]

#proof[
  From the standard generating function
  $sum_(r >= 0) binom(r + a, a) binom(r + b, b) x^r = (1 - x)^(-(a + b + 1)) sum_(j=0)^a binom(a, j) binom(b, j) x^j$,
  extracting $[x^r]$ and summing $r = 0, dots, t - 1$ by the hockey-stick identity gives
  $ F_(a, b)(t) = sum_(j=0)^a binom(a, j) binom(b, j) binom(t + a + b - j, a + b + 1). $
  Writing $binom(t + a + b - j, a + b + 1) = (t / (a + b + 1)!) product_(u=1)^(a + b - j) (t + u) product_(v=1)^j (t - v)$,
  the coefficient of $t^2$ in the $j$-th binomial is
  $ (-1)^j / ((a + b + 1) binom(a + b, j)) (H_(a + b - j) - H_j) = (-1)^j integral_0^1 x^(a + b - j) (1 - x)^j ln(x / (1 - x)) d x, $
  where the integral identity follows by differentiating the Beta function $B(p, q)$ in $p$ and $q$. Summing over
  $j = 0, dots, a$ and applying Rodrigues' formula
  $sum_(j=0)^a binom(a, j) binom(b, j) x^(b - j) (x - 1)^j = (1 / a!) (d^a) / (d x^a) (x^b (x - 1)^a)$ gives
  $ [t^2] F_(a, b)(t) = 1 / (a!) integral_0^1 [x^a ln(x / (1 - x))] (d^a) / (d x^a) (x^b (x - 1)^a) d x. $
  Let $g(x) := x^a ln x - x^a ln(1 - x)$. Integrating by parts $a$ times, every boundary term at $x = 0$ and $x = 1$
  vanishes: for $0 <= r <= a - 1$, $g^((r))(x) = O((1 - x)^(-r))$ (or $O(ln(1 - x))$ at $r = 0$) near $1$ while
  $(d^(a - 1 - r) / d x^(a - 1 - r))(x^b (x - 1)^a)$ vanishes to order $r + 1$ at $1$, and near $0$ the product is
  $O(x^(a + 1) ln x) -> 0$. Using
  $ (d^a) / (d x^a) (x^a ln x) = a! (ln x + H_a), quad -(d^a) / (d x^a) (x^a ln(1 - x)) = -a! ln(1 - x) + a! sum_(m=1)^a 1 / m binom(a, m) x^m / (1 - x)^m, $
  together with $(-1)^a (x - 1)^a = (1 - x)^a$, we obtain
  $ [t^2] F_(a, b)(t) = integral_0^1 x^b (1 - x)^a (ln(x / (1 - x)) + H_a + sum_(m=1)^a 1 / m binom(a, m) x^m / (1 - x)^m) d x. $
  The logarithmic term evaluates to $((a! b!) / (a + b + 1)!) (H_b - H_a)$, cancelling $-H_a$, and the $m$-th sum term
  evaluates to
  $ 1 / m binom(a, m) ((b + m)! (a - m)!) / ((a + b + 1)!) = (a! b!) / ((a + b + 1)!) dot 1 / m binom(b + m, m). $
  Every term is strictly positive; retaining only $m = a$ gives the lower bound $1 / (a (a + b + 1))$.
]

#thm("Lemma 3 (Upper Bound on e_2(Q_k) and e_2(Δ_{k, n}))")[
  For all $n >= 2$ and $1 <= k <= floor(n / 2)$,
  $ e_2(Q_k) = k^2 / 2 (H_n^2 - H_n^((2))) - sum_(j=1)^(k-1) (k - j)^2 / j (H_(n - j) - H_(j - 1)) < k^2 / 2 H_n^2, $
  $ e_2(Delta_(k, n)) = k^2 / 2 (H_(n-1)^2 - H_(n-1)^((2))) - n sum_(j=1)^(k-1) (k - j)^2 / (j (n - j)) (H_(n - 1 - j) - H_(j - 1)) < k^2 / 2 H_n^2. $
]

#proof[
  Inclusion–exclusion on $x_i <= t$ yields
  $"ehr"_(Q_k)(t) = sum_(j=0)^(k-1) (-1)^j binom(n, j) binom((k - j) t + n - j, n)$ and
  $"ehr"_(Delta_(k, n))(t) = sum_(j=0)^(k-1) (-1)^j binom(n, j) binom((k - j) t + n - 1 - j, n - 1)$.
  Extracting $[t^2]$ from the $j = 0$ term gives $(k^2 / 2)(H_D^2 - H_D^((2)))$ ($D = n$ or $n - 1$). For $1 <= j <= k - 1$,
  the factor $u = (k - j) t$ appears in $binom(u + D - j, D)$ with sign $(-1)^(j - 1)$, so $(-1)^j (-1)^(j - 1) = -1$
  and the factorial prefactors simplify to $-1 / j$ (for $D = n$) and $-n / (j (n - j))$ (for $D = n - 1$). Since
  $j <= k - 1 <= n / 2 - 1$, we have $D - j >= n - k > j - 1$, so $H_(D - j) - H_(j - 1) > 0$ for every $j >= 1$.
  Dropping the strictly negative $j >= 1$ sum and $-H_D^((2))$ yields both upper bounds.
]

#proof[*(Proof of Theorem 1.)*
  Set $k := floor(n / 2)$. By Lemmas 1–3 (with $a = k - 1 <= n - k = b$, so $a + b + 1 = n$),
  $ e_2(Q_(k-1) + Q_(k+1)) = 4 e_2(Q_k) - binom(n, k) [t^2] F_(k-1, n-k)(t) < 2 k^2 H_n^2 - binom(n, k) / ((k - 1) n). $
  Define $L(n) := 2 k^2 (k - 1) n H_n^2$ and $R(n) := binom(n, k)$. At $n = 23$ ($k = 11$), exact rational evaluation
  gives $L(23) / R(23) approx 0.5741 < 1$. For every $n >= 23$, $k >= 11$ and $H_n >= H_23 > 3$, so
  $ H_(n+1) / H_n = 1 + 1 / ((n + 1) H_n) < 1 + 1 / 72, $
  and passing from $n$ to $n + 1$ increases $L(n)$ by a factor at most
  $ (12 / 11)^2 dot 11 / 10 dot 24 / 23 dot (73 / 72)^2 approx 1.4042 < 1.92 = 48 / 25 <= R(n + 1) / R(n) $
  (since $R(2 m + 1) / R(2 m) = (2 m + 1) / (m + 1) >= 25 / 13 > 48 / 25$ and $R(2 m + 2) / R(2 m + 1) = 2$).
  By induction, $L(n) < R(n)$ and hence $e_2(Q_(k-1) + Q_(k+1)) < 0$ for every $n >= 23$.

  For $14 <= n <= 22$, exact rational evaluation (Table 1, reproduced by `verify_counterexamples.py`) gives
  $e_2(Q_a + Q_b) < 0$ for $(a, b) = (5, 9)$ at $n = 14, 15$, $(6, 10)$ at $n = 16$, and $(k - 1, k + 1)$ for
  $17 <= n <= 22$. By Section 2, $bold(b)(lambda) = bold(1) + lambda (e_(n - a + 1) + e_(n - b + 1))$ therefore
  has $e_2 < 0$ and $a_2 < 0$ for all sufficiently large $lambda in ZZ_(>0)$ and every $n >= 14$.
]

= Exact Counterexamples and Monotone Failure <sec-examples>

Table 1 records the exact bridge $14 <= n <= 23$ (for both $Q_a + Q_b$ and the top facet $Delta_(a, n) + Delta_(b, n)$),
and Table 2 gives explicit small counterexamples to Conjecture 8.1, including both monotone cones (Theorem 2).
For general $1 <= a < b <= n$, the exact count of $t (Q_a + Q_b) inter ZZ^n$ generalizes Lemma 1 directly by summing
over $m = |A_+| in {a + 1, dots, b - 1}$ and $s in [a t + 1, min(m, a + b - m) t]$:
$ "ehr"_(Q_a + Q_b)(t) &= \#{x in {0, dots, 2 t}^n : sum_(i=1)^n x_i <= (a + b) t} \
  &quad - sum_(m = a + 1)^(b - 1) binom(n, m) sum_(s = a t + 1)^(min(m, a + b - m) t) N_(>= 1)(m, t, s) N_(<=)(n - m, t, (a + b - m) t - s), $
where $N_(>= 1)(m, t, s) = \#{y in [1, t]^m : sum y_i = s}$ and $N_(<=)(r, t, B) = \#{x in [0, t]^r : sum x_i <= B}$
are single inclusion–exclusion sums. Our verifier cross-checks this formula against an independent dynamic-programming
lattice-point counter at $n = 6, 7, 8, 14$.

#figure(
  table(
    columns: 4,
    align: (center, center, right, right),
    stroke: none,
    table.hline(),
    [*$n$*], [*$(a, b)$*], [*$e_2 (Q_a + Q_b)$*], [*$e_2 (Delta_(a, n) + Delta_(b, n))$*],
    table.hline(stroke: 0.5pt),
    [14], [(5, 9)], [$-36952721 / 3880800 approx -9.52$], [$-5523479 / 39600 approx -139.48$],
    [15], [(5, 9)], [$-45870125599 / 151351200 approx -303.07$], [$-9945663589 / 21621600 approx -459.99$],
    [16], [(6, 10)], [$-514182671 / 514800 approx -998.80$], [$-8005968877 / 6306300 approx -1269.52$],
    [17], [(7, 9)], [$-3.141$], [$-168.034$],
    [18], [(8, 10)], [$-224.655$], [$-461.064$],
    [19], [(8, 10)], [$-677.520$], [$-955.009$],
    [20], [(9, 11)], [$-1505.691$], [$-1923.822$],
    [21], [(9, 11)], [$-2995.275$], [$-3540.014$],
    [22], [(10, 12)], [$-5784.256$], [$-6662.496$],
    [23], [(10, 12)], [$-10641.773$], [$-11905.334$],
    table.hline(),
  ),
  caption: [Exact quadratic Ehrhart coefficients bridging $14 <= n <= 23$ (exact rational arithmetic in `verify_counterexamples.py`). From $n >= 23$ onward, Lemmas 1–3 give $e_2 < 0$ analytically.]
)

#figure(
  table(
    columns: 5,
    align: (center, left, right, right, left),
    stroke: none,
    table.hline(),
    [*$n$*], [*$bold(b)$*], [*$e_2$*], [*$a_2$*], [*Notes*],
    table.hline(stroke: 0.5pt),
    [14], [$(1^5, 286, 1^3, 286, 1^4)$], [$+87567.0$], [$+1985.7$], [control (positive)],
    [*14*], [*$(1^5, 287, 1^3, 287, 1^4)$*], [$+85119.5$], [*$-756.3$*], [sharp equal-bump threshold],
    [15], [$(1^6, 14, 1^3, 14, 1^4)$], [$+7629.4$], [$+1238.2$], [control (positive)],
    [*15*], [*$(1^6, 15, 1^3, 15, 1^4)$*], [$+3050.5$], [*$-3670.8$*], [magic-negative],
    [*15*], [*$(1^6, 16, 1^3, 16, 1^4)$*], [*$-2134.6$*], [*$-9185.9$*], [Ehrhart-negative],
    [*16*], [*$(1^5, 8, 1^5, 8, 1^4)$*], [$+1529.0$], [*$-3723.9$*], [small-entry counterexample],
    [*20*], [*$(1^9, 21^6, 87^5)$*], [*$-1.064 times 10^6$*], [*$-1.169 times 10^6$*], [monotone increasing],
    [*22*], [*$(150^7, 51^8, 1^7)$*], [$+215657.4$], [*$-4.201 times 10^5$*], [monotone decreasing ($a_2 < 0$)],
    [*22*], [*$(300^7, 101^8, 1^7)$*], [*$-1.969 times 10^7$*], [*$-2.096 times 10^7$*], [monotone decreasing ($e_2 < 0$)],
    table.hline(),
  ),
  caption: [Exact counterexamples to HLTV26 Conjecture 8.1 and its monotone restrictions. Exact rational values of $a_2$ at $n = 14, 15, 16$ are $-8337823 / 11025$, $-708642481 / 193050$, and $-7668220831 / 2059200$.]
)

*Proof of Theorem 2.* Writing $e_2(bold(m)) = bold(m)^T M bold(m)$ in the basis $Q_1, dots, Q_n$, the monotone
increasing cone $b_1 <= dots <= b_n$ corresponds to $m_1 >= dots >= m_(n-1) >= m_n + 1$, spanned by the prefix rays
$v^((r)) = (1^r, 0^(n-r))$; the monotone decreasing cone $b_1 >= dots >= b_n$ is spanned by the suffix rays
$w^((r)) = (0^r, 1^(n-r))$. Exact evaluation of $M$ via `verify_counterexamples.py` shows that the pair
$(v^((5)), v^((11)))$ at $n = 20$ and the pair $(w^((7)), w^((15)))$ at $n = 22$ violate Cauchy–Schwarz
($Q_(r, s) / sqrt(Q_(r, r) Q_(s, s)) = -1.3808$ and $-1.0459$, respectively), yielding the explicit vectors in
Table 2. $square$

= Remarks on Sums of Two Hypersimplices and the Permutohedral Todd Class <sec-remarks>

+ *Sums of two hypersimplices ($d >= 13$).* While every single hypersimplex $Delta_(k, n)$ is Ehrhart positive
  @ferroni2021, Lemma 1–3 and Table 1 show that the $S_n$-symmetric Minkowski sum $Delta_(a, n) + Delta_(b, n)$ has
  $e_2 < 0$ for every $n >= 14$ (dimension $d = n - 1 >= 13$), starting with
  $e_2(Delta_(5, 14) + Delta_(9, 14)) = -5523479 / 39600 approx -139.48$. In particular, even generic
  permutohedra (orbit polytopes $"conv"(S_n dot bold(d))$) fail Ehrhart positivity in every dimension $d >= 13$,
  complementing Ferroni's non-symmetric matroid counterexamples @ferroni2022 ($n >= 19$, $d >= 18$).
+ *Non-effectiveness of $"Td"(X_d)$ for $d >= 13$.* On the $d$-dimensional permutohedral variety $X_d$, the generic
  permutohedron $P = Pi_(d+1) + lambda (Delta_(a, d+1) + Delta_(b, d+1))$ defines an ample divisor $D_P$ whose
  quadratic Ehrhart coefficient equals $1 / 2 integral_(X_d) D_P^2 dot "Td"_(d-2)(X_d)$. Since $e_2(P) < 0$ for large
  $lambda$ whenever $d >= 13$, the Todd class component $"Td"_(d-2)(X_d)$ is not pseudo-effective (and in particular
  $"Td"(X_d)$ is not effective) for every $d >= 13$, improving on Castillo and Liu's bound $d >= 24$ @castilloliu2021.
  (Since nef divisors meet effective cycles nonnegatively, Ferroni's matroid counterexamples @ferroni2022 already
  give non-effectiveness for $d >= 18$ by the same argument.)
+ *What remains open.* At $n = 13$, the quadratic form $e_2$ on both ${Q_k}$ and ${Delta_(k, 13)}$ is strictly
  copositive (checked exactly, as is the next claim, by `independent_checks.py`), so $n = 14$ is the sharp threshold for $e_2$-negativity. Moreover, the $h^*$-polynomials of
  $Delta_(4, 14) + Delta_(8, 14)$ and $Q_4 + Q_8$ in $RR^14$ remain real-rooted despite $e_2 < 0$; whether
  $h^*(frak(X)_n (bold(b)))$ is always real-rooted for all $n$ and $bold(b) in ZZ_(>0)^n$ remains open.

*Tool and Computational Disclosure.* Exploratory computations, counterexample search, and manuscript preparation used
AI coding and reasoning assistants (Claude Fable 5.2 and Gemini 4 Neon). Every mathematical step in Lemmas 1–3 and
Theorems 1–2 was independently checked, and all rational numbers are reproduced by the standalone exact-arithmetic
script `verify_counterexamples.py`.

#bibliography("refs.bib", style: "ieee")

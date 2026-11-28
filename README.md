# Generalized Parking-Function Polytopes Are Neither Magic Positive Nor Ehrhart Positive for Every $n \ge 14$

**Complete disproof of Conjecture 8.1 of Hill–Luo–Trinh–Vindas-Meléndez ([arXiv:2607.15503](https://arxiv.org/abs/2607.15503))**  
Dushyant Rajput · AltSlate Labs LLP

<p>
  <a href="paper.pdf"><img alt="Paper (PDF)" src="https://img.shields.io/badge/paper-PDF-b5341f?style=flat-square"></a>
  <img alt="Built with Typst" src="https://img.shields.io/badge/built%20with-Typst-157a86?style=flat-square">
  <img alt="Result" src="https://img.shields.io/badge/HLTV26%20Conj.%208.1-disproved%20(all%20n%20%E2%89%A5%2014)-b5341f?style=flat-square">
  <img alt="Verification" src="https://img.shields.io/badge/exact%20rational%20verifier-~8s%20pure%20Python-2e7d32?style=flat-square">
</p>

**Intuitive explainer:** <https://altslate-labs.github.io/b-parking-magic-disproof/>  
**Companion result:** [Binder–Vecchi disproof](https://github.com/AltSlate-Labs/binder-vecchi-disproof)

<p align="center"><img src="docs/card.png" alt="Result summary card" width="760"></p>

## Summary

Hill, Luo, Trinh, and Vindas-Meléndez conjectured ([arXiv:2607.15503](https://arxiv.org/abs/2607.15503), Conjecture 8.1) that for every $n \ge 3$ and every $\mathbf{b} \in \mathbb{Z}_{>0}^n$, the $\mathbf{b}$-parking-function polytope $\mathfrak{X}_n(\mathbf{b})$ is magic positive.

We disprove this for **every $n \ge 14$**: in fact, for every $n \ge 14$ there exists $\mathbf{b} \in \mathbb{Z}_{>0}^n$ for which $\mathfrak{X}_n(\mathbf{b})$ is **not even Ehrhart positive** ($e_2 < 0$ and $a_2 < 0$).

- **Analytic all-$n \ge 23$ proof:** Exact gap-2 Ehrhart identity for $Q_{k-1} + Q_{k+1}$, Rodrigues/integration-by-parts positive closed form for $[t^2] F_{a,b}(t) > \frac{1}{a(a+b+1)}$, elementary upper bound $e_2(Q_k) < \frac{k^2}{2} H_n^2$, and 3-line induction from $n = 23$.
- **Exact rational bridge ($14 \le n \le 22$) & explicit counterexamples:**
  - $n = 14$: $\mathbf{b} = (1^5, 287, 1^3, 287, 1^4)$ has $a_2 = -\frac{8337823}{11025} \approx -756.3$.
  - $n = 15$: $\mathbf{b} = (1^6, 15, 1^3, 15, 1^4)$ has $a_2 = -\frac{708642481}{193050} \approx -3670.8$; at $16$, $e_2 \approx -2134.6 < 0$.
  - $n = 16$: $\mathbf{b} = (1^5, 8, 1^5, 8, 1^4)$ has $a_2 = -\frac{7668220831}{2059200} \approx -3723.9$.
- **Monotone $\mathbf{b}$ also fails:** Increasing at $n = 20$ ($\mathbf{b} = (1^9, 21^6, 87^5)$) and decreasing at $n = 22$ ($\mathbf{b} = (150^7, 51^8, 1^7)$ for $a_2 < 0$, $(300^7, 101^8, 1^7)$ for $e_2 < 0$).
- **Top-facet corollary:** The $S_n$-symmetric sum of two hypersimplices $\Delta_{a,n} + \Delta_{b,n}$ has $e_2 < 0$ for every $n \ge 14$ ($d = n - 1 \ge 13$), implying $\mathrm{Td}_{d-2}(X_d)$ is not pseudo-effective on the permutohedral variety $X_d$ for every $d \ge 13$ (sharpening Castillo–Liu 2021's $d \ge 24$).

## Verify Locally

```bash
python3 verify_counterexamples.py
```

Zero external dependencies; runs in ~8 seconds using exact `fractions.Fraction` arithmetic.

## Independent checks

```bash
python3 independent_checks.py   # about 45 s, needs sympy for the last item
```

A second script, written separately from the verifier. It reproduces the source paper's own worked example $\mathfrak{X}_3(2,3,1)$ and its Theorem 7.2, checks Lemmas 1–3 against brute force, checks the bilinear method against direct Ehrhart polynomials, and checks the two claims in the final remark (strict copositivity of $e_2$ at $n = 13$, and real-rooted $h^*$-polynomials).

**Not machine-checked:** the Todd-class remark, which is a standard intersection-theory argument applied to the computed $e_2 < 0$.

## Files

```
paper.typ / paper.pdf                  paper source & compiled PDF (typst compile paper.typ)
refs.bib                               bibliography
verify_counterexamples.py              self-contained exact-rational verifier
arxiv/                                 LaTeX source for arXiv (main.tex, main.bbl, refs.bib, main.pdf)
b-parking-magic-disproof-arxiv.tar.gz  ready-to-upload arXiv tarball
ARXIV_SUBMISSION.md                    arXiv build & upload instructions
docs/index.html                        intuitive explainer (GitHub Pages)
```

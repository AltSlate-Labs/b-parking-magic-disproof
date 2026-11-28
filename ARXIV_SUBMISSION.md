# arXiv Submission — Disproof of HLTV26 Conjecture 8.1

The self-contained LaTeX source lives in `arxiv/`. The ready-to-upload bundle is
`b-parking-magic-disproof-arxiv.tar.gz` at the repo root.

## What's in the bundle
```
main.tex     # self-contained article (article class; geometry, amsmath, amssymb, amsthm, booktabs, natbib, hyperref)
main.bbl     # pre-built bibliography (so arXiv need not run bibtex)
refs.bib     # bib source (for reference / re-builds)
```

## Build locally
```bash
cd arxiv
pdflatex main && bibtex main && pdflatex main && pdflatex main
```

## Rebuild the tarball
```bash
cd arxiv && tar czf ../b-parking-magic-disproof-arxiv.tar.gz main.tex main.bbl refs.bib
```

## Upload metadata
- **Primary category:** `math.CO` (Combinatorics)
- **Optional cross-list:** `math.AG` (Algebraic Geometry, for the permutohedral Todd-class remark)
- **Comments:** 7 pages; disproves Conjecture 8.1 of arXiv:2607.15503 for every n >= 14. Accompanying exact-rational verification script available in the repository.

#!/usr/bin/env python3
"""Independent checks for the parking-function note (needs sympy for item 6; about 45 s). Complements verify_counterexamples.py.

1. Definitions against the source paper (arXiv:2607.15503): its worked example X_3(2,3,1), Theorem 7.2, and
   the inequality description (Theorem 2.2) by brute force.
2. The bilinear e_1, e_2, a_2 method against directly interpolated Ehrhart polynomials.
3. Lemmas 1-3 against brute force and exact interpolation.
4. Strict copositivity of the e_2 form at n = 12, 13 (so n = 14 is the first n with e_2 < 0).
5. Pairs with e_2 < 0 at n = 14.
6. Real-rootedness of the h*-polynomials of Q_4 + Q_8 and Delta_{4,14} + Delta_{8,14}.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import time, random
from verify_counterexamples import count_dp, interpolate, magic, d_of_b, build_e1_e2_Q, eval_b
from fractions import Fraction as F
from math import comb
from itertools import combinations, product
t0=time.time()
def ehr_b(b):
    n=len(b); d=d_of_b(b)
    return interpolate([count_dp([t*x for x in d]) if t else 1 for t in range(n+1)])
# (a) HLTV's own worked example and classification
m=magic(ehr_b([2,3,1]),3); assert m==[1,F(59,6),F(115,3),54]
print("X_3(2,3,1) magic:",[str(c) for c in m]," HLTV Sec.8: 1, 59/6, 115/3, 54 ->",m==[1,F(59,6),F(115,3),54])
print("X_2(1,1) magic:",[str(c) for c in magic(ehr_b([1,1]),2)]," (HLTV Thm 7.2: coefficient -1/2)")
neg=[(n,a,b) for n in range(2,7) for a in range(1,5) for b in range(1,5) if min(magic(ehr_b([a]+[b]*(n-1)),n))<0]
assert neg==[(2,1,1)]
print("X_n(a,b,..,b), n<=6, a,b<=4, not magic positive:",neg," (HLTV: only (2,1,1))")
print("all b in {1..4}^3 magic positive:",all(min(magic(ehr_b(list(b)),3))>=0 for b in product(range(1,5),repeat=3)))
# brute-force definition check: lattice points of the polytope from parking-function inequalities vs count_dp
def brute_pts(b):
    n=len(b); S=[sum(b[:i+1]) for i in range(n)]; Sig=[0]
    for k in range(1,n+1): Sig.append(Sig[-1]+S[n-k])
    c=0
    for x in product(range(1,S[-1]+1),repeat=n):
        s=sorted(x,reverse=True)
        if all(sum(s[:k])<=Sig[k] for k in range(1,n+1)): c+=1
    return c
ok=all(brute_pts(list(b))==count_dp(d_of_b(list(b))) for b in [(1,1,1),(2,3,1),(3,2,2),(1,2,1,2),(2,1,3,1),(1,1,1,1)])
assert ok
print("inequality description (HLTV Thm 2.2) brute force vs DP counter:",ok)
# (b) bilinear a_2 method vs direct Ehrhart polynomial
random.seed(1); bad=0
for n in (5,6,7):
    e1v,M=build_e1_e2_Q(n)
    for _ in range(6):
        b=[random.randint(1,4) for _ in range(n)]
        e=ehr_b(b); a2d=magic(e,n)[2]
        e1,e2,a2=eval_b(b,e1v,M)
        bad+= (e1!=e[1]) or (e2!=e[2]) or (a2!=a2d)
assert bad==0
print("bilinear e1,e2,a2 vs direct Ehrhart, 18 random b (n=5,6,7): mismatches",bad)
# (b2) Lemmas 1-3 against brute force / exact interpolation
from math import factorial
def Hn(m,p=1): return sum(F(1,i**p) for i in range(1,m+1))
def brute(n,U,t,top=False):
    c=0
    for x in product(range(2*t+1),repeat=n):
        s=sorted(x,reverse=True); ps=0; good=True
        for j in range(n):
            ps+=s[j]
            if ps>t*U[j]: good=False; break
        if good and (not top or ps==t*U[n-1]): c+=1
    return c
bad=0
for n in (4,5):
    for k in range(2,n):
        U=[2*j if j<=k-1 else (2*k-1 if j==k else 2*k) for j in range(1,n+1)]; Uk=[2*min(j,k) for j in range(1,n+1)]
        for t in (1,2):
            bad+= brute(n,U,t)!=brute(n,Uk,t)-comb(n,k)*sum(comb(r+k-1,k-1)*comb(r+n-k,n-k) for r in range(t))
            if k<=n-2: bad+= brute(n,U,t,True)!=brute(n,Uk,t,True)-comb(n,k)*sum(comb(r+k-1,k-1)*comb(r+n-k-1,n-k-1) for r in range(t))
for a in range(1,6):
    for b in range(a,8):
        co=interpolate([sum(comb(r+a,a)*comb(r+b,b) for r in range(t)) for t in range(a+b+2)])
        cf=F(factorial(a)*factorial(b),factorial(a+b+1))*(Hn(b)+sum(F(comb(b+m,m),m) for m in range(1,a+1)))
        bad+= co[2]!=cf or not cf>F(1,a*(a+b+1))
for n in range(2,10):
    for k in range(1,n//2+1):
        co=interpolate([sum((-1)**j*comb(n,j)*comb((k-j)*t+n-j,n) for j in range(k)) for t in range(n+1)])
        cf=F(k*k,2)*(Hn(n)**2-Hn(n,2))-sum(F((k-j)**2,j)*(Hn(n-j)-Hn(j-1)) for j in range(1,k))
        bad+= co[2]!=cf or not cf<F(k*k,2)*Hn(n)**2
assert bad==0
print("Lemmas 1-3 vs brute force and exact interpolation: mismatches",bad)
# (c) strict copositivity of the e2 form, built independently with the DP counter
def forms(n):
    def e2(D,top): 
        deg=n-1 if top else n
        return interpolate([count_dp([t*x for x in D],top=top) if t else 1 for t in range(deg+1)])[2]
    out={}
    for top,K in ((False,range(1,n+1)),(True,range(1,n))):
        K=list(K); d={k:e2([1]*k+[0]*(n-k),top) for k in K}
        M=[[F(0)]*len(K) for _ in K]
        for i,a in enumerate(K):
            M[i][i]=d[a]
            for j,b in enumerate(K):
                if j>i: M[i][j]=M[j][i]=(e2([2]*a+[1]*(b-a)+[0]*(n-b),top)-d[a]-d[b])/2
        out["Delta" if top else "Q"]=M
    return out
def solve(A,rhs):
    n=len(A); A=[r[:]+[rhs[i]] for i,r in enumerate(A)]
    for c in range(n):
        p=next((r for r in range(c,n) if A[r][c]!=0),None)
        if p is None: return None
        A[c],A[p]=A[p],A[c]; pv=A[c][c]; A[c]=[x/pv for x in A[c]]
        for r in range(n):
            if r!=c and A[r][c]!=0:
                f=A[r][c]; A[r]=[x-f*y for x,y in zip(A[r],A[c])]
    return [A[i][n] for i in range(n)]
def strictly_copositive(M):
    n=len(M); 
    if all(M[i][j]>=0 for i in range(n) for j in range(n)) and all(M[i][i]>0 for i in range(n)): return "yes (all entries >= 0)"
    for r in range(1,n+1):
        for I in combinations(range(n),r):
            y=solve([[M[i][j] for j in I] for i in I],[F(1)]*r)
            if y is None: return "UNDECIDED (singular block %s)"%(I,)
            if all(v<0 for v in y): return "NO (negative stationary value on %s)"%(I,)
    return "yes (exhaustive KKT check over all %d faces; %d negative entries)"%(2**n-1,sum(M[i][j]<0 for i in range(n) for j in range(n)))
for n in (12,13,14):
    f=forms(n)
    for name in ("Q","Delta"):
        Mx=f[name]; mn=min(Mx[i][j] for i in range(len(Mx)) for j in range(len(Mx)))
        res=strictly_copositive(Mx) if n<14 else ("min pair interaction %.3f"%float(mn))
        neg2=[(i+1,j+1) for i in range(len(Mx)) for j in range(i+1,len(Mx)) if Mx[i][i]+Mx[j][j]+2*Mx[i][j]<0]
        assert (n==14 and neg2) or (n<14 and res.startswith("yes") and not neg2)
        print("n=%d %-5s e2 form strictly copositive: %s | pairs with e2(sum)<0: %s"%(n,name,res,neg2[:6]),flush=True)
# (d) h*-polynomials real-rooted?
import sympy as sp
z=sp.Symbol('z')
for name,D,top,d in (("Q_4+Q_8 in R^14",[2]*4+[1]*4+[0]*6,False,14),("Delta_{4,14}+Delta_{8,14}",[2]*4+[1]*4+[0]*6,True,13)):
    co=interpolate([count_dp([t*x for x in D],top=top) if t else 1 for t in range(d+1)])
    ev=lambda t: sum(c*F(t)**k for k,c in enumerate(co))
    h=[sum((-1)**j*comb(d+1,j)*ev(k-j) for j in range(k+1)) for k in range(d+1)]
    assert all(v.denominator==1 for v in h)
    p=sp.Poly(sum(int(v)*z**k for k,v in enumerate(h)),z)
    sq=sp.Poly(p.as_expr()/sp.gcd(p,p.diff()).as_expr(),z) if sp.gcd(p,p.diff()).degree()>0 else p
    assert sp.count_roots(sq)==sq.degree() and co[2]<0
    print("%s: e2=%.3f, h* degree %d, min coeff %d, distinct real roots %d of %d distinct roots"%(name,float(co[2]),p.degree(),min(h),sp.count_roots(sq),sq.degree()))
print("ALL INDEPENDENT CHECKS PASSED in %.0fs"%(time.time()-t0))

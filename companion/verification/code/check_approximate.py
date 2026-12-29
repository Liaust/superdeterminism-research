"""Exact rational feasibility/cost certificate for the continuum grid construction.
The continuum lifting and mollification arguments are separate analytic lemmas.
"""
from pathlib import Path
from fractions import Fraction as F
import math,json,hashlib
import numpy as np
import argparse
ap=argparse.ArgumentParser();ap.add_argument('--model',required=True);ap.add_argument('--out',required=True);args=ap.parse_args()
model_path=Path(args.model);model=json.loads(model_path.read_text());assert model['schema_version']=='path-a-rational-cyclic-kernel/1'
n=model['N'];num=model['numerators'];den=model['denominator']
assert type(n)is int and n==128 and type(den)is int and den>0
assert len(num)==n and all(len(row)==n for row in num) and all(type(x)is int for row in num for x in row)
assert min(min(r) for r in num)>0
assert all(sum(r)==den for r in num)
assert all(sum(num[i][j] for i in range(n))==den for j in range(n))
assert all(sum(num[i][(i+k)%n] for i in range(n))==den for k in range(n))
assert all(num[i][j]==num[j][i]==num[(i+n//2)%n][(j+n//2)%n] for i in range(n) for j in range(n))
# Rational Machin bounds, then coarsen to a 20-decimal enclosing interval.
def atan_bounds(x,count=25):
 s=sum(((-1)**j*x**(2*j+1)/F(2*j+1) for j in range(count)),F(0));other=s+(-1)**count*x**(2*count+1)/F(2*count+1);return min(s,other),max(s,other)
a,b=atan_bounds(F(1,5));c,d=atan_bounds(F(1,239));lo=16*a-4*d;hi=16*b-4*c;scale=10**20;digit=(lo*scale).numerator//(lo*scale).denominator;assert digit==(hi*scale).numerator//(hi*scale).denominator
plo,phi=F(digit,scale),F(digit+1,scale);assert phi<F(22,7)
def cos_bounds(k):
 k=min(k,n-k);x=F(2*k,n)*(plo+phi)/2;s=sum(((-1)**j*x**(2*j)/F(math.factorial(2*j)) for j in range(19)),F(0));error=F(22,7)**38/F(math.factorial(38))+F(k,n)*(phi-plo);return s-error,s+error
sig=[1 if (i<n//4 or i>=3*n//4) else -1 for i in range(n)];errors=[]
for k in range(n):
 exact=F(sum(sig[i]*sig[(i+k)%n]*num[i][(i+k)%n] for i in range(n)),den);cl,ch=cos_bounds(k);errors.append(max(abs(exact-cl),abs(exact-ch)))
grid_error=max(errors)
# All pair distances of grid settings, exactly in integer arithmetic.
assert 2*den<2**63
arr=np.array(num,dtype=np.int64);ds=np.array([arr[np.arange(n),(np.arange(n)+k)%n] for k in range(n)]);Dnum=0;witness=None
for shift in range(n):
 values=np.abs(ds[:,None,:]-np.roll(ds,-shift,axis=1)[None,:,:]).sum(axis=2);i,j=np.unravel_index(np.argmax(values),values.shape);v=int(values[i,j])
 if v>Dnum:Dnum=v;witness=[int(i),int(j),shift]
adj=np.abs(np.roll(arr,-1,axis=0)-arr);S=max(int(adj[np.arange(n),(np.arange(n)+k)%n].sum()) for k in range(n));Lupper=F(S*n,2*den)/plo;Dgrid=F(Dnum,2*den);Dupper=Dgrid+F(S,den)
radius=F(1,10**7);epsilon=phi**2/F(4*n*n)+grid_error/2+2*Lupper*radius
assert Lupper<F(129,250) and Dupper<F(8,25) and epsilon<F(151,10**6)
assert (Dupper+1)**2<2
# Robust midpoint-only lower bound at the same declared error budget.
def sin_bounds(x):
 s=sum(((-1)**j*x**(2*j+1)/F(math.factorial(2*j+1)) for j in range(12)),F(0));err=x**25/F(math.factorial(25));return s-err,s+err
w=F(1,50);s2lo,_=sin_bounds(2*w);_,s1hi=sin_bounds(w);declared_epsilon=F(151,10**6);midpoint_lower=(s2lo-2*s1hi**2-4*declared_epsilon)/(2*w);assert midpoint_lower>F(241,250)
bounds={'L_upper':Lupper,'D_grid':Dgrid,'D_continuum_upper':Dupper,'grid_correlator_error_upper':grid_error,'smoothed_full_probability_TV_error_upper':epsilon,'midpoint_only_L_lower_at_declared_error':midpoint_lower}
receipt={'status':'exact_rational_discrete_certificate_passed','qualification':'Continuum conclusions additionally require the lifting, TV-speed, interpolation, mollification and midpoint-bound proofs in the accompanying research note; not a formal proof or a novelty verdict.','N':n,'all_marginal_diagonal_symmetry_constraints_exact':True,'minimum_numerator':min(map(min,num)),'denominator':den,'pi_interval':[str(plo),str(phi)],'D_grid_witness':witness,'max_adjacent_L1_numerator':S,'bounds':{k:{'rational':str(v),'decimal':float(v)} for k,v in bounds.items()},'declared_resource_triple':{'D_max':'8/25','L_max':'129/250','epsilon_max':'151/1000000'},'declared_midpoint_lower_bound':'241/250','model_sha256':hashlib.sha256(model_path.read_bytes()).hexdigest(),'code_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest()}
with Path(args.out).open('x') as f:json.dump(receipt,f,indent=2);f.write('\n')
print(json.dumps({'status':receipt['status'],'N':n,'bounds':{k:float(v) for k,v in bounds.items()}},indent=2))

"""Fresh coefficient-only second-order correction to a fresh exhaustive grid."""
from pathlib import Path
from fractions import Fraction as Q
import hashlib,json,resource,time,os,argparse
from flint import arb,ctx
p=argparse.ArgumentParser();p.add_argument('--candidate',required=True);p.add_argument('--certificate',required=True);p.add_argument('--out',required=True);args=p.parse_args()
assert not Path(args.out).exists()
resource.setrlimit(resource.RLIMIT_AS,(4*1024**3,4*1024**3))
resource.setrlimit(resource.RLIMIT_CPU,(120,120))
start=time.monotonic();ctx.prec=160
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
candidate=json.loads(Path(args.candidate).read_text())
cert=json.loads(Path(args.certificate).read_text())
assert candidate['schema_version']=='path-a-null-potential-witness-v1'
assert candidate['base_coefficients']==['pi^2/6-469/250','2/25','-3/100','7/500']
coeff=[(k,l,Q(a)) for k,l,a in candidate['coefficients_rational']]
assert len(coeff)==100
assert {(k,l) for k,l,c in coeff}=={(k,l) for k in range(1,11) for l in range(1,11)}
assert cert['candidate_sha256']==sha(Path(args.candidate))
assert cert['Ftt_bound']==cert['Fts_bound']==400
assert cert['D_grid_N']==512
pi=arb.pi(); ball=lambda x:arb(x.numerator)/x.denominator
C={};S={}
def add(table,key,value): table[key]=table.get(key,arb(0))+value
for k,l,c in coeff:
    for m in [k,k+1]:
        a=ball(c*Q(l,2*(k+l+1))); b=-ball(c*Q(m,2*(k+l+1)))
        add(C,(m,l),a);add(C,(l,m),a)
        add(S,(m,l),b);add(S,(l,m),b)
b=[pi*pi/6-arb(469)/250,arb(2)/25,-arb(3)/100,arb(7)/500]
qmean=arb(0)
for k,bk in enumerate(b,1):
    add(C,(1,k),bk);add(C,(k,1),bk)
    add(S,(1,k),-k*bk);add(S,(k,1),-k*bk)
    qmean-=(-1)**k*bk
fourier={}
for p,q in set(C)|set(S):
    for sp in [-1,1]:
        for sq in [-1,1]:
            add(fourier,(sp*p,sq*q),(C.get((p,q),arb(0))-sp*sq*S.get((p,q),arb(0)))/4)
for p,q in [(1,0),(-1,0),(0,1),(0,-1)]: add(fourier,(p,q),qmean/2)
aa={};bb={}
for (p,q),a in fourier.items():
    r=p+q; add(aa,r,4*p*p*abs(a));add(bb,r,4*r*r*abs(a))
AP=sum((x*x for x in aa.values()),arb(0)).sqrt()
BP=sum((x*x for x in bb.values()),arb(0)).sqrt()
w=[arb(0),arb(0),arb(0)]; cells=128
for i in range(cells):
    # Exact dyadic interval multiplied by enclosing pi: [i*pi/(2m),(i+1)*pi/(2m)].
    t=arb((2*i+1,-9),(1,-9))*pi
    W=t*t+arb(1)/2-pi*pi/4+3*pi*t.cos()/4
    Wp=2*t-3*pi*t.sin()/4
    Wpp=2-3*pi*t.cos()/4
    for j,x in enumerate([W,Wp,Wpp]): w[j]+=abs(x)/cells
A=4*w[0]+w[2]+AP; B=8*w[0]+8*w[1]+2*w[2]+BP
def upper(x,scale=10**12):
    n=int((x*scale).upper().ceil().unique_fmpz())
    q=Q(n,scale); assert ball(q)>=x.upper(); return q
Au=upper(A);Bu=upper(B)
# Take the better of the new integrated enclosure and the inherited pointwise cap.
Aused=min(Au,Q(400));Bused=min(Bu,Q(1600))
N=512;pu=Q(22,7);grid=Q(cert['D_grid_upper'])
e_settings=(Aused+Q(1,2))*pu**2/(4*N*N)
e_hidden=(Bused+1)*pu**2/(8*N*N)
bound=grid+e_settings+e_hidden
fallback=grid+((Q(400)+Q(1,2))/4+Q(1601,8))*pu**2/(N*N)
rec={'status':'bounded_integrated_derivative_enclosures_completed','qualification':'Candidate upper conditional on the new analytic interpolation/BV quadrature proof and old exhaustive grid; independent review required.',
     'baseline_interval_cells':cells,'arb_bits':ctx.prec,'fourier_modes':len(fourier),'frequency_groups':len(aa),
     'W_integral_mean_upper':[str(upper(x)) for x in w],'AP_upper':str(upper(AP)),'BP_upper':str(upper(BP)),
     'A_interval':str(A),'B_interval':str(B),'A_new_upper':str(Au),'B_new_upper':str(Bu),'A_used':str(Aused),'B_used':str(Bused),
     'D_grid_upper':str(grid),'settings_error_upper':str(e_settings),'hidden_error_upper':str(e_hidden),'D_candidate_upper':str(bound),'fallback_D_upper':str(fallback),
     'decimal_displays':{'A':float(Au),'B':float(Bu),'D_candidate':float(bound),'fallback_D':float(fallback),'settings_error':float(e_settings),'hidden_error':float(e_hidden)},
     'old_D_upper':cert['D_continuum_upper'],'improves_old':bound<Q(cert['D_continuum_upper']),'below_022':bound<Q(22,100),
     'elapsed_seconds':time.monotonic()-start,'cpu_seconds':time.process_time(),'peak_rss_KiB':resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,
     'solver_calls':0,'physical_profile_grid_evaluations':0,'candidate_sha256':sha(Path(args.candidate)),'certificate_sha256':sha(Path(args.certificate)),'code_sha256':sha(Path(__file__))}
with Path(args.out).open('x') as f: json.dump(rec,f,indent=2);f.write('\n')
print(json.dumps(rec),flush=True)

"""Arb and exact-integer certificate for rational null-potential coefficients.
Analytic identities, corner argument and quadrature bounds are in the proof note.
"""
from pathlib import Path
from fractions import Fraction as Q
from functools import lru_cache
import argparse,json,time,hashlib,os,sys,platform,traceback
import numpy as np
from flint import arb,ctx,__version__ as flint_version
ap=argparse.ArgumentParser();ap.add_argument('--candidate',required=True);ap.add_argument('--out',required=True);ap.add_argument('--n',type=int,default=8192);args=ap.parse_args()
out=Path(args.out);assert not out.exists();start=time.time();ctx.prec=128;pi=arb.pi();scale=10**6
input_path=Path(args.candidate);raw=json.loads(input_path.read_text())
phase='input';state={}
def failed(kind,error,tb):
 record={'status':'bounded_certificate_failed','phase':phase,'exception':kind.__name__,
         'message':str(error),'state':state,'seconds':time.time()-start,
         'candidate_sha256':hashlib.sha256(input_path.read_bytes()).hexdigest(),
         'code_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest()}
 with out.with_suffix('.failure.json').open('x') as stream:json.dump(record,stream,indent=2);stream.write('\n')
 traceback.print_exception(kind,error,tb)
sys.excepthook=failed
cpu_name=next((line.split(':',1)[1].strip() for line in Path('/proc/cpuinfo').read_text().splitlines() if line.startswith('model name')),'unknown')
environment={'pid':os.getpid(),'python':sys.version,'numpy':np.__version__,'python_flint':flint_version,
             'platform':platform.platform(),'cpu_model':cpu_name,'cpu_affinity_count':len(os.sched_getaffinity(0)),
             'thread_environment':{k:os.environ.get(k) for k in ['OPENBLAS_NUM_THREADS','OMP_NUM_THREADS','MKL_NUM_THREADS']},
             'candidate_sha256':hashlib.sha256(input_path.read_bytes()).hexdigest(),
             'code_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest()}
with out.with_suffix('.start.json').open('x') as stream:json.dump(environment,stream,indent=2);stream.write('\n')
print(json.dumps({'stage':'started',**environment}),flush=True)
# Exact coefficient input: no optimizer or floating-point rounding is required.
assert raw['schema_version']=='path-a-null-potential-witness-v1'
assert raw['base_coefficients']==['pi^2/6-469/250','2/25','-3/100','7/500']
coeff=[(k,l,Q(c)) for k,l,c in raw['coefficients_rational']]
assert len(coeff)==100 and {(k,l) for k,l,c in coeff}=={(k,l) for k in range(1,11) for l in range(1,11)}
K=max(max(k+1,l) for k,l,c in coeff)
C=[[Q(0) for _ in range(K)] for _ in range(K)];S=[[Q(0) for _ in range(K)] for _ in range(K)]
for k,l,c in coeff:
 for m in [k,k+1]:
  C[m-1][l-1]+=c*2*l/(4*(k+l+1));C[l-1][m-1]+=c*2*l/(4*(k+l+1))
  S[m-1][l-1]-=c*2*m/(4*(k+l+1));S[l-1][m-1]-=c*2*m/(4*(k+l+1))
ball=lambda q:arb(q.numerator)/q.denominator
CA=[[ball(x) for x in row] for row in C];SA=[[ball(x) for x in row] for row in S]
b=[pi*pi/6-arb('469/250'),arb('2/25'),arb('-3/100'),arb('7/500')]
def comp(t):
 G=t*t+arb('1/2')-pi*pi/4+3*pi/4*t.cos();dG=2*t-3*pi/4*t.sin();ddG=2-3*pi/4*t.cos()
 H=arb(0);dH=arb(0);ddH=arb(0)
 for k,bk in enumerate(b,1):
  c=(2*k*t).cos();s=(2*k*t).sin();G+=bk*(c-(-1)**k);dG-=2*k*bk*s;ddG-=4*k*k*bk*c;H-=k*bk*s;dH-=2*k*k*bk*c;ddH+=4*k**3*bk*s
 return G,H,dG,dH,ddG,ddH

def feature(t):
 co=[(2*i*t).cos() for i in range(1,K+1)];si=[(2*i*t).sin() for i in range(1,K+1)]
 cc=[sum((a*x for a,x in zip(row,co)),arb(0)) for row in CA]
 ss=[sum((a*x for a,x in zip(row,si)),arb(0)) for row in SA]
 cs=[sum((a*(j+1)*x for j,(a,x) in enumerate(zip(row,si))),arb(0)) for row in CA]
 sc=[sum((a*(j+1)*x for j,(a,x) in enumerate(zip(row,co))),arb(0)) for row in SA]
 return comp(t),co,si,cc,ss,cs,sc

def calc(v,w):
 (G,H,dG,dH,ddG,ddH),co,si,_,_,_,_=v
 (J,V,dJ,dV,ddJ,ddV),cw,sw,cc,ss,cs,sc=w
 F=1+co[0]*J+cw[0]*G+si[0]*V+sw[0]*H
 Ft=-2*si[0]*J+cw[0]*dG+2*co[0]*V+sw[0]*dH
 Ftt=-4*co[0]*J+cw[0]*ddG-4*si[0]*V+sw[0]*ddH
 Fts=-2*si[0]*dJ-2*sw[0]*dG+2*co[0]*dV+2*cw[0]*dH
 for i in range(K):
  f=co[i]*cc[i]+si[i]*ss[i]
  F+=f;Ft+=2*(i+1)*(-si[i]*cc[i]+co[i]*ss[i]);Ftt-=4*(i+1)**2*f
  Fts+=4*(i+1)*(si[i]*cs[i]+co[i]*sc[i])
 return F,Ft,Ftt,Fts

def box(i,d):return arb((2*i+1,-d-1),(1,-d-1))*pi
@lru_cache(maxsize=None)
def corner_feature(i,d,sgn):return feature(sgn*(pi/2-box(i,d)))
phase='positivity_and_hessian'
near_depth=14;near=box(0,near_depth);vt=feature(pi/2-near)
corner_lower=[]
for sign in [-1,1]:
 ws=feature(sign*(pi/2-near))
 deriv=-calc(vt,ws)[1];deriv_s=-sign*calc(ws,vt)[1]
 assert deriv>arb('1/2') and deriv_s>arb('1/2'),(sign,str(deriv),str(deriv_s))
 corner_lower.append({'sign':sign,'t_lower':str(deriv.lower()),'t_upper':str(deriv.upper()),
                      's_lower':str(deriv_s.lower()),'s_upper':str(deriv_s.upper())})
# Both signs of s, global reflection and exchange cover the folded torus.
stack=[(0,0,1)];accepted=0;corners=0;depthmax=0;Btt=400;Bts=400
processed=0;leaves=[];MAX_DEPTH=20;MAX_BOXES=500000;area=0
while stack:
 i,j,d=stack.pop();depthmax=max(depthmax,d)
 processed+=1;state={'processed_boxes':processed,'accepted_boxes':accepted,'max_depth':depthmax,'current_box':[i,j,d]}
 assert processed<=MAX_BOXES,state
 if processed%5000==0:print(json.dumps({'stage':phase,**state,'seconds':time.time()-start}),flush=True)
 results=[calc(corner_feature(i,d,1),corner_feature(j,d,sgn)) for sgn in [-1,1]]
 near_corner=(i+1)*2**near_depth<=2**d and (j+1)*2**near_depth<=2**d
 positive=near_corner or all(r[0]>0 for r in results)
 bounded=all(abs(r[2])<Btt and abs(r[3])<Bts for r in results)
 if positive and bounded:
  accepted+=1;corners+=int(near_corner);leaves.append([i,j,d,near_corner]);area+=4**(MAX_DEPTH-d);continue
 assert d<MAX_DEPTH,(i,j,d,[list(map(str,r)) for r in results])
 stack.extend((2*i+a,2*j+b,d+1) for a in [0,1] for b in [0,1])
assert area==4**(MAX_DEPTH-1),area
cover_path=out.with_suffix('.cover.json')
with cover_path.open('x') as stream:json.dump(leaves,stream);stream.write('\n')
positivity={'status':'positivity_and_hessian_passed','accepted_boxes':accepted,'processed_boxes':processed,
            'corner_boxes':corners,'max_depth':depthmax,'corner_width':'pi/16384',
            'corner_F_exact':0,'corner_inward_derivative_lower':'1/2','derivative_enclosures':corner_lower,
            'Ftt_bound':Btt,'Fts_bound':Bts,'exact_area_in_pi_squared_units':'1/4',
            'cover_sha256':hashlib.sha256(cover_path.read_bytes()).hexdigest(),
            'candidate_sha256':environment['candidate_sha256'],'seconds':time.time()-start}
with out.with_suffix('.positivity.json').open('x') as stream:json.dump(positivity,stream,indent=2);stream.write('\n')
print(json.dumps({'stage':'positivity_and_hessian_passed','boxes':accepted,'corner_boxes':corners,'depth':depthmax,'seconds':time.time()-start}),flush=True)
# Enclose one-dimensional factors, then use only exact fixed-width integers.
def integers(x):
 lo=int((x*scale).lower().floor().unique_fmpz());hi=int((x*scale).upper().ceil().unique_fmpz())
 assert arb(lo)/scale<=x.lower() and arb(hi)/scale>=x.upper()
 return lo,hi

def data(n,which):
 vals=[]
 for i in range(n):
  t=pi*(arb(2*i+1)/(2*n)-arb('1/2'));(G,H,dG,dH,_,_),co,si,cc,ss,_,_=feature(t)
  # Baseline factors; null part is sin(t)*g(s)+cos(t)*h(s) for Ft,
  # and cos(t)*g(s)+sin(t)*h(s) for F.
  if which=='Ft':g=[-2*(j+1)*x for j,x in enumerate(cc)];hh=[2*(j+1)*x for j,x in enumerate(ss)]
  else:g=cc;hh=ss
  vals.append([integers(x) for x in [co[0],si[0],G,H,dG,dH,*co,*si,*g,*hh]])
 assert max(abs(x) for row in vals for pair in row for x in pair)<100*scale
 a=np.asarray(vals,dtype=np.int64).transpose(1,2,0)
 return a

def mul(x,y):
 a=x[0]*y[0];b=x[0]*y[1];c=x[1]*y[0];d=x[1]*y[1]
 return np.stack([np.minimum(np.minimum(a,b),np.minimum(c,d)),np.maximum(np.maximum(a,b),np.maximum(c,d))])
def neg(x):return np.stack([-x[1],-x[0]])
def absmax(x):return np.maximum(abs(x[0]),abs(x[1]))

def combine(v,w,which):
 if which=='Ft':z=neg(2*mul(v[1],w[2]))+mul(w[0],v[4])+2*mul(v[0],w[3])+mul(w[1],v[5])
 else:z=scale**2+mul(v[0],w[2])+mul(w[0],v[2])+mul(v[1],w[3])+mul(w[1],v[3])
 for j in range(K):
  first=v[6+K+j] if which=='Ft' else v[6+j]
  second=v[6+j] if which=='Ft' else v[6+K+j]
  z=z+mul(first,w[6+2*K+j])+mul(second,w[6+3*K+j])
 return z

n=args.n;assert n>0 and n%4==0
# Derive the overflow bound from actual outward integer factor endpoints.
# Python integers are unbounded here; triangle bounds cover every intermediate.
def magnitude_bound(v,which):
 m=[max(abs(int(y)) for y in x.flat) for x in v]
 if which=='Ft':bound=2*m[1]*m[2]+m[0]*m[4]+2*m[0]*m[3]+m[1]*m[5]
 else:bound=scale**2+2*m[0]*m[2]+2*m[1]*m[3]
 for j in range(K):
  a=m[6+K+j] if which=='Ft' else m[6+j]
  b=m[6+j] if which=='Ft' else m[6+K+j]
  bound+=a*m[6+2*K+j]+b*m[6+3*K+j]
 return bound
phase='sensitivity';v=data(n,'Ft');L_integer_magnitude=magnitude_bound(v,'Ft')
state={'L_integer_sum_bound':str(n*L_integer_magnitude)}
assert n*L_integer_magnitude<2**63
maxsum=0;witness=None
for d in range(n):
 w=np.roll(v,-d,axis=2);z=combine(v,w,'Ft');summed=int(absmax(z).sum())
 if summed>maxsum:maxsum=summed;witness=d
 if d and d%2048==0:print(json.dumps({'stage':'L_grid_progress','diagonals':d,'total':n,'seconds':time.time()-start}),flush=True)
Lgrid=Q(maxsum,n*scale**2);Lbound=Lgrid+Q((Btt+Bts)*22,4*7*n)+Q(Bts*22,2*7*n)
print(json.dumps({'stage':'L_finished','grid':float(Lgrid),'upper':float(Lbound),'seconds':time.time()-start}),flush=True)
state.update({'L_grid_upper':str(Lgrid),'L_continuum_upper':str(Lbound)})
with out.with_suffix('.sensitivity.json').open('x') as stream:json.dump({'status':'sensitivity_enclosure_finished',**state,'seconds':time.time()-start},stream,indent=2);stream.write('\n')
assert Lbound<Q(3),float(Lbound)
phase='diameter';nd=512;BATCH=8;v=data(nd,'F')
D_integer_magnitude=magnitude_bound(v,'F')
state.update({'D_integer_sum_bound':str(2*nd*D_integer_magnitude)})
assert 2*nd*D_integer_magnitude<2**63
mat=np.empty((2,nd,nd),dtype=np.int64)
for i in range(nd):mat[:,i,:]=combine(v[:,:,i:i+1],v,'F')
diags=np.array([mat[:,np.arange(nd),(np.arange(nd)+d)%nd] for d in range(nd)]).transpose(1,0,2)
Dsum=0;Dwitness=None
control=diags[:,:16,::32];control_full=0;control_reduced=0
for sh in range(16):
 other=np.roll(control,-sh,axis=2)
 value=int(np.maximum(control[1,:,None,:]-other[0,None,:,:],other[1,None,:,:]-control[0,:,None,:]).sum(axis=2).max())
 control_full=max(control_full,value)
 if sh<=8:
  for first in range(0,16,BATCH):
   value=int(np.maximum(control[1,first:first+BATCH,None,:]-other[0,None,:,:],other[1,None,:,:]-control[0,first:first+BATCH,None,:]).sum(axis=2).max())
   control_reduced=max(control_reduced,value)
assert control_full==control_reduced
# D(i,j,sh)=D(j,i,-sh) by a cyclic permutation of the summation index.
# The interval upper formula has the same symmetry, covering every shift.
for sh in range(nd//2+1):
 other=np.roll(diags,-sh,axis=2)
 for first in range(0,nd,BATCH):
  last=min(first+BATCH,nd)
  diff=diags[1,first:last,None,:]-other[0,None,:,:]
  reverse=other[1,None,:,:]-diags[0,first:last,None,:]
  np.maximum(diff,reverse,out=diff)
  sums=diff.sum(axis=2)
  i,j=np.unravel_index(np.argmax(sums),sums.shape);val=int(sums[i,j])
  if val>Dsum:Dsum=val;Dwitness=[first+int(i),int(j),sh]
 state.update({'completed_shift':sh,'D_grid_sum':str(Dsum),'D_grid_witness':Dwitness})
 if sh%8==0:print(json.dumps({'stage':'D_grid_progress','shift':sh,'last_shift':nd//2,'current_grid_upper':float(Q(Dsum,2*nd*scale**2)),'seconds':time.time()-start}),flush=True)
Dgrid=Q(Dsum,2*nd*scale**2);Dbound=Dgrid+2*Q(22,7)*Lbound/nd
state.update({'D_grid_upper':str(Dgrid),'D_continuum_upper':str(Dbound)})
print(json.dumps({'stage':'D_finished','grid':float(Dgrid),'upper':float(Dbound),'seconds':time.time()-start}),flush=True)
assert Dbound<Q(13,50),float(Dbound)
rec={'status':'null_potential_ball_integer_certificate_passed','qualification':'Conditional on the analytic null-potential, positivity-corner and continuum quadrature lemmas; not a Lean proof or independent review.','candidate_path':str(input_path),'candidate_sha256':hashlib.sha256(input_path.read_bytes()).hexdigest(),'coefficients_rational':[[k,l,str(c)] for k,l,c in coeff],'coefficient_source':'exact rational manifest; no optimizer required','base_coefficients':['pi^2/6-469/250','2/25','-3/100','7/500'],'arb_bits':ctx.prec,'python_flint':flint_version,'positivity':{'accepted_boxes':accepted,'corner_boxes':corners,'max_depth':depthmax,'corner_width':'pi/4096','corner_F_exact':0,'corner_inward_derivative_lower':'1/2','derivative_enclosures':corner_lower},'Ftt_bound':Btt,'Fts_bound':Bts,'integer_scale':scale,'integer_magnitude_bounds':{'L_sum':str(n*L_integer_magnitude),'D_sum':str(2*nd*D_integer_magnitude),'limit':str(2**63)},'L_grid_N':n,'L_grid_witness':witness,'L_grid_upper':str(Lgrid),'L_continuum_upper':str(Lbound),'D_grid_N':nd,'D_grid_witness':Dwitness,'D_grid_upper':str(Dgrid),'D_continuum_upper':str(Dbound),'decimal_displays':{'L_grid':float(Lgrid),'L_upper':float(Lbound),'D_grid':float(Dgrid),'D_upper':float(Dbound)},'seconds':time.time()-start,'code_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest()}
rec.update({'status':'diameter_candidate_ball_integer_certificate_passed','positivity':positivity,
            'environment':environment,'box_limits':{'max_depth':MAX_DEPTH,'max_processed':MAX_BOXES},
            'diameter_enumeration':{'first_profile_batch':BATCH,'shifts_evaluated':nd//2+1,
                                   'negative_shifts_covered_by_swap_and_cyclic_reindexing':True,
                                   'small_array_full_vs_batched_control_passed':True,
                                   'largest_pair_difference_array_bytes':BATCH*nd*nd*8},
            'reporting_gates':{'L_less_than':'3','D_less_than':'13/50'}})
out.write_text(json.dumps(rec,indent=2)+'\n');print(json.dumps({'status':rec['status'],'bounds':rec['decimal_displays'],'seconds':rec['seconds']}),flush=True)

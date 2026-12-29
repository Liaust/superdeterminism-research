"""Fresh exact-source, raw-G and marginal covers for the repaired witness.

Algebraic identities, weighted positivity, full TV-speed correspondence and
diameter movement are written analytic premises, not formalized by this code.
"""
from pathlib import Path
from fractions import Fraction as Q
import argparse, hashlib, json, sys, time
sys.path.insert(0,str(Path(__file__).resolve().parent))
from flint import arb,ctx,__version__ as flint_version
import scalar_g as sg
from enclosure import SectorKernel,scalar_cache,marginal_cover,outward

parser=argparse.ArgumentParser()
for arg in ('source','binding','source-certificate','expected-g','expected-marginal','out'):
    parser.add_argument('--'+arg,required=True)
args=parser.parse_args();target=Path(args.out);assert not target.exists()
assert flint_version=='0.9.0'
started=time.monotonic()
source=Path(args.source);metadata=json.loads(Path(args.binding).read_text())
B,E,C=sg.reconstruct_actual(source.read_bytes(),metadata)
n=64
assert len(B)==n and len(E)==n+1
drops=[E[k]-E[k+1] for k in range(n)]
assert min(drops)>0 and max(drops)<=Q(1,16)
m0=min(v for row in B for v in row)
assert m0>0

ctx.prec=160
g=sg.cover(E,C,256)
expected_g=json.loads(Path(args.expected_g).read_text())
for key in ('denominator','upper_numerator','per_box_upper_numerators',
            'per_source_cell_upper_numerators','covered_closed_boxes',
            'subdivisions_per_source_cell','arb_precision_bits'):
    assert g[key]==expected_g[key],key
assert len(g['per_box_upper_numerators'])==16384
assert max(g['per_box_upper_numerators'])==g['upper_numerator']==540687418803

ctx.prec=192
kernel=SectorKernel(E)
N,T=4096,16384
primitives,ranges=scalar_cache(kernel,N,T)
m=marginal_cover(B,primitives,ranges,N,T)
assert m['signed_a_primitive_prefix'][N//2].contains(0)
assert m['signed_a_primitive_prefix'][-1].contains(0)
keys=('M','mean_abs_a','mean_abs_A','bulk_TV_a','jump_TV_a','TV_a','C_cost',
      'maximum_endpoint_abs_a','maximum_derivative_cover','maximum_primitive_radius')
bounds={k:outward(m[k]) for k in keys}
expected_m=json.loads(Path(args.expected_marginal).read_text())
assert bounds==expected_m['outward_rational_upper_bounds']
q={k:Q(v) for k,v in bounds.items()}
assert len(m['cells'])==4096 and len(m['columns'])==64 and len(m['jump_balls'])==64
assert q['M']<Q(3748392,10**9)
margin=m0*Q(7,22)-Q(10,3)*q['M']
assert m0>4*q['M'] and margin>Q(1,100)

# Use the fresh exact source certificate, not the old recorded receipt.
base=json.loads(Path(args.source_certificate).read_text())
assert base['status']=='exact_rational_discrete_certificate_passed'
assert base['model_sha256']==hashlib.sha256(source.read_bytes()).hexdigest()
D0=Q(base['bounds']['D_continuum_upper']['rational'])
eps=Q(base['bounds']['smoothed_full_probability_TV_error_upper']['rational'])
D_raw=D0+18*eps
D=Q(63944565642991,200000000000000)
assert D_raw<D<Q(8,25)
L=Q(g['upper_numerator'],g['denominator'])+q['C_cost']
assert L==Q(272091015598961,500000000000000)

# Preserve every newly computed cover, including all source-column jumps.
target.with_suffix('.raw-g.json').write_text(json.dumps(g,indent=2)+'\n')
target.with_suffix('.marginal-cells.json').write_text(json.dumps([
    {'column':v['j'],'mesh_index':v['r'],'M_upper':outward(v['M']),
     'normalized_derivative_abs_upper':outward(v['B']),
     'physical_A_abs_upper':outward(v['A']),'derivative_ball':str(v['derivative'])}
    for v in m['cells']],indent=2)+'\n')
target.with_suffix('.marginal-traces.json').write_text(json.dumps({
    'column_endpoint_balls':[[str(row[0]),str(row[-1])] for row in m['columns']],
    'jump_balls':[str(v) for v in m['jump_balls']],
    'physical_A_prefix_balls':[str(arb.pi()*v) for v in m['signed_a_primitive_prefix']]},indent=2)+'\n')
out={'status':'PASS','fresh_raw_G_closed_boxes':16384,'fresh_marginal_cells':4096,
     'primitive_mesh':16384,'source_columns':64,'all_source_jumps':64,
     'exact_source_minimum':str(m0),'exact_nodal_values':[str(v) for v in E],
     'outward_rational_upper_bounds':bounds,'arb_enclosures':{k:str(m[k]) for k in keys},
     'raw_G_upper':str(Q(g['upper_numerator'],g['denominator'])),
     'L_H_upper':str(L),'D_H_upper':str(D),'D_unrounded':str(D_raw),
     'weighted_positivity_margin_lower':str(margin),
     'source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),
     'seconds':time.monotonic()-started,'optimizer_calls':0,
     'scope':'Fresh complete interval covers and rational consequences; analytic correspondence remains written proof.'}
with target.open('x') as f:json.dump(out,f,indent=2);f.write('\n')
print(json.dumps({k:v for k,v in out.items() if k not in ('exact_nodal_values','arb_enclosures')},sort_keys=True))

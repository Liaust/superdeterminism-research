"""Replay current main-theorem certificates, with no optimizer or private data."""
from pathlib import Path
from fractions import Fraction as Q
import argparse,hashlib,json,os,platform,subprocess,sys,time
if sys.flags.optimize:raise RuntimeError('Assertions are essential: do not use -O or -OO.')
ROOT=Path(__file__).resolve().parent
p=argparse.ArgumentParser();p.add_argument('--out',required=True)
p.add_argument('--deny-private-probe',help='Optional existing private file: each child must reject reading it.')
a=p.parse_args();out=Path(a.out).resolve();out.mkdir(parents=True,exist_ok=False)
manifest=json.loads((ROOT/'MANIFEST.json').read_text())
for item in manifest['files']:
    assert hashlib.sha256((ROOT/item['path']).read_bytes()).hexdigest()==item['sha256'],item['path']
env=os.environ.copy()
for key in ('PYTHONPATH','PYTHONHOME','PYTHONOPTIMIZE'):env.pop(key,None)
for key in ('OPENBLAS_NUM_THREADS','OMP_NUM_THREADS','MKL_NUM_THREADS'):env[key]='1'
env['PYTHONDONTWRITEBYTECODE']='1'
import numpy,flint
assert numpy.__version__=='2.5.4' and flint.__version__=='0.9.0'
versions={'python':platform.python_version(),'numpy':numpy.__version__,'python_flint':flint.__version__}
steps=[];started=time.monotonic()
def run(name,script,options,timeout=900):
    command=[sys.executable,'-I','-B',str(ROOT/'code/isolated_worker.py'),
             '--bundle',str(ROOT),'--output-root',str(out),'--audit',str(out/(name+'.audit.json'))]
    if a.deny_private_probe:command+=['--deny-probe',str(Path(a.deny_private_probe).resolve())]
    command += [str(ROOT/'code'/script),*map(str,options),'--out',str(out/(name+'.json'))]
    start=time.monotonic()
    with (out/(name+'.log')).open('x') as log:
        proc=subprocess.run(command,cwd=out,env=env,stdout=log,stderr=subprocess.STDOUT,timeout=timeout)
    steps.append({'name':name,'exit_code':proc.returncode,'seconds':time.monotonic()-start,'command':command})
    print(json.dumps(steps[-1]),flush=True)
    assert proc.returncode==0,name
    audit=json.loads((out/(name+'.audit.json')).read_text())
    assert audit['status']=='passed'
    if a.deny_private_probe:assert audit['private_probe_denied'] and len(audit['denied_paths'])==1
    else:assert not audit['denied_paths']
    return json.loads((out/(name+'.json')).read_text())
try:
    lower=run('dt2','check_dt2.py',['--certificate',ROOT/'inputs/dt2-dual.json'])
    allband=run('all-band','check_all_band.py',['--certificate',ROOT/'inputs/all-band-dual.json'])
    source=run('source','check_approximate.py',['--model',ROOT/'inputs/source-kernel.json'])
    repaired=run('repair','check_repair.py',[
        '--source',ROOT/'inputs/source-kernel.json','--binding',ROOT/'inputs/folded-source-binding.json',
        '--source-certificate',out/'source.json','--expected-g',ROOT/'expected/raw-g.json',
        '--expected-marginal',ROOT/'expected/marginal.json'])
    second=run('small-D','verify_second.py',['--candidate',ROOT/'inputs/witness-second.json'])
    expected=json.loads((ROOT/'expected/witness-second.json').read_text())
    selected={k:second[k] for k in expected};selected['positivity'].pop('seconds',None)
    assert selected==expected,'Every inherited small-D mathematical field must match'
    cover=json.loads((out/'small-D.cover.json').read_text())
    leaves={(i,j,d) for i,j,d,c in cover};assert len(leaves)==len(cover)==second['positivity']['accepted_boxes']
    depth_max=max(d for i,j,d in leaves);area=0
    for i,j,d in leaves:
        assert 0<=i<2**(d-1) and 0<=j<2**(d-1)
        assert not any((i//2**(d-k),j//2**(d-k),k) in leaves for k in range(1,d))
        area+=4**(depth_max-d)
    assert area==4**(depth_max-1)
    assert hashlib.sha256((out/'small-D.cover.json').read_bytes()).hexdigest()==second['positivity']['cover_sha256']
    refined=run('small-D-refined','check_second_order.py',[
        '--candidate',ROOT/'inputs/witness-second.json','--certificate',out/'small-D.json'])
    expected_refined=json.loads((ROOT/'expected/second-order.json').read_text())
    for key in ('A_new_upper','B_new_upper','D_grid_upper','settings_error_upper','hidden_error_upper','D_candidate_upper'):
        assert refined[key]==expected_refined[key],key
    d=Q(refined['D_candidate_upper']);L=Q(repaired['L_H_upper'])
    tight=Q(227079,250000)-Q(809343,500000)*Q(87,400)
    assert d<Q(87,400) and Q(second['L_continuum_upper'])<Q(2612,1000)
    assert tight==Q(111250359,200000000)
    assert Q(repaired['D_H_upper'])<Q(8,25)
    gap=tight-L;assert gap==Q(6034881901039,500000000000000)>0
    claims={'tight_cap':'87/400','loose_cap':'8/25','small_D_upper':str(d),
            'small_D_L_upper':second['L_continuum_upper'],'tight_cap_lower':str(tight),
            'loose_cap_L_upper':str(L),'loose_cap_D_upper':repaired['D_H_upper'],
            'finite_optimal_value_gap_lower':str(gap),'uncapped_strict_floor':'20629979199/40000000000'}
    result={'status':'all_current_certificate_checks_passed','steps':steps,'versions':versions,
            'seconds':time.monotonic()-started,'manifest_sha256':hashlib.sha256((ROOT/'MANIFEST.json').read_bytes()).hexdigest(),
            'claims':claims,'optimizer_calls':0,'retained_enclosure_receipts_used_as_premises':0,
            'fresh_lean_builds':0,'scope':'Fresh finite certificate and interval checks. Written analytic bridge proofs and attainment remain separate; not full Lean verification.'}
except BaseException as exc:
    result={'status':'failed','exception':repr(exc),'steps':steps,'versions':versions,'seconds':time.monotonic()-started}
    (out/'SUMMARY.json').write_text(json.dumps(result,indent=2)+'\n');raise
(out/'SUMMARY.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps({k:v for k,v in result.items() if k!='steps'},indent=2),flush=True)

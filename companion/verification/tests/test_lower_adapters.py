"""Portable regression/rejection controls for the finite lower certificates.

Usage: python test_lower_adapters.py --bundle PATH --out NEW_DIRECTORY
This exercises the verifiers; it does not replace their analytic correspondence.
"""
from pathlib import Path
from hashlib import sha256
import argparse, copy, json, subprocess, sys
if sys.flags.optimize:
    raise RuntimeError('Assertions are essential; do not use -O or -OO.')
p=argparse.ArgumentParser()
p.add_argument('--bundle',required=True)
p.add_argument('--out',required=True)
a=p.parse_args();bundle=Path(a.bundle).resolve();out=Path(a.out).resolve()
out.mkdir(parents=True,exist_ok=False)
checks=[]
def sha(path):return sha256(path.read_bytes()).hexdigest()
bound={name:sha(bundle/name) for name in (
    'code/check_dt2.py','code/check_all_band.py',
    'inputs/dt2-dual.json','inputs/all-band-dual.json')}

def trial(kind,label,data,should_pass):
    folder=out/(kind+'-'+label);folder.mkdir()
    inp=folder/'certificate.json';result=folder/'result.json'
    inp.write_text(json.dumps(data,separators=(',',':'))+'\n')
    child=subprocess.run([
        sys.executable,'-I','-B',str(bundle/'code'/('check_'+kind+'.py')),
        '--certificate',str(inp),'--out',str(result)],
        capture_output=True,text=True,timeout=120)
    (folder/'stdout.log').write_text(child.stdout)
    (folder/'stderr.log').write_text(child.stderr)
    assert (child.returncode==0)==should_pass,(kind,label,child.stderr)
    assert result.exists()==should_pass,(kind,label,'unexpected success receipt')
    check={'certificate':kind,'case':label,'expected_pass':should_pass,
           'exit_code':child.returncode,'success_receipt_present':result.exists()}
    if should_pass:
        record=json.loads(result.read_text())
        assert record['status']=='PASS'
        assert record['columns_checked']==(14305 if kind=='dt2' else 57409)
        assert record['certificate_sha256']==sha(inp)
        check['columns_checked']=record['columns_checked']
    checks.append(check)

for kind,name in [('dt2','dt2-dual.json'),('all_band','all-band-dual.json')]:
    original=json.loads((bundle/'inputs'/name).read_text())
    trial(kind,'valid',original,True)
    changed=copy.deepcopy(original);changed['z'][0]=1
    trial(kind,'positive-inequality-price',changed,False)
    changed=copy.deepcopy(original);changed['y'].pop()
    trial(kind,'missing-equality-price',changed,False)
    # All nonobjective column inequalities still hold after enlarging Q;
    # rejecting this input exercises the claimed objective threshold itself.
    changed=copy.deepcopy(original);changed['denominator']*=2
    trial(kind,'weakened-objective',changed,False)
    changed=copy.deepcopy(original)
    for key in ('source_npz_sha256','source_round_input_sha256',
                'input_freeze_sha256','code_freeze_sha256'):
        changed.pop(key,None)
    trial(kind,'historical-provenance-absent',changed,True)
    if kind=='dt2':
        changed=copy.deepcopy(original)
        changed['cuts'][0]['subset'].append(changed['cuts'][0]['subset'][0])
        trial(kind,'duplicate-subset-entry',changed,False)
        changed=copy.deepcopy(original);changed['cuts'][0]['k']=64
        trial(kind,'out-of-range-strip',changed,False)
        changed=copy.deepcopy(original);changed['w'][0]=1
        trial(kind,'positive-diameter-price',changed,False)
for name,digest in bound.items():assert sha(bundle/name)==digest,name
summary={'status':'pass','checks':checks,'source_sha256':bound,
         'positive_controls':4,'rejection_controls':9,
         'scope':'Verifier input/column/objective controls, not continuum proofs.'}
(out/'SUMMARY.json').write_text(json.dumps(summary,indent=2)+'\n')
print(json.dumps({'status':'pass','positive_controls':4,'rejection_controls':9}))

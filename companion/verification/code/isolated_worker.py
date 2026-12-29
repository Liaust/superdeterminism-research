"""Run one verifier with an auditable Python file-access boundary.

This is a Python audit-hook guard, not an OS sandbox or proof of native-library
behavior. Runtime libraries are trusted; original research data are not allowed.
"""
from pathlib import Path
import argparse,json,os,runpy,sys,time

p=argparse.ArgumentParser()
p.add_argument('--bundle',required=True);p.add_argument('--output-root',required=True)
p.add_argument('--audit',required=True);p.add_argument('--deny-probe')
p.add_argument('script');p.add_argument('args',nargs=argparse.REMAINDER)
a=p.parse_args()
bundle=Path(a.bundle).resolve();output=Path(a.output_root).resolve()
runtime={Path(sys.prefix).resolve(),Path(sys.base_prefix).resolve(),Path('/nix/store')}
read_roots={bundle,output,*runtime,Path('/proc')}
read_files={Path('/etc/os-release'),Path('/usr/lib/os-release'),Path('/dev/null'),Path('/dev/urandom')}
opened=set();denied=[];probe_denied=False
def under(path,root):return path==root or root in path.parents
def guard(event,args):
    if event in ('socket.connect','socket.bind','subprocess.Popen','os.system'):
        raise PermissionError('Network/process action forbidden inside verifier')
    if event!='open' or isinstance(args[0],int):return
    name=args[0]
    if not isinstance(name,(str,bytes,os.PathLike)):return
    path=Path(os.fsdecode(name)).resolve()
    mode=args[1];flags=args[2]
    writing=(isinstance(mode,str) and any(c in mode for c in 'wax+')) or (isinstance(flags,int) and flags & (os.O_WRONLY|os.O_RDWR|os.O_CREAT|os.O_TRUNC))
    allowed=(under(path,output) or path==Path('/dev/null')) if writing else path in read_files or any(under(path,r) for r in read_roots)
    if not allowed:
        denied.append(str(path));raise PermissionError('Undeclared file access: '+str(path))
    opened.add(str(path))
sys.addaudithook(guard)
if a.deny_probe:
    try:Path(a.deny_probe).read_bytes()
    except PermissionError:probe_denied=True
    else:raise RuntimeError('The private-source rejection control failed')
script=Path(a.script).resolve();assert under(script,bundle)
sys.argv=[str(script),*a.args]
status='failed';started=time.monotonic()
try:
    runpy.run_path(str(script),run_name='__main__');status='passed'
finally:
    record={'status':status,'seconds':time.monotonic()-started,'python_file_audit':True,
            'private_probe_denied':probe_denied,'denied_paths':denied,
            'opened_paths':sorted(opened),'read_roots':sorted(map(str,read_roots)),
            'write_root':str(output),'scope':'Python-level file access and network/process events; native runtime libraries trusted.'}
    Path(a.audit).write_text(json.dumps(record,indent=2)+'\n')

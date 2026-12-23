"""Resume real 0.21 test slots without ever writing to the player's save root.
Use an unused alphanumeric prefix for each run. Requires the quality fixtures.
"""
import sys,subprocess as sp,json,hashlib,re,os
from pathlib import Path
from quality_paths import quality_job, recording_env, LEGACY, ROOT
import demo
def read(p):return json.loads(p.read_text('utf8'))
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def run(prefix,edition,which):
    assert re.fullmatch('[a-zA-Z][a-zA-Z0-9]{2,17}',prefix)
    if edition=='source':boot=[demo.engine,'--path',ROOT/'source']
    else:
        assert edition in ['Complete','ChapterOne']
        boot=[ROOT/'release'/'Windows'/'0.22'/edition/'SilentTestimony.exe']
    samples=read(ROOT/'qa'/'enamelSeed22b_samples.json')
    checks=[]
    for name,n,flags in ([('keys',0,'--med-keys --enamel-file --static-hands'),('pad',0,'--med-pad --enamel-file'),('click',0,'--med-tap --point-only --enamel-file --static-hands'),('slip',0,'--enamel-file --etch-trial --etch-swap --med-reverse --med-save --navigate')]+[('old'+str(i+61),i,'--med-tap' if i%2 else '') for i in range(1,9)]):
        if which and name not in which:continue
        s=samples[n]
        folder,suffix=s['name'].split('@')
        file=LEGACY/'showcase'/folder/('entry'+suffix.zfill(3)+'.json')
        assert digest(file)==s['sha'] and s['version']=='0.21.0'
        j=prefix+name
        root=quality_job(j)
        if root.exists():raise FileExistsError(root)
        out=ROOT/'qa'/(j+'.txt')
        err=out.with_suffix('.err')
        args=[*boot,'--resolution','1280x720','--position','-6000,-6000','--disable-vsync','--audio-driver','Dummy','--fixed-fps','30','--','--showcase','--report='+j,'--quick','--chapters=001','--qa-load='+s['name'],*flags.split()]
        # Contact capture keeps every pen movement on screen for a second sample.
        if name=='slip':args+=['--med-stills','--contact']
        with out.open('xb') as stdout,err.open('xb') as stderr:
            p=sp.run(list(map(str,args)),stdout=stdout,stderr=stderr,cwd=ROOT,creationflags=sp.CREATE_NO_WINDOW,env=recording_env(),timeout=360)
        assert not p.returncode and b'ERROR:' not in err.read_bytes()+out.read_bytes(),(j,p.returncode,err.read_text('utf8',errors='replace')[-410:])
        assert digest(file)==s['sha']
        r=read(root/'result.json')
        assert r['pass'] and r['quick'] and r['build']=='0.22.0' and 'local' in r['evidence'],(j,r.get('note'))
        a=r['records22'].get('local')
        if n:
            assert not a and not r.get('trace') and r['final_mode']=='finish',j
        else:
            info=r['notations']
            assert info['unchanged'] and info['intent'] and info['mismatch']==11 and info['source']==a and len(info['visited'])>=5
            if name in ('keys','pad'):assert r['desk_input']==name
            if name=='slip':
                t=r['trace']
                assert t['resumed'] and t['denied'] and t['slips']==1 and t['contacts']>100 and t['error']<.01 and t['margin']>5 and a['dates']==[0,1] and a['form']==[1,0]
        checks.append(dict(job=j,actions=r['actions'],edition=edition,source=s['sha'],copy=a,report=digest(root/'result.json')))
        print(j,r['actions'],a,flush=True)
    assert checks
    with (ROOT/'qa'/(prefix+'_enamel.json')).open('x',encoding='utf8') as stream:json.dump(checks,stream,ensure_ascii=False,indent=2)
    print('PASSED',len(checks),sum(q['actions'] for q in checks))
if __name__=='__main__':run(sys.argv[1],sys.argv[2],sys.argv[3:])

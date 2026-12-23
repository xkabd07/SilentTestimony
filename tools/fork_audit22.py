"""Provenance and negative checks on in-memory copies only; touches no slot."""
from quality_paths import ROOT
from validate_footage import check_run,read
from take22 import branch_source
from copy import deepcopy
import json
def guard():
    assert __debug__
    src=ROOT/'capture/cargo220/encoded'
    r=read(src/'result.json')
    e=[json.loads(l) for l in (src/'input.jsonl').read_text('utf8').splitlines()]
    seed=branch_source('play220',r)
    labels=check_run('cargo',deepcopy(r),e)
    print('Validated fork',seed,'markers',len(labels))
    bads=[('records22','contract','filed'),('records22','contract','checked'),('records22','contract','returned'),('records22','local','part'),('records22','chair','kind'),('flags','001.grounds'),('flags','001.gauge'),('flags','001.testimony.l'),('errors',),('choices',)]
    rejected=0
    for path in bads:
        t=deepcopy(r);cur=t
        for k in path[:-1]:cur=cur[k]
        cur[path[-1]]=[]
        try:branch_source('play220',t)
        except (AssertionError,KeyError,TypeError):rejected+=1
        else:raise AssertionError(path)
    actions={'route:1','rule:4','rule:5','stampdie:0','stampdie:1','wing:lift','stamp','choose:0','jobcopy','rail:curve','turncopykey','rail:dock'}
    probes=0
    for idx,a in enumerate(e):
        if a['id'] not in actions:continue
        probes+=1
        t=deepcopy(r);q=deepcopy(e)
        q[idx]['id']='invalid'
        try:check_run('cargo',t,q)
        except (AssertionError,ValueError,KeyError,StopIteration):rejected+=1
        else:raise AssertionError((idx,a))
    print('Negative inputs rejected',rejected,'including',probes,'event checks')
    assert rejected==probes+len(bads) and probes>=17
if __name__=='__main__':guard()
